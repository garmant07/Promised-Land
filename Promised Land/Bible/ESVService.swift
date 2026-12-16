import Foundation

/// One opened chapter per request. No prefetching, URL cache, or separate saved verse snippets.
@MainActor
final class ESVService: BibleService, BibleSearching {
    private let key: String?
    private let transport: any HTTPTransport
    let cache: ESVChapterCache
    private let fallback: any BibleService
    var now: () -> Date = { .now }

    init(key: String?, transport: (any HTTPTransport)? = nil, cache: ESVChapterCache? = nil,
         fallback: (any BibleService)? = nil) {
        self.key = APIBibleService.configuredKey(key)
        self.transport = transport ?? URLSessionTransport()
        self.cache = cache ?? ESVChapterCache()
        self.fallback = fallback ?? LocalBibleService.shared
    }

    static func fromBundle(_ bundle: Bundle = .main, fallback: any BibleService) -> ESVService {
        ESVService(key: bundle.object(forInfoDictionaryKey: "ESVAPIKey") as? String, fallback: fallback)
    }

    var isLive: Bool { key != nil }
    var translations: [BibleTranslation] { isLive ? [.esv] : [] }
    var unavailableTranslations: [BibleTranslation] { isLive ? [] : [.esv] }
    func prepare() async {}
    func hasText(bookID: String, chapter: Int) -> Bool { isLive || fallback.hasText(bookID: bookID, chapter: chapter) }

    func cachedChapter(bookID: String, chapter: Int, translation: BibleTranslation?) -> ChapterText? {
        cache.load(bookID: bookID, chapter: chapter, opened: now())
            .flatMap { ChapterCompleteness.isComplete($0, comparedWith: fallback) ? $0 : nil }
            ?? fallback.cachedChapter(bookID: bookID, chapter: chapter, translation: .asv)
    }

    func chapter(bookID: String, chapter: Int, translation: BibleTranslation?) async throws -> ChapterText {
        if let saved = cache.load(bookID: bookID, chapter: chapter, opened: now()),
           ChapterCompleteness.isComplete(saved, comparedWith: fallback) { return saved }
        guard let key else { return try await fallback.chapter(bookID: bookID, chapter: chapter, translation: .asv) }
        do {
            guard let book = BibleCatalog.book(id: bookID) else { throw BibleError.notFound }
            var url = URLComponents(string: "https://api.esv.org/v3/passage/html/")!
            url.queryItems = [URLQueryItem(name: "q", value: "\(book.name) \(chapter)")] + [
                "include-headings": "true", "include-verse-numbers": "true", "include-first-verse-numbers": "true",
                "include-footnotes": "false", "include-footnote-body": "false", "include-copyright": "false",
                "include-short-copyright": "false", "include-passage-references": "false", "include-audio-link": "false",
                "include-chapter-numbers": "false", "include-css-link": "false"
            ].map { URLQueryItem(name: $0.key, value: $0.value) }
            guard let endpoint = url.url else { throw BibleError.unreadable }
            var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData)
            request.setValue("Token \(key)", forHTTPHeaderField: "Authorization")
            // A chapter that parses far too short is asked for once more, then never saved or shown as complete.
            var text = try await download(request, bookID: bookID, chapter: chapter)
            if !ChapterCompleteness.isComplete(text, comparedWith: fallback) {
                text = try await download(request, bookID: bookID, chapter: chapter)
                guard ChapterCompleteness.isComplete(text, comparedWith: fallback) else { throw BibleError.unreadable }
            }
            cache.save(text, opened: now())
            return text
        } catch {
            return try await fallback.chapter(bookID: bookID, chapter: chapter, translation: .asv)
        }
    }

    private func download(_ request: URLRequest, bookID: String, chapter: Int) async throws -> ChapterText {
        let (data, response) = try await transport.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw BibleError.offline }
        let payload = try JSONDecoder().decode(Response.self, from: data)
        let blocks = try ESVHTMLParser.blocks(payload.passages.joined())
        return ChapterText(bookID: bookID, chapter: chapter, translation: "ESV", verses: OnlinePassage.verses(blocks),
                           layout: blocks, copyright: BibleTranslation.esv.chapterNotice, fetched: now())
    }

    func search(_ query: String, translation: BibleTranslation, page: Int, scope: BibleSearchScope = .all) async throws -> BibleSearchPage {
        guard translation == .esv, let key else { throw BibleError.badKey }
        guard (1...10).contains(page) else { throw BibleError.notFound }
        let request = try OnlineBibleSearch.esvRequest(query: query, page: page, key: key)
        let (data, response) = try await transport.data(for: request)
        #if DEBUG
        ESVSearchUsage.shared.record()
        #endif
        try Task.checkCancellation()
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw BibleError.offline }
        return try OnlineBibleSearch.esvPage(data, page: page)
    }

    private struct Response: Decodable { let passages: [String] }
}

/// The only persistent home for ESV text. Access times survive relaunch; eviction happens in `save`, before writing.
/// Creating the cache does no file work.
@MainActor
final class ESVChapterCache {
    static let verseLimit = 500
    let folder: URL

    init(folder: URL? = nil) {
        self.folder = folder ?? URL.applicationSupportDirectory.appending(path: "BibleText/ESV", directoryHint: .isDirectory)
    }

    private func file(_ book: String, _ chapter: Int) -> URL { folder.appending(path: "\(book).\(chapter).json") }
    private var files: [URL] {
        // A fresh install has no folder yet; list nothing without touching it.
        var isFolder: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isFolder), isFolder.boolValue else { return [] }
        return (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey]))?
            .filter { $0.pathExtension == "json" } ?? []
    }
    private func read(_ url: URL) -> ChapterText? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ChapterText.self, from: data)
    }
    var verseCount: Int { files.reduce(0) { $0 + (read($1)?.verses.count ?? 0) } }

    func load(bookID: String, chapter: Int, opened: Date) -> ChapterText? {
        let url = file(bookID, chapter)
        guard var text = read(url) else { return nil }
        try? FileManager.default.setAttributes([.modificationDate: opened], ofItemAtPath: url.path)
        text.origin = .cache
        return text
    }

    func save(_ text: ChapterText, opened: Date) {
        guard text.translation == "ESV", text.verses.count <= Self.verseLimit else { return }
        let url = file(text.bookID, text.chapter)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? FileManager.default.removeItem(at: url)
        trim(reserving: text.verses.count)
        guard verseCount + text.verses.count <= Self.verseLimit,
              let data = try? JSONEncoder().encode(text) else { return }
        try? data.write(to: url, options: .atomic)
        try? FileManager.default.setAttributes([.modificationDate: opened], ofItemAtPath: url.path)
    }

    private func trim(reserving count: Int) {
        let ordered = files.sorted {
            let a = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            let b = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            return a == b ? $0.lastPathComponent < $1.lastPathComponent : a < b
        }
        var total = verseCount
        for url in ordered where total + count > Self.verseLimit {
            let verses = read(url)?.verses.count ?? 0
            do { try FileManager.default.removeItem(at: url); total -= verses } catch { return }
        }
    }
}
