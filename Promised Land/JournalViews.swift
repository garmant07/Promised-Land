import SwiftUI
import SwiftData

private extension JournalNotebookColor {
    static let names = ["Lavender", "Blue", "Wheat", "Clay", "Sage", "Rose", "Teal", "Walnut"]

    static func color(at index: Int) -> Color {
        let colors: [Color] = [.lavender, Color(hex: "#93AECF"), .wheat, .terracotta, .olive,
                               Color(hex: "#C98B8B"), .water, .primaryBrown]
        return colors[index % colors.count]
    }

    static func name(at index: Int) -> String { names[index % names.count] }
}

// MARK: - Reflection card

/// Optional, skippable questions after reading a chapter. Answers become journal entries.
struct ReflectionCard: View {
    @Environment(\.appTheme) private var theme
    let book: Book
    let chapter: Int
    /// Called after something is saved (the reading check counts a reflection).
    var onSaved: (() -> Void)? = nil

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var answers: [String] = ["", ""]
    @State private var saveFailed = false
    // If a later answer fails, retry only the answers that have not already saved.
    @State private var savedAnswers: Set<Int> = []
    @State private var selectedNotebook: JournalNotebook?
    @State private var picker: JournalPickerRoute?
    @State private var newJournal: JournalSheetRoute?
    @FocusState private var focused: Int?

    var body: some View {
        let (prompts, specific) = ReflectionData.prompts(bookID: book.id, chapter: chapter)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 8) {
                        Text("Reflect on \(book.name) \(chapter)")
                            .font(.serifTitle(.title2))
                            .foregroundStyle(theme.text)
                        if let specific { DraftBadge(item: specific) }
                    }
                    Text("Take a moment, or skip. Anything you write is saved privately in your journal.")
                        .font(.subheadline)
                        .foregroundStyle(theme.secondary)

                    ForEach(prompts.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(prompts[i])
                                .font(.system(.headline, design: .serif))
                                .foregroundStyle(theme.text)
                                .fixedSize(horizontal: false, vertical: true)
                            TextEditor(text: $answers[i])
                                .focused($focused, equals: i)
                                .disabled(savedAnswers.contains(i))
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 96)
                                .padding(8)
                                .background(theme.page, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .accessibilityLabel(prompts[i])
                        }
                        .cardStyle()
                    }

                    if saveFailed {
                        Text("Couldn't save your note. Please try again.")
                            .foregroundStyle(theme.secondary)
                    }
                    JournalDestinationRow(name: selectedNotebook?.name ?? "Choose a journal") {
                        picker = JournalPickerRoute()
                    }
                    Button("Save to journal") { save(prompts) }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(answers.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                    Button("Skip") { dismiss() }
                        .font(.subheadline)
                        .foregroundStyle(theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(16)
            }
            .themedScreen()
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                selectedNotebook = try? JournalStore.preferredNotebook(in: context, bookID: book.id)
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
            .tint(theme.accent)
        }
    }

    private func save(_ prompts: [String]) {
        saveFailed = false
        do {
            let notebook = try selectedNotebook ?? JournalStore.preferredNotebook(in: context, bookID: book.id)
            for (index, pair) in zip(prompts, answers).enumerated() {
                guard !savedAnswers.contains(index) else { continue }
                let text = pair.1.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { continue }
                try JournalStore.save(in: context, notebook: notebook, text: text,
                                      bookID: book.id, chapter: chapter, prompt: pair.0)
                savedAnswers.insert(index)
                Haptics.play(.confirm)
            }
            onSaved?()
            dismiss()
        } catch {
            saveFailed = true
        }
    }
}

// MARK: - Library (journals on shelves)

/// A journal notebook represented as a spine on a journal shelf.
struct JournalVolume: Identifiable, Hashable {
    let id: String
    let title: String
    let count: Int
    let notebookID: UUID?
    let shelfID: UUID?
    let colorIndex: Int?
    let created: Date?

    init(id: String, title: String, count: Int, notebookID: UUID? = nil, shelfID: UUID? = nil,
         colorIndex: Int? = nil, created: Date? = nil) {
        self.id = id
        self.title = title
        self.count = count
        self.notebookID = notebookID
        self.shelfID = shelfID
        self.colorIndex = colorIndex
        self.created = created
    }

    var bookID: String? { id == "free" ? nil : id }
}

struct LibraryShelfView: View {
    @Environment(\.appTheme) private var theme
    @Query(sort: \JournalShelf.created) private var shelves: [JournalShelf]
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sheet: JournalSheetRoute?
    @State private var actionMenu: JournalActionMenuTarget?
    @State private var navigationPath = NavigationPath()

    private var volumesByShelf: [(JournalShelf, [JournalVolume])] {
        shelves.filter { $0.modelContext != nil }.map { shelf in
            let volumes = shelf.notebooks
                .filter { $0.modelContext != nil }
                .sorted { $0.created < $1.created }
                .map { JournalVolume(id: $0.id.uuidString, title: $0.name, count: $0.entries.count,
                                     notebookID: $0.id, shelfID: shelf.id, colorIndex: $0.colorIndex,
                                     created: $0.created) }
            return (shelf, volumes)
        }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Your journals")
                        .font(.serifTitle(.title2))
                        .foregroundStyle(theme.text)
                    Text("Kept on this device. Choose a journal to open only the entries filed in it.")
                        .font(.subheadline)
                        .foregroundStyle(theme.secondary)
                    ForEach(volumesByShelf, id: \.0.id) { shelf, volumes in
                        HStack(spacing: 8) {
                            LibraryShelfLabel(title: shelf.label, systemImage: "books.vertical")
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .accessibilityAction(named: "Rename") {
                                    sheet = JournalSheetRoute(kind: .renameShelf(shelf.id))
                                }
                                .accessibilityAction(named: "Delete shelf") {
                                    sheet = JournalSheetRoute(kind: .deleteShelf(shelf.id))
                                }

                            GeometryReader { proxy in
                                Button {
                                    openMenu(.shelf(id: shelf.id, title: shelf.label),
                                             anchor: proxy.frame(in: .named("journalPage")))
                                } label: {
                                    Image(systemName: "ellipsis")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(theme.accent)
                                        .frame(width: 28, height: 28)
                                        .background(theme.card, in: Circle())
                                        .frame(width: 44, height: 44)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("More options for \(shelf.label)")
                            }
                            .frame(width: 44, height: 44)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        shelfSpines(volumes, shelf: shelf)
                    }
                }
                .padding(16)
            }
            .themedScreen()
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: JournalVolume.self) { JournalBookView(volume: $0) }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }.tint(theme.accent)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { sheet = JournalSheetRoute(kind: .newShelf) } label: { Label("Shelf", systemImage: "plus") }
                        .tint(theme.accent)
                }
            }
            .sheet(item: $sheet) { route in
                switch route.kind {
                case .newShelf:
                    NewShelfSheet { label in
                        context.insert(JournalShelf(label: label)); try? context.save()
                    }
                case .renameShelf(let id):
                    if let shelf = shelves.first(where: { $0.id == id }) {
                        RenameShelfSheet(title: shelf.label) { label in shelf.label = label; try? context.save() }
                    }
                case .newJournal(let shelfID):
                    NewJournalSheet(initialShelf: shelves.first { $0.id == shelfID }) { name, shelf, colorIndex in
                        context.insert(JournalNotebook(name: name, shelf: shelf, colorIndex: colorIndex)); try? context.save()
                    }
                case .renameJournal(let id):
                    if let journal = shelves.flatMap(\.notebooks).first(where: { $0.id == id }) {
                        RenameJournalSheet(title: journal.name) { name in journal.name = name; try? context.save() }
                    }
                case .colorJournal(let id):
                    if let journal = shelves.flatMap(\.notebooks).first(where: { $0.id == id }) {
                        JournalColorSheet(notebook: journal)
                    }
                case .moveJournal(let id):
                    if let journal = shelves.flatMap(\.notebooks).first(where: { $0.id == id }) {
                        MoveJournalSheet(notebook: journal, shelves: shelves) { shelf in journal.shelf = shelf; try? context.save() }
                    }
                case .deleteShelf(let id):
                    if let shelf = shelves.first(where: { $0.id == id }) {
                        DeleteShelfSheet(shelf: shelf, otherShelves: shelves.filter { $0.id != id },
                                         onDeleteEmpty: { delete(shelf) },
                                         onMoveAndDelete: { target in
                            let deleted = withAnimation { try? JournalStore.moveJournalsAndDeleteShelf(in: context, shelf: shelf, to: target) }
                            if deleted == true { Haptics.play(.deleteConfirmed) }
                        })
                    }
                }
            }
            .tint(theme.accent)
            .coordinateSpace(name: "journalPage")
            .overlay {
                if let actionMenu {
                    JournalActionMenuOverlay(
                        target: actionMenu,
                        reduceMotion: reduceMotion,
                        onDismiss: closeMenu,
                        onAction: chooseAction
                    )
                }
            }
            .hapticFeedback(trigger: actionMenu?.id) { _, id in id == nil ? nil : .confirm }
            .onChange(of: scenePhase) { _, phase in
                if phase != .active { closeMenu() }
            }
            .onChange(of: shelves.map { $0.id }) { _, ids in
                if case .shelf(let id, _) = actionMenu?.kind, !ids.contains(id) {
                    closeMenu()
                }
            }
            .onChange(of: shelves.flatMap { $0.notebooks }.map { $0.id }) { _, ids in
                if case .journal(let id, _, _) = actionMenu?.kind, !ids.contains(id) {
                    closeMenu()
                }
            }
        }
    }

    private func openMenu(_ kind: JournalActionMenuTarget.Kind, anchor: CGRect) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) {
            actionMenu = JournalActionMenuTarget(kind: kind, anchor: anchor)
        }
    }

    private func closeMenu() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) {
            actionMenu = nil
        }
    }

    private func chooseAction(_ action: JournalActionMenuAction) {
        guard let actionMenu else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15), completionCriteria: .logicallyComplete) {
            self.actionMenu = nil
        } completion: {
            route(action, for: actionMenu)
        }
    }

    private func route(_ action: JournalActionMenuAction, for target: JournalActionMenuTarget) {
        switch (target.kind, action) {
        case (.journal(let id, _, _), .rename): sheet = JournalSheetRoute(kind: .renameJournal(id))
        case (.journal(let id, _, _), .colour): sheet = JournalSheetRoute(kind: .colorJournal(id))
        case (.journal(let id, _, _), .moveToShelf): sheet = JournalSheetRoute(kind: .moveJournal(id))
        case (.shelf(let id, _), .rename): sheet = JournalSheetRoute(kind: .renameShelf(id))
        case (.shelf(let id, _), .deleteShelf): sheet = JournalSheetRoute(kind: .deleteShelf(id))
        default: break
        }
    }

    private func shelfSpines(_ items: [JournalVolume], shelf: JournalShelf) -> some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(items) { volume in
                        JournalLongPressCapture(content: spine(volume), onTap: {
                            navigationPath.append(volume)
                        }) { anchor in
                            let id = volume.notebookID ?? UUID()
                            let color = JournalNotebookColor.color(at: volume.colorIndex ?? JournalNotebookColor.automaticIndex(for: id))
                            openMenu(.journal(id: id, title: volume.title, color: color), anchor: anchor)
                        }
                        .accessibilityAddTraits(.isButton)
                        .accessibilityAction {
                            navigationPath.append(volume)
                        }
                        .accessibilityAction(named: "Rename") {
                            if let id = volume.notebookID { sheet = JournalSheetRoute(kind: .renameJournal(id)) }
                        }
                        .accessibilityAction(named: "Colour") {
                            if let id = volume.notebookID { sheet = JournalSheetRoute(kind: .colorJournal(id)) }
                        }
                        .accessibilityAction(named: "Move to shelf…") {
                            if let id = volume.notebookID { sheet = JournalSheetRoute(kind: .moveJournal(id)) }
                        }
                    }
                    JournalShelfAddSpine { sheet = JournalSheetRoute(kind: .newJournal(shelf.id)) }
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, 12)
            LibraryPlank()
        }
    }

    private func spine(_ volume: JournalVolume) -> some View {
        let id = volume.notebookID ?? UUID(uuidString: volume.id) ?? UUID()
        let index = volume.colorIndex ?? JournalNotebookColor.automaticIndex(for: id)
        let color = JournalNotebookColor.color(at: index)
        let height: CGFloat = 128
        return VStack(spacing: 6) {
            Text(volume.title)
                .font(.system(.caption, design: .serif).weight(.semibold))
                .foregroundStyle(index == 7 ? ReaderTheme.cream.onText : ReaderTheme.cream.text)
                .rotationEffect(.degrees(-90))
                .fixedSize()
                .frame(width: 20, height: height - 40)
            Text("\(volume.count)")
                .font(.caption2.weight(.bold))
                .foregroundStyle(theme.onText)
                .frame(width: 24, height: 24)
                .background(theme.text.opacity(0.75), in: Circle())
        }
        .frame(width: 52, height: height)
        .background(color, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(volume.title), \(volume.count) \(volume.count == 1 ? "entry" : "entries")")
    }

    private func delete(_ shelf: JournalShelf) {
        let deleted = withAnimation { try? JournalStore.deleteEmptyShelf(in: context, shelf: shelf) }
        if deleted == true { Haptics.play(.deleteConfirmed) }
    }
}

/// One journal notebook: page through only the entries filed in it.
struct JournalBookView: View {
    @Environment(\.appTheme) private var theme
    let volume: JournalVolume
    /// Opens at this page, if given.
    var startAt: UUID? = nil

    @Query(sort: \JournalEntry.created) private var all: [JournalEntry]
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var editing: JournalEntry?
    @State private var addingPage: JournalPageRoute?
    @State private var continuing: JournalContinuationRoute?
    @State private var confirmingDelete = false

    private var entries: [JournalEntry] {
        let filtered: [JournalEntry]
        if let notebookID = volume.notebookID {
            filtered = all.filter { $0.notebook?.id == notebookID }
        } else {
            filtered = all.filter { $0.bookID == volume.bookID }
        }
        return JournalStore.sortedPages(filtered)
    }

    private var startDate: Date {
        JournalPresentation.startDate(journalCreated: volume.created ?? .now,
                                      oldestPageDate: entries.map(\.created).min())
    }

    var body: some View {
        VStack(spacing: 0) {
            JournalBookHeader(title: volume.title, startDate: startDate, pageCount: entries.count)
            Divider().overlay(theme.line)
                .padding(.horizontal, 22)
            if entries.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Text("No pages yet")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.text)
                    Text("Started \(startDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.footnote)
                        .foregroundStyle(theme.secondary)
                    Text("Write your first page.")
                        .foregroundStyle(theme.secondary)
                    Button("Add a page") { addingPage = JournalPageRoute() }
                        .buttonStyle(PrimaryButtonStyle())
                }
                Spacer()
            } else {
                TabView(selection: $page) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        JournalPageView(entry: entry) { continuing = JournalContinuationRoute(source: entry) }.tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .themedScreen()
        .navigationTitle(volume.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: { Label("Journals", systemImage: "chevron.left") }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { addingPage = JournalPageRoute() } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add page")
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Button { editing = current } label: { Label("Edit", systemImage: "pencil") }
                    .disabled(current == nil)
                Spacer()
                Text("Page \(entries.isEmpty ? 0 : min(page, entries.count - 1) + 1) of \(entries.count)")
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
                Spacer()
                Button(role: .destructive) { confirmingDelete = true } label: { Label("Delete", systemImage: "trash") }
                    .disabled(current == nil)
            }
        }
        .tint(theme.accent)
        .onAppear {
            if let startAt, let index = entries.firstIndex(where: { $0.id == startAt }) { page = index }
        }
        .sheet(item: $editing) { JournalEditor(entry: $0, bookID: volume.bookID) }
        .sheet(item: $addingPage) { _ in JournalEditor(entry: nil, bookID: volume.bookID, notebookID: volume.notebookID) }
        .sheet(item: $continuing) { route in
            ContinuedJournalEditor(source: route.source, journalName: volume.title,
                                   pageNumber: min(page, max(0, entries.count - 1)) + 1) { saved in
                let select = { page = entries.firstIndex(where: { $0.id == saved.id }) ?? page }
                if reduceMotion {
                    select()
                } else {
                    withAnimation { select() }
                }
            }
        }
        .confirmationDialog("Delete this page?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                guard let current, current.modelContext != nil else { return }
                withAnimation {
                    context.delete(current)
                    if (try? context.save()) != nil { Haptics.play(.deleteConfirmed) }
                    page = max(0, page - 1)
                }
            }
        }
    }

    private var current: JournalEntry? { entries.indices.contains(page) ? entries[page] : nil }
}

/// A single page, like a sheet of paper.
struct JournalPageView: View {
    @Environment(\.appTheme) private var theme
    let entry: JournalEntry
    let continuePage: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(JournalPresentation.pageDetails(for: entry))
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
                if let prompt = entry.prompt {
                    Text(prompt)
                        .font(.system(.subheadline, design: .serif).italic())
                        .foregroundStyle(theme.secondary)
                }
                Text(entry.text)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(theme.text)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(action: continuePage) {
                    Label("Continue on a new page", systemImage: "plus")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.accent)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(theme.line, style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                        }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.page)
    }
}

enum JournalPresentation {
    static func startDate(journalCreated: Date, oldestPageDate: Date?) -> Date {
        min(journalCreated, oldestPageDate ?? journalCreated)
    }

    @MainActor static func pageDetails(for entry: JournalEntry) -> String {
        let date = entry.created.formatted(date: .abbreviated, time: .omitted)
        let reference = entry.reference
        let base = reference.map { "\($0) · \(date)" } ?? date
        return entry.isContinuation ? "\(base) · continued" : base
    }
}

private struct JournalBookHeader: View {
    @Environment(\.appTheme) private var theme
    let title: String
    let startDate: Date
    let pageCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.serifTitle(.title2))
                .foregroundStyle(theme.text)
            Text("Started \(startDate.formatted(date: .abbreviated, time: .omitted)) · \(pageCount) \(pageCount == 1 ? "page" : "pages")")
                .font(.footnote)
                .foregroundStyle(theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }
}

private struct JournalPageRoute: Identifiable {
    let id = UUID()
}

private struct JournalContinuationRoute: Identifiable {
    let id = UUID()
    let source: JournalEntry
}

/// Write or edit a page. For a book volume, the page can be tied to a chapter.
struct JournalEditor: View {
    @Environment(\.appTheme) private var theme
    let entry: JournalEntry?
    let bookID: String?
    var notebookID: UUID? = nil

    @Query(sort: \JournalNotebook.created) private var notebooks: [JournalNotebook]
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var chapter = 0 // 0 = whole book
    @State private var saveFailed = false
    @State private var selectedNotebook: JournalNotebook?
    @State private var picker: JournalPickerRoute?
    @State private var newJournal: JournalSheetRoute?

    private var journalName: String {
        selectedNotebook?.name
            ?? notebooks.first { $0.id == notebookID }?.name
            ?? entry?.notebook?.name
            ?? "Journal"
    }

    private var popupTitle: String {
        entry == nil ? "New page" : "Edit page"
    }

    private var popupHint: String {
        if let entry {
            return "\(journalName) · \(entry.created.formatted(date: .abbreviated, time: .omitted))"
        }
        return "\(journalName) · today"
    }

    private var isBlank: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                JournalPopupHeader(title: popupTitle, hint: popupHint, graphic: .page)
                    .padding(.bottom, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if let bookID, let book = BibleCatalog.book(id: bookID) {
                            Text("Chapter")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.secondary)
                            Picker("Chapter", selection: $chapter) {
                                Text("\(book.name) (whole book)")
                                    .foregroundStyle(theme.secondary)
                                    .tag(0)
                                ForEach(Array(book.chapterNumbers), id: \.self) {
                                    Text("\(book.name) \($0)")
                                        .foregroundStyle(theme.secondary)
                                        .tag($0)
                                }
                            }
                            .tint(theme.accent)
                            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                            .padding(.horizontal, 14)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        if entry == nil && notebookID == nil {
                            Text("Save to")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.secondary)
                            JournalDestinationRow(name: selectedNotebook?.name ?? "Choose a journal") {
                                picker = JournalPickerRoute()
                            }
                        }

                        if let prompt = entry?.prompt {
                            Text(prompt)
                                .font(.system(.subheadline, design: .serif).italic())
                                .foregroundStyle(theme.secondary)
                        }

                        if saveFailed {
                            Text("Couldn't save your note. Please try again.")
                                .foregroundStyle(theme.secondary)
                        }

                        TextEditor(text: $text)
                            .foregroundStyle(theme.text)
                            .tint(theme.accent)
                            .scrollContentBackground(.hidden)
                            .padding(10)
                            .frame(minHeight: 260)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .accessibilityLabel("Journal text")
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: entry == nil ? "Save page" : "Save changes", isDisabled: isBlank) {
                    save()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .onAppear {
                text = entry?.text ?? ""
                chapter = entry?.chapter ?? 0
                if entry == nil && notebookID == nil {
                    selectedNotebook = try? JournalStore.preferredNotebook(in: context, bookID: bookID)
                }
            }
            .sheet(item: $picker) { _ in
                JournalDestinationPicker(bookID: bookID, onSelected: { selectedNotebook = $0 },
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
            .themedScreen()
            .tint(theme.accent)
        }
    }

    private func save() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        saveFailed = false
        do {
            if let entry {
                let changed = entry.text != trimmed || entry.chapter != (chapter == 0 ? nil : chapter)
                let previous = (entry.text, entry.chapter, entry.updated)
                entry.text = trimmed
                entry.chapter = chapter == 0 ? nil : chapter
                entry.updated = .now
                do { try context.save() }
                catch {
                    entry.text = previous.0
                    entry.chapter = previous.1
                    entry.updated = previous.2
                    throw error
                }
                if changed { Haptics.play(.confirm) }
            } else {
                let notebook = try selectedNotebook ?? (notebookID.flatMap { id in
                    try? context.fetch(FetchDescriptor<JournalNotebook>()).first { $0.id == id }
                }) ?? JournalStore.preferredNotebook(in: context, bookID: bookID)
                try JournalStore.save(in: context, notebook: notebook, text: trimmed,
                                      bookID: bookID, chapter: chapter == 0 ? nil : chapter)
                Haptics.play(.confirm)
            }
            dismiss()
        } catch {
            saveFailed = true
        }
    }
}

/// The deliberately smaller editor used when a page continues an existing page.
private struct ContinuedJournalEditor: View {
    @Environment(\.appTheme) private var theme
    let source: JournalEntry
    let journalName: String
    let pageNumber: Int
    let onSaved: (JournalEntry) -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var saveFailed = false

    private var isBlank: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                JournalPopupHeader(title: "New page",
                                   hint: "\(journalName) · continues page \(pageNumber)",
                                   graphic: .page)
                    .padding(.bottom, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if let reference = source.reference {
                            Text("\(reference) · today")
                                .font(.footnote)
                                .foregroundStyle(theme.secondary)
                        }
                        if saveFailed {
                            Text("Couldn't save your note. Please try again.")
                                .font(.footnote)
                                .foregroundStyle(theme.secondary)
                        }
                        TextEditor(text: $text)
                            .font(.system(.body, design: .serif))
                            .foregroundStyle(theme.text)
                            .tint(theme.accent)
                            .scrollContentBackground(.hidden)
                            .padding(10)
                            .frame(minHeight: 260)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .accessibilityLabel("Journal text")
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Save page", isDisabled: isBlank) {
                    save()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .onAppear { text = "" }
            .themedScreen()
            .tint(theme.accent)
        }
    }

    private func save() {
        saveFailed = false
        do {
            let saved = try JournalStore.continuePage(in: context, from: source, text: text)
            Haptics.play(.confirm)
            onSaved(saved)
            dismiss()
        } catch {
            saveFailed = true
        }
    }
}

#Preview("Library") {
    LibraryShelfView()
        .modelContainer(PreviewData.container)
}

import SwiftUI
import SwiftData

struct JournalPickerRoute: Identifiable {
    let id = UUID()
}

struct JournalDestinationRow: View {
    @Environment(\.appTheme) private var theme
    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text("Save to: \(name)")
                    .foregroundStyle(theme.text)
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundStyle(theme.secondary)
            }
            .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 12)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct JournalSheetRoute: Identifiable {
    enum Kind {
        case newShelf
        case renameShelf(UUID)
        case newJournal(UUID?)
        case renameJournal(UUID)
        case colorJournal(UUID)
        case moveJournal(UUID)
        case deleteShelf(UUID)
    }

    let id = UUID()
    let kind: Kind
}

struct JournalDestinationPicker: View {
    @Environment(\.appTheme) private var theme
    let bookID: String?
    let onSelected: (JournalNotebook) -> Void
    let onNewJournal: (JournalShelf?) -> Void

    @Query(sort: \JournalShelf.created) private var shelves: [JournalShelf]

    init(bookID: String?, onSelected: @escaping (JournalNotebook) -> Void,
         onNewJournal: @escaping (JournalShelf?) -> Void) {
        self.bookID = bookID
        self.onSelected = onSelected
        self.onNewJournal = onNewJournal
    }
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                JournalPopupHeader(title: "Save to", hint: "Choose a journal for this note.", graphic: .saveTo(.lavender))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 8)

                List {
                    ForEach(shelves, id: \.id) { shelf in
                        Section {
                            ForEach(shelf.notebooks.sorted { $0.created < $1.created }, id: \.id) { notebook in
                                Button {
                                    onSelected(notebook)
                                    dismiss()
                                } label: {
                                    Label(notebook.name, systemImage: "book.closed")
                                        .foregroundStyle(theme.text)
                                }
                            }
                        } header: {
                            Text(shelf.label)
                                .foregroundStyle(theme.secondary)
                        }
                    }
                    Button("New journal…") {
                        dismiss()
                        onNewJournal(shelves.first)
                    }
                    .foregroundStyle(theme.accent)
                }
                .listRowBackground(theme.card)
                .scrollContentBackground(.hidden)
                .background(theme.page)
            }
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

private struct JournalPreviewSpine: View {
    @Environment(\.appTheme) private var theme
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Color.clear.frame(width: 20, height: 88)
            Text("0")
                .font(.caption2.weight(.bold))
                .foregroundStyle(theme.onText)
                .frame(width: 24, height: 24)
                .background(theme.text.opacity(0.75), in: Circle())
        }
        .frame(width: 52, height: 128)
        .background(color, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .accessibilityHidden(true)
    }
}

private struct JournalColorSwatches: View {
    @Environment(\.appTheme) private var theme
    @Binding var selection: Int?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<JournalNotebookColor.paletteCount, id: \.self) { index in
                Button {
                    selection = index
                } label: {
                    Circle()
                        .fill(JournalNotebookColor.color(at: index))
                        .frame(width: 36, height: 36)
                        .overlay {
                            if selection == index {
                                Circle()
                                    .stroke(theme.page, lineWidth: 5)
                                    .padding(-4)
                                Circle()
                                    .stroke(theme.line, lineWidth: 1.5)
                                    .padding(-4)
                            }
                        }
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(JournalNotebookColor.name(at: index))
                .accessibilityAddTraits(selection == index ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct JournalShelfSelection: View {
    @Environment(\.appTheme) private var theme
    let shelves: [JournalShelf]
    let selectedShelf: JournalShelf?
    let select: (UUID) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(shelves.enumerated()), id: \.element.id) { index, shelf in
                Button { select(shelf.id) } label: {
                    HStack {
                        Text(shelf.label)
                            .foregroundStyle(theme.text)
                        Spacer()
                        if shelf.id == selectedShelf?.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(theme.accent)
                        }
                    }
                    .frame(minHeight: 48)
                }
                .buttonStyle(.plain)
                if index < shelves.count - 1 {
                    Divider().overlay(theme.line)
                }
            }
        }
        .padding(.horizontal, 14)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct NewShelfSheet: View {
    @Environment(\.appTheme) private var theme
    var onCreate: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var label = ""

    private var trimmedLabel: String {
        label.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                JournalPopupHeader(title: "New shelf", hint: "A place to group journals.", graphic: .shelf)

                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Shelf label")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                        TextField("Shelf label", text: $label, prompt: Text("Shelf label").foregroundStyle(theme.secondary))
                            .textInputAutocapitalization(.words)
                            .foregroundStyle(theme.text)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Create shelf", isDisabled: trimmedLabel.isEmpty) {
                    onCreate(trimmedLabel)
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct NewJournalSheet: View {
    @Environment(\.appTheme) private var theme
    let initialShelf: JournalShelf?
    var onCreate: (String, JournalShelf, Int?) -> Void

    @Query(sort: \JournalShelf.created) private var shelves: [JournalShelf]
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedShelfID: UUID?
    @State private var selectedColorIndex: Int?

    private var selectedShelf: JournalShelf? {
        shelves.first { $0.id == selectedShelfID } ?? initialShelf ?? shelves.first
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                JournalPopupHeader(title: "New journal", hint: "Name it and pick a colour.", graphic: .journal(JournalNotebookColor.color(at: selectedColorIndex ?? 0)))
                    .padding(.bottom, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                        TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(theme.secondary))
                            .textInputAutocapitalization(.words)
                            .foregroundStyle(theme.text)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                        Text("Colour")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                            .padding(.top, 4)
                        JournalColorSwatches(selection: $selectedColorIndex)

                        Text("Shelf")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                            .padding(.top, 4)
                        JournalShelfSelection(shelves: shelves, selectedShelf: selectedShelf) {
                            selectedShelfID = $0
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .onAppear { selectedShelfID = initialShelf?.id ?? shelves.first?.id }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Create journal", isDisabled: trimmedName.isEmpty || selectedShelf == nil) {
                    guard let shelf = selectedShelf else { return }
                    onCreate(trimmedName, shelf, selectedColorIndex)
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct RenameJournalSheet: View {
    @Environment(\.appTheme) private var theme
    let title: String
    var onRename: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name: String

    init(title: String, onRename: @escaping (String) -> Void) {
        self.title = title
        self.onRename = onRename
        _name = State(initialValue: title)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                JournalPopupHeader(title: "Rename journal", hint: "Give this journal a new label.", graphic: .journal(.lavender))

                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                        TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(theme.secondary))
                            .textInputAutocapitalization(.words)
                            .foregroundStyle(theme.text)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Save", isDisabled: trimmedName.isEmpty) {
                    onRename(trimmedName)
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct JournalColorSheet: View {
    @Environment(\.appTheme) private var theme
    let notebook: JournalNotebook
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name: String
    @State private var selectedColorIndex: Int?

    init(notebook: JournalNotebook) {
        self.notebook = notebook
        _name = State(initialValue: notebook.name)
        _selectedColorIndex = State(initialValue: notebook.colorIndex)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                JournalPopupHeader(title: "Edit journal", hint: "Change its name or colour.",
                                   graphic: .journal(JournalNotebookColor.color(at: selectedColorIndex ?? JournalNotebookColor.automaticIndex(for: notebook.id))))
                    .padding(.bottom, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                        TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(theme.secondary))
                            .textInputAutocapitalization(.words)
                            .foregroundStyle(theme.text)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                        Text("Colour")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                            .padding(.top, 4)
                        JournalColorSwatches(selection: $selectedColorIndex)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Save changes", isDisabled: trimmedName.isEmpty) {
                    notebook.name = trimmedName
                    notebook.colorIndex = selectedColorIndex
                    try? context.save()
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct RenameShelfSheet: View {
    @Environment(\.appTheme) private var theme
    let title: String
    var onRename: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name: String

    init(title: String, onRename: @escaping (String) -> Void) {
        self.title = title
        self.onRename = onRename
        _name = State(initialValue: title)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                JournalPopupHeader(title: "Rename shelf", hint: "Give this shelf a new label.", graphic: .shelf)

                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Shelf label")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.secondary)
                        TextField("Shelf label", text: $name, prompt: Text("Shelf label").foregroundStyle(theme.secondary))
                            .textInputAutocapitalization(.words)
                            .foregroundStyle(theme.text)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 48)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Save", isDisabled: trimmedName.isEmpty) {
                    onRename(trimmedName)
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct MoveJournalSheet: View {
    @Environment(\.appTheme) private var theme
    let notebook: JournalNotebook
    let shelves: [JournalShelf]
    var onMove: (JournalShelf) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selectedShelfID: UUID?

    private var destinations: [JournalShelf] {
        shelves.filter { $0.id != notebook.shelf?.id }
    }

    private var selectedShelf: JournalShelf? {
        destinations.first { $0.id == selectedShelfID }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                JournalPopupHeader(title: "Move journal",
                                   hint: "Choose a shelf for \"\(notebook.name)\".",
                                   graphic: .move(JournalNotebookColor.color(at: notebook.colorIndex ?? JournalNotebookColor.automaticIndex(for: notebook.id))))
                ScrollView {
                    JournalShelfSelection(shelves: destinations, selectedShelf: selectedShelf) {
                        selectedShelfID = $0
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .background(theme.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                JournalPopupBottomButton(title: "Move", isDisabled: selectedShelf == nil) {
                    guard let selectedShelf else { return }
                    onMove(selectedShelf)
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(theme.page)
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct DeleteShelfSheet: View {
    @Environment(\.appTheme) private var theme
    let shelf: JournalShelf
    let otherShelves: [JournalShelf]
    var onDeleteEmpty: () -> Void
    var onMoveAndDelete: (JournalShelf) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selectedShelfID: UUID?

    private var selectedShelf: JournalShelf? {
        otherShelves.first { $0.id == selectedShelfID }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if shelf.notebooks.isEmpty || otherShelves.isEmpty {
                List {
                    if otherShelves.isEmpty {
                        Text("You need at least one shelf.")
                            .foregroundStyle(theme.secondary)
                    } else {
                        Section { Text("Delete “\(shelf.label)”?”").foregroundStyle(theme.text) }
                        Button("Delete shelf", role: .destructive) {
                            onDeleteEmpty()
                            dismiss()
                        }
                    }
                }
                .listRowBackground(theme.card)
                .scrollContentBackground(.hidden)
                .background(theme.page)
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    JournalPopupHeader(title: "Delete shelf",
                                       hint: "Move \(shelf.notebooks.count) journals to another shelf first.",
                                       graphic: .shelf)
                    ScrollView {
                        JournalShelfSelection(shelves: otherShelves, selectedShelf: selectedShelf) {
                            selectedShelfID = $0
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .background(theme.page.ignoresSafeArea())
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    JournalPopupBottomButton(title: "Move and delete shelf",
                                             isDisabled: selectedShelf == nil,
                                             color: Color.terracotta,
                                             role: .destructive) {
                        guard let selectedShelf else { return }
                        onMoveAndDelete(selectedShelf)
                        dismiss()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                    .background(theme.page)
                }
            }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(theme.accent)
                }
            }
            .themedScreen()
            .tint(theme.accent)
        }
    }
}

struct JournalShelfAddSpine: View {
    @Environment(\.appTheme) private var theme
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
            }
            .foregroundStyle(theme.accent)
            .frame(width: 52, height: 128)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                    .foregroundStyle(theme.accent.opacity(0.65))
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("New journal")
    }
}

#Preview("Journal picker") {
    JournalDestinationPicker(bookID: "john", onSelected: { _ in }, onNewJournal: { _ in })
        .modelContainer(PreviewData.container)
}

#Preview("Journal book") {
    NavigationStack {
        JournalBookView(volume: JournalVolume(id: UUID().uuidString, title: "My journals", count: 0))
    }
    .modelContainer(PreviewData.container)
}
