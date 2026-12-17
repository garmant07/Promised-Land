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
    @AppStorage(StorageKeys.playerName) private var playerName = ""

    @State private var confirmingReset = false
    @State private var editingCharacter = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    NavigationLink { AppAppearanceView() } label: {
                        Label("Appearance", systemImage: "circle.lefthalf.filled")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(SoftButtonStyle())

                    section("Your journey") {
                        if !playerName.isEmpty {
                            Text(playerName)
                                .font(.serifTitle(.title2))
                                .foregroundStyle(theme.text)
                                .accessibilityLabel("Your name: \(playerName)")
                        }
                        Button("Edit your character") { editingCharacter = true }
                            .buttonStyle(SoftButtonStyle())
                        Button("Show the welcome again") {
                            hasOnboarded = false
                            dismiss()
                        }
                        .buttonStyle(SoftButtonStyle())
                        Button("Reset all progress", role: .destructive) { confirmingReset = true }
                            .buttonStyle(SoftButtonStyle())
                        if let message {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(theme.secondary)
                        }
                    }

                    SettingsPreferencesSection()

                    ReadingStrictnessSection()

                    BibleTextSettingsSection()

                    section("Reflection & journal") {
                        Label("Your journal is private. Entries are stored only on this device and are never uploaded or shared.",
                              systemImage: "lock.fill")
                            .font(.subheadline)
                            .foregroundStyle(theme.secondary)
                        NavigationLink { JournalPrivacyView() } label: {
                            HStack {
                                Text("Journal privacy").foregroundStyle(theme.text)
                                Spacer()
                                Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(theme.secondary)
                            }
                            .frame(minHeight: 44)
                        }
                        .accessibilityIdentifier("settings-journal-privacy")
                    }

                    #if DEBUG
                    DebugToolsSection()
                    #endif

                    section("About") {
                        Text("ASV, KJV and BSB are built in and work offline. ESV comes from Crossway; NIV, NLT and CSB come from API.Bible.")
                            .foregroundStyle(theme.secondary)
                        BibleTranslationNoticesView()
                        Text("Only Bible text is downloaded. Your reading, island and journal stay on this device, with no account, and everything else works offline. Your journal is private: it never leaves your phone. \"Reset all progress\" clears reading only; journal entries are kept.")
                            .foregroundStyle(theme.secondary)
                        Text("Reader typefaces: Literata and Bricolage Grotesque, licensed under the SIL Open Font License 1.1. Licence files are included with the app.")
                            .foregroundStyle(theme.secondary)
                    }
                }
                .padding(16)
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
            .confirmationDialog("Reset all progress?", isPresented: $confirmingReset, titleVisibility: .visible) {
                Button("Reset everything", role: .destructive) {
                    Haptics.play(.deleteConfirmed)
                    resetProgress()
                }
            } message: {
                Text("Chapters read, quizzes and memorised verses will be cleared. This can't be undone.")
            }
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.serifTitle(.title3))
                .foregroundStyle(theme.text)
            content()
        }
        .cardStyle()
    }

    private func resetProgress() {
        context.resetAllProgress()
        AppPreferences.defaults.removeObject(forKey: StorageKeys.celebrated)
        AppPreferences.defaults.removeObject(forKey: StorageKeys.journeyStopsSeen)
        AppPreferences.defaults.removeObject(forKey: StorageKeys.journeysCompleted)
        AppPreferences.defaults.removeObject(forKey: StorageKeys.throneRevealed)
        message = "Progress cleared. A fresh start."
    }
}


#Preview {
    SettingsView()
        .modelContainer(PreviewData.container)
}
