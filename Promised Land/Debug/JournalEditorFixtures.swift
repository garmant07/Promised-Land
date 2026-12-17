#if DEBUG
import SwiftUI
import SwiftData

/// Screenshot fixtures are available only with isolated UI test storage.
enum JournalEditorFixtures {
    static var requestedCase: String? {
        guard AppPreferences.isUITest else { return nil }
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-journalEditorCase"), index + 1 < args.count else { return nil }
        return args[index + 1]
    }

    static func prepare(in context: ModelContext) throws {
        guard let name = requestedCase else { return }
        let notebook = try JournalStore.defaultNotebook(in: context, bookID: "genesis")
        notebook.colorIndex = 2
        guard name != "new" else { try context.save(); return }
        if name == "notes" { try prepareNotes(in: context); return }
        guard let chapter = LocalBibleService.shared.cachedChapter(bookID: "genesis", chapter: 1, translation: .asv),
              let book = BibleCatalog.book(id: "genesis") else { throw BibleError.noText }
        var selection = VerseSelection()
        for verse in name == "long" ? Array(1...12) : [3, 5] { selection.toggle(verse) }
        guard let target = selection.target(book: book, text: chapter) else { throw BibleError.noText }
        let old = name == "old"
        let reflection = name == "reflection"
        let entry = try JournalStore.save(in: context, notebook: notebook,
            text: old ? "\(target.copyText)\n\nMy words, kept exactly as written." : "God spoke and light just happened. I keep thinking about how fast that was. No waiting, no process.\n\nAnd then he named it. Day. Night. Like he wanted it to have a place. Maybe my mornings need a name too.",
            bookID: "genesis", chapter: 1, verseStart: old || reflection ? nil : 3,
            verseEnd: old || reflection ? nil : 5, prompt: reflection ? ReflectionData.general[0] : nil,
            title: old || reflection ? nil : "Light in the dark", quote: old || reflection ? nil : target.copyText,
            verseRuns: old || reflection ? nil : target.verseRuns)
        if name == "long" { entry.verseStart = 1; entry.verseEnd = 12 }
        try context.save()
    }
}

extension JournalEditorFixtures {
    /// Psalm 23:1–2 with one new-style note (title and quote) and one old note with no quote.
    static func prepareNotes(in context: ModelContext) throws {
        let notebook = try JournalStore.defaultNotebook(in: context, bookID: "psalms")
        notebook.colorIndex = 2
        guard let chapter = LocalBibleService.shared.cachedChapter(bookID: "psalms", chapter: 23, translation: .asv),
              let book = BibleCatalog.book(id: "psalms") else { throw BibleError.noText }
        var selection = VerseSelection()
        for verse in [1, 2] { selection.toggle(verse) }
        guard let target = selection.target(book: book, text: chapter) else { throw BibleError.noText }
        _ = try JournalStore.save(in: context, notebook: notebook,
            text: "He leads me. I do not have to find the way myself.",
            bookID: "psalms", chapter: 23, verseStart: 1, verseEnd: 2,
            title: "Green pastures", quote: target.copyText, verseRuns: target.verseRuns)
        _ = try JournalStore.save(in: context, notebook: notebook,
            text: "An older note, written before quotes were kept separately.",
            bookID: "psalms", chapter: 23, verseStart: 1, verseEnd: 2)
        try context.save()
    }
}

struct JournalNotesFixtureScreen: View {
    @Query private var entries: [JournalEntry]
    @Environment(\.appTheme) private var theme

    var body: some View {
        VerseNotesSheet(route: VerseNotesRoute(verse: 2, reference: "Psalm 23:2", entries: entries),
                        theme: theme)
    }
}

struct JournalEditorFixtureScreen: View {
    @Query private var entries: [JournalEntry]
    @Query private var notebooks: [JournalNotebook]

    var body: some View {
        JournalEditor(entry: entries.first, bookID: "genesis", notebookID: notebooks.first?.id)
    }
}

#Preview("Isolated editor fixture") {
    JournalEditorFixtureScreen().modelContainer(PreviewData.container)
}
#endif
