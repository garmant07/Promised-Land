import Testing
@testable import Promised_Land

struct PathTests {
    private typealias Cell = PathPlanner.Cell
    private typealias Tile = PathPlanner.Tile

    private func tile(_ x: Int, _ y: Int, size: Int = 3, library: Bool = false, book: String? = nil) -> Tile {
        Tile(x: x, y: y, coreSize: size, isLibrary: library, bookID: book)
    }

    private func rectangle(x: ClosedRange<Int>, y: ClosedRange<Int>) -> Set<Cell> {
        Set(y.flatMap { row in x.map { column in Cell(x: column, y: row) } })
    }

    private func land(for tiles: [Tile], rectangle: (ClosedRange<Int>, ClosedRange<Int>) = (-4...28, -4...28)) -> Set<Cell> {
        var result = self.rectangle(x: rectangle.0, y: rectangle.1)
        for tile in tiles {
            result.formUnion(tile.core)
        }
        return result
    }

    private func touches(_ lhs: Set<Cell>, _ rhs: Set<Cell>) -> Bool {
        lhs.contains { cell in
            rhs.contains { other in
                abs(cell.x - other.x) + abs(cell.y - other.y) <= 1
            }
        }
    }

    @Test("Every tile is reached in a connected layout")
    func everyTileIsReached() {
        let tiles = [
            tile(10, 10, library: true),
            tile(2, 2, book: "beta"),
            tile(18, 2, book: "alpha"),
            tile(2, 18, book: "gamma")
        ]
        let result = PathPlanner.compute(tiles: tiles, land: land(for: tiles))

        #expect(result.unreached.isEmpty)
        #expect(Set(result.paths.flatMap { [$0.start, $0.end] }) == Set(tiles))
    }

    @Test("No two paths have touching cells")
    func pathsHaveAirBetweenThem() {
        let tiles = [
            tile(10, 10, library: true),
            tile(2, 2, book: "beta"),
            tile(18, 2, book: "alpha"),
            tile(2, 18, book: "gamma")
        ]
        let paths = PathPlanner.compute(tiles: tiles, land: land(for: tiles)).paths

        for firstIndex in paths.indices {
            for secondIndex in paths.indices where secondIndex > firstIndex {
                #expect(!touches(Set(paths[firstIndex].cells), Set(paths[secondIndex].cells)))
            }
        }
    }

    @Test("No tile pair gets two paths")
    func tilePairsAreUnique() {
        let tiles = [
            tile(10, 10, library: true),
            tile(2, 2, book: "beta"),
            tile(18, 2, book: "alpha"),
            tile(2, 18, book: "gamma")
        ]
        let paths = PathPlanner.compute(tiles: tiles, land: land(for: tiles)).paths
        let pairs = paths.map { path in
            Set([path.start.origin, path.end.origin])
        }

        #expect(pairs.count == Set(pairs).count)
    }

    @Test("Tile order does not change the result")
    func tileOrderDoesNotMatter() {
        let tiles = [
            tile(10, 10, library: true),
            tile(2, 2, book: "beta"),
            tile(18, 2, book: "alpha"),
            tile(2, 18, book: "gamma")
        ]
        let first = PathPlanner.compute(tiles: tiles, land: land(for: tiles))
        let second = PathPlanner.compute(tiles: tiles.reversed(), land: land(for: tiles))

        #expect(first == second)
    }

    @Test("An unreachable tile is returned without a path")
    func unreachableTileIsReported() {
        let connected = [
            tile(2, 2, library: true),
            tile(10, 2, book: "reachable")
        ]
        let isolated = tile(22, 2, book: "unreachable")
        var available = rectangle(x: 0...16, y: 0...8)
        available.formUnion(isolated.core)
        available.insert(Cell(x: 23, y: 1))
        available.insert(Cell(x: 23, y: 5))
        available.insert(Cell(x: 21, y: 3))
        available.insert(Cell(x: 25, y: 3))

        let result = PathPlanner.compute(tiles: connected + [isolated], land: available)

        #expect(result.unreached == [isolated])
        #expect(result.paths.allSatisfy { $0.start != isolated && $0.end != isolated })
    }

    @Test("Entry offset uses floor of half the core size")
    func entryOffsetForEvenTiles() {
        let library4 = tile(10, 10, size: 4, library: true)
        let library6 = tile(20, 20, size: 6, library: true)
        let available = land(for: [library4, library6])

        #expect(PathPlanner.entryCells(for: library4, land: available).contains(Cell(x: 12, y: 9)))
        #expect(PathPlanner.entryCells(for: library6, land: available).contains(Cell(x: 23, y: 19)))
    }

    @Test("Valid stored path is kept and a moved endpoint is dropped")
    func storedPathValidation() {
        let first = tile(2, 2, library: true)
        let second = tile(8, 2, book: "second")
        let stored = PathPlanner.StoredPath(
            startTile: first.origin,
            endTile: second.origin,
            cells: [Cell(x: 5, y: 3), Cell(x: 6, y: 3), Cell(x: 7, y: 3)]
        )
        let kept = PathPlanner.compute(tiles: [first, second], land: land(for: [first, second]), storedPaths: [stored])
        #expect(kept.stored.validPaths == [stored])
        #expect(kept.stored.pairsNeedingNewPaths.isEmpty)

        let moved = tile(9, 2, book: "second")
        let dropped = PathPlanner.compute(tiles: [first, moved], land: land(for: [first, moved]), storedPaths: [stored])
        #expect(dropped.stored.validPaths.isEmpty)
        #expect(dropped.stored.pairsNeedingNewPaths.count == 1)
        #expect(dropped.stored.pairsNeedingNewPaths[0].0 == first.origin)
        #expect(dropped.stored.pairsNeedingNewPaths[0].1 == second.origin)
    }

    @Test("A stored path touching a new path is dropped")
    func touchingStoredPathIsDropped() {
        let first = tile(2, 2, library: true)
        let second = tile(8, 2, book: "second")
        let third = tile(8, 8, book: "third")
        let kept = PathPlanner.StoredPath(
            startTile: first.origin,
            endTile: second.origin,
            cells: [Cell(x: 5, y: 3), Cell(x: 6, y: 3), Cell(x: 7, y: 3)]
        )
        let touching = PathPlanner.StoredPath(
            startTile: first.origin,
            endTile: third.origin,
            cells: [
                Cell(x: 3, y: 5), Cell(x: 4, y: 5), Cell(x: 5, y: 5),
                Cell(x: 5, y: 4), Cell(x: 6, y: 4), Cell(x: 7, y: 4),
                Cell(x: 7, y: 5), Cell(x: 7, y: 6), Cell(x: 8, y: 6),
                Cell(x: 9, y: 6), Cell(x: 9, y: 7)
            ]
        )

        let result = PathPlanner.compute(
            tiles: [first, second, third],
            land: land(for: [first, second, third]),
            storedPaths: [kept, touching]
        )

        #expect(result.stored.validPaths == [kept])
        #expect(result.stored.pairsNeedingNewPaths.count == 1)
        #expect(result.stored.pairsNeedingNewPaths[0].0 == first.origin)
        #expect(result.stored.pairsNeedingNewPaths[0].1 == third.origin)
    }
}
