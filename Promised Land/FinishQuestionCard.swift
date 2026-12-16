import SwiftUI

struct FinishQuestionCard: View {
    @Environment(\.isWideWindow) private var isWide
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
        VStack(alignment: .leading, spacing: 0) {
            Text("QUESTION \(questionNumber) OF \(questionCount) · \(bookName.uppercased()) \(chapter)")
                .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6)
                .foregroundStyle(theme.secondary)
            HStack(alignment: .top) {
                Text(question.prompt).font(ReaderFonts.ui(isWide ? 32 : 28, weight: .black))
                    .fixedSize(horizontal: false, vertical: true)
                DraftBadge(item: question)
            }
            .padding(.top, 8).padding(.bottom, 20)
            VStack(spacing: 10) {
                ForEach(question.options.indices, id: \.self) { index in
                    FinishAnswerRow(text: question.options[index], theme: theme,
                                    selected: answer.selected == index,
                                    revealed: answer.revealed, correct: index == question.answer) {
                        answer.choose(index)
                    }
                }
            }
            if answer.revealed && !answer.isRight {
                FinishVerseEvidence(theme: theme, text: verseText, heading: evidenceHeading)
                    .padding(.top, 16)
            }
            Spacer(minLength: 24)
            if answer.revealed {
                HStack(spacing: 10) {
                    if !answer.isRight {
                        Button("Read it again", action: onLookAgain)
                            .buttonStyle(FinishActionStyle(theme: theme, outlined: true))
                    }
                    Button("Next question", action: onContinue)
                        .buttonStyle(FinishActionStyle(theme: theme))
                }
            } else {
                Button("Check answer") { answer.check(correctIndex: question.answer) }
                    .buttonStyle(FinishActionStyle(theme: theme))
                    .disabled(answer.selected == nil)
                    .opacity(answer.selected == nil ? 0.55 : 1)
            }
        }
        .foregroundStyle(theme.text)
        .padding(.horizontal, 22).padding(.top, 26).padding(.bottom, 24)
        .hapticFeedback(trigger: answer.revealed) { _, revealed in
            revealed ? (answer.isRight ? .answerRight : .answerMissed) : nil
        }
        .shortcuts(keyboardShortcuts)
    }

    /// 1–4 pick an answer; Return checks it, then goes on to the next question.
    private var keyboardShortcuts: [(ShortcutSpec, () -> Void)] {
        var items: [(ShortcutSpec, () -> Void)] = []
        for (number, spec) in Shortcuts.answers.enumerated() where number < question.options.count {
            items.append((spec, { if !answer.revealed { answer.choose(number) } }))
        }
        items.append((Shortcuts.checkAnswer, {
            if answer.revealed { onContinue() }
            else if answer.selected != nil { answer.check(correctIndex: question.answer) }
        }))
        return items
    }
}

private struct FinishAnswerRow: View {
    let text: String
    let theme: ReaderTheme
    let selected: Bool
    let revealed: Bool
    let correct: Bool
    let action: () -> Void

    private var marked: Bool { revealed && (correct || selected) }
    private var ink: Color {
        if marked { return Color(hex: correct ? theme.rightInkHex : theme.wrongInkHex) }
        return theme.text
    }
    private var fill: Color {
        if marked { return Color(hex: correct ? theme.rightFillHex : theme.wrongFillHex) }
        return selected ? theme.page : theme.card
    }
    private var border: Color {
        if marked { return Color(hex: correct ? (theme == .night ? "8FA866" : "5F8A4A") : theme.accentHex) }
        return selected ? theme.text : theme.line
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(text).font(ReaderFonts.ui(17, weight: .semibold))
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if marked {
                    Text(correct ? "Answer" : "Your pick")
                        .font(ReaderFonts.ui(13, weight: .black))
                } else if selected {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 26, weight: .bold))
                }
            }
            .foregroundStyle(ink)
            .padding(.horizontal, 18).padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(fill, in: RoundedRectangle(cornerRadius: 18))
            .overlay { RoundedRectangle(cornerRadius: 18).stroke(border, lineWidth: marked || selected ? 2 : 1) }
        }
        .buttonStyle(.plain)
        .pointerHover(cornerRadius: 18)
        .allowsHitTesting(!revealed)
        .accessibilityRemoveTraits(revealed ? .isButton : [])
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct FinishVerseEvidence: View {
    let theme: ReaderTheme
    let text: String
    let heading: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(heading).font(ReaderFonts.ui(15, weight: .black))
            if !text.isEmpty {
                Text(text).font(ReaderFonts.bible(16, choice: .serif)).lineSpacing(6)
                    .textSelection(.enabled)
                if text.contains("(ESV)") {
                    Link("ESV · esv.org", destination: URL(string: "https://www.esv.org")!)
                        .font(ReaderFonts.ui(13)).foregroundStyle(theme.accent)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 16).padding(.horizontal, 18)
        .background(theme.page, in: RoundedRectangle(cornerRadius: 22))
    }
}

#Preview("Missed · Clay") {
    FinishQuestionCard(bookName: "Genesis", chapter: 1,
                       question: ChapterQuestion(bookID: "genesis", chapter: 1, prompt: "What did God create on the first day?",
                                                 options: ["Light", "Dry land and seas", "The sun and the moon"], answer: 0,
                                                 reference: "Genesis 1:3"),
                       questionNumber: 1, questionCount: 3, theme: .clay,
                       answer: .constant(MultipleChoiceAnswerState(selected: 1, revealed: true)),
                       verseText: "3 And God said, Let there be light: and there was light.",
                       onLookAgain: {}, onContinue: {})
        .background(ReaderTheme.clay.card)
}
