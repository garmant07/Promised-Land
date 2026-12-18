import Foundation
import SwiftData
import Testing
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct SettingsScreenTests {
    @Test("Settings has the six groups, in order, with every row's label and explanation")
    func catalogOrder() {
        let summary = SettingsCatalog.groups.map { ($0.title, $0.rows.map(\.label)) }
        #expect(summary.map(\.0) == ["LOOK AND FEEL", "READING", "JOURNAL", "YOU", "HELP", "START OVER"])
        #expect(summary.map(\.1) == [
            ["Appearance", "Haptics"],
            ["Bible translation", "Always answer chapter questions"],
            ["Lock journal with Face ID", "Show in iPhone search"],
            ["Edit your character", "Age group", "Reading unlocks apps"],
            ["Show the welcome again", "About Promised Land"],
            ["Reset reading progress"],
        ])
        let rows = SettingsCatalog.groups.flatMap(\.rows)
        #expect(rows.count == 12)
        #expect(rows.allSatisfy { !$0.detail.isEmpty && !$0.symbol.isEmpty })
        #expect(Set(rows.map(\.id)).count == rows.count)
        #expect(SettingsCatalog.journalSearch.detail == "Find entries by title or by words inside them. Hidden while locked.")
        #expect(SettingsCatalog.reset.detail == "Clears chapters read, quizzes and memorised verses. Your journal is kept.")
        #expect(SettingsCatalog.readingUnlocksApps.detail == "Coming later. Nothing is limited yet.")
    }

    @Test("The removed Journal privacy screen leaves no row behind")
    func noPrivacyRow() {
        let labels = SettingsCatalog.groups.flatMap(\.rows).map(\.label)
        #expect(!labels.contains("Journal privacy"))
        #expect(!labels.contains("Strict mode"))
    }

    @Test("The footer uses the real version")
    func footer() {
        #expect(SettingsCatalog.versionFooter(version: "2.3")
                == "Promised Land 2.3 · Your reading, island and journal stay on this iPhone.")
        #expect(!AppInfo.version.isEmpty)
    }

    @Test("Row values: theme names and age group")
    func values() {
        #expect(SettingsValues.theme("system") == "Match iPhone")
        #expect(SettingsValues.theme("clay") == "Clay")
        #expect(SettingsValues.theme("nonsense") == "Match iPhone")
        #expect(SettingsValues.ageGroup("") == "Not set")
        #expect(SettingsValues.ageGroup(AgeGroup.teen.rawValue) == "13–17")
    }

    @Test("Always answer chapter questions is the same Strict mode key, off by default, with no Kids override")
    func strictKey() {
        #expect(StorageKeys.readingStrictMode == "reading.strictMode")
        let defaults = UserDefaults(suiteName: "SettingsScreenTests.strict")!
        defaults.removePersistentDomain(forName: "SettingsScreenTests.strict")
        defaults.set(AgeGroup.under13.rawValue, forKey: StorageKeys.ageGroup)
        #expect(!ReadingStrictMode.isStrict(defaults: defaults))
        defaults.set(true, forKey: StorageKeys.readingStrictMode)
        #expect(ReadingStrictMode.isStrict(defaults: defaults))
        defaults.removePersistentDomain(forName: "SettingsScreenTests.strict")
    }

    @Test("The Haptics row and the Appearance switch use one key")
    func hapticsKey() {
        #expect(Haptics.settingsKey == "settings.haptics")
    }

    @Test("Reset clears reading and keeps the journal")
    func resetKeepsJournal() throws {
        let container = try ModelContainer(for: Schema(AppSchema.models), configurations:
            ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
        let context = container.mainContext
        context.recordRead("GEN", 1)
        context.insert(JournalEntry(bookID: "GEN", chapter: 1, text: "Kept"))
        try context.save()
        context.resetAllProgress()
        #expect(try context.fetch(FetchDescriptor<ChapterRead>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<JournalEntry>()).count == 1)
    }

    @Test("About shows a notice for every online translation")
    func aboutNotices() {
        #expect(!TranslationCatalog.online.isEmpty)
        #expect(TranslationCatalog.online.allSatisfy { !$0.chapterNotice.isEmpty })
        _ = AboutView()
    }
}
