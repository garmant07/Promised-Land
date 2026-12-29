import SwiftUI
import SwiftData

/// Settings › YOU: edit the character, age group, and the "reading unlocks apps" idea (a stored
/// preference only; no app limits are applied and FamilyControls isn't used).
struct SettingsPreferencesSection: View {
    @AppStorage(StorageKeys.ageGroup) private var ageGroup = ""
    @AppStorage(StorageKeys.readingUnlocksApps) private var readingUnlocksApps = false
    let onEditCharacter: () -> Void

    var body: some View {
        SettingsGroupTitle(title: "YOU")
        SettingsCard {
            SettingsActionRow(spec: SettingsCatalog.editCharacter, action: onEditCharacter)
            AgeGroupRow(ageGroup: $ageGroup)
            SettingsToggleRow(spec: SettingsCatalog.readingUnlocksApps, isOn: $readingUnlocksApps)
        }
    }
}

/// Age group: the same options and key as before, picked from a menu.
private struct AgeGroupRow: View {
    @Binding var ageGroup: String

    var body: some View {
        Menu {
            Picker("Age group", selection: $ageGroup) {
                Text("Not set").tag("")
                ForEach(AgeGroup.allCases) { Text($0.rawValue).tag($0.rawValue) }
            }
        } label: {
            SettingsRowBody(spec: SettingsCatalog.ageGroup, value: SettingsValues.ageGroup(ageGroup), showsChevron: true)
        }
        .buttonStyle(SettingsRowButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("settings-row-ageGroup")
    }
}

/// The short values shown on the right of a row.
enum SettingsValues {
    static func ageGroup(_ stored: String) -> String { stored.isEmpty ? "Not set" : stored }
    static func theme(_ stored: String) -> String { (AppThemeChoice(rawValue: stored) ?? .system).title }
}

/// Settings › READING: the translation, and whether every chapter must end with an answer
/// (today's Strict mode, same key, off by default for everyone).
struct ReadingStrictnessSection: View {
    @Environment(\.bibleService) private var service
    @AppStorage(StorageKeys.readingStrictMode) private var strictMode = false
    private var choice = TranslationChoice()
    @State private var pickingTranslation = false

    var body: some View {
        SettingsGroupTitle(title: "READING")
        SettingsCard {
            SettingsActionRow(spec: SettingsCatalog.translation, value: choice.current?.abbreviation ?? "ASV") {
                pickingTranslation = true
            }
            SettingsToggleRow(spec: SettingsCatalog.answerQuestions, isOn: $strictMode)
        }
        .task { await service.prepare() }
        .sheet(isPresented: $pickingTranslation) { TranslationPickerSheet() }
    }
}

/// The translation list, in the theme of the screen that opened it.
private struct TranslationPickerSheet: View {
    @Environment(\.appTheme) private var theme
    var body: some View { TranslationPickerView(theme: theme) }
}

/// Settings › JOURNAL: the Face ID lock and iPhone search (they used to live on their own screen).
struct JournalSettingsSection: View {
    @Environment(\.appTheme) private var theme
    @AppStorage(JournalSpotlight.showInSearchKey) private var showInSearch = true
    @State private var lock = JournalLockState.shared
    @State private var message: String?

    var body: some View {
        SettingsGroupTitle(title: "JOURNAL")
        SettingsCard {
            SettingsToggleRow(spec: SettingsCatalog.journalLock, isOn: Binding(
                get: { lock.isEnabled },
                set: { wanted in
                    // Turning it on or off asks for Face ID first; the switch only moves if that works.
                    message = nil
                    Task {
                        let changed = await lock.setEnabled(wanted)
                        if !changed && wanted != lock.isEnabled {
                            message = "Couldn't confirm it was you, so the lock was left as it was."
                        }
                    }
                }))
                .disabled(!lock.isAvailable && !lock.isEnabled)
            SettingsToggleRow(spec: SettingsCatalog.journalSearch, isOn: $showInSearch)
        }
        if !lock.isAvailable && !lock.isEnabled {
            SettingsFootnote(text: SettingsCatalog.noPasscodeNote)
        }
        if let message {
            SettingsFootnote(text: message, color: theme.accent)
        }
        SettingsFootnote(text: SettingsCatalog.journalFooter)
    }
}

#if DEBUG
@Observable
final class DebugGrowthPlayback {
    var request: DebugGrowthRequest?
}

struct DebugGrowthControls {
    let bookIDs: [String]
    let playback: DebugGrowthPlayback
}

extension EnvironmentValues {
    @Entry var debugGrowthControls: DebugGrowthControls? = nil
}

/// DEBUG-only tools for testing the island and journeys.
struct DebugToolsSection: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @ProgressQuery private var progress: GameProgress
    @State private var confirmingWipe = false
    @State private var message: String?
    @AppStorage("debug.fpsOverlay") private var showsFPS = false
    @AppStorage("debug.apiOverlay") private var showsAPIUsage = true
    @AppStorage(SceneSystem.previewBookKey) private var previewSceneBook = ""
    @AppStorage(SceneSystem.previewStageKey) private var previewSceneStage = -1
    @Environment(\.debugGrowthControls) private var growthControls
    @State private var growthBookID = ""
    @State private var growthChapter = 1
    @Environment(\.bibleService) private var bible

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Developer").font(.serifTitle(.title3)).foregroundStyle(theme.text)
            Toggle("FPS overlay on the island", isOn: $showsFPS).tint(Color.olive).frame(minHeight: 44)
                .onChange(of: showsFPS) { _, enabled in PerfProbe.setEnabled(enabled) }
            Toggle("API.Bible usage in the reader", isOn: $showsAPIUsage).tint(Color.olive).frame(minHeight: 44)
            APIUsageBadge()
            Button("Export sprite bases") {
                SpriteBaseExporter.export()
                message = "Sprite bases exported to Documents/SpriteBases."
            }
            .buttonStyle(SoftButtonStyle())
            if let api = (bible as? APIBibleService) ?? (bible as? RoutedBibleService)?.api {
                Text(api.isLive ? "Key set · \(api.cache.count) chapters cached" : "No API key: built-in ASV available offline")
                    .font(.footnote).foregroundStyle(theme.secondary)
                Button("Clear cached Bible text") { api.cache.removeAll(); message = "Cached chapters cleared." }
                    .buttonStyle(SoftButtonStyle())
            }
            Picker("Preview scene", selection: $previewSceneBook) {
                Text("Off").tag("")
                ForEach(SceneSystem.bookIDs, id: \.self) { bookID in
                    Text(BibleCatalog.book(id: bookID)?.name ?? bookID).tag(bookID)
                }
            }
            .pickerStyle(.menu)
            if let book = BibleCatalog.book(id: previewSceneBook), SceneSystem.isSceneBook(book.id) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Stage \(previewSceneStage < 0 ? 0 : previewSceneStage) of \(book.chapterCount)")
                        .font(.footnote).foregroundStyle(theme.secondary)
                    Slider(value: Binding(get: {
                        Double(max(0, min(previewSceneStage, book.chapterCount)))
                    }, set: { previewSceneStage = Int($0.rounded()) }),
                           in: 0...Double(book.chapterCount), step: 1)
                }
            }
            if let growthControls, let firstBook = growthControls.bookIDs.first {
                growthPicker(growthControls, firstBook: firstBook)
            }
            Button("Rebuild world") { rebuildWorld() }.buttonStyle(SoftButtonStyle())
            Button("Add 10 random reads") { addRandomReads() }.buttonStyle(SoftButtonStyle())
            Button("Complete a journey") { completeJourney() }.buttonStyle(SoftButtonStyle())
            Button("Reset all data", role: .destructive) { confirmingWipe = true }.buttonStyle(SoftButtonStyle())
            if let message { Text(message).font(.footnote).foregroundStyle(theme.secondary) }
        }
        .cardStyle()
        .onAppear { updateScenePreview() }
        .onChange(of: previewSceneBook) { _, _ in updateScenePreview() }
        .onChange(of: previewSceneStage) { _, _ in updateScenePreview() }
        .confirmationDialog("Reset all data?", isPresented: $confirmingWipe, titleVisibility: .visible) {
            Button("Erase everything", role: .destructive) {
                Haptics.play(.deleteConfirmed)
                wipe()
            }
        } message: {
            Text("DEBUG only: every read, quiz, verse, journal entry, placement and setting is erased.")
        }
    }

    private func growthPicker(_ controls: DebugGrowthControls, firstBook: String) -> some View {
        let bookID = controls.bookIDs.contains(growthBookID) ? growthBookID : firstBook
        let chapterCount = BibleCatalog.book(id: bookID)?.chapterCount ?? 1
        return VStack(alignment: .leading, spacing: 4) {
            Text("Play growth").font(.headline).foregroundStyle(theme.text)
            Picker("Book", selection: Binding(get: { bookID }, set: {
                growthBookID = $0
                growthChapter = 1
            })) {
                ForEach(controls.bookIDs, id: \.self) { id in
                    Text(BibleCatalog.book(id: id)?.name ?? id).tag(id)
                }
            }
            Picker("Chapter", selection: $growthChapter) {
                ForEach(1...chapterCount, id: \.self) { chapter in
                    Text(chapter.formatted()).tag(chapter)
                }
            }
            Button("Play") {
                previewSceneBook = ""
                updateScenePreview()
                controls.playback.request = DebugGrowthRequest(bookID: bookID, chapter: min(growthChapter, chapterCount))
            }
            .buttonStyle(SoftButtonStyle())
        }
        .pickerStyle(.menu)
    }

    private func updateScenePreview() {
        guard !previewSceneBook.isEmpty,
              let layout = SceneSystem.layout(for: previewSceneBook) else {
            SceneSystem.previewBookID = nil
            SceneSystem.previewStage = nil
            return
        }
        previewSceneStage = max(0, min(previewSceneStage, layout.chapters))
        SceneSystem.previewBookID = previewSceneBook
        SceneSystem.previewStage = previewSceneStage
    }

    /// Forgets where things were placed, so the island lays itself out again from your reading.
    private func rebuildWorld() {
        try? context.delete(model: PlacedItem.self)
        try? context.save()
        for key in ["unlocks.seen", StorageKeys.gardenSeenChapters, StorageKeys.islandProgressSeen] {
            AppPreferences.defaults.removeObject(forKey: key)
        }
        message = "The island will lay itself out again."
    }

    private func addRandomReads() {
        for _ in 0..<10 {
            guard let book = BibleCatalog.books.randomElement() else { continue }
            context.recordRead(book.id, Int.random(in: 1...book.chapterCount))
        }
        message = "Added 10 random reads."
    }

    private func completeJourney() {
        guard let journey = CharacterJourneys.all.first(where: { !progress.journeyProgress($0).isComplete }) else {
            message = "Every journey is already complete."
            return
        }
        for chapter in journey.requiredChapters where !progress.isRead(chapter.book, chapter: chapter.chapter) {
            context.recordRead(chapter.book, chapter.chapter)
        }
        message = "Completed \(journey.title)."
    }

    private func wipe() {
        context.resetAllProgress()
        try? context.delete(model: JournalEntry.self)
        try? context.delete(model: PlacedItem.self)
        try? context.save()
        if AppPreferences.isUITest {
            AppPreferences.defaults.dictionaryRepresentation().keys.forEach { AppPreferences.defaults.removeObject(forKey: $0) }
        } else {
            if let domain = Bundle.main.bundleIdentifier { AppPreferences.defaults.removePersistentDomain(forName: domain) }
            AppPreferences.defaults.removePersistentDomain(forName: "PromisedLand.ReaderPosition")
        }
        AppPreferences.defaults.set(true, forKey: IslandBackfill.starterPlacementKey)
        message = "Everything was erased."
    }
}
#endif

#Preview {
    VStack {
        SettingsPreferencesSection(onEditCharacter: {})
        #if DEBUG
        DebugToolsSection()
        #endif
    }
    .padding()
    .modelContainer(PreviewData.container)
}

/// Appearance uses the same choice as both reader Aa panels.
struct AppAppearanceView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ReaderSettings.theme) private var themeRaw = AppThemeChoice.system.rawValue
    @AppStorage(Haptics.settingsKey) private var hapticsEnabled = true

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(theme.chip, in: Circle())
                }
                .accessibilityLabel("Back to Settings")
                Text("Appearance")
                    .font(.custom("BricolageGrotesque-ExtraBold", size: 22, relativeTo: .title2))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("THEME")
                        .font(.custom("BricolageGrotesque-ExtraBold", size: 12, relativeTo: .caption))
                        .tracking(1).foregroundStyle(theme.secondary)
                    LazyVGrid(columns: [GridItem(.flexible(), alignment: .top), GridItem(.flexible(), alignment: .top)],
                              alignment: .leading, spacing: 16) {
                        ForEach(AppThemeChoice.allCases) { choice in
                            AppThemeTile(choice: choice, selection: $themeRaw)
                        }
                    }
                    Text("Your theme colours the whole app. On the island, only the bars change; the island stays as it is.")
                        .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                        .foregroundStyle(theme.secondary)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("FEEL")
                            .font(.custom("BricolageGrotesque-ExtraBold", size: 12, relativeTo: .caption))
                            .tracking(1).foregroundStyle(theme.secondary)
                            .padding(.horizontal, 4)
                        Toggle(isOn: $hapticsEnabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Haptics")
                                    .font(.custom("BricolageGrotesque-SemiBold", size: 16, relativeTo: .body))
                                    .foregroundStyle(theme.text)
                                Text("Small taps when you select, save and finish")
                                    .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                                    .foregroundStyle(theme.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .toggleStyle(ReaderSwitchStyle())
                        .accessibilityLabel("Haptics")
                        .padding(.vertical, 14).padding(.horizontal, 16)
                        .background(theme.card, in: RoundedRectangle(cornerRadius: 20))
                        .onChange(of: hapticsEnabled) { _, _ in Haptics.settingsChanged() }
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal, 20)
                .padding(.top, 26)
                .padding(.bottom, 20)
            }
        }
        .background(theme.page.ignoresSafeArea())
        .foregroundStyle(theme.text)
        .tint(theme.text)
        .toolbar(.hidden, for: .navigationBar)
        .toolbarBackground(theme.page, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(theme.colorScheme, for: .navigationBar)
        .environment(\.colorScheme, theme.colorScheme)
        .modifier(ReaderAppearanceScheme())
    }
}

/// A split Cream/Night preview for the system choice; compact variants fit the existing Aa panels.
struct AppThemeTile: View {
    let choice: AppThemeChoice
    @Binding var selection: String
    var compact = false
    var compactHeight: CGFloat = 48
    @Environment(\.appTheme) private var theme

    private var sample: ReaderTheme { choice.resolved(for: .light) }
    private var selected: Bool { selection == choice.rawValue }

    var body: some View {
        Button { selection = choice.rawValue } label: {
            VStack(alignment: .leading, spacing: 8) {
                preview
                    .accessibilityHidden(true)
                    .frame(height: compact ? compactHeight : 96)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(selected ? theme.accent : theme.line, lineWidth: selected ? 3 : 1)
                    }
                    .overlay(alignment: .topTrailing) {
                        if selected && !compact {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .heavy))
                                .foregroundStyle(theme.page)
                                .frame(width: 24, height: 24)
                                .background(theme.accent, in: Circle())
                                .padding(8)
                        }
                    }
                if !compact {
                    Text(choice.title)
                        .font(.custom("BricolageGrotesque-ExtraBold", size: 15, relativeTo: .subheadline))
                        .foregroundStyle(theme.text)
                    if choice == .system {
                        Text("Cream by day, Night when your iPhone is dark")
                            .font(.custom("BricolageGrotesque-Regular", size: 12, relativeTo: .caption))
                            .foregroundStyle(theme.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(choice.title)
        .accessibilityValue(selected ? "Selected" : "")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var preview: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                sample.page
                if choice == .system {
                    Path { path in
                        path.move(to: CGPoint(x: geometry.size.width, y: 0))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: geometry.size.height))
                        path.addLine(to: CGPoint(x: 0, y: geometry.size.height))
                        path.closeSubpath()
                    }.fill(ReaderTheme.night.page)
                    Text("Aa").font(ReaderFonts.ui(compact ? 14 : 20, weight: .black))
                        .foregroundStyle(ReaderTheme.cream.accent).padding(compact ? 6 : 14)
                    Text("Aa").font(ReaderFonts.ui(compact ? 14 : 20, weight: .black))
                        .foregroundStyle(ReaderTheme.night.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(compact ? 6 : 14)
                    if !compact {
                        Image(systemName: "circle.lefthalf.filled")
                            .font(.system(size: 18)).foregroundStyle(ReaderTheme.night.text)
                            .frame(maxWidth: .infinity, alignment: .trailing).padding(18)
                    }
                } else if compact {
                    Text(choice.title).font(ReaderFonts.ui(14, weight: .bold))
                        .foregroundStyle(sample.text)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .minimumScaleFactor(0.8)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Aa").font(ReaderFonts.ui(20, weight: .black))
                            .foregroundStyle(sample.accent).padding(.bottom, 4)
                        ForEach(0..<3) { index in
                            Capsule().fill(sample.text.opacity(index == 2 ? 0.5 : 0.8))
                                .frame(width: max(0, geometry.size.width - [40.0, 60.0, 50.0][index]), height: 6)
                        }
                    }.padding(14)
                }
            }
        }
    }
}

#Preview("Appearance") {
    NavigationStack { AppAppearanceView() }
}
