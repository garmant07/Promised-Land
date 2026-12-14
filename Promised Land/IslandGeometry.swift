import SwiftUI

// MARK: - Layout

/// Maps island grid coordinates to points, scaled so the whole island fits inside the
/// area left by `insets`, then zoomed about that area's centre.
/// Panning is applied by the view as an offset (see `IslandHitTester`).
struct IslandLayout {
    let scale: CGFloat      // points per grid half-unit (a tile is 2 × scale wide)
    private(set) var origin: CGPoint
    let depth: CGFloat      // height of the earth sides
    let zoom: CGFloat
    /// The scale that fits the whole island (zoom 1), and the furthest you can zoom in.
    let fit: CGFloat
    let maxZoom: CGFloat
    let islandSignature: Int

    /// Zoom 1 shows the whole island with a margin. Zooming in goes at least to 4×, and further
    /// on big islands: until a tile is over a third of the screen across, so a single Place
    /// (3–6 tiles) can fill the screen and a building be looked at up close.
    static let minZoom: CGFloat = 1, baseMaxZoom: CGFloat = 4
    /// Points per half tile when fully zoomed in, for a free area this wide.
    static func closestScale(width: CGFloat) -> CGFloat { max(45, width / 5.5) }

    static func maxZoom(island: Island, size: CGSize, insets: EdgeInsets = EdgeInsets()) -> CGFloat {
        IslandLayout(island: island, size: size, insets: insets).maxZoom
    }

    /// Iso bounds of the island's tiles (worked out once, not every frame).
    private static var boundsMemo: [Int: (minX: CGFloat, maxX: CGFloat, minY: CGFloat, maxY: CGFloat)] = [:]

    /// How far past the limits a pinch may go (it rubber-bands back on release). The camera keeps
    /// its zoom inside this too, so every layer works from the very same number.
    static func clampedZoom(_ zoom: CGFloat, maxZoom: CGFloat) -> CGFloat { min(maxZoom * 1.3, max(minZoom * 0.75, zoom)) }

    init(island: Island, size: CGSize, insets: EdgeInsets = EdgeInsets(), zoom: CGFloat = 1) {
        islandSignature = island.signature
        // Iso units: X = gx - gy, Y = (gx + gy) / 2.
        var minX = CGFloat.infinity, maxX = -CGFloat.infinity, minY = CGFloat.infinity, maxY = -CGFloat.infinity
        var memoKey: Int?
        if island.signature != 0 {
            var h = Hasher(); h.combine(island.signature); memoKey = h.finalize()
        }
        if let memoKey, let b = Self.boundsMemo[memoKey] {
            (minX, maxX, minY, maxY) = (b.minX, b.maxX, b.minY, b.maxY)
        } else {
            for t in island.tiles {
                for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                    let gx = CGFloat(t.x + dx), gy = CGFloat(t.y + dy)
                    minX = min(minX, gx - gy); maxX = max(maxX, gx - gy)
                    minY = min(minY, (gx + gy) / 2); maxY = max(maxY, (gx + gy) / 2)
                }
            }
            if island.tiles.isEmpty { minX = -1; maxX = 1; minY = 0; maxY = 1 }
            if let memoKey {
                if Self.boundsMemo.count > 64 { Self.boundsMemo.removeAll() }
                Self.boundsMemo[memoKey] = (minX, maxX, minY, maxY)
            }
        }
        let area = CGSize(width: max(1, size.width - insets.leading - insets.trailing),
                          height: max(1, size.height - insets.top - insets.bottom))
        let depthUnits: CGFloat = 0.3, headroom: CGFloat = 1.3
        let w = maxX - minX, h = maxY - minY + depthUnits + headroom
        let fit = min(area.width / w, area.height / h, 92)
        self.fit = fit
        maxZoom = max(Self.baseMaxZoom, Self.closestScale(width: area.width) / fit)
        // A little past either limit is allowed while pinching (it rubber-bands back on release).
        let z = Self.clampedZoom(zoom, maxZoom: maxZoom)
        let fitOrigin = CGPoint(x: insets.leading + (area.width - w * fit) / 2 - minX * fit,
                                y: insets.top + (area.height - h * fit) / 2 + headroom * fit - minY * fit)
        let centre = CGPoint(x: insets.leading + area.width / 2, y: insets.top + area.height / 2)
        scale = fit * z
        self.zoom = z
        depth = depthUnits * scale
        origin = CGPoint(x: centre.x + (fitOrigin.x - centre.x) * z, y: centre.y + (fitOrigin.y - centre.y) * z)
    }

    func point(_ gx: CGFloat, _ gy: CGFloat) -> CGPoint {
        return CGPoint(x: origin.x + (gx - gy) * scale, y: origin.y + (gx + gy) / 2 * scale)
    }

    /// The grid position under a point (the inverse of `point`).
    func grid(_ p: CGPoint) -> CGPoint {
        let X = (p.x - origin.x) / scale, Y = (p.y - origin.y) / scale
        return CGPoint(x: Y + X / 2, y: Y - X / 2)
    }

    /// The same layout, slid by a pan offset. The island is drawn with the pan built in, so the
    /// drawing always fills the screen however far you zoom and pan.
    func panned(_ d: CGSize) -> IslandLayout {
        var l = self
        l.origin = CGPoint(x: origin.x + d.width, y: origin.y + d.height)
        return l
    }

    /// Drawing order: things lower on screen are in front.
    func depth(_ gx: CGFloat, _ gy: CGFloat) -> CGFloat { point(gx, gy).y }

    /// Size unit for drawing things, so they scale with the tiles.
    var u: CGFloat { scale / 22 }
}

// MARK: - Tapping

/// A touch only counts as a tap if the finger barely moved; anything more is a pan.
enum TapClassifier {
    static let slop: CGFloat = 10
    static func isTap(translation: CGSize) -> Bool { hypot(translation.width, translation.height) < slop }
}

/// Finds the island item under a touch, through the shared `HitPicker`: each item's ground
/// patch, plus the bounds of what is actually drawn (from the same numbers the painter uses),
/// in reverse depth order, with a 44pt minimum target.
enum IslandHitTester {
    /// Small things are always at least this easy to hit (in points).
    static let minimumTarget: CGFloat = 44

    /// - Parameters:
    ///   - point: the touch, in the island view's coordinates.
    ///   - pan: the view's current pan offset (subtracted before mapping to the grid).
    /// - Returns: the index of the front-most item under the touch, or nil for empty ground.
    static func hit(point: CGPoint, layout: IslandLayout, pan: CGSize = .zero, items: [Island.Item],
                       plots: [Island.Plot] = []) -> Int? {
        let p = CGPoint(x: point.x - pan.width, y: point.y - pan.height)
        return HitPicker.pick(p, from: candidates(at: p, layout: layout, items: items, plots: plots), minimumTarget: minimumTarget)
    }

    static func directHit(point: CGPoint, layout: IslandLayout, pan: CGSize = .zero, items: [Island.Item],
                          plots: [Island.Plot] = []) -> Int? {
        let p = CGPoint(x: point.x - pan.width, y: point.y - pan.height)
        return HitPicker.direct(p, from: candidates(at: p, layout: layout, items: items, plots: plots))
    }

    static func fallbackHit(point: CGPoint, layout: IslandLayout, pan: CGSize = .zero, items: [Island.Item],
                            plots: [Island.Plot] = []) -> Int? {
        let p = CGPoint(x: point.x - pan.width, y: point.y - pan.height)
        return HitPicker.nearestFallback(p, from: candidates(at: p, layout: layout, items: items, plots: plots),
                                          minimumTarget: minimumTarget)
    }

    static func candidates(at p: CGPoint, layout: IslandLayout, items: [Island.Item],
                           plots: [Island.Plot] = []) -> [HitCandidate<Int>] {
        let g = layout.grid(p)
        return items.enumerated().filter { _, item in
            if case .forest = item.source { return false }
            return true
        }.map { i, item in
            let bookID = item.source.bookID
            let plot = bookID.flatMap { id in plots.first { $0.bookID == id } }
            let isPlace = item.source.isPlace
            let art = IslandPainter.artRegion(of: item, layout: layout)
            return HitCandidate(id: i, depth: layout.depth(item.gx, item.gy),
                                onGround: isPlace ? (plot?.rect.contains(g) ?? false) : item.footprint.contains(g),
                                bounds: IslandPainter.drawnBounds(of: item, layout: layout),
                                art: art, allowsFallback: !isPlace)
        }
    }

    /// The drawn shape of code-drawn things, in view points (sizes match the painters).
    static func shape(of item: Island.Item, base: CGPoint, u: CGFloat) -> CGRect {
        switch item.kind {
        case .piece:
            return rect(PlaceArt.size(item), base: base, u: u)
        case .flourish:
            return .zero
        case .reward(let kind):
            return rect(RewardArt.size(kind), base: base, u: u)
        case .tree:
            return rect(CGSize(width: 18, height: 30), base: base, u: u)
        case .extra(let kind):
            return rect(PlaceArt.extraSize(kind), base: base, u: u)
        case .library:
            return rect(LibraryArt.size(LibraryArt.stage(of: item)), base: base, u: u)
        case .throne:
            return rect(CGSize(width: 46, height: 66), base: base, u: u)
        }
    }

    private static func rect(_ size: CGSize, base: CGPoint, u: CGFloat) -> CGRect {
        CGRect(x: base.x - size.width / 2 * u, y: base.y - size.height * u, width: size.width * u, height: size.height * u + 2 * u)
    }
}

// MARK: - Painter hit geometry

extension IslandPainter {
    /// The visible art region, using a cached alpha mask for sprite-backed Place art.
    static func artRegion(of item: Island.Item, layout: IslandLayout) -> HitRegion? {
        let base = layout.point(item.gx, item.gy)
        if case .place = item.source, SceneSystem.isSceneBook(item.source.bookID ?? "") {
            let parts = SceneSystem.artRegions(item: item, u: layout.u).map {
                HitRegion.Part(bounds: $0.bounds.offsetBy(dx: base.x, dy: base.y), alpha: $0.alpha)
            }
            return parts.isEmpty ? nil : HitRegion(parts: parts)
        }
        guard case .piece(let kind) = item.kind,
              case .place(let bookID, _) = item.source,
              let custom = ArtAssets.place(bookID, piece: kind.rawValue, level: max(1, item.level)) else {
            return nil
        }
        let tileWidth = layout.scale * 2
        let scale = tileWidth / ArtAssets.pointsPerTile * (ArtAssets.spriteMultipliers[custom.name] ?? 1)
        let size = CGSize(width: custom.size.width * scale, height: custom.size.height * scale)
        let anchor = CGPoint(x: custom.anchor.x * size.width, y: custom.anchor.y * size.height)
        let rect = CGRect(x: base.x - anchor.x, y: base.y - anchor.y, width: size.width, height: size.height)
        return HitRegion(bounds: rect, alpha: LandmarkMiniCache.alphaMask(custom.name, custom.image))
    }

    /// Where an image-based item is drawn, relative to its ground point. Shared by drawing and tapping.
    static func imageRect(_ art: LandmarkImage, item _: Island.Item, tileWidth: CGFloat) -> CGRect {
        // The Library's picture covers a 3-tile footprint; it's shown on its 2 × 2 spot.
        let k = tileWidth / Iso.tileWidth * 0.95 * 2 / 3
        let w = art.pointSize.width * k, h = art.pointSize.height * k
        return CGRect(x: -w / 2, y: -(1 - art.anchor.y) * h, width: w, height: h)
    }

    /// The bounds of what's actually drawn for an item, in view points (before panning).
    static func drawnBounds(of item: Island.Item, layout: IslandLayout) -> CGRect {
        let base = layout.point(item.gx, item.gy)
        if case .place = item.source, SceneSystem.isSceneBook(item.source.bookID ?? "") {
            return SceneSystem.localBounds(item: item, u: layout.u).offsetBy(dx: base.x, dy: base.y)
        }
        if let region = artRegion(of: item, layout: layout) {
            return region.bounds
        }
        guard let art = art(for: item) else {
            return IslandHitTester.shape(of: item, base: base, u: layout.u)
        }
        let rect = imageRect(art, item: item, tileWidth: layout.scale * 2).offsetBy(dx: base.x, dy: base.y)
        let visible = LandmarkMiniCache.opaqueUnitRect(item.kind, level: item.level, art)
        return CGRect(x: rect.minX + visible.minX * rect.width, y: rect.minY + visible.minY * rect.height,
                      width: visible.width * rect.width, height: visible.height * rect.height)
    }
}
