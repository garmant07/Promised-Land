import SwiftUI

// MARK: - Model

/// The home island. Every book you read founds ONE Place (see PlaceData.swift) that grows with
/// every chapter: new buildings, wider fields, more homes. Rereads make Places richer. Passing a
/// book's quiz raises a banner, and memorising its verse lights a lantern or grows a fruit tree.
/// Places sit loosely around a central
/// plaza (the starting square and the Library), joined by dirt roads (see IslandPlacer).
/// Everything is worked out from the reading history, so the island never changes on its own.
struct Island: Equatable {
    nonisolated struct Tile: Hashable, Sendable {
        let x: Int
        let y: Int
        var colour: LandColour = .sand

        static func == (lhs: Tile, rhs: Tile) -> Bool { lhs.x == rhs.x && lhs.y == rhs.y }

        func hash(into hasher: inout Hasher) {
            hasher.combine(x)
            hasher.combine(y)
        }
    }

    enum Kind: Hashable {
        /// One growth piece of a book's Place.
        case piece(PieceKind)
        /// Extra flowers and greenery in a Place whose pieces are all full.
        case flourish
        /// A quiz banner, or a verse's lantern or fruit tree.
        case reward(RewardKind)
        /// The Library: the reading hub, always on the island.
        case library
        /// The throne room: appears at the far edge once the whole Bible is read.
        case throne
        case starter
        /// A decoration you placed in edit mode.
        case extra(ExtraKind)

        /// Tall things are redrawn in front of a character walking behind them.
        var isTall: Bool {
            switch self {
            case .piece(let k): ![.soil, .garden, .field, .flowers, .flock, .river, .dock, .threshingFloor, .crowd, .nets].contains(k)
            case .flourish: false
            case .extra(let k): k.isTall
            default: true
            }
        }
    }

    /// What put an item on the island, so tapping it can explain itself.
    enum Source: Equatable {
        /// A piece of a book's Place (its index in the Place's spec).
        case place(book: String, piece: Int)
        case flourish(book: String)
        case quiz(book: String)
        case verse(book: String)
        case feature(Feature)
        /// A placed extra (its stored id).
        case extra(String)

        var bookID: String? {
            switch self {
            case .place(let b, _), .flourish(let b), .quiz(let b), .verse(let b): b
            case .feature, .extra: nil
            }
        }

        var isPlace: Bool {
            switch self {
            case .place, .flourish: true
            default: false
            }
        }
    }

    /// Feature buildings: features unlock as buildings on the island.
    enum Feature: String, CaseIterable {
        case library, throne, starter
    }

    struct Item: Equatable {
        let kind: Kind
        let gx: CGFloat
        let gy: CGFloat
        let seed: Int
        var source: Source = .feature(.library)
        /// The patch of ground it stands on, in grid units (for hit testing).
        var footprint: CGRect = .zero
        /// For Place pieces: distinct chapters read of the book, out of its chapters.
        var progress = 0
        var total = 0
        /// Place pieces: the Place's richness (1–5, from rereads).
        var level = 0
        /// Quarter turns of its Place (set in edit mode).
        var turned = 0
        /// Growable pieces: how far grown (1…cap); flourish: how many flowers.
        var growth: CGFloat = 0
        var cap = 1
        /// The Place's side in tiles (art scales with it).
        var span: CGFloat = 3
        /// Dock orientation (0 +y, 1 +x, 2 −y, 3 −x), for docks and boats.
        var facing = 1
        /// The Library: its small touches, one bit per `LibraryTouch` (in `allCases` order).
        var libraryTouches = 0
    }

    /// A Place's square of land (size × size tiles from x, y).
    struct Plot: Equatable {
        /// A book id, or `IslandPlacement.libraryKey`.
        let bookID: String
        let x: Int, y: Int, size: Int
        var rotation = 0
        var centre: CGPoint { CGPoint(x: CGFloat(x) + CGFloat(size) / 2, y: CGFloat(y) + CGFloat(size) / 2) }
        var rect: CGRect { CGRect(x: x, y: y, width: size, height: size) }
    }

    let tiles: [Tile]
    let items: [Item]
    var plots: [Plot] = []
    var boatTurns: [String: Int] = [:]
    /// The Library's spot.
    var library: Plot?
    /// The roads between the Library, the starting square and every Place (tile builder rules,
    /// `PathPlanner`), worked out once per build.
    var routes: [Road] = []
    /// Plots placed on top of (or too close to) another: only while editing.
    var conflicts: Set<String> = []
    /// Each Place's growth, by book (for reveals and cards).
    var growth: [String: PlaceGrowth] = [:]
    /// When each complete Place was completed (its produce counts from then).
    var completed: [String: Date] = [:]
    /// Identifies this exact island (0 = not built from history: drawn without caching).
    var signature = 0
    /// How grown the Library is (from volumes read and journal notes).
    var libraryGrowth = LibraryGrowth.empty
    /// The Library's first tile (the hut's corner): where it's anchored as it grows.
    var libraryHut: Tile?
    /// One-cell links where a boxed-in tile meets a neighbour (nobody walks these).
    var gapLinks: [GapLink] = []
    /// The roads' shape in grid units (`PathPlanner.pieces`), drawn as one shape.
    var roadPieces: [CGRect] = []

    /// A road's cells, from one tile's entry to the other's (or, for a join, to the cell beside
    /// the road it meets). Ends are plot keys, or `starterKey` for the starting square.
    struct Road: Equatable {
        let cells: [Tile]
        let from: String
        /// Nil for a join.
        let to: String?
    }

    /// A boxed-in tile linked to its neighbour at the neighbour's entry `cell`: a one-cell road
    /// there, or (when `shared`) the end of a road already there.
    struct GapLink: Equatable {
        let cell: Tile
        let owner: String
        let tile: String
        let shared: Bool
    }

    /// The starting square's key in saved placements, routes and edit mode.
    static let starterKey = "feature:starter"

    /// Every road's cells, roads and joins alike.
    var roads: [[Tile]] { routes.map(\.cells) }

    static func == (a: Island, b: Island) -> Bool {
        a.signature == b.signature && a.signature != 0 ? true
            : a.tiles == b.tiles && a.items == b.items && a.plots == b.plots && a.library == b.library
                && a.routes == b.routes && a.gapLinks == b.gapLinks && a.conflicts == b.conflicts && a.growth == b.growth
                && a.completed == b.completed && a.libraryGrowth == b.libraryGrowth && a.libraryHut == b.libraryHut
    }

    /// Every plot's current place (the starter, books and the Library), for edit mode.
    var placements: [String: IslandPlacement] {
        var out: [String: IslandPlacement] = [:]
        for p in allPlots { out[p.bookID] = IslandPlacement(x: p.x, y: p.y, rotation: p.rotation) }
        // The Library is placed by its hut (it grows from there).
        if let library, let hut = libraryHut {
            out[library.bookID] = IslandPlacement(x: hut.x, y: hut.y, rotation: library.rotation)
        }
        return out
    }

    /// The starter, book Places and the Library. The starter is not a book Place.
    var allPlots: [Plot] { [starterPlot] + plots + [library].compactMap { $0 } }

    var hasFilledStarter: Bool { items.contains { $0.source == .feature(.starter) } }

    var starterPlot: Plot { startingSquare ?? Plot(bookID: Self.starterKey, x: IslandPlacer.start.x, y: IslandPlacer.start.y,
                                                   size: IslandPlacer.start.size) }

    /// The one starter rectangle used by land, edit mode, roads and the player.
    var startingSquare: Plot?

    static let empty = Island.build(chapters: [], quizzes: [], verses: [])

    /// Index of the feature building's item, if it's on the island.
    func index(of feature: Feature) -> Int? {
        items.firstIndex { $0.source == .feature(feature) }
    }

    /// The first (founding) item of a book's Place.
    func placeIndex(_ bookID: String) -> Int? {
        items.firstIndex { if case .place(bookID, _) = $0.source { true } else { false } }
    }

    // MARK: Building

    private static var memo: (key: Int, island: Island)?

    /// - Parameters:
    ///   - chapters: every read.
    ///   - started: books opened (kept for callers; a Place is founded by its first read chapter).
    ///   - quizzes: first pass of each book's quiz.
    ///   - verses: memorised verses.
    ///   - unchecked: reads still waiting for their reading check (they don't build yet).
    ///   - richnessOverride: DEBUG preview: show every Place at this richness.
    ///   - journalNotes: journal entries and reflections (they grow the Library).
    ///   - libraryAvoid: the places the Library grows around (edit mode passes the saved ones).
    static func build(chapters: [(book: String, chapter: Int, date: Date)],
                      started: [(book: String, date: Date)] = [],
                      quizzes: [(book: String, date: Date)],
                      verses: [(book: String, date: Date)],
                      features: Set<Feature> = [],
                      placements: [String: IslandPlacement] = [:],
                      unchecked: [(book: String, chapter: Int)] = [],
                      extras: [PlacedExtraInfo] = [],
                      richnessOverride: Int? = nil,
                      journalNotes: Int = 0,
                      libraryAvoid: [String: IslandPlacement]? = nil,
                      forcePsalmsTile: Bool = false) -> Island {
        var hasher = Hasher()
        hasher.combine(LandColourRules.version)
        for r in chapters { hasher.combine(r.book); hasher.combine(r.chapter); hasher.combine(r.date) }
        hasher.combine(-2)
        for q in quizzes { hasher.combine(q.book); hasher.combine(q.date) }
        hasher.combine(-3)
        for v in verses { hasher.combine(v.book); hasher.combine(v.date) }
        hasher.combine(features.map(\.rawValue).sorted())
        for (k, p) in placements.sorted(by: { $0.key < $1.key }) {
            hasher.combine(k); hasher.combine(p.x); hasher.combine(p.y); hasher.combine(p.moved)
        }
        hasher.combine(-4)
        for u in unchecked { hasher.combine(u.book); hasher.combine(u.chapter) }
        for e in extras {
            hasher.combine(e.id); hasher.combine(e.kind); hasher.combine(e.x); hasher.combine(e.y)
        }
        hasher.combine(richnessOverride)
        hasher.combine(journalNotes)
        hasher.combine(forcePsalmsTile)
        if let libraryAvoid {
            for (k, p) in libraryAvoid.sorted(by: { $0.key < $1.key }) {
                hasher.combine(k); hasher.combine(p.x); hasher.combine(p.y); hasher.combine(p.moved)
            }
        }
        let key = hasher.finalize()
        if let memo, memo.key == key { return memo.island }
        var island = make(chapters: chapters, quizzes: quizzes, verses: verses, features: features,
                          placements: placements, unchecked: unchecked, extras: extras, richnessOverride: richnessOverride,
                          journalNotes: journalNotes, libraryAvoid: libraryAvoid, forcePsalmsTile: forcePsalmsTile)
        island.signature = key == 0 ? 1 : key
        memo = (key, island)
        return island
    }

    private static func make(chapters: [(book: String, chapter: Int, date: Date)],
                             quizzes: [(book: String, date: Date)],
                             verses: [(book: String, date: Date)],
                             features: Set<Feature>,
                             placements: [String: IslandPlacement],
                             unchecked: [(book: String, chapter: Int)],
                             extras: [PlacedExtraInfo],
                             richnessOverride: Int?,
                             journalNotes: Int,
                             libraryAvoid: [String: IslandPlacement]?,
                             forcePsalmsTile: Bool) -> Island {
        let reads = ReadTally(chapters: chapters, unchecked: unchecked)
        let quizDate = Dictionary(quizzes.map { ($0.book, $0.date) }, uniquingKeysWith: min)
        let verseDate = Dictionary(verses.map { ($0.book, $0.date) }, uniquingKeysWith: min)
        let psalmOneRead = reads.checkedChapters["psalms"]?.contains(1) == true
        let savedPsalms = placements["psalms"] != nil
        let hasOtherPsalm = reads.checkedChapters["psalms"]?.contains(where: { $0 != 1 }) == true
        let showPsalms = forcePsalmsTile || hasOtherPsalm || savedPsalms
        let keys = reads.booksInOrder.filter { $0 != "psalms" || showPsalms }
        let starterFilled = psalmOneRead && starterCellsAreFree(libraryAvoid ?? placements, size: IslandPlacer.starterAreaSize)
        let starterOrigin = IslandPlacer.starterOrigin(placements)
        let shownStarterSize = starterFilled ? IslandPlacer.starterAreaSize : IslandPlacer.start.size

        let libraryGrowth = LibraryGrowth(volumes: reads.distinct.values.reduce(0, +), notes: journalNotes)
        let earnedStage = features.contains(.library) ? libraryGrowth.stage : .hut
        let libraryPlacement = placements[IslandPlacement.libraryKey]
        let hut = libraryPlacement.map { (x: $0.x, y: $0.y) } ?? (x: IslandPlacer.library.x, y: IslandPlacer.library.y)
        // Edit mode passes an empty libraryAvoid while a draft drop is being checked. The draft
        // is not saved, so it must remain a conflict rather than shrinking the displayed Library.
        let growthPlacements = libraryAvoid ?? placements
        let movedBooks = growthPlacements.compactMap { key, placement -> (x: Int, y: Int, size: Int)? in
            guard key != IslandPlacement.libraryKey, placement.moved,
                  let size = IslandPlacer.size(of: key) else { return nil }
            return (placement.x, placement.y, size)
        }
        let stage = LibraryFootprint.cappedStage(earnedStage, hutX: hut.x, hutY: hut.y, movedBooks: movedBooks)
        // Where everything stood around the hut: as the Library grows, only the Places in its
        // way move (to the nearest free spot outward), so the island never reshuffles.
        var before: [String: (x: Int, y: Int)] = [:]
        if stage != .hut {
            var first = IslandPlacer(placements: placements, keys: keys)
            for key in keys where placements[key] == nil {
                guard let size = IslandPlacer.size(of: key) else { continue }
                let book = BibleCatalog.book(id: key)
                guard let plot = first.place(key, size: size, testament: book?.testament ?? .old) else { continue }
                before[key] = (plot.x, plot.y)
            }
        }
        // Normal rebuilds keep the historic 2 × 2 automatic layout. Edit-mode drafts use the
        // filled footprint for conflict checking, while new saved Places reserve it in
        // `placeBookIfNeeded`.
        var placer = IslandPlacer(placements: placements, keys: keys, library: stage, libraryAvoid: libraryAvoid,
                                  shownStarterSize: shownStarterSize)
        var plots: [Plot] = []
        var items: [Item] = []
        var growths: [String: PlaceGrowth] = [:]
        for key in keys {
            guard let book = BibleCatalog.book(id: key) else { continue }
            let spec = PlaceData.spec(for: key)
            guard let plot = placer.place(key, size: spec.size, testament: book.testament,
                                         preferred: before[key]) else { continue }
            plots.append(plot)
            let n = reads.distinct[key] ?? 0
            let growth = PlaceGrowth.after(n, spec: spec, chapters: book.chapterCount)
            growths[key] = growth
            let richness = richnessOverride ?? PlaceGrowth.richness(totalReads: reads.total[key] ?? 0, chapters: book.chapterCount)
            items += placeItems(spec, plot: plot, growth: growth, progress: n, total: book.chapterCount, richness: richness)
            let s = CGFloat(plot.size)
            if quizDate[key] != nil {
                items.append(rewardItem(.reward(RewardData.quiz), at: CGPoint(x: 0.1, y: 0.92), plot: plot, span: s,
                                        source: .quiz(book: key)))
            }
            if verseDate[key] != nil {
                items.append(rewardItem(.reward(RewardData.verse(for: key)), at: CGPoint(x: 0.92, y: 0.1), plot: plot, span: s,
                                        source: .verse(book: key)))
            }
        }
        var library: Plot?
        if features.contains(.library) {
            let plot = placer.libraryPlot
            library = plot
            // First in the list, so things added later are always at the end.
            var item = Self.featureItem(.library, at: plot)
            // The stage it shows: the one earned, or a size smaller if boxed in by things you moved.
            let shown = LibraryStage.allCases.last { $0 <= stage && $0.size <= plot.size } ?? .hut
            item.growth = CGFloat(shown.rawValue + 1)
            item.level = libraryGrowth.touches.count
            item.span = CGFloat(plot.size)
            item.libraryTouches = libraryGrowth.touches.reduce(0) { $0 | (1 << (LibraryTouch.allCases.firstIndex(of: $1) ?? 0)) }
            items.insert(item, at: 0)
        }
        var throne: Plot?
        if features.contains(.throne) {
            let plot = placer.placeThrone()
            throne = plot
            let c = plot.centre
            items.insert(Item(kind: .throne, gx: c.x, gy: c.y, seed: 1, source: .feature(.throne),
                              footprint: CGRect(x: c.x - 0.95, y: c.y - 0.95, width: 1.9, height: 1.9)), at: 0)
        }
        if starterFilled {
            let plot = Plot(bookID: Self.starterKey, x: starterOrigin.x, y: starterOrigin.y, size: shownStarterSize)
            items.append(Item(kind: .starter, gx: plot.centre.x, gy: plot.centre.y, seed: hash(Self.starterKey),
                              source: .feature(.starter), footprint: plot.rect.insetBy(dx: 0.05, dy: 0.05)))
        }
        let tiles = placer.tiles(features: features)
        let land = Set(tiles)
        func coreCells(_ plot: Island.Plot) -> Set<Tile> {
            Set((plot.y..<(plot.y + plot.size)).flatMap { y in
                (plot.x..<(plot.x + plot.size)).map { x in Tile(x: x, y: y) }
            })
        }
        func skirtCells(_ plot: Island.Plot) -> Set<Tile> {
            let expanded = Set((plot.y - 1...plot.y + plot.size).flatMap { y in
                (plot.x - 1...plot.x + plot.size).map { x in Tile(x: x, y: y) }
            })
            return expanded.subtracting(coreCells(plot))
        }
        let starterPlot = Plot(bookID: Self.starterKey, x: starterOrigin.x, y: starterOrigin.y, size: shownStarterSize)
        var grassCells = Set((starterPlot.y..<(starterPlot.y + starterPlot.size)).flatMap { y in
            (starterPlot.x..<(starterPlot.x + starterPlot.size)).map { Tile(x: $0, y: y) }
        })
        var sandCells: Set<Tile> = []
        var grassSkirt: Set<Tile> = []
        var sandSkirt: Set<Tile> = []
        for plot in plots {
            if PlaceData.spec(for: plot.bookID).biome == .grass {
                grassCells.formUnion(coreCells(plot))
                grassSkirt.formUnion(skirtCells(plot))
            } else {
                sandCells.formUnion(coreCells(plot))
                sandSkirt.formUnion(skirtCells(plot))
            }
        }
        if let library {
            grassCells.formUnion(coreCells(library))
            grassSkirt.formUnion(skirtCells(library))
        }
        let resolvedColours = LandColourRules.resolve(land: land, grass: grassCells, sand: sandCells,
                                                       grassSkirt: grassSkirt, sandSkirt: sandSkirt)
        let colouredTiles = tiles.map { tile -> Tile in
            var tile = tile
            tile.colour = resolvedColours[tile] ?? .sand
            return tile
        }
        let plan = roadPlan(plots: plots, library: library, throne: throne, land: land,
                            start: (starterPlot.x, starterPlot.y, starterPlot.size), starterSize: starterPlot.size)
        var conflicts = placer.conflicts
        for extra in extras {
            // An extra must stand on open land: not in the sea, not inside a Place.
            let tile = Tile(x: Int(floor(extra.x)), y: Int(floor(extra.y)))
            let starterCells = starterPlot.rect.contains(CGPoint(x: CGFloat(tile.x) + 0.5, y: CGFloat(tile.y) + 0.5))
            if !land.contains(tile) || placer.blocked.contains(tile) || (starterFilled && starterCells) {
                conflicts.insert("extra:\(extra.id)")
            }
            items.append(Item(kind: .extra(extra.kind), gx: extra.x, gy: extra.y, seed: hash(extra.id), source: .extra(extra.id),
                              footprint: CGRect(x: extra.x - 0.3, y: extra.y - 0.3, width: 0.6, height: 0.6), turned: 0))
        }
        var island = Island(tiles: colouredTiles, items: items, plots: plots, library: library,
                            conflicts: conflicts, growth: growths, completed: reads.completed)
        island.startingSquare = starterPlot
        island.boatTurns = VillagerData.boatTurns(plots: plots, land: land)
        island.libraryGrowth = libraryGrowth
        island.libraryHut = library.map { _ in Tile(x: placer.libraryHut.x, y: placer.libraryHut.y) }
        island.setRoads(plan)
        return island
    }

    static func starterIsFilled(chapters: [(book: String, chapter: Int, date: Date)],
                                unchecked: [(book: String, chapter: Int)] = [],
                                placements: [String: IslandPlacement]) -> Bool {
        let tally = ReadTally(chapters: chapters, unchecked: unchecked)
        return tally.checkedChapters["psalms"]?.contains(1) == true
            && starterCellsAreFree(placements, size: IslandPlacer.starterAreaSize)
    }

    static func starterCellsAreFree(_ placements: [String: IslandPlacement], size: Int) -> Bool {
        let starter = IslandPlacer.starterOrigin(placements)
        let newCells = Set((starter.y..<(starter.y + size)).flatMap { y in
            (starter.x..<(starter.x + size)).map { Tile(x: $0, y: y) }
        })
        return placements.allSatisfy { key, placement in
            if key == Island.starterKey { return true }
            let size = key == IslandPlacement.libraryKey ? LibraryStage.hut.size : (IslandPlacer.size(of: key) ?? 0)
            guard size > 0 else { return true }
            let cells = Set((placement.y..<(placement.y + size)).flatMap { y in
                (placement.x..<(placement.x + size)).map { Tile(x: $0, y: y) }
            })
            return cells.isDisjoint(with: newCells)
        }
    }

    static func placementsAfterTidyUp(_ placements: [String: IslandPlacement], keepLegacyPsalms: Bool) -> [String: IslandPlacement] {
        placements.filter { $0.value.moved || (keepLegacyPsalms && $0.key == "psalms") }
    }

    /// One Place on its own patch of land (for its inside page and share card).
    static func single(bookID: String, distinct: Int, totalReads: Int) -> Island {
        guard let book = BibleCatalog.book(id: bookID) else { return Island(tiles: [], items: []) }
        let spec = PlaceData.spec(for: bookID)
        let plot = Plot(bookID: bookID, x: 0, y: 0, size: spec.size)
        let growth = PlaceGrowth.after(distinct, spec: spec, chapters: book.chapterCount)
        let items = placeItems(spec, plot: plot, growth: growth, progress: distinct, total: book.chapterCount,
                               richness: PlaceGrowth.richness(totalReads: totalReads, chapters: book.chapterCount))
        var tiles: [Tile] = []
        for ty in -1...spec.size { for tx in -1...spec.size { tiles.append(Tile(x: tx, y: ty)) } }
        let land = Set(tiles)
        let core = Set((0..<spec.size).flatMap { y in (0..<spec.size).map { x in Tile(x: x, y: y) } })
        let skirt = land.subtracting(core)
        let colours = LandColourRules.resolve(land: land, grass: spec.biome == .grass ? core : [],
                                               sand: spec.biome == .sand ? core : [],
                                               grassSkirt: spec.biome == .grass ? skirt : [],
                                               sandSkirt: spec.biome == .sand ? skirt : [])
        let colouredTiles = tiles.map { tile -> Tile in
            var tile = tile
            tile.colour = colours[tile] ?? .sand
            return tile
        }
        return Island(tiles: colouredTiles, items: items, plots: [plot], boatTurns: VillagerData.boatTurns(plots: [plot], land: land), growth: [bookID: growth])
    }

    /// Where a piece stands, as a grid point in the fixed footprint orientation.
    static func position(_ spot: Spot, in plot: Plot) -> CGPoint {
        let s = CGFloat(plot.size)
        let f = spot.fraction
        return CGPoint(x: CGFloat(plot.x) + CGFloat(f.x) * s, y: CGFloat(plot.y) + CGFloat(f.y) * s)
    }

    private static func placeItems(_ spec: PlaceSpec, plot: Plot, growth: PlaceGrowth, progress: Int, total: Int,
                                   richness: Int) -> [Item] {
        var out: [Item] = []
        let s = CGFloat(plot.size)
        if SceneSystem.isSceneBook(spec.bookID) {
            guard growth.isFounded else { return out }
            let c = plot.centre
            return [Item(kind: .piece(.soil), gx: c.x, gy: c.y, seed: hash("\(spec.bookID)-scene"),
                         source: .place(book: spec.bookID, piece: 0),
                         footprint: plot.rect.insetBy(dx: 0.1, dy: 0.1),
                         progress: progress, total: total, level: max(1, richness), turned: 0,
                         growth: CGFloat(progress), cap: total, span: s)]
        }
        for (i, piece) in spec.pieces.enumerated() {
            guard let g = growth.pieces[i] else { continue }
            let p = position(piece.spot, in: plot)
            let half = PlaceArt.groundRadius(piece.kind, span: s)
            var item = Item(kind: .piece(piece.kind), gx: p.x, gy: p.y, seed: hash("\(spec.bookID)-\(i)"),
                            source: .place(book: spec.bookID, piece: i),
                            footprint: CGRect(x: p.x - half, y: p.y - half, width: 2 * half, height: 2 * half),
                            progress: progress, total: total, level: max(1, richness), turned: 0)
            item.growth = CGFloat(g)
            item.cap = piece.cap
            item.span = s
            out.append(item)
        }
        if growth.flourish > 0 {
            let c = plot.centre
            var item = Item(kind: .flourish, gx: c.x, gy: c.y, seed: hash("\(spec.bookID)-flourish"), source: .flourish(book: spec.bookID),
                            footprint: .zero, progress: progress, total: total, level: max(1, richness), turned: 0)
            item.growth = CGFloat(min(PlaceGrowth.flourishCap, growth.flourish))
            item.span = s
            out.append(item)
        }
        return out
    }

    private static func rewardItem(_ kind: Kind, at f: CGPoint, plot: Plot, span: CGFloat, source: Source) -> Item {
        let p = CGPoint(x: CGFloat(plot.x) + f.x * span, y: CGFloat(plot.y) + f.y * span)
        return Item(kind: kind, gx: p.x, gy: p.y, seed: hash("\(source)"), source: source,
                    footprint: CGRect(x: p.x - 0.2, y: p.y - 0.2, width: 0.4, height: 0.4), turned: 0)
    }

    static func featureItem(_ feature: Feature, at plot: Plot) -> Item {
        let centre = plot.centre
        let half = CGFloat(plot.size) / 2 - 0.05
        return Item(kind: .library, gx: centre.x, gy: centre.y, seed: 0, source: .feature(feature),
                    footprint: CGRect(x: centre.x - half, y: centre.y - half, width: 2 * half, height: 2 * half), turned: 0)
    }

    static func hash(_ s: String) -> Int {
        Int(s.unicodeScalars.reduce(UInt64(1469598103934665603)) { ($0 ^ UInt64($1.value)) &* 1099511628211 } & 0xFFFFFF)
    }

    static func unit(_ seed: Int, _ salt: Int) -> CGFloat {
        CGFloat(Noise.hash(seed, salt, seed: 5))
    }
}

/// Counts the reads that build Places: only checked reads count, and only real chapters.
struct ReadTally {
    /// Distinct checked chapters per book.
    var distinct: [String: Int] = [:]
    /// Every checked read per book (rereads included).
    var total: [String: Int] = [:]
    /// Books in the order their Place was founded (first checked read), canon order breaking ties.
    var booksInOrder: [String] = []
    /// The date each Place was founded and the date it was completed (if it has been).
    var founded: [String: Date] = [:]
    var completed: [String: Date] = [:]
    var checkedChapters: [String: Set<Int>] = [:]

    init(chapters: [(book: String, chapter: Int, date: Date)], unchecked: [(book: String, chapter: Int)],
         dailyRuleStart: Date = DailyReadRule.firstRun) {
        var waiting: [String: Int] = [:]
        for u in unchecked { waiting["\(u.book)#\(u.chapter)", default: 0] += 1 }
        var seen: [String: Set<Int>] = [:]
        let order = Dictionary(uniqueKeysWithValues: BibleCatalog.books.enumerated().map { ($1.id, $0) })
        var eligible: [(book: String, chapter: Int, date: Date)] = []
        for read in chapters.sorted(by: { ($0.date, order[$0.book] ?? 0, $0.chapter) < ($1.date, order[$1.book] ?? 0, $1.chapter) }) {
            guard let book = BibleCatalog.book(id: read.book), book.chapterNumbers.contains(read.chapter) else { continue }
            let key = "\(read.book)#\(read.chapter)"
            // The newest reads of a chapter are the unchecked ones; skip that many from the end.
            if let w = waiting[key], w > 0, isAmongLatest(read, unchecked: w, in: chapters) { continue }
            eligible.append(read)
            checkedChapters[read.book, default: []].insert(read.chapter)
            if seen[read.book, default: []].insert(read.chapter).inserted {
                if founded[read.book] == nil { founded[read.book] = read.date; booksInOrder.append(read.book) }
                if seen[read.book]!.count == book.chapterCount { completed[read.book] = read.date }
            }
        }
        for read in DailyReadRule.counted(eligible, since: dailyRuleStart, book: { $0.book },
                                          chapter: { $0.chapter }, date: { $0.date }) {
            total[read.book, default: 0] += 1
        }
        distinct = seen.mapValues(\.count)
    }

    /// True if `read` is one of the `count` most recent reads of its chapter.
    private func isAmongLatest(_ read: (book: String, chapter: Int, date: Date), unchecked count: Int,
                               in all: [(book: String, chapter: Int, date: Date)]) -> Bool {
        let newer = all.filter { $0.book == read.book && $0.chapter == read.chapter && $0.date > read.date }.count
        return newer < count
    }
}

extension Island {
    /// The roads between the Library, the starting square and every Place, as the tile builder
    /// lays them out (`PathPlanner`). The throne gets no road, and roads go round it.
    static func roadPlan(plots: [Plot], library: Plot?, throne: Plot?, land: Set<Tile>,
                         start: (x: Int, y: Int, size: Int) = IslandPlacer.start,
                         starterSize: Int? = nil) -> PathPlanner.Result {
        var tiles = plots.map { PathPlanner.Tile(x: $0.x, y: $0.y, coreSize: $0.size, bookID: $0.bookID) }
        tiles.append(PathPlanner.Tile(x: start.x, y: start.y, coreSize: starterSize ?? start.size, isStarter: true))
        if let library {
            tiles.append(PathPlanner.Tile(x: library.x, y: library.y, coreSize: library.size, isLibrary: true,
                                          bookID: library.bookID))
        }
        var blocked = Set<PathPlanner.Cell>()
        if let throne {
            for y in throne.y..<(throne.y + throne.size) {
                for x in throne.x..<(throne.x + throne.size) { blocked.insert(PathPlanner.Cell(x: x, y: y)) }
            }
        }
        return PathPlanner.compute(tiles: tiles, land: Set(land.map { PathPlanner.Cell(x: $0.x, y: $0.y) }),
                                   blocked: blocked)
    }

    /// Keeps a road plan: its roads (by tile key), links and shapes. Tiles it can't reach stay
    /// without a road (logged in DEBUG).
    mutating func setRoads(_ plan: PathPlanner.Result) {
        func key(_ tile: PathPlanner.Tile) -> String { tile.isStarter ? Self.starterKey : tile.bookID ?? Self.starterKey }
        func cell(_ cell: PathPlanner.Cell) -> Tile { Tile(x: cell.x, y: cell.y) }
        routes = plan.paths.map { Road(cells: $0.cells.map(cell), from: key($0.start), to: key($0.end)) }
            + plan.joins.map { Road(cells: $0.cells.map(cell), from: key($0.tile), to: nil) }
        gapLinks = plan.gapLinks.map { GapLink(cell: cell($0.cell), owner: key($0.owner), tile: key($0.tile), shared: $0.shared) }
        roadPieces = PathPlanner.pieces(plan)
        #if DEBUG
        for tile in plan.unreached { print("Island roads: \(key(tile)) has no road (no route, join or link)") }
        #endif
    }
}
