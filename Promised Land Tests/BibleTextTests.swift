import Testing
import Foundation
@testable import Promised_Land

// MARK: - Mocks

/// A BibleService the tests script: chapters it has, chapters that fail, and what's "cached".
@MainActor
final class MockBibleService: BibleService {
    var isLive = true
    var translations: [BibleTranslation] = [.niv, .csb]
    var unavailableTranslations: [BibleTranslation] = [.nlt]
    var chapters: [String: ChapterText] = [:]
    var cached: [String: ChapterText] = [:]
    /// Thrown by `chapter` (nil: answer from `chapters`).
    var failure: BibleError?
    private(set) var requests = 0

    static func key(_ book: String, _ chapter: Int) -> String { "\(book).\(chapter)" }

    func prepare() async {}

    func chapter(bookID: String, chapter: Int, translation: BibleTranslation?) async throws -> ChapterText {
        requests += 1
        if let failure { throw failure }
        guard let text = chapters[Self.key(bookID, chapter)] else { throw BibleError.noText }
        return text
    }

    func cachedChapter(bookID: String, chapter: Int, translation: BibleTranslation?) -> ChapterText? { cached[Self.key(bookID, chapter)] }
    func hasText(bookID: String, chapter: Int) -> Bool { isLive }
}

/// Answers requests from a script, and records them. Throws `URLError` to play "offline".
@MainActor
final class MockTransport: HTTPTransport {
    var offline = false
    /// Path suffix → (status, body, headers).
    var routes: [(suffix: String, status: Int, body: String, headers: [String: String])] = []
    private(set) var requests: [URLRequest] = []

    func route(_ suffix: String, status: Int = 200, body: String, headers: [String: String] = [:]) {
        routes.append((suffix, status, body, headers))
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        if offline { throw URLError(.notConnectedToInternet) }
        requests.append(request)
        let path = request.url!.path()
        guard let r = routes.last(where: { path.hasSuffix($0.suffix) }) else {
            return (Data(), HTTPURLResponse(url: request.url!, statusCode: 404, httpVersion: nil, headerFields: nil)!)
        }
        return (Data(r.body.utf8), HTTPURLResponse(url: request.url!, statusCode: r.status, httpVersion: nil, headerFields: r.headers)!)
    }
}

@MainActor
private func text(_ book: String, _ chapter: Int, _ verses: [String], translation: String = "NIV", fetched: Date = .now) -> ChapterText {
    ChapterText(bookID: book, chapter: chapter, translation: translation,
                verses: verses.enumerated().map { Verse(number: $0.offset + 1, text: $0.element) },
                copyright: "© Test", fetched: fetched)
}

// MARK: - Live service (mock transport)

@MainActor
struct APIBibleServiceTests {
    static let bibles = """
    {"data":[
      {"id":"aaa-niv-01","abbreviation":"NIV","abbreviationLocal":"NIV","name":"New International Version"},
      {"id":"bbb-kjv-01","abbreviation":"engKJV","abbreviationLocal":"KJV","name":"King James Version"},
      {"id":"ccc-csb-01","abbreviation":"csb","abbreviationLocal":"CSB","name":"Christian Standard Bible"}
    ]}
    """
    static let john3 = """
    {"data":{"id":"JHN.3","content":"     [1] Now there was a Pharisee, a man named Nicodemus.\\n     [2] He came to Jesus at night. [16] For God so loved the world.","copyright":"THE HOLY BIBLE, NEW INTERNATIONAL VERSION®, NIV® Copyright © 1973, 1978, 1984, 2011 by Biblica, Inc.®"},"meta":{"fums":""}}
    """

    struct Setup {
        let service: APIBibleService
        let transport: MockTransport
        let usage: APIUsage
        let clock: Clock
    }

    /// A settable "now".
    final class Clock { var now = Date(timeIntervalSince1970: 2_000_000_000) }

    func make(key: String? = "test-key") -> Setup {
        let defaults = UserDefaults(suiteName: "bible-tests-\(UUID().uuidString)")!
        let transport = MockTransport()
        transport.route("/bibles", body: Self.bibles)
        transport.route("/chapters/JHN.3", body: Self.john3)
        let usage = APIUsage(defaults: defaults)
        let cache = ChapterCache(folder: FileManager.default.temporaryDirectory.appending(path: "bible-cache-\(UUID().uuidString)"))
        let service = APIBibleService(key: key, transport: transport, cache: cache, usage: usage, defaults: defaults)
        let clock = Clock()
        service.now = { clock.now }
        return Setup(service: service, transport: transport, usage: usage, clock: clock)
    }

    @Test("A missing, empty or placeholder key means no live text")
    func keys() {
        #expect(APIBibleService.configuredKey(nil) == nil)
        #expect(APIBibleService.configuredKey("  ") == nil)
        #expect(APIBibleService.configuredKey("$(API_BIBLE_KEY)") == nil)
        #expect(APIBibleService.configuredKey("your-api-bible-key-here") == nil)
        #expect(APIBibleService.configuredKey("abc123") == "abc123")
        #expect(!APIBibleService(key: nil).isLive)
    }

    @Test("First run finds NIV, NLT and CSB by abbreviation; one that isn't on the plan is hidden")
    func lookUpTranslations() async throws {
        let s = make()
        await s.service.prepare()
        #expect(s.service.translations == [.niv, .csb])
        #expect(s.service.unavailableTranslations == [.nlt])
        #expect(s.service.directory?.ids[.csb] == "ccc-csb-01")
        let request = try #require(s.transport.requests.first)
        #expect(request.value(forHTTPHeaderField: "api-key") == "test-key")
        #expect(request.url?.host() == "rest.api.bible")
        #expect(request.url?.path() == "/v1/bibles")
        // Saved: preparing again doesn't ask again.
        await s.service.prepare()
        #expect(s.transport.requests.count == 1)
    }

    @Test("A chapter is fetched once as plain text without notes, then read from the cache")
    func fetchThenCache() async throws {
        let s = make()
        let first = try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        #expect(first.origin == .live)
        #expect(first.verses.map(\.number) == [1, 2, 16])
        #expect(first.verses[0].text == "Now there was a Pharisee, a man named Nicodemus.")
        #expect(first.copyright.contains("Biblica"))
        let request = try #require(s.transport.requests.last)
        #expect(request.url?.path() == "/v1/bibles/aaa-niv-01/chapters/JHN.3")
        let query = Dictionary(uniqueKeysWithValues: URLComponents(url: request.url!, resolvingAgainstBaseURL: false)!
            .queryItems!.map { ($0.name, $0.value ?? "") })
        #expect(query["content-type"] == "text")
        #expect(query["include-notes"] == "false")
        #expect(query["include-verse-numbers"] == "true")

        let again = try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        #expect(again.origin == .cache)
        #expect(again.verses == first.verses)
        // The bibles lookup and one chapter: nothing else was downloaded.
        #expect(s.transport.requests.count == 2)
        #expect(s.usage.calls(in: s.clock.now) == 2)
        #expect(s.service.cache.count == 1)
        #expect(s.service.cachedChapter(bookID: "john", chapter: 3, translation: .niv)?.verses.count == 3)
    }

    @Test("A cached chapter older than 30 days is refreshed when online, and kept when offline")
    func staleRefresh() async throws {
        let s = make()
        _ = try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        s.clock.now += 31 * 24 * 3600
        s.transport.offline = true
        let offline = try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        #expect(offline.origin == .staleCache)
        s.transport.offline = false
        let refreshed = try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        #expect(refreshed.origin == .live)
        #expect(refreshed.fetched == s.clock.now)
        // 29 days later it's still fresh: no request.
        let before = s.transport.requests.count
        s.clock.now += 29 * 24 * 3600
        #expect(try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv).origin == .cache)
        #expect(s.transport.requests.count == before)
    }

    @Test("Offline with nothing cached: the bundled sample if there is one, otherwise 'offline'")
    func offlineNoCache() async throws {
        let s = make()
        await s.service.prepare()
        s.transport.offline = true
        let genesis = try await s.service.chapter(bookID: "genesis", chapter: 1, translation: .niv)
        #expect(genesis.origin == .bundled && genesis.translation == "ASV")
        await #expect(throws: BibleError.offline) {
            try await s.service.chapter(bookID: "obadiah", chapter: 1, translation: .niv)
        }
    }

    @Test("Rate limits, bad keys and translations not on the plan give clear errors")
    func httpErrors() async throws {
        let s = make()
        await s.service.prepare()
        s.transport.route("/chapters/JHN.3", status: 429, body: "{}", headers: ["Retry-After": "120"])
        await #expect(throws: BibleError.rateLimited(retryAfter: 120)) {
            try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        }
        s.transport.route("/chapters/JHN.3", status: 401, body: "{}")
        await #expect(throws: BibleError.badKey) {
            try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        }
        // What API.Bible really answers for a wrong key (checked against the live API): a 403.
        s.transport.route("/chapters/JHN.3", status: 403,
                          body: #"{"statusCode": 403, "error": "Forbidden", "message": "Invalid API key"}"#)
        await #expect(throws: BibleError.badKey) {
            try await s.service.chapter(bookID: "john", chapter: 3, translation: .niv)
        }
        #expect(s.service.translations == [.niv, .csb])
        s.transport.route("/chapters/JHN.3", status: 403,
                          body: #"{"statusCode": 403, "error": "Forbidden", "message": "Bible not available on your plan"}"#)
        await #expect(throws: BibleError.notOnPlan) {
            try await s.service.chapter(bookID: "john", chapter: 3, translation: .csb)
        }
        // CSB isn't on this plan after all: it's hidden.
        #expect(s.service.translations == [.niv])
        #expect(BibleError.rateLimited(retryAfter: 120).message.contains("2 minutes"))
        #expect(BibleError.offline.title == "Connect to the internet to load this chapter")
        #expect(BibleError.offline.canRetry && !BibleError.badKey.canRetry)
    }

    @Test("A bad key shows as a bad key even when the first-run lookup is already under way")
    func badKeyDuringLookup() async {
        let s = make()
        s.transport.route("/bibles", status: 403, body: #"{"statusCode": 403, "error": "Forbidden", "message": "Invalid API key"}"#)
        async let first: Void = s.service.prepare()
        await #expect(throws: BibleError.badKey) {
            try await s.service.chapter(bookID: "john", chapter: 3, translation: nil)
        }
        await first
        #expect(s.service.translations.isEmpty)
    }

    @Test("Without a key, the bundled sample is used and nothing is requested")
    func noKey() async throws {
        let s = make(key: nil)
        let genesis = try await s.service.chapter(bookID: "genesis", chapter: 1, translation: nil)
        #expect(genesis.translation == "ASV")
        await #expect(throws: BibleError.noText) {
            try await s.service.chapter(bookID: "obadiah", chapter: 1, translation: nil)
        }
        #expect(s.transport.requests.isEmpty)
        #expect(s.service.translations.isEmpty)
    }

    @Test("Text output is split into numbered verses")
    func parser() {
        let verses = ChapterParser.verses(fromText: "The Beginning\n     [1] In the beginning God created.\n\n[2]   Now the earth  was formless. [3] And God said.")
        #expect(verses.map(\.number) == [1, 2, 3])
        #expect(verses[1].text == "Now the earth was formless.")
        #expect(ChapterParser.verses(fromText: "no numbers here").isEmpty)
    }

    @Test("Every book has an API.Bible code")
    func usfm() {
        #expect(USFM.codes.count == BibleCatalog.books.count)
        #expect(USFM.code(for: "genesis") == "GEN")
        #expect(USFM.code(for: "1samuel") == "1SA")
        #expect(USFM.code(for: "songofsongs") == "SNG")
        #expect(USFM.code(for: "john") == "JHN")
        #expect(USFM.code(for: "revelation") == "REV")
    }

    @Test("The remembered translation is used if available, otherwise the first that is")
    func choice() {
        #expect(BibleTranslation.choose(stored: "CSB", available: [.niv, .csb]) == .csb)
        #expect(BibleTranslation.choose(stored: "NLT", available: [.niv, .csb]) == .niv)
        #expect(BibleTranslation.choose(stored: "NIV", available: []) == nil)
    }
}

// MARK: - Built-in Bibles

@MainActor
struct LocalBibleServiceTests {
    @Test("Bundled Bible resources use unique translation-prefixed file names")
    func resourceNamesAreUnique() throws {
        let resourceURL = try #require(Bundle.main.resourceURL)
        let resources = try FileManager.default.contentsOfDirectory(at: resourceURL, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .map(\.lastPathComponent)
        #expect(Set(resources).count == resources.count)

        for translation in TranslationCatalog.builtIn {
            for code in USFM.codes {
                let name = "\(translation.abbreviation)_\(code)"
                #expect(Bundle.main.url(forResource: name, withExtension: "json") != nil)
            }
        }
    }

    @Test("Each built-in Bible contains 66 books and 1,189 chapters without USFM markup")
    func completeCorpus() async throws {
        let service = LocalBibleService()
        #expect(service.translations == [.asv, .kjv, .bsb])
        #expect(BibleCatalog.books.count == 66)

        for translation in service.translations {
            var chapters = 0
            for book in BibleCatalog.books {
                for chapter in book.chapterNumbers {
                    let loaded = try? await service.chapter(bookID: book.id, chapter: chapter, translation: translation)
                    let text = try #require(loaded, "Missing \(translation.abbreviation) text for \(book.id) \(chapter)")
                    #expect(!text.verses.isEmpty)
                    #expect(text.layout?.isEmpty == false)
                    let storedText = text.layout?.flatMap(\.runs).compactMap(\.displayedText).joined(separator: " ") ?? ""
                    #expect(!storedText.contains("\\"))
                    #expect(!storedText.contains("|"))
                    #expect(!storedText.contains("strong="))
                    #expect(!storedText.contains("[Selah"))
                    chapters += 1
                }
            }
            #expect(chapters == 1_189)
        }
    }

    @Test("Built-in spot checks match their eBible sources")
    func sourceText() async throws {
        let service = LocalBibleService()
        let expected: [(BibleTranslation, String, String, String, String)] = [
            (.asv, "In the beginning God created the heavens and the earth.", "Jehovah is my shepherd; I shall not want.", "For God so loved the world, that he gave his only begotten Son, that whosoever believeth on him should not perish, but have eternal life.", "American Standard Version (1901). Public domain."),
            (.kjv, "In the beginning God created the heaven and the earth.", "The LORD is my shepherd; I shall not want.", "¶ For God so loved the world, that he gave his only begotten Son, that whosoever believeth in him should not perish, but have everlasting life.", "King James Version. Public domain."),
            (.bsb, "In the beginning God created the heavens and the earth.", "The LORD is my shepherd; I shall not want.", "For God so loved the world that He gave His one and only Son, that everyone who believes in Him shall not perish but have eternal life.", "The Holy Bible, Berean Standard Bible, BSB is produced in cooperation with Bible Hub, Discovery Bible, OpenBible.com, and the Berean Bible Translation Committee."),
        ]

        for (translation, genesisText, psalmText, johnText, notice) in expected {
            let genesis = try await service.chapter(bookID: "genesis", chapter: 1, translation: translation)
            let psalm = try await service.chapter(bookID: "psalms", chapter: 23, translation: translation)
            let john = try await service.chapter(bookID: "john", chapter: 3, translation: translation)
            #expect(genesis.verses.first { $0.number == 1 }?.text == genesisText)
            #expect(psalm.verses.first { $0.number == 1 }?.text == psalmText)
            #expect(john.verses.first { $0.number == 16 }?.text == johnText)
            #expect(john.copyright == notice)
        }
    }

    @Test("Every built-in translation loads without an API key or network request")
    func offline() async throws {
        let transport = MockTransport()
        transport.offline = true
        let local = LocalBibleService()
        let api = APIBibleService(key: nil, transport: transport, fallback: local)
        let service = RoutedBibleService(local: local, api: api)

        for translation in TranslationCatalog.builtIn {
            #expect(local.cachedChapter(bookID: "obadiah", chapter: 1, translation: translation) == nil)
            let text = try await service.chapter(bookID: "obadiah", chapter: 1, translation: translation)
            #expect(text.translation == translation.abbreviation)
            #expect(text.origin == .bundled)
            #expect(local.cachedChapter(bookID: "obadiah", chapter: 1, translation: translation) == text)
        }
        #expect(transport.requests.isEmpty)
    }

    @Test("Built-in layout keeps paragraphs, poetry, titles, Selah, acrostics and Psalm books")
    func structure() async throws {
        let service = LocalBibleService()
        let genesis = try await service.chapter(bookID: "genesis", chapter: 1, translation: .asv)
        let psalm23 = try await service.chapter(bookID: "psalms", chapter: 23, translation: .asv)
        let psalm3 = try await service.chapter(bookID: "psalms", chapter: 3, translation: .asv)
        let psalm119 = try await service.chapter(bookID: "psalms", chapter: 119, translation: .asv)

        #expect(genesis.layout?.filter { $0.kind == "p" }.count ?? 0 > 1)
        #expect(genesis.layout?.flatMap(\.runs).contains { $0.italic != nil } == true)
        #expect(psalm23.layout?.contains { $0.kind == "q1" || $0.kind == "q2" } == true)
        #expect(psalm3.title == "A Psalm of David, when he fled from Absalom his son.")
        #expect(psalm3.layout?.filter { $0.kind == "qs" }.allSatisfy { $0.runs.compactMap(\.displayedText) == ["Selah"] } == true)
        #expect(psalm119.layout?.filter { $0.kind == "qc" }.count == 22)

        for (chapter, bookName) in [(1, "BOOK I"), (42, "BOOK II"), (73, "BOOK III"), (90, "BOOK IV"), (107, "BOOK V")] {
            for translation in TranslationCatalog.builtIn {
                let psalm = try await service.chapter(bookID: "psalms", chapter: chapter, translation: translation)
                #expect(psalm.layout?.first?.kind == "ms")
                #expect(psalm.layout?.first?.runs.first?.displayedText == bookName)
            }
        }

        var asvHasSectionHeading = false
        var bsbHasSectionHeading = false
        for book in BibleCatalog.books {
            for chapter in book.chapterNumbers {
                let asv = try await service.chapter(bookID: book.id, chapter: chapter, translation: .asv)
                let bsb = try await service.chapter(bookID: book.id, chapter: chapter, translation: .bsb)
                asvHasSectionHeading = asvHasSectionHeading || (asv.layout?.contains { $0.kind == "s" } == true)
                bsbHasSectionHeading = bsbHasSectionHeading || (bsb.layout?.contains { $0.kind == "s" } == true)
            }
        }
        #expect(!asvHasSectionHeading)
        #expect(bsbHasSectionHeading)
    }

    @Test("KJV epistle subscriptions are complete colophons")
    func kjvColophons() async throws {
        let service = LocalBibleService()
        let secondThessalonians = try await service.chapter(bookID: "2thessalonians", chapter: 3, translation: .kjv)
        let colophon = try #require(secondThessalonians.layout?.first { $0.kind == "colophon" })
        #expect(colophon.runs.compactMap(\.displayedText).joined(separator: " ") == "The second epistle to the Thessalonians was written from Athens.")

        var count = 0
        var hasSectionHeading = false
        for book in BibleCatalog.books {
            for chapter in book.chapterNumbers {
                let text = try await service.chapter(bookID: book.id, chapter: chapter, translation: .kjv)
                for block in text.layout ?? [] {
                    hasSectionHeading = hasSectionHeading || block.kind == "s"
                    if block.kind == "colophon" {
                        count += 1
                        #expect(block.runs.compactMap(\.displayedText).joined(separator: " ").hasSuffix("."))
                    }
                }
            }
        }
        #expect(count == 14)
        #expect(!hasSectionHeading)
    }

    @Test("ASV block-derived text matches the previously shipped flat corpus")
    func asvParity() async throws {
        let service = LocalBibleService()
        var hash: UInt64 = 14_695_981_039_346_656_037
        for (book, code) in zip(BibleCatalog.books, USFM.codes) {
            for chapter in book.chapterNumbers {
                let text = try await service.chapter(bookID: book.id, chapter: chapter, translation: .asv)
                var currentVerse: Int?
                var selahVerses = Set<Int>()
                for block in text.layout ?? [] {
                    for run in block.runs {
                        if let verse = run.verse { currentVerse = verse }
                    }
                    if block.kind == "qs", let currentVerse { selahVerses.insert(currentVerse) }
                }
                for verse in text.verses {
                    // Selah was intentionally removed from verse text. Psalm 119 letter headings were
                    // incorrectly appended to these verses by the old flat importer.
                    if (code == "PSA" && chapter == 119 && stride(from: 8, through: 168, by: 8).contains(verse.number)) || selahVerses.contains(verse.number) {
                        continue
                    }
                    for byte in "\(code)|\(chapter)|\(verse.number)|\(verse.text)\n".utf8 {
                        hash = (hash ^ UInt64(byte)) &* 1_099_511_628_211
                    }
                }
            }
        }
        #expect(hash == 725_412_299_698_161_638)
    }

    @Test("ASV uses the current finish flow and switching text updates the session word count")
    func asvUsesCurrentFinishFlowAndSwitchingUpdatesWordCount() async throws {
        let local = LocalBibleService()
        let asv = try await local.chapter(bookID: "genesis", chapter: 1, translation: .asv)
        let api = text("genesis", 1, ["one two three", "four five"], translation: "NIV")
        let session = ReadingSession(bookID: "translation-switch-test", chapter: 1)

        session.setText(asv, strictness: .standard)
        #expect(session.words == asv.words)
        session.markReachedEnd()
        #expect(session.canFinish)
        #expect(ReadingQuestionFlow.countsChapter(.skip, strictMode: false))
        #expect(!ReadingQuestionFlow.countsChapter(.skip, strictMode: true))
        session.setText(api, strictness: .standard)
        #expect(session.words == 5)
        session.setText(asv, strictness: .standard)
        #expect(session.words == asv.words)
    }
}

// MARK: - Through the BibleService protocol (mock service)

@MainActor
struct BibleServiceClientTests {
    @Test("The reader shows the text, or why not, and Retry loads it")
    func loader() async {
        let mock = MockBibleService()
        mock.chapters[MockBibleService.key("john", 3)] = text("john", 3, ["For God so loved the world."])
        let loader = ChapterLoader()

        mock.failure = .offline
        await loader.load(mock, bookID: "john", chapter: 3, translation: .niv)
        #expect(loader.state == .failed(.offline))

        mock.failure = nil  // back online: Retry
        await loader.load(mock, bookID: "john", chapter: 3, translation: .niv)
        #expect(loader.text?.verses.first?.text == "For God so loved the world.")

        await loader.load(mock, bookID: "obadiah", chapter: 1, translation: .niv)
        #expect(loader.state == .ownBible)
    }

    @Test("Reading time comes from the cached text's words, or a typical length")
    func wordCounts() {
        let mock = MockBibleService()
        mock.cached[MockBibleService.key("ruth", 1)] = text("ruth", 1, ["one two three", "four five"])
        #expect(ReadingGate.words(bookID: "ruth", chapter: 1, service: mock) == 5)
        #expect(ReadingGate.words(bookID: "ruth", chapter: 2, service: mock) == ReadingGate.typicalChapterWords)
    }

    @Test("A chapter without a written question gets one made from its cached text")
    func questionsFromText() throws {
        let mock = MockBibleService()
        // TextQuestion itself still supports the generated fallback path.
        mock.cached[MockBibleService.key("obadiah", 1)] = text("obadiah", 1, [
            "The vision of Obadiah concerning Edom and the messengers among the nations.",
            "See, I will make you small among the nations; you will be utterly despised.",
            "The pride of your heart has deceived you, you who live in the clefts of the rocks.",
        ])
        let cached = try #require(mock.cached[MockBibleService.key("obadiah", 1)])
        let q = try #require(TextQuestion.make(from: cached, bookName: "Obadiah"))
        #expect(q.options.count == 3)
        #expect(Set(q.options.map { $0.lowercased() }).count == 3)
        #expect(q.prompt.contains(TextQuestion.blank))
        #expect(!q.prompt.contains(q.options[q.answer]))
        #expect(q.reference.hasPrefix("Obadiah 1:"))
        #expect(q.source.hasSuffix("(NIV)"))
        // Imported questions take priority over generated text for books in the question set.
        #expect(QuestionData.question(bookID: "obadiah", chapter: 1, service: mock, translation: .niv)?.reviewed == true)

        // A written question still wins; nothing cached means no made-up question.
        mock.cached[MockBibleService.key("john", 3)] = text("john", 3, ["A long enough verse about Nicodemus coming at night to see Jesus."])
        #expect(QuestionData.question(bookID: "john", chapter: 3, service: mock, translation: .niv)?.reviewed == true)
        #expect(QuestionData.question(bookID: "nahum", chapter: 1, service: mock, translation: .niv)?.reviewed == true)
    }
}
