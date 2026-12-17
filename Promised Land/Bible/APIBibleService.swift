import Foundation
import Observation

// Live Bible text from API.Bible (docs.api.bible): https://rest.api.bible/v1, key in the
// `api-key` header. One chapter is fetched at a time, only when a reader opens it, and kept on
// the device (per translation) with the date it was fetched. A cached chapter is used as is for
// 30 days, then refreshed. Expired copies are removed; a failed refresh shows ASV. Whole Bibles are
// never downloaded.

/// Sends a request (URLSession in the app, a mock in tests).
@MainActor
protocol HTTPTransport {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

struct URLSessionTransport: HTTPTransport {
    private let session = URLSession(configuration: .ephemeral)
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        return try await session.data(for: request)
    }
}

@MainActor @Observable
final class APIBibleService: BibleService, BibleSearching {
    static let baseURL = URL(string: "https://rest.api.bible/v1")!

    /// The API key, or nil when none is configured.
    private let key: String?
    let cache: ChapterCache
    let usage: APIUsage
    @ObservationIgnored private let transport: HTTPTransport
    @ObservationIgnored private let fallback: any BibleService
    @ObservationIgnored var now: () -> Date = { .now }

    /// Nil arguments mean the app's own URLSession, cache folder, shared counter and sample fallback.
    init(key: String?, transport: HTTPTransport? = nil, cache: ChapterCache? = nil, usage: APIUsage? = nil,
         fallback: (any BibleService)? = nil, defaults: UserDefaults = AppPreferences.defaults) {
        let key = key?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.key = Self.configuredKey(key)
        self.transport = transport ?? URLSessionTransport()
        self.cache = cache ?? ChapterCache()
        self.usage = usage ?? .shared
        self.fallback = fallback ?? BundledBibleService()

    }

    /// The key from Info.plist (`APIBibleKey`, filled from API_BIBLE_KEY in Secrets.xcconfig).
    static func fromBundle(_ bundle: Bundle = .main, fallback: (any BibleService)? = nil) -> APIBibleService {
        APIBibleService(key: configuredKey(bundle.object(forInfoDictionaryKey: "APIBibleKey") as? String), fallback: fallback)
    }

    /// A usable key, or nil for an empty value, an unexpanded `$(…)` or the example placeholder.
    static func configuredKey(_ raw: String?) -> String? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty,
              !raw.hasPrefix("$("), raw != "your-api-bible-key-here" else { return nil }
        return raw
    }

    // MARK: BibleService

    var isLive: Bool { key != nil }
    var translations: [BibleTranslation] { isLive ? TranslationCatalog.apiBible : [] }
    var unavailableTranslations: [BibleTranslation] { isLive ? [] : TranslationCatalog.apiBible }
    func prepare() async {}

    func chapter(bookID: String, chapter: Int, translation: BibleTranslation?) async throws -> ChapterText {
        guard isLive else { return try await fallback.chapter(bookID: bookID, chapter: chapter, translation: nil) }
        let translation = translation ?? translations.first ?? .niv
        let cached = cache.loadFresh(translation: translation.abbreviation, bookID: bookID, chapter: chapter, now: now())
            .flatMap { isComplete($0) ? $0 : nil }
        if var cached, now().timeIntervalSince(cached.fetched) < ChapterCache.maxAge {
            cached.origin = .cache
            return cached
        }
        do {
            guard let bibleID = TranslationCatalog.apiIDs[translation] else { throw BibleError.notOnPlan }
            var fresh = try await fetchChapter(bibleID: bibleID, translation: translation, bookID: bookID, chapter: chapter)
            // A chapter that parses to far fewer verses than the Bible has is asked for once more. If it
            // is still short it is neither saved nor shown as complete: the reader gets the built-in ASV.
            if !isComplete(fresh) {
                fresh = try await fetchChapter(bibleID: bibleID, translation: translation, bookID: bookID, chapter: chapter)
                guard isComplete(fresh) else { throw BibleError.unreadable }
            }
            cache.save(fresh)
            return fresh
        } catch {
            // Expired licensed text is never shown after a failed refresh.
            return try await fallback.chapter(bookID: bookID, chapter: chapter, translation: .asv)
        }
    }

    func cachedChapter(bookID: String, chapter: Int, translation: BibleTranslation?) -> ChapterText? {
        if let translation, let text = cache.loadFresh(translation: translation.abbreviation, bookID: bookID,
                                                      chapter: chapter, now: now()), isComplete(text) { return text }
        return fallback.cachedChapter(bookID: bookID, chapter: chapter, translation: .asv)
    }

    func isComplete(_ text: ChapterText) -> Bool { ChapterCompleteness.isComplete(text, comparedWith: fallback) }

    func hasText(bookID: String, chapter: Int) -> Bool {
        isLive || fallback.hasText(bookID: bookID, chapter: chapter)
    }

    func search(_ query: String, translation: BibleTranslation, page: Int, scope: BibleSearchScope = .all) async throws -> BibleSearchPage {
        guard let bibleID = TranslationCatalog.apiIDs[translation] else { throw BibleError.notOnPlan }
        guard page > 0 else { throw BibleError.notFound }
        let response: OnlineBibleSearch.APIResponse = try await get("bibles/\(bibleID)/search",
                                                                  query: OnlineBibleSearch.apiQuery(query, page: page, scope: scope))
        try Task.checkCancellation()
        return try response.page(page)
    }

    // MARK: Network

    private func fetchChapter(bibleID: String, translation: BibleTranslation, bookID: String, chapter: Int) async throws -> ChapterText {
        guard let code = USFM.code(for: bookID) else { throw BibleError.notFound }
        let response: ChapterResponse = try await get("bibles/\(bibleID)/chapters/\(code).\(chapter)", query: [
            URLQueryItem(name: "content-type", value: "json"),
            URLQueryItem(name: "include-notes", value: "false"),
            URLQueryItem(name: "include-titles", value: "true"),
            URLQueryItem(name: "include-chapter-numbers", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "true"),
            URLQueryItem(name: "include-verse-spans", value: "false"),
        ])
        let blocks = response.data.content.blocks
        let verses = OnlinePassage.verses(blocks)
        guard !verses.isEmpty else { throw BibleError.unreadable }
        return ChapterText(bookID: bookID, chapter: chapter, translation: translation.abbreviation, verses: verses,
                           layout: blocks, copyright: translation.chapterNotice,
                           fetched: now(), origin: .live)
    }

    private func get<T: Decodable>(_ path: String, query: [URLQueryItem]) async throws -> T {
        guard let key else { throw BibleError.badKey }
        var components = URLComponents(url: Self.baseURL.appending(path: path), resolvingAgainstBaseURL: false)!
        components.queryItems = query
        var request = URLRequest(url: components.url!, timeoutInterval: 20)
        request.setValue(key, forHTTPHeaderField: "api-key")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let data: Data, response: URLResponse
        do {
            (data, response) = try await transport.data(for: request)
        } catch let error as URLError {
            throw Self.error(for: error)
        } catch {
            throw BibleError.offline
        }
        // Every answer from API.Bible counts towards the monthly limit.
        usage.record(now())
        guard let http = response as? HTTPURLResponse else { throw BibleError.unreadable }
        switch http.statusCode {
        case 200..<300:
            do { return try JSONDecoder().decode(T.self, from: data) } catch { throw BibleError.unreadable }
        case 401: throw BibleError.badKey
        case 403:
            // A wrong key is a 403 too ({"statusCode":403,"error":"Forbidden","message":"Invalid API key"});
            // otherwise 403 means this Bible isn't on the plan.
            let message = (try? JSONDecoder().decode(APIErrorBody.self, from: data))?.message ?? ""
            throw message.localizedCaseInsensitiveContains("key") ? BibleError.badKey : BibleError.notOnPlan
        case 404: throw BibleError.notFound
        case 429: throw BibleError.rateLimited(retryAfter: http.value(forHTTPHeaderField: "Retry-After").flatMap { Int($0) })
        default: throw BibleError.server(http.statusCode)
        }
    }

    /// Connection problems all read as "offline".
    static func error(for error: URLError) -> BibleError {
        switch error.code {
        case .badServerResponse, .cannotDecodeContentData, .cannotParseResponse: .unreadable
        default: .offline
        }
    }

}

/// API.Bible's error answer: {"statusCode": 403, "error": "Forbidden", "message": "Invalid API key"}.
nonisolated struct APIErrorBody: Decodable, Sendable {
    let statusCode: Int?
    let error: String?
    let message: String?
}

/// `GET /bibles/{bibleId}/chapters/{chapterId}`.
nonisolated struct ChapterResponse: Decodable, Sendable {
    let data: Content
    struct Content: Decodable, Sendable {
        let id: String?
        let content: APIChapterContent
        let copyright: String?
    }
}

// MARK: - Completeness

/// A safety net for every online translation: a chapter that parses to far fewer verses than the Bible
/// has is never saved or shown as complete.
@MainActor
enum ChapterCompleteness {
    /// False when the chapter has less than half the verses the built-in ASV has for it. Versifications
    /// differ by a verse or two, never by half, so this catches a parse that stopped early (NLT Genesis 1
    /// once came out as 2 of 31). With no built-in chapter to compare, the text is taken as it is.
    static func isComplete(_ text: ChapterText, comparedWith builtIn: any BibleService) -> Bool {
        guard let expected = builtIn.cachedChapter(bookID: text.bookID, chapter: text.chapter, translation: .asv)?.verses.count
        else { return true }
        return text.verses.count * 2 >= expected
    }
}

// MARK: - Parsing

nonisolated enum ChapterParser {
    /// Verses from `content-type=text`, where each verse starts with its number in brackets:
    /// "     [1] In the beginning God created… [2] Now the earth…". Whitespace and line breaks
    /// are folded into single spaces.
    static func verses(fromText content: String) -> [Verse] {
        let markers = content.matches(of: /\[(\d+)\]/)
        var out: [Verse] = []
        var seen: Set<Int> = []
        for (i, m) in markers.enumerated() {
            guard let number = Int(m.output.1) else { continue }
            let end = i + 1 < markers.count ? markers[i + 1].range.lowerBound : content.endIndex
            let text = content[m.range.upperBound..<end]
                .split(whereSeparator: \.isWhitespace).joined(separator: " ")
            guard !text.isEmpty, seen.insert(number).inserted else { continue }
            out.append(Verse(number: number, text: text))
        }
        return out
    }
}

/// API.Bible's book codes (USFM), in the catalogue's order.
nonisolated enum USFM {
    static let codes = ["GEN", "EXO", "LEV", "NUM", "DEU", "JOS", "JDG", "RUT", "1SA", "2SA", "1KI", "2KI", "1CH", "2CH", "EZR",
                        "NEH", "EST", "JOB", "PSA", "PRO", "ECC", "SNG", "ISA", "JER", "LAM", "EZK", "DAN", "HOS", "JOL", "AMO",
                        "OBA", "JON", "MIC", "NAM", "HAB", "ZEP", "HAG", "ZEC", "MAL",
                        "MAT", "MRK", "LUK", "JHN", "ACT", "ROM", "1CO", "2CO", "GAL", "EPH", "PHP", "COL", "1TH", "2TH", "1TI",
                        "2TI", "TIT", "PHM", "HEB", "JAS", "1PE", "2PE", "1JN", "2JN", "3JN", "JUD", "REV"]

    @MainActor static func code(for bookID: String) -> String? {
        BibleCatalog.books.firstIndex { $0.id == bookID }.map { codes[$0] }
    }
}

// MARK: - Cache

/// Chapters on the device, one small file per chapter and translation, with the fetch date.
/// Only chapters someone opened are ever stored.
@MainActor
final class ChapterCache {
    /// A cached chapter older than this is refreshed when online (30 days).
    nonisolated static let maxAge: TimeInterval = 30 * 24 * 60 * 60

    let folder: URL

    init(folder: URL? = nil) {
        self.folder = folder ?? URL.applicationSupportDirectory.appending(path: "BibleText", directoryHint: .isDirectory)
    }

    private func file(translation: String, bookID: String, chapter: Int) -> URL {
        folder.appending(path: translation, directoryHint: .isDirectory).appending(path: "\(bookID).\(chapter).json")
    }

    func load(translation: String, bookID: String, chapter: Int) -> ChapterText? {
        guard let data = try? Data(contentsOf: file(translation: translation, bookID: bookID, chapter: chapter)),
              var text = try? JSONDecoder().decode(ChapterText.self, from: data) else { return nil }
        // Old flat verse text may stop at the first poetry line while the saved layout is complete.
        // Rebuild only when the layout covers the same verses; retain the original download date.
        if let layout = text.layout {
            let verses = OnlinePassage.verses(layout)
            if verses.map(\.number) == text.verses.map(\.number), verses.allSatisfy({ !$0.text.isEmpty }), verses != text.verses {
                text = ChapterText(bookID: text.bookID, chapter: text.chapter, translation: text.translation,
                                   verses: verses, title: text.title, layout: layout, copyright: text.copyright,
                                   fetched: text.fetched, origin: .cache)
            }
        }
        text.origin = .cache
        return text
    }

    /// Removes expired API.Bible copies before any reader, quote or word-count access.
    func loadFresh(translation: String, bookID: String, chapter: Int, now: Date) -> ChapterText? {
        guard let text = load(translation: translation, bookID: bookID, chapter: chapter) else { return nil }
        guard now.timeIntervalSince(text.fetched) < Self.maxAge else {
            try? FileManager.default.removeItem(at: file(translation: translation, bookID: bookID, chapter: chapter))
            return nil
        }
        return text
    }

    func save(_ text: ChapterText) {
        let url = file(translation: text.translation, bookID: text.bookID, chapter: text.chapter)
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(text) else { return }
        try? data.write(to: url, options: .atomic)
    }

    /// How many chapters are stored (for the DEBUG overlay).
    var count: Int {
        let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)?.allObjects as? [URL] ?? []
        return files.filter { $0.pathExtension == "json" }.count
    }

    func removeAll() { try? FileManager.default.removeItem(at: folder) }
}

// MARK: - Usage

/// API calls this month, to compare with the plan's monthly limit (DEBUG overlay).
@MainActor @Observable
final class APIUsage {
    static let shared = APIUsage()
    /// The Starter plan's monthly limit, for the overlay.
    static let monthlyLimit = 5_000

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey: String
    private(set) var counts: [String: Int]

    init(defaults: UserDefaults = AppPreferences.defaults, storageKey: String = "bible.apiCalls") {
        self.defaults = defaults
        self.storageKey = storageKey
        counts = defaults.dictionary(forKey: storageKey) as? [String: Int] ?? [:]
    }

    static func month(_ date: Date) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", c.year ?? 0, c.month ?? 0)
    }

    func record(_ date: Date = .now) {
        counts[Self.month(date), default: 0] += 1
        defaults.set(counts, forKey: storageKey)
    }

    func calls(in date: Date = .now) -> Int { counts[Self.month(date)] ?? 0 }
}
