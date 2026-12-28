import CoreGraphics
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
        /// The starting square: planned straight after the Library.
        let isStarter: Bool
        let bookID: String?

        init(x: Int, y: Int, coreSize: Int, isLibrary: Bool = false, isStarter: Bool = false, bookID: String? = nil) {
            origin = Cell(x: x, y: y)
            self.coreSize = coreSize
            self.isLibrary = isLibrary
            self.isStarter = isStarter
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

    /// A road from a tile that step 1 couldn't reach to the nearest cell beside a road already
    /// there. It doesn't link two tiles; only its first cell (the tile's entry) is a used side.
    nonisolated struct Join: Equatable, Sendable {
        let tile: Tile
        let cells: [Cell]
    }

    /// A boxed-in tile (its neighbours own all its entries) linked to a reached neighbour at one of
    /// those entries: a new one-cell road there, or (when `shared`) the end of a road already there.
    nonisolated struct GapLink: Equatable, Sendable {
        let cell: Cell
        /// The tile that owns the entry cell.
        let owner: Tile
        /// The boxed-in tile.
        let tile: Tile
        let shared: Bool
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
        let joins: [Join]
        let gapLinks: [GapLink]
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

    /// Works out the paths between tiles, following `computePaths` in reference/island-tile-builder.html.
    /// - Parameters:
    ///   - land: the ground a path may use.
    ///   - blocked: other cells no path may use (the throne's core).
    static func compute(
        tiles input: [Tile],
        land: Set<Cell>,
        blocked: Set<Cell> = [],
        storedPaths: [StoredPath] = []
    ) -> Result {
        // Planner order: the Library, the starting square, then books by id.
        let tiles = input.sorted {
            if $0.isLibrary != $1.isLibrary { return $0.isLibrary }
            if $0.isStarter != $1.isStarter { return $0.isStarter }
            if $0.bookID != $1.bookID { return ($0.bookID ?? "") < ($1.bookID ?? "") }
            if $0.origin.x != $1.origin.x { return $0.origin.x < $1.origin.x }
            if $0.origin.y != $1.origin.y { return $0.origin.y < $1.origin.y }
            return $0.coreSize < $1.coreSize
        }
        // Every tile core (and the throne) is worked out once; paths and entries never use them.
        var closed = blocked
        for tile in tiles { closed.formUnion(tile.core) }
        let walkable: (Cell) -> Bool = { land.contains($0) && !closed.contains($0) }
        // An entry shared by two tiles, or a tile on the same spot as another (mid-drag in edit
        // mode), belongs to the first in planner order.
        var owner = [Cell: Int]()
        var indexed = [IndexedTile]()
        for (index, tile) in tiles.enumerated() {
            var entries = [Cell]()
            for entry in entryCells(for: tile, land: land) where walkable(entry) && owner[entry] == nil {
                owner[entry] = index
                entries.append(entry)
            }
            indexed.append(IndexedTile(tile: tile, entries: entries))
        }
        var indexByOrigin = [Cell: Int]()
        for (index, tile) in tiles.enumerated() where indexByOrigin[tile.origin] == nil {
            indexByOrigin[tile.origin] = index
        }
        let directions = [Cell(x: 1, y: 0), Cell(x: -1, y: 0), Cell(x: 0, y: 1), Cell(x: 0, y: -1)]
        func pair(_ lhs: Int, _ rhs: Int) -> Pair { Pair(lhs, rhs) }

        var used = Set<Cell>()
        // Every cell on a road or beside one (kept up to date, so it isn't worked out per check).
        var nearRoad = Set<Cell>()
        var routeCells = [[Cell]]()
        var endpoints = Set<Cell>()
        var joined = Set<Pair>()
        var validStored = [StoredPath]()
        var replacements = [(Cell, Cell)]()

        func lay(_ path: [Cell]) {
            used.formUnion(path)
            for cell in path {
                nearRoad.insert(cell)
                for direction in directions { nearRoad.insert(Cell(x: cell.x + direction.x, y: cell.y + direction.y)) }
            }
        }

        func commit(_ path: [Cell]) {
            guard let first = path.first, let last = path.last,
                  let firstOwner = owner[first], let lastOwner = owner[last] else { return }
            routeCells.append(path)
            joined.insert(pair(firstOwner, lastOwner))
            lay(path)
            endpoints.insert(first)
            endpoints.insert(last)
        }

        /// The join step's search: from the sources through open cells that aren't on a road or
        /// any tile's entry, to the first cell directly beside a road (possibly a source itself).
        func joinRoute(from sources: [Cell]) -> [Cell]? {
            var parents = [Cell: Cell?]()
            var queue = [Cell]()
            for source in sources where parents[source] == nil {
                parents[source] = .some(nil)
                queue.append(source)
            }
            var cursor = 0
            while cursor < queue.count {
                let current = queue[cursor]
                cursor += 1
                if directions.contains(where: { used.contains(Cell(x: current.x + $0.x, y: current.y + $0.y)) }) {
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
                    guard parents[next] == nil, walkable(next), !used.contains(next), owner[next] == nil else { continue }
                    parents[next] = current
                    queue.append(next)
                }
            }
            return nil
        }

        func route(from sources: [Cell], accepting: (Int) -> Bool) -> [Cell]? {
            var parents = [Cell: Cell?]()
            var queue = [Cell]()
            for source in sources where parents[source] == nil {
                parents[source] = .some(nil)
                queue.append(source)
            }
            var cursor = 0
            while cursor < queue.count {
                let current = queue[cursor]
                cursor += 1
                if let tile = owner[current], accepting(tile), !nearRoad.contains(current) {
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
                    guard parents[next] == nil, walkable(next), !nearRoad.contains(next) else { continue }
                    if let tile = owner[next], !accepting(tile) { continue }
                    parents[next] = current
                    queue.append(next)
                }
            }
            return nil
        }

        func freeEntries(_ index: Int) -> [Cell] {
            indexed[index].entries.filter { !nearRoad.contains($0) }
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
        func joinEveryTile() {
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
        }
        // 1. Join any tile that isn't reached yet with one route from a free side of a joined tile.
        joinEveryTile()

        // The join step (not on the page): a tile step 1 can't reach gets a road from one of its
        // entries to the nearest cell beside a road already there, then step 1 runs again.
        var joins = [Join]()
        func joinStep() {
            while inTree.contains(false) {
                var sources = [Cell]()
                for index in tiles.indices where !inTree[index] {
                    sources += indexed[index].entries.filter { !used.contains($0) }
                }
                guard let path = joinRoute(from: sources), let first = path.first, let index = owner[first] else { break }
                joins.append(Join(tile: tiles[index], cells: path))
                lay(path)
                endpoints.insert(first)
                join(index, 0)
                joinGroup(index)
                joinEveryTile()
            }
        }
        joinStep()

        // The link step (not on the page): a tile whose neighbours own all its entries is linked
        // to a reached neighbour at one of them: a one-cell road on a free entry, or else the end
        // of a road already there. Then step 1 and the join step run again.
        var gapLinks = [GapLink]()
        linking: while inTree.contains(false) {
            for index in tiles.indices where !inTree[index] && indexed[index].entries.isEmpty {
                let shared = entryCells(for: tiles[index], land: land).compactMap { cell -> (Cell, Int)? in
                    guard walkable(cell), let neighbour = owner[cell], inTree[neighbour] else { return nil }
                    return (cell, neighbour)
                }
                if let free = shared.first(where: { !nearRoad.contains($0.0) }) {
                    lay([free.0])
                    endpoints.insert(free.0)
                    joined.insert(pair(free.1, index))
                    gapLinks.append(GapLink(cell: free.0, owner: tiles[free.1], tile: tiles[index], shared: false))
                } else if let onRoad = shared.first(where: { used.contains($0.0) }) {
                    joined.insert(pair(onRoad.1, index))
                    gapLinks.append(GapLink(cell: onRoad.0, owner: tiles[onRoad.1], tile: tiles[index], shared: true))
                } else {
                    continue
                }
                join(index, 0)
                joinGroup(index)
                joinEveryTile()
                joinStep()
                continue linking
            }
            break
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
                          let last = path.last,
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
        // Like the page: a tile is reached when it joins the first tile's network.
        return Result(
            paths: paths,
            joins: joins,
            gapLinks: gapLinks,
            links: links,
            unreached: tiles.indices.filter { !inTree[$0] }.map { tiles[$0] },
            stored: StoredPathResult(validPaths: validStored, pairsNeedingNewPaths: replacements)
        )
    }

    /// The roads' shape, as `pathPieces` in the tile builder draws it, in grid units: each road cell
    /// gets a centre square a third of a cell wide, plus a bar to every neighbouring road cell and,
    /// at a road's end, to the tile core it meets (ending exactly at the core's edge).
    static func pieces(_ result: Result) -> [CGRect] {
        var cells = Set<Cell>()
        var towardTile = [Cell: [Cell]]()
        func face(_ cell: Cell, _ tile: Tile) {
            let direction: Cell = cell.y < tile.origin.y ? Cell(x: 0, y: 1)
                : cell.y >= tile.origin.y + tile.coreSize ? Cell(x: 0, y: -1)
                : cell.x < tile.origin.x ? Cell(x: 1, y: 0) : Cell(x: -1, y: 0)
            towardTile[cell, default: []].append(direction)
        }
        for path in result.paths {
            guard let first = path.cells.first, let last = path.cells.last else { continue }
            cells.formUnion(path.cells)
            face(first, path.start)
            face(last, path.end)
        }
        for join in result.joins {
            guard let first = join.cells.first else { continue }
            cells.formUnion(join.cells)
            face(first, join.tile)
        }
        // A one-cell link runs straight across the gap; a shared road end gets one more bar.
        for link in result.gapLinks {
            if !link.shared {
                cells.insert(link.cell)
                face(link.cell, link.owner)
            }
            face(link.cell, link.tile)
        }
        let half = 1.0 / 6
        var out = [CGRect]()
        for cell in cells.sorted(by: { ($0.y, $0.x) < ($1.y, $1.x) }) {
            let toward = towardTile[cell] ?? []
            func joins(_ dx: Int, _ dy: Int) -> Bool {
                cells.contains(Cell(x: cell.x + dx, y: cell.y + dy)) || toward.contains(Cell(x: dx, y: dy))
            }
            let east = joins(1, 0), west = joins(-1, 0), south = joins(0, 1), north = joins(0, -1)
            guard east || west || south || north else { continue }
            let x = Double(cell.x), y = Double(cell.y), cx = x + 0.5, cy = y + 0.5
            out.append(CGRect(x: cx - half, y: cy - half, width: 2 * half, height: 2 * half))
            if east { out.append(CGRect(x: cx, y: cy - half, width: 0.5, height: 2 * half)) }
            if west { out.append(CGRect(x: x, y: cy - half, width: 0.5, height: 2 * half)) }
            if south { out.append(CGRect(x: cx - half, y: cy, width: 2 * half, height: 0.5)) }
            if north { out.append(CGRect(x: cx - half, y: y, width: 2 * half, height: 0.5)) }
        }
        return out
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
