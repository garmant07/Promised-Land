import Testing
import SwiftUI
@testable import Promised_Land

@MainActor
struct GrowthHoldingTests {
    @Test("A held scene keeps the pieces from its earlier stage")
    func heldScene() throws {
        let island = Island.single(bookID: "genesis", distinct: 10, totalReads: 10)
        let cache = IslandRenderCache.shared
        defer { cache.removeAll() }
        for stage in [1, 5] {
            let frame = try #require(cache.frame(island: island, size: CGSize(width: 390, height: 844),
                                                 insets: EdgeInsets(), zoom: 2, pan: .zero,
                                                 overrides: [0: CGFloat(stage)], hidden: [], bake: false))
            let held = frame.layers.compactMap { layer -> Island.Item? in
                guard case .item(let item) = layer, item.source.bookID == "genesis" else { return nil }
                return item
            }.first
            let item = try #require(held)
            #expect(SceneSystem.activeEvents(for: item) == SceneSystem.activeEvents(for: "genesis", at: stage))
        }
    }
}
