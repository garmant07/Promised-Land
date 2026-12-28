import Foundation
import Testing
@testable import Promised_Land

@MainActor
struct StarterTileTests {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)

    private func psalm(_ chapter: Int = 1) -> [(book: String, chapter: Int, date: Date)] {
        [("psalms", chapter, start)]
    }

    @Test("Psalm 1 fills the starter without founding the Psalms Place")
    func psalmOneOwnsStarter() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        #expect(island.hasFilledStarter)
        #expect(island.plots.first(where: { $0.bookID == "psalms" }) == nil)
        #expect(island.starterPlot?.size == 3)
        #expect(island.tiles.contains { $0.x == 2 && $0.y == 2 })
    }

    @Test("Unchecked Psalm 1 leaves the starting square empty")
    func uncheckedPsalmDoesNotFill() {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                  unchecked: [("psalms", 1)])
        #expect(!island.hasFilledStarter)
    }

    @Test("Saved occupancy on the new edge keeps the square empty")
    func savedOccupancy() {
        let edge = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                placements: ["genesis": IslandPlacement(x: 2, y: 0)])
        let beside = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                 placements: ["genesis": IslandPlacement(x: 3, y: 0)])
        let diagonal = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                    placements: ["genesis": IslandPlacement(x: -2, y: 3)])
        #expect(!edge.hasFilledStarter)
        #expect(beside.hasFilledStarter)
        #expect(diagonal.hasFilledStarter)
    }

    @Test("Extras on the filled starter are conflicts and open land avoids them")
    func extrasAreClosed() {
        let extra = PlacedExtraInfo(id: "bench", kind: .bench, x: 0.5, y: 0.5)
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library], extras: [extra])
        #expect(island.conflicts.contains("extra:bench"))
        #expect(island.openLand(near: CGPoint(x: 0.5, y: 0.5), taken: [])?.x != 0)
            || #expect(island.openLand(near: CGPoint(x: 0.5, y: 0.5), taken: [])?.y != 0)
    }

    @Test("A draft drop checks against the filled starter")
    func draftDropConflicts() {
        let saved = ["genesis": IslandPlacement(x: 6, y: 0, moved: true)]
        let draft = ["genesis": IslandPlacement(x: 0, y: 0, moved: true)]
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                  placements: draft, libraryAvoid: saved)
        #expect(island.hasFilledStarter)
        #expect(island.conflicts.contains("genesis"))
    }

    @Test("Starter reveal precedes the ordinary Psalms reveal")
    func starterReveal() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let step = try #require(RevealPlanner.starterStep(island: island))
        #expect(step.caption == "Psalm 1: a tree grows by the water")
        #expect(step.progressLabel == "The tree by the water")
        #expect(step.changes.count == 1)
    }

    @Test("Starter insight card uses the approved copy")
    func starterInsight() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let item = try #require(island.items.first { $0.source == .feature(.starter) })
        let subject = try #require(InsightSubject.island(item))
        #expect(subject.title == "The tree by the water")
        #expect(subject.description == "Psalm 1 says that someone who loves God's teaching is like a tree planted by streams of water.")
        #expect(subject.bookID == "psalms" && subject.chapters == [1])
    }
}
