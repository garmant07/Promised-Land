import Testing
import SwiftUI
import UIKit
@testable import Promised_Land

@MainActor
struct ReaderThemeTests {
    @Test("Reader theme text and controls meet contrast requirements")
    func contrast() {
        for theme in ReaderTheme.allCases {
            for background in [theme.pageHex, theme.cardHex, theme.chipHex] {
                #expect(ReaderContrast.ratio(theme.textHex, background) >= 4.5)
            }
            #expect(ReaderContrast.ratio(theme.displaySecondaryHex, theme.pageHex) >= 4.5)
            #expect(ReaderContrast.ratio(theme.displayAccentHex, theme.pageHex) >= 4.5)
            #expect(ReaderContrast.ratio(theme.displayFadedHex, theme.pageHex) >= 3.0)
        }
    }

    /// Every text-on-fill pair the reader's sheets draw, by screen, so a new token can't slip through.
    static func sheetPairs(_ theme: ReaderTheme) -> [(screen: String, label: String, ink: String, fill: String)] {
        [
            ("Reader", "top bar on chip", theme.textHex, theme.chipHex),
            ("Reader", "chapter pill chevron", theme.onTextHex, theme.textHex),
            ("Reader", "progress pill", theme.textHex, theme.cardHex),
            ("Reader", "progress detail", theme.displaySecondaryHex, theme.cardHex),
            ("Reader", "verse numbers", theme.displayAccentHex, theme.pageHex),
            ("Aa panel", "panel text", theme.textHex, theme.cardHex),
            ("Aa panel", "A− / A+", theme.textHex, theme.chipHex),
            ("Aa panel", "Cream button", ReaderTheme.cream.textHex, ReaderTheme.cream.pageHex),
            ("Aa panel", "Clay button", ReaderTheme.clay.textHex, ReaderTheme.clay.pageHex),
            ("Aa panel", "Night button", ReaderTheme.night.textHex, ReaderTheme.night.pageHex),
            ("Aa panel", "Serif/Sans selected", theme.cardHex, theme.textHex),
            ("Aa panel", "Serif/Sans unselected", theme.textHex, theme.chipHex),
            ("Text layout", "title on page", theme.textHex, theme.pageHex),
            ("Text layout", "Done", theme.onTextHex, theme.textHex),
            ("Text layout", "preview text", theme.textHex, theme.cardHex),
            ("Text layout", "preview verse numbers", theme.displayAccentHex, theme.cardHex),
            ("Text layout", "row label", theme.textHex, theme.cardHex),
            ("Text layout", "row detail", theme.displaySecondaryHex, theme.cardHex),
            ("Chapter sheet", "book name on sheet", theme.textHex, theme.cardHex),
            ("Chapter sheet", "progress line", theme.displaySecondaryHex, theme.cardHex),
            ("Chapter sheet", "Go to field", theme.textHex, theme.fieldHex),
            ("Chapter sheet", "Go to placeholder", theme.displaySecondaryHex, theme.fieldHex),
            ("Chapter sheet", "All books", theme.onTextHex, theme.textHex),
            ("Chapter sheet", "unread tile", ReaderTheme.tileInkHex, ReaderTheme.tileUnreadHex),
            ("Chapter sheet", "read tile", ReaderTheme.tileInkHex, ReaderTheme.tileReadHex),
            ("Go to", "title and books", theme.textHex, theme.pageHex),
            ("Go to", "section and counts", theme.displaySecondaryHex, theme.pageHex),
            ("Go to", "search field", theme.textHex, theme.cardHex),
            ("Go to", "search placeholder", theme.displaySecondaryHex, theme.cardHex),
            ("Go to", "testament / translation chip", theme.textHex, theme.chipHex),
            ("Go to", "expanded book detail", theme.displaySecondaryHex, theme.cardHex),
            ("Offline", "Try again", theme.onTextHex, theme.textHex)
        ]
    }

    @Test("Every reader sheet colour pair meets WCAG AA (4.5:1)", arguments: ReaderTheme.allCases)
    func sheetContrast(theme: ReaderTheme) {
        for pair in Self.sheetPairs(theme) {
            let ratio = ReaderContrast.ratio(pair.ink, pair.fill)
            #expect(ratio >= 4.5, "\(theme.title) · \(pair.screen) · \(pair.label): \(String(format: "%.2f", ratio)):1")
        }
    }

    @Test("Go to text stays readable on every sheet surface", arguments: ReaderTheme.allCases)
    func goToContrast(theme: ReaderTheme) {
        for background in [theme.pageHex, theme.cardHex, theme.chipHex] {
            #expect(ReaderContrast.ratio(theme.textHex, background) >= 4.5)
            #expect(ReaderContrast.ratio(theme.displaySecondaryHex, background) >= 4.5)
        }
        #expect(ReaderContrast.ratio(theme.onTextHex, theme.textHex) >= 4.5)
    }

    @Test("The drop capital is accent coloured and passes the large-text threshold", arguments: ReaderTheme.allCases)
    func dropCapContrast(theme: ReaderTheme) {
        #expect(ReaderContrast.ratio(theme.accentHex, theme.pageHex) >= 3.0)
    }

    @Test("Clay uses its accent for small verse numbers at AA contrast")
    func clayAccent() {
        #expect(ReaderTheme.clay.accentHex == "FFDDC9")
        #expect(ReaderTheme.clay.displayAccentHex == ReaderTheme.clay.accentHex)
        #expect(ReaderContrast.ratio(ReaderTheme.clay.accentHex, ReaderTheme.clay.pageHex) >= 4.5)
    }

    @Test("Status bar text is dark on Cream and light on Clay and Night")
    func statusBar() {
        #expect(ReaderTheme.cream.colorScheme == .light)
        #expect(ReaderTheme.clay.colorScheme == .dark)
        #expect(ReaderTheme.night.colorScheme == .dark)
    }

    @Test("The reading end fires once and only after the last block is visible")
    func reachedEndOnce() {
        let tracker = ReaderEndTracker()
        var calls = 0
        #expect(calls == 0)
        tracker.lastBlockBecameVisible { calls += 1 }
        tracker.lastBlockBecameVisible { calls += 1 }
        #expect(calls == 1)
    }

    @Test("Showing and hiding reader controls keeps identical content insets")
    func stableControlInsets() {
        #expect(ReaderScrollLayout.contentInsets(controlsVisible: true)
            == ReaderScrollLayout.contentInsets(controlsVisible: false))
    }

    @Test("The verse counter shows the final verse while the finish area is visible")
    func finalVerseCounter() {
        let rows = [
            PassageRow(id: 0, block: PassageBlock(kind: "p", runs: [PassageRun(verse: 14, text: nil, italic: nil, wordsOfJesus: nil)])),
            PassageRow(id: 1, block: PassageBlock(kind: "p", runs: [PassageRun(verse: 16, text: nil, italic: nil, wordsOfJesus: nil)]))
        ]
        #expect(ReaderVerseCounter.verse(visibleRows: [0, 1], rows: rows, lastVerse: 22, endAreaVisible: true) == 22)
    }
}

@MainActor
struct BibleReferenceParserTests {
    @Test("Common references navigate directly", arguments: [
        ("John 3", "john", 3, nil), ("jn 3:16", "john", 3, 16), ("ps 23", "psalms", 23, nil),
        ("1 cor 13", "1corinthians", 13, nil), ("Song 2", "songofsongs", 2, nil),
        ("1cor 13:4", "1corinthians", 13, 4), ("Gen. 1", "genesis", 1, nil), ("Psalm 119:105", "psalms", 119, 105),
        ("Song of Solomon 2", "songofsongs", 2, nil), ("deut 6", "deuteronomy", 6, nil), ("phil 4", "philippians", 4, nil),
        ("philem 1", "philemon", 1, nil), ("jude 1", "jude", 1, nil), ("judg 6", "judges", 6, nil),
        ("1 jn 4:8", "1john", 4, 8), ("rev 21", "revelation", 21, nil), ("  John   3 : 16 ", "john", 3, 16)
    ])
    func references(input: String, bookID: String, chapter: Int, verse: Int?) throws {
        let route = try #require(BibleReferenceParser.parse(input))
        #expect(route.reference.bookID == bookID)
        #expect(route.reference.chapter == chapter)
        #expect(route.verse == verse)
    }

    @Test("Words, unknown books and chapters past the end are not references", arguments: [
        "love", "grace and peace", "jo 3", "John", "Obadiah 2", "Psalm 151", "xyz 3"
    ])
    func notReferences(input: String) {
        #expect(BibleReferenceParser.parse(input) == nil)
    }

    @Test("Every abbreviation points at a real book and none is shared")
    func abbreviationTable() {
        var seen: [String: String] = [:]
        for (id, names) in BibleReferenceParser.abbreviations {
            #expect(BibleCatalog.book(id: id) != nil, "\(id)")
            for name in names {
                #expect(seen[name] == nil, "\(name) maps to both \(seen[name] ?? "") and \(id)")
                seen[name] = id
            }
        }
        #expect(BibleReferenceParser.abbreviations.count == BibleCatalog.books.count)
    }
}

@MainActor
struct PassageSpacingTests {
    private func joined(_ runs: [PassageRun], hiding: Int? = nil) -> String {
        PassagePiece.pieces(for: runs, showNumbers: true, showItalics: true, hiding: hiding).map(\.string).joined()
    }
    private func v(_ n: Int) -> PassageRun { PassageRun(verse: n, text: nil, italic: nil, wordsOfJesus: nil) }
    private func t(_ s: String) -> PassageRun { PassageRun(verse: nil, text: s, italic: nil, wordsOfJesus: nil) }
    private func i(_ s: String) -> PassageRun { PassageRun(verse: nil, text: nil, italic: s, wordsOfJesus: nil) }

    @Test("A space before each verse number, none after, never double")
    func verseNumbers() {
        #expect(joined([v(2), t("unto the churches of Galatia: "), v(3), t("  Grace to you")]) == "2unto the churches of Galatia: 3Grace to you")
        #expect(joined([t("the earth."), v(2), t("And the earth")]) == "the earth. 2And the earth")
    }

    @Test("Supplied words join with single spaces, and no space before punctuation")
    func italics() {
        #expect(joined([t("to whom"), i("be"), t("the glory")]) == "to whom be the glory")
        #expect(joined([t("which is not another"), i("gospel"), t(": only")]) == "which is not another gospel: only")
    }

    @Test("The drop capital hides verse 1 and the word continues straight after the letter")
    func dropLetter() throws {
        let pieces = PassagePiece.pieces(for: [v(1), t("Paul, an apostle"), v(2), t("and all")], showNumbers: true, showItalics: true, hiding: 1)
        let drop = try #require(PassagePiece.removingDropLetter(from: pieces))
        #expect(drop.letter == "P")
        #expect(drop.rest.map(\.string).joined() == "aul, an apostle 2and all")
    }

    @Test("Only a chapter-opening prose block gets the drop capital")
    func dropCapIndex() {
        let prose = PassageBlock(kind: "p", runs: [v(1), t("In the beginning")])
        let title = PassageBlock(kind: "qs", runs: [t("Selah")])
        let poetry = PassageBlock(kind: "q1", runs: [v(1), t("Blessed is the man")])
        #expect(PassageLayout.dropCapIndex(in: [title, prose]) == 1)
        #expect(PassageLayout.dropCapIndex(in: [poetry, prose]) == nil)
    }

    @Test("Poetry lines sit close; only stanza breaks and new verses add space")
    func poetryGaps() {
        let blocks = [PassageBlock(kind: "q1", runs: [v(1), t("A")]), PassageBlock(kind: "q1", runs: [t("B")]),
                      PassageBlock(kind: "q1", runs: [v(2), t("C")]), PassageBlock(kind: "b", runs: []),
                      PassageBlock(kind: "q1", runs: [v(3), t("D")])]
        #expect(PassageLayout.topPadding(blocks, index: 1) == 0)
        #expect(PassageLayout.topPadding(blocks, index: 2) == 10)
        #expect(PassageLayout.topPadding(blocks, index: 4) == 0) // the `b` block itself is the stanza gap
    }

    @Test("Body line height is 1.7 × the font size, not 1.7× added on top", arguments: [15.0, 19.0, 24.0])
    func lineHeight(size: Double) {
        let style = PassageStyle(theme: .cream, size: size, fontChoice: .serif, showNumbers: true, showItalics: true)
        #expect(abs(style.bodyFont.lineHeight + style.lineSpacing - size * 1.7) < 0.5)
    }

    @Test("A verse inside a paragraph is found for Go to")
    func verseBlock() {
        let blocks = [PassageBlock(kind: "p", runs: [v(1), t("a"), v(2), t("b")]), PassageBlock(kind: "p", runs: [v(3), t("c"), v(4), t("d")])]
        #expect(PassageLayout.blockIndex(containing: 4, in: blocks) == 1)
        #expect(PassageLayout.blockIndex(containing: 2, in: blocks) == 0)
    }
}

@MainActor
struct ReaderPassageTests {
    private let service = LocalBibleService()

    @Test("Psalm 23 keeps one poetry line per q block and its indentation levels")
    func psalm23() async throws {
        let text = try await service.chapter(bookID: "psalms", chapter: 23, translation: .asv)
        let poetry = try #require(text.layout).filter { ["q1", "q2", "q3"].contains($0.kind) }
        #expect(!poetry.isEmpty)
        #expect(poetry.allSatisfy { !$0.runs.compactMap(\.displayedText).joined().isEmpty })
        #expect(Set(poetry.map(\.kind)).isSubset(of: ["q1", "q2", "q3"]))
    }

    @Test("Psalm titles, Selah, acrostic letters and book dividers survive to display")
    func psalmStructure() async throws {
        let psalm3 = try await service.chapter(bookID: "psalms", chapter: 3, translation: .asv)
        #expect(psalm3.title?.isEmpty == false)
        #expect((psalm3.layout?.filter { $0.kind == "qs" }.count ?? 0) >= 2)

        let psalm119 = try await service.chapter(bookID: "psalms", chapter: 119, translation: .asv)
        #expect(psalm119.layout?.filter { $0.kind == "qc" }.count == 22)

        let psalm1 = try await service.chapter(bookID: "psalms", chapter: 1, translation: .asv)
        #expect(psalm1.layout?.first { $0.kind == "ms" }?.runs.compactMap(\.displayedText).joined(separator: " ").contains("BOOK I") == true)
    }

    @Test("Genesis 1 has real paragraphs and italic preference never changes supplied text")
    func proseAndItalics() async throws {
        let genesis = try await service.chapter(bookID: "genesis", chapter: 1, translation: .asv)
        #expect(try #require(genesis.layout).filter { ["p", "m", "pi", "nb"].contains($0.kind) }.count > 1)
        let supplied = genesis.layout?.flatMap(\.runs).compactMap(\.italic).joined(separator: " ") ?? ""
        let displayed = genesis.layout?.flatMap(\.runs).compactMap(\.displayedText).joined(separator: " ") ?? ""
        #expect(supplied.isEmpty || displayed.contains(supplied.split(separator: " ").first.map(String.init) ?? ""))
    }
}

@MainActor
struct ReaderLargeVerseNumberTests {
    @Test("Poetry leaves room for a three-digit verse at the largest reader size")
    func threeDigitGutter() {
        let style = PassageStyle(theme: .cream, size: 60, fontChoice: .serif, showNumbers: true, showItalics: true)
        let number = "100" as NSString
        let width = number.size(withAttributes: [.font: ReaderFonts.uiUIFont(style.numberSize, weight: .black)]).width
        #expect(style.numberColumn >= ceil(width) + 4)
        #expect(style.numberColumn > 26)
        let hidden = PassageStyle(theme: .cream, size: 60, fontChoice: .serif, showNumbers: false, showItalics: true)
        #expect(hidden.numberColumn == 0)
    }
}

@MainActor
struct ReaderPolishThemeTests {
    @Test("Temporary verse marks use the same Wheat and ink as saved highlights", arguments: ReaderTheme.allCases)
    func temporaryHighlight(theme: ReaderTheme) {
        for welcome in [nil, 6] as [Int?] {
            let style = PassageStyle(theme: theme, size: 19, fontChoice: .serif, showNumbers: true, showItalics: true, welcomeHighlight: welcome)
            #expect(UIColor(style.highlight) == UIColor(Color(hex: HighlightPalette.display(base: "E9B949", theme: theme))))
            #expect(style.highlightInk.map(UIColor.init) == UIColor(Color(hex: HighlightPalette.ink)))
        }
    }
}

@MainActor
struct ReaderWelcomePillTests {
    @Test("The pill sits under the top bar unless the heading is there, then just below the title")
    func placement() {
        let top: CGFloat = 126
        // No heading on screen (verse far down) or heading scrolled above the pill: normal place.
        #expect(ReaderWelcomePlacement.top(defaultTop: top, heading: nil) == top)
        #expect(ReaderWelcomePlacement.top(defaultTop: top, heading: CGRect(x: 0, y: -200, width: 400, height: 220)) == top)
        #expect(ReaderWelcomePlacement.top(defaultTop: top, heading: .null) == top)
        // Heading below the pill's slot: nothing to cover.
        #expect(ReaderWelcomePlacement.top(defaultTop: top, heading: CGRect(x: 0, y: 200, width: 400, height: 120)) == top)
        // Heading under the pill's slot (early saved verse): below the title, with a small gap.
        let covered = CGRect(x: 0, y: 100, width: 400, height: 150)
        #expect(ReaderWelcomePlacement.top(defaultTop: top, heading: covered) == covered.maxY + ReaderWelcomePlacement.gap)
        // Only partly under the slot still counts.
        let partly = CGRect(x: 0, y: 20, width: 400, height: 130)
        #expect(ReaderWelcomePlacement.top(defaultTop: top, heading: partly) == partly.maxY + ReaderWelcomePlacement.gap)
    }

    @Test("The pill goes on the first scroll or after about 4 seconds, whichever comes first")
    func timing() {
        #expect(ReaderWelcomeTiming.lifetime == .seconds(4))
        #expect(ReaderWelcomeTiming.isShowing(elapsed: .zero, hasScrolled: false))
        #expect(ReaderWelcomeTiming.isShowing(elapsed: .seconds(3.9), hasScrolled: false))
        #expect(!ReaderWelcomeTiming.isShowing(elapsed: .seconds(4), hasScrolled: false))
        #expect(!ReaderWelcomeTiming.isShowing(elapsed: .seconds(1), hasScrolled: true))
        #expect(!ReaderWelcomeTiming.isShowing(elapsed: .seconds(9), hasScrolled: true))
    }

    @Test("The heading holder ignores bad and unchanged frames and forgets a heading that scrolled away")
    func headingHolder() {
        let holder = ReaderHeadingFrame()
        holder.update(CGRect(x: 0, y: CGFloat.nan, width: 10, height: 10))
        holder.update(CGRect(x: 0, y: 5, width: 10, height: 0))
        #expect(holder.frame == nil)
        holder.update(CGRect(x: 0, y: 100, width: 300, height: 120))
        #expect(holder.frame?.maxY == 220)
        holder.update(CGRect(x: 0, y: 100.2, width: 300, height: 120))
        #expect(holder.frame?.minY == 100)
        holder.clear()
        #expect(holder.frame == nil)
    }
}

@MainActor
struct IslandStatusBarTests {
    @Test("The island's light sky gets dark icons in every theme; other screens keep the theme rule", arguments: ReaderTheme.allCases)
    func islandSky(theme: ReaderTheme) {
        #expect(IslandSkyStatusBar.scheme(showingIsland: true, theme: theme) == .light)
        #expect(IslandSkyStatusBar.scheme(showingIsland: false, theme: theme) == theme.colorScheme)
    }

    @Test("A dark sky (dusk or night) would get light icons")
    func darkSky() {
        #expect(IslandSkyStatusBar.scheme(showingIsland: true, theme: .cream, skyHex: "1B2238") == .dark)
        #expect(IslandSkyStatusBar.scheme(showingIsland: true, theme: .cream, skyHex: "F6EEDF") == .light)
    }

    @Test("The sky colour is the sea colour the island draws")
    func skyMatchesSea() {
        #expect(UIColor(Color(hex: "#" + IslandSkyStatusBar.skyHex)) == UIColor(Earthy.sea))
    }
}
