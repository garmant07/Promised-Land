import Testing
import Foundation
@testable import Promised_Land

@MainActor
struct QuestionCitationTests {
    @Test("Single verses, full names, ranges, comma continuations and cross references parse literally")
    func examples() {
        let single = QuestionCitation.parse(text: "What happened? (1:3)", bookID: "genesis", chapter: 1)
        #expect(single.firstRoute == ReaderRoute(reference: ChapterRef(bookID: "genesis", chapter: 1), verse: 3))
        #expect(single.spans.first?.lastVerse == 3)
        let range = QuestionCitation.parse(text: "Read Genesis 1:3–5.", bookID: "genesis", chapter: 1)
        #expect(range.spans == [.init(bookID: "genesis", firstChapter: 1, firstVerse: 3, lastChapter: 1, lastVerse: 5)])
        let multiple = QuestionCitation.parse(text: "(2:8-9, 15-25; Revelation 22:1-5)", bookID: "genesis", chapter: 2)
        #expect(multiple.spans.count == 3)
        #expect(multiple.spans[1].firstVerse == 15)
        #expect(multiple.spans[1].lastVerse == 25)
        #expect(multiple.spans[2].bookID == "revelation")
        let cross = QuestionCitation.parse(text: "(5:22-6:1)", bookID: "exodus", chapter: 5)
        #expect(cross.spans.first?.firstChapter == 5)
        #expect(cross.spans.first?.lastChapter == 6)
        #expect(cross.spans.first?.contains(chapter: 6, verse: 1) == true)
        #expect(cross.spans.first?.contains(chapter: 6, verse: 2) == false)
        let numbered = QuestionCitation.parse(text: "(7:7; 1 Peter 3:20-22)", bookID: "genesis", chapter: 7)
        #expect(numbered.spans.last?.bookID == "1peter")
    }

    @Test("A range displays every cited verse in the selected translation and opens its first verse")
    func rangeEvidence() async {
        let question = ChapterQuestion(bookID: "genesis", chapter: 1, prompt: "Read this passage. (1:3-5)",
                                       options: ["One", "Two"], answer: 0, reference: "Genesis 1")
        let mock = MockBibleService()
        let passage = ChapterText(bookID: "genesis", chapter: 1, translation: "BSB",
                                  verses: (1...6).map { Verse(number: $0, text: "Selected translation verse \($0)") },
                                  copyright: "Test", fetched: .now)
        let evidence = await QuestionVerseEvidence.load(question: question, passage: passage, service: mock, translation: .bsb)
        #expect(evidence.text == "3 Selected translation verse 3 (BSB)\n4 Selected translation verse 4 (BSB)\n5 Selected translation verse 5 (BSB)")
        #expect(evidence.citation.firstRoute.verse == 3)
        #expect(mock.requests == 0)
    }

    @Test("No citation means exactly the approved box copy, no verse text, and the chapter top")
    func chapterFallback() {
        let question = ChapterQuestion(bookID: "genesis", chapter: 1,
                                       prompt: "God made light before the sun. What can we learn?",
                                       options: ["One", "Two"], answer: 0, reference: "Genesis 1")
        let evidence = QuestionVerseEvidence.resolve(question: question, passage: nil, service: MockBibleService(), translation: .asv)
        #expect(evidence.heading == "Not quite. It's in Genesis 1.")
        #expect(evidence.text.isEmpty)
        #expect(evidence.citation.spans.isEmpty)
        #expect(evidence.citation.firstRoute == ReaderRoute(reference: ChapterRef(bookID: "genesis", chapter: 1)))
    }

    @Test("All 9512 imported questions cite existing ASV verses or use the 518 chapter fallbacks")
    func entireCorpus() async throws {
        var questions: [ChapterQuestion] = []
        for book in BibleCatalog.books {
            for chapter in book.chapterNumbers {
                questions += QuestionData.questions(bookID: book.id, chapter: chapter)
            }
        }
        #expect(questions.count == 9_512)
        var versesByChapter: [ChapterRef: Set<Int>] = [:]
        let local = LocalBibleService()
        // Build a compact existence index once. The tests never use the API.
        for book in BibleCatalog.books {
            for chapter in book.chapterNumbers {
                let text = try await local.chapter(bookID: book.id, chapter: chapter, translation: .asv)
                versesByChapter[ChapterRef(bookID: book.id, chapter: chapter)] = Set(text.verses.map(\.number))
            }
        }
        var parsed = 0
        var fallback = 0
        for question in questions {
            let citation = QuestionCitation.parse(text: question.prompt, bookID: question.bookID, chapter: question.chapter)
            if citation.spans.isEmpty {
                fallback += 1
                #expect(citation.firstRoute.reference == ChapterRef(bookID: question.bookID, chapter: question.chapter))
                #expect(citation.firstRoute.verse == nil)
                let evidence = QuestionVerseEvidence.chapterFallback(citation)
                let book = try #require(BibleCatalog.book(id: question.bookID))
                #expect(evidence.heading == "Not quite. It's in \(book.name) \(question.chapter).")
                #expect(evidence.text.isEmpty)
            } else {
                parsed += 1
                for span in citation.spans {
                    for chapter in span.firstChapter...span.lastChapter {
                        let numbers = try #require(versesByChapter[ChapterRef(bookID: span.bookID, chapter: chapter)])
                        let lower = chapter == span.firstChapter ? span.firstVerse : 1
                        let upper = chapter == span.lastChapter ? span.lastVerse : numbers.max() ?? 0
                        #expect(lower <= upper, "\(question.reference): \(question.prompt)")
                        if lower <= upper {
                            #expect(Set(lower...upper).isSubset(of: numbers), "\(span.bookID) \(chapter):\(lower)-\(upper) · \(question.prompt)")
                        }
                    }
                }
            }
        }
        #expect(parsed == 8_994)
        #expect(fallback == 518)
    }
}
