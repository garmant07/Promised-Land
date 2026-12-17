import SwiftUI
import SwiftData
import CoreSpotlight
import UniformTypeIdentifiers

/// Spotlight displays the title (or first line) and reference; text and quote are searchable content only.
struct JournalSpotlightItem: Equatable {
    let id: String
    let title: String
    let reference: String?
    let textContent: String
}

/// The part of Core Spotlight the journal uses. Tests replace it with a fake.
protocol JournalSpotlightIndexing {
    func index(_ items: [JournalSpotlightItem]) async
    func remove(ids: [String]) async
    func removeAll() async
}

struct CoreSpotlightJournalIndexer: JournalSpotlightIndexing {
    static let domain = "journal"

    static func searchableItem(for item: JournalSpotlightItem) -> CSSearchableItem {
        let attributes = CSSearchableItemAttributeSet(contentType: .item)
        attributes.title = item.title
        // Keep the visible subtitle to the reference; full words belong only in searchable content.
        attributes.contentDescription = item.reference
        attributes.textContent = item.textContent
        let searchable = CSSearchableItem(uniqueIdentifier: item.id, domainIdentifier: Self.domain,
                                          attributeSet: attributes)
        searchable.expirationDate = .distantFuture
        return searchable
    }

    func index(_ items: [JournalSpotlightItem]) async {
        guard !items.isEmpty else { return }
        try? await CSSearchableIndex.default().indexSearchableItems(items.map(Self.searchableItem))
    }

    func remove(ids: [String]) async {
        guard !ids.isEmpty else { return }
        try? await CSSearchableIndex.default().deleteSearchableItems(withIdentifiers: ids)
    }

    func removeAll() async {
        try? await CSSearchableIndex.default().deleteSearchableItems(withDomainIdentifiers: [Self.domain])
    }
}

/// Keeps the Spotlight index in step with the journal. It remembers what it indexed this launch and only
/// sends the difference after that.
@MainActor
final class JournalSpotlight {
    static let showInSearchKey = "journal.showInSearch"
    static let shared = JournalSpotlight()

    var indexer: JournalSpotlightIndexing
    private var indexed: [String: JournalSpotlightItem] = [:]
    /// Until the first sync of a launch, the index may hold items from last time.
    private var primed = false

    init(indexer: JournalSpotlightIndexing? = nil) { self.indexer = indexer ?? Self.defaultIndexer() }

    private static func defaultIndexer() -> JournalSpotlightIndexing {
        // The throwaway UI-test store must never fill the Simulator's real search index.
        AppPreferences.isUITest ? DiscardingJournalIndexer() : CoreSpotlightJournalIndexer()
    }

    static func item(for entry: JournalEntry) -> JournalSpotlightItem {
        let title = JournalStore.entryTitle(entry)
        return JournalSpotlightItem(id: entry.id.uuidString,
                                    title: title.count > 120 ? String(title.prefix(120)) + "…" : title,
                                    reference: JournalStore.entryReference(entry),
                                    textContent: [entry.text, entry.quote].compactMap { $0 }.joined(separator: "\n"))
    }

    /// `allowed` is false while "Show in iPhone search" is off or the Face ID lock is on: then nothing is indexed.
    func sync(in context: ModelContext, allowed: Bool) async {
        guard allowed else {
            // Clear once on the way to "not allowed" (and once per launch, in case last time left items behind).
            guard lastAllowed != false else { return }
            lastAllowed = false
            indexed = [:]
            primed = false
            await indexer.removeAll()
            return
        }
        lastAllowed = true
        let entries = (try? context.fetch(FetchDescriptor<JournalEntry>())) ?? []
        let current = Dictionary(entries.filter { !$0.isDeleted }.map { entry in
            let item = Self.item(for: entry)
            return (item.id, item)
        }, uniquingKeysWith: { first, _ in first })
        if !primed {
            await indexer.removeAll()
            indexed = [:]
            primed = true
        }
        let changed = current.values.filter { indexed[$0.id] != $0 }
        let gone = indexed.keys.filter { current[$0] == nil }
        indexed = current
        await indexer.remove(ids: Array(gone))
        await indexer.index(Array(changed))
    }

    private var lastAllowed: Bool?
}

struct DiscardingJournalIndexer: JournalSpotlightIndexing {
    func index(_ items: [JournalSpotlightItem]) async {}
    func remove(ids: [String]) async {}
    func removeAll() async {}
}

// MARK: - App wiring

/// What opening a Spotlight result asks the app to show.
struct JournalSpotlightRoute: Identifiable {
    let id = UUID()
    let entryID: UUID
}

/// Re-indexes on save, edit, move, delete and setting changes, and opens an entry when a result is tapped.
/// If the journal is locked, the editor shows the lock screen first.
private struct JournalSpotlightModifier: ViewModifier {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(JournalSpotlight.showInSearchKey) private var showInSearch = true
    @State private var route: JournalSpotlightRoute?
    private var lock: JournalLockState { .shared }

    private var allowed: Bool { showInSearch && !lock.isEnabled }

    /// If a sheet is already open (the reader's notes, an editor, Settings), close it first. Editors save
    /// themselves as they disappear, so nothing is lost. Then show the entry.
    private func openEntry(_ id: UUID) {
        route = nil
        let root = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first(where: \.isKeyWindow)?.rootViewController
        if let root, root.presentedViewController != nil {
            root.dismiss(animated: false) { route = JournalSpotlightRoute(entryID: id) }
        } else {
            route = JournalSpotlightRoute(entryID: id)
        }
    }

    func body(content: Content) -> some View {
        content
            .task(id: allowed) { await JournalSpotlight.shared.sync(in: context, allowed: allowed) }
            .task {
                // Any save in the journal can change a title or reference; wait a moment so typing doesn't re-index each save.
                for await _ in NotificationCenter.default.notifications(named: ModelContext.didSave) {
                    try? await Task.sleep(for: .milliseconds(600))
                    await JournalSpotlight.shared.sync(in: context, allowed: allowed)
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { lock.lockForBackground() }
                if phase == .active { Task { await JournalSpotlight.shared.sync(in: context, allowed: allowed) } }
            }
            .onContinueUserActivity(CSSearchableItemActionType) { activity in
                guard let identifier = activity.userInfo?[CSSearchableItemActivityIdentifier] as? String,
                      let id = UUID(uuidString: identifier) else { return }
                openEntry(id)
            }
            .sheet(item: $route) { route in
                JournalSpotlightEntry(entryID: route.entryID)
            }
    }
}

extension View {
    func journalSpotlight() -> some View { modifier(JournalSpotlightModifier()) }
}

/// Opens one entry from Spotlight in the normal editor (which is behind the journal lock).
private struct JournalSpotlightEntry: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let entryID: UUID

    var body: some View {
        let entry = try? context.fetch(FetchDescriptor<JournalEntry>(
            predicate: #Predicate { $0.id == entryID })).first
        if let entry {
            JournalEditor(entry: entry, bookID: entry.bookID)
        } else {
            // The entry was deleted after Spotlight listed it.
            ContentUnavailableView("That entry is gone", systemImage: "book.closed",
                                   description: Text("It was deleted from your journal."))
                .overlay(alignment: .topTrailing) { Button("Done") { dismiss() }.padding() }
        }
    }
}
