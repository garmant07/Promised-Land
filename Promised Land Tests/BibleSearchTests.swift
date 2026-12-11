import Foundation
import Testing
import SwiftUI
import UIKit
@testable import Promised_Land

private final class SearchFixtureBundle: NSObject {}

@MainActor
@Suite(.serialized)
struct BibleSearchTests {
    private func fixture(_ name: String) throws -> Data {
        let url = try #require(Bundle(for: SearchFixtureBundle.self).url(forResource: name, withExtension: "fixture"))
        return try Data(contentsOf: url)
    }

    private func wait(_ model: BibleSearchModel) async throws {
        for _ in 0..<500 {
            if !model.isLoading { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        Issue.record("Search did not finish within five seconds")
    }

    @Test("Every requested reference and numbered abbreviation resolves without network", arguments: [
        ("John 3:16", "john", 3, 16), ("ps 23", "psalms", 23, nil),
        ("1 cor 13", "1corinthians", 13, nil), ("song of songs 2", "songofsongs", 2, nil),
        ("jn 3", "john", 3, nil), ("2tim 1:7", "2timothy", 1, 7), ("3 jn 1:2", "3john", 1, 2)
    ])
    func references(input: String, book: String, chapter: Int, verse: Int?) throws {
        let route = try #require(BibleReferenceParser.resolved(input, translation: .esv))
        #expect(route.reference.bookID == book)
        #expect(route.reference.chapter == chapter)
        #expect(route.verse == verse)
        #expect(route.note == nil)
    }

    @Test("An excessive verse opens the last verse and explains its bounds", arguments: BibleTranslation.allCases)
    func excessiveVerse(translation: BibleTranslation) throws {
        let route = try #require(BibleReferenceParser.resolved("John 3:99", translation: translation))
        #expect(route.reference == ChapterRef(bookID: "john", chapter: 3))
        #expect(route.verse == 36)
        #expect(route.note == "John 3 has 36 verses")
        #expect(BibleReferenceParser.resolved("John 3:0", translation: translation)?.verse == 1)
    }

    @Test("An invalid chapter produces reference suggestions and no online request")
    func invalidChapter() {
        #expect(BibleReferenceParser.isReference("John 30"))
        #expect(BibleReferenceParser.resolved("John 30", translation: .esv) == nil)
        let model = BibleSearchModel()
        model.noReferenceResults("John 30", translation: .esv)
        #expect(model.hasSubmitted && !model.isLoading)
        #expect(model.hits.isEmpty && model.total == 0)
        #expect(model.nextPage == nil)
        #expect(BibleSearchSuggestions.references == ["Psalm 23", "John 10"])
        #expect(!BibleReferenceParser.isReference("light"))
    }

    @Test("A full bundled search returns exact whole-word matches in canonical order", arguments: [
        (BibleTranslation.asv, 230), (.kjv, 235), (.bsb, 199)
    ])
    func bundled(translation: BibleTranslation, count: Int) async throws {
        let page = try await LocalBibleService.shared.search("light", translation: translation)
        #expect(page.total == count)
        #expect(page.hits.count == count)
        #expect(page.nextPage == nil)
        #expect(page.hits.first?.id == "genesis.1.3")
        #expect(page.hits.allSatisfy { !BibleSearchWords.ranges(in: $0.text, query: "light").isEmpty })
        #expect(Set(page.hits.map(\.id)).count == page.hits.count)
        let none = try await LocalBibleService.shared.search("shepherdd", translation: translation)
        #expect(none.hits.isEmpty && none.total == 0)
    }

    @Test("All words are required; case is ignored and substring matches are excluded")
    func matching() {
        let verse = "Light and life: delight."
        #expect(BibleSearchWords.ranges(in: verse, query: "light").count == 1)
        #expect(BibleSearchWords.ranges(in: verse, query: "LIGHT").count == 1)
        #expect(BibleSearchWords.ranges(in: verse, query: "lig").isEmpty)
        #expect(BibleSearchWords.ranges(in: verse, query: "\"and life\"").count == 1)
    }

    @Test("Background scans respond to cancellation")
    func cancelLocal() async throws {
        let task = Task { try await LocalBibleService.shared.search("light", translation: .asv) }
        task.cancel()
        do {
            _ = try await task.value
            Issue.record("Cancelled local search returned results")
        } catch is CancellationError {
        }
    }

    @Test("ESV fixture requests use search pagination and never create a chapter cache")
    func esvRequest() async throws {
        let transport = MockTransport()
        transport.route("/passage/search/", body: String(decoding: try fixture("Search_ESV"), as: UTF8.self))
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let cache = ESVChapterCache(folder: folder)
        let service = ESVService(key: "fixture-key", transport: transport, cache: cache)
        let page = try await service.search("light", translation: .esv, page: 2)
        #expect(page.total == 235 && page.nextPage == 3)
        #expect(page.hits.first?.id == "genesis.1.3")
        let request = try #require(transport.requests.first)
        let url = try #require(request.url)
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(url.absoluteString.hasPrefix("https://api.esv.org/v3/passage/search/?"))
        #expect(query.first { $0.name == "q" }?.value == "light")
        #expect(query.first { $0.name == "page-size" }?.value == "20")
        #expect(query.first { $0.name == "page" }?.value == "2")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Token fixture-key")
        #expect(request.cachePolicy == .reloadIgnoringLocalCacheData)
        #expect(cache.verseCount == 0)
        #expect(!FileManager.default.fileExists(atPath: folder.path))
    }

    @Test("API.Bible search fixtures use fixed stage-31 IDs and paged requests without persistence", arguments: [BibleTranslation.niv, .nlt, .csb])
    func apiRequest(translation: BibleTranslation) async throws {
        let transport = MockTransport()
        let id = try #require(TranslationCatalog.apiIDs[translation])
        transport.route("/bibles/\(id)/search", body: String(decoding: try fixture("Search_API"), as: UTF8.self))
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let usage = APIUsage(defaults: defaults)
        let service = APIBibleService(key: "fixture-key", transport: transport, cache: ChapterCache(folder: folder), usage: usage)
        let result = try await service.search("shepherd", translation: translation, page: 3, scope: .new)
        #expect(result.total == 235 && result.nextPage == 4)
        #expect(result.hits.first?.id == "psalms.23.1")
        let request = try #require(transport.requests.first)
        let query = URLComponents(url: try #require(request.url), resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(query.first { $0.name == "query" }?.value == "shepherd")
        #expect(query.first { $0.name == "offset" }?.value == "40")
        #expect(query.first { $0.name == "range" }?.value == "MAT.1.1-REV.22.21")
        #expect(OnlineBibleSearch.apiQuery("light", page: 1, scope: .old).last?.value == "GEN.1.1-MAL.4.6")
        #expect(query.first { $0.name == "limit" }?.value == "20")
        #expect(request.value(forHTTPHeaderField: "api-key") == "fixture-key")
        #expect(usage.calls() == 1)
        #expect(!FileManager.default.fileExists(atPath: folder.path))
    }

    @Test("Online responses may page beyond 100 fetched results")
    func pageLimit() throws {
        let esv = try OnlineBibleSearch.esvPage(fixture("Search_ESV"), page: 5)
        let api = try JSONDecoder().decode(OnlineBibleSearch.APIResponse.self, from: fixture("Search_API")).page(5)
        #expect(esv.nextPage == 6 && api.nextPage == 6)
    }

    @Test("Testament fixtures scan beyond 100 fetched verses, stop at ten calls, and distinguish unfinished from empty")
    func onlineFilters() async throws {
        let scenarios = try JSONDecoder().decode([String: [String: FilterFixturePage]].self, from: fixture("Search_FilterPages"))
        for name in ["late", "limit", "limitEmpty", "cap", "empty"] {
            let transport = FilterFixtureTransport(pages: try #require(scenarios[name]))
            let service = ESVService(key: "fixture-key", transport: transport)
            let model = BibleSearchModel()
            model.submit("light", translation: .esv, service: service, scope: .new)
            try await wait(model)
            #expect(transport.requests.count == 1)
            #expect(!model.canShowNoResults)
            #expect(model.visibleHits.isEmpty)
            // Each loadMore represents another explicit reader scroll, never an automatic loop.
            while model.nextPage != nil {
                let count = transport.requests.count
                await Task.yield()
                #expect(transport.requests.count == count)
                model.loadMore(service: service)
                try await wait(model)
            }
            #expect(model.visibleHits.allSatisfy(BibleSearchScope.new.contains))
            switch name {
            case "late":
                #expect(transport.requests.count == 8 && model.hits.count == 18)
                #expect(model.countLabel == "18 verses in the New Testament · tap to open")
                #expect(!model.callLimitReached && !model.canShowNoResults)
            case "limit":
                #expect(transport.requests.count == 10 && model.hits.count == 1)
                #expect(model.callLimitReached && !model.canShowNoResults)
                model.loadMore(service: service)
                #expect(transport.requests.count == 10)
            case "limitEmpty":
                #expect(transport.requests.count == 10 && model.hits.isEmpty)
                #expect(model.callLimitReached && !model.canShowNoResults)
            case "cap":
                #expect(transport.requests.count == 10 && model.hits.count == 100)
                #expect(model.countLabel.contains("showing the first 100"))
                #expect(!model.callLimitReached)
            default:
                #expect(model.canShowNoResults && model.hits.isEmpty)
            }
            model.selectScope(.old, service: service)
            try await wait(model)
            #expect(model.calls == 1 && model.scope == .old)
            #expect(model.hits.count == 20 && !model.callLimitReached)
            model.submit("light", translation: .esv, service: service)
            try await wait(model)
            if model.total >= 100 {
                #expect(model.countLabel == "\(model.total) verses · showing the first 100")
            }
        }
    }

    @Test("Licensed results are deduplicated and capped at 100 and half of every short book")
    func caps() {
        let jude = (1...25).map { BibleSearchHit(bookID: "jude", chapter: 1, verse: $0, text: "Fixture") }
        #expect(BibleSearchLimits.append(jude, to: []).count == 12)
        for (id, count) in BibleSearchLimits.shortBookVerses {
            let verses = (1...count).map { BibleSearchHit(bookID: id, chapter: 1, verse: $0, text: "Fixture") }
            #expect(BibleSearchLimits.append(verses, to: []).count == count / 2)
        }
        let many = (1...120).map { BibleSearchHit(bookID: "psalms", chapter: $0, verse: 1, text: "Fixture") }
        let first = BibleSearchLimits.append(Array(many.prefix(60)), to: [])
        let second = BibleSearchLimits.append(many, to: first)
        #expect(second.count == 100)
        #expect(Set(second.map(\.id)).count == 100)
    }

    @Test("Book-limit table covers every bundled book below 200 verses")
    func shortBooks() throws {
        for resource in try LocalBibleService.shared.searchResources(translation: .asv) {
            let book = try JSONDecoder().decode(LocalBook.self, from: Data(contentsOf: resource.url))
            let count = book.chapters.values.reduce(0) { $0 + $1.derivedVerses.count }
            if count < 200 { #expect(BibleSearchLimits.shortBookVerses[resource.bookID] == count) }
        }
    }

    @Test("Errors and limits fall back to the same ASV query", arguments: [401, 403, 429, 500])
    func fallback(status: Int) async throws {
        let transport = MockTransport()
        transport.route("/passage/search/", status: status, body: "{}")
        let service = ESVService(key: "fixture-key", transport: transport)
        let model = BibleSearchModel()
        model.submit("shepherd", translation: .esv, service: service)
        try await wait(model)
        #expect(model.translation == .asv && model.requestedTranslation == .esv)
        #expect(model.showsFallback && !model.hits.isEmpty)
        let local = try await LocalBibleService.shared.search("shepherd", translation: .asv)
        #expect(model.hits == local.hits)
        model.keepASV()
        #expect(!model.showsFallback && model.translation == .asv)
    }

    @Test("Offline API.Bible also falls back without saving results")
    func offlineAPI() async throws {
        let transport = MockTransport()
        transport.offline = true
        let model = BibleSearchModel()
        model.submit("light", translation: .niv, service: APIBibleService(key: "fixture-key", transport: transport))
        try await wait(model)
        #expect(model.translation == .asv && model.showsFallback && model.total == 230)
    }

    @Test("Filters use the catalog testament and clearing search produces a no-results state")
    func filters() async throws {
        let model = BibleSearchModel()
        model.submit("light", translation: .asv, service: LocalBibleService.shared)
        try await wait(model)
        let all = model.hits
        model.selectScope(.old, service: LocalBibleService.shared)
        let old = model.visibleHits
        #expect(!old.isEmpty && old.allSatisfy { BibleSearchScope.old.contains($0) })
        model.selectScope(.new, service: LocalBibleService.shared)
        #expect(!model.visibleHits.isEmpty && model.visibleHits.allSatisfy { BibleSearchScope.new.contains($0) })
        #expect(old.count + model.visibleHits.count == all.count)
        model.selectScope(.all, service: LocalBibleService.shared)
        #expect(model.visibleHits == all)
        model.submit("shepherdd", translation: .asv, service: LocalBibleService.shared)
        try await wait(model)
        #expect(model.hasSubmitted && model.visibleHits.isEmpty && model.total == 0)
        #expect(BibleSearchSuggestions.words(for: "shepherdd").first == "shepherd")
        #expect(BibleSearchSuggestions.words(for: "light").isEmpty)
    }

    @Test("A replaced query cannot publish a late answer and pages require an explicit scroll request")
    func replacedQuery() async throws {
        let service = ControlledSearch()
        let model = BibleSearchModel()
        model.submit("old", translation: .esv, service: service)
        while service.pending["old"] == nil { await Task.yield() }
        model.cancel()
        model.submit("new", translation: .esv, service: service)
        while service.pending["new"] == nil { await Task.yield() }
        service.complete("new", hit: BibleSearchHit(bookID: "john", chapter: 3, verse: 16, text: "Fixture new"))
        try await wait(model)
        #expect(service.requests == ["old", "new"])
        #expect(model.hits.first?.text == "Fixture new")
        service.complete("old", hit: BibleSearchHit(bookID: "genesis", chapter: 1, verse: 3, text: "Fixture old"))
        await Task.yield()
        #expect(model.query == "new" && model.hits.first?.text == "Fixture new")
        #expect(service.requests.count == 2)
        model.loadMore(service: service)
        while service.pending["new"] == nil { await Task.yield() }
        #expect(service.requests.count == 3)
        model.cancel()
        service.complete("new", hit: BibleSearchHit(bookID: "john", chapter: 3, verse: 17, text: "Fixture page two"))
    }

    @Test("A field change delivered after Return keeps the new submission and clears old cards")
    func submittedFieldChange() async throws {
        let service = ControlledSearch()
        let model = BibleSearchModel()
        model.submit("light", translation: .esv, service: service)
        while service.pending["light"] == nil { await Task.yield() }
        service.complete("light", hit: BibleSearchHit(bookID: "john", chapter: 8, verse: 12, text: "Fixture light"))
        try await wait(model)
        #expect(!model.visibleHits.isEmpty)
        model.submit("shepherdd", translation: .esv, service: service)
        #expect(model.visibleHits.isEmpty && model.hits.isEmpty && model.isLoading)
        model.fieldChanged(" shepherdd ")
        #expect(model.isLoading)
        while service.pending["shepherdd"] == nil { await Task.yield() }
        service.pending.removeValue(forKey: "shepherdd")?.resume(returning: BibleSearchPage(hits: [], total: 0, nextPage: nil))
        try await wait(model)
        #expect(model.canShowNoResults && model.visibleHits.isEmpty)
        model.submit("new query", translation: .esv, service: service)
        model.fieldChanged("another query")
        #expect(!model.isLoading && model.nextPage == nil)
        await Task.yield()
        if let pending = service.pending.removeValue(forKey: "new query") {
            pending.resume(returning: BibleSearchPage(hits: [], total: 0, nextPage: nil))
        }
    }

    @Test("FirstTips has an independent flag and never coexists with the journey guide")
    func tips() {
        #expect(ReaderFirstTips.seenKey != "highlights.tipSeen")
        #expect(!ReaderFirstTips.showsJourney(tipsSeen: false, isJourneyPsalm: true, guideVisible: true))
        #expect(ReaderFirstTips.showsJourney(tipsSeen: true, isJourneyPsalm: true, guideVisible: true))
        #expect(!ReaderFirstTips.showsJourney(tipsSeen: true, isJourneyPsalm: false, guideVisible: true))
    }

    @Test("Search matches use the existing rounded Wheat marker and dark ink in every theme", arguments: ReaderTheme.allCases)
    func marker(theme: ReaderTheme) {
        let text = SearchResultText.attributed("Light, light, delight.", query: "light", theme: theme)
        #expect(text.attribute(PassageText.strokeKey, at: 0, effectiveRange: nil) != nil)
        #expect(text.attribute(PassageText.strokeKey, at: 7, effectiveRange: nil) != nil)
        #expect(text.attribute(PassageText.strokeKey, at: 15, effectiveRange: nil) == nil)
        #expect(text.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor == UIColor(Color(hex: HighlightPalette.ink)))
    }
}

@MainActor
private final class ControlledSearch: BibleSearching {
    var requests: [String] = []
    var pending: [String: CheckedContinuation<BibleSearchPage, Error>] = [:]
    func search(_ query: String, translation: BibleTranslation, page: Int, scope: BibleSearchScope = .all) async throws -> BibleSearchPage {
        requests.append(query)
        return try await withCheckedThrowingContinuation { pending[query] = $0 }
    }
    func complete(_ query: String, hit: BibleSearchHit) {
        pending.removeValue(forKey: query)?.resume(returning: BibleSearchPage(hits: [hit], total: 100, nextPage: 2))
    }
}

private struct FilterFixturePage: Codable {
    struct Hit: Codable { let reference: String; let content: String }
    let results: [Hit]
    let total_results: Int
    let total_pages: Int
}

@MainActor
private final class FilterFixtureTransport: HTTPTransport {
    let pages: [String: FilterFixturePage]
    private(set) var requests: [URLRequest] = []
    init(pages: [String: FilterFixturePage]) { self.pages = pages }
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        requests.append(request)
        let url = try #require(request.url)
        let number = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "page" }?.value ?? "1"
        let page = try #require(pages[number])
        return (try JSONEncoder().encode(page), try #require(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)))
    }
}
