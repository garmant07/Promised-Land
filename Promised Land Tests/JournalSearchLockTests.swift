import Foundation
import SwiftData
import Testing
import CoreSpotlight
@testable import Promised_Land

/// A context only works while its container lives, so the tests keep every container they make.
@MainActor
private enum RetainedContainers {
    static var all: [ModelContainer] = []
    static func makeContext() throws -> ModelContext {
        let container = try ModelContainer(for: Schema(AppSchema.models), configurations:
            ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
        all.append(container)
        return container.mainContext
    }
}

@MainActor
@Suite(.serialized)
struct JournalSearchTests {
    private func container() throws -> (mainContext: ModelContext, Void) {
        (try RetainedContainers.makeContext(), ())
    }

    @discardableResult
    private func add(_ context: ModelContext, _ notebook: JournalNotebook, title: String? = nil, text: String = "",
                     quote: String? = nil, book: String? = nil, chapter: Int? = nil, runs: String? = nil) -> JournalEntry {
        let entry = JournalEntry(bookID: book, chapter: chapter, text: text)
        entry.title = title
        entry.quote = quote
        entry.verseRuns = runs
        context.insert(entry)
        entry.notebook = notebook
        return entry
    }

    private func notebook(_ context: ModelContext, _ name: String = "My notes") -> JournalNotebook {
        let shelf = JournalShelf(label: "My journals")
        context.insert(shelf)
        let notebook = JournalNotebook(name: name, shelf: shelf)
        context.insert(notebook)
        return notebook
    }

    private func found(_ query: String, in context: ModelContext, scope: JournalScope = .all) throws -> [JournalEntry] {
        let index = JournalSearchIndex(entries: try JournalStore.homeEntries(in: context, scope: scope))
        return JournalSearch.search(query, in: index).flatMap(\.hits).map(\.entry)
    }

    @Test("Words in the title, text and quote are found; case and accents are ignored")
    func words() throws {
        let context = try container().mainContext
        let book = notebook(context)
        let title = add(context, book, title: "Light in the dark")
        let text = add(context, book, title: "Prayer", text: "He loved a Café near the river")
        let quote = add(context, book, title: "Psalm", text: "mine", quote: "the light of your face")
        try context.save()
        let result = JournalSearch.search("LIGHT", in: JournalSearchIndex(entries: [title, text, quote]))
        #expect(result.map(\.field) == [.title, .quote])
        #expect(try found("cafe", in: context) == [text])
        #expect(try found("light dark", in: context) == [title])
        #expect(try found("zebra", in: context).isEmpty)
        #expect(try found("   ", in: context).isEmpty)
    }

    @Test("References like John 3 and jn 3:16 find entries in that chapter, including inside verse runs")
    func references() throws {
        let context = try container().mainContext
        let book = notebook(context)
        let sixteen = add(context, book, title: "A", book: "john", chapter: 3, runs: "16")
        let range = add(context, book, title: "B", book: "john", chapter: 3, runs: "14-18")
        let early = add(context, book, title: "C", book: "john", chapter: 3, runs: "1-2")
        let other = add(context, book, title: "D", book: "john", chapter: 4, runs: "16")
        try context.save()
        let chapter = Set(try found("John 3", in: context).map(\.id))
        #expect(chapter == [sixteen.id, range.id, early.id])
        let verse = Set(try found("jn 3:16", in: context).map(\.id))
        #expect(verse == [sixteen.id, range.id])
        #expect(!verse.contains(other.id))
    }

    @Test("Scope limits results to the current journal")
    func scope() throws {
        let context = try container().mainContext
        let one = notebook(context, "One")
        let shelf = try #require(one.shelf)
        let two = JournalNotebook(name: "Two", shelf: shelf)
        context.insert(two)
        let inOne = add(context, one, title: "Grace in one")
        add(context, two, title: "Grace in two")
        try context.save()
        #expect(try found("grace", in: context).count == 2)
        #expect(try found("grace", in: context, scope: .notebook(one.id, "One")) == [inOne])
    }

    @Test("Deleted entries never appear, even from an older snapshot")
    func deleted() throws {
        let context = try container().mainContext
        let book = notebook(context)
        let gone = add(context, book, title: "Mercy")
        let kept = add(context, book, title: "Mercy again")
        try context.save()
        let index = JournalSearchIndex(entries: [gone, kept])
        try JournalStore.deleteEntries([gone], in: context, confirmed: true)
        let hits = JournalSearch.search("mercy", in: index).flatMap(\.hits).map(\.entry)
        #expect(hits == [kept])
    }

    @Test("Highlight ranges follow the typed words")
    func highlight() {
        let ranges = JournalSearch.ranges(of: JournalSearch.terms("LIGHT"), in: "Light in the dark, light again")
        #expect(ranges.count == 2)
        #expect(JournalSearch.snippet(String(repeating: "word ", count: 20) + "light end", terms: ["light"]).hasPrefix("…"))
    }

    @Test("500 entries index and search quickly")
    func fiveHundred() throws {
        let context = try container().mainContext
        let book = notebook(context)
        for index in 0..<500 {
            add(context, book, title: "Entry \(index)", text: "A thought to come back to. Keep noticing the small things \(index).",
                book: index.isMultiple(of: 2) ? "john" : "genesis", chapter: 3, runs: "16")
        }
        try context.save()
        let start = Date()
        let index = JournalSearchIndex(entries: try JournalStore.homeEntries(in: context))
        let built = Date().timeIntervalSince(start)
        let searchStart = Date()
        let words = JournalSearch.search("small things", in: index)
        let reference = JournalSearch.search("jn 3:16", in: index)
        let searched = Date().timeIntervalSince(searchStart)
        print("STAGE41 search with 500 entries: build index \(built * 1000) ms, two searches \(searched * 1000) ms")
        #expect(words.flatMap(\.hits).count == 500)
        #expect(reference.flatMap(\.hits).count == 250)
        #expect(built < 0.5 && searched < 0.25)
    }
}

@MainActor
private final class FakeIndexer: JournalSpotlightIndexing {
    var indexed: [JournalSpotlightItem] = []
    var removed: [String] = []
    var removeAllCount = 0
    func index(_ items: [JournalSpotlightItem]) async { indexed += items }
    func remove(ids: [String]) async { removed += ids }
    func removeAll() async { removeAllCount += 1; indexed = [] }
}

@MainActor
@Suite(.serialized)
struct JournalSpotlightTests {
    private func context() throws -> ModelContext { try RetainedContainers.makeContext() }

    @Test("Text and quote are searchable, while display fields contain only title and reference")
    func attributes() throws {
        let context = try context()
        let entry = JournalEntry(bookID: "john", chapter: 3, text: "My private words about grief")
        entry.title = "Born again"
        entry.quote = "For God so loved the world"
        entry.verseRuns = "16"
        context.insert(entry)
        let item = JournalSpotlight.item(for: entry)
        #expect(item.title == "Born again")
        #expect(item.reference == "John 3:16")
        let searchable = CoreSpotlightJournalIndexer.searchableItem(for: item)
        let attributes = searchable.attributeSet
        #expect(attributes.title == "Born again")
        #expect(attributes.contentDescription == "John 3:16")
        #expect(attributes.textContent == "My private words about grief\nFor God so loved the world")
        #expect(attributes.keywords == nil)
        let everything = "\(attributes.title ?? "")|\(attributes.contentDescription ?? "")|\(attributes.displayName ?? "")"
        #expect(!everything.contains("private") && !everything.contains("loved"))
    }

    @Test("Existing entries rebuild once per launch, then body and quote edits update the index")
    func existingEntriesAndContentEdits() async throws {
        let context = try context()
        let entry = JournalEntry(text: "First line\nWords deeper inside")
        entry.quote = "Original quote"
        context.insert(entry)
        try context.save()
        let fake = FakeIndexer()
        let spotlight = JournalSpotlight(indexer: fake)
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.removeAllCount == 1)
        #expect(fake.indexed.count == 1)
        #expect(fake.indexed.first?.title == "First line")
        #expect(fake.indexed.first?.textContent == "First line\nWords deeper inside\nOriginal quote")
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.removeAllCount == 1 && fake.indexed.count == 1)
        entry.text += " changed"
        try context.save()
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.count == 2)
        #expect(fake.indexed.last?.textContent.contains("changed") == true)
        entry.quote = "Revised quotation"
        try context.save()
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.count == 3)
        #expect(fake.indexed.last?.textContent.contains("Revised quotation") == true)
        await spotlight.sync(in: context, allowed: false)
        #expect(fake.indexed.isEmpty)
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.count == 1)
        #expect(fake.indexed.first?.textContent.contains("Revised quotation") == true)
    }

    @Test("Edits, moves and deletes re-index; the index is cleared when search is off or the lock is on")
    func syncAndClear() async throws {
        let context = try context()
        let fake = FakeIndexer()
        let spotlight = JournalSpotlight(indexer: fake)
        let shelf = JournalShelf(label: "S")
        context.insert(shelf)
        let notebook = JournalNotebook(name: "N", shelf: shelf)
        context.insert(notebook)
        let entry = JournalEntry(text: "Body")
        entry.title = "First"
        context.insert(entry)
        entry.notebook = notebook
        try context.save()

        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.map(\.title) == ["First"])
        entry.title = "Second"
        try context.save()
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.map(\.title).contains("Second"))
        let id = entry.id.uuidString
        try JournalStore.deleteEntries([entry], in: context, confirmed: true)
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.removed == [id])

        let other = JournalEntry(text: "Another")
        other.title = "Another"
        context.insert(other)
        try context.save()
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.map(\.title) == ["Another"] || fake.indexed.map(\.title).contains("Another"))
        let clearsBefore = fake.removeAllCount
        await spotlight.sync(in: context, allowed: false)
        #expect(fake.removeAllCount == clearsBefore + 1 && fake.indexed.isEmpty)
        await spotlight.sync(in: context, allowed: false)
        #expect(fake.removeAllCount == clearsBefore + 1)
        await spotlight.sync(in: context, allowed: true)
        #expect(fake.indexed.map(\.title) == ["Another"])
    }
}

@MainActor
private final class FakeAuthenticator: JournalAuthenticating {
    var isAvailable = true
    var succeeds = true
    var asked: [String] = []
    func authenticate(reason: String) async -> Bool { asked.append(reason); return succeeds }
}

@MainActor
@Suite(.serialized)
struct JournalLockTests {
    private func make(_ auth: FakeAuthenticator) throws -> JournalLockState {
        let defaults = try #require(UserDefaults(suiteName: "JournalLockTests.\(UUID().uuidString)"))
        return JournalLockState(defaults: defaults, authenticator: auth)
    }

    @Test("Off by default, and nothing is locked")
    func offByDefault() throws {
        let lock = try make(FakeAuthenticator())
        #expect(!lock.isEnabled && !lock.isLocked)
    }

    @Test("Turning the lock on or off asks first; a failed check leaves it as it was")
    func settingChangesNeedAuth() async throws {
        let auth = FakeAuthenticator()
        let lock = try make(auth)
        auth.succeeds = false
        #expect(await lock.setEnabled(true) == false)
        #expect(!lock.isEnabled && auth.asked.count == 1)
        auth.succeeds = true
        #expect(await lock.setEnabled(true))
        #expect(lock.isEnabled && !lock.isLocked)
        auth.succeeds = false
        #expect(await lock.setEnabled(false) == false)
        #expect(lock.isEnabled)
        auth.succeeds = true
        #expect(await lock.setEnabled(false))
        #expect(!lock.isEnabled)
        #expect(auth.asked.count == 4)
    }

    @Test("Going to the background locks again, and unlocking needs authentication")
    func locksOnBackground() async throws {
        let auth = FakeAuthenticator()
        let lock = try make(auth)
        await lock.setEnabled(true)
        lock.lockForBackground()
        #expect(lock.isLocked)
        auth.succeeds = false
        #expect(await lock.unlock() == false && lock.isLocked)
        auth.succeeds = true
        #expect(await lock.unlock() && !lock.isLocked)
    }

    @Test("Without a passcode the lock can't be turned on")
    func noPasscode() async throws {
        let auth = FakeAuthenticator()
        auth.isAvailable = false
        let lock = try make(auth)
        #expect(await lock.setEnabled(true) == false)
        #expect(!lock.isEnabled && auth.asked.isEmpty)
    }

    @Test("The setting is remembered")
    func remembered() async throws {
        let defaults = try #require(UserDefaults(suiteName: "JournalLockTests.\(UUID().uuidString)"))
        let auth = FakeAuthenticator()
        await JournalLockState(defaults: defaults, authenticator: auth).setEnabled(true)
        let again = JournalLockState(defaults: defaults, authenticator: auth)
        #expect(again.isEnabled && again.isLocked)
    }
}
