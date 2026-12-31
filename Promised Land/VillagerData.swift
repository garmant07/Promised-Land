import CoreGraphics
import Foundation

// Villagers: once a Place is complete, a few simple chibi villagers move in, each walking a
// short looping routine tied to the Place's story (a fisherman rows out and brings the catch
// home; someone harvests wheat and carries it to the mill). Routines are waypoint loops with
// idle pauses in fractions of the footprint. Boat routes start facing +x and turn toward
// open sea when the island is built. Positions are a pure function of time, so
// nothing needs updating: what's off screen simply isn't drawn.

nonisolated enum VillagerPose: Sendable {
    case walk, boat, work, idle

    func pictureFrame(at time: TimeInterval, reduceMotion: Bool) -> String {
        guard !reduceMotion else { return "stand" }
        switch self {
        case .walk: return ["stand", "stepA", "stand", "stepB"][Self.tick(time, rate: 5, count: 4)]
        case .boat: return ["stepB", "stand", "stepA", "stand"][Self.tick(time, rate: 2, count: 4)]
        case .work: return Self.tick(time, rate: 2, count: 2) == 0 ? "stand" : "work"
        case .idle: return "stand"
        }
    }

    private static func tick(_ time: TimeInterval, rate: Double, count: Int) -> Int {
        let ticks = floor(time * rate).truncatingRemainder(dividingBy: Double(count))
        return (Int(ticks) + count) % count
    }
}

nonisolated enum VillagerFacing: Int, Sendable {
    case downLeft, downRight, upRight, upLeft

    init(dx: CGFloat, dy: CGFloat) {
        if abs(dx) > abs(dy) {
            self = dx > 0 ? .downRight : .upLeft
        } else {
            self = dy < 0 ? .upRight : .downLeft
        }
    }

    var towardViewer: Self {
        switch self {
        case .upRight: .downRight
        case .upLeft: .downLeft
        default: self
        }
    }
}

nonisolated struct Waypoint: Sendable, Equatable {
    /// Place-local position (0…1 across the footprint; beyond 1 on +x is out at sea).
    let x: Double
    let y: Double
    /// Seconds spent here before moving on.
    let pause: Double
    /// How they look while getting here and pausing.
    let pose: VillagerPose
    /// Carrying something home?
    let carry: Bool

    init(_ x: Double, _ y: Double, pause: Double = 0, _ pose: VillagerPose = .walk, carry: Bool = false) {
        self.x = x; self.y = y; self.pause = pause; self.pose = pose; self.carry = carry
    }
}

nonisolated struct Routine: Sendable, Equatable {
    enum Role: Sendable {
        case fisherman, family, child, trader, harvester, baker, gardener, shepherd, townsfolk, sailor, crowd

        @MainActor func kind(id: String, index: Int) -> VillagerPictures.Kind {
            switch self {
            case .fisherman: .fisherman
            case .family: [.mother, .father][Island.hash(id) % 2]
            case .child: [.boy, .girl][Island.hash(id) % 2]
            case .trader: .trader
            case .harvester: .farmer
            case .baker: .baker
            case .gardener: .gardener
            case .shepherd: .shepherd
            case .townsfolk: [.elder, .mother, .father, .reader][Island.hash(id) % 4]
            case .sailor: .boat
            case .crowd: [.elder, .mother, .boy, .father, .girl, .reader][index]
            }
        }
    }

    let name: String
    var role: Role = .townsfolk
    let waypoints: [Waypoint]
    /// Walking speed in tiles a second.
    var speed: Double = 0.45
}

/// One villager on the island.
struct Villager: Identifiable, Equatable {
    let id: String
    /// Their role's routine (for a fisherman, turned toward the open sea). On a finished tile with
    /// walking loops, `walk` sets where they go instead.
    let routine: Routine
    /// The ready-made walk they follow, shared with anyone else on the same one (`TileWalks`).
    let walk: TileWalk?
    /// The Place's footprint.
    let origin: CGPoint
    let size: CGFloat
    /// Seconds into the loop at time zero, so neighbours don't move in step.
    let phase: Double
    let kind: VillagerPictures.Kind

    init(id: String, routine: Routine, walk: TileWalk? = nil, origin: CGPoint, size: CGFloat, phase: Double,
         kind: VillagerPictures.Kind) {
        self.id = id
        self.routine = routine
        self.walk = walk
        self.origin = origin
        self.size = size
        self.phase = phase
        self.kind = kind
    }

    /// Cheap: a walk is compared by which one it is, never point by point.
    static func == (a: Villager, b: Villager) -> Bool {
        guard a.id == b.id, a.kind == b.kind, a.origin == b.origin, a.size == b.size, a.phase == b.phase,
              a.walk?.key == b.walk?.key else { return false }
        return a.walk != nil || a.routine == b.routine
    }

    struct Pose {
        let point: CGPoint
        let pose: VillagerPose
        let carrying: Bool
        let facing: VillagerFacing
        /// How high the ground is here, in art blocks. Only the picture is lifted; `point` stays
        /// on the ground, because it decides who is in front of what.
        var height: Double = 0
    }

    /// Place-local to grid.
    func grid(_ w: Waypoint) -> CGPoint {
        let dx = CGFloat(w.x) - 0.5, dy = CGFloat(w.y) - 0.5
        return CGPoint(x: origin.x + (0.5 + dx) * size, y: origin.y + (0.5 + dy) * size)
    }

    /// The loop's segments: walk from one waypoint to the next, then pause.
    private var legs: [(from: CGPoint, to: CGPoint, walk: Double, pause: Double, arrive: Waypoint)] {
        let pts = routine.waypoints
        return pts.indices.map { i in
            let a = grid(pts[i]), b = grid(pts[(i + 1) % pts.count])
            let next = pts[(i + 1) % pts.count]
            let speed = next.pose == .boat ? routine.speed * 0.7 : routine.speed
            return (a, b, max(0.4, Double(hypot(b.x - a.x, b.y - a.y)) / speed), next.pause, next)
        }
    }

    var period: Double { walk?.period(size: Double(size)) ?? Self.period(legs) }

    private static func period(_ legs: [(from: CGPoint, to: CGPoint, walk: Double, pause: Double, arrive: Waypoint)]) -> Double {
        legs.reduce(0) { $0 + $1.walk + $1.pause }
    }

    /// Everywhere the routine goes, as a grid rect (for culling before any pose maths).
    var bounds: CGRect {
        if let walk {
            let b = walk.bounds
            return CGRect(x: origin.x + b.minX * size, y: origin.y + b.minY * size,
                          width: b.width * size, height: b.height * size).insetBy(dx: -0.3, dy: -0.3)
        }
        let pts = routine.waypoints.map(grid)
        let xs = pts.map(\.x), ys = pts.map(\.y)
        guard let x0 = xs.min(), let x1 = xs.max(), let y0 = ys.min(), let y1 = ys.max() else { return .zero }
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0).insetBy(dx: -0.3, dy: -0.3)
    }

    func pose(at time: TimeInterval) -> Pose {
        if let walk {
            let period = walk.period(size: Double(size))
            guard period > 0 else { return Pose(point: grid(Waypoint(0.5, 0.5)), pose: .idle, carrying: false, facing: .downLeft) }
            var t = (time + phase).truncatingRemainder(dividingBy: period)
            if t < 0 { t += period }
            let s = walk.spot(at: t, size: Double(size))
            return Pose(point: CGPoint(x: origin.x + CGFloat(s.x) * size, y: origin.y + CGFloat(s.y) * size),
                        pose: s.pose, carrying: s.carrying, facing: s.facing, height: s.height)
        }
        let legs = legs
        guard legs.count > 1 else {
            return Pose(point: grid(routine.waypoints.first ?? Waypoint(0.5, 0.5)), pose: .idle, carrying: false, facing: .downLeft)
        }
        let period = Self.period(legs)
        var t = (time + phase).truncatingRemainder(dividingBy: period)
        if t < 0 { t += period }
        for leg in legs {
            let facing = VillagerFacing(dx: leg.to.x - leg.from.x, dy: leg.to.y - leg.from.y)
            if t < leg.walk {
                let k = CGFloat(t / leg.walk)
                let e = k * k * (3 - 2 * k)
                let p = CGPoint(x: leg.from.x + (leg.to.x - leg.from.x) * e, y: leg.from.y + (leg.to.y - leg.from.y) * e)
                return Pose(point: p, pose: leg.arrive.pose == .boat ? .boat : .walk, carrying: leg.arrive.carry,
                            facing: facing)
            }
            t -= leg.walk
            if t < leg.pause {
                return Pose(point: leg.to, pose: leg.arrive.pose == .walk ? .idle : leg.arrive.pose,
                            carrying: leg.arrive.carry,
                            facing: leg.arrive.pose == .boat ? facing : facing.towardViewer)
            }
            t -= leg.pause
        }
        return Pose(point: legs[0].from, pose: .idle, carrying: false, facing: .downLeft)
    }
}

enum VillagerData {
    /// Caps, so the island stays calm and smooth.
    static let perPlace = 4
    static let maxVisible = 40
    static let maxTravellers = 6

    // MARK: Routines

    static let fisherman = Routine(name: "Rows out, casts a net and carries the catch home", role: .fisherman, waypoints: [
        Waypoint(0.5, 0.5, pause: 1.5, .idle),
        Waypoint(1.2, 0.5), // outer edge of the skirt
        Waypoint(1.45, 0.45, pause: 0.5, .boat),
        Waypoint(1.75, 0.75, pause: 3, .boat),
        Waypoint(1.45, 0.5, .boat),
        Waypoint(1.2, 0.5, carry: true),
        Waypoint(0.3, 0.72, pause: 2.5, .idle, carry: true),
    ])
    static let family = Routine(name: "Waits by the house", role: .family, waypoints: [
        Waypoint(0.28, 0.78, pause: 4, .idle), Waypoint(0.36, 0.7, pause: 2, .idle), Waypoint(0.22, 0.68, pause: 3, .idle),
    ], speed: 0.3)
    static let child = Routine(name: "Plays by the water", role: .child, waypoints: [
        Waypoint(0.88, 0.25, pause: 0.6), Waypoint(0.9, 0.62, pause: 0.4), Waypoint(0.78, 0.4, pause: 0.8),
    ], speed: 0.8)
    static let trader = Routine(name: "Keeps a market stall", role: .trader, waypoints: [
        Waypoint(0.72, 0.22, pause: 5, .work), Waypoint(0.8, 0.3, pause: 3, .idle),
    ], speed: 0.3)
    static let harvester = Routine(name: "Harvests wheat and carries it to the mill", role: .harvester, waypoints: [
        Waypoint(0.22, 0.8, pause: 3, .work), Waypoint(0.3, 0.7, pause: 2, .work),
        Waypoint(0.8, 0.5, pause: 2, .work, carry: true), Waypoint(0.76, 0.76, pause: 1.5, .idle),
    ])
    static let baker = Routine(name: "Brings bread from the oven", role: .baker, waypoints: [
        Waypoint(0.8, 0.55, pause: 3, .work), Waypoint(0.5, 0.58, pause: 2, .idle, carry: true), Waypoint(0.55, 0.42, pause: 2, .idle),
    ], speed: 0.35)
    static let gardener = Routine(name: "Tends the plants", role: .gardener, waypoints: [
        Waypoint(0.4, 0.45, pause: 3, .work), Waypoint(0.25, 0.3, pause: 3, .work), Waypoint(0.7, 0.3, pause: 3, .work),
        Waypoint(0.62, 0.65, pause: 2, .idle),
    ], speed: 0.3)
    static let shepherd = Routine(name: "Walks with the flock", role: .shepherd, waypoints: [
        Waypoint(0.3, 0.75, pause: 2, .idle), Waypoint(0.75, 0.8, pause: 2, .idle), Waypoint(0.8, 0.35, pause: 2, .idle),
    ], speed: 0.3)
    static let townsfolk = Routine(name: "Strolls through town", role: .townsfolk, waypoints: [
        Waypoint(0.5, 0.62, pause: 2, .idle), Waypoint(0.2, 0.5, pause: 1), Waypoint(0.4, 0.25, pause: 2, .idle),
        Waypoint(0.78, 0.3, pause: 1), Waypoint(0.78, 0.7, pause: 2, .idle),
    ], speed: 0.4)
    static let sailor = Routine(name: "Brings a ship into the harbour", role: .sailor, waypoints: [
        Waypoint(2.6, 0.2, pause: 1, .boat), Waypoint(1.35, 0.5, pause: 4, .boat), Waypoint(2.6, 0.8, pause: 6, .boat),
    ], speed: 0.4)
    /// The crowd that gathers in the plaza (local to the automatic starting square).
    static let crowd = Routine(name: "Gathers in the plaza", role: .crowd, waypoints: [
        Waypoint(0.3, 0.4, pause: 3, .idle), Waypoint(0.6, 0.3, pause: 4, .idle), Waypoint(0.7, 0.7, pause: 3, .idle),
    ], speed: 0.25)
    static func starterCrowdPlacement(island: Island) -> (origin: CGPoint, routine: Routine) {
        let starter = island.starterPlot
        let x = starter.x, y = starter.y, size = starter.size
        let sides: [[Island.Tile]] = [
            (0..<size).map { Island.Tile(x: x + $0, y: y + size) },
            (0..<size).map { Island.Tile(x: x + $0, y: y - 1) },
            (0..<size).map { Island.Tile(x: x + size, y: y + $0) },
            (0..<size).map { Island.Tile(x: x - 1, y: y + $0) }
        ]
        let occupied = island.allPlots
        let side = sides.first(where: { cells in
            cells.allSatisfy { cell in
                let centre = CGPoint(x: CGFloat(cell.x) + 0.5, y: CGFloat(cell.y) + 0.5)
                return island.tiles.contains(cell) && !occupied.contains { $0.rect.contains(centre) }
            }
        }) ?? sides[0]
        let points = side.map { CGPoint(x: CGFloat($0.x) + 0.5, y: CGFloat($0.y) + 0.5) }
        let origin = CGPoint(x: CGFloat(starter.x), y: CGFloat(starter.y))
        let waypoints = points.enumerated().map { index, point in
            Waypoint((point.x - origin.x) / CGFloat(size), (point.y - origin.y) / CGFloat(size),
                     pause: index == 0 ? 3 : index == 1 ? 4 : 3, .idle)
        }
        return (origin, Routine(name: "Gathers beside the tree by the water", role: .crowd, waypoints: waypoints, speed: 0.25))
    }

    /// Who lives in a complete Place of each style, in the order they move in.
    static func routines(for style: PlaceStyle) -> [Routine] {
        switch style {
        case .fishingVillage, .coastTown: [fisherman, family, child, trader]
        case .harbour: [sailor, fisherman, family, trader]
        case .farmstead: [harvester, baker, family, child]
        case .garden, .musicGarden, .vineyard, .oasis, .newJerusalem: [gardener, townsfolk, gardener, child]
        case .camp, .shepherds, .mountain: [shepherd, family, shepherd, child]
        default: [townsfolk, trader, family, child]
        }
    }

    static func boatTurns(plots: [Island.Plot], land: Set<Island.Tile>) -> [String: Int] {
        var turns: [String: Int] = [:]
        for plot in plots {
            let routines = routines(for: PlaceData.spec(for: plot.bookID).style)
            for (index, routine) in routines.enumerated() where routine.waypoints.contains(where: { $0.pose == .boat }) {
                turns["\(plot.bookID)-\(index)"] = (0..<4).first { turn in
                    let points = rotated(routine, by: turn).waypoints
                    for i in points.indices {
                        let next = points[(i + 1) % points.count]
                        if next.pose == .boat && !clear(points[i], next, plot: plot, land: land) { return false }
                    }
                    return true
                }
            }
        }
        return turns
    }

    static func rotated(_ routine: Routine, by turns: Int) -> Routine {
        guard turns > 0 else { return routine }
        let points = routine.waypoints.map { point in
            var (x, y) = (point.x, point.y)
            for _ in 0..<turns { (x, y) = (1 - y, x) }
            // At a negative-facing shore the exact boundary belongs to the skirt under floor().
            if point.pose == .walk && point.x == 1.2 {
                if turns == 2 { x = -0.200000001 }
                if turns == 3 { y = -0.200000001 }
            }
            return Waypoint(x, y, pause: point.pause, point.pose, carry: point.carry)
        }
        return Routine(name: routine.name, role: routine.role, waypoints: points, speed: routine.speed)
    }

    private static func clear(_ a: Waypoint, _ b: Waypoint, plot: Island.Plot, land: Set<Island.Tile>) -> Bool {
        let size = Double(plot.size)
        let x = Double(plot.x) + a.x * size, y = Double(plot.y) + a.y * size
        let dx = (b.x - a.x) * size, dy = (b.y - a.y) * size
        // Between consecutive grid crossings the entire segment occupies one cell.
        var cuts = [0.0, 1.0]
        for (start, delta) in [(x, dx), (y, dy)] where delta != 0 {
            let end = start + delta
            for line in Int(floor(min(start, end)))...Int(ceil(max(start, end))) {
                let t = (Double(line) - start) / delta
                if t > 0 && t < 1 { cuts.append(t) }
            }
        }
        cuts.sort()
        func open(_ t: Double) -> Bool {
            !land.contains(Island.Tile(x: Int(floor(x + t * dx)), y: Int(floor(y + t * dy))))
        }
        return cuts.allSatisfy(open) && zip(cuts, cuts.dropFirst()).allSatisfy { open(($0 + $1) / 2) }
    }

    /// The ready-made walk for villager `index` of a finished book, or nil to keep the routine:
    /// the sailor keeps his boat route, and a book without loops keeps today's routines. A
    /// fisherman on open sea walks the shore walk for that turn, then rows out as before.
    private static func walk(book: String, index: Int, routine: Routine, turn: Int?) -> TileWalk? {
        switch routine.role {
        case .sailor, .crowd:
            return nil
        case .fisherman:
            guard let turn else { return nil }
            // The routine's shore point (1.2, 0.5), then its three boat points, already turned.
            let trip = Array(routine.waypoints.dropFirst().prefix(4))
            return TileWalks.shore(book: book, index: index, turn: turn, trip: trip)
        default:
            return TileWalks.loop(book: book, index: index, role: routine.role)
        }
    }

    /// Villagers for every complete Place (1 + richness, up to 4 each), and the plaza crowd.
    static func villagers(island: Island) -> [Villager] {
        var out: [Villager] = []
        for plot in island.plots {
            guard let index = island.placeIndex(plot.bookID) else { continue }
            let item = island.items[index]
            guard item.total > 0, item.progress >= item.total else { continue }
            let spec = PlaceData.spec(for: plot.bookID)
            let count = min(perPlace, 1 + max(1, item.level))
            for (i, routine) in routines(for: spec.style).prefix(count).enumerated() {
                let id = "\(plot.bookID)-\(i)"
                let turn = island.boatTurns[id]
                let chosen = routine.waypoints.contains { $0.pose == .boat }
                    ? turn.map { rotated(routine, by: $0) } ?? townsfolk
                    : routine
                out.append(Villager(id: id, routine: chosen, walk: walk(book: plot.bookID, index: i, routine: chosen, turn: turn),
                                    origin: CGPoint(x: plot.x, y: plot.y),
                                    size: CGFloat(plot.size), phase: Double(Island.hash("\(plot.bookID)\(i)") % 97),
                                    kind: chosen.role.kind(id: id, index: i)))
            }
        }
        // A small crowd gathers in the plaza once any Place is complete.
        if !out.isEmpty {
            let crowdSize = min(6, 2 + out.count / 6)
            let crowdPlacement: (origin: CGPoint, routine: Routine) = island.hasFilledStarter
                ? starterCrowdPlacement(island: island)
                : (origin: CGPoint(x: CGFloat(island.starterPlot.x), y: CGFloat(island.starterPlot.y)), routine: crowd)
            let crowdRoutine = crowdPlacement.routine
            let crowdSizeInTiles = island.starterPlot.size
            for i in 0..<crowdSize {
                let id = "crowd-\(i)"
                out.append(Villager(id: id, routine: crowdRoutine, origin: crowdPlacement.origin,
                                    size: CGFloat(crowdSizeInTiles), phase: Double(i) * 3.7,
                                    kind: crowdRoutine.role.kind(id: id, index: i)))
            }
        }
        return out
    }
}

/// Someone walking a road between villages, or a cart rolling along it.
struct Traveller: Equatable {
    let road: [Island.Tile]
    let cart: Bool
    let phase: Double
    let kind: VillagerPictures.Kind

    struct Position {
        let point: CGPoint
        let facing: VillagerFacing
        let moving: Bool
    }

    static func kind(index: Int) -> VillagerPictures.Kind {
        index % 3 == 1 ? .cart : [.trader, .mother, .father, .shepherd][index % 4]
    }

    /// Everywhere the road goes, as a grid rect.
    var bounds: CGRect {
        let xs = road.map(\.x), ys = road.map(\.y)
        guard let x0 = xs.min(), let x1 = xs.max(), let y0 = ys.min(), let y1 = ys.max() else { return .zero }
        return CGRect(x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1)
    }

    /// Out and back along the road at a stroll, with a rest at each end.
    func position(at time: TimeInterval) -> Position {
        guard road.count > 1 else {
            let point = CGPoint(x: CGFloat(road.first?.x ?? 0) + 0.5, y: CGFloat(road.first?.y ?? 0) + 0.5)
            return Position(point: point, facing: .downLeft, moving: false)
        }
        let speed = cart ? 0.3 : 0.4
        let legs = Double(road.count - 1) / speed
        let rest = 4.0
        let period = 2 * (legs + rest)
        var t = (time + phase).truncatingRemainder(dividingBy: period)
        var back = false
        if t > legs + rest { t -= legs + rest; back = true }
        let s = min(Double(road.count - 1), max(0, t * speed))
        let d = back ? Double(road.count - 1) - s : s
        let i = min(road.count - 2, Int(d)), f = CGFloat(d - Double(i))
        let a = road[i], b = road[i + 1]
        let p = CGPoint(x: CGFloat(a.x) + 0.5 + CGFloat(b.x - a.x) * f, y: CGFloat(a.y) + 0.5 + CGFloat(b.y - a.y) * f)
        let dir = back ? -1 : 1
        let step = back ? max(0, Int(ceil(d)) - 1) : i
        let from = road[step], to = road[step + 1]
        let facing = VillagerFacing(dx: CGFloat((to.x - from.x) * dir), dy: CGFloat((to.y - from.y) * dir))
        let moving = t < legs
        return Position(point: p, facing: moving || cart ? facing : facing.towardViewer, moving: moving)
    }

    /// The longest roads get travellers (at most `VillagerData.maxTravellers`); a join is walked to
    /// its last cell and back. Once the Library has two storeys, readers also walk the longest roads
    /// that end at the Library, from the tile at the other end, stopping at the Library's side.
    static func make(island: Island) -> [Traveller] {
        var out = island.roads.filter { $0.count >= 4 }.sorted { ($0.count, $0.first?.x ?? 0) > ($1.count, $1.first?.x ?? 0) }
            .prefix(VillagerData.maxTravellers).enumerated()
            .map { Traveller(road: $1, cart: $0 % 3 == 1, phase: Double($0) * 11.3, kind: kind(index: $0)) }
        if island.library != nil, island.libraryGrowth.stage >= .upperFloor {
            let readers = island.libraryGrowth.stage == .upperFloor ? 2 : 4
            let library = IslandPlacement.libraryKey
            let routes = island.routes.compactMap { road -> [Island.Tile]? in
                guard let to = road.to, road.from == library || to == library, road.cells.count >= 3 else { return nil }
                return road.from == library ? road.cells.reversed() : road.cells
            }
                .sorted { ($0.count, $0.first?.x ?? 0, $0.first?.y ?? 0) > ($1.count, $1.first?.x ?? 0, $1.first?.y ?? 0) }
            for (i, route) in routes.prefix(readers).enumerated() {
                out.append(Traveller(road: route, cart: false, phase: Double(i) * 17.9, kind: .reader))
            }
        }
        return out
    }
}
