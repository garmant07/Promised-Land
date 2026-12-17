import Foundation
import SwiftData

/// Journal filing only. Reading history and completion belong to the reading flow.
@MainActor
enum JournalStore {
    private static let defaultShelfLabel = "My journals"


    enum SaveError: Error, Equatable {
        case emptyText
        case invalidDestination
    }

    /// Saves only a note. Failure discards this insert so retrying cannot duplicate it;
    /// unrelated pending changes in the caller's context are never rolled back.
    @discardableResult
    static func save(in context: ModelContext, notebook: JournalNotebook, text: String,
                     bookID: String? = nil, chapter: Int? = nil, verseStart: Int? = nil,
                     verseEnd: Int? = nil, prompt: String? = nil, title: String? = nil,
                     quote: String? = nil, verseRuns: String? = nil) throws -> JournalEntry {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || normalizedTitle(title) != nil else { throw SaveError.emptyText }
        guard notebook.modelContext === context else { throw SaveError.invalidDestination }
        let entry = JournalEntry(bookID: bookID, chapter: chapter, prompt: prompt, text: trimmed)
        entry.title = normalizedTitle(title)
        entry.quote = quote
        entry.verseRuns = verseRuns
        entry.verseStart = verseStart
        entry.verseEnd = verseEnd
        context.insert(entry)
        entry.notebook = notebook
        do {
            try context.save()
            return entry
        } catch {
            entry.notebook = nil
            context.delete(entry)
            throw error
        }
    }

    private static func normalizedTitle(_ title: String?) -> String? {
        let trimmed = title?.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed?.isEmpty == false ? trimmed : nil
    }

    /// Only an actual title or text edit changes the edit date. Failed saves retain the draft's old values.
    static func update(_ entry: JournalEntry, title: String?, text: String) throws {
        guard let context = entry.modelContext else { throw SaveError.invalidDestination }
        try update(entry, title: title, text: text, persist: { try context.save() })
    }

    /// A persistence closure allows the failure path to be exercised without a damaged store.
    static func update(_ entry: JournalEntry, title: String?, text: String, persist: () throws -> Void) throws {
        let title = normalizedTitle(title)
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedTitle(entry.title) != title ||
                entry.text.trimmingCharacters(in: .whitespacesAndNewlines) != text else { return }
        let previous = (entry.title, entry.text, entry.edited, entry.updated)
        entry.title = title
        entry.text = text
        let now = Date.now
        entry.edited = now
        entry.updated = now
        do { try persist() }
        catch {
            entry.title = previous.0
            entry.text = previous.1
            entry.edited = previous.2
            entry.updated = previous.3
            throw error
        }
        Haptics.play(.confirm)
    }

    static func setPinned(_ entry: JournalEntry, _ pinned: Bool) throws {
        guard let context = entry.modelContext else { throw SaveError.invalidDestination }
        guard entry.pinned != pinned else { return }
        let previous = entry.pinned
        entry.pinned = pinned
        do { try context.save() }
        catch {
            entry.pinned = previous
            throw error
        }
    }

    /// The page order used only by an open journal. Legacy entries without an explicit
    /// order retain their creation-date order.
    static func sortedPages(_ entries: [JournalEntry]) -> [JournalEntry] {
        entries.sorted {
            let left = $0.pageOrder ?? $0.created.timeIntervalSinceReferenceDate
            let right = $1.pageOrder ?? $1.created.timeIntervalSinceReferenceDate
            if left != right { return left < right }
            if $0.created != $1.created { return $0.created < $1.created }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    /// Continues a page immediately after it without changing reading history.
    @discardableResult
    static func continuePage(in context: ModelContext, from source: JournalEntry, text: String) throws -> JournalEntry {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw SaveError.emptyText }
        guard let notebook = source.notebook, notebook.modelContext === context,
              source.modelContext === context else { throw SaveError.invalidDestination }

        let pages = sortedPages(notebook.entries)
        guard let sourceIndex = pages.firstIndex(where: { $0.id == source.id }) else {
            throw SaveError.invalidDestination
        }
        let next = pages.dropFirst(sourceIndex + 1).first
        let sourceKey = source.pageOrder ?? source.created.timeIntervalSinceReferenceDate
        let nextKey = next.map { $0.pageOrder ?? $0.created.timeIntervalSinceReferenceDate }
        let entry = JournalEntry(bookID: source.bookID, chapter: source.chapter, text: trimmed)
        entry.verseStart = source.verseStart
        entry.verseEnd = source.verseEnd
        entry.isContinuation = true
        if let nextKey { entry.pageOrder = (sourceKey + nextKey) / 2 }
        context.insert(entry)
        entry.notebook = notebook
        do {
            try context.save()
            return entry
        } catch {
            entry.notebook = nil
            context.delete(entry)
            throw error
        }
    }

    /// Run before presenting the app. Only unfiled entries are changed.
    static func backfill(in context: ModelContext) throws {
        let unfiled = try context.fetch(FetchDescriptor<JournalEntry>(
            predicate: #Predicate { $0.notebook == nil }))
        let shelves = try context.fetch(FetchDescriptor<JournalShelf>())
        guard !unfiled.isEmpty || shelves.isEmpty else { return }

        let shelf = try defaultShelf(in: context)
        var notebooks: [String: JournalNotebook] = [:]
        for notebook in shelf.notebooks where notebooks[notebook.name] == nil {
            notebooks[notebook.name] = notebook
        }
        for entry in unfiled {
            let name = notebookName(bookID: entry.bookID)
            let notebook: JournalNotebook
            if let existing = notebooks[name] {
                notebook = existing
            } else {
                notebook = JournalNotebook(name: name, shelf: shelf)
                context.insert(notebook)
                notebooks[name] = notebook
            }
            entry.notebook = notebook
        }
        try context.save()
    }

    /// The destination order used by every note-save picker.
    static func preferredNotebook(in context: ModelContext, bookID: String?) throws -> JournalNotebook {
        let shelves = try context.fetch(FetchDescriptor<JournalShelf>(sortBy: [SortDescriptor(\.created)]))
        let notebooks = shelves.flatMap(\.notebooks)
        if let bookName = bookID.flatMap({ BibleCatalog.book(id: $0)?.name }),
           let bookNotebook = notebooks.first(where: { $0.name == bookName }) {
            return bookNotebook
        }
        if let recent = notebooks.max(by: { mostRecentDate($0) < mostRecentDate($1) }),
           mostRecentDate(recent) > .distantPast {
            return recent
        }
        let shelf = shelves.first ?? JournalShelf(label: defaultShelfLabel)
        if shelf.modelContext == nil { context.insert(shelf) }
        if let notes = shelf.notebooks.first(where: { $0.name == "My notes" }) { return notes }
        let notes = JournalNotebook(name: "My notes", shelf: shelf)
        context.insert(notes)
        return notes
    }

    /// Kept for callers that intentionally want the book/free default destination.
    static func defaultNotebook(in context: ModelContext, bookID: String?) throws -> JournalNotebook {
        let shelf = try defaultShelf(in: context)
        let name = notebookName(bookID: bookID)
        if let existing = shelf.notebooks.first(where: { $0.name == name }) { return existing }
        let notebook = JournalNotebook(name: name, shelf: shelf)
        context.insert(notebook)
        return notebook
    }

    static func mostRecentDate(_ notebook: JournalNotebook) -> Date {
        notebook.entries.map { max($0.updated, $0.created) }.max() ?? .distantPast
    }

    @discardableResult
    static func deleteEmptyShelf(in context: ModelContext, shelf: JournalShelf) throws -> Bool {
        let shelves = try context.fetch(FetchDescriptor<JournalShelf>())
        guard shelves.count > 1, shelf.notebooks.isEmpty else { return false }
        context.delete(shelf)
        try context.save()
        return true
    }

    @discardableResult
    static func moveJournalsAndDeleteShelf(in context: ModelContext, shelf: JournalShelf,
                                           to target: JournalShelf) throws -> Bool {
        let shelves = try context.fetch(FetchDescriptor<JournalShelf>())
        guard shelves.count > 1, shelf.id != target.id else { return false }
        shelf.notebooks.forEach { $0.shelf = target }
        context.delete(shelf)
        try context.save()
        return true
    }

    private static func defaultShelf(in context: ModelContext) throws -> JournalShelf {
        let label = defaultShelfLabel
        var request = FetchDescriptor<JournalShelf>(predicate: #Predicate { $0.label == label },
                                                    sortBy: [SortDescriptor(\.created)])
        request.fetchLimit = 1
        if let existing = try context.fetch(request).first { return existing }
        let shelf = JournalShelf(label: label)
        context.insert(shelf)
        return shelf
    }

    private static func notebookName(bookID: String?) -> String {
        guard let bookID else { return "My notes" }
        // Keep even an unrecognised legacy book ID filed without changing its reference.
        return BibleCatalog.book(id: bookID)?.name ?? bookID
    }
}


// MARK: - Journal home queries (no saved-model changes)

enum JournalHomePreferences {
    static let viewKey = "journal.viewAs"
    static let sortKey = "journal.sortBy"
    static let groupKey = "journal.groupByDate"
    static let defaultView = "list"
}

enum JournalSort: String, CaseIterable, Identifiable {
    case edited, created, title
    var id: String { rawValue }
    var title: String {
        switch self {
        case .edited: "Date edited"
        case .created: "Date created"
        case .title: "Title"
        }
    }
}

enum JournalScope: Hashable {
    case all
    case recent
    case pinned
    case book(String)
    case notebook(UUID, String)

    var title: String {
        switch self {
        case .all: "Journal"
        case .recent: "Recently edited"
        case .pinned: "Pinned"
        case .book(let id): BibleCatalog.book(id: id)?.name ?? id
        case .notebook(_, let name): name
        }
    }
    var bookID: String? { if case .book(let id) = self { id } else { nil } }
}

enum JournalFilter: Hashable {
    case all, recent, pinned, book(String)
    var bookTitle: String? {
        if case .book(let id) = self { BibleCatalog.book(id: id)?.name ?? id } else { nil }
    }
}

struct JournalDateSection: Identifiable {
    let id: String
    let title: String
    var entries: [JournalEntry]
}

struct JournalBookCount: Identifiable {
    let id: String
    let title: String
    let count: Int
}

struct JournalShelfSummary: Identifiable {
    let id: UUID
    let label: String
    let volumes: [JournalVolume]
    var count: Int { volumes.reduce(0) { $0 + $1.count } }
}

struct JournalSummary {
    var total = 0
    var recent = 0
    var pinned = 0
    var books: [JournalBookCount] = []
    var shelves: [JournalShelfSummary] = []
    var notebooks: [JournalVolume] { shelves.flatMap(\.volumes) }
}

extension JournalStore {
    static func entryTitle(_ entry: JournalEntry) -> String {
        if let title = entry.title?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty { return title }
        return entry.text.split(whereSeparator: \.isNewline).first.map(String.init) ?? "Untitled"
    }

    static func entryPreview(_ entry: JournalEntry) -> String {
        let lines = entry.text.split(whereSeparator: \.isNewline)
        return (entry.title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                ? lines[...] : lines.dropFirst()).joined(separator: " ")
    }

    static func entryDate(_ entry: JournalEntry, sort: JournalSort) -> Date {
        sort == .created ? entry.created : (entry.edited ?? entry.created)
    }

    static func rowDate(_ entry: JournalEntry, sort: JournalSort, now: Date = .now,
                        calendar: Calendar = .current) -> String {
        let date = entryDate(entry, sort: sort)
        if calendar.isDate(date, inSameDayAs: now) { return date.formatted(date: .omitted, time: .shortened) }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        if let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: date),
                                              to: calendar.startOfDay(for: now)).day, (1...6).contains(days) {
            return date.formatted(.dateTime.weekday(.wide))
        }
        return date.formatted(date: .abbreviated, time: .omitted)
    }

    static func entryReference(_ entry: JournalEntry) -> String? { VerseNote.reference(for: entry) }

    /// Predicates constrain the fetch before presentation. Computed fallback dates/titles are sorted once
    /// after fetching because those derived fields deliberately aren't persisted in a new schema.
    static func homeEntries(in context: ModelContext, scope: JournalScope = .all,
                            filter: JournalFilter = .all, sort: JournalSort = .edited) throws -> [JournalEntry] {
        var notebookID: UUID?
        var bookID = scope.bookID
        var pinnedOnly = scope == .pinned
        var recentOnly = scope == .recent
        if case .notebook(let id, _) = scope { notebookID = id }
        switch filter {
        case .all: break
        case .recent: recentOnly = true
        case .pinned: pinnedOnly = true
        case .book(let id):
            if let bookID, bookID != id { return [] }
            bookID = id
        }
        let request = FetchDescriptor<JournalEntry>(
            predicate: #Predicate { entry in
                (notebookID == nil || entry.notebook?.id == notebookID) &&
                (bookID == nil || entry.bookID == bookID) &&
                (!pinnedOnly || entry.pinned)
            }, sortBy: [SortDescriptor(\.created, order: .reverse)])
        let entries = try context.fetch(request)
        let ordered = entries.sorted { left, right in
            if !recentOnly && sort == .title {
                let comparison = entryTitle(left).localizedStandardCompare(entryTitle(right))
                if comparison != .orderedSame { return comparison == .orderedAscending }
            } else {
                let effectiveSort: JournalSort = recentOnly ? .edited : sort
                let l = entryDate(left, sort: effectiveSort)
                let r = entryDate(right, sort: effectiveSort)
                if l != r { return l > r }
            }
            return left.id.uuidString < right.id.uuidString
        }
        return recentOnly ? Array(ordered.prefix(20)) : ordered
    }

    static func dateSections(_ entries: [JournalEntry], sort: JournalSort, grouped: Bool,
                             now: Date = .now, calendar: Calendar = .current) -> [JournalDateSection] {
        guard !entries.isEmpty else { return [] }
        guard grouped else { return [JournalDateSection(id: "all", title: "", entries: entries)] }
        let today = calendar.startOfDay(for: now)
        let seven = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        let thirty = calendar.date(byAdding: .day, value: -30, to: today) ?? today
        var buckets: [String: JournalDateSection] = [:]
        var monthDates: [String: Date] = [:]
        for entry in entries {
            let date = entryDate(entry, sort: sort)
            let key: String
            let title: String
            if entry.pinned { key = "pinned"; title = "Pinned" }
            else if date >= today { key = "today"; title = "Today" }
            else if date >= seven { key = "seven"; title = "Previous 7 days" }
            else if date >= thirty { key = "thirty"; title = "Previous 30 days" }
            else {
                let parts = calendar.dateComponents([.era, .year, .month], from: date)
                key = "\(parts.era ?? 0)-\(parts.year ?? 0)-\(parts.month ?? 0)"
                title = date.formatted(.dateTime.month(.wide).year())
                monthDates[key] = date
            }
            if buckets[key] == nil { buckets[key] = JournalDateSection(id: key, title: title, entries: []) }
            buckets[key]?.entries.append(entry)
        }
        let months = monthDates.keys.sorted { (monthDates[$0] ?? .distantPast) > (monthDates[$1] ?? .distantPast) }
        return (["pinned", "today", "seven", "thirty"] + months).compactMap { buckets[$0] }
    }

    static func journalSummary(in context: ModelContext) throws -> JournalSummary {
        let entries = try context.fetch(FetchDescriptor<JournalEntry>())
        let shelves = try context.fetch(FetchDescriptor<JournalShelf>(sortBy: [SortDescriptor(\.created)]))
        let books = Dictionary(grouping: entries.compactMap(\.bookID), by: { $0 })
        let counts = Dictionary(grouping: entries, by: { $0.notebook?.id }).mapValues(\.count)
        return JournalSummary(total: entries.count, recent: min(20, entries.count),
                              pinned: entries.reduce(0) { $0 + ($1.pinned ? 1 : 0) },
                              books: BibleCatalog.books.compactMap { book in
            guard let count = books[book.id]?.count else { return nil }
            return JournalBookCount(id: book.id, title: book.name, count: count)
        }, shelves: shelves.map { shelf in
            JournalShelfSummary(id: shelf.id, label: shelf.label,
                volumes: shelf.notebooks.sorted { $0.created < $1.created }.map {
                    JournalVolume(id: $0.id.uuidString, title: $0.name, count: counts[$0.id] ?? 0,
                                  notebookID: $0.id, shelfID: shelf.id, colorIndex: $0.colorIndex, created: $0.created)
                })
        })
    }

    static func moveEntries(_ entries: [JournalEntry], to notebook: JournalNotebook,
                            in context: ModelContext) throws {
        guard notebook.modelContext === context,
              entries.allSatisfy({ $0.modelContext === context && !$0.isDeleted }) else {
            throw SaveError.invalidDestination
        }
        let previous = entries.map { $0.notebook }
        for entry in entries { entry.notebook = notebook }
        do { try context.save() }
        catch {
            for (entry, destination) in zip(entries, previous) { entry.notebook = destination }
            throw error
        }
    }

    /// The caller must show confirmation first. This guard is shared by single and multiple selection.
    static func deleteEntries(_ entries: [JournalEntry], in context: ModelContext, confirmed: Bool) throws {
        guard confirmed else { return }
        guard entries.allSatisfy({ $0.modelContext === context && !$0.isDeleted }) else {
            throw SaveError.invalidDestination
        }
        let notebooks = entries.map { $0.notebook }
        for entry in entries { context.delete(entry) }
        do { try context.save() }
        catch {
            for (entry, notebook) in zip(entries, notebooks) {
                context.insert(entry)
                entry.notebook = notebook
            }
            throw error
        }
    }
}
