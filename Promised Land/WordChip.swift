import SwiftUI

struct WordChip: View {
    @Environment(\.appTheme) private var theme
    let word: String
    var isVisible = true
    var action: () -> Void = {}

    var body: some View {
        Text(word)
            .font(.body.weight(.semibold))
            .foregroundStyle(theme.text)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .background(theme.card, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(theme.line, lineWidth: 1)
            }
            .contentShape(Capsule())
            .onTapGesture(perform: action)
            .opacity(isVisible ? 1 : 0)
            .accessibilityLabel("\(word), button")
            .accessibilityAddTraits(.isButton)
    }
}

#Preview("Word chips") {
    FlowLayout(spacing: 8) {
        WordChip(word: "created")
        WordChip(word: "visited")
        WordChip(word: "blessed")
        WordChip(word: "named")
    }
    .padding()
    .background(ReaderTheme.cream.page)
}
