import AppIntents

/// Where Siri and Shortcuts leave a route for the app root to pick up.
/// The intent can run before any window exists (cold launch from Siri), so the route
/// waits here until `AppLinksModifier` takes it. The same route code as links and
/// widgets then runs: it closes open sheets first and respects onboarding and the journal lock.
@Observable
final class AppLinkInbox {
    static let shared = AppLinkInbox()

    private(set) var pending: AppLink?

    func deliver(_ link: AppLink) { pending = link }

    /// Returns the waiting route and clears it, so only one window handles it.
    func take() -> AppLink? {
        defer { pending = nil }
        return pending
    }
}

/// Opens the app on whatever the Library's Continue card would show right now.
struct ContinueReadingIntent: AppIntent {
    static let title: LocalizedStringResource = "Continue my reading"
    static let description = IntentDescription("Opens your next chapter in Promised Land.")
    static let supportedModes: IntentModes = .foreground

    @MainActor
    func perform() async throws -> some IntentResult {
        AppLinkInbox.shared.deliver(.continueReading)
        return .result()
    }
}

/// Opens a new journal page. The journal lock still applies.
struct NewJournalEntryIntent: AppIntent {
    static let title: LocalizedStringResource = "New journal entry"
    static let description = IntentDescription("Starts a new journal page in Promised Land.")
    static let supportedModes: IntentModes = .foreground

    @MainActor
    func perform() async throws -> some IntentResult {
        AppLinkInbox.shared.deliver(.newJournalEntry)
        return .result()
    }
}

/// Shows both shortcuts in Spotlight, Shortcuts and the Action button list.
/// Nothing here reads or speaks journal text or Bible text.
struct PromisedLandShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ContinueReadingIntent(),
            phrases: [
                "Continue my reading in \(.applicationName)",
                "Keep reading in \(.applicationName)"
            ],
            shortTitle: "Continue reading",
            systemImageName: "book.fill"
        )
        AppShortcut(
            intent: NewJournalEntryIntent(),
            phrases: [
                "New journal entry in \(.applicationName)",
                "Write in my \(.applicationName) journal"
            ],
            shortTitle: "New journal entry",
            systemImageName: "square.and.pencil"
        )
    }
}
