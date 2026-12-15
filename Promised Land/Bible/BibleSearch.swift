import Foundation
import Observation

/// Search text lives only in this screen's memory, separate from both chapter caches.
nonisolated struct BibleSearchHit: Identifiable, Equatable, Sendable {
    let bookID: String
    let chapter: Int
    let verse: Int
    let text: String
    var id: String { "\(bookID).\(chapter).\(verse)" }
}

nonisolated struct BibleSearchPage: Sendable {
    let hits: [BibleSearchHit]
    let total: Int
    let nextPage: Int?
}

@MainActor
protocol BibleSearching {
    func search(_ query: String, translation: BibleTranslation, page: Int, scope: BibleSearchScope) async throws -> BibleSearchPage
}

/// Shared matching rules for bundled searches and rounded Wheat strokes.
nonisolated enum BibleSearchWords {
    static func expressions(_ query: String) -> [NSRegularExpression] {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let terms = query.hasPrefix("\"") && query.hasSuffix("\"")
            ? [String(query.dropFirst().dropLast())] : query.split(whereSeparator: \.isWhitespace).map(String.init)
        return terms.filter { !$0.isEmpty }.compactMap {
            try? NSRegularExpression(pattern: "\\b" + NSRegularExpression.escapedPattern(for: $0) + "\\b", options: .caseInsensitive)
        }
    }

    static func ranges(in text: String, query: String) -> [NSRange] {
        let whole = NSRange(text.startIndex..., in: text)
        return expressions(query).flatMap { $0.matches(in: text, range: whole).map(\.range) }
    }
}

nonisolated struct BibleSearchResource: Sendable {
    let bookID: String
    let url: URL
}

nonisolated enum BundledBibleSearch {
    /// At most one decoded book at a time. No model context, chapter cache, or main-thread work.
    static func scan(_ query: String, resources: [BibleSearchResource]) throws -> BibleSearchPage {
        let expressions = BibleSearchWords.expressions(query)
        guard !expressions.isEmpty else { return BibleSearchPage(hits: [], total: 0, nextPage: nil) }
        var hits: [BibleSearchHit] = []
        for resource in resources {
            try Task.checkCancellation()
            let book = try JSONDecoder().decode(LocalBook.self, from: Data(contentsOf: resource.url))
            for chapter in book.chapters.keys.compactMap(Int.init).sorted() {
                try Task.checkCancellation()
                guard let value = book.chapters[String(chapter)] else { continue }
                for verse in value.derivedVerses {
                    try Task.checkCancellation()
                    let range = NSRange(verse.text.startIndex..., in: verse.text)
                    if expressions.allSatisfy({ $0.firstMatch(in: verse.text, range: range) != nil }) {
                        hits.append(BibleSearchHit(bookID: resource.bookID, chapter: chapter, verse: verse.number, text: verse.text))
                    }
                }
            }
        }
        return BibleSearchPage(hits: hits, total: hits.count, nextPage: nil)
    }
}

extension LocalBibleService: BibleSearching {
    func search(_ query: String, translation: BibleTranslation, page: Int = 1, scope: BibleSearchScope = .all) async throws -> BibleSearchPage {
        let resources = try searchResources(translation: translation)
        let worker = Task.detached(priority: .userInitiated) {
            try BundledBibleSearch.scan(query, resources: resources)
        }
        return try await withTaskCancellationHandler {
            try await worker.value
        } onCancel: {
            worker.cancel()
        }
    }
}

extension RoutedBibleService: BibleSearching {
    func search(_ query: String, translation: BibleTranslation, page: Int, scope: BibleSearchScope = .all) async throws -> BibleSearchPage {
        if translation.isBuiltIn { return try await local.search(query, translation: translation, page: page, scope: scope) }
        if translation == .esv { return try await esv.search(query, translation: translation, page: page, scope: scope) }
        return try await api.search(query, translation: translation, page: page, scope: scope)
    }
}

nonisolated enum BibleSearchScope: String, CaseIterable, Identifiable {
    case all = "All", old = "Old Testament", new = "New"
    var id: String { rawValue }
    @MainActor func contains(_ hit: BibleSearchHit) -> Bool {
        guard let book = BibleCatalog.book(id: hit.bookID) else { return false }
        switch self {
        case .all: return true
        case .old: return book.testament == .old
        case .new: return book.testament == .new
        }
    }
}

/// The book caps smaller than the global 100. Counts come from the bundled ASV verse markers;
/// the conservative ASV total also covers translations with an extra numbered verse (3 John).
enum BibleSearchLimits {
    static let total = 100
    static let shortBookVerses: [String: Int] = [
        "esther": 167, "songofsongs": 117, "lamentations": 154, "hosea": 197, "joel": 73,
        "amos": 146, "micah": 105, "galatians": 149, "ephesians": 155,
        "ruth": 85, "obadiah": 21, "jonah": 48, "nahum": 47, "habakkuk": 56,
        "zephaniah": 53, "haggai": 38, "malachi": 55, "philippians": 104,
        "colossians": 95, "1thessalonians": 89, "2thessalonians": 47,
        "1timothy": 113, "2timothy": 83, "titus": 46, "philemon": 25,
        "james": 108, "1peter": 105, "2peter": 61, "1john": 105,
        "2john": 13, "3john": 14, "jude": 25
    ]

    static func append(_ page: [BibleSearchHit], to previous: [BibleSearchHit]) -> [BibleSearchHit] {
        var result = previous
        var seen = Set(previous.map(\.id))
        var counts = Dictionary(grouping: previous, by: \.bookID).mapValues(\.count)
        for hit in page {
            guard result.count < total else { break }
            let limit = shortBookVerses[hit.bookID].map { $0 / 2 } ?? total
            guard counts[hit.bookID, default: 0] < limit, seen.insert(hit.id).inserted else { continue }
            result.append(hit)
            counts[hit.bookID, default: 0] += 1
        }
        return result
    }
}

@MainActor @Observable
final class BibleSearchModel {
    private(set) var query = ""
    private(set) var translation = BibleTranslation.asv
    private(set) var requestedTranslation = BibleTranslation.asv
    private(set) var hits: [BibleSearchHit] = []
    private(set) var visibleHits: [BibleSearchHit] = []
    private(set) var total = 0
    private(set) var isLoading = false
    private(set) var hasSubmitted = false
    private(set) var showsFallback = false
    private(set) var nextPage: Int?
    var isEmpty: Bool { hasSubmitted && !isLoading && visibleHits.isEmpty }
    private(set) var scope = BibleSearchScope.all
    private(set) var calls = 0
    private(set) var matchedCount = 0
    private(set) var callLimitReached = false
    var canShowNoResults: Bool { !isLoading && nextPage == nil && !callLimitReached && visibleHits.isEmpty }
    @ObservationIgnored private var work: Task<Void, Never>?
    @ObservationIgnored private var generation = UUID()
    @ObservationIgnored private let local: any BibleSearching

    init(local: (any BibleSearching)? = nil) { self.local = local ?? LocalBibleService.shared }

    func fieldChanged(_ value: String) {
        // SwiftUI may deliver the field change after Return has already submitted this value.
        if value.trimmingCharacters(in: .whitespacesAndNewlines) != query { cancel() }
    }

    func cancel() {
        generation = UUID()
        work?.cancel()
        work = nil
        isLoading = false
        nextPage = nil
    }

    func submit(_ value: String, translation: BibleTranslation, service: any BibleSearching, scope: BibleSearchScope = .all) {
        cancel()
        query = value.trimmingCharacters(in: .whitespacesAndNewlines)
        requestedTranslation = translation
        self.translation = translation
        hits = []
        visibleHits = []
        total = 0
        showsFallback = false
        self.scope = scope
        calls = 0
        matchedCount = 0
        callLimitReached = false
        hasSubmitted = !query.isEmpty
        guard hasSubmitted else { return }
        load(page: 1, service: service)
    }

    func noReferenceResults(_ value: String, translation: BibleTranslation) {
        cancel()
        query = value
        scope = .all
        callLimitReached = false
        matchedCount = 0
        calls = 0
        self.translation = translation
        requestedTranslation = translation
        hits = []
        total = 0
        showsFallback = false
        hasSubmitted = true
        updateVisible()
    }

    func loadMore(service: any BibleSearching) {
        guard !isLoading, let nextPage, hits.count < BibleSearchLimits.total else { return }
        load(page: nextPage, service: service)
    }

    func selectScope(_ value: BibleSearchScope, service: any BibleSearching) {
        guard value != scope else { return }
        if translation.isBuiltIn {
            scope = value
            updateVisible()
            return
        }
        cancel()
        scope = value
        hits = []
        visibleHits = []
        total = 0
        calls = 0
        matchedCount = 0
        callLimitReached = false
        load(page: 1, service: service)
    }

    var countLabel: String {
        let filteredESV = translation == .esv && scope != .all
        let count = translation.isBuiltIn ? visibleHits.count : filteredESV ? matchedCount : total
        let noun = count == 1 ? "verse" : "verses"
        let part = scope == .all ? "" : " in the \(scope == .old ? "Old" : "New") Testament"
        if !translation.isBuiltIn {
            if filteredESV && hits.count == BibleSearchLimits.total {
                return "showing the first 100\(part)"
            }
            if !filteredESV && count >= BibleSearchLimits.total {
                return "\(count) \(noun)\(part) · showing the first 100"
            }
        }
        if !translation.isBuiltIn && nextPage != nil && filteredESV {
            return "\(visibleHits.count) \(noun)\(part) · scroll for more"
        }
        return "\(count) \(noun)\(part) · tap to open"
    }

    func keepASV() { showsFallback = false }

    private func updateVisible() { visibleHits = hits.filter(scope.contains) }

    private func load(page: Int, service: any BibleSearching) {
        isLoading = true
        let token = generation
        let query = query
        let selected = translation
        let selectedScope = scope
        work = Task {
            do {
                let result = try await service.search(query, translation: selected, page: page, scope: selectedScope)
                try Task.checkCancellation()
                guard token == generation else { return }
                calls += 1
                let matching = result.hits.filter(selectedScope.contains)
                matchedCount += matching.count
                hits = selected.isBuiltIn ? result.hits : BibleSearchLimits.append(matching, to: hits)
                total = result.total
                // Even if a short-book cap discards hits, advance only when the reader scrolls.
                callLimitReached = selected == .esv && calls >= 10 && result.nextPage != nil && hits.count < BibleSearchLimits.total
                nextPage = selected.isBuiltIn || hits.count >= BibleSearchLimits.total || callLimitReached ? nil : result.nextPage
                updateVisible()
                isLoading = false
            } catch {
                guard !Task.isCancelled, token == generation else { return }
                do {
                    let result = try await local.search(query, translation: .asv, page: 1, scope: .all)
                    try Task.checkCancellation()
                    guard token == generation else { return }
                    translation = .asv
                    showsFallback = !selected.isBuiltIn
                    hits = result.hits
                    total = result.total
                    nextPage = nil
                    updateVisible()
                } catch {
                    guard !Task.isCancelled, token == generation else { return }
                    hits = []
                    total = 0
                    nextPage = nil
                    updateVisible()
                }
                isLoading = false
            }
        }
    }
}
