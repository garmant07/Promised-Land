import CoreGraphics
import Foundation
import OSLog
import SwiftData

/// Where you've put a plot on your island (a book's plot, or the Library), saved when you
/// tap Done in edit mode. Plots without a saved place are laid out automatically.
@Model
final class PlacedItem {
    /// A book id, or `IslandPlacement.libraryKey`.
    var key: String = ""
    var x: Int = 0
    var y: Int = 0
    /// Quarter turns of the plot (0…3).
    var rotation: Int = 0
    /// True once you've dragged or turned it yourself; "Tidy up" leaves these alone.
    var moved: Bool = false
    var date: Date = Date.now

    init(key: String, x: Int, y: Int, rotation: Int = 0, moved: Bool = false) {
        self.key = key
        self.x = x
        self.y = y
        self.rotation = rotation
        self.moved = moved
    }
}

/// A plot's place on the island, as used when laying it out.
nonisolated struct IslandPlacement: Equatable, Hashable {
    static let libraryKey = "feature:library"

    var x: Int
    var y: Int
    var rotation = 0
    var moved = false
}

extension ModelContext {
    /// Saves the first core position for a book after its first counted chapter.
    /// Existing rows win so a reread can never move or duplicate a Place.
    func placeBookIfNeeded(_ bookID: String, seed: UInt64? = nil) {
        guard let book = BibleCatalog.book(id: bookID) else { return }
        let existing = (try? fetch(FetchDescriptor<PlacedItem>())) ?? []
        guard !existing.contains(where: { $0.key == bookID }) else { return }

        let placements = Dictionary(existing.map { ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation, moved: $0.moved)) },
                                    uniquingKeysWith: { first, _ in first })
        let keys = existing.compactMap { item in
            BibleCatalog.book(id: item.key) == nil ? nil : item.key
        }
        let reads = (try? fetch(FetchDescriptor<ChapterRead>())) ?? []
        let tally = ReadTally(chapters: reads.map { ($0.bookID, $0.chapterNumber, $0.date) },
                              unchecked: reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) })
        if bookID == "psalms", tally.checkedChapters["psalms"] == Set([1]) {
            return
        }
        let filledStarter = Island.starterIsFilled(
            chapters: reads.map { ($0.bookID, $0.chapterNumber, $0.date) },
            unchecked: reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) },
            placements: placements)
        let starterSize = filledStarter ? IslandPlacer.starterAreaSize : IslandPlacer.start.size
        let placer = IslandPlacer(placements: placements, keys: keys, starterSize: IslandPlacer.starterAreaSize,
                                 shownStarterSize: starterSize)
        guard let spot = IslandPlacer.findSpot(occupied: placer.core,
                                               footprintSize: PlaceData.spec(for: book.id).size,
                                               seed: seed) else {
            return
        }
        insert(PlacedItem(key: bookID, x: spot.x, y: spot.y))
        try? save()
    }

    /// Saves every plot's place (so unmoved plots stay exactly where they are), noting which
    /// ones you moved yourself.
    func savePlacements(_ placements: [String: IslandPlacement]) {
        let existing = (try? fetch(FetchDescriptor<PlacedItem>())) ?? []
        var byKey = Dictionary(existing.map { ($0.key, $0) }, uniquingKeysWith: { a, _ in a })
        for (key, p) in placements {
            if let item = byKey.removeValue(forKey: key) {
                item.x = p.x; item.y = p.y; item.rotation = p.rotation; item.moved = p.moved
            } else {
                insert(PlacedItem(key: key, x: p.x, y: p.y, rotation: p.rotation, moved: p.moved))
            }
        }
        // Places for plots no longer in the draft (tidied up) are dropped, so they lay out again.
        for leftover in byKey.values { delete(leftover) }
        try? save()
    }
}

extension Island {
    // Capture the footprints once per search, including the Library.
    var isOpenLand: (Tile) -> Bool {
        let land = Set(tiles)
        let plots = allPlots.filter { $0.bookID != Island.starterKey || hasFilledStarter }
        let throne = items.first { $0.kind == .throne }?.footprint
        return { tile in
            let point = CGPoint(x: CGFloat(tile.x) + 0.5, y: CGFloat(tile.y) + 0.5)
            return land.contains(tile) && throne?.contains(point) != true
                && !plots.contains { $0.rect.contains(point) }
        }
    }

    func openLand(near point: CGPoint, taken: Set<Tile>) -> Tile? {
        let isOpen = isOpenLand
        func centre(_ tile: Tile) -> CGPoint {
            CGPoint(x: CGFloat(tile.x) + 0.5, y: CGFloat(tile.y) + 0.5)
        }
        func distance(_ tile: Tile) -> CGFloat {
            let p = centre(tile)
            return hypot(p.x - point.x, p.y - point.y)
        }
        return tiles.filter { !taken.contains($0) && isOpen($0) }.min { distance($0) < distance($1) }
    }
}

/// Files the positions that were previously computed only in memory.
/// It is safe to run on every launch: existing rows are never recalculated.
enum IslandBackfill {
    private static let log = Logger(subsystem: "com.Rome.PromisedLand", category: "IslandBackfill")

    static let repairKey = "island.decorationsRepaired.forestRemoved"
    static let starterPlacementKey = "island.starterTile.legacyPsalmsPlacement.v1"

    static func run(_ context: ModelContext, defaults: UserDefaults = AppPreferences.defaults) {
        do {
            try ensureLegacyPsalmPlacement(context, defaults: defaults)
            try backfill(context, defaults: defaults)
            try repairStarterExtras(context)
        } catch {
            log.error("Island backfill could not finish. Will retry at next launch.")
        }
    }

    /// Preserve an existing Psalms Place, and add its automatic row only for a Psalm-1-only
    /// reader. The starter is represented separately and never steals the old row.
    private static func ensureLegacyPsalmPlacement(_ context: ModelContext, defaults: UserDefaults) throws {
        guard !defaults.bool(forKey: starterPlacementKey) else { return }
        let reads = try context.fetch(FetchDescriptor<ChapterRead>()).filter(\.checked)
        guard reads.contains(where: { $0.bookID == "psalms" && $0.chapterNumber == 1 }) else {
            defaults.set(true, forKey: starterPlacementKey)
            return
        }
        let placed = try context.fetch(FetchDescriptor<PlacedItem>())
        let hasOtherPsalm = reads.contains { $0.bookID == "psalms" && $0.chapterNumber != 1 }
        if !hasOtherPsalm, !placed.contains(where: { $0.key == "psalms" }) {
            let saved = Dictionary(placed.map { ($0.key, IslandPlacement(x: $0.x, y: $0.y,
                                                                          rotation: $0.rotation, moved: $0.moved)) },
                                   uniquingKeysWith: { first, _ in first })
            let chapters = reads.map { ($0.bookID, $0.chapterNumber, $0.date) }
            let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library],
                                      placements: saved, forcePsalmsTile: true)
            if let plot = island.plots.first(where: { $0.bookID == "psalms" }) {
                context.insert(PlacedItem(key: "psalms", x: plot.x, y: plot.y, rotation: plot.rotation))
                try context.save()
            }
        }
        // Psalm 1 marks the starter seen even if an old Psalms row already existed.
        defaults.set(true, forKey: StorageKeys.starterTileSeen)
        defaults.set(true, forKey: starterPlacementKey)
    }

    /// Decorations are not allowed to remain under the starter art after Psalm 1 fills it.
    static func repairStarterExtras(_ context: ModelContext) throws {
        let reads = try context.fetch(FetchDescriptor<ChapterRead>())
        let placed = try context.fetch(FetchDescriptor<PlacedItem>())
        let rows = try context.fetch(FetchDescriptor<PlacedExtra>()).sorted { $0.uid < $1.uid }
        guard !rows.isEmpty else { return }
        let saved = Dictionary(placed.map { ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation, moved: $0.moved)) },
                               uniquingKeysWith: { first, _ in first })
        let chapters = reads.map { ($0.bookID, $0.chapterNumber, $0.date) }
        guard Island.starterIsFilled(chapters: chapters,
                                     unchecked: reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) },
                                     placements: saved) else { return }
        let starterOrigin = IslandPlacer.starterOrigin(saved)
        let starterCells = Set((starterOrigin.y..<(starterOrigin.y + IslandPlacer.starterAreaSize)).flatMap { y in
            (starterOrigin.x..<(starterOrigin.x + IslandPlacer.starterAreaSize)).map { Island.Tile(x: $0, y: y) }
        })
        guard rows.contains(where: { starterCells.contains(Island.Tile(x: Int(floor($0.x)), y: Int(floor($0.y)))) }) else { return }
        let extras = rows.compactMap { row in
            ExtraKind(rawValue: row.kind).map { PlacedExtraInfo(id: row.uid, kind: $0, x: row.x, y: row.y, rotation: row.rotation) }
        }
        let tally = ReadTally(chapters: chapters, unchecked: reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) })
        let features: Set<Island.Feature> = tally.completed.count == BibleCatalog.books.count ? [.library, .throne] : [.library]
        let home = Island.build(chapters: chapters, quizzes: [], verses: [], features: features,
                               placements: saved, unchecked: reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) },
                               extras: extras)
        let isOpen = home.isOpenLand
        var taken = Set(rows.map { Island.Tile(x: Int(floor($0.x)), y: Int(floor($0.y))) })
        var changed = false
        for row in rows {
            let cell = Island.Tile(x: Int(floor(row.x)), y: Int(floor(row.y)))
            guard home.starterPlot.rect.contains(CGPoint(x: CGFloat(cell.x) + 0.5, y: CGFloat(cell.y) + 0.5)) else { continue }
            guard !isOpen(cell), let spot = home.openLand(near: CGPoint(x: row.x, y: row.y), taken: taken) else { continue }
            taken.insert(spot)
            row.x = Double(spot.x) + 0.5; row.y = Double(spot.y) + 0.5; changed = true
        }
        if changed { try context.save() }
    }

    private static func backfill(_ context: ModelContext, defaults: UserDefaults) throws {
        let reads = try context.fetch(FetchDescriptor<ChapterRead>())
        let placed = try context.fetch(FetchDescriptor<PlacedItem>())
        var saved = Dictionary(placed.map { ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation, moved: $0.moved)) },
                               uniquingKeysWith: { first, _ in first })
        let chapters = reads.map { ($0.bookID, $0.chapterNumber, $0.date) }
        let unchecked = reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) }
        let tally = ReadTally(chapters: chapters, unchecked: unchecked)
        guard !tally.booksInOrder.isEmpty else { return }

        let journalCount = try context.fetchCount(FetchDescriptor<JournalEntry>())
        let island = Island.build(chapters: chapters,
                                  quizzes: [],
                                  verses: [],
                                  features: [.library],
                                  placements: saved,
                                  unchecked: unchecked,
                                  journalNotes: journalCount)
        for key in island.conflicts {
            log.error("Keeping existing saved position for \(key, privacy: .public): it conflicts with another saved island core")
        }
        var inserted = 0
        for bookID in tally.booksInOrder where saved[bookID] == nil {
            guard let plot = island.plots.first(where: { $0.bookID == bookID }) else { continue }
            context.insert(PlacedItem(key: bookID, x: plot.x, y: plot.y, rotation: plot.rotation))
            saved[bookID] = IslandPlacement(x: plot.x, y: plot.y, rotation: plot.rotation)
            inserted += 1
        }
        if inserted > 0 { try context.save() }

        guard defaults.integer(forKey: IslandMigration.versionKey) >= IslandMigration.current,
              !defaults.bool(forKey: repairKey), tally.booksInOrder.allSatisfy({ saved[$0] != nil }) else { return }
        let rows = try context.fetch(FetchDescriptor<PlacedExtra>()).sorted { $0.uid < $1.uid }
        let extras = rows.compactMap { row in
            ExtraKind(rawValue: row.kind).map {
                PlacedExtraInfo(id: row.uid, kind: $0, x: row.x, y: row.y, rotation: row.rotation)
            }
        }
        let quizzes = try context.fetch(FetchDescriptor<QuizPass>())
        let verses = try context.fetch(FetchDescriptor<VerseMemorised>())
        let started = try context.fetch(FetchDescriptor<BookStarted>())
        let castings = try context.fetch(FetchDescriptor<CrownCasting>())
        let progress = GameProgress(reads: reads, quizzes: quizzes, memorised: verses, castings: castings, started: started)
        let passes = Dictionary(grouping: quizzes.filter(\.passed), by: \.bookID)
            .compactMap { $0.value.min { $0.date < $1.date } }
        let home = Island.build(chapters: chapters, started: started.map { ($0.bookID, $0.date) },
                                quizzes: passes.map { ($0.bookID, $0.date) }, verses: verses.map { ($0.bookID, $0.date) },
                                features: progress.hasCompletedBible ? [.library, .throne] : [.library],
                                placements: saved, unchecked: unchecked, extras: extras, journalNotes: journalCount)
        // Reserve every destination before changing any row, even if the island is full.
        func cell(_ row: PlacedExtra) -> Island.Tile {
            Island.Tile(x: Int(floor(row.x)), y: Int(floor(row.y)))
        }
        let isOpen = home.isOpenLand
        var taken = Set(rows.map(cell))
        var moves: [(PlacedExtra, Island.Tile)] = []
        for row in rows where !isOpen(cell(row)) {
            guard let spot = home.openLand(near: CGPoint(x: row.x, y: row.y), taken: taken) else { return }
            taken.insert(spot)
            moves.append((row, spot))
        }
        for (row, spot) in moves {
            row.x = Double(spot.x) + 0.5
            row.y = Double(spot.y) + 0.5
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        defaults.set(true, forKey: repairKey)
    }
}

/// What the island view needs while editing.
struct IslandEditing {
    /// The plot picked (to turn it), if any.
    var selected: String?
    /// The draft placements currently shown by the editing island.
    var placements: [String: IslandPlacement]
    /// Dragging a plot: its key, the whole-tile offset so far, and whether the finger lifted.
    var onDrag: (String, Int, Int, Bool) -> Void
    /// Tapping a plot picks it; tapping elsewhere clears the pick.
    var onSelect: (String?) -> Void
}

extension Island.Item {
    /// The plot this item belongs to (a book id, or the Library's key).
    var plotKey: String? {
        switch source {
        case .feature(.library): IslandPlacement.libraryKey
        case .quiz(let b), .verse(let b), .place(let b, _), .flourish(let b): b
        case .feature(.starter): Island.starterKey
        case .extra(let id): "extra:\(id)"
        default: nil
        }
    }
}

/// Small decorations earned through reading streaks, placed freely in edit mode.
nonisolated enum ExtraKind: String, Sendable, CaseIterable, Codable {
    case path, fence, bench, tree, lamp

    var name: String {
        switch self {
        case .path: "Path"
        case .fence: "Fence"
        case .bench: "Bench"
        case .tree: "Tree"
        case .lamp: "Lamp"
        }
    }

    var symbol: String {
        switch self {
        case .path: "square.grid.2x2"
        case .fence: "rectangle.split.3x1"
        case .bench: "chair.lounge"
        case .tree: "tree.fill"
        case .lamp: "lightbulb.fill"
        }
    }

    var isTall: Bool { self == .tree || self == .lamp }
}

extension ModelContext {
    /// Saves the extras placed in edit mode (adding, moving and removing as needed).
    func saveExtras(_ extras: [PlacedExtraInfo]) {
        let existing = (try? fetch(FetchDescriptor<PlacedExtra>())) ?? []
        var byID = Dictionary(existing.map { ($0.uid, $0) }, uniquingKeysWith: { a, _ in a })
        for e in extras {
            if let row = byID.removeValue(forKey: e.id) {
                row.x = Double(e.x); row.y = Double(e.y); row.rotation = e.rotation; row.kind = e.kind.rawValue
            } else {
                let row = PlacedExtra(kind: e.kind, x: Double(e.x), y: Double(e.y), rotation: e.rotation)
                row.uid = e.id
                insert(row)
            }
        }
        for gone in byID.values { delete(gone) }
        try? save()
    }
}

/// A placed extra, as the island builder needs it.
struct PlacedExtraInfo: Hashable {
    let id: String
    let kind: ExtraKind
    let x: CGFloat
    let y: CGFloat
    var rotation = 0
}

/// One-time move to the growing-Places island (layout version 2). Places are worked out from the
/// reading history, so every existing reader's island rebuilds itself; this only tidies the
/// saved positions from the old plot layout: positions the app pinned automatically are dropped
/// (so Places are laid out loosely), positions you chose yourself are kept if they still fit,
/// and the "already seen" markers are reset so the first look is quiet rather than a huge reveal.
enum IslandMigration {
    static let versionKey = "island.layoutVersion"
    static let current = 2

    static func run(_ context: ModelContext, defaults: UserDefaults = AppPreferences.defaults) {
        guard defaults.integer(forKey: versionKey) < current else { return }
        let placed = (try? context.fetch(FetchDescriptor<PlacedItem>())) ?? []
        for item in placed where !item.moved { context.delete(item) }
        let kept = placed.filter(\.moved)
        if !kept.isEmpty {
            let reads = (try? context.fetch(FetchDescriptor<ChapterRead>())) ?? []
            let chapters = reads.map { ($0.bookID, $0.chapterNumber, $0.date) }
            // A moved Place whose new (bigger or smaller) footprint now overlaps goes back to
            // automatic. Overlaps flag both Places, so they're added in reading order and the one
            // that causes an overlap is the one let go: the first keeps its spot.
            let firstRead = Dictionary(reads.map { ($0.bookID, $0.date) }, uniquingKeysWith: min)
            var placements: [String: IslandPlacement] = [:]
            for item in kept.sorted(by: { (firstRead[$0.key] ?? .distantFuture, $0.key) < (firstRead[$1.key] ?? .distantFuture, $1.key) }) {
                var trial = placements
                trial[item.key] = IslandPlacement(x: item.x, y: item.y, rotation: item.rotation, moved: true)
                let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library], placements: trial)
                if island.conflicts.contains(item.key) { context.delete(item) } else { placements = trial }
            }
        }
        try? context.save()
        defaults.set(-1, forKey: StorageKeys.gardenSeenChapters)
        defaults.removeObject(forKey: StorageKeys.islandProgressSeen)
        defaults.set(current, forKey: versionKey)
    }
}
