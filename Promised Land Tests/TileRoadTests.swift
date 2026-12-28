import Testing
import Foundation
@testable import Promised_Land

/// The tile builder's roads (`PathPlanner`, from reference/island-tile-builder.html) on the app's island.
@MainActor
struct TileRoadTests {
    private typealias Cell = PathPlanner.Cell
    private typealias Tile = PathPlanner.Tile

    private let start = Date(timeIntervalSince1970: 1_780_000_000)

    private func rectangle(x: ClosedRange<Int>, y: ClosedRange<Int>) -> Set<Cell> {
        Set(y.flatMap { row in x.map { Cell(x: $0, y: row) } })
    }

    private func throne(of island: Island) -> Island.Plot? {
        guard let item = island.items.first(where: { $0.kind == .throne }) else { return nil }
        return Island.Plot(bookID: "feature:throne", x: Int((item.gx - 1).rounded()), y: Int((item.gy - 1).rounded()), size: 2)
    }

    private func plan(_ island: Island, start: (x: Int, y: Int, size: Int)? = nil) -> PathPlanner.Result {
        Island.roadPlan(plots: island.plots, library: island.library, throne: throne(of: island),
                        land: Set(island.tiles), start: start ?? IslandPlacer.start)
    }

    @Test("Two tiles sharing an entry cell don't crash; the first in planner order keeps it")
    func sharedEntry() {
        let library = Tile(x: 0, y: 0, coreSize: 3, isLibrary: true)
        let book = Tile(x: 4, y: 0, coreSize: 3, bookID: "ruth")
        let shared = Cell(x: 3, y: 1)
        #expect(PathPlanner.entryCells(for: library, land: rectangle(x: -4...12, y: -4...8)).contains(shared))
        #expect(PathPlanner.entryCells(for: book, land: rectangle(x: -4...12, y: -4...8)).contains(shared))
        let result = PathPlanner.compute(tiles: [book, library], land: rectangle(x: -4...12, y: -4...8))
        #expect(result.unreached.isEmpty)
        for path in result.paths {
            if path.start == book { #expect(path.cells.first != shared) }
            if path.end == book { #expect(path.cells.last != shared) }
        }
    }

    @Test("Two tiles on the same spot don't crash; the first in planner order wins")
    func sameOrigin() {
        let library = Tile(x: 0, y: 0, coreSize: 3, isLibrary: true)
        let first = Tile(x: 8, y: 0, coreSize: 5, bookID: "acts")
        let second = Tile(x: 8, y: 0, coreSize: 5, bookID: "ruth")
        let land = rectangle(x: -4...18, y: -4...10)
        let stored = PathPlanner.StoredPath(startTile: library.origin, endTile: first.origin,
                                            cells: [Cell(x: 3, y: 1), Cell(x: 4, y: 1)])
        let result = PathPlanner.compute(tiles: [second, library, first], land: land, storedPaths: [stored])
        // The first keeps every entry and gets the roads; the second, with no entries of its own,
        // is linked at one of the first's free entries by a one-cell road (link step).
        #expect(result.unreached.isEmpty)
        #expect(result.paths.contains { $0.end == first || $0.start == first })
        #expect(result.paths.allSatisfy { $0.start != second && $0.end != second })
        #expect(result.gapLinks.count == 1 && result.gapLinks.allSatisfy { $0.owner == first && $0.tile == second && !$0.shared })
    }

    @Test("Roads go round the throne and never use its core")
    func throneAvoided() {
        let library = Tile(x: 0, y: 0, coreSize: 3, isLibrary: true)
        let book = Tile(x: 8, y: 0, coreSize: 3, bookID: "ruth")
        let throne = rectangle(x: 4...5, y: 0...1)
        let open = PathPlanner.compute(tiles: [library, book], land: rectangle(x: -4...14, y: -4...8))
        // Without the throne, the road runs straight through where it would stand.
        #expect(open.paths.contains { !Set($0.cells).isDisjoint(with: throne) })
        let result = PathPlanner.compute(tiles: [library, book], land: rectangle(x: -4...14, y: -4...8), blocked: throne)
        #expect(result.unreached.isEmpty)
        #expect(result.paths.allSatisfy { Set($0.cells).isDisjoint(with: throne) })
    }

    @Test("Without a Library the starting square is planned first")
    func noLibrary() {
        let starter = Tile(x: 0, y: 0, coreSize: 2, isStarter: true)
        let books = [Tile(x: -8, y: 0, coreSize: 5, bookID: "acts"), Tile(x: 5, y: 0, coreSize: 5, bookID: "ruth")]
        let result = PathPlanner.compute(tiles: books + [starter], land: rectangle(x: -12...14, y: -6...10))
        #expect(result.unreached.isEmpty)
        #expect(result.links.first?.start == starter)
    }

    @Test("A 3 by 3 starting square is still joined, from the middle of its sides")
    func biggerStarter() throws {
        let island = Island.build(chapters: [("psalms", 1, start), ("john", 1, start.addingTimeInterval(1))],
                                  quizzes: [], verses: [], features: [.library])
        let result = plan(island, start: (x: 0, y: 0, size: 3))
        #expect(result.unreached.isEmpty)
        let starter = try #require(result.paths.first { $0.start.isStarter || $0.end.isStarter })
        let end = starter.start.isStarter ? starter.cells[0] : starter.cells[starter.cells.count - 1]
        #expect([Cell(x: 1, y: -1), Cell(x: 1, y: 3), Cell(x: -1, y: 1), Cell(x: 3, y: 1)].contains(end))
    }

    @Test("Library, starting square and Psalms get exactly the mockup's two roads")
    func exactRoads() throws {
        // The app places Psalms alone at (-2, 3); the mockup's spot is set as a moved placement.
        let island = Island.build(chapters: [("psalms", 2, start)], quizzes: [], verses: [], features: [.library],
                                  placements: ["psalms": IslandPlacement(x: -5, y: -12, moved: true)])
        let library = try #require(island.library)
        #expect((library.x, library.y, library.size) == (-4, -4, 3))
        let psalms = try #require(island.plots.first { $0.bookID == "psalms" })
        #expect((psalms.x, psalms.y, psalms.size) == (-5, -12, 5))
        #expect(IslandPlacer.start == (x: 0, y: 0, size: 2))
        let cells = plan(island).paths.map { $0.cells.map { [$0.x, $0.y] } }
        #expect(cells == [
            [[-3, -5], [-3, -6], [-3, -7]],
            [[-3, -1], [-2, -1], [-1, -1], [0, -1], [1, -1]]
        ])
    }

    @Test("Psalm 1 changes only the shown starter footprint, not automatic book positions")
    func starterShownSizeDoesNotReshuffleAutomaticLayout() throws {
        let before = Island.build(chapters: [("psalms", 2, start)], quizzes: [], verses: [], features: [.library])
        let after = Island.build(chapters: [("psalms", 1, start), ("psalms", 2, start.addingTimeInterval(1))],
                                 quizzes: [], verses: [], features: [.library])
        let beforePsalm = try #require(before.plots.first { $0.bookID == "psalms" })
        let afterPsalm = try #require(after.plots.first { $0.bookID == "psalms" })
        #expect(before.starterPlot.size == 2)
        #expect(after.starterPlot.size == 3)
        #expect((beforePsalm.x, beforePsalm.y) == (-2, 3))
        #expect((afterPsalm.x, afterPsalm.y) == (beforePsalm.x, beforePsalm.y))
        for y in -1...3 { for x in -1...3 { #expect(after.tiles.contains { $0.x == x && $0.y == y }) } }
    }

    /// Where roads touch or share a cell, other than a join's last cell meeting the road it joins.
    static func touches(_ result: PathPlanner.Result) -> [String] {
        let roads = result.paths.map { (cells: $0.cells, join: false) } + result.joins.map { (cells: $0.cells, join: true) }
            + result.gapLinks.filter { !$0.shared }.map { (cells: [$0.cell], join: false) }
        var owner: [Cell: Int] = [:]
        var problems: [String] = []
        for (index, road) in roads.enumerated() {
            for cell in road.cells {
                if let other = owner[cell], other != index { problems.append("roads \(other) and \(index) share \(cell)") }
                owner[cell] = index
            }
        }
        for (index, road) in roads.enumerated() {
            for (position, cell) in road.cells.enumerated() {
                for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                    guard let other = owner[Cell(x: cell.x + dx, y: cell.y + dy)], other != index else { continue }
                    let joinEnd = road.join && position == road.cells.count - 1
                    let otherJoinEnd = roads[other].join && roads[other].cells.last == Cell(x: cell.x + dx, y: cell.y + dy)
                    if !joinEnd && !otherJoinEnd { problems.append("roads \(index) and \(other) touch at \(cell)") }
                }
            }
        }
        return problems
    }

    /// Adds books one at a time and records every step where a tile has no road or roads touch.
    private func grow(_ order: [String], allChapters: Bool) -> (failures: [String], joins: Int) {
        var failures: [String] = []
        var joins = 0, links = 0
        var chapters: [(book: String, chapter: Int, date: Date)] = []
        for (step, id) in order.enumerated() {
            let book = BibleCatalog.book(id: id)!
            let reads = allChapters ? Array(book.chapterNumbers) : [1]
            for chapter in reads {
                chapters.append((id, chapter, start.addingTimeInterval(Double(chapters.count))))
            }
            let features: Set<Island.Feature> = step == order.count - 1 ? [.library, .throne] : [.library]
            let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: features)
            let result = plan(island)
            failures += check(result, step: step, id: id)
            joins += result.joins.count
            links += result.gapLinks.count
        }
        print("GROW \(allChapters ? "all chapters" : "first chapters") joins \(joins) links \(links)")
        return (failures, joins)
    }

    private func check(_ result: PathPlanner.Result, step: Int, id: String) -> [String] {
        result.unreached.map { "step \(step + 1) (\(id) added): \($0.isStarter ? "starting square" : ($0.bookID ?? "?")) not reached" }
            + Self.touches(result).map { "step \(step + 1) (\(id) added): \($0)" }
    }

    @Test("A tile only a join can reach gets exactly that join")
    func joinOnly() {
        let library = Tile(x: 0, y: 0, coreSize: 3, isLibrary: true)
        let book = Tile(x: 6, y: 0, coreSize: 3, bookID: "acts")
        let cutOff = Tile(x: 4, y: 4, coreSize: 1, bookID: "ruth")
        var land = library.core.union(book.core).union(cutOff.core)
        land.formUnion([Cell(x: 3, y: 1), Cell(x: 4, y: 1), Cell(x: 5, y: 1), Cell(x: 4, y: 2), Cell(x: 4, y: 3)])
        let result = PathPlanner.compute(tiles: [cutOff, book, library], land: land)
        #expect(result.unreached.isEmpty)
        #expect(result.paths.map(\.cells) == [[Cell(x: 3, y: 1), Cell(x: 4, y: 1), Cell(x: 5, y: 1)]])
        #expect(result.joins == [PathPlanner.Join(tile: cutOff, cells: [Cell(x: 4, y: 3), Cell(x: 4, y: 2)])])
        #expect(Self.touches(result).isEmpty)
    }

    @Test("A boxed-in tile gets a one-cell road on a free shared entry")
    func linkOnFreeEntry() {
        let library = Tile(x: 0, y: 0, coreSize: 3, isLibrary: true)
        let boxed = Tile(x: 4, y: 0, coreSize: 3, bookID: "ruth")
        let land = library.core.union(boxed.core).union([Cell(x: 3, y: 1)])
        let result = PathPlanner.compute(tiles: [boxed, library], land: land)
        #expect(result.unreached.isEmpty)
        #expect(result.paths.isEmpty && result.joins.isEmpty)
        #expect(result.gapLinks == [PathPlanner.GapLink(cell: Cell(x: 3, y: 1), owner: library, tile: boxed, shared: false)])
    }

    @Test("A boxed-in tile shares the end of a road already on its entry")
    func linkOnRoadEnd() {
        let library = Tile(x: 0, y: 0, coreSize: 3, isLibrary: true)
        let boxed = Tile(x: 4, y: 0, coreSize: 3, bookID: "ruth")
        let below = Tile(x: 2, y: 5, coreSize: 3, bookID: "acts")
        let road = [Cell(x: 3, y: 1), Cell(x: 3, y: 2), Cell(x: 3, y: 3), Cell(x: 3, y: 4)]
        let land = library.core.union(boxed.core).union(below.core).union(road)
        let result = PathPlanner.compute(tiles: [boxed, below, library], land: land)
        #expect(result.unreached.isEmpty)
        #expect(result.paths.map(\.cells) == [road])
        #expect(result.gapLinks == [PathPlanner.GapLink(cell: Cell(x: 3, y: 1), owner: library, tile: boxed, shared: true)])
        #expect(Self.touches(result).isEmpty)
    }

    @Test("Books placed as the app places them (findSpot) are always reached", arguments: [UInt64(11), 22, 33])
    func findSpotGrowth(seed: UInt64) {
        var placements: [String: IslandPlacement] = [:]
        var keys: [String] = []
        var chapters: [(book: String, chapter: Int, date: Date)] = []
        var failures: [String] = []
        var joins = 0, links = 0
        for (step, book) in BibleCatalog.books.prefix(10).enumerated() {
            let placer = IslandPlacer(placements: placements, keys: keys)
            guard let spot = IslandPlacer.findSpot(occupied: placer.core, footprintSize: PlaceData.spec(for: book.id).size,
                                                   seed: seed &* 1000 &+ UInt64(step)) else {
                failures.append("step \(step + 1): no spot for \(book.id)")
                continue
            }
            placements[book.id] = IslandPlacement(x: spot.x, y: spot.y)
            keys.append(book.id)
            chapters.append((book.id, 1, start.addingTimeInterval(Double(step))))
            let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library], placements: placements)
            let result = plan(island)
            failures += check(result, step: step, id: book.id)
            joins += result.joins.count
            links += result.gapLinks.count
        }
        print("GROW findSpot seed \(seed) joins \(joins) links \(links)")
        #expect(failures.isEmpty, "\(failures.count): \(failures)")
    }

    @Test("Growing the island in Bible order, every tile is reached at every step")
    func growInOrder() {
        let (failures, _) = grow(BibleCatalog.books.map(\.id), allChapters: false)
        #expect(failures.isEmpty, "\(failures.count): \(failures)")
    }

    @Test("Growing the island in a fixed shuffled order, every tile is reached at every step")
    func growShuffled() {
        var ids = BibleCatalog.books.map(\.id)
        var seed: UInt64 = 0x5EED_36
        for i in stride(from: ids.count - 1, to: 0, by: -1) {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            ids.swapAt(i, Int((seed >> 33) % UInt64(i + 1)))
        }
        let (failures, _) = grow(ids, allChapters: false)
        #expect(failures.isEmpty, "\(failures.count): \(failures)")
    }

    @Test("Growing the island with every chapter read, the Library reaches its largest and every tile is reached")
    func growWithLargestLibrary() {
        let ids = BibleCatalog.books.map(\.id)
        let (failures, _) = grow(ids, allChapters: true)
        #expect(failures.isEmpty, "\(failures.count): \(failures)")
        let full = Island.build(chapters: BibleProgressFixture.reads, quizzes: [], verses: [], features: [.library, .throne])
        #expect(full.libraryGrowth.stage == .grand)
        #expect(full.library?.size == LibraryStage.grand.size)
    }
}

extension Island {
    /// Tile keys joined to the Library's network (the starting square's, without a Library) by
    /// roads, joins and links.
    var keysOnRoadNetwork: Set<String> {
        var parent: [String: String] = [:]
        func find(_ key: String) -> String {
            var key = key
            while let next = parent[key], next != key { key = next }
            return key
        }
        func union(_ a: String, _ b: String) {
            let ra = find(a), rb = find(b)
            if ra != rb { parent[ra] = rb }
        }
        var cellKey: [Tile: String] = [:]
        for road in routes {
            if let to = road.to { union(road.from, to) }
            for cell in road.cells { cellKey[cell] = road.from }
        }
        for link in gapLinks { union(link.owner, link.tile) }
        // A join meets the road beside its last cell.
        for road in routes where road.to == nil {
            guard let last = road.cells.last else { continue }
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                if let key = cellKey[Tile(x: last.x + dx, y: last.y + dy)], key != road.from { union(road.from, key) }
            }
        }
        let hub = library?.bookID ?? Island.starterKey
        let keys = allPlots.map(\.bookID) + [Island.starterKey]
        return Set(keys.filter { find($0) == find(hub) })
    }

    /// Every core a road must not cross: Places, the Library, the starting square and the throne.
    var roadFreeCores: Set<Tile> {
        var cores: Set<Tile> = []
        let start = IslandPlacer.start
        var squares = allPlots.map { ($0.x, $0.y, $0.size) } + [(start.x, start.y, start.size)]
        if let throne = items.first(where: { $0.kind == .throne }) {
            squares.append((Int((throne.gx - 1).rounded()), Int((throne.gy - 1).rounded()), 2))
        }
        for (x, y, size) in squares {
            for ty in y..<(y + size) { for tx in x..<(x + size) { cores.insert(Tile(x: tx, y: ty)) } }
        }
        return cores
    }

    /// Roads (and one-cell links) that share or touch cells, other than a join's last cell meeting
    /// the road it joins.
    var roadTouchProblems: [String] {
        let all = routes.map { (cells: $0.cells, join: $0.to == nil) }
            + gapLinks.filter { !$0.shared }.map { (cells: [$0.cell], join: false) }
        var owner: [Tile: Int] = [:]
        var problems: [String] = []
        for (index, road) in all.enumerated() {
            for cell in road.cells {
                if let other = owner[cell], other != index { problems.append("roads \(other) and \(index) share \(cell.x),\(cell.y)") }
                owner[cell] = index
            }
        }
        for (index, road) in all.enumerated() {
            for (position, cell) in road.cells.enumerated() {
                for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                    let next = Tile(x: cell.x + dx, y: cell.y + dy)
                    guard let other = owner[next], other != index else { continue }
                    let joinEnd = road.join && position == road.cells.count - 1
                    let otherJoinEnd = all[other].join && all[other].cells.last == next
                    if !joinEnd && !otherJoinEnd { problems.append("roads \(index) and \(other) touch at \(cell.x),\(cell.y)") }
                }
            }
        }
        return problems
    }
}
