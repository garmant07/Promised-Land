import Testing
@testable import Prayerfully

struct ScriptureReferenceDisplayFormatterTests {
    @Test func formatsOneVerse() {
        #expect(format(base: "John 3", runs: [(16, 16)]) == "John 3:16")
    }

    @Test func formatsOneRange() {
        #expect(format(base: "John 3", runs: [(16, 17)]) == "John 3:16–17")
    }

    @Test func formatsNonAdjacentSingles() {
        #expect(format(base: "John 3", runs: [(16, 16), (18, 18)]) == "John 3:16, 18")
    }

    @Test func formatsTwoRanges() {
        #expect(format(base: "John 3", runs: [(16, 17), (20, 21)]) == "John 3:16–17, 20–21")
    }

    @Test func formatsMixedSingleAndRange() {
        #expect(format(base: "John 3", runs: [(16, 16), (18, 19)]) == "John 3:16, 18–19")
    }

    @Test func formatsNumberedBook() {
        #expect(format(base: "1 John 3", runs: [(16, 16), (18, 18)]) == "1 John 3:16, 18")
    }

    @Test func formatsMultiwordBook() {
        #expect(format(base: "Song of Solomon 2", runs: [(1, 1), (3, 3)]) == "Song of Solomon 2:1, 3")
    }

    @Test func keepsSingleChapterBookBase() {
        #expect(format(base: "Jude 1", runs: [(5, 5)]) == "Jude 1:5")
    }

    @Test func returnsBaseForEmptyRuns() {
        #expect(format(base: "John 3", runs: []) == "John 3")
    }

    private func format(base: String, runs: [(Int, Int)]) -> String {
        ScriptureReferenceDisplayFormatter.reference(
            base: base,
            runs: runs.map { ScriptureVerseRun(start: $0.0, end: $0.1) }
        )
    }
}
