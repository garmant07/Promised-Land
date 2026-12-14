import Foundation
import Testing
import SwiftUI
import UIKit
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

    @Test("Library spine ink meets AA on unread and read colours in every theme",
          arguments: ReaderTheme.allCases)
    @MainActor
    func spineContrast(theme: ReaderTheme) {
        var environment = EnvironmentValues()
        environment.colorScheme = theme == .night ? .dark : .light
        func components(_ color: Color) -> (Double, Double) {
            let resolved = color.resolve(in: environment)
            let uiColor = UIColor(color)
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            #expect(uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
            func linear(_ value: CGFloat) -> Double {
                let value = Double(value)
                return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
            }
            return (0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue),
                    Double(resolved.opacity))
        }
        let ink = components(BookSpine.nameInk).0
        for section in BookSection.all {
            for background in [BookSpine.unreadColor(for: section.color), section.color] {
                let (luminance, opacity) = components(background)
                #expect(opacity == 1)
                #expect((max(ink, luminance) + 0.05) / (min(ink, luminance) + 0.05) >= 4.5,
                        "\(theme.rawValue): \(section.name)")
            }
        }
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

    @Test("The theme button cycles Cream, Clay, Night, Cream and sets the status bar scheme")
    func themeCycle() {
        #expect(ReaderTheme.cream.next == .clay)
        #expect(ReaderTheme.clay.next == .night)
        #expect(ReaderTheme.night.next == .cream)
        #expect(ReaderTheme.cream.themeButtonLabel == "Theme: Cream. Switch to Clay")
        #expect(ReaderTheme.cream.colorScheme == .light)
        #expect(ReaderTheme.clay.colorScheme == .dark)
        #expect(ReaderTheme.night.colorScheme == .dark)
    }
}


@MainActor
struct ReaderScrollPersistenceTests {
    @Test("Scrolling stays local until idle, background, disappearance, chapter change or finish",
          arguments: [ReaderPositionSaver.Boundary.idle, .background, .disappear, .chapterChange, .finish])
    func savesLatestPosition(boundary: ReaderPositionSaver.Boundary) throws {
        let name = "ReaderScrollPersistenceTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let saver = ReaderPositionSaver()
        ReaderResumeStore.save(verse: 4, bookID: "john", chapter: 3, defaults: defaults)
        saver.update(verse: 8, bookID: "john", chapter: 3, jumping: false)
        saver.update(verse: 16, bookID: "john", chapter: 3, jumping: false)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 3, defaults: defaults) == 4)
        saver.save(on: boundary, defaults: defaults)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 3, defaults: defaults) == 16)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 4, defaults: defaults) == nil)
        // A new chapter never overwrites the previous chapter's anchor.
        saver.update(verse: 7, bookID: "john", chapter: 4, jumping: false)
        saver.save(on: .idle, defaults: defaults)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 3, defaults: defaults) == 16)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 4, defaults: defaults) == 7)
    }

    @Test("Jumps and verse one preserve the existing resume rule")
    func preservesResume() throws {
        let name = "ReaderScrollPersistenceTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        ReaderResumeStore.save(verse: 9, bookID: "john", chapter: 3, defaults: defaults)
        let saver = ReaderPositionSaver()
        saver.update(verse: 16, bookID: "john", chapter: 3, jumping: true)
        saver.update(verse: 1, bookID: "john", chapter: 3, jumping: false)
        saver.save(on: .background, defaults: defaults)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 3, defaults: defaults) == 9)
    }

    @Test("Cached word suffixes match the old calculation for every verse and refresh with text")
    func wordSuffixes() {
        let cache = ReaderChapterCache()
        for chapter in [3, 119] {
            let verses = (1...chapter).map { Verse(number: $0, text: "word \(String(repeating: "more ", count: $0 % 4))") }
            let text = ChapterText(bookID: "fixture", chapter: chapter, translation: "ASV", verses: verses,
                                   copyright: "", fetched: .now)
            for layout in ReaderTextLayout.allCases {
                for headings in [true, false] {
                    cache.prepare(text: text, layout: layout, showHeadings: headings)
                    let expectedBlocks = PassageLayout.blocks(for: text, layout: layout, showHeadings: headings)
                    #expect(cache.blocks == expectedBlocks)
                    #expect(cache.rows.map(\.id) == PassageLayout.rows(for: expectedBlocks).map(\.id))
                    for verse in 1...chapter {
                        #expect(cache.wordsLeft(at: verse) == ReadingGate.words(verses.filter { $0.number >= verse }))
                    }
                    #expect(cache.wordsLeft(at: chapter + 1) == 0)
                }
            }
        }
    }
}

@MainActor
struct ReaderPositionMigrationTests {
    @Test("Position migration copies only resume keys once and preserves newer suite positions")
    func migration() throws {
        let legacyName = "ReaderPositionLegacy.\(UUID().uuidString)"
        let positionName = "ReaderPositionSuite.\(UUID().uuidString)"
        let legacy = try #require(UserDefaults(suiteName: legacyName))
        let positions = try #require(UserDefaults(suiteName: positionName))
        defer {
            legacy.removePersistentDomain(forName: legacyName)
            positions.removePersistentDomain(forName: positionName)
        }
        legacy.set(6, forKey: "reader.resume.john.3")
        legacy.set(14, forKey: "reader.resume.genesis.1")
        legacy.set("Night", forKey: "reader.theme")
        positions.set(16, forKey: "reader.resume.john.3")
        let original = legacy.dictionaryRepresentation()
        ReaderResumeStore.migrate(from: legacy, to: positions)
        #expect(ReaderResumeStore.verse(bookID: "john", chapter: 3, defaults: positions) == 16)
        #expect(ReaderResumeStore.verse(bookID: "genesis", chapter: 1, defaults: positions) == 14)
        #expect(positions.object(forKey: "reader.theme") == nil)
        #expect(NSDictionary(dictionary: original).isEqual(to: legacy.dictionaryRepresentation()))
        ReaderResumeStore.clear(bookID: "genesis", chapter: 1, defaults: positions)
        ReaderResumeStore.migrate(from: legacy, to: positions)
        #expect(ReaderResumeStore.verse(bookID: "genesis", chapter: 1, defaults: positions) == nil)
        ReaderResumeStore.save(verse: 9, bookID: "john", chapter: 3, defaults: positions)
        #expect(legacy.integer(forKey: "reader.resume.john.3") == 6)
    }
}
