import Testing
import Foundation
import CoreGraphics
import SwiftUI
@testable import Promised_Land

/// Stage 34: a pinch zooms and pans together. The spot of island under the fingers stays under the
/// point between them as they move, and adding or lifting a finger never makes the island jump.
@MainActor
struct PinchPanTests {
    static let size = CGSize(width: 390, height: 844)
    static let insets = EdgeInsets(top: 120, leading: 8, bottom: 118, trailing: 8)
    static let island = LODTests.island
    static var centre: CGPoint { IslandCamera.freeCentre(size: size, insets: insets) }
    static var maxZoom: CGFloat { IslandLayout.maxZoom(island: island, size: size, insets: insets) }

    /// The island grid point under a screen point.
    private func spot(_ point: CGPoint, zoom: CGFloat, pan: CGSize) -> CGPoint {
        IslandLayout(island: Self.island, size: Self.size, insets: Self.insets, zoom: zoom).panned(pan).grid(point)
    }

    private func expectClose(_ a: CGPoint, _ b: CGPoint, _ tolerance: CGFloat = 0.001,
                             sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(abs(a.x - b.x) < tolerance && abs(a.y - b.y) < tolerance, "\(a) vs \(b)", sourceLocation: sourceLocation)
    }

    @Test("Fingers moving and spreading together keep the island spot under the point between them")
    func moveAndSpread() {
        var zoom: CGFloat = 2, pan = CGSize(width: 30, height: -20)
        let start = CGPoint(x: 150, y: 400)
        let held = spot(start, zoom: zoom, pan: pan)
        var pinch = PinchPan(zoom: zoom, pan: pan, at: start, scale: 1, touches: 2)
        for i in 1...60 {
            let t = CGFloat(i) / 60
            let point = CGPoint(x: 150 + 80 * t, y: 400 - 70 * t)
            (zoom, pan) = pinch.update(scale: 1 + 0.8 * t, at: point, touches: 2, zoom: zoom, pan: pan,
                                       maxZoom: Self.maxZoom, centre: Self.centre)
            expectClose(spot(point, zoom: zoom, pan: pan), held)
        }
        #expect(zoom > 3)
    }

    @Test("Fingers moving without spreading keep the zoom and pan exactly with them")
    func moveWithoutSpread() {
        let fromPan = CGSize(width: -12, height: 44)
        var zoom: CGFloat = 2.5, pan = fromPan
        let start = CGPoint(x: 200, y: 420)
        var pinch = PinchPan(zoom: zoom, pan: pan, at: start, scale: 1.03, touches: 2)
        for i in 1...30 {
            let point = CGPoint(x: 200 - CGFloat(i) * 3, y: 420 + CGFloat(i) * 2)
            (zoom, pan) = pinch.update(scale: 1.03, at: point, touches: 2, zoom: zoom, pan: pan,
                                       maxZoom: Self.maxZoom, centre: Self.centre)
            #expect(zoom == 2.5)
            #expect(abs(pan.width - (fromPan.width + point.x - start.x)) < 0.0001)
            #expect(abs(pan.height - (fromPan.height + point.y - start.y)) < 0.0001)
        }
    }

    @Test("Two fingers to one and back to two: no jump in zoom or pan, and one finger pans at a fixed zoom")
    func fingerCountChanges() {
        // Start near the closest zoom so the spread goes past the limit (the rubber band) too.
        var zoom = Self.maxZoom * 0.9, pan = CGSize(width: 10, height: 10)
        var point = CGPoint(x: 180, y: 420)
        var pinch = PinchPan(zoom: zoom, pan: pan, at: point, scale: 1, touches: 2)
        var scale: CGFloat = 1
        for _ in 1...20 {
            scale += 0.03; point.x += 2
            (zoom, pan) = pinch.update(scale: scale, at: point, touches: 2, zoom: zoom, pan: pan,
                                       maxZoom: Self.maxZoom, centre: Self.centre)
        }
        #expect(zoom > Self.maxZoom)

        // One finger lifts: the point jumps to the finger left down, the recogniser's scale is stale.
        let before = (zoom, pan)
        point = CGPoint(x: point.x + 45, y: point.y - 30)
        (zoom, pan) = pinch.update(scale: scale, at: point, touches: 1, zoom: zoom, pan: pan,
                                   maxZoom: Self.maxZoom, centre: Self.centre)
        #expect(zoom == before.0)
        expectClose(CGPoint(x: pan.width, y: pan.height), CGPoint(x: before.1.width, y: before.1.height), 0.0001)
        // That finger keeps panning, exactly, at a fixed zoom.
        let oneFrom = (zoom, pan, point)
        for i in 1...10 {
            point = CGPoint(x: oneFrom.2.x - CGFloat(i) * 4, y: oneFrom.2.y + CGFloat(i) * 5)
            (zoom, pan) = pinch.update(scale: scale + 0.2, at: point, touches: 1, zoom: zoom, pan: pan,
                                       maxZoom: Self.maxZoom, centre: Self.centre)
            #expect(zoom == oneFrom.0)
            #expect(abs(pan.width - (oneFrom.1.width + point.x - oneFrom.2.x)) < 0.0001)
            #expect(abs(pan.height - (oneFrom.1.height + point.y - oneFrom.2.y)) < 0.0001)
        }

        // A second finger comes back: the point jumps again and the recogniser's scale is different.
        let again = (zoom, pan)
        point = CGPoint(x: point.x - 60, y: point.y + 25)
        scale = 0.85
        (zoom, pan) = pinch.update(scale: scale, at: point, touches: 2, zoom: zoom, pan: pan,
                                   maxZoom: Self.maxZoom, centre: Self.centre)
        #expect(zoom == again.0)
        expectClose(CGPoint(x: pan.width, y: pan.height), CGPoint(x: again.1.width, y: again.1.height), 0.0001)
        // And pinching on keeps the new spot under the fingers.
        let held = spot(point, zoom: zoom, pan: pan)
        for _ in 1...20 {
            scale -= 0.02; point.y -= 3
            (zoom, pan) = pinch.update(scale: scale, at: point, touches: 2, zoom: zoom, pan: pan,
                                       maxZoom: Self.maxZoom, centre: Self.centre)
            expectClose(spot(point, zoom: zoom, pan: pan), held)
        }
        #expect(zoom < again.0)
    }

    @Test("Letting go past a zoom limit settles about the latest finger position")
    func releaseSettlesAboutLatestPoint() {
        var zoom = Self.maxZoom * 0.8, pan = CGSize.zero
        var point = CGPoint(x: 160, y: 380)
        var pinch = PinchPan(zoom: zoom, pan: pan, at: point, scale: 1, touches: 2)
        for i in 1...40 {
            point = CGPoint(x: 160 + CGFloat(i) * 2, y: 380 + CGFloat(i))
            (zoom, pan) = pinch.update(scale: 1 + CGFloat(i) * 0.05, at: point, touches: 2, zoom: zoom, pan: pan,
                                       maxZoom: Self.maxZoom, centre: Self.centre)
        }
        #expect(zoom > Self.maxZoom)
        let held = spot(point, zoom: zoom, pan: pan)
        let settledPan = pinch.released(zoom: zoom, pan: pan, settled: Self.maxZoom, centre: Self.centre)
        expectClose(spot(point, zoom: Self.maxZoom, pan: settledPan), held)
    }
}
