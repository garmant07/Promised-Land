import Foundation

/// Full public-domain Bibles stored as one JSON resource per book. `NSCache` retains recently read
/// books and automatically discards them under memory pressure.
@MainActor
final class LocalBibleService: BibleService {
    static let shared = LocalBibleService()

    private let bundle: Bundle
    private let books = NSCache<NSString, LocalBookBox>()

    init(bundle: Bundle = .main) {
        self.bundle = bundle
        books.countLimit = 3
    }

    var isLive: Bool { false }
    var translations: [BibleTranslation] { TranslationCatalog.builtIn }
    var unavailableTranslations: [BibleTranslation] { [] }
    func prepare() async {}

    func chapter(bookID: String, chapter: Int, translation: BibleTranslation?) async throws -> ChapterText {
        guard let translation = localTranslation(translation),
              let text = loadChapter(bookID: bookID, chapter: chapter, translation: translation, loadsBook: true) else {
            throw BibleError.noText
        }
        return text
    }

    func cachedChapter(bookID: String, chapter: Int, translation: BibleTranslation?) -> ChapterText? {
        guard let translation = localTranslation(translation) else { return nil }
        return loadChapter(bookID: bookID, chapter: chapter, translation: translation, loadsBook: true)
    }

    func hasText(bookID: String, chapter: Int) -> Bool {
        guard let book = BibleCatalog.book(id: bookID) else { return false }
        return book.chapterNumbers.contains(chapter) && !TranslationCatalog.builtIn.isEmpty
    }

    private func localTranslation(_ translation: BibleTranslation?) -> BibleTranslation? {
        let candidate = translation ?? TranslationCatalog.builtIn.first
        return candidate?.isBuiltIn == true ? candidate : nil
    }

    private func loadChapter(bookID: String, chapter: Int, translation: BibleTranslation, loadsBook: Bool) -> ChapterText? {
        guard case .bundled(let folder) = translation.source,
              let code = USFM.code(for: bookID),
              let book = loadsBook ? loadBook(code: code, folder: folder, translation: translation) : cachedBook(code: code, translation: translation),
              let localChapter = book.chapters[String(chapter)] else { return nil }
        return ChapterText(bookID: bookID, chapter: chapter, translation: translation.abbreviation,
                           verses: localChapter.derivedVerses, title: localChapter.title,
                           layout: localChapter.blocks,
                           copyright: translation.chapterNotice, fetched: .distantPast, origin: .bundled)
    }

    private func loadBook(code: String, folder: String, translation: BibleTranslation) -> LocalBook? {
        let key = "\(translation.abbreviation)/\(code)" as NSString
        if let cached = books.object(forKey: key) { return cached.book }
        // Xcode flattens synchronized resources, so the translation prefix prevents collisions.
        let resourceName = "\(translation.abbreviation)_\(code)"
        guard let url = bundle.url(forResource: resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let book = try? JSONDecoder().decode(LocalBook.self, from: data) else { return nil }
        books.setObject(LocalBookBox(book), forKey: key)
        return book
    }

    func searchResources(translation: BibleTranslation) throws -> [BibleSearchResource] {
        guard translation.isBuiltIn else { throw BibleError.noText }
        return try BibleCatalog.books.map { book in
            guard let code = USFM.code(for: book.id),
                  let url = bundle.url(forResource: "\(translation.abbreviation)_\(code)", withExtension: "json") else {
                throw BibleError.noText
            }
            return BibleSearchResource(bookID: book.id, url: url)
        }
    }

    private func cachedBook(code: String, translation: BibleTranslation) -> LocalBook? {
        books.object(forKey: "\(translation.abbreviation)/\(code)" as NSString)?.book
    }
}

@MainActor
final class RoutedBibleService: BibleService {
    let local: LocalBibleService
    let api: APIBibleService
    let esv: ESVService

    init(local: LocalBibleService, api: APIBibleService, esv: ESVService? = nil) {
        self.local = local
        self.api = api
        self.esv = esv ?? ESVService(key: nil, fallback: local)
    }

    static func fromBundle(_ bundle: Bundle = .main) -> RoutedBibleService {
        let local = LocalBibleService(bundle: bundle)
        return RoutedBibleService(local: local, api: APIBibleService.fromBundle(bundle, fallback: local),
                                  esv: ESVService.fromBundle(bundle, fallback: local))
    }

    var isLive: Bool { api.isLive || esv.isLive }
    var translations: [BibleTranslation] { local.translations + esv.translations + api.translations }
    var unavailableTranslations: [BibleTranslation] { esv.unavailableTranslations + api.unavailableTranslations }
    func prepare() async { await api.prepare() }

    func chapter(bookID: String, chapter: Int, translation: BibleTranslation?) async throws -> ChapterText {
        let selected = translation ?? translations.first ?? .asv
        if selected.isBuiltIn {
            return try await local.chapter(bookID: bookID, chapter: chapter, translation: selected)
        }
        if selected == .esv { return try await esv.chapter(bookID: bookID, chapter: chapter, translation: selected) }
        return try await api.chapter(bookID: bookID, chapter: chapter, translation: selected)
    }

    func cachedChapter(bookID: String, chapter: Int, translation: BibleTranslation?) -> ChapterText? {
        let selected = translation ?? translations.first ?? .asv
        if selected.isBuiltIn {
            return local.cachedChapter(bookID: bookID, chapter: chapter, translation: selected)
        }
        if selected == .esv { return esv.cachedChapter(bookID: bookID, chapter: chapter, translation: selected) }
        return api.cachedChapter(bookID: bookID, chapter: chapter, translation: selected)
    }

    func hasText(bookID: String, chapter: Int) -> Bool { local.hasText(bookID: bookID, chapter: chapter) || api.hasText(bookID: bookID, chapter: chapter) }
}

private final class LocalBookBox {
    let book: LocalBook
    init(_ book: LocalBook) { self.book = book }
}

nonisolated struct LocalBook: Decodable {
    let chapters: [String: LocalChapter]
}

nonisolated struct LocalChapter: Decodable {
    let title: String?
    let blocks: [PassageBlock]

    var derivedVerses: [Verse] {
        var result: [(number: Int, text: [String])] = []
        let textKinds = Set(["p", "m", "pi", "nb", "q1", "q2", "q3"])
        for block in blocks where textKinds.contains(block.kind) {
            for run in block.runs {
                if let number = run.verse {
                    result.append((number, []))
                } else if let text = run.displayedText, !result.isEmpty {
                    result[result.count - 1].text.append(text)
                }
            }
        }
        return result.map { item in
            let text = item.text.reduce(into: "") { joined, run in
                if joined.isEmpty || run.hasPrefix("-") {
                    joined += run
                } else {
                    joined += " " + run
                }
            }
            return Verse(number: item.number, text: text)
        }
    }
}
