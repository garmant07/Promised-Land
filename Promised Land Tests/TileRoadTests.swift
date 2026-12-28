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

    private func plan(_ island: Island, start: (x: Int, y: Int, size: Int) = IslandPlacer.start) -> PathPlanner.Result {
        Island.roadPlan(plots: island.plots, library: island.library, throne: throne(of: island),
                        land: Set(island.tiles), start: start)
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
        #expect(result.unreached == [second])
        #expect(result.paths.contains { $0.end == first || $0.start == first })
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
        let island = Island.build(chapters: [("psalms", 1, start)], quizzes: [], verses: [], features: [.library])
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

    /// Adds books one at a time and records every step where a tile has no road.
    private func grow(_ order: [String], allChapters: Bool) -> [String] {
        var failures: [String] = []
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
            for tile in result.unreached {
                let name = tile.isStarter ? "starting square" : (tile.bookID ?? "?")
                failures.append("step \(step + 1) (\(id) added): \(name) not reached")
            }
        }
        return failures
    }

    @Test("Growing the island in Bible order, every tile is reached at every step")
    func growInOrder() {
        let failures = grow(BibleCatalog.books.map(\.id), allChapters: false)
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
        let failures = grow(ids, allChapters: false)
        #expect(failures.isEmpty, "\(failures.count): \(failures)")
    }

    @Test("Growing the island with every chapter read, the Library reaches its largest and every tile is reached")
    func growWithLargestLibrary() {
        let ids = BibleCatalog.books.map(\.id)
        let failures = grow(ids, allChapters: true)
        #expect(failures.isEmpty, "\(failures.count): \(failures)")
        let full = Island.build(chapters: BibleProgressFixture.reads, quizzes: [], verses: [], features: [.library, .throne])
        #expect(full.libraryGrowth.stage == .grand)
        #expect(full.library?.size == LibraryStage.grand.size)
    }
}
