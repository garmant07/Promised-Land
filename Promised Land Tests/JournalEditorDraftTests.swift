import Foundation
import SwiftData
import Testing
@testable import Promised_Land

@MainActor
struct JournalEditorDraftTests {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Schema(AppSchema.models), configurations:
            ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
    }

    @Test("Background then dismissal saves one page; later edits retain its identity and creation date")
    func repeatedSaves() throws {
        let store = try container()
        let context = store.mainContext
        let draft = JournalEditorDraft()
        draft.load(entry: nil, notebook: nil)
        draft.title = "My title"
        draft.text = "First words"
        try draft.save(in: context, bookID: "genesis")
        let entry = try #require(draft.entry)
        let id = entry.id
        let created = entry.created
        #expect(entry.edited == nil)
        try draft.save(in: context, bookID: "genesis")
        #expect(entry.edited == nil)
        draft.text = "Changed words"
        try draft.save(in: context, bookID: "genesis")
        #expect(entry.edited != nil)
        #expect(entry.id == id && entry.created == created)
        #expect(entry.title == "My title" && entry.text == "Changed words")
        #expect(try context.fetchCount(FetchDescriptor<JournalEntry>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<ChapterRead>()) == 0)
    }

    @Test("An empty new page is never inserted; title-only drafts save on departure")
    func emptyAndTitleOnly() throws {
        let store = try container()
        let draft = JournalEditorDraft()
        draft.load(entry: nil, notebook: nil)
        draft.title = "  "
        draft.text = "\n"
        try draft.save(in: store.mainContext, bookID: nil)
        #expect(draft.entry == nil)
        #expect(try store.mainContext.fetchCount(FetchDescriptor<JournalEntry>()) == 0)
        draft.title = " A title "
        try draft.save(in: store.mainContext, bookID: nil)
        #expect(draft.entry?.title == "A title")
    }

    @Test("Moving, pinning and changing chapter preserve quote, legacy text and the unedited date")
    func metadataAndLegacyText() throws {
        let store = try container()
        let context = store.mainContext
        let original = try JournalStore.defaultNotebook(in: context, bookID: "genesis")
        let entry = try JournalStore.save(in: context, notebook: original, text: "Old quote — Genesis 1:3 ASV\nMy words", bookID: "genesis")
        let destination = try JournalStore.defaultNotebook(in: context, bookID: "ruth")
        let draft = JournalEditorDraft()
        draft.load(entry: entry, notebook: nil)
        draft.notebook = destination
        draft.pinned = true
        draft.chapter = 1
        try draft.save(in: context, bookID: "genesis")
        #expect(entry.notebook?.id == destination.id)
        #expect(entry.pinned && entry.chapter == 1)
        #expect(entry.edited == nil && entry.quote == nil)
        #expect(entry.text == "Old quote — Genesis 1:3 ASV\nMy words")
        draft.load(entry: nil, notebook: original)
        #expect(draft.entry?.id == entry.id)
    }

    @Test("A deleted draft cannot be saved again when its sheet disappears")
    func noResurrection() throws {
        let store = try container()
        let draft = JournalEditorDraft()
        draft.load(entry: nil, notebook: nil)
        draft.text = "Delete me"
        try draft.save(in: store.mainContext, bookID: nil)
        try draft.delete(in: store.mainContext)
        try draft.save(in: store.mainContext, bookID: nil)
        #expect(try store.mainContext.fetchCount(FetchDescriptor<JournalEntry>()) == 0)
    }

    @Test("Separate quotes retain gaps and their exact citation for display and sharing")
    func quotePresentation() throws {
        let quote = "First verse … Third verse — Genesis 1:3, 5 ASV"
        let content = JournalQuoteContent(quote: quote)
        #expect(content.reference == "Genesis 1:3, 5 · ASV")
        #expect(content.words == "First verse … Third verse")
        let store = try container()
        let notebook = try JournalStore.defaultNotebook(in: store.mainContext, bookID: "genesis")
        let entry = try JournalStore.save(in: store.mainContext, notebook: notebook, text: "My words", title: "Light", quote: quote)
        let draft = JournalEditorDraft()
        draft.load(entry: entry, notebook: nil)
        #expect(draft.shareText == "Light\n\n\(quote)\n\nMy words")
    }
}
