import Foundation
import OSLog

/// Lays out Places loosely around the central plaza (the starting square and the Library).
/// Each new Place goes in the nearest pleasant free spot: never overlapping, with at least one
/// tile of breathing room, and always within two tiles of land already there, so the island stays
/// one piece. A light bias puts Old Testament Places on the left (as you look at the island) and
/// New Testament Places on the right. Places you've moved yourself are reserved first and
/// never moved. Everything follows from the order books were first read, so nothing moves on its own.
struct IslandPlacer {
    private static let placementLog = Logger(subsystem: "com.Rome.PromisedLand", category: "IslandPlacement")
    /// The starting square's automatic reservation (2 × 2 tiles from the origin).
    static let start = (x: 0, y: 0, size: 2)
    static let starterAreaSize = 3
    /// The Library's default spot, beside the starting square: together they are the plaza.
    static let library = (x: -4, y: -4)

    /// Tiles taken by Places and the plaza (nothing else may be built on them).
    private(set) var core: Set<Island.Tile> = []
    /// Tiles inside Places and the plaza (roads go around these).
    private(set) var blocked: Set<Island.Tile> = []
    private var regions: [(x: Int, y: Int, size: Int)] = []
    private let placements: [String: IslandPlacement]
    private let shownStarterSize: Int
    /// Saved places that overlap another (only possible mid-drag in edit mode).
    private(set) var conflicts: Set<String> = []
    /// The hut's spot (the Library's anchor) and its footprint now (it grows from the hut).
    private(set) var libraryHut: (x: Int, y: Int)
    private(set) var libraryRect: (x: Int, y: Int, size: Int)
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
         libraryAvoid: [String: IslandPlacement]? = nil, starterSize: Int = Self.start.size,
         shownStarterSize: Int = Self.start.size) {
        self.placements = placements
        self.shownStarterSize = shownStarterSize
        let lib = placements[IslandPlacement.libraryKey]
        let hut = lib.map { ($0.x, $0.y) } ?? (Self.library.x, Self.library.y)
        libraryHut = hut
        let starter = Self.starterOrigin(placements)
        // What the Library must grow around: the plaza, and everything you moved yourself, except anything sitting on the hut itself (that's a conflict instead).
        var avoid: [(x: Int, y: Int, size: Int)] = [(starter.x, starter.y, Self.start.size)]
        let hutRect = (x: hut.0, y: hut.1, size: LibraryStage.hut.size)
        for (key, p) in libraryAvoid ?? placements where key != IslandPlacement.libraryKey && p.moved {
            guard let size = Self.size(of: key) else { continue }
            let square = (x: p.x, y: p.y, size: size)
            guard !Self.overlaps(square, hutRect, gap: 1) else { continue }
            avoid.append(square)
        }
        libraryRect = library == .hut ? (hut.0, hut.1, LibraryStage.hut.size)
            : LibraryFootprint.place(hutX: hut.0, hutY: hut.1, stage: library, avoid: avoid)
        mark(starter.x, starter.y, starterSize)
        var reserved: [(key: String, x: Int, y: Int, size: Int)] = [
            (IslandPlacement.libraryKey, libraryRect.x, libraryRect.y, libraryRect.size)
        ]
        for key in keys {
            guard let p = placements[key], let size = Self.size(of: key) else { continue }
            // An auto-placed spot the Library has grown over is nudged out of the way.
            if !p.moved, Self.overlaps((p.x, p.y, size), libraryRect, gap: 1) {
                nudged[key] = (p.x, p.y)
                continue
            }
            reserved.append((key, p.x, p.y, size))
        }
        // Saved spots may sit right beside each other (you can build snugly); only overlapping
        // another is a conflict, and both of the pair are flagged, so
        // whichever you dropped springs back.
        func tiles(_ r: (key: String, x: Int, y: Int, size: Int)) -> Set<Island.Tile> {
            Set((r.y..<(r.y + r.size)).flatMap { ty in (r.x..<(r.x + r.size)).map { Island.Tile(x: $0, y: ty) } })
        }
        let start = Set((starter.y..<(starter.y + shownStarterSize)).flatMap { ty in
            (starter.x..<(starter.x + shownStarterSize)).map { Island.Tile(x: $0, y: ty) }
        })
        let footprints = reserved.map(tiles)
        for (i, a) in reserved.enumerated() {
            if !footprints[i].isDisjoint(with: start) {
                conflicts.insert(a.key)
                conflicts.insert(Island.starterKey)
            }
            for j in reserved.indices where j > i {
                let b = reserved[j]
                if !footprints[i].isDisjoint(with: footprints[j]) {
                    conflicts.insert(a.key)
                    conflicts.insert(b.key)
                }
            }
        }
        for r in reserved {
            mark(r.x, r.y, r.size)
        }
    }

    /// True if two squares are closer than `gap` tiles.
    static func overlaps(_ a: (x: Int, y: Int, size: Int), _ b: (x: Int, y: Int, size: Int), gap: Int) -> Bool {
        a.x - gap < b.x + b.size && b.x < a.x + a.size + gap && a.y - gap < b.y + b.size && b.y < a.y + a.size + gap
    }

    static func size(of key: String) -> Int? {
        if key == Island.starterKey { return Self.start.size }
        return BibleCatalog.book(id: key).map { _ in PlaceData.spec(for: key).size }
    }

    static func starterOrigin(_ placements: [String: IslandPlacement]) -> (x: Int, y: Int) {
        let placement = placements[Island.starterKey]
        return (placement?.x ?? Self.start.x, placement?.y ?? Self.start.y)
    }

    /// Finds a new core position beside the supplied occupied core tiles.
    /// A valid position has one to three empty cells between its core and a neighbour,
    /// shares at least three edge cells with that neighbour, and does not touch any core.
    /// The optional seed makes tests repeatable; production callers use an unseeded result.
    static func findSpot(occupied: Set<Island.Tile>, footprintSize: Int,
                         seed: UInt64? = nil) -> (x: Int, y: Int)? {
        guard footprintSize > 0, !occupied.isEmpty else {
            placementLog.error("No placement: missing occupied core or invalid footprint size \(footprintSize, privacy: .public)")
            return nil
        }

        let minX = (occupied.map(\.x).min() ?? 0) - 48
        let maxX = (occupied.map(\.x).max() ?? 0) + 48 - footprintSize + 1
        let minY = (occupied.map(\.y).min() ?? 0) - 48
        let maxY = (occupied.map(\.y).max() ?? 0) + 48 - footprintSize + 1
        var candidates: [(x: Int, y: Int)] = []

        func edgeShare(_ x: Int, _ y: Int, _ gap: Int) -> Bool {
            let topRow = y - gap - 1
            let bottomRow = y + footprintSize + gap
            let leftColumn = x - gap - 1
            let rightColumn = x + footprintSize + gap
            let top = (x..<x + footprintSize).filter { occupied.contains(Island.Tile(x: $0, y: topRow)) }.count
            let bottom = (x..<x + footprintSize).filter { occupied.contains(Island.Tile(x: $0, y: bottomRow)) }.count
            let left = (y..<y + footprintSize).filter { occupied.contains(Island.Tile(x: leftColumn, y: $0)) }.count
            let right = (y..<y + footprintSize).filter { occupied.contains(Island.Tile(x: rightColumn, y: $0)) }.count
            return top >= 3 || bottom >= 3 || left >= 3 || right >= 3
        }

        func hasZeroOffset(_ x: Int, _ y: Int, _ gap: Int) -> Bool {
            let sameTop = (y - gap - 1..<y).contains { row in
                let rowTiles = occupied.filter { $0.y == row }
                guard let minOccupied = rowTiles.map(\.x).min(), let maxOccupied = rowTiles.map(\.x).max() else { return false }
                return minOccupied == x && maxOccupied == x + footprintSize - 1
            }
            let sameSide = (x - gap - 1..<x).contains { column in
                let columnTiles = occupied.filter { $0.x == column }
                guard let minOccupied = columnTiles.map(\.y).min(), let maxOccupied = columnTiles.map(\.y).max() else { return false }
                return minOccupied == y && maxOccupied == y + footprintSize - 1
            }
            return sameTop || sameSide
        }

        for y in minY...maxY {
            for x in minX...maxX {
                let footprint = Set((y..<y + footprintSize).flatMap { row in
                    (x..<x + footprintSize).map { Island.Tile(x: $0, y: row) }
                })
                guard footprint.isDisjoint(with: occupied) else { continue }
                let expanded = Set((y - 1...y + footprintSize).flatMap { row in
                    (x - 1...x + footprintSize).map { Island.Tile(x: $0, y: row) }
                })
                guard expanded.subtracting(footprint).isDisjoint(with: occupied) else { continue }
                guard (1...3).contains(where: { gap in
                    edgeShare(x, y, gap) && (gap == 3 || !hasZeroOffset(x, y, gap))
                }) else { continue }
                candidates.append((x, y))
            }
        }

        guard !candidates.isEmpty else {
            placementLog.error("No valid placement for footprint size \(footprintSize, privacy: .public) beside \(occupied.count, privacy: .public) occupied core tiles")
            return nil
        }

        var generator = seed.map(SeededPlacementGenerator.init) ?? SeededPlacementGenerator.random()
        for index in stride(from: candidates.count - 1, through: 1, by: -1) {
            let swap = Int(generator.next() % UInt64(index + 1))
            candidates.swapAt(index, swap)
        }
        return candidates[0]
    }

    nonisolated private struct SeededPlacementGenerator {
        private var state: UInt64

        init(_ seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }

        static func random() -> Self {
            var generator = SystemRandomNumberGenerator()
            return Self(generator.next())
        }

        mutating func next() -> UInt64 {
            state = state &* 2862933555777941757 &+ 3037000493
            return state
        }
    }

    /// The Library's footprint now.
    var libraryPlot: Island.Plot {
        Island.Plot(bookID: IslandPlacement.libraryKey, x: libraryRect.x, y: libraryRect.y, size: libraryRect.size,
                    rotation: placements[IslandPlacement.libraryKey]?.rotation ?? 0)
    }

    /// The throne room's spot: past the furthest land on the New Testament (right) side.
    mutating func placeThrone() -> Island.Plot {
        let starter = Self.starterOrigin(placements)
        let all = regions + [(x: starter.x, y: starter.y, size: shownStarterSize)]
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

    /// Places a Place, or returns its saved spot.
    /// - Parameter preferred: where it stood before the Library grew (kept if it still fits,
    ///   otherwise the nearest free spot, a little further out).
    mutating func place(_ key: String, size: Int, testament: Testament,
                        preferred: (x: Int, y: Int)? = nil) -> Island.Plot? {
        if let p = placements[key], nudged[key] == nil {
            regions.append((p.x, p.y, size))
            blockInside(p.x, p.y, size)
            let rotation = p.rotation
            return Island.Plot(bookID: key, x: p.x, y: p.y, size: size, rotation: rotation)
        }
        let rotation = placements[key]?.rotation ?? 0
        if let start = nudged[key] ?? preferred {
            // Away from the Library's middle counts as a little nearer, so things move outward.
            let lc = (x: Double(libraryRect.x) + Double(libraryRect.size) / 2, y: Double(libraryRect.y) + Double(libraryRect.size) / 2)
            let from = hypot(Double(start.x) + Double(size) / 2 - lc.x, Double(start.y) + Double(size) / 2 - lc.y)
            var best: (cost: Double, plot: Island.Plot)?
            for o in Self.nearby {
                let d = hypot(Double(o.dx), Double(o.dy))
                if let best, d - 1 > best.cost { break }
                let x = start.x + o.dx, y = start.y + o.dy
                guard fits(x, y, size, gap: 1), touchesLand(x, y, size) else { continue }
                let to = hypot(Double(x) + Double(size) / 2 - lc.x, Double(y) + Double(size) / 2 - lc.y)
                let cost = d - (to > from ? 0.5 : 0)
                if best == nil || cost < best!.cost {
                    best = (cost, Island.Plot(bookID: key, x: x, y: y, size: size, rotation: rotation))
                }
            }
            if let best {
                let p = best.plot
                mark(p.x, p.y, size)
                regions.append((p.x, p.y, size))
                blockInside(p.x, p.y, size)
                return p
            }
        }
        let candidates = testament == .old ? Self.candidatesOld : Self.candidatesNew
        var fallback: Island.Plot?
        for c in candidates {
            let x = 1 + c.dx - size / 2, y = 1 + c.dy - size / 2
            guard fits(x, y, size, gap: 1), touchesLand(x, y, size) else { continue }
            fallback = Island.Plot(bookID: key, x: x, y: y, size: size)
            break
        }
        guard let plot = fallback else {
            Self.placementLog.error("No valid legacy placement for \(key, privacy: .public) with footprint size \(size, privacy: .public)")
            return nil
        }
        mark(plot.x, plot.y, size)
        regions.append((plot.x, plot.y, size))
        blockInside(plot.x, plot.y, size)
        return plot
    }

    /// Joins every separate piece of land to the piece with the starting square, by the shortest
    /// strip (three tiles wide).
    private static func joinPieces(_ out: inout [Island.Tile], _ seen: inout Set<Island.Tile>, squareCount: Int) {
        let steps = [(1, 0), (0, 1), (-1, 0), (0, -1)]
        for _ in 0..<squareCount {
            // The main piece: everything connected to the starting square.
            guard let first = out.first else { return }
            var main: Set<Island.Tile> = [first]
            var stack = [first]
            while let t = stack.popLast() {
                for (dx, dy) in steps {
                    let n = Island.Tile(x: t.x + dx, y: t.y + dy)
                    if seen.contains(n), main.insert(n).inserted { stack.append(n) }
                }
            }
            guard let stray = out.first(where: { !main.contains($0) }) else { return }
            // Shortest walk from the stray piece to the main piece.
            var piece: Set<Island.Tile> = [stray]
            stack = [stray]
            while let t = stack.popLast() {
                for (dx, dy) in steps {
                    let n = Island.Tile(x: t.x + dx, y: t.y + dy)
                    if seen.contains(n), piece.insert(n).inserted { stack.append(n) }
                }
            }
            var came: [Island.Tile: Island.Tile] = [:]
            var visited = piece
            var queue = Array(piece).sorted { ($0.y, $0.x) < ($1.y, $1.x) }
            var head = 0
            var reached: Island.Tile?
            while head < queue.count, reached == nil {
                let t = queue[head]
                head += 1
                for (dx, dy) in steps {
                    let n = Island.Tile(x: t.x + dx, y: t.y + dy)
                    guard visited.insert(n).inserted, visited.count < 20_000 else { continue }
                    came[n] = t
                    if main.contains(n) { reached = n; break }
                    queue.append(n)
                }
            }
            guard var t = reached else { return }
            while let prev = came[t], !piece.contains(prev) {
                for (dx, dy) in [(0, 0)] + steps {
                    let w = Island.Tile(x: prev.x + dx, y: prev.y + dy)
                    if seen.insert(w).inserted { out.append(w) }
                }
                t = prev
            }
        }
    }

    private func fits(_ x: Int, _ y: Int, _ size: Int, gap: Int) -> Bool {
        for ty in (y - gap)..<(y + size + gap) {
            for tx in (x - gap)..<(x + size + gap) where core.contains(Island.Tile(x: tx, y: ty)) { return false }
        }
        return true
    }

    /// Within two tiles of something already built (so the land joins up).
    private func touchesLand(_ x: Int, _ y: Int, _ size: Int) -> Bool {
        !fits(x, y, size, gap: 3)
    }

    private mutating func mark(_ x: Int, _ y: Int, _ size: Int) {
        for ty in y..<(y + size) { for tx in x..<(x + size) { core.insert(Island.Tile(x: tx, y: ty)) } }
    }

    private mutating func blockInside(_ x: Int, _ y: Int, _ size: Int) {
        for ty in y..<(y + size) { for tx in x..<(x + size) { blocked.insert(Island.Tile(x: tx, y: ty)) } }
    }

    // MARK: Land

    /// Land: the plaza and every Place, each with a one-tile border (where roads run), and any
    /// gaps enclosed by land filled in. The starting square comes first.
    func tiles(features: Set<Island.Feature>) -> [Island.Tile] {
        let starter = Self.starterOrigin(placements)
        var shown = [(x: starter.x, y: starter.y, size: shownStarterSize)] + regions
        if features.contains(.library) { shown.append((libraryRect.x, libraryRect.y, libraryRect.size)) }
        var seen: Set<Island.Tile> = []
        var out: [Island.Tile] = []
        for ty in starter.y..<(starter.y + shownStarterSize) {
            for tx in starter.x..<(starter.x + shownStarterSize) {
                let t = Island.Tile(x: tx, y: ty)
                if seen.insert(t).inserted { out.append(t) }
            }
        }
        for r in shown {
            for ty in (r.y - 1)...(r.y + r.size) {
                for tx in (r.x - 1)...(r.x + r.size) {
                    let t = Island.Tile(x: tx, y: ty)
                    if seen.insert(t).inserted { out.append(t) }
                }
            }
        }
        // Close the gaps between neighbouring Places: any straight gap of up to three tiles between
        // two pieces of land, and any notch (a sea tile with land on three sides), is land too, so
        // moving a Place never leaves a channel or an inlet cutting into the island.
        func add(_ t: Island.Tile) {
            if seen.insert(t).inserted { out.append(t) }
        }
        func closeGaps() {
            for _ in 0..<2 {
                for t in Array(out) {
                    for (dx, dy) in [(1, 0), (0, 1)] {
                        for gap in 1...3 {
                            let far = Island.Tile(x: t.x + (gap + 1) * dx, y: t.y + (gap + 1) * dy)
                            guard seen.contains(far) else { continue }
                            let between = (1...gap).map { Island.Tile(x: t.x + $0 * dx, y: t.y + $0 * dy) }
                            if between.allSatisfy({ !seen.contains($0) }) { between.forEach(add) }
                            break
                        }
                    }
                }
            }
            for _ in 0..<3 {
                var notches: [Island.Tile] = []
                for t in out {
                    for (dx, dy) in [(1, 0), (0, 1), (-1, 0), (0, -1)] {
                        let n = Island.Tile(x: t.x + dx, y: t.y + dy)
                        guard !seen.contains(n) else { continue }
                        let sides = [(1, 0), (0, 1), (-1, 0), (0, -1)].filter { seen.contains(Island.Tile(x: n.x + $0.0, y: n.y + $0.1)) }.count
                        if sides >= 3 { notches.append(n) }
                    }
                }
                if notches.isEmpty { break }
                notches.forEach(add)
            }
        }
        closeGaps()
        // A Place dragged out on its own is joined to the island by a strip of land (then any gaps
        // beside the strip are closed too).
        Self.joinPieces(&out, &seen, squareCount: shown.count)
        closeGaps()
        // Fill any gaps enclosed by land, so there are no holes.
        let xs = out.map(\.x), ys = out.map(\.y)
        guard let x0 = xs.min(), let x1 = xs.max(), let y0 = ys.min(), let y1 = ys.max() else { return out }
        var outside: Set<Island.Tile> = []
        var queue = [Island.Tile(x: x0 - 1, y: y0 - 1)]
        while let t = queue.popLast() {
            guard t.x >= x0 - 1, t.x <= x1 + 1, t.y >= y0 - 1, t.y <= y1 + 1,
                  !seen.contains(t), outside.insert(t).inserted else { continue }
            queue += [Island.Tile(x: t.x + 1, y: t.y), Island.Tile(x: t.x - 1, y: t.y),
                      Island.Tile(x: t.x, y: t.y + 1), Island.Tile(x: t.x, y: t.y - 1)]
        }
        for ty in y0...y1 {
            for tx in x0...x1 {
                let t = Island.Tile(x: tx, y: ty)
                if !seen.contains(t), !outside.contains(t) { out.append(t) }
            }
        }
        return out
    }
}
