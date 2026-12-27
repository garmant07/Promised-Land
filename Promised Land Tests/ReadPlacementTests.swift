import CoreGraphics
import Foundation
import SwiftData
import Testing
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct ReadPlacementTests {
    private func memoryContainer() throws -> ModelContainer {
        try ModelContainer(for: Schema(AppSchema.models),
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func square(x: Int, y: Int, size: Int) -> Set<Island.Tile> {
        Set((y..<y + size).flatMap { row in
            (x..<x + size).map { Island.Tile(x: $0, y: row) }
        })
    }

    private func gap(from spot: (x: Int, y: Int), size: Int, to occupied: Set<Island.Tile>) -> Int? {
        let candidate = square(x: spot.x, y: spot.y, size: size)
        guard candidate.isDisjoint(with: occupied) else { return nil }
        let distances = candidate.flatMap { tile in
            occupied.map { other in abs(tile.x - other.x) + abs(tile.y - other.y) }
        }
        return distances.min().map { max(0, $0 - 1) }
    }

    private func edgeShare(from spot: (x: Int, y: Int), size: Int, occupied: Set<Island.Tile>) -> Int {
        let rows = (spot.y - 4...spot.y + size + 3).map { row in
            (spot.x..<spot.x + size).filter { occupied.contains(Island.Tile(x: $0, y: row)) }.count
        }
        let columns = (spot.x - 4...spot.x + size + 3).map { column in
            (spot.y..<spot.y + size).filter { occupied.contains(Island.Tile(x: column, y: $0)) }.count
        }
        return max(rows.max() ?? 0, columns.max() ?? 0)
    }

    @Test("Nearest core gap uses the existing Manhattan edge formula")
    func nearestCoreGapFormula() {
        let occupied = square(x: 0, y: 0, size: 5)
        #expect(IslandCoreGap.gap(from: (x: 5, y: 0), size: 5, to: occupied) == 0)
        #expect(IslandCoreGap.gap(from: (x: 6, y: 0), size: 5, to: occupied) == 1)
        #expect(IslandCoreGap.gap(from: (x: 10, y: 0), size: 5, to: occupied) == 5)
        #expect(IslandCoreGap.gap(from: (x: 11, y: 0), size: 5, to: occupied) == 6)
    }

    @Test("Nearest core gap covers Library and book footprints")
    func nearestCoreGapFootprints() {
        let library = square(x: 0, y: 0, size: 3)
        let book = square(x: 4, y: 0, size: 5)
        #expect(IslandCoreGap.gap(from: (x: 3, y: 0), size: 3, to: library) == 0)
        #expect(IslandCoreGap.gap(from: (x: 8, y: 0), size: 5, to: library) == 5)
        #expect(IslandCoreGap.gap(from: (x: 9, y: 0), size: 5, to: book) == 0)
    }

    @Test("Nearest core gap returns nil without another tile")
    func nearestCoreGapWithoutNeighbour() {
        #expect(IslandCoreGap.gap(from: (x: 0, y: 0), size: 5, to: []) == nil)
    }

    @Test("Nearest core gap uses Manhattan distance for diagonal cores")
    func nearestCoreGapDiagonal() {
        let occupied = square(x: 0, y: 0, size: 1)
        #expect(IslandCoreGap.gap(from: (x: 2, y: 2), size: 1, to: occupied) == 3)
    }

    @Test("Dragged draft gap flag is true above five and false at five")
    func draggedDraftGapFlag() {
        let sizes = ["genesis": 5, IslandPlacement.libraryKey: 3]
        let gapSixDraft = [
            "genesis": IslandPlacement(x: 0, y: 0),
            IslandPlacement.libraryKey: IslandPlacement(x: 11, y: 0)
        ]
        let gapFiveDraft = [
            "genesis": IslandPlacement(x: 0, y: 0),
            IslandPlacement.libraryKey: IslandPlacement(x: 10, y: 0)
        ]

        let gapSixFlag = IslandCoreGap.gap(for: "genesis", in: gapSixDraft, sizes: sizes).map { $0 > 5 } ?? false
        let gapFiveFlag = IslandCoreGap.gap(for: "genesis", in: gapFiveDraft, sizes: sizes).map { $0 > 5 } ?? false

        #expect(gapSixFlag)
        #expect(!gapFiveFlag)
    }

    @Test("Tidy-up saves a result even when its gap is beyond five cells")
    func tidyUpResultBeyondLimitIsSaved() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let placements = [
            "genesis": IslandPlacement(x: 0, y: 0, moved: true),
            IslandPlacement.libraryKey: IslandPlacement(x: 11, y: 0)
        ]
        let sizes = ["genesis": 5, IslandPlacement.libraryKey: 3]
        #expect(IslandCoreGap.gap(for: "genesis", in: placements, sizes: sizes) == 6)
        context.savePlacements(placements)
        let saved = try context.fetch(FetchDescriptor<PlacedItem>())
        #expect(saved.first { $0.key == "genesis" }?.x == 0)
        #expect(saved.first { $0.key == "genesis" }?.y == 0)
        #expect(saved.first { $0.key == IslandPlacement.libraryKey }?.x == 11)
    }

    @Test("New spots keep a one-to-three-cell gap")
    func gapRules() {
        let occupied = square(x: 0, y: 0, size: 5)
        let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 1)
        #expect(spot != nil)
        #expect(spot.flatMap { gap(from: $0, size: 5, to: occupied) }.map { (1...3).contains($0) } == true)
    }

    @Test("Close placements do not use zero-offset alignment")
    func sameLineRule() {
        let occupied = square(x: 0, y: 0, size: 5)
        guard let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 2),
              let distance = gap(from: spot, size: 5, to: occupied) else {
            Issue.record("expected a placement")
            return
        }
        if distance < 3 {
            #expect(spot.x != 0 && spot.y != 0)
        }
    }

    @Test("New spots share at least three edge cells")
    func edgeSharing() {
        let occupied = square(x: 0, y: 0, size: 5)
        guard let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 3) else {
            Issue.record("expected a placement")
            return
        }
        #expect(edgeShare(from: spot, size: 5, occupied: occupied) >= 3)
    }

    @Test("Saved occupied cores are not overlapped")
    func savedTilesAreOccupied() {
        let occupied = square(x: 0, y: 0, size: 5).union(square(x: 12, y: 0, size: 5))
        guard let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 4) else {
            Issue.record("expected a placement")
            return
        }
        #expect(square(x: spot.x, y: spot.y, size: 5).isDisjoint(with: occupied))
    }

    @Test("A seed makes placement repeatable")
    func seededPlacementRepeats() {
        let occupied = square(x: 0, y: 0, size: 5)
        let first = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 42)
        let second = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 42)
        #expect(first?.x == second?.x)
        #expect(first?.y == second?.y)
    }

    @Test("No spot is returned when no neighbour can share an edge")
    func noResult() {
        #expect(IslandPlacer.findSpot(occupied: [Island.Tile(x: 0, y: 0)], footprintSize: 5, seed: 5) == nil)
    }

    @Test("The first counted chapter saves one tile and later chapters do not duplicate it")
    func firstReadCreatesOneSavedTile() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        context.recordRead("genesis", 1, checked: true)
        context.placeBookIfNeeded("genesis", seed: 11)
        let first = try #require(try context.fetch(FetchDescriptor<PlacedItem>()).first { $0.key == "genesis" })
        let position = (first.x, first.y)

        context.recordRead("genesis", 2, checked: true)
        context.placeBookIfNeeded("genesis", seed: 12)
        let items = try context.fetch(FetchDescriptor<PlacedItem>()).filter { $0.key == "genesis" }
        #expect(items.count == 1)
        #expect(items[0].x == position.0)
        #expect(items[0].y == position.1)
    }

    private func plotSnapshot(_ context: ModelContext) throws -> [String] {
        try context.fetch(FetchDescriptor<PlacedItem>()).map {
            "\($0.persistentModelID) \($0.key) \($0.x) \($0.y) \($0.rotation) \($0.moved) \($0.date.timeIntervalSince1970)"
        }.sorted()
    }

    @Test("Repair frees a decoration under a grown Library and leaves its neighbour alone")
    func repairLibrary() throws {
        try checkFeatureRepair(completed: false)
    }

    @Test("Repair frees a decoration under the throne after Bible completion")
    func repairThrone() throws {
        try checkFeatureRepair(completed: true)
    }

    private func checkFeatureRepair(completed: Bool) throws {
        let container = try memoryContainer()
        defer { withExtendedLifetime(container) {} }
        let context = container.mainContext
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        for book in BibleCatalog.books where completed || book.id == "john" {
            for chapter in 1...book.chapterCount {
                context.insert(ChapterRead(bookID: book.id, chapterNumber: chapter))
            }
        }
        try context.save()
        // Establish saved book positions before enabling the one-time repair.
        IslandBackfill.run(context, defaults: defaults)
        let before = try plotSnapshot(context)
        let plots = try context.fetch(FetchDescriptor<PlacedItem>())
        let reads = try context.fetch(FetchDescriptor<ChapterRead>())
        let home = Island.build(chapters: reads.map { ($0.bookID, $0.chapterNumber, $0.date) },
                                quizzes: [], verses: [], features: completed ? [.library, .throne] : [.library],
                                placements: Dictionary(uniqueKeysWithValues: plots.map {
                                    ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation))
                                }))
        let library = try #require(home.library)
        #expect(library.size > LibraryStage.hut.size)
        let throne = home.items.first { $0.kind == .throne }?.footprint
        let rect = try #require(completed ? throne : library.rect)
        let origin = CGPoint(x: floor(rect.midX) + 0.5, y: floor(rect.midY) + 0.5)
        #expect(rect.contains(origin))
        let open = home.tiles.map { CGPoint(x: Double($0.x) + 0.5, y: Double($0.y) + 0.5) }
            .filter { point in
                throne?.contains(point) != true && !home.allPlots.contains { $0.rect.contains(point) }
            }
        let beside = try #require(open.first { library.rect.insetBy(dx: -1, dy: -1).contains($0) })
        let hidden = PlacedExtra(kind: .bench, x: origin.x, y: origin.y)
        let safe = PlacedExtra(kind: .lamp, x: beside.x, y: beside.y)
        context.insert(hidden)
        context.insert(safe)
        try context.save()
        defaults.set(IslandMigration.current, forKey: IslandMigration.versionKey)
        func distance(_ point: CGPoint) -> CGFloat {
            hypot(point.x - origin.x, point.y - origin.y)
        }
        let nearest = try #require(open.filter { $0 != beside }.map(distance).min())
        var first: CGPoint?
        for _ in 0..<2 {
            IslandBackfill.run(context, defaults: defaults)
            #expect(defaults.bool(forKey: IslandBackfill.repairKey))
            let fresh = ModelContext(container)
            let rows = try fresh.fetch(FetchDescriptor<PlacedExtra>())
            let bench = try #require(rows.first { $0.uid == hidden.uid })
            let lamp = try #require(rows.first { $0.uid == safe.uid })
            let point = CGPoint(x: bench.x, y: bench.y)
            #expect(open.contains(point) && point != beside)
            #expect(distance(point) == nearest)
            #expect(CGPoint(x: lamp.x, y: lamp.y) == beside)
            #expect(try plotSnapshot(fresh) == before)
            if let first { #expect(point == first) }
            first = point
        }
    }

    @Test("Launch repairs stranded decorations once and keeps reads and saved plots")
    func repairExtras() throws {
        let container = try memoryContainer()
        defer { withExtendedLifetime(container) {} }
        let context = container.mainContext
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        for chapter in 1...12 { context.insert(ChapterRead(bookID: "john", chapterNumber: chapter)) }
        context.insert(ChapterRead(bookID: "jonah", chapterNumber: 1))
        context.insert(PlacedItem(key: "jonah", x: 4, y: -2, rotation: 2, moved: true))
        context.insert(PlacedItem(key: "john", x: -11, y: -4, rotation: 1))
        let stranded = PlacedExtra(kind: .bench, x: 10.5, y: -2.5, rotation: 3)
        let other = PlacedExtra(kind: .lamp, x: 11.5, y: -2.5)
        let safe = PlacedExtra(kind: .tree, x: 9.5, y: -2.5)
        // The repair assigns contested cells in saved ID order.
        stranded.uid = "a"
        other.uid = "b"
        safe.uid = "c"
        for row in [stranded, other, safe] { context.insert(row) }
        try context.save()
        let before = try plotSnapshot(context)
        IslandBackfill.run(context, defaults: defaults)
        #expect(!defaults.bool(forKey: IslandBackfill.repairKey))
        #expect(stranded.x == 10.5)
        defaults.set(IslandMigration.current, forKey: IslandMigration.versionKey)
        IslandBackfill.run(context, defaults: defaults)
        #expect(defaults.bool(forKey: IslandBackfill.repairKey))
        #expect(safe.x == 9.5 && safe.y == -2.5)
        #expect(stranded.x == 9.5 && stranded.y == -1.5 && stranded.rotation == 3)
        #expect(other.x == 9.5 && other.y == -0.5)
        let positions = [stranded, other, safe].map { CGPoint(x: $0.x, y: $0.y) }
        #expect(Set(positions).count == 3)
        IslandBackfill.run(context, defaults: defaults)
        #expect([stranded, other, safe].map { CGPoint(x: $0.x, y: $0.y) } == positions)
        let fresh = ModelContext(container)
        let rows = try fresh.fetch(FetchDescriptor<PlacedExtra>())
        let reads = try fresh.fetch(FetchDescriptor<ChapterRead>())
        #expect(rows.count == 3 && reads.count == 13)
        let plots = try fresh.fetch(FetchDescriptor<PlacedItem>())
        let placements = Dictionary(uniqueKeysWithValues: plots.map {
            ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation, moved: $0.moved))
        })
        let built = Island.build(chapters: reads.map { ($0.bookID, $0.chapterNumber, $0.date) },
                                 quizzes: [], verses: [], features: [.library], placements: placements,
                                 extras: rows.map { PlacedExtraInfo(id: $0.uid, kind: .tree, x: $0.x, y: $0.y) })
        #expect((built.library?.size ?? 0) > LibraryStage.hut.size)
        #expect(built.conflicts.isEmpty)
        #expect(try plotSnapshot(context) == before)
    }

    @Test("Backfill saves missing books in read order and is idempotent")
    func backfillIsIdempotent() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        context.insert(ChapterRead(bookID: "genesis", chapterNumber: 1, date: Date(timeIntervalSince1970: 1)))
        context.insert(ChapterRead(bookID: "exodus", chapterNumber: 1, date: Date(timeIntervalSince1970: 2)))
        context.insert(ChapterRead(bookID: "leviticus", chapterNumber: 1, date: Date(timeIntervalSince1970: 3)))
        context.insert(PlacedItem(key: "exodus", x: 100, y: 101, moved: true))
        try context.save()

        IslandBackfill.run(context)
        let first = try context.fetch(FetchDescriptor<PlacedItem>()).sorted { $0.key < $1.key }
        #expect(first.map(\.key) == ["exodus", "genesis", "leviticus"])
        #expect(first.first(where: { $0.key == "exodus" }).map { ($0.x, $0.y) }.map { $0.0 } == 100)
        let snapshot = first.map { ($0.key, $0.x, $0.y) }

        IslandBackfill.run(context)
        let second = try context.fetch(FetchDescriptor<PlacedItem>()).sorted { $0.key < $1.key }
        #expect(second.map { ($0.key, $0.x, $0.y) }.map { $0.0 } == snapshot.map(\.0))
        #expect(second.map { ($0.key, $0.x, $0.y) }.map { $0.1 } == snapshot.map(\.1))
        #expect(second.map { ($0.key, $0.x, $0.y) }.map { $0.2 } == snapshot.map(\.2))
    }
}
