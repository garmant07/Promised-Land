import SwiftUI
import SwiftData

/// The avatar creator: a large live preview with a gentle idle bob, a tab per part (each a row
/// of rendered thumbnails, with colour swatches beneath), Randomise, Undo, and "Start from a
/// character" (presets unlocked by completing that character's journey). Changes save as you go.
struct AvatarCreatorView: View {
    @Environment(\.appTheme) private var theme
    /// Called by Done. Nil when embedded (onboarding), where there's no Done button.
    var onDone: (() -> Void)?
    var onBack: (() -> Void)?
    var showsName = true
    var doneTitle = "Done"

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var profiles: [AvatarProfile]
    @State private var config = AvatarConfig()
    @State private var name = ""
    @State private var history: [AvatarConfig] = []
    @State private var tab: Tab = .skin
    @State private var choosingCharacter = false
    @State private var switchRequest: AvatarSexSwitchRequest?
    @State private var loaded = false

    typealias Tab = AvatarCreatorTab

    var body: some View {
        let content = VStack(spacing: 14) {
            if let sex = config.sex {
                CreatorSexHeader(current: sex) { target in
                    switchRequest = AvatarSexSwitchRequest(id: target, target: target)
                }
            }
            preview
            if showsName {
                TextField("Your name", text: $name)
                    .textInputAutocapitalization(.words)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .onChange(of: name) { _, new in profile?.name = new }
            }
            actions
            tabs
            if let sex = config.sex {
                AvatarPartPicker(tab: tab, sex: sex, config: config) { change($0) }
            }
        }
        .onAppear(perform: load)
        .sheet(isPresented: $choosingCharacter) {
            if let sex = config.sex {
                CharacterPresetPicker(sex: sex) { preset in change(preset); choosingCharacter = false }
            }
        }
        .sheet(item: $switchRequest) { request in
            AvatarSwitchSheet(current: config, target: request.target) {
                applySwitch(to: request.target)
            }
        }

        if onDone != nil || onBack != nil {
            NavigationStack {
                ScrollView { content.padding(16).readableWidth(640) }
                    .themedScreen()
                    .navigationTitle("Your character")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        if let onBack {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Back", action: onBack)
                                    .tint(theme.accent)
                            }
                        }
                        if let onDone {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(doneTitle) { try? context.save(); onDone() }.tint(theme.accent)
                        }
                        }
                    }
            }
        } else {
            content
        }
    }

    private var profile: AvatarProfile? { profiles.first }

    private func load() {
        guard !loaded else { return }
        loaded = true
        let p = profile ?? AvatarProfile.ensure(in: context)
        config = p.config
        name = p.name
    }

    /// Applies a change (saved straight away), remembering the previous look for Undo.
    private func change(_ new: AvatarConfig) {
        guard new != config else { return }
        history.append(config)
        if history.count > 30 { history.removeFirst() }
        withAnimation(.spring(duration: 0.3)) { config = new }
        profile?.apply(new)
    }

    private func applySwitch(to sex: AvatarSex) {
        let new = config.switched(to: sex)
        withAnimation(.spring(duration: 0.3)) { config = new }
        profile?.apply(new)
        history.removeAll()
        tab = .skin
    }

    private var preview: some View {
        TimelineView(.animation) { t in
            // Reduce Motion: the character stands still.
            let bob = reduceMotion ? 0 : sin(t.date.timeIntervalSinceReferenceDate * 2) * 2.5
            ZStack {
                SandPlot().frame(width: 230, height: 120).offset(y: 92)
                AvatarView(config: config)
                    .frame(width: 140, height: 224)
                    .offset(y: bob)
            }
            .frame(height: 260)
            .frame(maxWidth: .infinity)
        }
        .accessibilityElement()
        .accessibilityLabel("Preview of your character")
    }

    @ViewBuilder private var actionButtons: some View {
        Button {
            guard let sex = config.sex else { return }
            change(.random(for: sex))
        } label: { Label("Randomise", systemImage: "dice") }
        Button { choosingCharacter = true } label: { Label("Start from a character", systemImage: "person.2") }
        Button {
            guard let last = history.popLast() else { return }
            withAnimation(.spring(duration: 0.3)) { config = last }
            profile?.apply(last)
        } label: { Label("Undo", systemImage: "arrow.uturn.backward") }
        .disabled(history.isEmpty)
    }

    private var actions: some View {
        // One row while the three labels fit; one per line at the largest text sizes.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { actionButtons }
                .buttonStyle(CreatorChipStyle(stacked: false))
            VStack(spacing: 8) { actionButtons }
                .buttonStyle(CreatorChipStyle(stacked: true))
        }
    }

    private var tabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(config.sex.map(AvatarCreatorRules.tabs(for:)) ?? []) { t in
                    Button(t.title) { tab = t }
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(tab == t ? theme.onText : theme.accent)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(tab == t ? theme.text : theme.card, in: Capsule())
                        .accessibilityAddTraits(tab == t ? .isSelected : [])
                }
            }
        }
    }
}

private struct CreatorSexHeader: View {
    @Environment(\.appTheme) private var theme
    let current: AvatarSex
    var onChoose: (AvatarSex) -> Void

    var body: some View {
        // Side by side while "Female" fits on one line, stacked at the largest text sizes.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left")
                    .foregroundStyle(theme.secondary)
                    .opacity(0)
                    .frame(width: 44, height: 44)
                sexButtons(vertical: false)
            }
            sexButtons(vertical: true)
        }
    }

    private func sexButtons(vertical: Bool) -> some View {
        let layout = vertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            ForEach([AvatarSex.male, .female], id: \.self) { sex in
                Button(sex.rawValue.capitalized) { if sex != current { onChoose(sex) } }
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, 14)
                    .foregroundStyle(sex == current ? theme.onText : theme.accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(sex == current ? theme.text : theme.card)
                    .contentShape(Rectangle())
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Small rounded buttons for the creator's actions.
private struct CreatorChipStyle: ButtonStyle {
    @Environment(\.appTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    /// One button per line: the label may wrap. In a row it stays on one line at its full size,
    /// so the row can tell when it doesn't fit and the buttons stack instead.
    let stacked: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .labelStyle(.titleAndIcon)
            .lineLimit(stacked ? nil : 1)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: !stacked, vertical: stacked)
            .foregroundStyle(theme.chipAccent.opacity(isEnabled ? 1 : 0.4))
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(theme.chip.opacity(configuration.isPressed ? 0.6 : 1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .hoverEffect(.highlight)
    }
}

#Preview {
    AvatarCreatorView(onDone: {})
        .modelContainer(PreviewData.container)
}
