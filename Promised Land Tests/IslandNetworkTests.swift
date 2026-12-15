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

        #expect(island.tiles.count == 1_663)
        #expect(result.routes.count == 50)
        #expect(routeSignature(result) == 8_290_488_937_896_291_436)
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

        #expect(island.tiles.count == 2_820)
        #expect(result.routes.count == 78)
        #expect(routeSignature(result) == 2_754_852_695_905_896_189)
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
}
