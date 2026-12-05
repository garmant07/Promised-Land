import SwiftUI

struct MultipleChoiceQuestionView: View {
    let bookName: String
    let chapter: Int
    let question: ChapterQuestion
    let questionNumber: Int
    let questionCount: Int
    let theme: ReaderTheme
    @Binding var answer: MultipleChoiceAnswerState
    let verseText: String
    var evidenceHeading = "Not quite. Here's where it is:"
    let onLookAgain: () -> Void
    let onContinue: () -> Void

    var body: some View {
        FinishQuestionCard(bookName: bookName, chapter: chapter, question: question,
                           questionNumber: questionNumber, questionCount: questionCount, theme: theme,
                           answer: $answer, verseText: verseText, evidenceHeading: evidenceHeading, onLookAgain: onLookAgain,
                           onContinue: onContinue)
    }
}

#Preview {
    MultipleChoiceQuestionView(bookName: "Genesis", chapter: 1,
        question: ChapterQuestion(bookID: "genesis", chapter: 1, prompt: "What did God create?",
                                  options: ["Light", "Dry land"], answer: 0, reference: "Genesis 1:3"),
        questionNumber: 1, questionCount: 3, theme: .clay, answer: .constant(MultipleChoiceAnswerState()),
        verseText: "", onLookAgain: {}, onContinue: {})
        .background(ReaderTheme.clay.card)
}

// Kept for callers formatting the older compact question heading.
enum MultipleChoiceHeader {
    static func headerText(bookName: String, chapter: Int, questionNumber: Int, questionCount: Int) -> String {
        questionCount > 1 ? "\(bookName) \(chapter) · Question \(questionNumber) of \(questionCount)" : "\(bookName) \(chapter)"
    }
}
