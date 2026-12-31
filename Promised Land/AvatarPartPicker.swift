import SwiftUI

/// One tab of the avatar creator: rendered thumbnails for the part's options, and colour
/// swatches beneath where the part has a colour.
struct AvatarPartPicker: View {
    @Environment(\.appTheme) private var theme
    let tab: AvatarCreatorView.Tab
    let sex: AvatarSex
    let config: AvatarConfig
    var onChange: (AvatarConfig) -> Void
    @ScaledMetric(relativeTo: .caption2) private var labelWidth: CGFloat = 70

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch tab {
            case .skin:
                thumbnails(SkinTone.allCases, \.skin)
            case .hair:
                thumbnails(AvatarCreatorRules.hair(for: sex), \.hair)
                swatches("Hair colour", HairColour.allCases, \.hairColour)
            case .beard:
                thumbnails(AvatarCreatorRules.beard(for: sex), \.beard)
                swatches("Beard colour (matches hair)", HairColour.allCases, \.hairColour)
            case .head:
                thumbnails(AvatarCreatorRules.head(for: sex), \.head)
                if config.head != .none && config.head != .crown {
                    swatches("Cloth", ClothColour.allCases, \.headColour)
                }
            case .robe:
                thumbnails(AvatarCreatorRules.robe(for: sex), \.robe)
                swatches("Clothes colour", ClothColour.allCases, \.robeColour)
                label("Sash or trim")
                thumbnails(SashStyle.allCases, \.sash)
            case .cloak:
                thumbnails(CloakStyle.allCases, \.cloak)
                if config.cloak != .none && config.cloak != .redCape {
                    swatches("Cloak colour", ClothColour.allCases, \.cloakColour)
                }
            case .item:
                thumbnails(HeldItem.allCases, \.item)
            case .sandals:
                swatches("Sandals", SandalColour.allCases, \.sandals)
            }
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(theme.secondary)
    }

    private var thumbnailFraming: BlockPersonFraming {
        switch tab {
        case .skin, .hair, .beard, .head: .face
        case .robe, .cloak, .item, .sandals: .whole
        }
    }

    /// A row of the avatar drawn with each option.
    private func thumbnails<O: CaseIterable & Hashable & RawRepresentable>(_ options: O.AllCases, _ key: WritableKeyPath<AvatarConfig, O>) -> some View
    where O.RawValue == String {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(options), id: \.self) { option in
                    let selected = config[keyPath: key] == option
                    let thumbnail = {
                        var look = config
                        look[keyPath: key] = option
                        return look
                    }()
                    Button {
                        onChange(thumbnail)
                    } label: {
                        VStack(spacing: 4) {
                            AvatarView(config: thumbnail, facing: tab == .cloak ? 1 : 0, framing: thumbnailFraming)
                                .frame(width: 66, height: 87)
                                .clipped()
                            Text(option.rawValue.splitCamel)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(theme.text)
                                .lineLimit(2, reservesSpace: true)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.7)
                                .fixedSize(horizontal: false, vertical: true)
                                // Grows with the text size so labels are never cut off.
                                .frame(width: labelWidth)
                        }
                        .padding(6)
                        .background(selected ? theme.chip : theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(selected ? theme.accent : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.rawValue.splitCamel)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private func swatches<S: AvatarSwatch>(_ title: String, _ options: S.AllCases, _ key: WritableKeyPath<AvatarConfig, S>) -> some View
    where S.AllCases: RandomAccessCollection {
        VStack(alignment: .leading, spacing: 6) {
            label(title)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(options), id: \.self) { option in
                        let selected = config[keyPath: key] == option
                        Button {
                            var c = config
                            c[keyPath: key] = option
                            onChange(c)
                        } label: {
                            Circle()
                                .fill(option.color)
                                .frame(width: 34, height: 34)
                                .padding(5)
                                .background(Circle().fill(selected ? theme.text.opacity(0.85) : theme.card))
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.title)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }
}

/// "Start from a character": the 12 character designs (and Jonah). Each is locked until that
/// character's journey is complete.
struct CharacterPresetPicker: View {
    @Environment(\.appTheme) private var theme
    let sex: AvatarSex
    var onPick: (AvatarConfig) -> Void
    @ProgressQuery private var progress: GameProgress
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let unlocked = PresetAccess.unlocked(progress)
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                    ForEach(AvatarCreatorRules.presets(for: sex), id: \.self) { id in
                        let open = unlocked.contains(id)
                        Button { if open { onPick(AvatarPresets.config(for: id)) } } label: {
                            VStack(spacing: 6) {
                                AvatarView(config: AvatarPresets.config(for: id))
                                    .frame(height: 110)
                                    .saturation(open ? 1 : 0)
                                    .opacity(open ? 1 : 0.4)
                                    .overlay(alignment: .topTrailing) {
                                        if !open { Image(systemName: "lock.fill").foregroundStyle(theme.secondary).padding(6) }
                                    }
                                Text(PresetAccess.name(id)).font(.subheadline.weight(.semibold)).foregroundStyle(theme.text)
                                Text(open ? "Use this look" : "Complete their journey")
                                    .font(.caption2)
                                    .foregroundStyle(theme.secondary)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(!open)
                        .accessibilityLabel(open ? "\(PresetAccess.name(id)), use this look" : "\(PresetAccess.name(id)), locked")
                    }
                }
                .padding(16)
            }
            .themedScreen()
            .navigationTitle("Start from a character")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.tint(theme.accent) }
            }
        }
    }
}

#Preview("Part picker") {
    AvatarPartPicker(tab: .hair, sex: .male, config: AvatarPresets.config(for: "david")) { _ in }
        .padding()
}
