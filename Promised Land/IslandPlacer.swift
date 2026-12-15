import Foundation

/// Lays out Places loosely around the central plaza (the starting square and the Library).
/// Each new Place goes in the nearest pleasant free spot: never overlapping, with at least one
/// tile of breathing room, and always within two tiles of land already there, so the island stays
/// one piece. A light bias puts Old Testament Places on the left (as you look at the island) and
/// New Testament Places on the right. Waterside Places also need room for a bay of open water on
/// their outer side, so they sit on the coast. Places you've moved yourself are reserved first and
/// never moved. Everything follows from the order books were first read, so nothing moves on its own.
struct IslandPlacer {
    /// The starting square (2 × 2 tiles from the origin), where your character begins.
    static let start = (x: 0, y: 0, size: 2)
    /// The Library's default spot, beside the starting square: together they are the plaza.
    static let library = (x: -3, y: -3, size: 3)
    static let forestSize = 5

    /// Tiles taken by Places, the plaza and bays (nothing else may be built on them).
    private(set) var core: Set<Island.Tile> = []
    /// Tiles inside Places and the plaza (roads go around these).
    private(set) var blocked: Set<Island.Tile> = []
    private var regions: [(x: Int, y: Int, size: Int)] = []
    private(set) var water: Set<Island.Tile> = []
    /// Each waterside Place's bay and the side it's on (its land runs down both sides of it).
    private(set) var bays: [(tiles: [Island.Tile], side: Int)] = []
    private let placements: [String: IslandPlacement]
    /// Saved places that overlap another (only possible mid-drag in edit mode).
    private(set) var conflicts: Set<String> = []
    /// Derived 5 × 5 populate tiles, in deterministic book-start order.
    private(set) var populated: [Island.Plot] = []
    /// The hut's spot (the Library's anchor) and its footprint now (it grows from the hut).
    private(set) var libraryHut: (x: Int, y: Int)
    private(set) var libraryRect: (x: Int, y: Int, size: Int)
    private var reservedBays: [String: Int] = [:]
    /// Saved spots that aren't kept (auto-placed ones the Library grew over): laid out again,
    /// as near their old spot as they fit.
    private var nudged: [String: (x: Int, y: Int)] = [:]

    /// - Parameters:
    ///   - placements: saved places, reserved before anything is laid out automatically.
    ///   - keys: the books (and feature keys) being laid out, to reserve their saved places.
    ///   - library: how big the Library has grown.
    ///   - libraryAvoid: the places the Library grows around (only ones you moved yourself count).
    ///     Defaults to `placements`; edit mode passes the saved places, so dropping something on
    ///     the Library is a conflict rather than a reason for it to shrink.
    init(placements: [String: IslandPlacement] = [:], keys: [String] = [], library: LibraryStage = .hut,
         libraryAvoid: [String: IslandPlacement]? = nil) {
        self.placements = placements
        let lib = placements[IslandPlacement.libraryKey]
        let hut = lib.map { ($0.x, $0.y) } ?? (Self.library.x, Self.library.y)
        libraryHut = hut
        // What the Library must grow around: the plaza, and everything you moved yourself
        // (with its bay), except anything sitting on the hut itself (that's a conflict instead).
        var avoid: [(x: Int, y: Int, size: Int)] = [(Self.start.x, Self.start.y, Self.start.size)]
        let hutRect = (x: hut.0, y: hut.1, size: Self.library.size)
        for (key, p) in libraryAvoid ?? placements where key != IslandPlacement.libraryKey && p.moved {
            guard let size = Self.size(of: key) else { continue }
            let square = (x: p.x, y: p.y, size: size)
            guard !Self.overlaps(square, hutRect, gap: 1) else { continue }
            avoid.append(square)
            if BibleCatalog.book(id: key) != nil, PlaceData.spec(for: key).isWaterside {
                for t in Self.bay(x: p.x, y: p.y, size: size, side: Self.outwardSide(x: p.x, y: p.y, size: size)) {
                    avoid.append((t.x, t.y, 1))
                }
            }
        }
        libraryRect = library == .hut ? (hut.0, hut.1, Self.library.size)
            : LibraryFootprint.place(hutX: hut.0, hutY: hut.1, stage: library, avoid: avoid)
        mark(Self.start.x, Self.start.y, Self.start.size)
        var reserved: [(key: String, x: Int, y: Int, size: Int, bay: [Island.Tile], side: Int?)] = [
            (IslandPlacement.libraryKey, libraryRect.x, libraryRect.y, libraryRect.size, [], nil)
        ]
        for key in keys {
            guard let p = placements[key], let size = Self.size(of: key) else { continue }
            let waterside = BibleCatalog.book(id: key) != nil && PlaceData.spec(for: key).isWaterside
            let side = waterside ? Self.outwardSide(x: p.x, y: p.y, size: size) : nil
            let bay = side.map { Self.bay(x: p.x, y: p.y, size: size, side: $0) } ?? []
            // An auto-placed spot the Library has grown over is nudged out of the way.
            if !p.moved, Self.overlaps((p.x, p.y, size), libraryRect, gap: 1)
                || bay.contains(where: { Self.overlaps(($0.x, $0.y, 1), libraryRect, gap: 1) }) {
                nudged[key] = (p.x, p.y)
                continue
            }
            reserved.append((key, p.x, p.y, size, bay, side))
        }
        // Saved spots may sit right beside each other (you can build snugly); only overlapping
        // another, or a bay landing on one, is a conflict, and both of the pair are flagged, so
        // whichever you dropped springs back.
        func tiles(_ r: (key: String, x: Int, y: Int, size: Int, bay: [Island.Tile], side: Int?)) -> Set<Island.Tile> {
            Set((r.y..<(r.y + r.size)).flatMap { ty in (r.x..<(r.x + r.size)).map { Island.Tile(x: $0, y: ty) } })
        }
        let start = Set((Self.start.y..<(Self.start.y + Self.start.size)).flatMap { ty in
            (Self.start.x..<(Self.start.x + Self.start.size)).map { Island.Tile(x: $0, y: ty) }
        })
        let footprints = reserved.map(tiles)
        for (i, a) in reserved.enumerated() {
            if !footprints[i].isDisjoint(with: start) || a.bay.contains(where: start.contains) { conflicts.insert(a.key) }
            for j in reserved.indices where j > i {
                let b = reserved[j]
                if !footprints[i].isDisjoint(with: footprints[j]) || a.bay.contains(where: footprints[j].contains)
                    || b.bay.contains(where: footprints[i].contains) {
                    conflicts.insert(a.key)
                    conflicts.insert(b.key)
                }
            }
        }
        for r in reserved {
            mark(r.x, r.y, r.size)
            for t in r.bay { core.insert(t); water.insert(t) }
            if let side = r.side { reservedBays[r.key] = side; bays.append((r.bay, side)) }
        }
    }

    /// True if two squares are closer than `gap` tiles.
    static func overlaps(_ a: (x: Int, y: Int, size: Int), _ b: (x: Int, y: Int, size: Int), gap: Int) -> Bool {
        a.x - gap < b.x + b.size && b.x < a.x + a.size + gap && a.y - gap < b.y + b.size && b.y < a.y + a.size + gap
    }

    static func size(of key: String) -> Int? {
        if key == IslandPlacement.forestKey { return forestSize }
        return BibleCatalog.book(id: key).map { _ in PlaceData.spec(for: key).size }
    }

    /// The Library's footprint now.
    var libraryPlot: Island.Plot {
        Island.Plot(bookID: IslandPlacement.libraryKey, x: libraryRect.x, y: libraryRect.y, size: libraryRect.size,
                    rotation: placements[IslandPlacement.libraryKey]?.rotation ?? 0)
    }

    /// The throne room's spot: past the furthest land on the New Testament (right) side.
    mutating func placeThrone() -> Island.Plot {
        let all = regions + [(x: Self.start.x, y: Self.start.y, size: Self.start.size)]
        let far = all.max { ($0.x - $0.y) < ($1.x - $1.y) }!
        let x = far.x + far.size + 2, y = far.y
        mark(x, y, 2)
        regions.append((x, y, 2))
        return Island.Plot(bookID: "feature:throne", x: x, y: y, size: 2)
    }

    // MARK: Placing

    /// Candidate centres around the plaza, nearest first, leaning to one Testament's side.
    private static let candidatesOld = ordered(lean: 1)
    private static let candidatesNew = ordered(lean: -1)

    private static func ordered(lean: Double) -> [(dx: Int, dy: Int)] {
        let r = 44
        var all: [(dx: Int, dy: Int, cost: Double)] = []
        for dy in -r...r {
            for dx in -r...r {
                let d = hypot(Double(dx), Double(dy))
                // On screen, +y − x is to the left: the Old Testament side.
                let across = Double(dy - dx) / 1.414 * lean
                let cost = d - 0.55 * max(-4, min(4, across)) + (across < -1 ? 1.5 : 0)
                all.append((dx, dy, cost))
            }
        }
        return all.sorted { ($0.cost, $0.dy, $0.dx) < ($1.cost, $1.dy, $1.dx) }.map { ($0.dx, $0.dy) }
    }

    /// Offsets around a spot, nearest first (for nudging a Place out of the Library's way).
    private static let nearby: [(dx: Int, dy: Int)] = {
        var all: [(dx: Int, dy: Int)] = []
        for dy in -16...16 { for dx in -16...16 { all.append((dx, dy)) } }
        return all.sorted { (hypot(Double($0.dx), Double($0.dy)), $0.dy, $0.dx) < (hypot(Double($1.dx), Double($1.dy)), $1.dy, $1.dx) }
    }()

    /// Places a Place (or the forest), or returns its saved spot.
    /// - Parameter preferred: where it stood before the Library grew (kept if it still fits,
    ///   otherwise the nearest free spot, a little further out).
    mutating func place(_ key: String, size: Int, waterside: Bool, testament: Testament,
                        preferred: (x: Int, y: Int)? = nil) -> Island.Plot {
        if let p = placements[key], nudged[key] == nil {
            regions.append((p.x, p.y, size))
            blockInside(p.x, p.y, size)
            let rotation = p.rotation
            return Island.Plot(bookID: key, x: p.x, y: p.y, size: size, rotation: rotation, bay: reservedBays[key])
        }
        let rotation = placements[key]?.rotation ?? 0
        if let start = nudged[key] ?? preferred {
            // Away from the Library's middle counts as a little nearer, so things move outward.
            let lc = (x: Double(libraryRect.x) + Double(libraryRect.size) / 2, y: Double(libraryRect.y) + Double(libraryRect.size) / 2)
            let from = hypot(Double(start.x) + Double(size) / 2 - lc.x, Double(start.y) + Double(size) / 2 - lc.y)
            var best: (cost: Double, plot: Island.Plot, bay: [Island.Tile])?
            for o in Self.nearby {
                let d = hypot(Double(o.dx), Double(o.dy))
                if let best, d - 1 > best.cost { break }
                let x = start.x + o.dx, y = start.y + o.dy
                guard fits(x, y, size, gap: 1), touchesLand(x, y, size, landOnly: true) else { continue }
                var bay: [Island.Tile] = []
                var side: Int?
                if waterside {
                    let s = Self.outwardSide(x: x, y: y, size: size)
                    bay = Self.bay(x: x, y: y, size: size, side: s)
                    guard bay.allSatisfy({ !core.contains($0) && !near($0, distance: 1) }) else { continue }
                    side = s
                }
                let to = hypot(Double(x) + Double(size) / 2 - lc.x, Double(y) + Double(size) / 2 - lc.y)
                let cost = d - (to > from ? 0.5 : 0)
                if best == nil || cost < best!.cost {
                    best = (cost, Island.Plot(bookID: key, x: x, y: y, size: size, rotation: rotation, bay: side), bay)
                }
            }
            if let best {
                let p = best.plot
                mark(p.x, p.y, size)
                for t in best.bay { core.insert(t); water.insert(t) }
                if let side = p.bay { bays.append((best.bay, side)) }
                regions.append((p.x, p.y, size))
                blockInside(p.x, p.y, size)
                return p
            }
        }
        let candidates = testament == .old ? Self.candidatesOld : Self.candidatesNew
        // Waterside Places look a little further out first, so their bay faces open sea.
        var fallback: Island.Plot?
        for c in candidates {
            let x = 1 + c.dx - size / 2, y = 1 + c.dy - size / 2
            guard fits(x, y, size, gap: 1), touchesLand(x, y, size) else { continue }
            if waterside {
                let side = Self.outwardSide(x: x, y: y, size: size)
                let bay = Self.bay(x: x, y: y, size: size, side: side)
                guard bay.allSatisfy({ !core.contains($0) && !near($0, distance: 1) }) else { continue }
                mark(x, y, size)
                for t in bay { core.insert(t); water.insert(t) }
                bays.append((bay, side))
                regions.append((x, y, size))
                blockInside(x, y, size)
                return Island.Plot(bookID: key, x: x, y: y, size: size, bay: side)
            }
            fallback = Island.Plot(bookID: key, x: x, y: y, size: size)
            break
        }
        let plot = fallback ?? Island.Plot(bookID: key, x: 60, y: 60, size: size)
        mark(plot.x, plot.y, size)
        regions.append((plot.x, plot.y, size))
        blockInside(plot.x, plot.y, size)
        return plot
    }

    /// The side of a plot that faces away from the plaza (0 +y, 1 +x, 2 −y, 3 −x).
    static func outwardSide(x: Int, y: Int, size: Int) -> Int {
        let cx = Double(x) + Double(size) / 2 - 1, cy = Double(y) + Double(size) / 2 - 1
        if abs(cx) > abs(cy) { return cx >= 0 ? 1 : 3 }
        return cy >= 0 ? 0 : 2
    }

    /// A bay: two tiles of water beyond a plot's side (one tile of shore in between).
    static func bay(x: Int, y: Int, size: Int, side: Int) -> [Island.Tile] {
        switch side {
        case 0: (x..<(x + size)).flatMap { tx in [Island.Tile(x: tx, y: y + size + 1), Island.Tile(x: tx, y: y + size + 2)] }
        case 1: (y..<(y + size)).flatMap { ty in [Island.Tile(x: x + size + 1, y: ty), Island.Tile(x: x + size + 2, y: ty)] }
        case 2: (x..<(x + size)).flatMap { tx in [Island.Tile(x: tx, y: y - 2), Island.Tile(x: tx, y: y - 3)] }
        default: (y..<(y + size)).flatMap { ty in [Island.Tile(x: x - 2, y: ty), Island.Tile(x: x - 3, y: ty)] }
        }
    }

    private func fits(_ x: Int, _ y: Int, _ size: Int, gap: Int) -> Bool {
        for ty in (y - gap)..<(y + size + gap) {
            for tx in (x - gap)..<(x + size + gap) where core.contains(Island.Tile(x: tx, y: ty)) { return false }
        }
        return true
    }

    /// Within two tiles of something already built (so the land joins up).
    /// - Parameter landOnly: count only land (not bays) as something to join.
    private func touchesLand(_ x: Int, _ y: Int, _ size: Int, landOnly: Bool = false) -> Bool {
        guard landOnly else { return !fits(x, y, size, gap: 3) }
        for ty in (y - 3)..<(y + size + 3) {
            for tx in (x - 3)..<(x + size + 3) {
                let t = Island.Tile(x: tx, y: ty)
                if core.contains(t), !water.contains(t) { return true }
            }
        }
        return false
    }

    private func near(_ t: Island.Tile, distance d: Int) -> Bool {
        for ty in (t.y - d)...(t.y + d) {
            for tx in (t.x - d)...(t.x + d) where blocked.contains(Island.Tile(x: tx, y: ty)) { return true }
        }
        return false
    }

    private mutating func mark(_ x: Int, _ y: Int, _ size: Int) {
        for ty in y..<(y + size) { for tx in x..<(x + size) { core.insert(Island.Tile(x: tx, y: ty)) } }
    }

    /// Adds one builder populate tile. Ranking is squared distance from the current island centre,
    /// then row (y), then column (x), so equal candidates always resolve the same way.
    mutating func populate(_ bookID: String) {
        var existing = regions.map { (x: $0.x, y: $0.y, size: $0.size) }
            + [(x: libraryRect.x, y: libraryRect.y, size: libraryRect.size)]
        let centreX = existing.reduce(0.0) { $0 + Double($1.x) + Double($1.size) / 2 } / Double(max(existing.count, 1))
        let centreY = existing.reduce(0.0) { $0 + Double($1.y) + Double($1.size) / 2 } / Double(max(existing.count, 1))
        let candidates = (-40...44).flatMap { y in (-40...44).map { x in (x, y) } }
            .sorted {
                let left = (Double($0.0) + 2.5 - centreX) * (Double($0.0) + 2.5 - centreX)
                    + (Double($0.1) + 2.5 - centreY) * (Double($0.1) + 2.5 - centreY)
                let right = (Double($1.0) + 2.5 - centreX) * (Double($1.0) + 2.5 - centreX)
                    + (Double($1.1) + 2.5 - centreY) * (Double($1.1) + 2.5 - centreY)
                return (left, $0.1, $0.0) < (right, $1.1, $1.0)
            }
        func gapBetween(_ a: (x: Int, y: Int), _ b: (x: Int, y: Int)) -> Int {
            let gx = b.x > a.x + 4 ? b.x - (a.x + 4) - 1 : (a.x > b.x + 4 ? a.x - (b.x + 4) - 1 : -1)
            let gy = b.y > a.y + 4 ? b.y - (a.y + 4) - 1 : (a.y > b.y + 4 ? a.y - (b.y + 4) - 1 : -1)
            if gx < 0 && gy < 0 { return -1 }
            return max(gx, gy)
        }
        func axisGap(_ a: Int, _ b: Int) -> Int {
            if b > a + 4 { return b - (a + 4) - 1 }
            if a > b + 4 { return a - (b + 4) - 1 }
            return -1
        }
        func axisOverlap(_ a: Int, _ b: Int) -> Int {
            max(0, min(a, b) + 4 - max(a, b) + 1)
        }
        func skirtClash(_ x: Int, _ y: Int) -> Bool {
            existing.contains { other in
                let overlapX = x - 1 <= other.x + other.size - 1 && other.x <= x + 5
                let overlapY = y - 1 <= other.y + other.size - 1 && other.y <= y + 5
                return overlapX && overlapY
            }
        }
        func parallelClash(_ x: Int, _ y: Int) -> Bool {
            existing.contains { other in
                guard other.x == x || other.y == y else { return false }
                return gapBetween((x: x, y: y), (x: other.x, y: other.y)) >= 0
                    && gapBetween((x: x, y: y), (x: other.x, y: other.y)) <= 2
            }
        }
        func hasEdgeNeighbour(_ x: Int, _ y: Int, gap: Int) -> Bool {
            existing.contains { other in
                (axisGap(x, other.x) == gap && axisOverlap(y, other.y) >= 3)
                    || (axisGap(y, other.y) == gap && axisOverlap(x, other.x) >= 3)
            }
        }
        for gap in 1...3 {
            for (x, y) in candidates {
                guard !skirtClash(x, y), !parallelClash(x, y), hasEdgeNeighbour(x, y, gap: gap) else { continue }
                let top = (y..<(y + 5)).flatMap { ty in (x..<(x + 5)).map { Island.Tile(x: $0, y: ty) } }
                guard top.allSatisfy({ !core.contains($0) }) else { continue }
                let skirt = (y - 1...y + 5).flatMap { ty in (x - 1...x + 5).map { Island.Tile(x: $0, y: ty) } }
                guard skirt.allSatisfy({ !water.contains($0) }) else { continue }
                mark(x, y, 5)
                regions.append((x, y, 5))
                existing.append((x: x, y: y, size: 5))
                populated.append(Island.Plot(bookID: bookID, x: x, y: y, size: 5))
                return
            }
        }
    }

    private mutating func blockInside(_ x: Int, _ y: Int, _ size: Int) {
        for ty in y..<(y + size) { for tx in x..<(x + size) { blocked.insert(Island.Tile(x: tx, y: ty)) } }
    }

    // MARK: Land

    /// Land: fixed 7 × 7 tile footprints plus the builder's gap fill.
    func tiles(features: Set<Island.Feature>) -> [Island.Tile] {
        var starts = [(Self.start.x, Self.start.y)] + regions.map { ($0.x, $0.y) }
        if features.contains(.library) { starts.append((libraryRect.x, libraryRect.y)) }
        var seen: Set<Island.Tile> = []
        var out: [Island.Tile] = []
        for (x, y) in starts {
            for ty in (y - 1)...(y + 5) {
                for tx in (x - 1)...(x + 5) {
                    let t = Island.Tile(x: tx, y: ty)
                    if seen.insert(t).inserted { out.append(t) }
                }
            }
        }
        func add(_ t: Island.Tile) {
            if seen.insert(t).inserted { out.append(t) }
        }
        /// The builder's gap fill: channels use ground, while interiors use tile land only.
        func fillBuilderGaps() {
            let land = Set(out)
            var filled: Set<Island.Tile> = []
            let ground: (Island.Tile) -> Bool = { t in land.contains(t) || filled.contains(t) }
            let channel: (Island.Tile, Int, Int) -> Bool = { t, dx, dy in
                var a = 0
                var b = 0
                for distance in 1...4 where a == 0 {
                    if ground(Island.Tile(x: t.x - dx * distance, y: t.y - dy * distance)) { a = distance }
                }
                for distance in 1...4 where b == 0 {
                    if ground(Island.Tile(x: t.x + dx * distance, y: t.y + dy * distance)) { b = distance }
                }
                return a > 0 && b > 0 && a + b - 1 <= 3
            }
            let interior: (Island.Tile) -> Bool = { t in
                let sideCount = [(1, 0), (-1, 0), (0, 1), (0, -1)]
                    .count { land.contains(Island.Tile(x: t.x + $0.0, y: t.y + $0.1)) }
                guard sideCount >= 2 else { return false }
                let ringCount = (-1...1).reduce(0) { count, dx in
                    count + (-1...1).filter { dy in
                        (dx != 0 || dy != 0)
                            && land.contains(Island.Tile(x: t.x + dx, y: t.y + dy))
                    }.count
                }
                return ringCount >= 6
            }
            var changed = true
            while changed {
                changed = false
                for x in -40...44 {
                    for y in -40...44 {
                        let t = Island.Tile(x: x, y: y)
                        guard !land.contains(t), !filled.contains(t) else { continue }
                        if channel(t, 1, 0) || channel(t, 0, 1) || interior(t) {
                            filled.insert(t)
                            add(t)
                            changed = true
                        }
                    }
                }
            }
        }
        fillBuilderGaps()
        return out
    }
}

