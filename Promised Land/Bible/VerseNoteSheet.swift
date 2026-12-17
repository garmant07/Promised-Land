import SwiftUI
import SwiftData

/// Filing a note about a verse. Only Save writes anything; Cancel leaves the journal untouched.
@MainActor
enum VerseNote {
    static func canSave(title: String, note: String) -> Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
            note.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }

    /// Saves an ordinary journal page about the verse. `notebook` nil uses the book's notebook, or
    /// the most recent one (the same order every note-save picker uses).
    @discardableResult
    static func save(in context: ModelContext, target: VerseActionTarget, bookID: String, chapter: Int,
                     note: String, notebook: JournalNotebook?, title: String? = nil) throws -> JournalEntry {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard canSave(title: title ?? "", note: note) else { throw JournalStore.SaveError.emptyText }
        let destination = try notebook ?? JournalStore.preferredNotebook(in: context, bookID: bookID)
        return try JournalStore.save(in: context, notebook: destination, text: trimmed,
                                     bookID: bookID, chapter: chapter, verseStart: target.verse, verseEnd: target.lastVerse ?? target.verse,
                                     title: title, quote: target.copyText, verseRuns: target.verseRuns ?? "\(target.verse)")
    }
}

#Preview("Verse note") {
    VerseNoteSheet(target: VerseActionTarget(verse: 3, text: "And God said, Let there be light: and there was light.",
                                            reference: "Genesis 1:3", translation: "ASV", rect: nil),
                   book: BibleCatalog.books[0], chapter: 1, theme: .cream)
        .modelContainer(PreviewData.container)
}

/// `ReflectWrite` for a verse: the verse quoted at the top, a text box, the journal row and Save.
struct VerseNoteSheet: View {
    let target: VerseActionTarget
    let book: Book
    let chapter: Int
    let theme: ReaderTheme
    /// Called after a note is saved (not after Cancel).
    var onSaved: () -> Void = {}

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isWideWindow) private var isWide
    @State private var title = ""
    @State private var note = ""
    @State private var selectedNotebook: JournalNotebook?
    @State private var picker: JournalPickerRoute?
    @State private var newJournal: JournalSheetRoute?
    @State private var failed = false
    @FocusState private var focused: Bool

    private var canSave: Bool { VerseNote.canSave(title: title, note: note) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("NOTE · \(target.reference.uppercased())")
                        .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6).foregroundStyle(theme.secondary)
                    Spacer()
                    Button("Cancel") { dismiss() }
                        .font(ReaderFonts.ui(15, weight: .semibold)).foregroundStyle(theme.secondary)
                }
                Text("“\(VerseQuote.clean(target.text))”")
                    .font(ReaderFonts.bible(isWide ? 19 : 17, choice: .serif)).lineSpacing(5).padding(.top, 12)
                Text("— \(target.reference) \(target.translation)")
                    .font(ReaderFonts.ui(14, weight: .semibold)).foregroundStyle(theme.secondary).padding(.top, 4)
                TextField("Title (optional)", text: $title)
                    .font(ReaderFonts.ui(isWide ? 19 : 18, weight: .heavy))
                    .padding(.horizontal, 14).padding(.vertical, 14)
                    .background(theme.page, in: RoundedRectangle(cornerRadius: 16))
                    .overlay { RoundedRectangle(cornerRadius: 16).stroke(theme.line, lineWidth: 1) }
                    .padding(.top, 16)
                    .accessibilityIdentifier("reader-note-title")
                TextEditor(text: $note)
                    .font(ReaderFonts.bible(isWide ? 19 : 17, choice: .serif))
                    .scrollContentBackground(.hidden).frame(minHeight: isWide ? 196 : 132)
                    .padding(12)
                    .background(theme.page, in: RoundedRectangle(cornerRadius: 18))
                    .overlay { RoundedRectangle(cornerRadius: 18).stroke(theme.text, lineWidth: 2) }
                    .focused($focused)
                    .padding(.top, 10)
                    .accessibilityLabel("Your note")
                Text(failed ? "Couldn’t save your note. Try again." : "Saved privately in your journal.")
                    .font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary).padding(.top, 10)
                Button { picker = JournalPickerRoute() } label: {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 3).fill(Color(hex: "B58FD0")).frame(width: 14, height: 20)
                        Text(selectedNotebook?.name ?? "My notes").font(ReaderFonts.ui(16, weight: .semibold))
                        Spacer()
                        Text("Change ›").font(ReaderFonts.ui(14, weight: .semibold)).foregroundStyle(theme.secondary)
                    }
                    .padding(.horizontal, 16).frame(minHeight: 52)
                    .overlay { RoundedRectangle(cornerRadius: 16).stroke(theme.line, lineWidth: 1) }
                }
                .buttonStyle(.plain).padding(.top, 12)
                Button("Save note", action: save)
                    .keyboardShortcut(Shortcuts.saveNote.key, modifiers: Shortcuts.saveNote.modifiers)
                    .buttonStyle(FinishActionStyle(theme: theme))
                    .disabled(!canSave).opacity(canSave ? 1 : 0.55).padding(.top, 24)
            }
            .padding(.horizontal, 22).padding(.top, 26).padding(.bottom, 24)
        }
        .foregroundStyle(theme.text)
        .background(theme.card.ignoresSafeArea())
        .presentationBackground(theme.card)
        .preferredColorScheme(theme.colorScheme)
        .presentationDetents([.large])
        .readerCard(width: 680, height: 540)
        .onAppear {
            // Looking only: with no journals yet, Save makes "My notes"; opening and cancelling makes nothing.
            let hasJournals = ((try? context.fetchCount(FetchDescriptor<JournalNotebook>())) ?? 0) > 0
            if hasJournals { selectedNotebook = try? JournalStore.preferredNotebook(in: context, bookID: book.id) }
            focused = true
        }
        .sheet(item: $picker) { _ in
            JournalDestinationPicker(bookID: book.id, onSelected: { selectedNotebook = $0 },
                                     onNewJournal: { shelf in newJournal = JournalSheetRoute(kind: .newJournal(shelf?.id)) })
        }
        .sheet(item: $newJournal) { route in
            if case .newJournal(let shelfID) = route.kind {
                NewJournalSheet(initialShelf: (try? context.fetch(FetchDescriptor<JournalShelf>())).flatMap { $0.first { $0.id == shelfID } }) { name, shelf, colorIndex in
                    let notebook = JournalNotebook(name: name, shelf: shelf, colorIndex: colorIndex)
                    context.insert(notebook)
                    selectedNotebook = notebook
                    try? context.save()
                }
            }
        }
    }

    private func save() {
        guard canSave else { return }
        do {
            try VerseNote.save(in: context, target: target, bookID: book.id, chapter: chapter, note: note, notebook: selectedNotebook, title: title)
            Haptics.play(.confirm)
            onSaved()
            dismiss()
        } catch {
            failed = true
        }
    }
}
