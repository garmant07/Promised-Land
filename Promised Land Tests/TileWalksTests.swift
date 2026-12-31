import Testing
import Foundation
import CoreGraphics
import SwiftUI
@testable import Promised_Land

/// Stage 46: villagers on finished tiles play back the architect's walking loops.
@MainActor
struct TileWalksTests {
    private final class Resources {}

    private struct Check: Decodable {
        let period: Double
        let at: [[Double]]
    }

    private static func checks() throws -> [String: [Check]] {
        let url = try #require(Bundle(for: Resources.self).url(forResource: "tile_walks_checks", withExtension: "json"))
        return try JSONDecoder().decode([String: [Check]].self, from: Data(contentsOf: url))
    }

    /// Books whose villagers include a fisherman.
    static var fishingBooks: [String] {
        BibleCatalog.books.map(\.id).filter { id in
            VillagerData.routines(for: PlaceData.spec(for: id).style).contains { $0.role == .fisherman }
        }
    }

    @Test("Every book has four loops, and every book with a fisherman has four shore walks")
    func counts() {
        #expect(BibleCatalog.books.count == 66)
        for book in BibleCatalog.books {
            #expect(TileWalks.loopCount(book.id) == 4, "\(book.id)")
        }
        #expect(Self.fishingBooks.count == 20)
        for id in Self.fishingBooks {
            #expect(TileWalks.shoreCount(id) == 4, "\(id)")
        }
    }

    @Test("All 264 loops match the architect's answer sheet")
    func matchesChecks() throws {
        let checks = try Self.checks()
        #expect(checks.count == 66)
        var compared = 0
        for (book, loops) in checks {
            #expect(loops.count == 4)
            for (index, check) in loops.enumerated() {
                let walk = try #require(TileWalks.loop(book: book, index: index, role: .townsfolk))
                #expect(abs(walk.period(size: 5) - check.period) < 0.01, "\(book) \(index)")
                for at in check.at {
                    let spot = walk.spot(at: at[0], size: 5)
                    #expect(abs(spot.x - at[1]) < 0.0005, "\(book) \(index) x at \(at[0])")
                    #expect(abs(spot.y - at[2]) < 0.0005, "\(book) \(index) y at \(at[0])")
                    #expect(abs(spot.height - at[3]) < 0.01, "\(book) \(index) height at \(at[0])")
                    #expect((spot.pose == .walk) == (at[4] == 1), "\(book) \(index) walking at \(at[0])")
                }
                compared += 1
            }
        }
        #expect(compared == 264)
    }

    @Test("A loop never jumps, including where it joins back up")
    func noJumps() throws {
        for book in BibleCatalog.books {
            for index in 0..<4 {
                for role in [Routine.Role.townsfolk, .child, .harvester] {
                    let walk = try #require(TileWalks.loop(book: book.id, index: index, role: role))
                    let size = 5.0, step = 0.05
                    let period = walk.period(size: size)
                    // Cells moved in one step at most, with a little room for rounding.
                    let limit = walk.speed * step + 1e-6
                    var last = walk.spot(at: 0, size: size)
                    var t = step
                    while t <= period + step {
                        let spot = walk.spot(at: t.truncatingRemainder(dividingBy: period), size: size)
                        let moved = hypot(spot.x - last.x, spot.y - last.y) * size
                        #expect(moved <= limit, "\(book.id) \(index) \(role) at \(t)")
                        last = spot
                        t += step
                    }
                }
            }
        }
    }

    @Test("Pauses take turns between work and rest for those with a job; carrying follows the work")
    func posesAndCarrying() throws {
        let walk = try #require(TileWalks.loop(book: "ruth", index: 0, role: .harvester))
        let stops = walk.legs.filter { $0.pause > 0 }
        #expect(stops.count >= 2)
        for (k, leg) in stops.enumerated() {
            #expect(leg.pausePose == (k % 2 == 0 ? .work : .idle))
        }
        // After a work pause they carry, until the next rest ends.
        let firstWork = try #require(walk.legs.firstIndex { $0.pause > 0 && $0.pausePose == .work })
        #expect(!walk.legs[firstWork].pauseCarry || stops.count % 2 == 1)
        #expect(walk.legs[(firstWork + 1) % walk.legs.count].walkCarry)

        let townsfolk = try #require(TileWalks.loop(book: "ruth", index: 0, role: .townsfolk))
        #expect(townsfolk.legs.allSatisfy { ($0.pause == 0 || $0.pausePose == .idle) && !$0.walkCarry && !$0.pauseCarry })
        let gardener = try #require(TileWalks.loop(book: "ruth", index: 0, role: .gardener))
        #expect(gardener.legs.contains { $0.pausePose == .work })
        #expect(gardener.legs.allSatisfy { !$0.walkCarry && !$0.pauseCarry })
    }

    @Test("Children walk at 0.6 cells a second, everyone else at 0.36")
    func speeds() throws {
        let child = try #require(TileWalks.loop(book: "genesis", index: 3, role: .child))
        let adult = try #require(TileWalks.loop(book: "genesis", index: 3, role: .family))
        #expect(child.speed == 0.6 && adult.speed == 0.36)
        let pauses = adult.legs.reduce(0) { $0 + $1.pause }
        let walking = adult.legs.reduce(0) { $0 + $1.length } * 5
        #expect(abs(adult.period(size: 5) - (walking / 0.36 + pauses)) < 1e-9)
        #expect(abs(child.period(size: 5) - (walking / 0.6 + pauses)) < 1e-9)
    }

    @Test("A walk is built once and shared")
    func shared() throws {
        let a = try #require(TileWalks.loop(book: "luke", index: 2, role: .family))
        let builds = TileWalks.builds
        let b = try #require(TileWalks.loop(book: "luke", index: 2, role: .family))
        #expect(a === b)
        #expect(TileWalks.builds == builds)
        #expect(TileWalks.fileReads == 1)
    }
}

/// Stage 46: who walks which loop on a real island, and the fishermen's shore routes.
@MainActor
struct VillagerWalkTests {
    static let island = Island.build(chapters: BibleProgressFixture.reads, quizzes: [], verses: [],
                                     features: [.library, .throne], richnessOverride: 5)

    private func shoreWalker(_ book: String, turn: Int) throws -> Villager {
        let routine = VillagerData.rotated(VillagerData.fisherman, by: turn)
        let walk = try #require(TileWalks.shore(book: book, index: 0, turn: turn,
                                                trip: Array(routine.waypoints.dropFirst().prefix(4))))
        return Villager(id: "\(book)-0", routine: routine, walk: walk, origin: .zero, size: 5, phase: 0, kind: .fisherman)
    }

    @Test("Villager i of a book walks loop i; the sailor keeps his boat; ids, kinds and phases are as before")
    func assignment() throws {
        let villagers = VillagerData.villagers(island: Self.island)
        let people = villagers.filter { !$0.id.hasPrefix("crowd") }
        #expect(people.count == 66 * VillagerData.perPlace)
        for v in people {
            let parts = v.id.split(separator: "-")
            let book = String(parts[0]), index = try #require(Int(parts[1]))
            #expect(v.phase == Double(Island.hash("\(book)\(index)") % 97))
            #expect(v.kind == v.routine.role.kind(id: v.id, index: index))
            if v.routine.role == .sailor {
                #expect(v.walk == nil, "the sailor's boat route stays")
                continue
            }
            let walk = try #require(v.walk, "\(v.id)")
            #expect(walk.key.book == book && walk.key.index == index && walk.key.role == v.routine.role)
            if v.routine.role == .fisherman {
                #expect(walk.key.turn == Self.island.boatTurns[v.id])
            } else {
                #expect(walk.key.turn == nil)
            }
        }
        // The plaza crowd keeps its routine.
        #expect(villagers.filter { $0.id.hasPrefix("crowd") }.allSatisfy { $0.walk == nil })
    }

    @Test("Fishermen, all four turns: the boat stays off the tile, the walk joins the shore without a jump, and the catch is carried only to the first stop")
    func shoreRoutes() throws {
        for book in TileWalksTests.fishingBooks {
            for turn in 0..<4 {
                let v = try shoreWalker(book, turn: turn)
                let walk = try #require(v.walk)
                let size = Double(v.size), step = 0.05, period = v.period
                // The shore walk starts and ends right by the shore point.
                let n = walk.points.count, m = n - 5
                #expect(walk.legs[0].length < 0.05 && walk.legs[m].length < 0.05, "\(book) \(turn)")
                // When the first rest on land ends.
                var t = 0.0, firstStopEnds = 0.0
                for leg in walk.legs {
                    t += leg.length * size / walk.speed + leg.pause
                    if leg.pause > 0 && !leg.boat { firstStopEnds = t; break }
                }
                var last = v.pose(at: 0)
                var time = step
                var rowed = false
                while time <= period + step {
                    let p = v.pose(at: time)
                    let limit = (p.pose == .boat || last.pose == .boat ? 1.5 * TileWalk.boatSpeed : walk.speed) * step + 1e-6
                    let moved = hypot(p.point.x - last.point.x, p.point.y - last.point.y)
                    #expect(moved <= limit, "\(book) turn \(turn) jumps at \(time)")
                    if p.pose == .boat {
                        rowed = true
                        #expect(!CGRect(x: 0, y: 0, width: size, height: size).contains(p.point), "\(book) \(turn) boat on the tile")
                        #expect(!p.carrying)
                    }
                    let local = time.truncatingRemainder(dividingBy: period)
                    if abs(local - firstStopEnds) > step, local > step / 2, period - local > step / 2 {
                        #expect(p.carrying == (local < firstStopEnds), "\(book) \(turn) carrying at \(local)")
                    }
                    last = p
                    time += step
                }
                #expect(rowed)
            }
        }
    }

    @Test("Fishermen, all four turns: never on foot further out to sea than the shore point, so they row all the way home")
    func rowsHome() throws {
        for book in TileWalksTests.fishingBooks {
            for turn in 0..<4 {
                let v = try shoreWalker(book, turn: turn)
                let size = Double(v.size), step = 0.05
                // How far past the tile's edge a point is, in cells (0 on the tile).
                func outside(_ p: CGPoint) -> Double {
                    hypot(max(0, -p.x, p.x - size), max(0, -p.y, p.y - size))
                }
                let edge = v.routine.waypoints[1]
                let limit = outside(CGPoint(x: edge.x * size, y: edge.y * size)) + 1e-6
                var time = 0.0
                while time <= v.period {
                    let p = v.pose(at: time)
                    if p.pose != .boat {
                        #expect(outside(p.point) <= limit, "\(book) turn \(turn) on foot over the water at \(time)")
                    }
                    time += step
                }
            }
        }
    }

    @Test("Making villagers twice for a full island reads the file once and builds each walk once")
    func madeOnce() {
        let first = IslandLife.make(island: Self.island)
        let builds = TileWalks.builds
        let second = IslandLife.make(island: Self.island)
        #expect(TileWalks.fileReads == 1)
        #expect(TileWalks.builds == builds)
        #expect(TileWalks.builds == TileWalks.builtCount)
        #expect(first == second)
        // Shared, not copied.
        for (a, b) in zip(first.villagers, second.villagers) where a.walk != nil {
            #expect(a.walk === b.walk)
        }
    }
}

/// Stage 46: raised ground lifts only the picture. Renders images, so serialized (NOTES 98).
@MainActor
@Suite(.serialized)
struct WalkHeightTests {
    /// Someone standing on flat ground `height` blocks up, walking toward +x at time 0.
    private func standing(at height: Double) -> IslandLife {
        let key = TileWalk.Key(book: "test-\(height)", index: 0, role: .townsfolk, turn: nil)
        let walk = TileWalk(key: key, points: [TileWalkPoint(x: 0, y: 0, height: height, pause: 0),
                                               TileWalkPoint(x: 1, y: 0, height: height, pause: 2)])
        var life = IslandLife(villagers: [Villager(id: "test", routine: VillagerData.townsfolk, walk: walk,
                                                   origin: .zero, size: 1, phase: 0, kind: .elder)])
        life.villagerHomes = life.villagers.map(\.bounds)
        return life
    }

    private func painted(_ life: IslandLife, _ shown: LifeDirector.Shown, layout: IslandLayout,
                         pictures: VillagerPictures) throws -> CGRect {
        let canvas = Canvas { context, _ in
            IslandLife.drawFigure(&context, shown, life: life, layout: layout, size: .large,
                                  reduceMotion: true, pictures: pictures)
        }
        let image = try #require(ImageRenderer(content: canvas.frame(width: 420, height: 420)).cgImage)
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                             bytesPerRow: 0, space: space,
                                             bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
        var left = image.width, right = -1, top = image.height, bottom = -1
        for y in 0..<image.height {
            for x in 0..<image.width where bytes[y * context.bytesPerRow + x * 4 + 3] > 0 {
                left = min(left, x); right = max(right, x); top = min(top, y); bottom = max(bottom, y)
            }
        }
        try #require(right >= left)
        return CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
    }

    @Test("A villager five blocks up is painted exactly the lift higher, inside its figureRect, with the same pieces over it")
    func lifted() async throws {
        let flat = standing(at: 0), raised = standing(at: 5)
        #expect(raised.villagers[0].pose(at: 0).height == 5)
        // The ground point the director sorts and clips by is not lifted.
        let ground = IslandLayout(island: Island(tiles: [], items: []), size: CGSize(width: 420, height: 420))
        let everywhere = CGRect(x: -10_000, y: -10_000, width: 20_000, height: 20_000)
        let flatFeet = try #require(flat.figures(layout: ground, viewport: everywhere).first).position(0.5)
        let raisedFeet = try #require(raised.figures(layout: ground, viewport: everywhere).first).position(0.5)
        #expect(flatFeet == raisedFeet)

        // Painted through the real drawing path.
        let pictures = VillagerPictures()
        let task = try #require(pictures.request(.elder, size: .large))
        await task.value
        let layout = IslandLayout(island: Island(tiles: [], items: []), size: CGSize(width: 420, height: 420))
        let lift = 5 * 22 / 25.6 * layout.u
        let shown = LifeDirector.Shown(id: "v0", time: 0, point: CGPoint(x: 210, y: 300), opacity: 1)
        let low = try painted(flat, shown, layout: layout, pictures: pictures)
        let high = try painted(raised, shown, layout: layout, pictures: pictures)
        #expect(lift > 10)
        #expect(abs((low.minY - high.minY) - lift) <= 1)
        #expect(abs((low.maxY - high.maxY) - lift) <= 1)
        #expect(low.minX == high.minX && low.width == high.width && low.height == high.height)
        let lowRect = flat.figureRect(shown, u: layout.u, reduceMotion: true)
        let highRect = raised.figureRect(shown, u: layout.u, reduceMotion: true)
        #expect(lowRect.contains(low) && highRect.contains(high))
        #expect(abs(lowRect.minY - highRect.minY - lift) < 0.0001 && lowRect.size == highRect.size)

        // Standing behind tall pieces on a full island: what's drawn over them comes from the feet,
        // which stay on the ground.
        let island = VillagerWalkTests.island
        let size = CGSize(width: 390, height: 844)
        var compared = 0
        for item in island.items where item.kind.isTall {
            let base = IslandLayout(island: island, size: size, zoom: 6)
            let p = base.point(item.gx, item.gy)
            let view = base.panned(CGSize(width: size.width / 2 - p.x, height: size.height / 2 - p.y))
            let order = IslandDepthOrder()
            order.update(island: island, layout: view, overrides: [:], hidden: [])
            let items = IslandWorld.visibleItems(order.all, layout: view, visible: CGRect(origin: .zero, size: size))
            let feet = view.point(item.gx - 0.4, item.gy - 0.4)
            let at = LifeDirector.Shown(id: "v0", time: 0, point: feet, opacity: 1)
            let a = IslandWorld.Figure(id: "v0", feet: feet, rect: flat.figureRect(at, u: view.u, reduceMotion: true))
            let b = IslandWorld.Figure(id: "v0", feet: feet, rect: raised.figureRect(at, u: view.u, reduceMotion: true))
            let over = IslandWorld.itemsOver(a, items: items, layout: view)
            guard !over.isEmpty else { continue }
            #expect(IslandWorld.itemsOver(b, items: items, layout: view) == over, "\(item.kind)")
            compared += 1
            if compared == 12 { break }
        }
        #expect(compared > 0)
    }
}
