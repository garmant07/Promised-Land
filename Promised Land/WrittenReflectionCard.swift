import SwiftUI
import SwiftData

struct WrittenReflectionCard: View {
    let book: Book
    let chapter: Int
    let theme: ReaderTheme
    @Bindable var session: ChapterFinishSession
    let onSaved: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.isWideWindow) private var isWide
    private var selectedNotebook: JournalNotebook? {
        get { session.reflectionNotebook }
        nonmutating set { session.reflectionNotebook = newValue }
    }
    @State private var picker: JournalPickerRoute?
    @State private var newJournal: JournalSheetRoute?
    @State private var saving = false

    private var prompt: String { ReflectionData.prompts(bookID: book.id, chapter: chapter).prompts.first ?? ReflectionData.general[0] }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("REFLECTION · \(book.name.uppercased()) \(chapter)")
                .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6).foregroundStyle(theme.secondary)
            Text(prompt).font(ReaderFonts.ui(26, weight: .black))
                .padding(.top, 8).padding(.bottom, 16)
            TextEditor(text: $session.reflection)
                .font(ReaderFonts.bible(isWide ? 19 : 17, choice: .serif))
                .scrollContentBackground(.hidden).frame(minHeight: isWide ? 196 : 132)
                .padding(12)
                .background(theme.page, in: RoundedRectangle(cornerRadius: 18))
                .overlay { RoundedRectangle(cornerRadius: 18).stroke(theme.text, lineWidth: 2) }
                .accessibilityLabel("Your reflection")
            Text("Saved privately in your journal.")
                .font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary).padding(.top, 10)
            Button { picker = JournalPickerRoute() } label: {
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 3).fill(Color(hex: "B58FD0")).frame(width: 14, height: 20)
                    Text(selectedNotebook?.name ?? "Choose a journal").font(ReaderFonts.ui(16, weight: .semibold))
                    Spacer()
                    Text("Change ›").font(ReaderFonts.ui(14, weight: .semibold)).foregroundStyle(theme.secondary)
                }
                .padding(.horizontal, 16).frame(minHeight: 52)
                .overlay { RoundedRectangle(cornerRadius: 16).stroke(theme.line, lineWidth: 1) }
            }
            .buttonStyle(.plain).padding(.top, 12)
            Spacer(minLength: 24)
            Button("Save and count it", action: save)
                .keyboardShortcut(Shortcuts.saveNote.key, modifiers: Shortcuts.saveNote.modifiers)
                .buttonStyle(FinishActionStyle(theme: theme))
                .disabled(!session.canSaveReflection || saving)
                .opacity(session.canSaveReflection ? 1 : 0.55)
        }
        .foregroundStyle(theme.text)
        .padding(.horizontal, 22).padding(.top, 26).padding(.bottom, 24)
        .onAppear {
            if selectedNotebook == nil { selectedNotebook = try? JournalStore.preferredNotebook(in: context, bookID: book.id) }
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
        guard session.canSaveReflection, !saving else { return }
        saving = true
        guard let saved = session.saveReflection({
            let notebook = try selectedNotebook ?? JournalStore.preferredNotebook(in: context, bookID: book.id)
            try JournalStore.save(in: context, notebook: notebook, text: session.reflection,
                                  bookID: book.id, chapter: chapter, prompt: prompt)
        }) else { saving = false; return }
        // The existing rule: note-save failure never prevents the chapter counting.
        if saved { Haptics.play(.answerRight) }
        onSaved(saved)
        if !saved { JournalSaveNotice.shared.isPresented = true }
    }
}

#Preview("Written reflection · Clay") {
    WrittenReflectionCard(book: BibleCatalog.books[0], chapter: 1, theme: .clay,
                          session: ChapterFinishSession(), onSaved: { _ in })
        .background(ReaderTheme.clay.card).modelContainer(PreviewData.container)
}
