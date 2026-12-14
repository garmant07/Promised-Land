import Foundation

/// The builder-style route network. This is deliberately separate from IslandRoads until its
/// output has been reviewed against the reference builder.
enum IslandNetwork {
    /// The Library and starting plaza are the only plot tops that walkers may cross.
    static let walkingExceptionPlotIDs: Set<String> = [
        IslandPlacement.libraryKey,
        "plaza"
    ]

    struct Route: Equatable {
        let from: String
        let to: String
        let cells: [Island.Tile]
    }

    struct Result: Equatable {
        let routes: [Route]
        let entries: [Island.Tile: (dx: Int, dy: Int)]
        let reached: Set<String>
        let unreached: [String]

        static func == (lhs: Result, rhs: Result) -> Bool {
            lhs.routes == rhs.routes
                && lhs.entries.mapValues { [$0.dx, $0.dy] } == rhs.entries.mapValues { [$0.dx, $0.dy] }
                && lhs.reached == rhs.reached
                && lhs.unreached == rhs.unreached
        }
    }

    /// Rebuilds routes from current plot positions. No route data is stored.
    static func build(plots: [Island.Plot], library: Island.Plot?, land: Set<Island.Tile>,
                      blocked: Set<Island.Tile>) -> Result {
        let plaza = Island.Plot(bookID: "plaza", x: IslandPlacer.start.x, y: IslandPlacer.start.y,
                                size: IslandPlacer.start.size)
        let allPlots = [library, plaza].compactMap { $0 } + plots
        let plotIDs = allPlots.map(\.bookID)
        let indexByID = Dictionary(uniqueKeysWithValues: plotIDs.enumerated().map { ($1, $0) })
        let exceptionIDs = walkingExceptionPlotIDs.intersection(plotIDs)

        var inner: [Island.Tile: String] = [:]
        for plot in allPlots where !exceptionIDs.contains(plot.bookID) {
            for y in plot.y..<(plot.y + plot.size) {
                for x in plot.x..<(plot.x + plot.size) {
                    inner[Island.Tile(x: x, y: y)] = plot.bookID
                }
            }
        }

        func walkable(_ tile: Island.Tile) -> Bool {
            land.contains(tile) && inner[tile] == nil
        }

        let directions = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        var entryOwner: [Island.Tile: Int] = [:]
        var entryDirection: [Island.Tile: (dx: Int, dy: Int)] = [:]
        var entriesByPlot = Array(repeating: [Island.Tile](), count: allPlots.count)

        for (index, plot) in allPlots.enumerated() {
            let candidates: [(Int, Int, Int, Int)] = [
                (plot.x + plot.size / 2, plot.y - 1, 0, 1),
                (plot.x + plot.size / 2, plot.y + plot.size, 0, -1),
                (plot.x - 1, plot.y + plot.size / 2, 1, 0),
                (plot.x + plot.size, plot.y + plot.size / 2, -1, 0)
            ]
            for (x, y, dx, dy) in candidates {
                let tile = Island.Tile(x: x, y: y)
                guard walkable(tile) else { continue }
                entryOwner[tile] = index
                entryDirection[tile] = (dx, dy)
                entriesByPlot[index].append(tile)
            }
        }

        var used: Set<Island.Tile> = []
        var routeCells: Set<Island.Tile> = []
        var routes: [Route] = []
        var pairs: Set<String> = []
        var routeEntries: [Island.Tile: (dx: Int, dy: Int)] = [:]

        func pairKey(_ a: Int, _ b: Int) -> String {
            a < b ? "\(a)-\(b)" : "\(b)-\(a)"
        }

        func touchesUsed(_ tile: Island.Tile) -> Bool {
            directions.contains { used.contains(Island.Tile(x: tile.x + $0.0, y: tile.y + $0.1)) }
        }

        func route(from sources: [Island.Tile], accepting: (Int) -> Bool) -> [Island.Tile]? {
            var parents: [Island.Tile: Island.Tile?] = [:]
            var queue: [Island.Tile] = []
            for source in sources where parents[source] == nil {
                parents[source] = nil
                queue.append(source)
            }

            var head = 0
            while head < queue.count {
                let current = queue[head]
                head += 1

                if let owner = entryOwner[current], accepting(owner), !used.contains(current),
                   !touchesUsed(current) {
                    var path: [Island.Tile] = []
                    var tile: Island.Tile? = current
                    while let currentTile = tile {
                        path.append(currentTile)
                        tile = parents[currentTile] ?? nil
                    }
                    return path.reversed()
                }

                for (dx, dy) in directions {
                    let next = Island.Tile(x: current.x + dx, y: current.y + dy)
                    guard !parents.keys.contains(next), walkable(next), !used.contains(next),
                          !touchesUsed(next) else { continue }
                    if let owner = entryOwner[next], !accepting(owner) { continue }
                    parents[next] = current
                    queue.append(next)
                }
            }
            return nil
        }

        func commit(_ path: [Island.Tile]) {
            guard let first = path.first, let last = path.last,
                  let firstOwner = entryOwner[first], let lastOwner = entryOwner[last] else { return }
            routes.append(Route(from: allPlots[firstOwner].bookID, to: allPlots[lastOwner].bookID, cells: path))
            pairs.insert(pairKey(firstOwner, lastOwner))
            for tile in path {
                used.insert(tile)
                routeCells.insert(tile)
            }
            routeEntries[first] = entryDirection[first]
            routeEntries[last] = entryDirection[last]
        }

        func freeEntries(_ plot: Int) -> [Island.Tile] {
            entriesByPlot[plot].filter { !used.contains($0) && !touchesUsed($0) }
        }

        var parent = Array(0..<allPlots.count)
        func find(_ index: Int) -> Int {
            if parent[index] == index { return index }
            parent[index] = find(parent[index])
            return parent[index]
        }

        var inTree = Array(repeating: false, count: allPlots.count)
        if !allPlots.isEmpty { inTree[0] = true }

        while true {
            var sources: [Island.Tile] = []
            var owner: [Island.Tile: Int] = [:]
            for index in allPlots.indices where inTree[index] {
                for entry in freeEntries(index) {
                    sources.append(entry)
                    owner[entry] = index
                }
            }
            guard let path = route(from: sources, accepting: { !inTree[$0] }) else { break }
            guard let first = path.first, let destination = path.last,
                  let source = owner[first], let target = entryOwner[destination] else { break }
            linksUnion(&parent, source, target)
            commit(path)
            let root = find(target)
            for index in allPlots.indices where find(index) == root { inTree[index] = true }
        }

        let count = max(allPlots.count, 1)
        let centreX = allPlots.reduce(0.0) { $0 + Double($1.x) + Double($1.size) / 2 } / Double(count)
        let centreY = allPlots.reduce(0.0) { $0 + Double($1.y) + Double($1.size) / 2 } / Double(count)
        let distances = allPlots.map {
            hypot(Double($0.x) + Double($0.size) / 2 - centreX,
                  Double($0.y) + Double($0.size) / 2 - centreY)
        }
        let sortedDistances = distances.sorted()
        let median = sortedDistances[sortedDistances.count / 2]

        for index in allPlots.indices where inTree[index] {
            let wanted = distances[index] <= median
                ? 3 + (abs(allPlots[index].x * 3 + allPlots[index].y * 5) % 2)
                : 2
            while entriesByPlot[index].filter({ routeEntries[$0] != nil }).count < wanted {
                let sources = freeEntries(index)
                guard !sources.isEmpty else { break }
                guard let path = route(from: sources, accepting: {
                    $0 != index && !pairs.contains(pairKey(index, $0))
                }) else { break }
                commit(path)
            }
        }

        let reachedIDs = Set(allPlots.indices.filter { inTree[$0] }.map { allPlots[$0].bookID })
        let unreached = allPlots.filter { !reachedIDs.contains($0.bookID) }.map(\.bookID)
        _ = routeCells
        _ = indexByID
        return Result(routes: routes, entries: routeEntries, reached: reachedIDs, unreached: unreached)
    }

    private static func linksUnion(_ parent: inout [Int], _ a: Int, _ b: Int) {
        let rootA = root(of: a, parent: &parent)
        let rootB = root(of: b, parent: &parent)
        if rootA != rootB { parent[rootA] = rootB }
    }

    private static func root(of index: Int, parent: inout [Int]) -> Int {
        if parent[index] == index { return index }
        parent[index] = root(of: parent[index], parent: &parent)
        return parent[index]
    }
}
