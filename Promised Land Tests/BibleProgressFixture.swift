import Testing
import Foundation
@testable import Promised_Land

/// Deterministic complete reading history for island and Library tests; never used by the app.
@MainActor
enum BibleProgressFixture {
    static let reads: [(book: String, chapter: Int, date: Date)] = {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        var out: [(book: String, chapter: Int, date: Date)] = []
        for (i, book) in BibleCatalog.books.enumerated() {
            for chapter in book.chapterNumbers {
                out.append((book.id, chapter, start.addingTimeInterval(Double(i) * 86_400 + Double(chapter) * 60)))
            }
        }
        return out
    }()

    static func reads(firstBooks books: Int) -> [(book: String, chapter: Int, date: Date)] {
        let ids = Set(BibleCatalog.books.prefix(books).map(\.id))
        return reads.filter { ids.contains($0.book) }
    }
}

@MainActor
struct CompleteBibleIslandTests {
    @Test("The full island has every Place complete, with villagers, roads and the throne room")
    func fullIsland() {
        let island = Island.build(chapters: BibleProgressFixture.reads, quizzes: [], verses: [], features: [.library, .throne],
                                  richnessOverride: 5)
        #expect(island.plots.count == 66)
        #expect(island.completed.count == 66)
        #expect(island.keysOnRoadNetwork == Set(island.allPlots.map(\.bookID) + [Island.starterKey]))
        #expect(island.items.contains { $0.kind == .throne })
        let villagers = VillagerData.villagers(island: island)
        #expect(villagers.filter { !$0.id.hasPrefix("crowd") }.count == 66 * VillagerData.perPlace)
        // A prefix of the books builds a smaller island.
        let half = Island.build(chapters: BibleProgressFixture.reads(firstBooks: 20), quizzes: [], verses: [])
        #expect(half.plots.count == 20)
    }
}
