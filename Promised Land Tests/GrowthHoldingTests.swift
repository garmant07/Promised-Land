import Testing
import SwiftUI
import Foundation
@testable import Promised_Land

@MainActor
struct GrowthHoldingTests {
    @Test("Pending growth holds the previous scene and starter stages")
    func pendingGrowth() throws {
        let date = Date(timeIntervalSince1970: 1)
        let reads = (1...3).map { ("genesis", $0, date) } + [("psalms", 1, date)]
        let island = Island.build(chapters: reads, quizzes: [], verses: [], features: [.library])
        let scene = try #require(island.items.firstIndex { $0.source.bookID == "genesis" })
        let starter = try #require(island.index(of: .starter))
        let gardenSeen = 1, progressSeen = "genesis:1", starterSeen = false
        let held = HomeView.pendingSceneGrowth(island, gardenSeen: gardenSeen, progressSeen: progressSeen,
                                               starterSeen: starterSeen, chapterOrder: ["genesis": [1, 2, 3], "psalms": [1]])
        #expect(held[scene] == 1)
        #expect(held[starter] == 0)
        let empty = HomeView.pendingSceneGrowth(island, gardenSeen: 1, progressSeen: "genesis:3",
                                                starterSeen: true, chapterOrder: ["genesis": [1, 2, 3], "psalms": [1]])
        #expect(empty.isEmpty)
    }

    @Test("Growth and its seen writes wait until the island is uncovered")
    func growthWaitsForUncoveredIsland() {
        #expect(!HomeView.canStartGrowth(cloudsUp: true, sheetOpen: false, interiorOpen: false))
        #expect(!HomeView.canStartGrowth(cloudsUp: false, sheetOpen: true, interiorOpen: false))
        #expect(!HomeView.canStartGrowth(cloudsUp: false, sheetOpen: false, interiorOpen: true))
        #expect(HomeView.canStartGrowth(cloudsUp: false, sheetOpen: false, interiorOpen: false))
    }

    @Test("Filling the starter refreshes the hold with the same signature")
    func starterChangesGrowthObservation() {
        let before = HomeView.GrowthObservation(signature: "genesis:1", starterFilled: false)
        let after = HomeView.GrowthObservation(signature: "genesis:1", starterFilled: true)
        #expect(before != after)
    }

    @Test("Only the Library shortens its beat with Reduce Motion")
    func reduceMotionBeatDuration() {
        let kinds: [RevealStep.Kind] = [.found, .grow, .complete, .combined, .starter, .library]
        for kind in kinds {
            let step = RevealStep(id: "test", bookID: "genesis", kind: kind, caption: "",
                                  progressLabel: "", progress: 0, changes: [], focus: 0, moment: nil)
            #expect(step.beatDuration(reduceMotion: true) == (kind == .library ? 1.6 : step.originalBeatDuration))
        }
    }

    @Test("A held scene keeps the pieces from its earlier stage")
    func heldScene() throws {
        let island = Island.build(chapters: (1...10).map { ("genesis", $0, Date(timeIntervalSince1970: Double($0))) },
                                  quizzes: [], verses: [])
        let index = try #require(island.items.firstIndex { $0.source.bookID == "genesis" })
        let cache = IslandRenderCache.shared
        defer { cache.removeAll() }
        for stage in [1, 5] {
            let frame = try #require(cache.frame(island: island, size: CGSize(width: 390, height: 844),
                                                 insets: EdgeInsets(), zoom: 2, pan: .zero,
                                                 overrides: [index: CGFloat(stage)], hidden: [], bake: false))
            let held = frame.layers.compactMap { layer -> Island.Item? in
                guard case .item(let item) = layer, item.source.bookID == "genesis" else { return nil }
                return item
            }.first
            let item = try #require(held)
            #expect(SceneSystem.activeEvents(for: item) == SceneSystem.activeEvents(for: "genesis", at: stage))
        }
    }

    @Test("Reveal order matches normal order at every stage")
    func revealOrder() {
        for book in BibleCatalog.books {
            let island = Island.single(bookID: book.id, distinct: book.chapterCount, totalReads: book.chapterCount)
            guard let item = island.items.first else { continue }
            for stage in 0...book.chapterCount {
                let normal = SceneSystem.drawOrder(for: SceneSystem.activeEvents(for: item, at: stage), bookID: book.id, cache: false)
                for _ in 0..<20 {
                    #expect(SceneSystem.revealOrder(for: item, at: stage) == normal)
                }
            }
        }
    }

    @Test("Chapter and caption do not change a piece's appearance")
    func metadataIsNotAppearance() throws {
        let decoder = JSONDecoder()
        func event(_ chapter: Int, _ caption: String) throws -> SceneEvent {
            let json = """
            {"chapter":\(chapter),"action":"add","slot":"one","sprite":"code_eden1","u":0.5,"v":0.5,"width":0.4,"mirror":false,"caption":"\(caption)"}
            """
            return try decoder.decode(SceneEvent.self, from: Data(json.utf8))
        }
        #expect(SceneSystem.sameAppearance(try event(1, "first"), try event(2, "second")))
    }
}
