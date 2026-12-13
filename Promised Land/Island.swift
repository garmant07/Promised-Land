import SwiftUI


// MARK: - Drawing

enum IslandPainter {
    /// The ground: sand on two soft layers of earth, a shallow band and foam where it meets
    /// the sea, and a warmer courtyard for each book's plot.
    /// - Parameter visible: only tiles near this rect (in the layout's points) are drawn, so a
    ///   ground chunk draws just its own part of a big island.
    static func drawTiles(_ c: inout GraphicsContext, island: Island, layout: IslandLayout, visible: CGRect? = nil) {
        let set = Set(island.tiles)
        let reach = layout.scale * 2 + layout.u * 30 + layout.depth
        let near: (Island.Tile) -> Bool = { t in
            guard let visible else { return true }
            let p = layout.point(CGFloat(t.x) + 0.5, CGFloat(t.y) + 0.5)
            return visible.insetBy(dx: -reach, dy: -reach).contains(p)
        }
        let tiles = visible == nil ? island.tiles : island.tiles.filter(near)
        func corners(_ t: Island.Tile) -> [CGPoint] {
            [layout.point(CGFloat(t.x), CGFloat(t.y)), layout.point(CGFloat(t.x + 1), CGFloat(t.y)),
             layout.point(CGFloat(t.x + 1), CGFloat(t.y + 1)), layout.point(CGFloat(t.x), CGFloat(t.y + 1))]
        }
        let round = StrokeStyle(lineWidth: layout.u * 3, lineJoin: .round)
        let down = layout.depth, half = layout.depth * 0.42

        // Shallow water and foam around the shore, at sea level.
        let base = Path { p in
            for t in tiles { p.addLines(corners(t).map { CGPoint(x: $0.x, y: $0.y + down) }); p.closeSubpath() }
        }
        c.stroke(base, with: .color(Earthy.shallow), style: StrokeStyle(lineWidth: layout.u * 30, lineJoin: .round))
        c.stroke(base, with: .color(Earthy.foam), style: StrokeStyle(lineWidth: layout.u * 9, lineJoin: .round))

        // Earth sides where the edge faces you: an upper and a lower layer, left lighter.
        func side(_ a: CGPoint, _ b: CGPoint, top: Color, bottom: Color) {
            let upper = Path { $0.addLines([a, b, CGPoint(x: b.x, y: b.y + half), CGPoint(x: a.x, y: a.y + half)]); $0.closeSubpath() }
            let lower = Path { $0.addLines([CGPoint(x: a.x, y: a.y + half), CGPoint(x: b.x, y: b.y + half),
                                            CGPoint(x: b.x, y: b.y + down), CGPoint(x: a.x, y: a.y + down)]); $0.closeSubpath() }
            c.fill(lower, with: .color(bottom)); c.stroke(lower, with: .color(bottom), style: round)
            c.fill(upper, with: .color(top)); c.stroke(upper, with: .color(top), style: round)
        }
        // Neighbour across each edge (corner i to i + 1).
        let across = [(0, -1), (1, 0), (0, 1), (-1, 0)]
        for t in tiles.sorted(by: { corners($0).map(\.y).max()! < corners($1).map(\.y).max()! }) {
            let q = corners(t)
            let bottom = q.indices.max { q[$0].y < q[$1].y }!
            // The two edges meeting at the lowest corner face the viewer.
            for edge in [(bottom + 3) % 4, bottom] {
                let n = across[edge]
                guard !set.contains(Island.Tile(x: t.x + n.0, y: t.y + n.1)) else { continue }
                let a = q[edge], b = q[(edge + 1) % 4]
                let isLeft = min(a.x, b.x) < q[bottom].x - 0.5
                side(a.x < b.x ? a : b, a.x < b.x ? b : a, top: isLeft ? Earthy.strataLeftTop : Earthy.strataRightTop,
                     bottom: isLeft ? Earthy.strataLeft : Earthy.strataRight)
            }
        }
        // The top, as one seamless sheet of sand.
        let top = Path { p in for t in tiles { p.addLines(corners(t)); p.closeSubpath() } }
        c.fill(top, with: .color(Earthy.ground))
        c.stroke(top, with: .color(Earthy.ground), style: round)

        // Each Place gets a soft, warmer patch of ground.
        for plot in island.allPlots {
            let inset: CGFloat = 0.3
            let x0 = CGFloat(plot.x) + inset, y0 = CGFloat(plot.y) + inset
            let x1 = CGFloat(plot.x + plot.size) - inset, y1 = CGFloat(plot.y + plot.size) - inset
            let yard = Path { $0.addLines([layout.point(x0, y0), layout.point(x1, y0), layout.point(x1, y1), layout.point(x0, y1)]); $0.closeSubpath() }
            let tint = plot.bookID == IslandPlacement.forestKey ? Color(hex: "#E3DCA6") : Earthy.groundWarm
            c.fill(yard, with: .color(tint.opacity(0.7)))
            c.stroke(yard, with: .color(tint.opacity(0.7)), style: StrokeStyle(lineWidth: layout.u * 14, lineJoin: .round))
        }
        drawRoads(&c, island: island, layout: layout)
        // A few light patches, so the sand isn't flat.
        for t in tiles where Noise.hash(t.x, t.y, seed: 41) > 0.9 {
            let p = layout.point(CGFloat(t.x) + 0.5, CGFloat(t.y) + 0.5)
            let w = layout.u * (10 + 8 * Noise.hash(t.x, t.y, seed: 43))
            c.fill(Path(ellipseIn: CGRect(x: p.x - w, y: p.y - w * 0.32, width: 2 * w, height: w * 0.64)), with: .color(Earthy.groundLight))
        }
    }

    /// Soft dirt roads between Places, through the middle of their tiles.
    static func drawRoads(_ c: inout GraphicsContext, island: Island, layout: IslandLayout) {
        guard !island.roads.isEmpty else { return }
        let path = Path { p in
            for road in island.roads where road.count > 1 {
                p.move(to: layout.point(CGFloat(road[0].x) + 0.5, CGFloat(road[0].y) + 0.5))
                for t in road.dropFirst() { p.addLine(to: layout.point(CGFloat(t.x) + 0.5, CGFloat(t.y) + 0.5)) }
            }
        }
        c.stroke(path, with: .color(Earthy.groundWarm), style: StrokeStyle(lineWidth: layout.scale * 0.62, lineCap: .round, lineJoin: .round))
        c.stroke(path, with: .color(Earthy.path), style: StrokeStyle(lineWidth: layout.scale * 0.42, lineCap: .round, lineJoin: .round))
    }

    /// Gentle waves on the sea around the island (drawn under it, animated by `time`). Their
    /// spots are worked out once per island; only those on screen are drawn.
    static func drawWaves(_ c: inout GraphicsContext, island: Island, layout: IslandLayout, time: Double, visible: CGRect? = nil) {
        let u = layout.u
        let w = 7 * u, h = 2.2 * u
        for spot in WaveSpots.spots(island) {
            let drift = sin(time * 0.7 + spot.phase) * 0.12
            let p = layout.point(spot.x + 0.5 + drift, spot.y + 0.5)
            if let visible, !visible.contains(p) { continue }
            let alpha = 0.35 + 0.35 * sin(time * 1.1 + spot.phase)
            let wave = Path { path in
                path.move(to: CGPoint(x: p.x - w, y: p.y + layout.depth))
                path.addQuadCurve(to: CGPoint(x: p.x, y: p.y + layout.depth), control: CGPoint(x: p.x - w / 2, y: p.y + layout.depth - h))
                path.addQuadCurve(to: CGPoint(x: p.x + w, y: p.y + layout.depth), control: CGPoint(x: p.x + w / 2, y: p.y + layout.depth - h))
            }
            c.stroke(wave, with: .color(Earthy.foam.opacity(max(0, alpha))), style: StrokeStyle(lineWidth: 1.4 * u, lineCap: .round))
        }
    }

    /// The open sea: wave marks over the whole of `visible`, however far out you zoom, in one tiled
    /// fill of a small cached picture. The tiling is anchored to the island's grid (it pans, zooms
    /// and turns with the island) and lies under the land, which covers it. A gentle overall shimmer
    /// keeps it alive; the surf along the coast is drawn separately (`drawWaves`).
    static func drawOpenSea(_ c: inout GraphicsContext, island: Island, layout: IslandLayout, time: Double, visible: CGRect) {
        guard let tile = OpenSea.tile() else { return }
        let fill = OpenSea.fill(layout: layout)
        var g = c
        g.opacity = 0.75 + 0.25 * sin(time * 0.9)
        g.fill(Path(visible), with: .tiledImage(Image(decorative: tile, scale: OpenSea.tileScale), origin: fill.origin,
                                                 sourceRect: CGRect(x: 0, y: 0, width: 1, height: 1), scale: fill.scale))
    }

    static func drawItem(_ c: inout GraphicsContext, _ item: Island.Item, layout: IslandLayout, scale: CGFloat = 1,
                         sceneLayer: SceneLayer = .all) {
        let p = layout.point(item.gx, item.gy)
        var g = c
        g.translateBy(x: p.x, y: p.y)
        g.scaleBy(x: scale, y: scale)
        draw(&g, item, u: layout.u, tileWidth: layout.scale * 2, sceneLayer: sceneLayer)
    }

    /// Draws an item around the context's origin (its ground point), as `drawItem` does.
    static func drawAtOrigin(_ c: inout GraphicsContext, _ item: Island.Item, u: CGFloat, sceneLayer: SceneLayer = .all) {
        draw(&c, item, u: u, tileWidth: u * 44, sceneLayer: sceneLayer)
    }

    private static func draw(_ c: inout GraphicsContext, _ item: Island.Item, u: CGFloat, tileWidth: CGFloat,
                             sceneLayer: SceneLayer = .all) {
        if let art = art(for: item) {
            c.draw(Image(decorative: art.image, scale: 2), in: imageRect(art, item: item, tileWidth: tileWidth))
            return
        }
        let pen = IsoPen(c: c, u: u)
        switch item.kind {
        case .piece(let kind):
            if case .place = item.source, SceneSystem.isSceneBook(item.source.bookID ?? "") {
                SceneSystem.draw(&c, item: item, u: u, layer: sceneLayer)
                return
            }
            if case .place(let bookID, _) = item.source,
               let custom = ArtAssets.place(bookID, piece: kind.rawValue, level: max(1, item.level)) {
                drawCustom(&c, custom, tileWidth: tileWidth)
                return
            }
            PlaceArt.draw(pen, item: item, kind: kind, side: item.facing)
        case .flourish:
            PlaceArt.flourish(pen, count: Int(item.growth), span: item.span, seed: item.seed)
        case .reward(let kind):
            RewardArt.draw(pen, kind, seed: item.seed)
        case .tree:
            PlaceArt.forestTree(pen, seed: item.seed)
        case .extra(let kind):
            PlaceArt.extra(pen, kind, seed: item.seed)
        case .library:
            let stage = LibraryArt.stage(of: item)
            if let custom = LibraryArt.custom(stage) {
                drawCustom(&c, custom, tileWidth: tileWidth)
                return
            }
            LibraryArt.draw(pen, item: item)
        case .throne:
            ThroneArt.draw(pen)
        }
    }

    /// Hand-made art, bottom-centre on the ground point, at `ArtAssets.pointsPerTile` per tile.
    private static func drawCustom(_ c: inout GraphicsContext, _ art: ArtAssets.Art, tileWidth: CGFloat) {
        ArtAssets.draw(art, in: &c, at: .zero, tileWidth: tileWidth)
    }

    /// The pre-drawn picture for image-based kinds. None on the island now: the Library is drawn
    /// in code for its stage (LibraryArt); `LandmarkMiniCache.library()` stays for the reading lists.
    static func art(for item: Island.Item) -> LandmarkImage? { nil }

}

/// Small finished-landmark pictures for the island, drawn once per style.
@MainActor
enum LandmarkMiniCache {
    private static var libraryArt: LandmarkImage?
    private static var opaque: [String: CGRect] = [:]
    private static var masks: [String: [UInt8]] = [:]

    /// The visible part of an item's picture (a unit rect, y down), measured once per picture.
    static func opaqueUnitRect(_ kind: Island.Kind, level: Int, _ art: LandmarkImage) -> CGRect {
        let key = "\(kind)-\(level)"
        if let cached = opaque[key] { return cached }
        let rect = OpaqueBounds.unitRect(of: art.image)
        opaque[key] = rect
        return rect
    }

    static func alphaMask(_ name: String, _ image: CGImage) -> [UInt8] {
        if let cached = masks[name] { return cached }
        #if DEBUG
        PerfProbe.alphaMeasurement()
        #endif
        let mask = OpaqueBounds.alphaMask(of: image)
        masks[name] = mask
        return mask
    }

    /// The Library building, drawn by the same painter as on the world map (3-tile footprint).
    static func library() -> LandmarkImage? {
        if let libraryArt { return libraryArt }
        libraryArt = LandmarkPainter.canvas(size: 3, scale: 2) { $0.libraryBuilding() }
        return libraryArt
    }
}

private extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
}

/// Where waves ripple around an island: open-sea tiles near it, picked once per island.
@MainActor
/// The open sea's pattern: a block of the island's diamond lattice (`cells` × `cells` lattice
/// steps) with a wave mark at every lattice point, nudged so it doesn't look gridded. On screen a
/// lattice step of `spacing` tiles is a `2·s·scale` × `s·scale` rectangle with points at its corner
/// and centre, so the block tiles seamlessly in the island's own space.
enum OpenSea {
    static let cells = 4
    /// The tile picture's size in points (it's rendered at 2×).
    static let tileSize = CGSize(width: 512, height: 256)
    static let tileScale: CGFloat = 2

    /// Lattice spacing in tiles for a tile this wide on screen: marks about 40+ points apart.
    static func spacing(tileWidth: CGFloat) -> Int {
        var step = 2
        while CGFloat(step) * tileWidth < 40, step < 1024 { step *= 2 }
        return step
    }

    /// Where the tiling starts (a lattice point, from the island's grid origin) and how much the
    /// picture is scaled, for this camera.
    static func fill(layout: IslandLayout) -> (origin: CGPoint, scale: CGFloat) {
        let step = CGFloat(spacing(tileWidth: layout.scale * 2))
        let blockWidth = 2 * step * layout.scale * CGFloat(cells)
        return (layout.point(0, 0), blockWidth / tileSize.width)
    }

    /// The pattern, drawn once.
    static func tile() -> CGImage? {
        if let cached { return cached }
        let size = tileSize
        let n = cells
        let renderer = ImageRenderer(content: Canvas { c, _ in
            let cw = size.width / CGFloat(n), ch = size.height / CGFloat(n)
            for j in 0..<n {
                for i in 0..<n {
                    for (k, centre) in [(0, CGPoint(x: 0, y: 0)), (1, CGPoint(x: cw / 2, y: ch / 2))] {
                        // A fixed nudge per point (the same every time, so the tiling is seamless).
                        let h = (i * 7 + j * 13 + k * 29) % 17
                        let p = CGPoint(x: CGFloat(i) * cw + centre.x + CGFloat(h - 8) * cw * 0.03,
                                        y: CGFloat(j) * ch + centre.y + CGFloat((h * 5) % 17 - 8) * ch * 0.04)
                        let w: CGFloat = 15, hgt: CGFloat = 5
                        let wave = Path { path in
                            path.move(to: CGPoint(x: p.x - w, y: p.y))
                            path.addQuadCurve(to: p, control: CGPoint(x: p.x - w / 2, y: p.y - hgt))
                            path.addQuadCurve(to: CGPoint(x: p.x + w, y: p.y), control: CGPoint(x: p.x + w / 2, y: p.y - hgt))
                        }
                        // Drawn again shifted by a whole tile where it crosses an edge, so it wraps.
                        for dx in [-size.width, 0, size.width] {
                            for dy in [-size.height, 0, size.height] {
                                c.stroke(wave.offsetBy(dx: dx, dy: dy), with: .color(Earthy.foam.opacity(0.35 + Double(h) / 17 * 0.3)),
                                         style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            }
                        }
                    }
                }
            }
        }.frame(width: size.width, height: size.height))
        renderer.scale = tileScale
        cached = renderer.cgImage
        return cached
    }

    private static var cached: CGImage?
}

enum WaveSpots {
    struct Spot { let x: CGFloat; let y: CGFloat; let phase: Double }
    private static var memo: (key: Int, spots: [Spot]) = (-1, [])

    private static var bySignature: (signature: Int, spots: [Spot]) = (0, [])

    static func spots(_ island: Island) -> [Spot] {
        // Called every wave frame: a built island's spots are looked up by its signature.
        if island.signature != 0, bySignature.signature == island.signature { return bySignature.spots }
        let spots = compute(island)
        if island.signature != 0 { bySignature = (island.signature, spots) }
        return spots
    }

    private static func compute(_ island: Island) -> [Spot] {
        let xs = island.tiles.map(\.x), ys = island.tiles.map(\.y)
        guard let x0 = xs.min(), let x1 = xs.max(), let y0 = ys.min(), let y1 = ys.max() else { return [] }
        var h = Hasher(); h.combine(x0); h.combine(x1); h.combine(y0); h.combine(y1); h.combine(island.tiles.count); h.combine(island.water.count)
        let key = h.finalize()
        if memo.key == key { return memo.spots }
        let land = Set(island.tiles)
        var out: [Spot] = []
        for ty in (y0 - 5)...(y1 + 5) {
            for tx in (x0 - 5)...(x1 + 5) where Noise.hash(tx, ty, seed: 57) > 0.72 && !land.contains(Island.Tile(x: tx, y: ty)) {
                out.append(Spot(x: CGFloat(tx), y: CGFloat(ty), phase: Noise.hash(tx, ty, seed: 59) * 6.28))
            }
        }
        memo = (key, out)
        return out
    }
}
