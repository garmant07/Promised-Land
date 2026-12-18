import Foundation

nonisolated enum PathPlanner {
    static let pathRuleVersion = 1

    nonisolated struct Cell: Hashable, Sendable {
        let x: Int
        let y: Int
    }

    nonisolated struct Tile: Hashable, Sendable {
        let origin: Cell
        let coreSize: Int
        let isLibrary: Bool
        let bookID: String?

        init(x: Int, y: Int, coreSize: Int, isLibrary: Bool = false, bookID: String? = nil) {
            origin = Cell(x: x, y: y)
            self.coreSize = coreSize
            self.isLibrary = isLibrary
            self.bookID = bookID
        }

        var core: Set<Cell> {
            guard coreSize > 0 else { return [] }
            return Set((origin.y..<(origin.y + coreSize)).flatMap { y in
                (origin.x..<(origin.x + coreSize)).map { x in Cell(x: x, y: y) }
            })
        }
    }

    nonisolated struct StoredPath: Equatable, Sendable {
        let startTile: Cell
        let endTile: Cell
        let cells: [Cell]
    }

    nonisolated struct Path: Equatable, Sendable {
        let start: Tile
        let end: Tile
        let cells: [Cell]
    }

    nonisolated struct Link: Equatable, Sendable {
        let start: Tile
        let end: Tile
    }

    nonisolated struct StoredPathResult: Equatable, Sendable {
        let validPaths: [StoredPath]
        let pairsNeedingNewPaths: [(Cell, Cell)]

        static func == (lhs: StoredPathResult, rhs: StoredPathResult) -> Bool {
            lhs.validPaths == rhs.validPaths &&
                lhs.pairsNeedingNewPaths.count == rhs.pairsNeedingNewPaths.count &&
                zip(lhs.pairsNeedingNewPaths, rhs.pairsNeedingNewPaths).allSatisfy {
                    $0.0 == $1.0 && $0.1 == $1.1
                }
        }
    }

    nonisolated struct Result: Equatable, Sendable {
        let paths: [Path]
        let links: [Link]
        let unreached: [Tile]
        let stored: StoredPathResult
    }

    private struct Pair: Hashable {
        let first: Int
        let second: Int

        init(_ lhs: Int, _ rhs: Int) {
            first = min(lhs, rhs)
            second = max(lhs, rhs)
        }
    }

    private struct IndexedTile {
        let tile: Tile
        let entries: [Cell]
    }

    static func compute(
        tiles input: [Tile],
        land: Set<Cell>,
        storedPaths: [StoredPath] = []
    ) -> Result {
        let tiles = input.sorted {
            if $0.isLibrary != $1.isLibrary { return $0.isLibrary }
            if $0.bookID != $1.bookID { return ($0.bookID ?? "") < ($1.bookID ?? "") }
            if $0.origin.x != $1.origin.x { return $0.origin.x < $1.origin.x }
            return $0.origin.y < $1.origin.y
        }
        let indexed = tiles.map { IndexedTile(tile: $0, entries: entryCells(for: $0, land: land)) }
        let indexByOrigin = Dictionary(uniqueKeysWithValues: tiles.enumerated().map { ($0.element.origin, $0.offset) })
        let owner = Dictionary(uniqueKeysWithValues: indexed.enumerated().flatMap { index, tile in
            tile.entries.map { ($0, index) }
        })
        let directions = [Cell(x: 1, y: 0), Cell(x: -1, y: 0), Cell(x: 0, y: 1), Cell(x: 0, y: -1)]
        let walkable: (Cell) -> Bool = { cell in
            land.contains(cell) && !tiles.contains { $0.core.contains(cell) }
        }
        func nearUsed(_ cell: Cell, _ used: Set<Cell>) -> Bool {
            directions.contains { used.contains(Cell(x: cell.x + $0.x, y: cell.y + $0.y)) }
        }
        func pair(_ lhs: Int, _ rhs: Int) -> Pair { Pair(lhs, rhs) }

        var used = Set<Cell>()
        var routeCells = [[Cell]]()
        var endpoints = Set<Cell>()
        var joined = Set<Pair>()
        var validStored = [StoredPath]()
        var replacements = [(Cell, Cell)]()

        func commit(_ path: [Cell]) {
            guard let first = path.first, let last = path.last,
                  let firstOwner = owner[first], let lastOwner = owner[last] else { return }
            routeCells.append(path)
            joined.insert(pair(firstOwner, lastOwner))
            used.formUnion(path)
            endpoints.insert(first)
            endpoints.insert(last)
        }

        func route(from sources: [Cell], accepting: (Int) -> Bool) -> [Cell]? {
            var parents = [Cell: Cell?]()
            var queue = [Cell]()
            for source in sources where parents[source] == nil {
                parents[source] = nil
                queue.append(source)
            }
            var cursor = 0
            while cursor < queue.count {
                let current = queue[cursor]
                cursor += 1
                if let tile = owner[current], accepting(tile), !used.contains(current), !nearUsed(current, used) {
                    var path = [Cell]()
                    var cell: Cell? = current
                    while let current = cell {
                        path.append(current)
                        cell = parents[current] ?? nil
                    }
                    return path.reversed()
                }
                for direction in directions {
                    let next = Cell(x: current.x + direction.x, y: current.y + direction.y)
                    guard parents[next] == nil, walkable(next), !used.contains(next), !nearUsed(next, used) else { continue }
                    if let tile = owner[next], !accepting(tile) { continue }
                    parents[next] = current
                    queue.append(next)
                }
            }
            return nil
        }

        func freeEntries(_ index: Int) -> [Cell] {
            indexed[index].entries.filter { !used.contains($0) && !nearUsed($0, used) }
        }

        for stored in storedPaths {
            guard let start = indexByOrigin[stored.startTile],
                  let end = indexByOrigin[stored.endTile],
                  stored.cells.count >= 2,
                  let first = stored.cells.first,
                  let last = stored.cells.last,
                  owner[first] == start,
                  owner[last] == end,
                  stored.cells.allSatisfy({
                      walkable($0) && ($0 == first || $0 == last || owner[$0] == nil)
                  }) else {
                replacements.append((stored.startTile, stored.endTile))
                continue
            }
            let own = Set(stored.cells)
            let clashes = stored.cells.contains { cell in
                used.contains(cell) || directions.contains {
                    used.contains(Cell(x: cell.x + $0.x, y: cell.y + $0.y)) &&
                        !own.contains(Cell(x: cell.x + $0.x, y: cell.y + $0.y))
                }
            }
            guard !clashes else {
                replacements.append((stored.startTile, stored.endTile))
                continue
            }
            validStored.append(stored)
            commit(stored.cells)
        }

        var parent = Array(0..<tiles.count)
        func find(_ index: Int) -> Int {
            if parent[index] != index { parent[index] = find(parent[index]) }
            return parent[index]
        }
        func join(_ lhs: Int, _ rhs: Int) { parent[find(lhs)] = find(rhs) }
        routeCells.forEach {
            if let first = $0.first, let last = $0.last,
               let lhs = owner[first], let rhs = owner[last] { join(lhs, rhs) }
        }

        var inTree = tiles.indices.map { find($0) == find(0) }
        func joinGroup(_ index: Int) {
            let root = find(index)
            for index in tiles.indices where find(index) == root { inTree[index] = true }
        }

        var links = [Link]()
        while true {
            var sources = [Cell]()
            var sourceOwner = [Cell: Int]()
            for index in tiles.indices where inTree[index] {
                for entry in freeEntries(index) {
                    sources.append(entry)
                    sourceOwner[entry] = index
                }
            }
            guard let path = route(from: sources, accepting: { !inTree[$0] }),
                  let first = path.first, let last = path.last,
                  let start = sourceOwner[first], let end = owner[last] else { break }
            links.append(Link(start: tiles[start], end: tiles[end]))
            commit(path)
            joinGroup(end)
        }

        if !tiles.isEmpty {
            let centreX = tiles.reduce(0.0) { $0 + Double($1.origin.x) + 2.5 } / Double(tiles.count)
            let centreY = tiles.reduce(0.0) { $0 + Double($1.origin.y) + 2.5 } / Double(tiles.count)
            let distances = tiles.map { hypot(Double($0.origin.x) + 2.5 - centreX, Double($0.origin.y) + 2.5 - centreY) }
            let median = distances.sorted()[tiles.count / 2]
            for index in tiles.indices where inTree[index] {
                let tile = tiles[index]
                let wanted = distances[index] <= median ? 3 + (abs(tile.origin.x * 3 + tile.origin.y * 5) % 2) : 2
                while indexed[index].entries.filter({ endpoints.contains($0) }).count < wanted {
                    let sources = freeEntries(index)
                    guard !sources.isEmpty,
                          let path = route(from: sources, accepting: {
                              $0 != index && !joined.contains(pair(index, $0))
                          }),
                          let first = path.first, let last = path.last,
                          let end = owner[last] else { break }
                    links.append(Link(start: tile, end: tiles[end]))
                    commit(path)
                }
            }
        }

        let paths = routeCells.compactMap { cells -> Path? in
            guard let first = cells.first, let last = cells.last,
                  let start = owner[first], let end = owner[last] else { return nil }
            return Path(start: tiles[start], end: tiles[end], cells: cells)
        }
        let reached = Set(paths.flatMap { [$0.start, $0.end] })
        return Result(
            paths: paths,
            links: links,
            unreached: tiles.filter { !reached.contains($0) },
            stored: StoredPathResult(validPaths: validStored, pairsNeedingNewPaths: replacements)
        )
    }

    static func entryCells(for tile: Tile, land: Set<Cell>) -> [Cell] {
        guard tile.coreSize > 0 else { return [] }
        let offset = tile.coreSize / 2
        return [
            Cell(x: tile.origin.x + offset, y: tile.origin.y - 1),
            Cell(x: tile.origin.x + offset, y: tile.origin.y + tile.coreSize),
            Cell(x: tile.origin.x - 1, y: tile.origin.y + offset),
            Cell(x: tile.origin.x + tile.coreSize, y: tile.origin.y + offset)
        ].filter { land.contains($0) && !tile.core.contains($0) }
    }
}
