import Testing
import Foundation
import SwiftData
import SwiftUI
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct VerseActionTests {
    /// The container must stay alive for as long as its context is used.
    private func memoryContainer() throws -> ModelContainer {
        try ModelContainer(for: Schema(AppSchema.models),
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
    }

    private func target(verse: Int = 16) -> VerseActionTarget {
        VerseActionTarget(verse: verse, text: "For God so loved the world.", reference: "John 3:\(verse)", translation: "ESV", rect: nil)
    }

    // MARK: Colours

    @Test("Presets show the table colours per theme")
    func presetDisplayColours() {
        #expect(HighlightPalette.display(base: "E9B949", theme: .cream) == "F7D96B")
        #expect(HighlightPalette.display(base: "E9B949", theme: .clay) == "FBEBCB")
        #expect(HighlightPalette.display(base: "E9B949", theme: .night) == "FBEBCB")
        #expect(HighlightPalette.display(base: "#a98bd1", theme: .cream) == "D2BEEB")
        #expect(HighlightPalette.display(base: "6FB2C2", theme: .night) == "D2E5EA")
    }

    @Test("Custom colours follow the HlPicker script: mix with white, lighten to 7:1")
    func customColourMatchesScript() {
        // Expected values come from running the script's own logic.
        #expect(HighlightPalette.display(base: "5B8DEF", theme: .cream) == "8CAFF4")
        #expect(HighlightPalette.display(base: "5B8DEF", theme: .clay) == "CEDDFA")
        #expect(HighlightPalette.display(base: "A63D32", theme: .cream) == "D3A09B")
        #expect(HighlightPalette.display(base: "2C7F8A", theme: .night) == "C0D9DC")
    }

    @Test("Dark ink reaches 7:1 on every preset and grid colour in all three themes")
    func inkContrast() {
        let bases = HighlightPalette.presets.map(\.base) + HighlightPalette.grid.map(\.hex)
        #expect(bases.count == 5 + 18)
        for base in bases {
            for theme in ReaderTheme.allCases {
                let shown = HighlightPalette.display(base: base, theme: theme)
                let ratio = HighlightPalette.contrast(shown, HighlightPalette.ink)
                #expect(ratio >= 7, "\(base) on \(theme.rawValue) is \(ratio):1")
            }
        }
    }

    @Test("The menu lists shown presets then the reader's own colours (up to six)")
    func menuList() {
        let all = HighlightSettings.menu(hiddenRaw: "", customRaw: "5B8DEF,2C7F8A")
        #expect(all.map(\.name) == ["Wheat", "Sage", "Sky", "Rose", "Lavender", "Blue", "Deep teal"])
        let fewer = HighlightSettings.menu(hiddenRaw: "sage,rose", customRaw: "")
        #expect(fewer.map(\.name) == ["Wheat", "Sky", "Lavender"])
        let many = HighlightSettings.menu(hiddenRaw: "", customRaw: HighlightPalette.grid.prefix(9).map(\.hex).joined(separator: ","))
        #expect(many.count == 5 + HighlightPalette.customLimit)
    }

    // MARK: Highlights

    @Test("Tap adds a highlight, tapping the same colour removes it, another colour replaces it")
    func addRemoveReplace() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        var marks = try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E9B949",
                                              translation: "ESV", everyTranslation: true)
        #expect(marks == [16: "E9B949"])
        marks = try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "9DB36A",
                                          translation: "ESV", everyTranslation: true)
        #expect(marks == [16: "9DB36A"])
        #expect(try context.fetch(FetchDescriptor<VerseHighlight>()).count == 1)
        marks = try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "9DB36A",
                                          translation: "ESV", everyTranslation: true)
        #expect(marks.isEmpty)
        #expect(try context.fetch(FetchDescriptor<VerseHighlight>()).isEmpty)
    }

    @Test("Every translation on: the most recent highlight shows whatever the translation")
    func everyTranslationOn() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E9B949",
                                  translation: "ASV", everyTranslation: true, now: start)
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E08A74",
                                  translation: "NIV", everyTranslation: true, now: start.addingTimeInterval(60))
        let records = HighlightStore.records(in: context, bookID: "john", chapter: 3)
        #expect(records.count == 2) // each is saved with its own translation
        #expect(HighlightStore.visible(records, translation: "ASV", everyTranslation: true) == [16: "E08A74"])
        #expect(HighlightStore.visible(records, translation: "ESV", everyTranslation: true) == [16: "E08A74"])
        // Removing while the switch is on clears the verse, so an older colour can't pop back.
        let after = try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E08A74",
                                              translation: "ESV", everyTranslation: true)
        #expect(after.isEmpty)
        #expect(HighlightStore.records(in: context, bookID: "john", chapter: 3).isEmpty)
    }

    @Test("Every translation off: only the current translation's highlights show; switching deletes nothing")
    func everyTranslationOff() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E9B949",
                                  translation: "ASV", everyTranslation: false)
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 17, colorHex: "6FB2C2",
                                  translation: "NIV", everyTranslation: false)
        let records = HighlightStore.records(in: context, bookID: "john", chapter: 3)
        #expect(HighlightStore.visible(records, translation: "ASV", everyTranslation: false) == [16: "E9B949"])
        #expect(HighlightStore.visible(records, translation: "NIV", everyTranslation: false) == [17: "6FB2C2"])
        #expect(HighlightStore.visible(records, translation: "KJV", everyTranslation: false).isEmpty)
        // Turn it on and back off: nothing was deleted.
        #expect(HighlightStore.visible(records, translation: "KJV", everyTranslation: true).count == 2)
        #expect(HighlightStore.records(in: context, bookID: "john", chapter: 3).count == 2)
        // Highlighting in NIV adds its own record; removing in ASV removes only ASV's.
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E9B949",
                                  translation: "NIV", everyTranslation: false)
        #expect(HighlightStore.records(in: context, bookID: "john", chapter: 3).count == 3)
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E9B949",
                                  translation: "ASV", everyTranslation: false)
        let left = HighlightStore.records(in: context, bookID: "john", chapter: 3)
        #expect(left.count == 2)
        #expect(HighlightStore.visible(left, translation: "ASV", everyTranslation: false).isEmpty)
        #expect(HighlightStore.visible(left, translation: "NIV", everyTranslation: false) == [16: "E9B949", 17: "6FB2C2"])
    }

    // MARK: Copy, share and note

    @Test("Copy is the verse, then the reference and translation")
    func copyFormat() {
        #expect(target().copyText == "For God so loved the world. — John 3:16 ESV")
        #expect(VerseQuote.reference(bookID: "psalms", bookName: "Psalms", chapter: 23, verse: 1) == "Psalm 23:1")
        #expect(VerseQuote.reference(bookID: "genesis", bookName: "Genesis", chapter: 1, verse: 3) == "Genesis 1:3")
        #expect(VerseQuote.copyText(verseText: "  Jesus   wept. ", reference: "John 11:35", translation: "KJV") == "Jesus wept. — John 11:35 KJV")
    }

    @Test("A note makes a journal page only when it is saved, quoting the verse first")
    func noteCreatesPageOnlyOnSave() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let notebook = try JournalStore.defaultNotebook(in: context, bookID: "john")
        try context.save()
        // Opening and cancelling never calls save: nothing exists.
        #expect(try context.fetch(FetchDescriptor<JournalEntry>()).isEmpty)
        // An empty note is refused.
        #expect(throws: JournalStore.SaveError.emptyText) {
            try VerseNote.save(in: context, target: target(), bookID: "john", chapter: 3, note: "  ", notebook: notebook)
        }
        #expect(try context.fetch(FetchDescriptor<JournalEntry>()).isEmpty)

        let entry = try VerseNote.save(in: context, target: target(), bookID: "john", chapter: 3,
                                       note: "Worth remembering", notebook: notebook)
        #expect(entry.quote == target().copyText)
        #expect(entry.verseRuns == "16")
        #expect(entry.text == "Worth remembering")
        #expect(entry.bookID == "john" && entry.chapter == 3 && entry.verseStart == 16 && entry.verseEnd == 16)
        #expect(entry.notebook?.id == notebook.id)
        #expect(try context.fetch(FetchDescriptor<JournalEntry>()).count == 1)
    }

    @Test("Reader notes save a title alone or with words and preserve their verse quote")
    func noteTitleSaved() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        for text in ["", "x", "My words"] {
            let entry = try VerseNote.save(in: context, target: target(), bookID: "john", chapter: 3,
                                           note: text, notebook: nil, title: "  Light  ")
            let id = entry.id
            let saved = try #require(context.fetch(FetchDescriptor<JournalEntry>(predicate: #Predicate { $0.id == id })).first)
            #expect(saved.title == "Light" && saved.text == text)
            #expect(saved.quote == target().copyText)
            #expect(saved.bookID == "john" && saved.chapter == 3 && saved.verseRuns == "16")
        }
    }

    @Test("Reader Save requires a nonblank title or at least two trimmed text characters")
    func noteSaveEligibility() throws {
        #expect(!VerseNote.canSave(title: " ", note: " "))
        #expect(!VerseNote.canSave(title: "", note: " x "))
        #expect(VerseNote.canSave(title: "", note: " ab "))
        #expect(VerseNote.canSave(title: " T ", note: ""))
        #expect(VerseNote.canSave(title: "T", note: "words"))
        let container = try memoryContainer()
        let context = container.mainContext
        #expect(throws: JournalStore.SaveError.emptyText) {
            try VerseNote.save(in: context, target: target(), bookID: "john", chapter: 3,
                               note: "x", notebook: nil, title: " ")
        }
        #expect(try context.fetchCount(FetchDescriptor<JournalEntry>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<JournalNotebook>()) == 0)
    }

    @Test("The verse card renders in all three looks")
    func shareCardRenders() {
        for style in VerseCardStyle.allCases {
            let card = VerseShareCard(text: "And God said, Let there be light.", reference: "Genesis 1:3", translation: "ASV", style: style)
            #expect(card.render() != nil)
        }
    }

    // MARK: Layout

    @Test("Reader notes use exact runs in their header and fall back to the legacy range")
    func noteSheetReference() {
        let note = JournalEntry(bookID: "psalms", chapter: 23, text: "My words")
        note.verseStart = 1
        note.verseEnd = 2
        note.verseRuns = "1-2"
        #expect(VerseNotesSheet.title(entries: [note], fallback: "Psalm 23:2") == "NOTES · PSALM 23:1–2")
        note.verseRuns = "1,3-4"
        note.verseEnd = 4
        #expect(VerseNotesSheet.title(entries: [note], fallback: "Psalm 23:4") == "NOTES · PSALM 23:1, 3–4")
        note.verseRuns = nil
        #expect(VerseNotesSheet.title(entries: [note], fallback: "Psalm 23:4") == "NOTES · PSALM 23:1–4")
        note.verseRuns = "invalid"
        #expect(VerseNote.reference(for: note) == "Psalm 23:1–4")
        note.verseEnd = 1
        #expect(VerseNote.reference(for: note) == "Psalm 23:1")
    }

    @Test("A range or gapped note creates one mark after its last verse, on its last poetry line")
    func rangeNoteMarkPlacement() {
        let note = JournalEntry(bookID: "psalms", chapter: 23, text: "My words")
        note.verseStart = 1
        note.verseEnd = 4
        note.verseRuns = "1,3-4"
        let grouped = VerseNote.grouped([note], bookID: "psalms", chapter: 23)
        #expect(Set(grouped.keys) == [4])
        #expect(grouped[4]?.map(\.id) == [note.id])
        #expect(VerseNote.grouped([note], bookID: "psalms", chapter: 22).isEmpty)
        let rows = PassageLayout.rows(for: [
            PassageBlock(kind: "q1", runs: [PassageRun(verse: 4, text: "First line", italic: nil, wordsOfJesus: nil)]),
            PassageBlock(kind: "q2", runs: [PassageRun(verse: nil, text: "Last line", italic: nil, wordsOfJesus: nil)])
        ])
        #expect(rows[0].noteVerses(in: grouped).isEmpty)
        #expect(rows[1].noteVerses(in: grouped) == [4])
        note.verseRuns = nil
        note.verseEnd = 2
        #expect(Set(VerseNote.grouped([note], bookID: "psalms", chapter: 23).keys) == [2])
    }

    @Test("Rows know which verse a continuing line belongs to")
    func inheritedVerse() {
        func run(_ verse: Int?, _ text: String?) -> PassageRun { PassageRun(verse: verse, text: text, italic: nil, wordsOfJesus: nil) }
        let blocks = [
            PassageBlock(kind: "q1", runs: [run(3, nil), run(nil, "He restoreth my soul:")]),
            PassageBlock(kind: "q2", runs: [run(nil, "He guideth me")]),
            PassageBlock(kind: "s", runs: [run(nil, "A heading")]),
            PassageBlock(kind: "p", runs: [run(nil, "carries on"), run(4, nil), run(nil, "Yea")]),
        ]
        let rows = PassageLayout.rows(for: blocks)
        #expect(rows[0].inheritedVerse == nil && rows[0].shownVerses == [3])
        #expect(rows[1].inheritedVerse == 3 && rows[1].shownVerses == [3])
        #expect(rows[2].shownVerses.isEmpty)
        #expect(rows[3].shownVerses == [3, 4])
    }

    @Test("Verse pieces carry the verse a continuing line belongs to")
    func continuedPiecesCarryVerse() {
        let runs = [PassageRun(verse: nil, text: "He guideth me", italic: nil, wordsOfJesus: nil)]
        let pieces = PassagePiece.pieces(for: runs, showNumbers: true, showItalics: true, startingVerse: 3)
        #expect(pieces.allSatisfy { $0.verse == 3 })
        #expect(PassagePiece.pieces(for: runs, showNumbers: true, showItalics: true).allSatisfy { $0.verse == nil })
    }

    @Test("A note mark goes after a verse's last word, and not where the verse carries on")
    func noteMarkPlacement() {
        func run(_ verse: Int?, _ text: String?) -> PassageRun { PassageRun(verse: verse, text: text, italic: nil, wordsOfJesus: nil) }
        let blocks = [
            PassageBlock(kind: "q1", runs: [run(3, nil), run(nil, "He restoreth my soul:")]),
            PassageBlock(kind: "q2", runs: [run(nil, "He guideth me")]),
            PassageBlock(kind: "p", runs: [run(4, nil), run(nil, "Yea")]),
        ]
        let rows = PassageLayout.rows(for: blocks)
        #expect(rows[0].continuesLastVerse && rows[1].continuesLastVerse == false)
        let notes: [Int: [JournalEntry]] = [3: [JournalEntry(bookID: "psalms", chapter: 23, text: "x")]]
        #expect(rows[0].noteVerses(in: notes).isEmpty)
        #expect(rows[1].noteVerses(in: notes) == [3])
        #expect(rows[2].noteVerses(in: notes).isEmpty)
    }

    @Test("Highlights are marker strokes with the verse number inside, not square text backgrounds")
    func strokesNotBackgrounds() {
        let style = PassageStyle(theme: .cream, size: 19, fontChoice: .serif, showNumbers: true, showItalics: true)
        let runs = [PassageRun(verse: 2, text: nil, italic: nil, wordsOfJesus: nil),
                    PassageRun(verse: nil, text: "And the earth", italic: nil, wordsOfJesus: nil)]
        let pieces = PassagePiece.pieces(for: runs, showNumbers: true, showItalics: true)
        let text = PassageText.attributed(pieces, style: style, highlightedVerse: nil, marks: [2: "A9D4DE"], noteVerses: [2])
        var strokes = 0, backgrounds = 0, attachments = 0
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length)) { attributes, _, _ in
            if attributes[PassageText.strokeKey] != nil { strokes += 1 }
            if attributes[.backgroundColor] != nil { backgrounds += 1 }
            if attributes[.attachment] is NoteMarkAttachment { attachments += 1 }
            // Number and words are dark ink inside the stroke.
            if attributes[PassageText.strokeKey] != nil {
                #expect((attributes[.foregroundColor] as? UIColor) == UIColor(Color(hex: HighlightPalette.ink)))
            }
        }
        #expect(strokes == 2 && backgrounds == 0 && attachments == 1)
    }

    @Test("A note is remembered by its verse, so deleting the page removes the mark")
    func noteMarkFollowsJournalPage() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let target = target(verse: 16)
        let entry = try VerseNote.save(in: context, target: target, bookID: "john", chapter: 3, note: "Loved", notebook: nil)
        #expect(entry.bookID == "john" && entry.chapter == 3 && entry.verseStart == 16 && entry.verseEnd == 16)
        let marked = { try context.fetch(FetchDescriptor<JournalEntry>(predicate: #Predicate { $0.verseStart != nil })).count }
        #expect(try marked() == 1)
        context.delete(entry)
        try context.save()
        #expect(try marked() == 0)
        #expect(VerseNote.ownText("“Quoted”\n— John 3:16 ESV\n\nMy words") == "My words")
    }

    // MARK: Migration

    @Test("A store saved with schema V5 opens in V6 and keeps reading history and journal pages")
    func v5ToV6() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("v5.store")
        let created = Date(timeIntervalSince1970: 1_700_000_000)
        let entryID: UUID

        do {
            let schema = Schema(versionedSchema: SchemaV5.self)
            let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none))
            let context = container.mainContext
            for chapter in 1...3 { context.insert(ChapterRead(bookID: "john", chapterNumber: chapter, date: created.addingTimeInterval(Double(chapter)))) }
            let shelf = SchemaV5.JournalShelf(label: "Personal", created: created)
            let notebook = SchemaV5.JournalNotebook(name: "John", shelf: shelf, created: created)
            let entry = SchemaV5.JournalEntry(bookID: "john", chapter: 3, text: "Kept exactly", date: created)
            entryID = entry.id
            entry.verseStart = 16
            entry.verseEnd = 16
            context.insert(shelf)
            context.insert(notebook)
            context.insert(entry)
            entry.notebook = notebook
            try context.save()
        }

        let container = try AppSchema.container(url: url)
        let context = container.mainContext
        let reads = try context.fetch(FetchDescriptor<ChapterRead>())
        let entries = try context.fetch(FetchDescriptor<JournalEntry>())
        #expect(reads.count == 3)
        #expect(Set(reads.map(\.chapterNumber)) == [1, 2, 3])
        #expect(entries.count == 1 && entries.first?.id == entryID)
        #expect(entries.first?.text == "Kept exactly" && entries.first?.verseStart == 16)
        // The page still remembers its book, chapter and verse (what the note mark reads).
        #expect(entries.first?.bookID == "john" && entries.first?.chapter == 3 && entries.first?.verseEnd == 16)
        #expect(entries.first?.notebook?.name == "John")
        // The new model works in the migrated store.
        try HighlightStore.toggle(in: context, bookID: "john", chapter: 3, verse: 16, colorHex: "E9B949", translation: "ASV", everyTranslation: true)
        #expect(try context.fetch(FetchDescriptor<VerseHighlight>()).count == 1)
    }
}
