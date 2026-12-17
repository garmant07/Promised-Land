import SwiftUI
import SwiftData

// MARK: - Search logic (no saved-model changes, works offline)

/// What a search result matched, in the order the results screen lists them.
enum JournalSearchField: Int, CaseIterable {
    case title, verse, note, quote

    var heading: String {
        switch self {
        case .title: "TITLES"
        case .verse: "VERSES"
        case .note: "NOTES"
        case .quote: "IN QUOTED VERSES"
        }
    }
}

struct JournalSearchHit: Identifiable {
    let entry: JournalEntry
    let field: JournalSearchField
    var id: UUID { entry.id }
}

struct JournalSearchSection: Identifiable {
    let field: JournalSearchField
    let hits: [JournalSearchHit]
    var id: Int { field.rawValue }
}

/// A snapshot of the searchable words of every entry, made once when search opens. Each keystroke
/// then only compares short folded strings, so 500 entries stay quick.
struct JournalSearchIndex {
    struct Record {
        let entry: JournalEntry
        let id: UUID
        let title: String
        let text: String
        let quote: String
        let reference: String
        let bookID: String?
        let chapter: Int?
        let verses: [ClosedRange<Int>]
        let date: Date
    }

    private(set) var records: [Record]

    @MainActor
    init(entries: [JournalEntry]) {
        records = entries.map { entry in
            Record(entry: entry, id: entry.id,
                   title: JournalSearch.fold(JournalStore.entryTitle(entry)),
                   text: JournalSearch.fold(entry.text),
                   quote: JournalSearch.fold(entry.quote ?? ""),
                   reference: JournalSearch.fold(JournalStore.entryReference(entry) ?? ""),
                   bookID: entry.bookID, chapter: entry.chapter,
                   verses: Self.verses(of: entry),
                   date: entry.edited ?? entry.created)
        }
    }

    /// The exact verse runs, or the older start/end range.
    @MainActor
    private static func verses(of entry: JournalEntry) -> [ClosedRange<Int>] {
        let runs = VerseNote.runs(for: entry)
        if !runs.isEmpty { return runs }
        if let start = entry.verseStart { return [start...max(start, entry.verseEnd ?? start)] }
        return []
    }
}

enum JournalSearch {
    /// Ignores case and accents ("Café" matches "cafe").
    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// The words a person typed, folded. Empty when nothing searchable was typed.
    static func terms(_ query: String) -> [String] {
        fold(query).split(whereSeparator: { $0.isWhitespace }).map(String.init)
    }

    /// Every word must appear in the same place (title, verse, note or quoted verse). Each entry is listed once,
    /// under the first place it matched. A typed reference like "John 3" or "jn 3:16" also finds the entries
    /// written in that chapter, including ones whose verses sit inside a longer or gapped selection.
    @MainActor
    static func search(_ query: String, in index: JournalSearchIndex) -> [JournalSearchSection] {
        let terms = terms(query)
        guard !terms.isEmpty else { return [] }
        let reference = BibleReferenceParser.parse(query)
        var hits: [JournalSearchField: [(JournalSearchIndex.Record, Date)]] = [:]
        for record in index.records {
            // A deleted entry can never appear, even if the snapshot is older than the delete.
            guard record.entry.modelContext != nil, !record.entry.isDeleted else { continue }
            guard let field = firstMatch(record, terms: terms, reference: reference) else { continue }
            hits[field, default: []].append((record, record.date))
        }
        return JournalSearchField.allCases.compactMap { field in
            guard let found = hits[field], !found.isEmpty else { return nil }
            let ordered = found.sorted { $0.1 != $1.1 ? $0.1 > $1.1 : $0.0.id.uuidString < $1.0.id.uuidString }
            return JournalSearchSection(field: field, hits: ordered.map { JournalSearchHit(entry: $0.0.entry, field: field) })
        }
    }

    @MainActor
    private static func firstMatch(_ record: JournalSearchIndex.Record, terms: [String],
                                   reference: ReaderRoute?) -> JournalSearchField? {
        func all(in text: String) -> Bool { !text.isEmpty && terms.allSatisfy { text.contains($0) } }
        if all(in: record.title) { return .title }
        if let reference, matches(record, reference) { return .verse }
        if all(in: record.reference) { return .verse }
        if all(in: record.text) { return .note }
        if all(in: record.quote) { return .quote }
        return nil
    }

    /// Same book and chapter; with a verse, the entry's verses must include it (a whole-chapter note matches too).
    private static func matches(_ record: JournalSearchIndex.Record, _ route: ReaderRoute) -> Bool {
        guard record.bookID == route.reference.bookID, record.chapter == route.reference.chapter else { return false }
        guard let verse = route.verse else { return true }
        return record.verses.isEmpty || record.verses.contains { $0.contains(verse) }
    }

    /// Ranges of the typed words inside the text as shown (so highlighting follows case and accents).
    static func ranges(of terms: [String], in text: String) -> [Range<String.Index>] {
        var result: [Range<String.Index>] = []
        for term in terms where !term.isEmpty {
            var start = text.startIndex
            while start < text.endIndex,
                  let found = text.range(of: term, options: [.caseInsensitive, .diacriticInsensitive],
                                         range: start..<text.endIndex) {
                result.append(found)
                start = found.upperBound
            }
        }
        return result
    }

    /// A short piece of the text around the first match, with "…" where it was cut.
    static func snippet(_ text: String, terms: [String], length: Int = 90) -> String {
        let flat = text.split(whereSeparator: \.isNewline).joined(separator: " ")
        guard let first = ranges(of: terms, in: flat).min(by: { $0.lowerBound < $1.lowerBound }) else { return flat }
        let offset = flat.distance(from: flat.startIndex, to: first.lowerBound)
        guard offset > 24 else { return flat }
        let start = flat.index(first.lowerBound, offsetBy: -20, limitedBy: flat.startIndex) ?? flat.startIndex
        return "…" + String(flat[start...])
    }

    /// The text with the typed words tinted and underlined (theme tint plus an accent underline).
    static func highlighted(_ text: String, terms: [String], tint: Color, underline: Color) -> AttributedString {
        var attributed = AttributedString(text)
        for range in ranges(of: terms, in: text) {
            guard let lower = AttributedString.Index(range.lowerBound, within: attributed),
                  let upper = AttributedString.Index(range.upperBound, within: attributed) else { continue }
            attributed[lower..<upper].backgroundColor = tint
            attributed[lower..<upper].underlineStyle = Text.LineStyle(pattern: .solid, color: underline)
        }
        return attributed
    }
}

// MARK: - Search screen (`JournalSearch` mockup)

struct JournalSearchScreen: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    let scope: JournalScope
    let scopeTitle: String
    let cancel: () -> Void

    @State private var query = ""
    @State private var searchAll = true
    @State private var index: JournalSearchIndex?
    @State private var sections: [JournalSearchSection] = []
    @State private var failed = false
    @State private var editing: JournalEntry?
    @FocusState private var focused: Bool

    private var terms: [String] { JournalSearch.terms(query) }
    private var count: Int { sections.reduce(0) { $0 + $1.hits.count } }
    private var hasScope: Bool { scope != .all }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(theme.secondary)
                    TextField("Search titles, notes, verses", text: $query)
                        .focused($focused).submitLabel(.search)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .accessibilityIdentifier("journal-search-field")
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark").font(.caption.bold())
                                .frame(width: 24, height: 24)
                                .background(theme.secondary.opacity(0.55), in: Circle())
                                .foregroundStyle(theme.page)
                        }
                        .accessibilityLabel("Clear search")
                    }
                }
                .font(ReaderFonts.ui(16))
                .padding(.horizontal, 12).frame(height: 44)
                .background(theme.chip, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(theme.accent, lineWidth: 2))
                // A wide outlined capsule with a word in it, so it can't be mistaken for the home's round ••• button.
                Button(action: cancel) {
                    Text("Cancel").font(ReaderFonts.ui(16, weight: .heavy)).foregroundStyle(theme.accent)
                        .padding(.horizontal, 14).frame(height: 44)
                        .overlay(Capsule().stroke(theme.accent, lineWidth: 1.5))
                }
                .accessibilityIdentifier("journal-search-cancel")
            }
            if hasScope {
                Picker("Search in", selection: $searchAll) {
                    Text("All journals").tag(true)
                    Text(scopeTitle).tag(false)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("journal-search-scope")
            }
            if failed {
                Text("Couldn't search your journal. Please try again.").font(.footnote).foregroundStyle(theme.accent)
            }
            results
        }
        .foregroundStyle(theme.text)
        .padding(.horizontal, 20).padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(theme.page.ignoresSafeArea())
        .onAppear { focused = true }
        .sheet(item: $editing, onDismiss: loadIndex) { entry in
            JournalEditor(entry: entry, bookID: entry.bookID)
        }
        .task(id: searchAll) { loadIndex() }
        .task(id: query) {
            // About 150 ms after the last key, so typing never waits on a search.
            if !query.isEmpty { try? await Task.sleep(for: .milliseconds(150)) }
            guard !Task.isCancelled else { return }
            run()
        }
    }

    @ViewBuilder private var results: some View {
        if terms.isEmpty {
            Spacer()
        } else if sections.isEmpty {
            ContentUnavailableView {
                Label("No matches", systemImage: "magnifyingglass")
            } description: {
                Text("Try another word, or a verse like John 3.")
            }
            .foregroundStyle(theme.secondary)
            .accessibilityIdentifier("journal-search-empty")
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    Text("\(count) \(count == 1 ? "entry" : "entries")")
                        .font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
                        .accessibilityIdentifier("journal-search-count")
                    ForEach(sections) { section in
                        Text(section.field.heading).font(ReaderFonts.ui(13, weight: .heavy)).tracking(1.4)
                            .foregroundStyle(theme.secondary).padding(.top, 12).padding(.leading, 8)
                        ForEach(section.hits) { hit in
                            Button { editing = hit.entry } label: {
                                JournalEntryListRow(entry: hit.entry, sort: .edited, terms: terms,
                                                    matchedField: hit.field)
                                    .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                                    .background(theme.card, in: RoundedRectangle(cornerRadius: 20))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    /// Fetches the entries of the chosen scope once (and again after an edit); typing then only compares words.
    private func loadIndex() {
        do {
            let entries = try JournalStore.homeEntries(in: context, scope: searchAll ? .all : scope)
            index = JournalSearchIndex(entries: entries)
            failed = false
            run()
        } catch { failed = true }
    }

    private func run() {
        guard let index else { return }
        sections = JournalSearch.search(query, in: index)
    }
}
