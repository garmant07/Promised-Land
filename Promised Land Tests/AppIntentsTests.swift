import Testing
import AppIntents
@testable import Promised_Land

/// The intents only hand a route to the app root; these tests call `perform()` and read the inbox,
/// not the UI. The root then uses the same route as links and widgets.
@MainActor
struct AppIntentsTests {
    @Test("Continue my reading leaves the continue route")
    func continueRoute() async throws {
        _ = AppLinkInbox.shared.take()
        _ = try await ContinueReadingIntent().perform()
        #expect(AppLinkInbox.shared.take() == .continueReading)
        #expect(AppLinkInbox.shared.pending == nil)
    }

    @Test("New journal entry leaves the journal route")
    func journalRoute() async throws {
        _ = AppLinkInbox.shared.take()
        _ = try await NewJournalEntryIntent().perform()
        #expect(AppLinkInbox.shared.take() == .newJournalEntry)
    }

    @Test("A second route replaces an unclaimed first one")
    func latestWins() {
        _ = AppLinkInbox.shared.take()
        AppLinkInbox.shared.deliver(.continueReading)
        AppLinkInbox.shared.deliver(.newJournalEntry)
        #expect(AppLinkInbox.shared.take() == .newJournalEntry)
        #expect(AppLinkInbox.shared.take() == nil)
    }

    @Test("The provider lists both shortcuts")
    func providerListsBoth() {
        let shortcuts = PromisedLandShortcuts.appShortcuts
        #expect(shortcuts.count == 2)
    }

    @Test("Intents open the app")
    func foreground() {
        #expect(ContinueReadingIntent.supportedModes.contains(.foreground))
        #expect(NewJournalEntryIntent.supportedModes.contains(.foreground))
    }
}
