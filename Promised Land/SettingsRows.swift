import SwiftUI

// MARK: - What each Settings row says (one place, so the screen and its tests agree)

/// One Settings row: its label, its one-line explanation and its icon.
struct SettingsRowSpec: Equatable, Identifiable {
    let id: String
    let label: String
    let detail: String
    let symbol: String
}

/// A titled card of rows.
struct SettingsGroupSpec: Equatable, Identifiable {
    let title: String
    let rows: [SettingsRowSpec]
    var id: String { title }
}

/// The Settings screen, in order. Copy is exactly the `SettingsTop` and `SettingsBottom` mockups.
enum SettingsCatalog {
    static let appearance = SettingsRowSpec(id: "appearance", label: "Appearance",
        detail: "Colours for the whole app", symbol: "paintpalette")
    static let haptics = SettingsRowSpec(id: "haptics", label: "Haptics",
        detail: "Small taps when you select, save and finish", symbol: "waveform.path")
    static let translation = SettingsRowSpec(id: "translation", label: "Bible translation",
        detail: "The version you read in", symbol: "book.closed")
    static let answerQuestions = SettingsRowSpec(id: "answerQuestions", label: "Always answer chapter questions",
        detail: "Hides Skip, so every chapter ends with a question", symbol: "checkmark")
    static let journalLock = SettingsRowSpec(id: "journalLock", label: "Lock journal with Face ID",
        detail: "Asks for Face ID or your passcode to open it", symbol: "lock")
    static let journalSearch = SettingsRowSpec(id: "journalSearch", label: "Show in iPhone search",
        detail: "Find entries by title or by words inside them. Hidden while locked.", symbol: "magnifyingglass")
    static let editCharacter = SettingsRowSpec(id: "editCharacter", label: "Edit your character",
        detail: "Name, look and clothes", symbol: "person")
    static let ageGroup = SettingsRowSpec(id: "ageGroup", label: "Age group",
        detail: "Sets safe defaults for younger readers", symbol: "birthday.cake")
    static let readingUnlocksApps = SettingsRowSpec(id: "readingUnlocksApps", label: "Reading unlocks apps",
        detail: "Coming later. Nothing is limited yet.", symbol: "square.grid.2x2")
    static let welcome = SettingsRowSpec(id: "welcome", label: "Show the welcome again",
        detail: "Replay the intro that explains how the island grows", symbol: "arrow.counterclockwise")
    static let about = SettingsRowSpec(id: "about", label: "About Promised Land",
        detail: "Translations, privacy and credits", symbol: "info.circle")
    static let reset = SettingsRowSpec(id: "reset", label: "Reset reading progress",
        detail: "Clears chapters read, quizzes and memorised verses. Your journal is kept.",
        symbol: "arrow.counterclockwise.circle")

    static let groups: [SettingsGroupSpec] = [
        SettingsGroupSpec(title: "LOOK AND FEEL", rows: [appearance, haptics]),
        SettingsGroupSpec(title: "READING", rows: [translation, answerQuestions]),
        SettingsGroupSpec(title: "JOURNAL", rows: [journalLock, journalSearch]),
        SettingsGroupSpec(title: "YOU", rows: [editCharacter, ageGroup, readingUnlocksApps]),
        SettingsGroupSpec(title: "HELP", rows: [welcome, about]),
        SettingsGroupSpec(title: "START OVER", rows: [reset]),
    ]

    static let journalFooter = "Your journal is private. It stays on this iPhone and is never uploaded or shared. Notes you write from verses go to the journal shown when you save them."
    static let noPasscodeNote = "Set a passcode in iOS Settings to use Face ID for your journal."

    /// "Promised Land 1.0 · Your reading, island and journal stay on this iPhone."
    static func versionFooter(version: String = AppInfo.version) -> String {
        "Promised Land \(version) · Your reading, island and journal stay on this iPhone."
    }
}

enum AppInfo {
    /// The marketing version (for example "1.0").
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
}

extension ReaderTheme {
    /// Red text and icons for "Reset" (`SettingsBottom` mockup): darker on Cream, lighter on Clay and Night.
    var destructive: Color { Color(hex: self == .cream ? "C0392B" : "FF8A7A") }
}

// MARK: - Layout pieces

/// A small capital title above a card.
struct SettingsGroupTitle: View {
    @Environment(\.appTheme) private var theme
    let title: String

    var body: some View {
        Text(title)
            .font(.custom("BricolageGrotesque-ExtraBold", size: 12, relativeTo: .caption))
            .tracking(1)
            .foregroundStyle(theme.secondary)
            .padding(.horizontal, 8)
            .padding(.top, 20)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A rounded card whose rows are separated by hairlines.
struct SettingsCard<Content: View>: View {
    @Environment(\.appTheme) private var theme
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(subviews) { subview in
                    subview
                    if subview.id != subviews.last?.id {
                        Rectangle().fill(theme.line).frame(height: 1)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

/// A grey-green footnote under a card.
struct SettingsFootnote: View {
    @Environment(\.appTheme) private var theme
    let text: String
    var color: Color?

    var body: some View {
        Text(text)
            .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
            .foregroundStyle(color ?? theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 8)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The left, middle and (optional) value part of a row. The right edge is added by the caller.
struct SettingsRowBody: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    private let tile: CGFloat = 32
    let spec: SettingsRowSpec
    var value: String?
    var destructive = false
    var showsChevron = false
    /// False inside a switch row, which adds its own padding around the switch.
    var padded = true

    var body: some View {
        // At the biggest text sizes the value drops under the explanation so words never break.
        let stacked = typeSize.isAccessibilitySize
        HStack(alignment: stacked ? .top : .center, spacing: 12) {
            Image(systemName: spec.symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(destructive ? theme.destructive : theme.chipAccent)
                .frame(width: tile, height: tile)
                .background(theme.chip, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(spec.label)
                    .font(.custom("BricolageGrotesque-SemiBold", size: 16, relativeTo: .body))
                    .foregroundStyle(destructive ? theme.destructive : theme.text)
                    .minimumScaleFactor(0.7)
                Text(spec.detail)
                    .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                    .foregroundStyle(theme.secondary)
                if stacked, let value {
                    Text(value)
                        .font(.custom("BricolageGrotesque-SemiBold", size: 16, relativeTo: .body))
                        .foregroundStyle(theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            if !stacked, let value {
                Text(value)
                    .font(.custom("BricolageGrotesque-Regular", size: 16, relativeTo: .body))
                    .foregroundStyle(theme.secondary)
                    .multilineTextAlignment(.trailing)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(theme.faded)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, padded ? 14 : 0)
        .padding(.vertical, padded ? 11 : 0)
        .frame(maxWidth: .infinity, minHeight: padded ? 52 : 0, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Dims a row while it is pressed.
struct SettingsRowButtonStyle: ButtonStyle {
    @Environment(\.appTheme) private var theme
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.background(configuration.isPressed ? theme.chip.opacity(0.6) : .clear)
    }
}

/// A row you tap: a value then a chevron, or a chevron alone.
struct SettingsActionRow: View {
    let spec: SettingsRowSpec
    var value: String?
    var destructive = false
    var showsChevron = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRowBody(spec: spec, value: value, destructive: destructive, showsChevron: showsChevron)
        }
        .buttonStyle(SettingsRowButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("settings-row-\(spec.id)")
    }
}

/// A row that pushes a screen.
struct SettingsLinkRow<Destination: View>: View {
    let spec: SettingsRowSpec
    var value: String?
    @ViewBuilder var destination: Destination

    var body: some View {
        NavigationLink { destination } label: {
            SettingsRowBody(spec: spec, value: value, showsChevron: true)
        }
        .buttonStyle(SettingsRowButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("settings-row-\(spec.id)")
    }
}

/// A row with a switch on the right. The switch uses the theme's green and sand.
struct SettingsToggleRow: View {
    let spec: SettingsRowSpec
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            SettingsRowBody(spec: spec, padded: false)
        }
        .toggleStyle(ReaderSwitchStyle())
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .frame(minHeight: 52)
        .accessibilityIdentifier("settings-row-\(spec.id)")
    }
}

#Preview("Rows") {
    @Previewable @State var on = true
    ScrollView {
        VStack(alignment: .leading, spacing: 0) {
            SettingsGroupTitle(title: "LOOK AND FEEL")
            SettingsCard {
                SettingsActionRow(spec: SettingsCatalog.appearance, value: "Match iPhone") {}
                SettingsToggleRow(spec: SettingsCatalog.haptics, isOn: $on)
                SettingsActionRow(spec: SettingsCatalog.reset, destructive: true, showsChevron: false) {}
            }
        }
        .padding(16)
    }
    .themedScreen()
}
