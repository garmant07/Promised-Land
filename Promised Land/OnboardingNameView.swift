import SwiftUI

struct OnboardingNameView: View {
    @Environment(\.appTheme) private var theme
    @Binding var name: String
    let errorMessage: String?

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Text("What should we call you?")
                .font(.serifTitle(.largeTitle))
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.center)

            TextField("Your first name", text: $name)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .font(.body)
                .padding(.horizontal, 16)
                .frame(minHeight: 52)
                .background(theme.field, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(errorMessage == nil ? theme.line : theme.accent, lineWidth: 1)
                }
                .accessibilityLabel("Your first name")
                .onChange(of: name) { _, newValue in
                    let limited = String(newValue.prefix(FirstJourneyName.maximumLength))
                    if limited != newValue {
                        name = limited
                    }
                }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(theme.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Shown on your island and in settings")
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .themedScreen()
    }
}

#Preview {
    OnboardingNameView(name: .constant(""), errorMessage: nil)
}
