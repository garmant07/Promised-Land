import SwiftUI
import SwiftData

enum AvatarUpdateRouting {
    static func shouldPresent(hasOnboarded: Bool, sex: AvatarSex?) -> Bool {
        hasOnboarded && sex == nil
    }

    /// As above, but not while a reveal is queued or playing.
    static func shouldPresent(hasOnboarded: Bool, sex: AvatarSex?, gate: PresentationGate) -> Bool {
        gate.canShowAvatarUpdate && shouldPresent(hasOnboarded: hasOnboarded, sex: sex)
    }

    static func selectedConfig(_ config: AvatarConfig, side: AvatarSex) -> AvatarConfig {
        config.converted(to: side)
    }
}

struct AvatarEditingFlowView: View {
    var onDone: () -> Void

    @Environment(\.modelContext) private var context
    @Query private var profiles: [AvatarProfile]
    @State private var choseSide = false

    var body: some View {
        if let profile = profiles.first {
            if choseSide || profile.config.sex != nil {
                AvatarCreatorView(onDone: onDone)
            } else {
                AvatarUpdateView(config: profile.config) { sex in
                    profile.apply(AvatarUpdateRouting.selectedConfig(profile.config, side: sex))
                    try? context.save()
                    choseSide = true
                }
            }
        } else {
            ProgressView()
                .task { AvatarProfile.ensure(in: context) }
        }
    }
}

struct AvatarUpdateView: View {
    @Environment(\.appTheme) private var theme
    let config: AvatarConfig
    var onPick: (AvatarSex) -> Void

    var body: some View {
        // Scrolls so nothing is clipped at the largest text sizes.
        ScrollView {
        VStack(spacing: 18) {
            Text("New")
                .font(.caption.weight(.bold))
                .foregroundStyle(theme.chipAccent)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(theme.chip, in: Capsule())
            Text("Characters just got an update")
                .font(.serifTitle(.largeTitle))
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.center)
            Text("Is your character male or female? We'll keep your skin tone, colours and everything else that fits. Next you can check your look and tweak anything.")
                .font(.body)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)

            // Side by side when the labels fit, stacked at the largest text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    AvatarUpdateCard(sex: .male, config: config.converted(to: .male)) { onPick(.male) }
                    AvatarUpdateCard(sex: .female, config: config.converted(to: .female)) { onPick(.female) }
                }
                VStack(spacing: 12) {
                    AvatarUpdateCard(sex: .male, config: config.converted(to: .male)) { onPick(.male) }
                    AvatarUpdateCard(sex: .female, config: config.converted(to: .female)) { onPick(.female) }
                }
            }

            Text("Your island, journals and reading progress aren't affected.")
                .font(.footnote)
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .readableWidth(560)
        }
        .scrollBounceBehavior(.basedOnSize)
        .themedScreen()
    }
}

private struct AvatarUpdateCard: View {
    @Environment(\.appTheme) private var theme
    let sex: AvatarSex
    let config: AvatarConfig
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                AvatarView(config: config)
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

#Preview("Update") {
    AvatarUpdateView(config: AvatarConfig()) { _ in }
}
