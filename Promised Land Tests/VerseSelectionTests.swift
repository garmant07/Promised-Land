import Foundation
import SwiftData
import Testing
import UIKit
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct VerseSelectionTests {
    let genesis = BibleCatalog.books[0]
    let verses = [
        Verse(number: 1, text: "In the beginning God created the heavens and the earth."),
        Verse(number: 2, text: "And the earth was waste and void."),
        Verse(number: 3, text: "And God said, Let there be light: and there was light."),
        Verse(number: 4, text: "And God saw the light, that it was good."),
        Verse(number: 5, text: "And God called the light Day."),
        Verse(number: 6, text: "And God said, Let there be a firmament."),
        Verse(number: 7, text: "And God made the firmament."),
        Verse(number: 8, text: "And God called the firmament Heaven."),
    ]

    func chapter() -> ChapterText {
        ChapterText(bookID: "genesis", chapter: 1, translation: "ASV", verses: verses, copyright: "Test", fetched: .now)
    }

    func selection(_ numbers: [Int]) -> VerseSelection {
        var selection = VerseSelection()
        for number in numbers { selection.toggle(number) }
        return selection
    }

    func container() throws -> ModelContainer {
        try ModelContainer(for: Schema(AppSchema.models), configurations:
            ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
    }

    // MARK: Selection and reference

    @Test("Toggle keeps verses in order and deselects")
    func toggleKeepsOrder() {
        var selection = selection([5, 3, 8])
        #expect(selection.verses == [3, 5, 8])
        #expect(selection.toggle(5) == false)
        #expect(selection.verses == [3, 8])
        selection.clear()
        #expect(selection.isEmpty)
    }

    @Test("Reference: one verse, a range, gaps and a mix")
    func references() {
        func reference(_ numbers: [Int]) -> String { selection(numbers).reference(bookID: "genesis", bookName: "Genesis", chapter: 1) }
        #expect(reference([3]) == "Genesis 1:3")
        #expect(reference([3, 4, 5]) == "Genesis 1:3–5")
        #expect(reference([3, 5]) == "Genesis 1:3, 5")
        #expect(reference([8, 3, 4, 5]) == "Genesis 1:3–5, 8")
        #expect(selection([3, 4, 5, 8]).runs == [3...5, 8...8])
        #expect(selection([23]).reference(bookID: "psalms", bookName: "Psalms", chapter: 23) == "Psalm 23:23")
    }

    // MARK: Copy

    @Test("Copy: one verse keeps today's format")
    func copyOne() throws {
        let target = try #require(selection([3]).target(book: genesis, text: chapter()))
        #expect(target.copyText == "And God said, Let there be light: and there was light. — Genesis 1:3 ASV")
        #expect(target.copyText == VerseQuote.copyText(verseText: verses[2].text, reference: "Genesis 1:3", translation: "ASV"))
    }

    @Test("Copy: a range joins neighbours with a space")
    func copyRange() throws {
        let target = try #require(selection([4, 3, 5]).target(book: genesis, text: chapter()))
        #expect(target.copyText == "\(verses[2].text) \(verses[3].text) \(verses[4].text) — Genesis 1:3–5 ASV")
    }

    @Test("Copy: gaps are marked with an ellipsis")
    func copyGaps() throws {
        let target = try #require(selection([3, 4, 8]).target(book: genesis, text: chapter()))
        #expect(target.copyText == "\(verses[2].text) \(verses[3].text) … \(verses[7].text) — Genesis 1:3–4, 8 ASV")
        #expect(target.verse == 3 && target.lastVerse == 8)
    }

    @Test("An empty selection has nothing to act on")
    func emptyTarget() {
        #expect(VerseSelection().target(book: genesis, text: chapter()) == nil)
    }

    @Test("Hold Copy and bar Copy include poetry, continued paragraphs and middle prose verses")
    func wholeVerseHoldCopy() throws {
        let cases: [([PassageBlock], Int, String)] = [
            ([PassageBlock(kind: "q1", runs: [.marker(1), .words("O Lord, don’t rebuke me in your anger")]),
              PassageBlock(kind: "q2", runs: [.words("or discipline me in your rage.")])], 1,
             "O Lord, don’t rebuke me in your anger or discipline me in your rage."),
            ([PassageBlock(kind: "p", runs: [.marker(1), .words("First part.")]),
              PassageBlock(kind: "p", runs: [.words("Second part.")])], 1, "First part. Second part."),
            ([PassageBlock(kind: "p", runs: [.marker(1), .words("Before. "), .marker(2), .words("Middle verse. "),
                                            .marker(3), .words("After.")])], 2, "Middle verse.")
        ]
        for (blocks, verse, expected) in cases {
            let text = ChapterText(bookID: genesis.id, chapter: 1, translation: "NLT",
                                   verses: OnlinePassage.verses(blocks), layout: blocks, copyright: "Test", fetched: .now)
            let hold = try #require(VerseSelection().holdTarget(verse: verse, book: genesis, text: text))
            let bar = try #require(selection([verse]).target(book: genesis, text: text))
            #expect(hold.target.copyText == bar.copyText)
            #expect(hold.target.text == expected)
            #expect(hold.target.copyText == "\(expected) — Genesis 1:\(verse) NLT")
            let style = PassageStyle(theme: .cream, size: 19, fontChoice: .serif, showNumbers: true, showItalics: true)
            for row in PassageLayout.rows(for: blocks) where row.shownVerses.contains(verse) {
                let point = try #require(ReaderVerseLocation.debugTapPoints(row: row, style: style, dropCap: false, width: 340)
                    .first { $0.verse == verse }?.point)
                let hit = try #require(ReaderVerseLocation.hit(row: row, style: style, dropCap: false, width: 340, point: point))
                let rowHold = try #require(VerseSelection().holdTarget(verse: hit.verse, book: genesis, text: text))
                #expect(rowHold.target.copyText == bar.copyText)
            }
            let preview = VerseHoldPreview.text(target: hold.target, chapter: text)
            #expect(preview.split(whereSeparator: \.isWhitespace).joined(separator: " ") == expected)
            if blocks.count > 1 { #expect(preview.contains("\n")) }
        }
    }

    @Test("ASV, KJV and BSB hold and bar targets agree across Psalm 6 and Proverbs 3")
    func bundledWholeVerses() async throws {
        for translation in [BibleTranslation.asv, .kjv, .bsb] {
            for (bookID, chapter) in [("psalms", 6), ("proverbs", 3)] {
                let book = try #require(BibleCatalog.book(id: bookID))
                let text = try await LocalBibleService.shared.chapter(bookID: bookID, chapter: chapter, translation: translation)
                for verse in text.verses {
                    let hold = try #require(VerseSelection().holdTarget(verse: verse.number, book: book, text: text))
                    let bar = try #require(selection([verse.number]).target(book: book, text: text))
                    #expect(hold.target.copyText == bar.copyText)
                    #expect(VerseHoldPreview.text(target: hold.target, chapter: text).split(whereSeparator: \.isWhitespace).joined(separator: " ") == VerseQuote.clean(verse.text))
                }
            }
        }
    }

    @Test("The UI test marker for Genesis 1:3 lands on verse 3 when its first words wrap")
    func wrappedVerseMarkerHitsItsVerse() async throws {
        let text = try await LocalBibleService.shared.chapter(bookID: "genesis", chapter: 1, translation: .asv)
        let blocks = PassageLayout.blocks(for: text, layout: .paragraphs, showHeadings: true)
        let row = try #require(PassageLayout.rows(for: blocks).first { $0.shownVerses.contains(3) })
        let dropCap = row.id == PassageLayout.dropCapIndex(in: blocks)
        // The reader's defaults on an iPhone 17e: a 390 pt window less 28 pt margins each side.
        let style = PassageStyle(theme: .cream, size: 19, fontChoice: .serif, showNumbers: true, showItalics: true)
        let width: CGFloat = 334

        // Lay the paragraph out as the reader does, and check that verse 3's first 5 characters cover two lines.
        var pieces = PassagePiece.pieces(for: row.block.runs, showNumbers: style.showNumbers, showItalics: style.showItalics,
                                         hiding: dropCap ? row.block.firstVerse : nil, startingVerse: row.inheritedVerse)
        var letter: String?
        if dropCap, let drop = PassagePiece.removingDropLetter(from: pieces) {
            letter = drop.letter
            pieces = drop.rest
        }
        let first = try #require(pieces.firstIndex { piece in
            guard piece.verse == 3, case .text = piece.kind else { return false }
            return true
        })
        let start = pieces.prefix(first).reduce(0) { $0 + $1.string.utf16.count }
        let view = DropCapTextView(frame: .zero)
        view.configure(letter: letter, text: PassageText.attributed(pieces, style: style, highlightedVerse: nil),
                       letterColor: .clear, bodyFont: style.bodyFont)
        let lines = view.lineRects(characters: NSRange(location: start, length: min(5, pieces[first].string.utf16.count)), width: width)
        try #require(lines.count == 2, "Verse 3's first 5 characters should wrap at \(width) pt")

        let marker = try #require(ReaderVerseLocation.debugTapPoints(row: row, style: style, dropCap: dropCap, width: width)
            .first { $0.verse == 3 }?.point)
        for dy: CGFloat in [0, -4, 4] {
            let point = CGPoint(x: marker.x, y: marker.y + dy)
            let hit = ReaderVerseLocation.hit(row: row, style: style, dropCap: dropCap, width: width, point: point)
            #expect(hit?.verse == 3, "Marker \(marker) moved by \(dy) pt")
        }
    }

    // MARK: Note

    @Test("A note from one verse stores its quote separately")
    func noteOneVerse() throws {
        let store = try container()
        let context = store.mainContext
        defer { withExtendedLifetime(store) {} }
        let target = try #require(selection([3]).target(book: genesis, text: chapter()))
        let entry = try VerseNote.save(in: context, target: target, bookID: "genesis", chapter: 1,
                                       note: "Light first.", notebook: nil)
        #expect(entry.verseStart == 3 && entry.verseEnd == 3)
        #expect(entry.text == "Light first.")
        #expect(entry.quote == target.copyText)
        #expect(entry.verseRuns == "3")
        #expect(entry.bookID == "genesis" && entry.chapter == 1)
    }

    @Test("A note from several verses quotes them all on one page")
    func noteSeveralVerses() throws {
        let store = try container()
        let context = store.mainContext
        defer { withExtendedLifetime(store) {} }
        let target = try #require(selection([3, 5, 4, 8]).target(book: genesis, text: chapter()))
        let entry = try VerseNote.save(in: context, target: target, bookID: "genesis", chapter: 1,
                                       note: "Days one and two.", notebook: nil)
        #expect(entry.text == "Days one and two.")
        #expect(entry.quote == target.copyText)
        #expect(entry.quote == "\(verses[2].text) \(verses[3].text) \(verses[4].text) … \(verses[7].text) — Genesis 1:3–5, 8 ASV")
        #expect(entry.verseRuns == "3-5,8")
        #expect(entry.verseStart == 3 && entry.verseEnd == 8)
        #expect(try context.fetchCount(FetchDescriptor<JournalEntry>()) == 1)
    }

    @Test("Cancelling a note saves nothing")
    func noteCancelled() throws {
        let store = try container()
        let context = store.mainContext
        defer { withExtendedLifetime(store) {} }
        // Cancel never calls save; an empty note is refused too.
        let target = try #require(selection([3, 4]).target(book: genesis, text: chapter()))
        #expect(throws: (any Error).self) {
            try VerseNote.save(in: context, target: target, bookID: "genesis", chapter: 1, note: "   ", notebook: nil)
        }
        #expect(try context.fetchCount(FetchDescriptor<JournalEntry>()) == 0)
    }

    // MARK: Colour

    @Test("A colour goes on every verse of a mixed selection, then comes off when all have it")
    func colourMixedThenRemoved() throws {
        let store = try container()
        let context = store.mainContext
        defer { withExtendedLifetime(store) {} }
        let wheat = HighlightPalette.presets[0].base, sage = HighlightPalette.presets[1].base
        // Verse 3 already has Wheat; verse 5 has Sage; verse 4 has nothing.
        try HighlightStore.toggle(in: context, bookID: "genesis", chapter: 1, verse: 3, colorHex: wheat,
                                  translation: "ASV", everyTranslation: true)
        try HighlightStore.toggle(in: context, bookID: "genesis", chapter: 1, verse: 5, colorHex: sage,
                                  translation: "ASV", everyTranslation: true)
        var showing = try HighlightStore.apply(in: context, bookID: "genesis", chapter: 1, verses: [3, 4, 5],
                                               colorHex: wheat, translation: "ASV", everyTranslation: true)
        #expect(showing == [3: wheat, 4: wheat, 5: wheat])

        showing = try HighlightStore.apply(in: context, bookID: "genesis", chapter: 1, verses: [3, 4, 5],
                                           colorHex: wheat, translation: "ASV", everyTranslation: true)
        #expect(showing.isEmpty)
    }

    @Test("Removing a colour leaves verses outside the selection alone")
    func colourRemovalIsScoped() throws {
        let store = try container()
        let context = store.mainContext
        defer { withExtendedLifetime(store) {} }
        let wheat = HighlightPalette.presets[0].base
        _ = try HighlightStore.apply(in: context, bookID: "genesis", chapter: 1, verses: [3, 4, 8], colorHex: wheat,
                                     translation: "ASV", everyTranslation: true)
        let showing = try HighlightStore.apply(in: context, bookID: "genesis", chapter: 1, verses: [3, 4], colorHex: wheat,
                                               translation: "ASV", everyTranslation: true)
        #expect(showing == [8: wheat])
    }
}
