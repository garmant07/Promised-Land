import SwiftUI

enum AnswerBlockStatus {
    case idle
    case right
    case wrong
    case dimmed
}

struct AnswerBlock: View {
    @Environment(\.appTheme) private var theme
    let letter: String
    let text: String
    let status: AnswerBlockStatus
    let action: () -> Void

    private var backgroundColor: Color {
        switch status {
        case .idle, .dimmed:
            theme.card
        case .right:
            Color(hex: theme.rightFillHex)
        case .wrong:
            Color(hex: theme.wrongFillHex)
        }
    }

    private var answerInk: Color {
        switch status {
        case .right: Color(hex: theme.rightInkHex)
        case .wrong: Color(hex: theme.wrongInkHex)
        case .idle, .dimmed: theme.text
        }
    }

    private var iconName: String? {
        switch status {
        case .right:
            "checkmark"
        case .wrong:
            "xmark"
        case .idle, .dimmed:
            nil
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(letter)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(answerInk)
                    .frame(width: 24, alignment: .leading)

                Text(text)
                    .font(.body)
                    .foregroundStyle(answerInk)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 8)

                if let iconName {
                    Image(systemName: iconName)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(answerInk)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(backgroundColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(theme.line, lineWidth: 2)
            }
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .opacity(status == .dimmed ? 0.45 : 1)
        .accessibilityLabel("(letter), (text)")
        .accessibilityValue(status == .right ? "Correct" : status == .wrong ? "Incorrect" : "")
    }
}

#Preview("Answer block") {
    VStack(spacing: 12) {
        AnswerBlock(letter: "A", text: "An example answer", status: .idle, action: {})
        AnswerBlock(letter: "B", text: "The selected answer", status: .right, action: {})
        AnswerBlock(letter: "C", text: "A wrong answer", status: .wrong, action: {})
    }
    .padding()
    .background(ReaderTheme.cream.page)
}
