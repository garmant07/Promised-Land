import SwiftUI

struct FillInBlankQuestionView: View {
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

    // Retained for the existing word-bank drop-zone regression tests.
    static func isDropLocation(_ location: CGPoint, in frame: CGRect) -> Bool {
        frame.insetBy(dx: -24, dy: -24).contains(location)
    }

    var body: some View {
        FinishQuestionCard(bookName: bookName, chapter: chapter, question: question,
                           questionNumber: questionNumber, questionCount: questionCount, theme: theme,
                           answer: $answer, verseText: verseText, evidenceHeading: evidenceHeading, onLookAgain: onLookAgain,
                           onContinue: onContinue)
    }
}

#Preview {
    FillInBlankQuestionView(bookName: "Genesis", chapter: 1,
        question: ChapterQuestion(bookID: "genesis", chapter: 1, prompt: "What did God create?",
                                  options: ["Light", "Dry land"], answer: 0, reference: "Genesis 1:3"),
        questionNumber: 1, questionCount: 3, theme: .clay, answer: .constant(MultipleChoiceAnswerState()),
        verseText: "", onLookAgain: {}, onContinue: {})
        .background(ReaderTheme.clay.card)
}
