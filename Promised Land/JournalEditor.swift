import SwiftUI
import SwiftData

/// The same editor handles existing pages and new pages, with automatic saving when it closes.
struct JournalEditor: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    let entry: JournalEntry?
    let bookID: String?
    var notebookID: UUID? = nil

    @Query(sort: \JournalNotebook.created) private var notebooks: [JournalNotebook]
    @State private var draft = JournalEditorDraft()
    @State private var saveFailed = false
    @State private var picker: JournalPickerRoute?
    @State private var newJournal: JournalSheetRoute?
    @State private var confirmingDelete = false
    @State private var continuing: JournalEntry?

    private var effectiveBookID: String? { entry?.bookID ?? bookID }
    private var journalName: String { draft.notebook?.name ?? "Choose a journal" }

    /// The journal lock covers the editor too; the draft stays alive underneath it.
    var body: some View { JournalLockGate { editorContent } }

    private var editorContent: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    JournalEditorHeading(title: $draft.title, created: draft.entry?.created ?? draft.created)
                    if let id = effectiveBookID, let book = BibleCatalog.book(id: id) {
                        JournalEditorChapterPicker(book: book, chapter: $draft.chapter)
                    }
                    if let entry = draft.entry, entry.quote != nil {
                        JournalQuoteBlock(entry: entry, beforeOpen: save,
                                          referenceIdentifier: "journal-editor-quote-reference")
                    }
                    if let prompt = draft.entry?.prompt {
                        Text(prompt)
                            .font(.system(.subheadline, design: .serif).italic())
                            .foregroundStyle(theme.secondary)
                    }
                    if saveFailed {
                        Text("Couldn't save your note. Please try again.")
                            .font(.footnote)
                            .foregroundStyle(theme.secondary)
                            .accessibilityIdentifier("journal-save-error")
                    }
                    TextEditor(text: $draft.text)
                        .font(.body)
                        .foregroundStyle(theme.text)
                        .tint(theme.accent)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 260)
                        .accessibilityLabel("Journal text")
                        .accessibilityIdentifier("journal-editor-text")
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 16)
            }
            .background(theme.page.ignoresSafeArea())
            // No large-title space above the title field: the title starts right under the bar (JournalEditor mockup).
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { if save() { dismiss() } } label: {
                        Image(systemName: "chevron.left")
                            .frame(width: 44, height: 44)
                            .background(theme.chip, in: Circle())
                    }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Back to Journal")
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .principal) {
                    if let edited = draft.entry?.edited {
                        Text("Edited \(Calendar.current.isDateInToday(edited) ? edited.formatted(date: .omitted, time: .shortened) : edited.formatted(date: .abbreviated, time: .omitted))")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                            .accessibilityIdentifier("journal-edited")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { if save() { dismiss() } } label: {
                        Text("Done").font(.body.bold())
                            // Never wraps ("Don / e"): the toolbar may offer less width than the word needs.
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, 18)
                            .frame(minHeight: 44)
                            .foregroundStyle(theme.onText)
                            .background(theme.text, in: Capsule())
                    }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Done")
                        .accessibilityIdentifier("journal-editor-done")
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalEditorBottomBar(name: journalName, notebook: draft.notebook,
                                       pinned: draft.pinned, shareText: draft.shareText,
                                       chooseJournal: { picker = JournalPickerRoute() },
                                       togglePin: { draft.pinned.toggle(); _ = save() },
                                       canContinue: !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                           || !draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                                       continuePage: continueOnNewPage,
                                       deletePage: { confirmingDelete = true })
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(theme.page)
            }
            .onAppear {
                let notebook = notebooks.first { $0.id == notebookID }
                    ?? (try? JournalStore.preferredNotebook(in: context, bookID: effectiveBookID))
                draft.load(entry: entry, notebook: notebook)
            }
            .onChange(of: scenePhase) { _, phase in
                if phase != .active { _ = save() }
            }
            .onDisappear { _ = save() }
            .interactiveDismissDisabled(saveFailed)
            .sheet(item: $picker) { _ in
                JournalDestinationPicker(bookID: effectiveBookID, onSelected: {
                    draft.notebook = $0
                    _ = save()
                }, onNewJournal: { shelf in newJournal = JournalSheetRoute(kind: .newJournal(shelf?.id)) })
            }
            .sheet(item: $newJournal) { route in
                if case .newJournal(let shelfID) = route.kind {
                    NewJournalSheet(initialShelf: (try? context.fetch(FetchDescriptor<JournalShelf>()))?.first { $0.id == shelfID }) { name, shelf, colorIndex in
                        let notebook = JournalNotebook(name: name, shelf: shelf, colorIndex: colorIndex)
                        context.insert(notebook)
                        draft.notebook = notebook
                        _ = save()
                    }
                }
            }
            .sheet(item: $continuing) { source in
                ContinuedJournalEditor(source: source, journalName: journalName,
                                       pageNumber: pageNumber(of: source)) { _ in dismiss() }
            }
            .confirmationDialog("Delete this page?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    do {
                        try draft.delete(in: context)
                        dismiss()
                    } catch { saveFailed = true }
                }
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }

    /// Saves this page first, so the continuation always follows what is on screen.
    private func continueOnNewPage() {
        guard save(), let source = draft.entry, source.notebook != nil else { return }
        continuing = source
    }

    private func pageNumber(of source: JournalEntry) -> Int {
        let pages = JournalStore.sortedPages(source.notebook?.entries ?? [])
        return (pages.firstIndex { $0.id == source.id } ?? 0) + 1
    }

    @discardableResult
    private func save() -> Bool {
        do {
            try draft.save(in: context, bookID: effectiveBookID)
            saveFailed = false
            return true
        } catch {
            saveFailed = true
            return false
        }
    }
}

private struct JournalEditorHeading: View {
    @Environment(\.appTheme) private var theme
    @Binding var title: String
    let created: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField("Title", text: $title, axis: .vertical)
                .font(.title.bold())
                .foregroundStyle(theme.text)
                .accessibilityLabel("Title")
                .accessibilityIdentifier("journal-editor-title")
            Text(created.formatted(.dateTime.weekday(.wide).day().month(.wide).year().locale(Locale(identifier: "en_GB"))))
                .font(.footnote)
                .foregroundStyle(theme.secondary)
        }
    }
}

private struct JournalEditorChapterPicker: View {
    @Environment(\.appTheme) private var theme
    let book: Book
    @Binding var chapter: Int

    /// "Psalm 23" for a single psalm; every other book uses its name.
    private func label(_ number: Int) -> String {
        number == 0 ? "\(book.name) (whole book)" : "\(book.id == "psalms" ? "Psalm" : book.name) \(number)"
    }

    var body: some View {
        // The mockup's small rounded chip (JournalOldNote): name, then a chevron; tapping opens Apple's menu.
        Menu {
            Picker("Chapter", selection: $chapter) {
                Text(label(0)).tag(0)
                ForEach(Array(book.chapterNumbers), id: \.self) { Text(label($0)).tag($0) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(label(chapter)).lineLimit(1)
                Image(systemName: "chevron.down").font(.caption.weight(.bold))
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(theme.text)
            .padding(.horizontal, 12)
            .frame(minHeight: 34)
            .background(theme.chip, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Chapter: \(label(chapter)). Change")
    }
}

private struct JournalEditorBottomBar: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let name: String
    let notebook: JournalNotebook?
    let pinned: Bool
    let shareText: String
    let chooseJournal: () -> Void
    let togglePin: () -> Void
    let canContinue: Bool
    let continuePage: () -> Void
    let deletePage: () -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 6))
        layout {
            Button(action: chooseJournal) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(JournalNotebookColor.color(at: notebook?.colorIndex ?? notebook.map { JournalNotebookColor.automaticIndex(for: $0.id) } ?? 0))
                        .frame(width: 10, height: 10)
                    Text(name).font(.subheadline.weight(.semibold))
                    Image(systemName: "chevron.down").font(.caption.bold())
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(theme.chip, in: Capsule())
            }
            .accessibilityLabel("Journal: \(name). Move")
            HStack(spacing: 6) {
                Spacer(minLength: 0)
                Button(action: togglePin) {
                    Image(systemName: pinned ? "pin.fill" : "pin")
                        .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                }
                    .foregroundStyle(pinned ? theme.accent : theme.text)
                    .accessibilityLabel(pinned ? "Unpin" : "Pin")
                    .accessibilityValue(pinned ? "Pinned" : "Not pinned")
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                }
                    .accessibilityLabel("Share")
                Menu {
                    Button(action: continuePage) {
                        Label("Continue on a new page", systemImage: "doc.badge.plus")
                    }
                    .disabled(!canContinue)
                    Button("Delete page", role: .destructive, action: deletePage)
                } label: {
                    Image(systemName: "ellipsis")
                        .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                }
                    .menuOrder(.fixed)
                    .accessibilityLabel("More page options")
            }
        }
        .padding(8)
        .foregroundStyle(theme.text)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 30))
        .overlay { RoundedRectangle(cornerRadius: 30).strokeBorder(theme.line) }
    }
}

#Preview("Journal editor") {
    JournalEditor(entry: nil, bookID: "genesis")
        .modelContainer(PreviewData.container)
}

#Preview("SE width, largest text", traits: .fixedLayout(width: 320, height: 568)) {
    let entry: JournalEntry = {
        let entry = JournalEntry(bookID: "genesis", chapter: 1, text: "A thought to return to.")
        entry.title = "Light in the dark"
        entry.edited = .now
        if let chapter = LocalBibleService.shared.cachedChapter(bookID: "genesis", chapter: 1, translation: .asv),
           let book = BibleCatalog.book(id: "genesis") {
            var selection = VerseSelection()
            selection.toggle(3)
            selection.toggle(5)
            entry.quote = selection.target(book: book, text: chapter)?.copyText
            entry.verseRuns = "3,5"
        }
        return entry
    }()
    JournalEditor(entry: entry, bookID: "genesis")
        .modelContainer(PreviewData.container)
        .environment(\.dynamicTypeSize, .accessibility5)
}
