import SwiftUI
import SwiftData

nonisolated enum OnboardingAvatarSelection {
    static func config(for sex: AvatarSex) -> AvatarConfig {
        AvatarSexRules.defaults(for: sex)
    }

    /// The cover's dismissal binding must not run the Back/reset path after Done.
    nonisolated static func shouldResetAfterEditorDismissal(isFinishing: Bool) -> Bool {
        !isFinishing
    }
}

struct OnboardingCharacterFlow: View {
    var onPick: (AvatarSex) -> Void

    var body: some View {
        OnboardingCharacterPickView(onPick: onPick, onBack: {})
    }
}

struct OnboardingCharacterPickView: View {
    @Environment(\.appTheme) private var theme
    var onPick: (AvatarSex) -> Void
    var onBack: () -> Void

    var body: some View {
        // Scrolls so nothing is clipped at the largest text sizes.
        ScrollView {
        VStack(spacing: 18) {
            HStack {
                Button { onBack() } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .tint(theme.accent)
                Spacer()
            }

            Text("YOUR CHARACTER · STEP 1 OF 2")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(theme.secondary)
            Text("Who's your character?")
                .font(.serifTitle(.largeTitle))
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.center)
            Text("Pick one to start. You'll choose hair, clothes and more next.")
                .font(.body)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)

            // Side by side when the labels fit, stacked at the largest text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    OnboardingCharacterCard(sex: .male) { onPick(.male) }
                    OnboardingCharacterCard(sex: .female) { onPick(.female) }
                }
                VStack(spacing: 12) {
                    OnboardingCharacterCard(sex: .male) { onPick(.male) }
                    OnboardingCharacterCard(sex: .female) { onPick(.female) }
                }
            }

            Text("You can switch later in Profile → Edit avatar.")
                .font(.footnote)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .themedScreen()
    }
}

private struct OnboardingCharacterCard: View {
    @Environment(\.appTheme) private var theme
    let sex: AvatarSex
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                AvatarView(config: OnboardingAvatarSelection.config(for: sex))
                    .frame(maxWidth: .infinity)
                    .frame(height: 190)
                Text(sex.rawValue.capitalized)
                    .font(.headline)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .foregroundStyle(theme.accent)
            }
            .padding(12)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingCharacterPickView(onPick: { _ in }, onBack: {})
        .modelContainer(PreviewData.container)
}
