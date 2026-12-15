import SwiftUI

/// The translation in use: the stored choice if it's available, otherwise the first that is.
struct TranslationChoice: DynamicProperty {
    @Environment(\.bibleService) private var service
    @AppStorage(StorageKeys.bibleTranslation) private var stored = BibleTranslation.asv.rawValue

    var current: BibleTranslation? { BibleTranslation.choose(stored: stored, available: service.translations) }
    var available: [BibleTranslation] { service.translations }
    func select(_ t: BibleTranslation) { stored = t.rawValue }
}

/// Built-in and API.Bible translations in the reader's toolbar.
struct TranslationMenu: View {
    private var choice = TranslationChoice()
    var readerTheme: ReaderTheme? = nil

    @State private var showingPicker = false
    @Environment(\.windowSize) private var windowSize

    var body: some View {
        Button { showingPicker = true } label: {
            Text(choice.current?.abbreviation ?? "ASV")
                .font(readerTheme == nil ? .footnote.weight(.bold) : ReaderFonts.ui(15, weight: .semibold))
                .padding(.horizontal, 10).frame(minWidth: 44, minHeight: 32)
                .background(readerTheme?.chip ?? Color.sand, in: Capsule())
        }
        .tint(readerTheme?.secondary ?? Color.primaryBrown)
        .accessibilityLabel("Translation, \(choice.current?.name ?? "ASV")")
        // iPad (wide windows): a popover pointing at the chip. iPhone and narrow windows: the sheet.
        .sheet(isPresented: Binding(get: { showingPicker && !WindowLayout.isWide(width: windowSize.width) }, set: { showingPicker = $0 })) {
            TranslationPickerView(theme: readerTheme ?? .cream)
        }
        .popover(isPresented: Binding(get: { showingPicker && WindowLayout.isWide(width: windowSize.width) }, set: { showingPicker = $0 })) {
            TranslationPickerView(theme: readerTheme ?? .cream)
                .frame(width: 400, height: 640)
                .presentationCompactAdaptation(.popover)
        }
    }
}

/// A chapter that couldn't load: why, Retry when it might help, and whatever else still works
/// (`actions`: "I read this in my own Bible", marking as read).
struct ChapterUnavailableView<Actions: View>: View {
    let title: String
    let error: BibleError
    var retry: () -> Void
    @ViewBuilder var actions: () -> Actions
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: error == .offline ? "wifi.slash" : "exclamationmark.circle")
                    .font(.system(size: 42, weight: .semibold)).foregroundStyle(theme.accent)
                    .frame(maxWidth: .infinity)
                Text(error == .offline ? "You're offline" : title)
                    .font(ReaderFonts.ui(36, weight: .black))
                    .foregroundStyle(theme.text).frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 10) {
                    Label(error.title, systemImage: error == .offline ? "wifi.slash" : "exclamationmark.circle")
                        .font(.headline)
                        .foregroundStyle(theme.text)
                    Text(error.message)
                        .foregroundStyle(theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if error.canRetry {
                        Button { retry() } label: { Label("Retry", systemImage: "arrow.clockwise") }
                            .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .cardStyle()
                actions()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(theme.page)
    }
}

/// Settings → Bible text: the translation, and what isn't on the API plan.
struct BibleTextSettingsSection: View {
    @Environment(\.bibleService) private var service
    private var choice = TranslationChoice()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bible text").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)
            Picker("Translation", selection: Binding(get: { choice.current ?? .asv }, set: { choice.select($0) })) {
                    ForEach(choice.available) { t in Text(t.abbreviation).tag(t) }
            }
            .pickerStyle(.segmented)
            if let current = choice.current {
                Text(current.isBuiltIn ? "\(current.name) · Built in · works offline" : current.name)
                    .font(.subheadline)
                    .foregroundStyle(Color.secondaryText)
            }
            if !service.unavailableTranslations.isEmpty {
                Text("\(service.unavailableTranslations.map(\.abbreviation).formatted(.list(type: .and))) · Coming soon.")
                    .font(.footnote)
                    .foregroundStyle(Color.secondaryText)
            }
            if service.isLive {
                Text("Online chapters load only when you open them. Recent chapters work offline; older saved copies may need the internet.")
                    .font(.footnote)
                    .foregroundStyle(Color.secondaryText)
            }
        }
        .cardStyle()
        .task { await service.prepare() }
    }
}

#if DEBUG
/// DEBUG: API.Bible calls this month against the plan's monthly limit (Settings → Developer).
struct APIUsageBadge: View {
    var usage = APIUsage.shared

    var body: some View {
        let calls = usage.calls()
        Text("API.Bible \(calls) / \(APIUsage.monthlyLimit.formatted()) this month · ESV search \(ESVSearchUsage.shared.calls) / 5,000 today")
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(calls < APIUsage.monthlyLimit * 8 / 10 ? Color.primaryBrown : Color(hex: ReaderTheme.cream.accentHex))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.cream, in: Capsule())
            .accessibilityHidden(true)
    }
}
#endif
