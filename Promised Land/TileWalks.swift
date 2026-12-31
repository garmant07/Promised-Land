import CoreGraphics
import Foundation

// Walking loops on finished tiles (Stage 46). The architect made them from the approved walking
// maps (reference/walking-spaces): four closed loops a book, one for each villager, that go round
// the buildings, trees and water. Fishing towns also have four shore walks, one for each way the
// sea can lie. The app never searches for a path: it only plays these back.
//
// tile_walks.json is read once. Each loop's distances and pauses are added up once per book, loop
// and role, in tile fractions, and shared by every villager who walks it; a villager only adds its
// tile's origin and size. Finding where someone is at a moment is a binary search, with no arrays.

/// One point of a walk: x and y as parts of the tile (0…1, a little past the edge at the sea),
/// height in art blocks, and the pause there in seconds (0 walks straight on).
nonisolated struct TileWalkPoint: Sendable, Equatable {
    let x: Double
    let y: Double
    let height: Double
    let pause: Double
    /// Reached by boat (only on a fisherman's shore route).
    var boat = false
}

/// A walk ready to play back: a closed loop of points, with its legs' running totals.
nonisolated final class TileWalk: Sendable {
    /// Which walk this is. Two villagers with the same key walk exactly the same way.
    struct Key: Hashable, Sendable {
        let book: String
        let index: Int
        let role: Routine.Role
        /// The sea's quarter turns, for a fisherman's shore route; nil for a loop.
        let turn: Int?
    }

    /// The walk from `points[i]` to the next point, then the pause there.
    struct Leg: Sendable {
        let dx: Double
        let dy: Double
        /// Length in tile fractions.
        let length: Double
        let pause: Double
        let boat: Bool
        let facing: VillagerFacing
        let walkCarry: Bool
        let pausePose: VillagerPose
        let pauseCarry: Bool
        /// Land legs before this one: their total length, and their total pause.
        let lengthBefore: Double
        let pauseBefore: Double
    }

    /// Boat legs keep the old routine's pace: 0.7 of its 0.45 tiles a second, at least 0.4 s.
    static let boatSpeed = 0.45 * 0.7
    static let childSpeed = 0.6
    static let adultSpeed = 0.36

    let key: Key
    let points: [TileWalkPoint]
    let legs: [Leg]
    /// Cells a second on land.
    let speed: Double
    /// Legs `0..<landLegs` are timed by length and pause alone (binary searched); any after them
    /// (the fisherman's boat trip, at most four) are walked through one by one.
    let landLegs: Int
    /// Everywhere the walk goes, in tile fractions.
    let bounds: CGRect

    init(key: Key, points: [TileWalkPoint], landLegs: Int? = nil, carry: Carry? = nil) {
        self.key = key
        self.points = points
        let speed = key.role == .child ? Self.childSpeed : Self.adultSpeed
        self.speed = speed
        let n = points.count
        let land = min(n, landLegs ?? n)
        self.landLegs = land
        let xs = points.map(\.x), ys = points.map(\.y)
        bounds = CGRect(x: xs.min() ?? 0, y: ys.min() ?? 0,
                        width: (xs.max() ?? 0) - (xs.min() ?? 0), height: (ys.max() ?? 0) - (ys.min() ?? 0))

        // Pauses take turns between working and resting for those with a job; carrying follows
        // the job (or, for a fisherman, the catch). Worked out over two laps so the join is right.
        let carry = carry ?? Self.carry(for: key.role)
        let working: Set<Routine.Role> = [.trader, .harvester, .baker, .gardener]
        var poses = [VillagerPose](repeating: .idle, count: n)
        var stop = 0
        for i in 0..<n where points[(i + 1) % n].pause > 0 {
            let arrive = points[(i + 1) % n]
            poses[i] = arrive.boat ? .boat : working.contains(key.role) ? (stop % 2 == 0 ? .work : .idle) : .idle
            if !arrive.boat { stop += 1 }
        }
        var walkCarry = [Bool](repeating: false, count: n), pauseCarry = walkCarry
        switch carry {
        case .never:
            break
        case .afterWork:
            var holding = false
            for lap in 0..<2 {
                for i in 0..<n {
                    if lap == 1 { walkCarry[i] = holding }
                    guard points[(i + 1) % n].pause > 0 else { continue }
                    if lap == 1 { pauseCarry[i] = holding }
                    if poses[i] == .work { holding = true } else if poses[i] == .idle { holding = false }
                }
            }
        case .untilFirstStop:
            for i in 0..<n {
                walkCarry[i] = true
                if points[(i + 1) % n].pause > 0 && !points[(i + 1) % n].boat {
                    pauseCarry[i] = true
                    break
                }
            }
        }

        var legs: [Leg] = []
        legs.reserveCapacity(n)
        var lengthBefore = 0.0, pauseBefore = 0.0
        var facing = VillagerFacing.downLeft
        // A zero-length leg keeps the facing of the leg before it (from the end of the loop for the first).
        for i in (0..<n).reversed() {
            let a = points[i], b = points[(i + 1) % n]
            if a.x != b.x || a.y != b.y { facing = VillagerFacing(dx: b.x - a.x, dy: b.y - a.y); break }
        }
        for i in 0..<n {
            let a = points[i], b = points[(i + 1) % n]
            let dx = b.x - a.x, dy = b.y - a.y
            let length = hypot(dx, dy)
            if length > 0 { facing = VillagerFacing(dx: dx, dy: dy) }
            // The leg that closes the loop from a boat point (a fisherman rowing home to the shore
            // point) is rowed too: he steps out at the shore point, not out on the water.
            let boat = b.boat || (i == n - 1 && a.boat)
            legs.append(Leg(dx: dx, dy: dy, length: length, pause: b.pause, boat: boat, facing: facing,
                            walkCarry: walkCarry[i], pausePose: poses[i], pauseCarry: pauseCarry[i],
                            lengthBefore: lengthBefore, pauseBefore: pauseBefore))
            if i < land { lengthBefore += length; pauseBefore += b.pause }
        }
        self.legs = legs
    }

    enum Carry: Sendable {
        case never, afterWork, untilFirstStop
    }

    static func carry(for role: Routine.Role) -> Carry {
        switch role {
        case .harvester, .baker: .afterWork
        case .fisherman: .untilFirstStop
        default: .never
        }
    }

    /// Seconds to walk a leg on a tile `size` cells across.
    @inline(__always)
    private func walkTime(_ leg: Leg, size: Double) -> Double {
        leg.boat ? max(0.4, leg.length * size / Self.boatSpeed) : leg.length * size / speed
    }

    /// When the land leg `i` starts.
    @inline(__always)
    private func start(_ i: Int, size: Double) -> Double {
        let leg = legs[i]
        return leg.lengthBefore * size / speed + leg.pauseBefore
    }

    /// The land legs' total time.
    private func landTime(size: Double) -> Double {
        guard landLegs > 0 else { return 0 }
        let last = legs[landLegs - 1]
        return (last.lengthBefore + last.length) * size / speed + last.pauseBefore + last.pause
    }

    /// One whole loop, in seconds.
    func period(size: Double) -> Double {
        var t = landTime(size: size)
        for i in landLegs..<legs.count { t += walkTime(legs[i], size: size) + legs[i].pause }
        return t
    }

    /// Where someone is `t` seconds into the loop (0 ≤ t < period), in tile fractions.
    struct Spot {
        let x: Double
        let y: Double
        let height: Double
        let pose: VillagerPose
        let carrying: Bool
        let facing: VillagerFacing
    }

    func spot(at t: Double, size: Double) -> Spot {
        guard !legs.isEmpty else {
            return Spot(x: 0.5, y: 0.5, height: 0, pose: .idle, carrying: false, facing: .downLeft)
        }
        let land = landTime(size: size)
        if t < land {
            // The last land leg that has started by `t`.
            var lo = 0, hi = landLegs - 1
            while lo < hi {
                let mid = (lo + hi + 1) / 2
                if start(mid, size: size) <= t { lo = mid } else { hi = mid - 1 }
            }
            return spot(on: lo, local: t - start(lo, size: size), size: size)
        }
        var local = t - land
        for i in landLegs..<legs.count {
            let length = walkTime(legs[i], size: size) + legs[i].pause
            if local < length || i == legs.count - 1 { return spot(on: i, local: local, size: size) }
            local -= length
        }
        return spot(on: legs.count - 1, local: 0, size: size)
    }

    private func spot(on i: Int, local: Double, size: Double) -> Spot {
        let leg = legs[i]
        let a = points[i], b = points[(i + 1) % points.count]
        let walk = walkTime(leg, size: size)
        if local < walk || leg.pause == 0 {
            var k = walk > 0 ? min(1, max(0, local / walk)) : 1
            if leg.boat { k = k * k * (3 - 2 * k) } // Boats ease in and out, as before.
            return Spot(x: a.x + leg.dx * k, y: a.y + leg.dy * k, height: a.height + (b.height - a.height) * k,
                        pose: leg.boat ? .boat : .walk, carrying: leg.walkCarry, facing: leg.facing)
        }
        return Spot(x: b.x, y: b.y, height: b.height, pose: leg.pausePose, carrying: leg.pauseCarry,
                    facing: leg.boat ? leg.facing : leg.facing.towardViewer)
    }
}

/// The loops for every book, read once from tile_walks.json.
enum TileWalks {
    /// For tests: how often the file has been read, and how many walks have been built.
    private(set) static var fileReads = 0
    private(set) static var builds = 0
    static var builtCount: Int { cache.count }

    nonisolated private struct Book: Decodable {
        let loops: [[[Double]]]
        let shore: [[[Double]]]?
    }

    private static var books: [String: Book] = {
        fileReads += 1
        guard let url = Bundle.main.url(forResource: "tile_walks", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let books = try? JSONDecoder().decode([String: Book].self, from: data) else { return [:] }
        return books
    }()

    private static var cache: [TileWalk.Key: TileWalk] = [:]

    static func loopCount(_ book: String) -> Int { books[book]?.loops.count ?? 0 }
    static func shoreCount(_ book: String) -> Int { books[book]?.shore?.count ?? 0 }

    private static func points(_ raw: [[Double]]) -> [TileWalkPoint] {
        raw.compactMap { p in
            p.count >= 4 ? TileWalkPoint(x: p[0], y: p[1], height: p[2], pause: p[3]) : nil
        }
    }

    /// The villager `index`'s loop on `book`, walked as `role`; nil when the book has none.
    static func loop(book: String, index: Int, role: Routine.Role) -> TileWalk? {
        let key = TileWalk.Key(book: book, index: index, role: role, turn: nil)
        if let walk = cache[key] { return walk }
        guard let loops = books[book]?.loops, loops.indices.contains(index) else { return nil }
        let points = points(loops[index])
        guard points.count > 1 else { return nil }
        return store(TileWalk(key: key, points: points))
    }

    /// A fisherman's route with the sea `turn` quarter turns round: the shore point, the shore
    /// walk, the shore point again, then out in the boat and back (`trip`: the shore point then
    /// the boat points, already turned).
    static func shore(book: String, index: Int, turn: Int, trip: [Waypoint]) -> TileWalk? {
        let key = TileWalk.Key(book: book, index: index, role: .fisherman, turn: turn)
        if let walk = cache[key] { return walk }
        guard let shore = books[book]?.shore, shore.indices.contains(turn),
              let edge = trip.first, trip.count > 1 else { return nil }
        let walk = points(shore[turn])
        guard !walk.isEmpty else { return nil }
        let start = TileWalkPoint(x: edge.x, y: edge.y, height: 0, pause: edge.pause)
        let boats = trip.dropFirst().map {
            TileWalkPoint(x: $0.x, y: $0.y, height: 0, pause: $0.pause, boat: $0.pose == .boat)
        }
        let points = [start] + walk + [start] + boats
        return store(TileWalk(key: key, points: points, landLegs: walk.count + 1))
    }

    private static func store(_ walk: TileWalk) -> TileWalk {
        builds += 1
        cache[walk.key] = walk
        return walk
    }
}
