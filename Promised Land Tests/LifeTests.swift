import Testing
import Foundation
import CoreGraphics
@testable import Promised_Land

struct ProduceTests {
    let cal = Calendar(identifier: .gregorian)
    let day0 = Date(timeIntervalSince1970: 1_780_000_000)
    func day(_ n: Int) -> Date { day0.addingTimeInterval(Double(n) * 86_400 + 3600) }

    @Test("Nothing is produced until a Place is complete")
    func incomplete() {
        #expect(ProduceRules.ready(completed: nil, lastCollected: nil, readingDays: [cal.startOfDay(for: day(1))], calendar: cal) == 0)
    }

    @Test("Produce accrues only on days you read, from the day the Place was completed")
    func readingDaysOnly() {
        let days = ProduceRules.readingDays([day(0), day(0), day(5)], calendar: cal)
        #expect(ProduceRules.ready(completed: day(0), lastCollected: nil, readingDays: days, calendar: cal) == 2)
        // Reading before completion doesn't count.
        #expect(ProduceRules.ready(completed: day(3), lastCollected: nil, readingDays: days, calendar: cal) == 1)
        // A week without reading adds nothing.
        #expect(ProduceRules.ready(completed: day(6), lastCollected: nil, readingDays: days, calendar: cal) == 0)
    }

    @Test("The basket holds at most a few, and collecting empties it")
    func capAndCollect() {
        let days = ProduceRules.readingDays((0..<20).map(day), calendar: cal)
        #expect(ProduceRules.ready(completed: day(0), lastCollected: nil, readingDays: days, calendar: cal) == ProduceRules.cap)
        #expect(ProduceRules.ready(completed: day(0), lastCollected: day(19), readingDays: days, calendar: cal) == 0)
        #expect(ProduceRules.ready(completed: day(0), lastCollected: day(18), readingDays: days, calendar: cal) == 1)
    }

    @Test("Giving takes from what you've collected; bread and fish together feed the crowd")
    func giving() {
        let inv = ProduceRules.inventory(collected: [(.fish, 3), (.bread, 2), (.fish, 1)], given: [(.fish, 2), (.bread, 2)])
        #expect(inv == [.fish: 2])
        #expect(ProduceRules.isFeedingTheCrowd([.bread: 1, .fish: 1]))
        #expect(!ProduceRules.isFeedingTheCrowd([.fish: 3]))
        #expect(!FeedingTheCrowd.entry.reviewed)
    }
}

@MainActor
struct VillagerTests {
    let start = Date(timeIntervalSince1970: 1_780_000_000)

    func island(_ reads: [(String, ClosedRange<Int>, Int)]) -> Island {
        var all: [(book: String, chapter: Int, date: Date)] = []
        var n = 0.0
        for (b, r, times) in reads { for _ in 0..<times { for c in r { all.append((b, c, start.addingTimeInterval(n))); n += 60 } } }
        return Island.build(chapters: all, quizzes: [], verses: [], features: [.library])
    }

    @Test("Villagers move in only when a Place is complete, a few per Place (more with rereads)")
    func moveIn() {
        #expect(VillagerData.villagers(island: island([("ruth", 1...3, 1)])).isEmpty)
        let once = VillagerData.villagers(island: island([("ruth", 1...4, 1)])).filter { $0.id.hasPrefix("ruth") }
        let rich = VillagerData.villagers(island: island([("ruth", 1...4, 5)])).filter { $0.id.hasPrefix("ruth") }
        #expect(once.count == 2)
        #expect(rich.count == VillagerData.perPlace)
        // A crowd gathers in the plaza.
        #expect(VillagerData.villagers(island: island([("ruth", 1...4, 1)])).contains { $0.id.hasPrefix("crowd") })
    }

    @Test("A fisherman rows out onto open sea and comes home with the catch")
    func fisherman() {
        let i = island([("jonah", 1...4, 1), ("john", 1...21, 1)])
        let plot = i.plots.first { $0.bookID == "john" }!
        let fisher = VillagerData.villagers(island: i).first { $0.id == "john-0" }!
        var boat = false, carrying = false
        for t in stride(from: 0.0, to: fisher.period, by: 0.25) {
            let p = fisher.pose(at: t)
            #expect(p.point.x.isFinite && p.point.y.isFinite)
            if p.pose == .boat {
                boat = true
                #expect(!i.tiles.contains(Island.Tile(x: Int(floor(p.point.x)), y: Int(floor(p.point.y)))))
                #expect(!plot.rect.insetBy(dx: 0.05, dy: 0.05).contains(p.point), "the boat is out on the water")
            }
            if p.carrying { carrying = true }
        }
        #expect(boat && carrying)
    }

    @Test("Boats stay off land on full and crowded islands")
    func boatRoutes() {
        let books = BibleCatalog.books
        let saved = Dictionary(uniqueKeysWithValues: books.enumerated().map { index, book in
            (book.id, IslandPlacement(x: 10 + index % 9 * 5, y: index / 9 * 5, moved: true))
        })
        for placements in [[:], saved] {
            let built = Island.build(chapters: BibleProgressFixture.reads, quizzes: [], verses: [],
                                     features: [.library, .throne], placements: placements, richnessOverride: 5)
            let land = Set(built.tiles)
            let villagers = VillagerData.villagers(island: built)
            #expect(villagers.filter { !$0.id.hasPrefix("crowd") }.count == 66 * VillagerData.perPlace)
            #expect(!built.boatTurns.isEmpty)
            for v in villagers where v.routine.waypoints.contains(where: { $0.pose == .boat }) {
                for time in stride(from: 0.0, to: v.period, by: 0.025) {
                    let pose = v.pose(at: time)
                    if pose.pose == .boat {
                        #expect(!land.contains(Island.Tile(x: Int(floor(pose.point.x)), y: Int(floor(pose.point.y)))))
                    }
                }
            }
        }
    }

    @Test("At most six travellers walk the roads")
    func travellers() {
        let i = island(BibleCatalog.books.prefix(20).map { ($0.id, 1...1, 1) })
        #expect(Traveller.make(island: i).count <= VillagerData.maxTravellers)
        for t in Traveller.make(island: i) {
            let land = Set(i.tiles)
            for time in stride(from: 0.0, to: 120, by: 7) {
                let p = t.position(at: time).point
                #expect(land.contains(Island.Tile(x: Int(floor(p.x)), y: Int(floor(p.y)))))
            }
        }
    }

    @Test("Baskets sit on complete Places with produce waiting")
    func baskets() {
        let i = island([("ruth", 1...4, 1)])
        let life = IslandLife.make(island: i, baskets: ["ruth": 2, "john": 1])
        #expect(life.baskets.map(\.bookID) == ["ruth"])
        #expect(life.baskets.first?.kind == .bread)
    }

    @Test("Zoom buckets cover the whole zoom range")
    func buckets() {
        #expect(IslandRenderCache.bucket(for: 1) == 1)
        #expect(IslandRenderCache.bucket(for: 1.1) == 1.25)
        #expect(IslandRenderCache.bucket(for: 4) == 4)
    }
}

@MainActor
struct VillagerFrameTests {
    @Test("Travel follows all four grid facings and stops turn a person toward the viewer")
    func facing() {
        let directions: [(CGFloat, CGFloat, VillagerFacing, VillagerFacing)] = [
            (0, 1, .downLeft, .downLeft), (1, 0, .downRight, .downRight),
            (0, -1, .upRight, .downRight), (-1, 0, .upLeft, .downLeft),
            (1, -1, .upRight, .downRight)
        ]
        for (dx, dy, moving, stopped) in directions {
            let walker = Villager(id: "test", routine: Routine(name: "Test", waypoints: [
                Waypoint(0, 0), Waypoint(dx, dy, pause: 2)
            ], speed: 1), origin: .zero, size: 1, phase: 0, kind: .elder)
            #expect(walker.pose(at: 0.2).facing == moving)
            #expect(walker.pose(at: 2).facing == stopped)
        }
    }

    @Test("The return walk faces along each reversed road step and recalls its arrival at rest")
    func bentRoad() {
        let road = [Island.Tile(x: 0, y: 0), Island.Tile(x: 0, y: 1), Island.Tile(x: 1, y: 1)]
        let traveller = Traveller(road: road, cart: false, phase: 0, kind: .trader)
        #expect(traveller.position(at: 1).facing == .downLeft)
        #expect(traveller.position(at: 3).facing == .downRight)
        #expect(traveller.position(at: 10).facing == .upLeft)
        #expect(traveller.position(at: 11.5).facing == .upRight)
        #expect(traveller.position(at: 13).facing == .upRight)
        #expect(traveller.position(at: 15).facing == .downRight)
        #expect(!traveller.position(at: 15).moving)
        let cart = Traveller(road: road, cart: true, phase: 0, kind: .cart)
        #expect(cart.position(at: 18).facing == .upRight)
        #expect(!cart.position(at: 18).moving)
    }

    @Test("Figure clocks select the approved frame sequence, including a still boat")
    func frames() {
        #expect([0.0, 0.2, 0.4, 0.6, 0.8].map { VillagerPose.walk.pictureFrame(at: $0, reduceMotion: false) }
                == ["stand", "stepA", "stand", "stepB", "stand"])
        #expect([0.0, 0.5, 1.0].map { VillagerPose.work.pictureFrame(at: $0, reduceMotion: false) }
                == ["stand", "work", "stand"])
        #expect([0.0, 0.5, 1.0, 1.5].map { VillagerPose.boat.pictureFrame(at: $0, reduceMotion: false) }
                == ["stepB", "stand", "stepA", "stand"])
        #expect(VillagerPose.boat.pictureFrame(at: 1, reduceMotion: true) == "stand")
        #expect(VillagerPose.idle.pictureFrame(at: 1, reduceMotion: false) == "stand")
    }

    @Test("Every routine selects its assigned figure and variable roles use the stable ID")
    func kinds() {
        let fixed: [(Routine, VillagerPictures.Kind)] = [
            (VillagerData.fisherman, .fisherman), (VillagerData.trader, .trader),
            (VillagerData.harvester, .farmer), (VillagerData.baker, .baker),
            (VillagerData.gardener, .gardener), (VillagerData.shepherd, .shepherd),
            (VillagerData.sailor, .boat)
        ]
        for (routine, kind) in fixed {
            #expect(routine.role.kind(id: "test", index: 0) == kind)
        }
        let variable: [(Routine, [VillagerPictures.Kind])] = [
            (VillagerData.family, [.mother, .father]), (VillagerData.child, [.boy, .girl]),
            (VillagerData.townsfolk, [.elder, .mother, .father, .reader])
        ]
        for (routine, kinds) in variable {
            for id in ["john-0", "john-1", "luke-0", "luke-1"] {
                let expected = kinds[Island.hash(id) % kinds.count]
                #expect(routine.role.kind(id: id, index: 0) == expected)
                #expect(routine.role.kind(id: id, index: 1) == expected)
            }
        }
        let crowd: [VillagerPictures.Kind] = [.elder, .mother, .boy, .father, .girl, .reader]
        let island = Island(tiles: [], items: [])
        let starter = VillagerData.starterCrowdPlacement(island: island).routine
        for (index, kind) in crowd.enumerated() {
            #expect(starter.role.kind(id: "crowd", index: index) == kind)
            #expect(VillagerData.crowd.role.kind(id: "crowd", index: index) == kind)
        }
        #expect((0..<6).map(Traveller.kind(index:)) == [.trader, .cart, .father, .shepherd, .cart, .mother])
    }

    @Test("Only the three kinds with empty artwork use a route's carrying flag")
    func carrying() {
        let canBeEmpty: Set<VillagerPictures.Kind> = [.fisherman, .farmer, .baker]
        for kind in VillagerPictures.Kind.allCases {
            #expect(kind.skin(carrying: true) == "carry")
            #expect(kind.skin(carrying: false) == (canBeEmpty.contains(kind) ? "empty" : "carry"))
        }
    }
}
