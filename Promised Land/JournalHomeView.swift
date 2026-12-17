import SwiftUI
import SwiftData
import UIKit

/// Journal navigation keeps the same editor and the same saved notebooks.
struct JournalHomeView: View {
    var body: some View {
        JournalLockGate {
            NavigationStack {
                JournalHomeContent(scope: .all, isRoot: true)
            }
        }
        .presentationDetents([.large])
    }
}

struct JournalHomeContent: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    let scope: JournalScope
    var isRoot = false
    @AppStorage(JournalHomePreferences.viewKey) private var viewAs = JournalHomePreferences.defaultView
    @AppStorage(JournalHomePreferences.sortKey) private var sortBy = JournalSort.edited.rawValue
    @AppStorage(JournalHomePreferences.groupKey) private var groupByDate = true
    @State private var filter = JournalFilter.all
    @State private var sections: [JournalDateSection] = []
    @State private var summary = JournalSummary()
    @State private var entryCount = 0
    @State private var editor: JournalHomeEditorRoute?
    @State private var management: JournalSheetRoute?
    @State private var move: JournalMoveRoute?
    @State private var pendingDelete: [JournalEntry] = []
    @State private var selecting = false
    @State private var selected: Set<UUID> = []
    @State private var errorMessage: String?
    @State private var searching = false
    @State private var refreshID = UUID()

    private var displayTitle: String {
        if case .notebook(let id, _) = scope {
            return summary.notebooks.first(where: { $0.notebookID == id })?.title ?? scope.title
        }
        return scope.title
    }

    private var sort: JournalSort { JournalSort(rawValue: sortBy) ?? .edited }
    private var showsShelves: Bool { scope == .all && viewAs == "shelves" && !selecting }

    var body: some View {
        Group {
            if searching {
                JournalSearchScreen(scope: scope, scopeTitle: displayTitle) {
                    searching = false
                    refresh()
                }
            } else {
                mainContent
            }
        }
        .background(theme.page.ignoresSafeArea())
        .toolbar {
            if scope != .all {
                ToolbarItem(placement: .principal) { Text(displayTitle).foregroundStyle(theme.text) }
            }
            if selecting {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { selecting = false; selected.removeAll() }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar((isRoot && !selecting) || searching ? .hidden : .visible, for: .navigationBar)
        .themedScreen()
        .tint(theme.accent)
        .sheet(item: $editor, onDismiss: refresh) { route in
            if let volume = route.volume {
                JournalBookView(volume: volume)
            } else {
                JournalEditor(entry: route.entry, bookID: scope.bookID, notebookID: route.notebookID)
            }
        }
        .sheet(item: $management, onDismiss: refresh) { route in
            JournalManagementSheet(route: route)
        }
        .sheet(item: $move, onDismiss: refresh) { route in
            JournalEntryMoveSheet(entries: route.entries)
        }
        .confirmationDialog("Delete \(pendingDelete.count == 1 ? "entry" : "entries")?",
                            isPresented: Binding(get: { !pendingDelete.isEmpty },
                                                 set: { if !$0 { pendingDelete = [] } }),
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) { confirmDelete() }
            Button("Cancel", role: .cancel) { pendingDelete = [] }
        } message: {
            Text("This can't be undone. Your reading and your island aren't affected.")
        }
        .task(id: refreshID) { load() }
        .onAppear { refresh() }
        .onChange(of: filter) { _, _ in refresh() }
        .onChange(of: sortBy) { _, _ in refresh() }
        .onChange(of: groupByDate) { _, _ in refresh() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { refresh() } }
    }

    private var mainContent: some View {
        VStack(spacing: 0) {
            JournalHomeHeading(title: displayTitle, showsFilters: !showsShelves,
                               filter: $filter, books: summary.books, search: { searching = true }) {
                menu
            }
            if let errorMessage {
                Text(errorMessage).font(.footnote).foregroundStyle(theme.accent).padding(12)
            }
            if showsShelves {
                LibraryShelfView(summary: summary) { management = $0 }
            } else {
                JournalHomeList(sections: sections, selecting: selecting, selected: $selected,
                                sort: sort, empty: summary.total == 0,
                                open: { editor = JournalHomeEditorRoute(entry: $0, notebookID: nil) },
                                pin: pin, move: { move = JournalMoveRoute(entries: [$0]) },
                                delete: { pendingDelete = [$0] })
            }
            JournalHomeBottom(count: showsShelves ? summary.total : entryCount, selecting: selecting, selectionCount: selected.count,
                              add: newEntry, move: moveSelected, delete: deleteSelected)
        }
    }

    private var menu: some View {
        Menu {
            Section("View as") {
                Toggle("List", systemImage: "list.bullet", isOn: Binding(
                    get: { viewAs == "list" }, set: { if $0 { viewAs = "list" } }))
                Toggle("Shelves", systemImage: "books.vertical", isOn: Binding(
                    get: { viewAs == "shelves" }, set: { if $0 { viewAs = "shelves" } }))
            }
            Section("Sort by") {
                ForEach(JournalSort.allCases) { sort in
                    Toggle(sort.title, isOn: Binding(
                        get: { sortBy == sort.rawValue },
                        set: { if $0 { sortBy = sort.rawValue } }))
                }
            }
            Toggle("Group by date", isOn: $groupByDate)
            Button("Select entries", systemImage: "checkmark.circle") { selecting = true }
            Button("New journal", systemImage: "plus") {
                management = JournalSheetRoute(kind: .newJournal(nil))
            }
            if case .notebook(let id, _) = scope {
                Button("Read as pages", systemImage: "book") {
                    if let volume = summary.notebooks.first(where: { $0.notebookID == id }) {
                        editor = JournalHomeEditorRoute(entry: nil, notebookID: id, volume: volume)
                    }
                }
            }
        } label: {
            Image(systemName: "ellipsis").font(.body.bold())
                .frame(width: 44, height: 44).background(theme.chip, in: Circle())
        }
        .menuOrder(.fixed)
        .accessibilityLabel("Sort and view options")
    }

    private func refresh() { refreshID = UUID() }

    private func load() {
        do {
            #if DEBUG
            try JournalHomeFixtures.seedIfRequested(in: context)
            #endif
            let entries = try JournalStore.homeEntries(in: context, scope: scope, filter: filter, sort: sort)
            sections = JournalStore.dateSections(entries, sort: sort, grouped: groupByDate)
            summary = try JournalStore.journalSummary(in: context)
            entryCount = entries.count
            errorMessage = nil
        } catch {
            errorMessage = "Couldn't load your journal. Please try again."
        }
    }

    private func newEntry() {
        do {
            let notebookID: UUID
            if case .notebook(let id, _) = scope { notebookID = id }
            else { notebookID = try JournalStore.defaultNotebook(in: context, bookID: nil).id }
            editor = JournalHomeEditorRoute(entry: nil, notebookID: notebookID)
        } catch { errorMessage = "Couldn't open a new entry. Please try again." }
    }

    private func pin(_ entry: JournalEntry) {
        do {
            try JournalStore.setPinned(entry, !entry.pinned)
            Haptics.play(.confirm)
            refresh()
        } catch { errorMessage = "Couldn't save that change. Please try again." }
    }

    private func selectedEntries() -> [JournalEntry] {
        sections.flatMap(\.entries).filter { selected.contains($0.id) }
    }

    private func moveSelected() { move = JournalMoveRoute(entries: selectedEntries()) }
    private func deleteSelected() { pendingDelete = selectedEntries() }

    private func confirmDelete() {
        do {
            try JournalStore.deleteEntries(pendingDelete, in: context, confirmed: true)
            Haptics.play(.deleteConfirmed)
            pendingDelete = []
            selected.removeAll()
            refresh()
        } catch { errorMessage = "Couldn't delete your entries. Please try again." }
    }
}

private struct JournalHomeHeading<Options: View>: View {
    @Environment(\.appTheme) private var theme
    let title: String
    let showsFilters: Bool
    @Binding var filter: JournalFilter
    let books: [JournalBookCount]
    let search: () -> Void
    @ViewBuilder let options: () -> Options

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                NavigationLink { JournalFoldersView() } label: {
                    Label("Journals", systemImage: "folder")
                        .font(ReaderFonts.ui(15, weight: .bold)).padding(.horizontal, 12)
                        .frame(height: 44).background(theme.chip, in: Capsule())
                }
                .accessibilityLabel("Journals and shelves")
                Spacer()
                options()
            }
            Text(title).font(ReaderFonts.ui(34, weight: .heavy))
            // Tapping the field opens the search screen, which takes the keyboard straight away.
            Button(action: search) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                    Text("Search titles, notes, verses")
                }
                .font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
                .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                .padding(.horizontal, 12).background(theme.chip, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Search titles, notes, verses")
            .accessibilityIdentifier("journal-search-open")
            if showsFilters {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        chip("All", filter: .all)
                        chip("Recently edited", filter: .recent)
                        chip("Pinned", filter: .pinned)
                        Menu {
                            ForEach(books) { book in
                                Button(book.title) { filter = .book(book.id) }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(filter.bookTitle ?? "Books")
                                Image(systemName: "chevron.down").font(.caption2.bold())
                            }
                            .padding(.horizontal, 12).frame(height: 34)
                            .background(filter.bookTitle == nil ? theme.chip : theme.text, in: Capsule())
                            .foregroundStyle(filter.bookTitle == nil ? theme.text : theme.onText)
                        }
                        .accessibilityLabel("Books")
                    }
                    .font(ReaderFonts.ui(13, weight: .bold))
                }
            }
        }
        .foregroundStyle(theme.text)
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 8)
    }

    private func chip(_ title: String, filter value: JournalFilter) -> some View {
        Button { filter = value } label: {
            Text(title).padding(.horizontal, 12).frame(height: 34)
                .background(filter == value ? theme.text : theme.chip, in: Capsule())
                .foregroundStyle(filter == value ? theme.onText : theme.text)
        }
        .accessibilityAddTraits(filter == value ? .isSelected : [])
    }
}

private struct JournalHomeList: View {
    @Environment(\.appTheme) private var theme
    let sections: [JournalDateSection]
    let selecting: Bool
    @Binding var selected: Set<UUID>
    let sort: JournalSort
    let empty: Bool
    let open: (JournalEntry) -> Void
    let pin: (JournalEntry) -> Void
    let move: (JournalEntry) -> Void
    let delete: (JournalEntry) -> Void

    var body: some View {
        List {
            ForEach(sections) { section in
                Section {
                    ForEach(section.entries, id: \.id) { entry in
                        HStack {
                            if selecting {
                                Image(systemName: selected.contains(entry.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(theme.accent)
                            }
                            JournalEntryListRow(entry: entry, sort: sort)
                        }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selecting {
                                    if !selected.insert(entry.id).inserted { selected.remove(entry.id) }
                                } else { open(entry) }
                            }
                            .accessibilityAddTraits(.isButton)
                            .accessibilityAction {
                                if selecting {
                                    if !selected.insert(entry.id).inserted { selected.remove(entry.id) }
                                } else { open(entry) }
                            }
                            .accessibilityAddTraits(selected.contains(entry.id) ? .isSelected : [])
                            .tag(entry.id)
                            .listRowBackground(theme.card)
                            .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button("Delete", systemImage: "trash") { delete(entry) }.tint(.red)
                                Button("Move", systemImage: "folder") { move(entry) }.tint(.olive)
                                Button(entry.pinned ? "Unpin" : "Pin", systemImage: "pin") { pin(entry) }
                                    .tint(Color(hex: "8A5A12"))
                            }
                            .gesture(JournalSwipeFeedback())
                    }
                } header: {
                    if !section.title.isEmpty {
                        Text(section.title.uppercased()).font(ReaderFonts.ui(12, weight: .heavy))
                            .foregroundStyle(theme.secondary)
                    }
                }
            }
        }
        .listStyle(.insetGrouped).listSectionSpacing(8).contentMargins(.top, 0)
        .scrollContentBackground(.hidden)
        .overlay {
            if sections.isEmpty {
                ContentUnavailableView {
                    Label(empty ? "Your journal starts here" : "No entries here", systemImage: "book.closed")
                } description: {
                    Text(empty ? "A thought, a prayer, a verse to come back to." : "Try another filter.")
                }
                .foregroundStyle(theme.secondary)
            }
        }
    }

}

/// Observes the swipe threshold without ever recognizing or preventing a native row/scroll gesture.
private struct JournalSwipeFeedback: UIGestureRecognizerRepresentable {
    func makeUIGestureRecognizer(context: Context) -> JournalSwipeTouchObserver {
        JournalSwipeTouchObserver()
    }

    func updateUIGestureRecognizer(_ recognizer: JournalSwipeTouchObserver, context: Context) {}
}

private final class JournalSwipeTouchObserver: UIGestureRecognizer {
    private var origin: CGPoint?
    private var confirmed = false

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        origin = touches.first?.location(in: view?.window)
        confirmed = false
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard !confirmed, let origin, let point = touches.first?.location(in: view?.window) else { return }
        if point.x - origin.x < -70 && abs(point.y - origin.y) < 30 {
            confirmed = true
            Haptics.play(.confirm)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }

    override func reset() {
        super.reset()
        origin = nil
        confirmed = false
    }
}

/// Shared by the home list and search results. Search passes the typed words to highlight.
struct JournalEntryListRow: View {
    @Environment(\.appTheme) private var theme
    let entry: JournalEntry
    let sort: JournalSort
    var terms: [String] = []
    var matchedField: JournalSearchField? = nil

    private func marked(_ text: String) -> Text {
        guard !terms.isEmpty else { return Text(text) }
        return Text(JournalSearch.highlighted(text, terms: terms, tint: theme.accent.opacity(0.18), underline: theme.accent))
    }

    /// The row's preview line: a piece of the note or quote around the match when that's where it matched.
    private var previewText: String {
        switch matchedField {
        case .note: JournalSearch.snippet(entry.text, terms: terms)
        case .quote: JournalSearch.snippet(entry.quote ?? "", terms: terms)
        default: JournalStore.entryPreview(entry)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                marked(JournalStore.entryTitle(entry)).font(ReaderFonts.ui(16, weight: .heavy)).lineLimit(1)
                Spacer(minLength: 0)
                if entry.pinned {
                    Image(systemName: "pin.fill").font(.caption).foregroundStyle(theme.accent)
                        .accessibilityLabel("Pinned")
                }
            }
            HStack(spacing: 8) {
                Text(JournalStore.rowDate(entry, sort: sort)).fontWeight(.semibold).foregroundStyle(theme.text)
                marked(previewText).foregroundStyle(theme.secondary)
            }
            .font(ReaderFonts.ui(14)).lineLimit(1)
            HStack(spacing: 10) {
                HStack(spacing: 5) {
                    Circle().fill(JournalStore.notebookColor(entry.notebook)).frame(width: 8, height: 8)
                    Text(entry.notebook?.name ?? "My notes")
                }
                .foregroundStyle(theme.secondary)
                if let reference = JournalStore.entryReference(entry) {
                    marked(reference).fontWeight(.heavy).foregroundStyle(theme.accent)
                }
            }
            .font(ReaderFonts.ui(12, weight: .semibold)).lineLimit(1)
        }
        .foregroundStyle(theme.text)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("journal-entry-\(entry.id)")
    }
}

private struct JournalHomeBottom: View {
    @Environment(\.appTheme) private var theme
    let count: Int
    let selecting: Bool
    let selectionCount: Int
    let add: () -> Void
    let move: () -> Void
    let delete: () -> Void

    var body: some View {
        HStack {
            if selecting {
                Button("Move", systemImage: "folder", action: move).disabled(selectionCount == 0)
                Spacer()
                Text("\(selectionCount) selected").font(.footnote)
                Spacer()
                Button("Delete", systemImage: "trash", action: delete).disabled(selectionCount == 0)
            } else {
                Text("\(count) \(count == 1 ? "entry" : "entries")")
                    .font(ReaderFonts.ui(13, weight: .semibold)).foregroundStyle(theme.secondary)
                Spacer()
                Button(action: add) {
                    Image(systemName: "pencil").font(.title2)
                        .frame(width: 56, height: 56)
                        .background(theme.text, in: Circle()).foregroundStyle(theme.onText)
                }
                .accessibilityLabel("New entry")
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 10)
        .background(theme.page)
    }
}

private struct JournalHomeEditorRoute: Identifiable {
    let id = UUID()
    let entry: JournalEntry?
    let notebookID: UUID?
    var volume: JournalVolume? = nil
}

struct JournalMoveRoute: Identifiable {
    let id = UUID()
    let entries: [JournalEntry]
}

struct JournalEntryMoveSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let entries: [JournalEntry]
    @State private var newJournal: JournalSheetRoute?
    @State private var errorMessage: String?

    var body: some View {
        JournalDestinationPicker(bookID: nil, onSelected: { notebook in
            do {
                try JournalStore.moveEntries(entries, to: notebook, in: context)
                dismiss()
            }
            catch { errorMessage = "Couldn't move your entries. Please try again." }
        }, onNewJournal: { shelf in
            newJournal = JournalSheetRoute(kind: .newJournal(shelf?.id))
        }, autoDismiss: false)
        .sheet(item: $newJournal) { route in
            JournalManagementSheet(route: route, onCreated: { notebook in
                do {
                try JournalStore.moveEntries(entries, to: notebook, in: context)
                dismiss()
            }
                catch { errorMessage = "Couldn't move your entries. Please try again." }
            })
        }
        .alert("Couldn't move entries", isPresented: Binding(get: { errorMessage != nil },
                                                            set: { if !$0 { errorMessage = nil } })) {
            Button("OK") { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }
}


#if DEBUG
/// Temporary Stage 41 visual fixtures. Only the Simulator's throwaway UI-test store may seed them.
enum JournalHomeFixtures {
    static func seedIfRequested(in context: ModelContext) throws {
        #if targetEnvironment(simulator)
        let arguments = ProcessInfo.processInfo.arguments
        guard arguments.contains("-uiTestStore"), arguments.contains("-journalHomeFixture"),
              try context.fetchCount(FetchDescriptor<JournalEntry>()) == 0 else { return }
        let existing = try context.fetch(FetchDescriptor<JournalShelf>())
        let shelf = existing.first ?? JournalShelf(label: "My journals")
        if shelf.modelContext == nil { context.insert(shelf) }
        let church = JournalShelf(label: "Church")
        context.insert(church)
        let notebooks = [
            JournalNotebook(name: "Genesis", shelf: shelf, colorIndex: 3),
            JournalNotebook(name: "Prayer", shelf: shelf, colorIndex: 5),
            JournalNotebook(name: "John", shelf: shelf, colorIndex: 1),
            JournalNotebook(name: "Psalms", shelf: shelf, colorIndex: 4),
            JournalNotebook(name: "Ruth", shelf: shelf, colorIndex: 6),
            JournalNotebook(name: "My notes", shelf: shelf, colorIndex: 0),
            JournalNotebook(name: "Youth group", shelf: church, colorIndex: 2)
        ]
        notebooks.forEach { context.insert($0) }
        let now = Date.now
        let examples: [(String, String, String?, Int?, String?, Int, Int, Bool)] = [
            ("Light in the dark", "God spoke and light just happened. I keep thinking about how fast that was.", "genesis", 1, "3,5", 0, 0, true),
            ("Prayer list", "Mom's interview Thursday. Jayden's knee. Our small group trip.", nil, nil, nil, 1, 1, true),
            ("Why did Jesus wait two more days?", "He loved them and still waited. That feels hard, but maybe", "john", 11, "5-6", 2, 0, false),
            ("Psalm 23 in my own words", "The Lord is my shepherd means I am not in charge of finding", "psalms", 23, "1-4", 3, 3, false),
            ("Ruth chose to stay", "Where you go I will go. She had every reason to leave.", "ruth", 1, "16", 4, 5, false)
        ]
        for example in examples {
            let entry = JournalEntry(bookID: example.2, chapter: example.3, text: example.1,
                                     date: Calendar.current.date(byAdding: .day, value: -example.6, to: now) ?? now)
            entry.title = example.0
            entry.verseRuns = example.4
            entry.pinned = example.7
            context.insert(entry)
            entry.notebook = notebooks[example.5]
        }
        let extraCount = arguments.contains("-journalHome500") ? 495 : 19
        for index in 0..<extraCount {
            let entry = JournalEntry(text: "A thought to come back to.\nKeep noticing the small things.",
                                     date: Calendar.current.date(byAdding: .day, value: -10-index, to: now) ?? now)
            entry.title = "A quiet moment \(index + 1)"
            context.insert(entry)
            entry.notebook = notebooks[index.isMultiple(of: 2) ? 5 : 6]
        }
        try context.save()
        #endif
    }
}
#endif

#Preview("Journal home") {
    JournalHomeView().modelContainer(PreviewData.container)
}
