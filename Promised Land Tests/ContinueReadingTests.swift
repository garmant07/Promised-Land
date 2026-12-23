import Testing
import Foundation
@testable import Promised_Land

@MainActor
struct ContinueReadingTests {
    private func suggestion(_ id: String = "john", chapter: Int = 4, read: Int = 3,
                            kind: ReadingSuggestion.Kind = .continuing) throws -> ReadingSuggestion {
        ReadingSuggestion(kind: kind, book: try #require(BibleCatalog.book(id: id)), chapter: chapter, read: read)
    }

    @Test("Continue copy includes rounded minutes from cached text without a request")
    func cachedLabel() throws {
        let bible = MockBibleService()
        bible.cached["john.4"] = ChapterText(bookID: "john", chapter: 4, translation: "NIV",
            verses: [Verse(number: 1, text: Array(repeating: "word", count: 1001).joined(separator: " "))],
            copyright: "", fetched: .now, origin: .cache)
        let label = ContinueReadingLabel(suggestion: try suggestion(), bible: bible, translation: .niv)
        #expect(label.title == "Continue · John 4")
        #expect(label.subtitle == "3 of 21 chapters · about 6 min")
        #expect(label.accessibilityLabel == "Continue reading John 4")
        #expect(bible.requests == 0)
    }

    @Test("Unknown text omits minutes even when live text is available")
    func uncachedLabel() throws {
        let bible = MockBibleService()
        let label = ContinueReadingLabel(suggestion: try suggestion(), bible: bible, translation: .niv)
        #expect(label.subtitle == "3 of 21 chapters")
        #expect(label.minutes == nil)
        #expect(bible.requests == 0)
    }

    @Test("Suggested chapters say Start and A place to begin with or without text")
    func suggestedLabel() throws {
        let suggestion = try suggestion("genesis", chapter: 1, read: 0, kind: .suggested)
        for bible: any BibleService in [MockBibleService(), BundledBibleService()] {
            let label = ContinueReadingLabel(suggestion: suggestion, bible: bible, translation: .asv)
            #expect(label.title == "Start · Genesis 1")
            #expect(label.subtitle == "A place to begin")
            #expect(label.accessibilityLabel == "Start reading Genesis 1")
        }
    }

    @Test("One-chapter books use singular chapter")
    func oneChapter() throws {
        let label = ContinueReadingLabel(suggestion: try suggestion("jude", chapter: 1, read: 0),
                                        bible: MockBibleService(), translation: .asv)
        #expect(label.subtitle == "0 of 1 chapter")
    }

    @Test("Psalms use the reader's singular display name")
    func psalmTitle() throws {
        let label = ContinueReadingLabel(suggestion: try suggestion("psalms", chapter: 23),
                                        bible: MockBibleService(), translation: .asv)
        #expect(label.title == "Continue · Psalm 23")
        #expect(label.accessibilityLabel == "Continue reading Psalm 23")
    }

    @Test("Minutes round up at 200 words and never show zero")
    func minutes() {
        for (words, expected) in [(0, 1), (1, 1), (199, 1), (200, 1), (201, 2), (1001, 6)] {
            #expect(ContinueReadingLabel.minutes(words: words) == expected)
        }
    }

    @Test("All catalog chapter links round-trip with Continue and New journal entry")
    func linkRoundTrips() throws {
        for book in BibleCatalog.books {
            for chapter in book.chapterNumbers {
                let link = AppLink.read(ChapterRef(bookID: book.id, chapter: chapter))
                #expect(AppLink(url: try #require(link.url)) == link)
            }
        }
        for link in [AppLink.continueReading, .newJournalEntry] {
            #expect(AppLink(url: try #require(link.url)) == link)
        }
    }

    @Test("Malformed links, unknown books and invalid chapters are ignored")
    func invalidLinks() throws {
        for value in [
            "https://read/john/3", "promisedland://other", "promisedland://read/unknown/1",
            "promisedland://read/john/0", "promisedland://read/john/22",
            "promisedland://read/john/-1", "promisedland://read/john/3.0",
            "promisedland://read/john/three", "promisedland://read/john",
            "promisedland://read/john/3/extra", "promisedland://read//3",
            "promisedland://read/john/3?chapter=4", "promisedland://read/john/3#fragment",
            "promisedland://person@read/john/3", "promisedland://read:42/john/3",
            "promisedland://continue/extra", "promisedland://journal/old",
            "promisedland://journal/new/extra"
        ] {
            #expect(AppLink(url: try #require(URL(string: value))) == nil, "\(value)")
        }
    }

    @Test("Repeated links remain distinct requests")
    func repeatedRequests() {
        let router = AppLinkRouter()
        router.open(.continueReading)
        let first = router.request?.id
        router.open(.continueReading)
        #expect(router.request?.id != first)
        #expect(router.request?.link == .continueReading)
    }

    @Test("The shared reading rule continues at the first unread chapter")
    func suggestionRule() throws {
        let reads = (1...3).map { ChapterRead(bookID: "john", chapterNumber: $0) }
        let progress = GameProgress(reads: reads, quizzes: [], memorised: [])
        let next = try #require(ReadingSuggestion.make(from: progress))
        #expect(next.ref == ChapterRef(bookID: "john", chapter: 4))
        #expect(next.read == 3)
        #expect(next.kind == .continuing)
        let fresh = GameProgress(reads: [], quizzes: [], memorised: [])
        #expect(ReadingSuggestion.make(from: fresh)?.ref == ChapterRef(bookID: "genesis", chapter: 1))
    }
}
