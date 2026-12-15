import Foundation
import Testing
@testable import Promised_Land

@MainActor
struct IslandNetworkTests {
    private func network(for island: Island) -> IslandNetwork.Result {
        var blocked: Set<Island.Tile> = []
        for plot in island.allPlots {
            for y in plot.y..<(plot.y + plot.size) {
                for x in plot.x..<(plot.x + plot.size) {
                    blocked.insert(Island.Tile(x: x, y: y))
                }
            }
        }
        return IslandNetwork.build(
            plots: island.plots,
            library: island.library,
            land: Set(island.tiles),
            blocked: blocked
        )
    }

    private func routeSignature(_ result: IslandNetwork.Result) -> UInt64 {
        var hash: UInt64 = 1469598103934665603
        for route in result.routes {
            let value = route.from + "|" + route.to + "|"
                + route.cells.map { "\($0.x),\($0.y)" }.joined(separator: ";") + "\n"
            for byte in value.utf8 {
                hash ^= UInt64(byte)
                hash &*= 1099511628211
            }
        }
        return hash
    }

    @Test("Base layout matches the fixed builder route output")
    func baseMatchesBuilder() {
        let island = Island.build(
            chapters: FullBiblePreviewData.reads(firstBooks: 40),
            quizzes: [],
            verses: [],
            features: [.library]
        )
        let result = network(for: island)

        #expect(island.tiles.count == 3_385)
        #expect(result.routes.count == 53)
        #expect(routeSignature(result) == 15_671_888_988_677_034_448)
    }

    @Test("Full layout matches the fixed builder route output")
    func fullMatchesBuilder() {
        let island = Island.build(
            chapters: FullBiblePreviewData.reads,
            quizzes: [],
            verses: [],
            features: [.library, .throne],
            richnessOverride: 5
        )
        let result = network(for: island)

        #expect(island.tiles.count == 5_793)
        #expect(result.routes.count == 80)
        #expect(routeSignature(result) == 14_991_926_719_297_410_265)
    }

    @Test("An empty island has no routes")
    func emptyIslandHasNoRoutes() {
        let island = Island.build(chapters: [], quizzes: [], verses: [], features: [])
        let result = network(for: island)

        #expect(result.routes.isEmpty)
        #expect(result.unreached.isEmpty)
    }

    @Test("Every Place is either reached or listed as unreached")
    func everyPlaceIsReachedOrUnreached() {
        for island in [
            Island.build(chapters: FullBiblePreviewData.reads(firstBooks: 40), quizzes: [], verses: [], features: [.library]),
            Island.build(chapters: FullBiblePreviewData.reads, quizzes: [], verses: [], features: [.library, .throne], richnessOverride: 5)
        ] {
            let result = network(for: island)
            let unreached = Set(result.unreached)
            for plot in island.plots {
                let reached = result.reached.contains(plot.bookID)
                #expect(reached || unreached.contains(plot.bookID), "\(plot.bookID) is missing from reachability results")
                if unreached.contains(plot.bookID) {
                    #expect(island.routeToLibrary(from: plot.bookID).isEmpty,
                            "\(plot.bookID) has a route despite being unreached")
                }
            }
        }
    }

    @Test("Routes keep one cell of space from other routes")
    func routesDoNotTouch() {
        let island = Island.build(
            chapters: FullBiblePreviewData.reads,
            quizzes: [],
            verses: [],
            features: [.library, .throne],
            richnessOverride: 5
        )
        let result = network(for: island)

        for leftIndex in result.routes.indices {
            let left = Set(result.routes[leftIndex].cells)
            for rightIndex in result.routes.indices where rightIndex > leftIndex {
                let right = Set(result.routes[rightIndex].cells)
                #expect(left.isDisjoint(with: right))
                for tile in left {
                    #expect(!right.contains(Island.Tile(x: tile.x + 1, y: tile.y)))
                    #expect(!right.contains(Island.Tile(x: tile.x - 1, y: tile.y)))
                    #expect(!right.contains(Island.Tile(x: tile.x, y: tile.y + 1)))
                    #expect(!right.contains(Island.Tile(x: tile.x, y: tile.y - 1)))
                }
            }
        }
    }

    @Test("Populate tiles are deterministic and satisfy the builder rules")
    func populateTilesAreStableAndValid() {
        let reads = FullBiblePreviewData.reads(firstBooks: 12)
        let first = Island.build(chapters: reads, quizzes: [], verses: [], features: [.library])
        let second = Island.build(chapters: reads, quizzes: [], verses: [], features: [.library])
        #expect(first.populated == second.populated)
        #expect(first.populated.count == 12)

        var previous = first.plots.map { (x: $0.x, y: $0.y, size: $0.size) }
        if let library = first.library { previous.append((library.x, library.y, library.size)) }
        for tile in first.populated {
            let skirt = (tile.y - 1...tile.y + 5).flatMap { y in (tile.x - 1...tile.x + 5).map { Island.Tile(x: $0, y: y) } }
            let inner = Set((tile.y..<(tile.y + 5)).flatMap { y in (tile.x..<(tile.x + 5)).map { Island.Tile(x: $0, y: y) } })
            #expect(previous.allSatisfy { other in
                let top = Set((other.y..<(other.y + other.size)).flatMap { y in (other.x..<(other.x + other.size)).map { Island.Tile(x: $0, y: y) } })
                return skirt.allSatisfy { !top.contains($0) }
            })
            #expect(previous.filter { $0.x == tile.x || $0.y == tile.y }.allSatisfy { other in
                let gapX = other.x > tile.x + 4 ? other.x - tile.x - 5 : tile.x > other.x + 4 ? tile.x - other.x - 5 : -1
                let gapY = other.y > tile.y + 4 ? other.y - tile.y - 5 : tile.y > other.y + 4 ? tile.y - other.y - 5 : -1
                return gapX < 0 && gapY < 0 || max(gapX, gapY) > 2
            })
            #expect(previous.contains { other in
                let gapX = other.x > tile.x + 4 ? other.x - tile.x - 5 : tile.x > other.x + 4 ? tile.x - other.x - 5 : -1
                let gapY = other.y > tile.y + 4 ? other.y - tile.y - 5 : tile.y > other.y + 4 ? tile.y - other.y - 5 : -1
                let overlapX = max(0, min(tile.x, other.x) + 4 - max(tile.x, other.x) + 1)
                let overlapY = max(0, min(tile.y, other.y) + 4 - max(tile.y, other.y) + 1)
                return (gapX >= 1 && gapX <= 3 && overlapY >= 3) || (gapY >= 1 && gapY <= 3 && overlapX >= 3)
            })
            _ = inner
            previous.append((tile.x, tile.y, tile.size))
        }
    }

    @Test("A saved Place position remains authoritative when populating")
    func savedPlacePositionWins() {
        let reads = FullBiblePreviewData.reads(firstBooks: 3)
        let saved = IslandPlacement(x: 11, y: 11, moved: true)
        let island = Island.build(chapters: reads, quizzes: [], verses: [], features: [.library], placements: ["genesis": saved])
        #expect(island.plots.first { $0.bookID == "genesis" }?.x == 11)
        #expect(island.plots.first { $0.bookID == "genesis" }?.y == 11)
    }
}
