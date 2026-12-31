import Testing
import Foundation
import CoreGraphics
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
