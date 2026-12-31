import Testing
import Foundation
import CoreGraphics
import SwiftUI
@testable import Promised_Land

/// Section 4j: what's on screen keeps its own pictures through a pan even if the system empties the
/// cache; people are never drawn a frame behind; turning from close in zooms out first.
@MainActor
struct PanGlitchTests {
    @Test("Anyone moving redraws the people layer at once, even within one tick; a pure pan doesn't")
    func peopleNeverLag() {
        func key(pan: CGSize, feet: CGPoint) -> PeopleLayerKey {
            // As the island view builds it: positions in the world's own coordinates (view point − slide).
            let slide = PanStep.offset(pan)
            return PeopleLayerKey(drawPan: PanStep.drawPan(pan), zoom: 2, time: 7, people: ["me"],
                                  places: [Int(((feet.x + pan.width - slide.width) * 8).rounded()), Int(((feet.y + pan.height - slide.height) * 8).rounded())],
                                  over: [[]], poses: [.init(facing: .downRight)], avatar: 1, zooming: false, size: CGSize(width: 390, height: 844))
        }
        let feet = CGPoint(x: 100, y: 200)   // where they stand, before the pan
        // Panning within a step: the same drawing, only moved.
        #expect(key(pan: CGSize(width: 3, height: 4), feet: feet) == key(pan: CGSize(width: 21, height: -17), feet: feet))
        // Someone sets off (same tick of the clock): redrawn straight away.
        #expect(key(pan: CGSize(width: 3, height: 4), feet: feet) != key(pan: CGSize(width: 3, height: 4), feet: CGPoint(x: 101, y: 200)))
    }
}

extension ImageRenderingTests {
@MainActor @Suite
struct HeldPictureTests {
    static let island = LODTests.island
    static let size = CGSize(width: 359, height: 791)

    @Test("If the system empties the picture cache mid-pan, what's on screen keeps its own pictures (no stand-ins)")
    func survivesMemoryWarning() {
        let wasEnabled = PerfProbe.enabled
        PerfProbe.enabled = true
        defer { PerfProbe.enabled = wasEnabled }
        let cache = IslandRenderCache.shared
        defer { cache.removeAll(); cache.interacting = false }
        let canvas = CGRect(origin: .zero, size: PanStep.canvasSize(Self.size))
        func frame(_ pan: CGSize) -> IslandRenderCache.Frame? {
            cache.frame(island: Self.island, size: Self.size, insets: EdgeInsets(), zoom: 3, pan: PanStep.drawPan(pan),
                        overrides: [:], hidden: [], viewport: canvas, deferMissing: true)
        }
        let start = CGSize(width: 10, height: 10)
        _ = frame(start)                 // the view as it is (rendered)
        cache.interacting = true         // a finger is down
        cache.simulateMemoryWarning()    // the system empties the cache
        let before = cache.renders
        // Panning within the same step: everything drawn is still this zoom's own picture.
        for i in 0..<20 {
            let f = frame(CGSize(width: start.width + CGFloat(i), height: start.height - CGFloat(i)))
            #expect(f?.ground.allSatisfy { $0.clip == nil } == true, "a stand-in was drawn on frame \(i)")
            #expect(cache.pendingCount == 0)
        }
        #expect(cache.renders == before)
    }

    @Test("A memory warning and a trip to the background empty the cache; the island redraws fully afterwards")
    func purgeRecovers() {
        let cache = IslandRenderCache.shared
        defer { cache.removeAll(); cache.interacting = false }
        func frame() -> IslandRenderCache.Frame? {
            cache.frame(island: Self.island, size: Self.size, insets: EdgeInsets(), zoom: 3, pan: .zero,
                        overrides: [:], hidden: [], deferMissing: true)
        }
        let before = frame()
        #expect(before?.ground.isEmpty == false)
        cache.purge(keepingOnScreen: false)       // background: nothing kept
        #expect(cache.fallbackBytesForTesting == 0 && cache.pendingCount == 0)
        let after = frame()                       // nothing cached at any zoom: made now, never left out
        #expect(after?.ground.count == before?.ground.count)
        #expect(after?.ground.allSatisfy { $0.clip == nil } == true)
        #expect(after?.layers.count == before?.layers.count)
    }

    @Test("The picture budget follows the device's memory, and fallbacks stay inside their limit")
    func budgetsAreBounded() {
        let gib: UInt64 = 1_073_741_824
        let mib = 1024 * 1024
        #expect(IslandRenderCache.imageBudget(forPhysicalMemory: 3 * gib) == 128 * mib)
        #expect(IslandRenderCache.imageBudget(forPhysicalMemory: 4 * gib) == 192 * mib)
        #expect(IslandRenderCache.imageBudget(forPhysicalMemory: 6 * gib) == 256 * mib)
        #expect(IslandRenderCache.imageBudget(forPhysicalMemory: 16 * gib) == 256 * mib)
        let cache = IslandRenderCache.shared
        defer { cache.removeAll(); cache.interacting = false }
        for zoom in [1.0, 2, 4, 8, 16, 32, 64] {
            _ = cache.frame(island: Self.island, size: Self.size, insets: EdgeInsets(), zoom: zoom, pan: .zero,
                            overrides: [:], hidden: [])
        }
        #expect(cache.fallbackBytesForTesting <= cache.fallbackLimitForTesting)
        #expect(cache.partialCountForTesting <= 8)
    }
}
}
