import Testing
@testable import Prayerfully

struct ScriptureCopyFormatterTests {
    private let copyrightNotice = "Scripture copyright notice."

    @Test func formatsSingleVerseWithoutVerseNumber() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(),
            selectedVerseNumbers: [16]
        )

        #expect(result == "For God so loved the world.\n\nJohn 3:16 (ESV)")
    }

    @Test func formatsContiguousRangeWithVerseNumbers() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(),
            selectedVerseNumbers: [16, 17]
        )

        #expect(result == "16 For God so loved the world. 17 God sent his Son.\n\nJohn 3:16–17 (ESV)")
    }

    @Test func formatsNonAdjacentSelection() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(),
            selectedVerseNumbers: [16, 18]
        )

        #expect(result == "16 For God so loved the world. 18 Whoever believes is not condemned.\n\nJohn 3:16, 18 (ESV)")
    }

    @Test func sortsUnsortedSelection() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(),
            selectedVerseNumbers: Set([18, 16, 17])
        )

        #expect(result?.hasPrefix("16 For God so loved the world. 17 God sent his Son. 18 Whoever believes is not condemned.") == true)
    }

    @Test func returnsNilWhenAnySelectedVerseIsMissing() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(),
            selectedVerseNumbers: [16, 19]
        )

        #expect(result == nil)
    }

    @Test func emptyCopyrightHasNoTrailingNewline() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(copyrightNotice: "  \n "),
            selectedVerseNumbers: [16]
        )

        #expect(result == "For God so loved the world.\n\nJohn 3:16 (ESV)")
    }

    @Test func omitsSuppliedCopyrightNotice() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(copyrightNotice: copyrightNotice),
            selectedVerseNumbers: [16]
        )

        #expect(result == "For God so loved the world.\n\nJohn 3:16 (ESV)")
        #expect(result?.contains(copyrightNotice) == false)
    }

    @Test func collapsesVerseTextNewlines() {
        let result = ScriptureCopyFormatter.format(
            passage: passage(verse16Text: "  For God so\n\n loved the world.  "),
            selectedVerseNumbers: [16]
        )

        #expect(result == "For God so loved the world.\n\nJohn 3:16 (ESV)")
    }

    private func passage(
        verse16Text: String = "For God so loved the world.",
        copyrightNotice: String? = nil
    ) -> ScriptureVersePassage {
        ScriptureVersePassage(
            reference: "John 3",
            translationCode: "ESV",
            verses: [
                ScriptureVerse(number: 16, text: verse16Text),
                ScriptureVerse(number: 17, text: "God sent his Son."),
                ScriptureVerse(number: 18, text: "Whoever believes is not condemned.")
            ],
            copyrightNotice: copyrightNotice ?? self.copyrightNotice
        )
    }
}
