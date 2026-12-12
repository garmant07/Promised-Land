import Testing
import Foundation
import CoreGraphics
import SwiftUI
@testable import Promised_Land

/// Level of detail scales with the window (so an iPad flattens the island like an iPhone), and a
/// window resize reuses the ground pictures made for the size it settled at.
@MainActor @Suite(.serialized)
struct IslandResizeLODTests {
    static let island = LODTests.island

    @Test("Windows under 700 pt keep the iPhone limits exactly")
    func narrowWindowsUnchanged() {
        for size in [CGSize(width: 375, height: 667), CGSize(width: 402, height: 874), CGSize(width: 430, height: 932),
                     CGSize(width: 699, height: 1000), CGSize(width: 507, height: 1133)] {
            let layout = IslandLayout(island: Self.island, size: size, zoom: 1)
            #expect(layout.lodFactor == 1)
            #expect(layout.lodU == layout.u)
        }
    }

    @Test("A whole-island overview counts as far out on iPad sizes too, in both orientations")
    func iPadOverviewIsFarOut() {
        let phone = IslandLayout(island: Self.island, size: CGSize(width: 402, height: 874), zoom: 1)
        #expect(phone.lodU < IslandLOD.middleShow)
        for size in [CGSize(width: 1032, height: 1376), CGSize(width: 1376, height: 1032), CGSize(width: 744, height: 1133),
                     CGSize(width: 1133, height: 744), CGSize(width: 1366, height: 1024)] {
            let layout = IslandLayout(island: Self.island, size: size, zoom: 1)
            #expect(layout.lodFactor >= 1)
            #expect(layout.lodU < IslandLOD.middleShow, "overview at \(size) should bake")
        }
    }

    @Test("The same relative zoom gives the same level of detail on an iPad as on an iPhone")
    func relativeZoomMatches() {
        let phone = IslandLayout(island: Self.island, size: CGSize(width: 402, height: 874), zoom: 1)
        let pad = IslandLayout(island: Self.island, size: CGSize(width: 1032, height: 1376), zoom: 1)
        for zoom in [1, 2, 4, 8] as [CGFloat] {
            let a = IslandLayout(island: Self.island, size: CGSize(width: 402, height: 874), zoom: zoom).lodU / phone.lodU
            let b = IslandLayout(island: Self.island, size: CGSize(width: 1032, height: 1376), zoom: zoom).lodU / pad.lodU
            #expect(abs(a - b) < 0.001)
        }
    }

    @Test("A resize reuses the settled size's ground and queues no new pictures")
    func resizeReusesGround() {
        let cache = IslandRenderCache.shared
        defer { cache.removeAll() }
        cache.removeAll()
        let full = CGSize(width: 1032, height: 1376)
        let resized = CGSize(width: 900, height: 1200)
        let first = cache.frame(island: Self.island, size: full, insets: EdgeInsets(), zoom: 1, pan: .zero,
                                overrides: [:], hidden: [], deferMissing: true)
        cache.drainNow()
        #expect(first?.ground.isEmpty == false)
        let during = cache.frame(island: Self.island, size: resized, insets: EdgeInsets(), zoom: 1, pan: .zero,
                                 overrides: [:], hidden: [], deferMissing: true)
        // Pictures for the old size are drawn, scaled into place; nothing is queued for the new size yet.
        #expect(during?.ground.isEmpty == false)
        #expect(cache.pendingCount == 0)
    }
}
