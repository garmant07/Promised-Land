import Foundation
import Testing
@testable import Promised_Land

@Suite("Stage 28 reader")
struct Stage28Tests {
    @Test("All book overviews decode and have complete content")
    func overviewsDecode() {
        let books = BookOverviewStore.document.books
        #expect(books.count == 66)
        #expect(Set(books.map(\.id)).count == 66)
        for overview in books {
            #expect(overview.cards.count == 4)
            #expect(overview.cards.allSatisfy { !$0.isEmpty })
            #expect(overview.parts.count >= 2)
            #expect(overview.verse.chapterAndVerse != nil)
        }
    }

    @Test("Every overview verse exists in every built-in translation")
    func overviewVersesLoadOffline() async throws {
        let service = LocalBibleService()
        for overview in BookOverviewStore.document.books {
            let location = try #require(overview.verse.chapterAndVerse)
            for translation in [BibleTranslation.asv, .kjv, .bsb] {
                let chapter = try await service.chapter(
                    bookID: overview.id,
                    chapter: location.chapter,
                    translation: translation
                )
                #expect(chapter.translation == translation.abbreviation)
                #expect(chapter.origin == .bundled)
                #expect(chapter.verses.contains { $0.number == location.verse },
                        Comment(rawValue: "\(overview.id) \(overview.verse.ref) missing in \(translation.abbreviation)"))
            }
        }
    }

    @Test("Continue chapter follows the last read chapter and preserves gaps")
    func continueChapter() {
        #expect(BookContinueRule.chapter(chapterCount: 5, readChapters: []) == 1)
        #expect(BookContinueRule.chapter(chapterCount: 5, readChapters: [1, 2]) == 3)
        #expect(BookContinueRule.chapter(chapterCount: 5, readChapters: [1, 3]) == 4)
        #expect(BookContinueRule.chapter(chapterCount: 5, readChapters: [1, 5]) == 2)
        #expect(BookContinueRule.chapter(chapterCount: 5, readChapters: [1, 2, 3, 4, 5]) == 5)
    }

    @Test("Library filters select the expected books")
    func libraryFilters() {
        let genesis = BibleCatalog.books[0]
        let exodus = BibleCatalog.books[1]
        let progress: [String: Set<Int>] = [
            genesis.id: [1, 2],
            exodus.id: Set(exodus.chapterNumbers)
        ]

        let all = BibleCatalog.books.filter {
            LibraryBookFilter.all.includes(book: $0, readChapters: progress[$0.id] ?? [])
        }
        let inProgress = BibleCatalog.books.filter {
            LibraryBookFilter.inProgress.includes(book: $0, readChapters: progress[$0.id] ?? [])
        }
        let readAgain = BibleCatalog.books.filter {
            LibraryBookFilter.readAgain.includes(book: $0, readChapters: progress[$0.id] ?? [])
        }

        #expect(all.count == 66)
        #expect(inProgress.map(\.id) == [genesis.id])
        #expect(readAgain.map(\.id) == [exodus.id])
    }

    @Test("Library growth selects its stage and remaining points")
    func libraryGrowthCardValues() {
        let room = LibraryGrowth(volumes: 15, notes: 2)
        #expect(room.stage == .room)
        #expect(room.pointsToNext == 31)

        let grand = LibraryGrowth(volumes: 900, notes: 0)
        #expect(grand.stage == .grand)
        #expect(grand.pointsToNext == nil)
    }

    @Test("Welcome back appears only for a part-way chapter")
    func welcomeBackRule() {
        #expect(ReaderResumeRule.welcomeVerse(savedVerse: nil, lastVerse: 31, openedAtVerse: nil) == nil)
        #expect(ReaderResumeRule.welcomeVerse(savedVerse: 1, lastVerse: 31, openedAtVerse: nil) == nil)
        #expect(ReaderResumeRule.welcomeVerse(savedVerse: 14, lastVerse: 31, openedAtVerse: nil) == 14)
        #expect(ReaderResumeRule.welcomeVerse(savedVerse: 31, lastVerse: 31, openedAtVerse: nil) == nil)
        #expect(ReaderResumeRule.welcomeVerse(savedVerse: 14, lastVerse: 31, openedAtVerse: 16) == nil)
    }

    @Test("Library and book page contrast passes in every theme")
    func contrast() {
        for theme in ReaderTheme.allCases {
            #expect(ReaderContrast.ratio(theme.textHex, theme.pageHex) >= 4.5)
            #expect(ReaderContrast.ratio(theme.displaySecondaryHex, theme.pageHex) >= 4.5)

            let page = switch theme {
            case .cream: "5A3524"
            case .clay: "6E3F31"
            case .night: "2A1D15"
            }
            let text = theme == .night ? "F1E3CC" : "FBEFE2"
            let secondary = theme == .night ? "D6C3AA" : "F1DCC6"
            #expect(ReaderContrast.ratio(text, page) >= 4.5)
            #expect(ReaderContrast.ratio(secondary, page) >= 4.5)
        }
    }
}
