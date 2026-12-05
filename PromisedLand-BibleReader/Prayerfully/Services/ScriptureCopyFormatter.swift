import Foundation

enum ScriptureCopyFormatter {
    static func format(
        passage: ScriptureVersePassage,
        selectedVerseNumbers: Set<Int>
    ) -> String? {
        let sortedNumbers = selectedVerseNumbers.sorted()
        guard isValidSelection(in: passage, selectedVerseNumbers: selectedVerseNumbers) else { return nil }

        let selectedVerses = sortedNumbers.compactMap { number in
            passage.verses.first { $0.number == number }
        }

        let verseText: String
        if selectedVerses.count == 1 {
            verseText = normalizedText(selectedVerses[0].text)
        } else {
            verseText = selectedVerses
                .map { "\($0.number) \(normalizedText($0.text))" }
                .joined(separator: " ")
        }

        let baseReference = ScriptureReferenceRunFormatter.baseReference(from: passage.reference)
        let runs = ScriptureVerseRun.contiguousRuns(from: selectedVerseNumbers)
        let reference = ScriptureReferenceDisplayFormatter.reference(base: baseReference, runs: runs)
        let translationCode = passage.translationCode
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()

        return [verseText, "\(reference) (\(translationCode))"]
            .joined(separator: "\n\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isValidSelection(
        in passage: ScriptureVersePassage?,
        selectedVerseNumbers: Set<Int>
    ) -> Bool {
        guard let passage, !selectedVerseNumbers.isEmpty else { return false }
        let availableVerseNumbers = Set(passage.verses.map(\.number))
        return selectedVerseNumbers.isSubset(of: availableVerseNumbers)
    }

    private static func normalizedText(_ text: String) -> String {
        text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
