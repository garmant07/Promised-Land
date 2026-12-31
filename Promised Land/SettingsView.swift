import SwiftUI
import SwiftData

/// UserDefaults keys for UI state that isn't reading progress.
enum StorageKeys {
    static let hasOnboarded = "hasOnboarded"
    static let celebrated = "celebratedLandmarks"
    static let hasOpenedReading = "hasOpenedReading"
    static let gardenSeenChapters = "gardenSeenChapters"
    static let islandProgressSeen = "islandProgressSeen"
    static let offerReflection = "offerReflection"
    static let ageGroup = "profile.ageGroup"
    static let playerName = "playerName"
    static let readingUnlocksApps = "settings.readingUnlocksApps"
    static let libraryRevealed = "libraryRevealed"
    static let journeyStopsSeen = "journeyStopsSeen"
    static let journeysCompleted = "journeysCompleted"
    /// Journey IDs whose Meet cards have been shown (a set, stored as an array).
    static let journeyMeetSeen = "journeys.meetSeen"
    static let throneRevealed = "throneRevealed"
    // Legacy key retained for the one-time Strict-mode migration.
    static let readingStrictness = "reading.strictness"
    static let readingStrictMode = ReadingStrictMode.key
    static let readingStrictModeMigrated = ReadingStrictMode.migrationKey
}

struct SettingsView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage(StorageKeys.hasOnboarded) private var hasOnboarded = false
    @AppStorage(ReaderSettings.theme) private var themeRaw = AppThemeChoice.system.rawValue
    @AppStorage(Haptics.settingsKey) private var hapticsEnabled = true

    @State private var confirmingReset = false
    @State private var editingCharacter = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SettingsGroupTitle(title: "LOOK AND FEEL").padding(.top, 4)
                    SettingsCard {
                        SettingsLinkRow(spec: SettingsCatalog.appearance, value: SettingsValues.theme(themeRaw)) {
                            AppAppearanceView()
                        }
                        SettingsToggleRow(spec: SettingsCatalog.haptics, isOn: $hapticsEnabled)
                    }
                    .onChange(of: hapticsEnabled) { _, _ in Haptics.settingsChanged() }

                    ReadingStrictnessSection()
                    JournalSettingsSection()
                    SettingsPreferencesSection(onEditCharacter: { editingCharacter = true })

                    SettingsGroupTitle(title: "HELP")
                    SettingsCard {
                        SettingsActionRow(spec: SettingsCatalog.welcome) {
                            hasOnboarded = false
                            dismiss()
                        }
                        SettingsLinkRow(spec: SettingsCatalog.about) { AboutView() }
                    }

                    SettingsGroupTitle(title: "START OVER")
                    SettingsCard {
                        SettingsActionRow(spec: SettingsCatalog.reset, destructive: true, showsChevron: false) {
                            confirmingReset = true
                        }
                    }
                    if let message { SettingsFootnote(text: message) }
                    SettingsFootnote(text: SettingsCatalog.versionFooter())

                    #if DEBUG
                    DebugToolsSection().padding(.top, 20)
                    #endif
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .themedScreen()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .frame(minHeight: 44)
                        .tint(theme.accent)
                }
            }
            .sheet(isPresented: $editingCharacter) { AvatarEditingFlowView { editingCharacter = false } }
            .alert("Reset all progress?", isPresented: $confirmingReset) {
                Button("Reset everything", role: .destructive) {
                    Haptics.play(.deleteConfirmed)
                    resetProgress()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Chapters read, quizzes and memorised verses will be cleared. This can't be undone.")
            }
        }
    }

    private func resetProgress() {
        context.resetAllProgress()
        AppPreferences.defaults.removeObject(forKey: StorageKeys.celebrated)
        AppPreferences.defaults.removeObject(forKey: StorageKeys.journeyStopsSeen)
        AppPreferences.defaults.removeObject(forKey: StorageKeys.journeysCompleted)
        JourneyMeetSeen.reset()
        AppPreferences.defaults.removeObject(forKey: StorageKeys.throneRevealed)
        message = "Progress cleared. A fresh start."
    }
}


#Preview {
    SettingsView()
        .modelContainer(PreviewData.container)
}
