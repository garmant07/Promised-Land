import SwiftUI

enum OnboardingModeChoice {
    static let defaultIsStrict = false

    static func save(isStrict: Bool, defaults: UserDefaults = AppPreferences.defaults) {
        defaults.set(isStrict, forKey: ReadingStrictMode.key)
    }
}

struct OnboardingModeView: View {
    @Environment(\.appTheme) private var theme
    @Binding var isStrict: Bool
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 8)

            Text("How do you want to read?")
                .font(.serifTitle(.largeTitle))
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.center)

            Text("You can change this anytime in Settings.")
                .font(.body)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 12) {
                modeCard(
                    title: "Easy mode",
                    detail: "Questions help you remember what you read, but you can skip them. Every chapter still counts.",
                    selected: !isStrict
                ) { isStrict = false }

                modeCard(
                    title: "Strict mode",
                    detail: "Answer the questions after each chapter to count it. No skipping, for when you want a challenge.",
                    selected: isStrict
                ) { isStrict = true }
            }

            Spacer()

            Button("Next", action: onNext)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.vertical, 24)
        .themedScreen()
    }

    private func modeCard(title: String, detail: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(theme.text)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(theme.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 4)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? theme.text : theme.secondary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? Color.olive : theme.accent.opacity(0.12), lineWidth: selected ? 2 : 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview("Easy selected") {
    OnboardingModeView(isStrict: .constant(false), onNext: {})
        .padding()
}
