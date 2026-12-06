import Foundation
import Testing
@testable import Promised_Land

private final class OnlineFixtureBundle: NSObject {}

@MainActor
struct OnlineTranslationTests {
    private func fixture(_ name: String) throws -> Data {
        let bundle = Bundle(for: OnlineFixtureBundle.self)
        let url = try #require(bundle.url(forResource: name, withExtension: "fixture"))
        return try Data(contentsOf: url)
    }

    private func folder() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "stage31-\(UUID().uuidString)")
    }

    @Test("API.Bible prose and poetry fixtures preserve verse numbers, structure and Jesus runs", arguments: ["NIV", "NLT", "CSB"])
    func apiBlocks(_ abbreviation: String) throws {
        let prose = try JSONDecoder().decode(ChapterResponse.self, from: fixture("\(abbreviation)_JHN.3")).data.content.blocks
        let poetry = try JSONDecoder().decode(ChapterResponse.self, from: fixture("\(abbreviation)_PSA.23")).data.content.blocks
        #expect(OnlinePassage.verses(prose).map(\.number) == Array(1...36))
        #expect(OnlinePassage.verses(poetry).map(\.number) == Array(1...6))
        #expect(prose.contains { $0.kind == "s" })
        #expect(prose.filter { $0.kind == "p" || $0.kind == "m" }.count > 1)
        #expect(prose.flatMap(\.runs).contains { $0.wordsOfJesus != nil })
        #expect(poetry.contains { $0.kind == "d" })
        #expect(poetry.contains { $0.kind == "q1" })
        #expect(!OnlinePassage.verses(poetry).contains { $0.text.contains("#") })
        #expect(!OnlinePassage.verses(prose)[0].text.contains("NicodemusJesus"))
        #expect(OnlinePassage.verses(prose).first { $0.number == 16 }?.text.contains("God") == true)
    }

    @Test("ESV HTML fixtures preserve complete verses, headings, poetry and no footnotes")
    func esvBlocks() throws {
        struct Response: Decodable { let passages: [String] }
        let prose = try ESVHTMLParser.blocks(JSONDecoder().decode(Response.self, from: fixture("ESV_JHN.3")).passages.joined())
        let poetry = try ESVHTMLParser.blocks(JSONDecoder().decode(Response.self, from: fixture("ESV_PSA.23")).passages.joined())
        #expect(OnlinePassage.verses(prose).map(\.number) == Array(1...36))
        #expect(OnlinePassage.verses(poetry).map(\.number) == Array(1...6))
        #expect(prose.contains { $0.kind == "s" })
        #expect(prose.flatMap(\.runs).contains { $0.wordsOfJesus != nil })
        #expect(poetry.contains { $0.kind == "q2" })
        #expect(poetry.contains { $0.kind == "d" })
        #expect(OnlinePassage.verses(poetry)[0].text == "The LORD is my shepherd; I shall not want.")
        #expect(OnlinePassage.verses(prose).first { $0.number == 16 }?.text == "“For God so loved the world, that he gave his only Son, that whoever believes in him should not perish but have eternal life.")
    }

    @Test("ESV request uses HTML without API copyright/footnotes and cached copies avoid requests")
    func esvRequest() async throws {
        let transport = MockTransport()
        transport.route("/passage/html/", body: String(decoding: try fixture("ESV_JHN.3"), as: UTF8.self))
        let cache = ESVChapterCache(folder: folder())
        defer { try? FileManager.default.removeItem(at: cache.folder) }
        let service = ESVService(key: "test-key", transport: transport, cache: cache)
        let text = try await service.chapter(bookID: "john", chapter: 3, translation: .esv)
        #expect(text.translation == "ESV")
        #expect(text.words == ReadingGate.words(text.verses))
        let request = try #require(transport.requests.first)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Token test-key")
        let query = URLComponents(url: try #require(request.url), resolvingAgainstBaseURL: false)?.queryItems ?? []
        for name in ["include-copyright", "include-short-copyright", "include-footnotes", "include-footnote-body"] {
            #expect(query.first { $0.name == name }?.value == "false")
        }
        transport.offline = true
        #expect(try await service.chapter(bookID: "john", chapter: 3, translation: .esv).translation == "ESV")
        #expect(transport.requests.count == 1)
        #expect(try await service.chapter(bookID: "john", chapter: 4, translation: .esv).translation == "ASV")
    }

    @Test("All saved ESV chapters share a persistent 500-verse LRU limit")
    func esvCap() throws {
        let location = folder()
        defer { try? FileManager.default.removeItem(at: location) }
        let cache = ESVChapterCache(folder: location)
        let start = Date(timeIntervalSince1970: 2_000_000_000)
        func chapter(_ n: Int, count: Int = 100) -> ChapterText {
            ChapterText(bookID: "psalms", chapter: n, translation: "ESV",
                        verses: (1...count).map { Verse(number: $0, text: "Test verse") },
                        copyright: "Test", fetched: start)
        }
        for n in 1...5 { cache.save(chapter(n), opened: start + Double(n)) }
        #expect(cache.verseCount == 500)
        _ = cache.load(bookID: "psalms", chapter: 1, opened: start + 10)
        cache.save(chapter(6), opened: start + 11)
        #expect(cache.verseCount == 500)
        #expect(cache.load(bookID: "psalms", chapter: 2, opened: start + 12) == nil)
        #expect(cache.load(bookID: "psalms", chapter: 1, opened: start + 12) != nil)
        let reopened = ESVChapterCache(folder: location)
        #expect(reopened.verseCount == 500)
        reopened.save(chapter(7, count: 501), opened: start + 13)
        #expect(reopened.verseCount == 500)
        #expect(reopened.load(bookID: "psalms", chapter: 7, opened: start + 14) == nil)
    }

    @Test("An ESV service with a cache folder that does not exist yet starts without touching disk")
    func esvEmptyCacheFolder() async throws {
        let location = folder()
        defer { try? FileManager.default.removeItem(at: location) }
        #expect(!FileManager.default.fileExists(atPath: location.path))
        let service = ESVService(key: "test-key", transport: MockTransport(), cache: ESVChapterCache(folder: location),
                                 fallback: LocalBibleService.shared)
        #expect(service.cache.verseCount == 0)
        #expect(service.cachedChapter(bookID: "john", chapter: 3, translation: .esv)?.translation != "ESV")
        #expect(!FileManager.default.fileExists(atPath: location.path))
    }

    @Test("Expired API copies cannot appear in quotes or offline, and fresh copies make no requests")
    func apiExpiry() async throws {
        let location = folder()
        defer { try? FileManager.default.removeItem(at: location) }
        let cache = ChapterCache(folder: location)
        let transport = MockTransport()
        transport.route("/chapters/JHN.3", body: String(decoding: try fixture("NIV_JHN.3"), as: UTF8.self))
        let service = APIBibleService(key: "test-key", transport: transport, cache: cache, fallback: LocalBibleService())
        let start = Date.now
        service.now = { start }
        let live = try await service.chapter(bookID: "john", chapter: 3, translation: .niv)
        #expect(live.translation == "NIV")
        transport.offline = true
        #expect(try await service.chapter(bookID: "john", chapter: 3, translation: .niv).translation == "NIV")
        #expect(transport.requests.count == 1)
        service.now = { start + ChapterCache.maxAge + 1 }
        #expect(service.cachedChapter(bookID: "john", chapter: 3, translation: .niv)?.translation == "ASV")
        #expect(try await service.chapter(bookID: "john", chapter: 3, translation: .niv).translation == "ASV")
        #expect(cache.load(translation: "NIV", bookID: "john", chapter: 3) == nil)
        transport.offline = false
        #expect(try await service.chapter(bookID: "john", chapter: 3, translation: .niv).translation == "NIV")
        #expect(transport.requests.count == 2)
    }

    @Test("Missing keys leave built-ins available, online choices unavailable, and ASV counts offline")
    func noKeys() async throws {
        let transport = MockTransport(); transport.offline = true
        let local = LocalBibleService()
        let api = APIBibleService(key: nil, transport: transport, cache: ChapterCache(folder: folder()), fallback: local)
        let esv = ESVService(key: nil, transport: transport, cache: ESVChapterCache(folder: folder()), fallback: local)
        let service = RoutedBibleService(local: local, api: api, esv: esv)
        #expect(service.translations == [.asv, .kjv, .bsb])
        #expect(service.unavailableTranslations == [.esv, .niv, .nlt, .csb])
        for translation in TranslationCatalog.online {
            let text = try await service.chapter(bookID: "john", chapter: 3, translation: translation)
            #expect(text.translation == "ASV")
            #expect(text.words > 0)
        }
        #expect(transport.requests.isEmpty)
    }
    @Test("Saved quotes select only the requested translation or labelled ASV, without HTTP")
    func quoteLabels() throws {
        let location = folder()
        defer { try? FileManager.default.removeItem(at: location) }
        let cache = ChapterCache(folder: location)
        let transport = MockTransport()
        let local = LocalBibleService()
        let api = APIBibleService(key: "test-key", transport: transport, cache: cache, fallback: local)
        let service = RoutedBibleService(local: local, api: api)
        let blocks = try JSONDecoder().decode(ChapterResponse.self, from: fixture("NIV_JHN.3")).data.content.blocks
        cache.save(ChapterText(bookID: "john", chapter: 3, translation: "NIV", verses: OnlinePassage.verses(blocks),
                               layout: blocks, copyright: BibleTranslation.niv.chapterNotice, fetched: .now))
        let niv = SavedVerseQuote.resolve(reference: "John 3:16", service: service, translation: .niv)
        #expect(niv?.translation == "NIV")
        let csb = SavedVerseQuote.resolve(reference: "John 3:16", service: service, translation: .csb)
        #expect(csb?.translation == "ASV")
        #expect(csb?.text.contains("only begotten Son") == true)
        #expect(transport.requests.isEmpty)
    }

}
