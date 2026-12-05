import Foundation
import OSLog

struct ScripturePassage: Sendable {
    let reference: String
    let translationCode: String
    let text: String
    let copyrightNotice: String
}

nonisolated struct ScriptureVerse: Identifiable, Sendable {
    var id: Int { number }
    let number: Int
    let text: String
}

extension ScriptureVerse: nonisolated Equatable {
    nonisolated static func == (lhs: ScriptureVerse, rhs: ScriptureVerse) -> Bool {
        lhs.number == rhs.number && lhs.text == rhs.text
    }
}

struct ScriptureVersePassage: Sendable {
    let reference: String
    let translationCode: String
    let verses: [ScriptureVerse]
    let copyrightNotice: String
}

struct ScriptureSearchResult: Identifiable, Hashable, Sendable {
    let id: String
    let reference: String
    let text: String
    let translationCode: String
}

struct ScriptureSearchResponse: Sendable {
    let query: String
    let translationCode: String
    let results: [ScriptureSearchResult]
    let copyrightNotice: String
}

protocol ScriptureService: Sendable {
    func fetchPassage(canonicalRef: String, translation: String) async throws -> ScripturePassage
    func fetchVersePassage(canonicalRef: String, translation: String) async throws -> ScriptureVersePassage
    func search(query: String, translation: String) async throws -> ScriptureSearchResponse
}

enum ScriptureTranslation: String, CaseIterable, Sendable {
    case esv = "ESV"
    case niv = "NIV"
    case nlt = "NLT"
    case csb = "CSB"
    case bsb = "BSB"
    case kjv = "KJV"

    var displayName: String {
        switch self {
        case .esv: "English Standard Version"
        case .niv: "New International Version"
        case .nlt: "New Living Translation"
        case .csb: "Christian Standard Bible"
        case .bsb: "Berean Standard Bible"
        case .kjv: "King James Version"
        }
    }

    /// True for translations served from the bundled PrayerfullyBible.sqlite (offline).
    var isBundled: Bool {
        switch self {
        case .bsb, .kjv: true
        default: false
        }
    }

    var storesFullSavedVerseText: Bool {
        switch self {
        case .bsb, .kjv: true
        case .esv, .niv, .nlt, .csb: false
        }
    }

    var requiresReferenceOnlySavedText: Bool {
        !storesFullSavedVerseText
    }

    nonisolated init(code: String) throws {
        let normalizedCode = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let translation = Self(rawValue: normalizedCode) else {
            throw ScriptureServiceError.unsupportedTranslation(code)
        }
        self = translation
    }
}

enum ScriptureCopyrightText {
    nonisolated static let esv = """
    Scripture quotations are from the ESV® Bible (The Holy Bible, English Standard Version®), © 2001 by Crossway, a publishing ministry of Good News Publishers. Used by permission. All rights reserved. The ESV text may not be quoted in any publication made available to the public by a Creative Commons license. The ESV may not be translated into any other language.

    Users may not copy or download more than 500 verses of the ESV Bible or more than one half of any book of the ESV Bible.
    """

    nonisolated static let bsb = "The Holy Bible, Berean Standard Bible, BSB. Dedicated to the public domain. BereanBible.com"
    nonisolated static let kjv = "King James Version — Public Domain"

    nonisolated static let publisherURLs: [ScriptureTranslation: String] = [
        .esv: "https://www.crossway.org",
        .niv: "https://www.biblica.com",
        .nlt: "https://www.tyndale.com",
        .csb: "https://csbible.com",
        .bsb: "https://bereanbible.com"
    ]
}

actor ScriptureCopyrightRegistry {
    static let shared = ScriptureCopyrightRegistry()

    private var apiBibleNotices: [ScriptureTranslation: String] = [:]

    func record(notice: String, translation: ScriptureTranslation) {
        guard translation == .niv || translation == .nlt || translation == .csb,
              let notice = notice.trimmedNilIfEmpty else {
            return
        }
        apiBibleNotices[translation] = notice
    }

    func notice(for translation: ScriptureTranslation) -> String? {
        switch translation {
        case .esv:
            ScriptureCopyrightText.esv
        case .bsb:
            ScriptureCopyrightText.bsb
        case .kjv:
            ScriptureCopyrightText.kjv
        case .niv, .nlt, .csb:
            apiBibleNotices[translation]
        }
    }

    func apiBibleNoticesSnapshot() -> [ScriptureTranslation: String] {
        apiBibleNotices
    }

    func clearFetchedAPIBibleNotices() {
        apiBibleNotices.removeAll()
    }
}

enum ScriptureServiceError: Error, LocalizedError, Equatable, Sendable {
    case emptyReference
    case unsupportedTranslation(String)
    case invalidReference(String)
    case referenceTooLong(maxVerses: Int)
    case networkUnavailable
    case authenticationFailed
    case forbidden
    case rateLimited
    case notFound
    case invalidResponse
    case providerMessage(String)

    var errorDescription: String? {
        switch self {
        case .emptyReference:
            "Enter a Scripture reference."
        case .unsupportedTranslation(let code):
            "\(code) is not a supported translation. Choose ESV, NIV, NLT, CSB, BSB, or KJV."
        case .invalidReference(let reference):
            "\(reference) could not be recognized as a Scripture reference."
        case .referenceTooLong(let maxVerses):
            "This passage is too long. Choose \(maxVerses) verses or fewer."
        case .networkUnavailable:
            "The network is unavailable. Check your connection and try again."
        case .authenticationFailed:
            "The Scripture API key was rejected."
        case .forbidden:
            "This Scripture translation is not authorized for this API key."
        case .rateLimited:
            "The Scripture provider is rate limited right now. Try again shortly."
        case .notFound:
            "That Scripture reference was not found."
        case .invalidResponse:
            "The Scripture provider returned an unreadable response."
        case .providerMessage(let message):
            message
        }
    }
}

actor ScriptureProviderRouter: ScriptureService {
    static let shared = ScriptureProviderRouter()

    private let esvProvider: any ScriptureService
    private let apiBibleProvider: any ScriptureService
    private let bundledProvider: any ScriptureService
    private var sessionCache: [String: ScripturePassage] = [:]
    private var verseSessionCache: [String: ScriptureVersePassage] = [:]
    private var verseTextSessionCache: [String: String] = [:]

    init(
        esvProvider: any ScriptureService = ESVScriptureProvider(),
        apiBibleProvider: any ScriptureService = APIBibleScriptureProvider(),
        bundledProvider: any ScriptureService = BundledScriptureProvider()
    ) {
        self.esvProvider = esvProvider
        self.apiBibleProvider = apiBibleProvider
        self.bundledProvider = bundledProvider
    }

    func fetchPassage(canonicalRef: String, translation: String) async throws -> ScripturePassage {
        let translation = try ScriptureTranslation(code: translation)
        let reference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        let cacheKey = Self.makeCacheKey(reference: reference, translationCode: translation.rawValue)
        if let cached = sessionCache[cacheKey] {
            return cached
        }

        let passage: ScripturePassage
        switch translation {
        case .esv:
            passage = try await esvProvider.fetchPassage(canonicalRef: reference, translation: translation.rawValue)
        case .niv, .nlt, .csb:
            passage = try await apiBibleProvider.fetchPassage(canonicalRef: reference, translation: translation.rawValue)
        case .bsb, .kjv:
            passage = try await bundledProvider.fetchPassage(canonicalRef: reference, translation: translation.rawValue)
        }
        sessionCache[cacheKey] = passage
        cacheVerseText(passage.text, reference: passage.reference, translationCode: passage.translationCode)
        return passage
    }

    func fetchVersePassage(canonicalRef: String, translation: String) async throws -> ScriptureVersePassage {
        let translation = try ScriptureTranslation(code: translation)
        let reference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        let cacheKey = Self.makeCacheKey(reference: reference, translationCode: translation.rawValue)
        if let cached = verseSessionCache[cacheKey] {
            return cached
        }
        if let cachedText = verseTextSessionCache[cacheKey] {
            let copyrightNotice = await ScriptureCopyrightRegistry.shared.notice(for: translation) ?? ""
            return ScriptureVersePassage(
                reference: reference,
                translationCode: translation.rawValue,
                verses: [ScriptureVerse(number: 1, text: cachedText)],
                copyrightNotice: copyrightNotice
            )
        }

        let passage: ScriptureVersePassage
        switch translation {
        case .esv:
            passage = try await esvProvider.fetchVersePassage(canonicalRef: reference, translation: translation.rawValue)
        case .niv, .nlt, .csb:
            passage = try await apiBibleProvider.fetchVersePassage(canonicalRef: reference, translation: translation.rawValue)
        case .bsb, .kjv:
            passage = try await bundledProvider.fetchVersePassage(canonicalRef: reference, translation: translation.rawValue)
        }
        verseSessionCache[cacheKey] = passage
        cacheVerseText(passage.verses.map(\.text).joined(separator: " "), reference: passage.reference, translationCode: passage.translationCode)
        return passage
    }

    func search(query: String, translation: String) async throws -> ScriptureSearchResponse {
        let translation = try ScriptureTranslation(code: translation)
        let query = try ScriptureReferenceNormalizer.displayReference(from: query)
        let response: ScriptureSearchResponse
        switch translation {
        case .esv:
            response = try await esvProvider.search(query: query, translation: translation.rawValue)
        case .niv, .nlt, .csb:
            response = try await apiBibleProvider.search(query: query, translation: translation.rawValue)
        case .bsb, .kjv:
            response = try await bundledProvider.search(query: query, translation: translation.rawValue)
        }
        for result in response.results {
            cacheVerseText(result.text, reference: result.reference, translationCode: result.translationCode)
        }
        if let copyrightNotice = response.copyrightNotice.trimmedNilIfEmpty {
            await ScriptureCopyrightRegistry.shared.record(notice: copyrightNotice, translation: translation)
        }
        return response
    }

    func cachedVerseText(canonicalRef: String, translation: String) async throws -> String? {
        let translation = try ScriptureTranslation(code: translation)
        let reference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        let cacheKey = Self.makeCacheKey(reference: reference, translationCode: translation.rawValue)
        return verseTextSessionCache[cacheKey]
    }

    func clearSessionCaches() async {
        sessionCache.removeAll()
        verseSessionCache.removeAll()
        verseTextSessionCache.removeAll()
        await ScriptureDocumentCache.shared.clear()
    }

    private func cacheVerseText(_ text: String, reference: String, translationCode: String) {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }
        verseTextSessionCache[Self.makeCacheKey(reference: reference, translationCode: translationCode)] = trimmedText
    }

    nonisolated private static func makeCacheKey(reference: String, translationCode: String) -> String {
        reference.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            + "|"
            + translationCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    func clearSessionCache() {
        sessionCache.removeAll()
        verseSessionCache.removeAll()
        verseTextSessionCache.removeAll()
    }
}


struct ESVScriptureProvider: ScriptureService {
    nonisolated private static let copyrightNotice = ScriptureCopyrightText.esv

    // Crossway ESV API limits: 500 verses/request, 5,000 requests/day,
    // 1,000 requests/hour, 60 requests/minute.
    nonisolated private static let crosswayMaxVersesPerLookup = 500

    private let session: URLSession
    private let apiKey: String
    private let endpoint = URL(string: "https://api.esv.org/v3/passage/text/")!
    private let searchEndpoint = URL(string: "https://api.esv.org/v3/passage/search/")!

    nonisolated init(session: URLSession = .shared, apiKey: String = APISecrets.crosswayESVAPIKey) {
        self.session = session
        self.apiKey = apiKey
    }

    nonisolated func fetchPassage(canonicalRef: String, translation: String) async throws -> ScripturePassage {
        let reference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        try ScriptureReferenceNormalizer.validateLookupSize(reference, maxVerses: Self.crosswayMaxVersesPerLookup)

        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "q", value: reference),
            URLQueryItem(name: "include-passage-references", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "false"),
            URLQueryItem(name: "include-first-verse-numbers", value: "false"),
            URLQueryItem(name: "include-footnotes", value: "false"),
            URLQueryItem(name: "include-headings", value: "false"),
            URLQueryItem(name: "include-short-copyright", value: "true"),
            URLQueryItem(name: "indent-paragraphs", value: "0"),
            URLQueryItem(name: "indent-poetry", value: "false")
        ]
        guard let url = components?.url else { throw ScriptureServiceError.invalidReference(reference) }

        var request = URLRequest(url: url)
        request.setValue("Token \(apiKey)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await perform(request)
        try validate(response: response)

        let decoded: ESVPassageResponse
        do {
            decoded = try JSONDecoder().decode(ESVPassageResponse.self, from: data)
        } catch {
            throw ScriptureServiceError.invalidResponse
        }

        guard let rawText = decoded.passages.first?.trimmedNilIfEmpty else {
            throw ScriptureServiceError.notFound
        }

        let split = splitCopyrightLine(from: rawText, canonical: decoded.canonical)
        guard let text = split.text.trimmedNilIfEmpty else {
            throw ScriptureServiceError.notFound
        }

        return ScripturePassage(
            reference: decoded.canonical.trimmedNilIfEmpty ?? reference,
            translationCode: ScriptureTranslation.esv.rawValue,
            text: text,
            copyrightNotice: Self.copyrightNotice
        )
    }

    nonisolated func fetchVersePassage(canonicalRef: String, translation: String) async throws -> ScriptureVersePassage {
        let reference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        try ScriptureReferenceNormalizer.validateLookupSize(reference, maxVerses: Self.crosswayMaxVersesPerLookup)

        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "q", value: reference),
            URLQueryItem(name: "include-passage-references", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "true"),
            URLQueryItem(name: "include-first-verse-numbers", value: "true"),
            URLQueryItem(name: "include-footnotes", value: "false"),
            URLQueryItem(name: "include-headings", value: "false"),
            URLQueryItem(name: "include-short-copyright", value: "true"),
            URLQueryItem(name: "indent-paragraphs", value: "0"),
            URLQueryItem(name: "indent-poetry", value: "false")
        ]
        guard let url = components?.url else { throw ScriptureServiceError.invalidReference(reference) }

        var request = URLRequest(url: url)
        request.setValue("Token \(apiKey)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await perform(request)
        try validate(response: response)

        let decoded: ESVPassageResponse
        do {
            decoded = try JSONDecoder().decode(ESVPassageResponse.self, from: data)
        } catch {
            throw ScriptureServiceError.invalidResponse
        }

        guard let rawText = decoded.passages.first?.trimmedNilIfEmpty else {
            throw ScriptureServiceError.notFound
        }
        let split = splitCopyrightLine(from: rawText, canonical: decoded.canonical)
        let verses = ScriptureVerseTextParser.parse(split.text)
        guard !verses.isEmpty else { throw ScriptureServiceError.invalidResponse }

        return ScriptureVersePassage(
            reference: decoded.canonical.trimmedNilIfEmpty ?? reference,
            translationCode: ScriptureTranslation.esv.rawValue,
            verses: verses,
            copyrightNotice: Self.copyrightNotice
        )
    }

    nonisolated func search(query: String, translation: String) async throws -> ScriptureSearchResponse {
        let translation = try ScriptureTranslation(code: translation)
        guard translation == .esv else {
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }
        let query = try ScriptureReferenceNormalizer.displayReference(from: query)

        var components = URLComponents(url: searchEndpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "q", value: query)]
        guard let url = components?.url else { throw ScriptureServiceError.invalidReference(query) }

        var request = URLRequest(url: url)
        request.setValue("Token \(apiKey)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await perform(request)
        try validate(response: response)

        let decoded: ESVSearchResponse
        do {
            decoded = try JSONDecoder().decode(ESVSearchResponse.self, from: data)
        } catch {
            throw ScriptureServiceError.invalidResponse
        }

        let results = decoded.results.compactMap { result -> ScriptureSearchResult? in
            guard let reference = result.reference.trimmedNilIfEmpty,
                  let content = result.content.trimmedNilIfEmpty else {
                return nil
            }
            return ScriptureSearchResult(
                id: "ESV-\(reference)",
                reference: reference,
                text: content,
                translationCode: ScriptureTranslation.esv.rawValue
            )
        }
        guard !results.isEmpty else { throw ScriptureServiceError.notFound }

        return ScriptureSearchResponse(
            query: decoded.query?.trimmedNilIfEmpty ?? query,
            translationCode: ScriptureTranslation.esv.rawValue,
            results: results,
            copyrightNotice: Self.copyrightNotice
        )
    }

    nonisolated private func perform(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch {
            throw error
        }
    }

    nonisolated private func validate(response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ScriptureServiceError.invalidResponse
        }
        switch httpResponse.statusCode {
        case 200:
            return
        case 400:
            throw ScriptureServiceError.invalidReference("Reference not found")
        case 401:
            throw ScriptureServiceError.authenticationFailed
        case 403:
            throw ScriptureServiceError.forbidden
        case 404:
            throw ScriptureServiceError.notFound
        case 429:
            throw ScriptureServiceError.rateLimited
        default:
            throw ScriptureServiceError.providerMessage("The Scripture provider returned HTTP \(httpResponse.statusCode).")
        }
    }

    nonisolated private func splitCopyrightLine(from text: String, canonical: String) -> (text: String, copyright: String?) {
        var lines = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if lines.first == canonical {
            lines.removeFirst()
        }

        var body = lines.joined(separator: "\n")
        if body.hasSuffix(" (ESV)") {
            body.removeLast(" (ESV)".count)
            return (body.trimmingCharacters(in: .whitespacesAndNewlines), "(ESV)")
        }

        return (body.trimmingCharacters(in: .whitespacesAndNewlines), nil)
    }
}

struct APIBibleScriptureProvider: ScriptureService {
    nonisolated private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Prayerfully", category: "APIBibleScriptureProvider")

    private let session: URLSession
    private let apiKey: String
    private let nivBibleID: String
    private let nltBibleID: String
    private let csbBibleID: String
    private let baseURL = URL(string: "https://rest.api.bible/v1/")!
    private let maxVersesPerLookup = 500

    nonisolated init(
        session: URLSession = .shared,
        apiKey: String = APISecrets.apiBibleAPIKey,
        nivBibleID: String = APISecrets.nivBibleID,
        nltBibleID: String = APISecrets.nltBibleID,
        csbBibleID: String = APISecrets.csbBibleID
    ) {
        self.session = session
        self.apiKey = apiKey
        self.nivBibleID = nivBibleID
        self.nltBibleID = nltBibleID
        self.csbBibleID = csbBibleID
    }

    nonisolated func fetchPassage(canonicalRef: String, translation: String) async throws -> ScripturePassage {
        let translation = try ScriptureTranslation(code: translation)
        guard translation == .niv || translation == .nlt || translation == .csb else {
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }

        let displayReference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        try ScriptureReferenceNormalizer.validateLookupSize(displayReference, maxVerses: maxVersesPerLookup)
        let passageID = try ScriptureReferenceNormalizer.apiBiblePassageID(from: canonicalRef)
        let bibleID = switch translation {
        case .niv:
            nivBibleID
        case .nlt:
            nltBibleID
        case .csb:
            csbBibleID
        case .bsb, .kjv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        case .esv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }

        let url = baseURL
            .appending(path: "bibles")
            .appending(path: bibleID)
            .appending(path: "passages")
            .appending(path: passageID)
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "content-type", value: "text"),
            URLQueryItem(name: "include-notes", value: "false"),
            URLQueryItem(name: "include-titles", value: "false"),
            URLQueryItem(name: "include-chapter-numbers", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "false"),
            URLQueryItem(name: "include-verse-spans", value: "false")
        ]
        guard let requestURL = components?.url else { throw ScriptureServiceError.invalidReference(displayReference) }

        var request = URLRequest(url: requestURL)
        request.setValue(apiKey, forHTTPHeaderField: "api-key")

        let (data, response) = try await perform(request)
        try validate(response: response)

        let decoded: APIBiblePassageResponse
        do {
            decoded = try JSONDecoder().decode(APIBiblePassageResponse.self, from: data)
        } catch {
            throw ScriptureServiceError.invalidResponse
        }

        guard let content = decoded.data.content.trimmedNilIfEmpty else {
            throw ScriptureServiceError.notFound
        }

        let copyrightNotice = copyrightNotice(from: decoded.data.copyright)
        await ScriptureCopyrightRegistry.shared.record(notice: copyrightNotice, translation: translation)

        return ScripturePassage(
            reference: decoded.data.reference.trimmedNilIfEmpty ?? displayReference,
            translationCode: translation.rawValue,
            text: content,
            copyrightNotice: copyrightNotice
        )
    }

    nonisolated func fetchVersePassage(canonicalRef: String, translation: String) async throws -> ScriptureVersePassage {
        let translation = try ScriptureTranslation(code: translation)
        guard translation == .niv || translation == .nlt || translation == .csb else {
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }

        let displayReference = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        try ScriptureReferenceNormalizer.validateLookupSize(displayReference, maxVerses: maxVersesPerLookup)
        let passageID = try ScriptureReferenceNormalizer.apiBiblePassageID(from: canonicalRef)
        let bibleID = switch translation {
        case .niv:
            nivBibleID
        case .nlt:
            nltBibleID
        case .csb:
            csbBibleID
        case .bsb, .kjv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        case .esv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }

        let url = baseURL
            .appending(path: "bibles")
            .appending(path: bibleID)
            .appending(path: "passages")
            .appending(path: passageID)
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "content-type", value: "text"),
            URLQueryItem(name: "include-notes", value: "false"),
            URLQueryItem(name: "include-titles", value: "false"),
            URLQueryItem(name: "include-chapter-numbers", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "true"),
            URLQueryItem(name: "include-verse-spans", value: "false")
        ]
        guard let requestURL = components?.url else { throw ScriptureServiceError.invalidReference(displayReference) }

        var request = URLRequest(url: requestURL)
        request.setValue(apiKey, forHTTPHeaderField: "api-key")

        let (data, response) = try await perform(request)
        try validate(response: response)

        let decoded: APIBiblePassageResponse
        do {
            decoded = try JSONDecoder().decode(APIBiblePassageResponse.self, from: data)
        } catch {
            throw ScriptureServiceError.invalidResponse
        }

        guard let content = decoded.data.content.trimmedNilIfEmpty else {
            throw ScriptureServiceError.notFound
        }
        let verses = ScriptureVerseTextParser.parse(content)
        guard !verses.isEmpty else { throw ScriptureServiceError.invalidResponse }

        let copyrightNotice = copyrightNotice(from: decoded.data.copyright)
        await ScriptureCopyrightRegistry.shared.record(notice: copyrightNotice, translation: translation)

        return ScriptureVersePassage(
            reference: decoded.data.reference.trimmedNilIfEmpty ?? displayReference,
            translationCode: translation.rawValue,
            verses: verses,
            copyrightNotice: copyrightNotice
        )
    }

    nonisolated func search(query: String, translation: String) async throws -> ScriptureSearchResponse {
        let translation = try ScriptureTranslation(code: translation)
        guard translation == .niv || translation == .nlt || translation == .csb else {
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }
        let query = try ScriptureReferenceNormalizer.displayReference(from: query)
        let bibleID = switch translation {
        case .niv:
            nivBibleID
        case .nlt:
            nltBibleID
        case .csb:
            csbBibleID
        case .bsb, .kjv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        case .esv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }

        let url = baseURL
            .appending(path: "bibles")
            .appending(path: bibleID)
            .appending(path: "search")
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "limit", value: "20"),
            URLQueryItem(name: "offset", value: "0")
        ]
        guard let requestURL = components?.url else { throw ScriptureServiceError.invalidReference(query) }

        var request = URLRequest(url: requestURL)
        request.setValue(apiKey, forHTTPHeaderField: "api-key")

        let (data, response) = try await perform(request)
        try validate(response: response)

        let decoded: APIBibleSearchResponse
        do {
            decoded = try JSONDecoder().decode(APIBibleSearchResponse.self, from: data)
        } catch {
            throw ScriptureServiceError.invalidResponse
        }

        let results = decoded.data.verses.compactMap { verse -> ScriptureSearchResult? in
            guard let reference = verse.reference.trimmedNilIfEmpty,
                  let text = verse.text.trimmedNilIfEmpty else {
                return nil
            }
            return ScriptureSearchResult(
                id: verse.id.trimmedNilIfEmpty ?? "\(translation.rawValue)-\(reference)",
                reference: reference,
                text: text,
                translationCode: translation.rawValue
            )
        }
        guard !results.isEmpty else { throw ScriptureServiceError.notFound }

        let copyrightNotice = await ScriptureCopyrightRegistry.shared.notice(for: translation) ?? ""
        return ScriptureSearchResponse(
            query: decoded.data.query.trimmedNilIfEmpty ?? query,
            translationCode: translation.rawValue,
            results: results,
            copyrightNotice: copyrightNotice
        )
    }

    nonisolated private func copyrightNotice(from apiResponse: String?) -> String {
        guard let notice = apiResponse?.trimmedNilIfEmpty else {
            Self.logger.warning("API.Bible returned an empty copyright field.")
            return ""
        }
        return notice
    }

    nonisolated private func perform(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch {
            throw error
        }
    }

    nonisolated private func validate(response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ScriptureServiceError.invalidResponse
        }
        switch httpResponse.statusCode {
        case 200:
            return
        case 400:
            throw ScriptureServiceError.invalidReference("Reference not found")
        case 401:
            throw ScriptureServiceError.authenticationFailed
        case 403:
            throw ScriptureServiceError.forbidden
        case 404:
            throw ScriptureServiceError.notFound
        case 429:
            throw ScriptureServiceError.rateLimited
        default:
            throw ScriptureServiceError.providerMessage("The Scripture provider returned HTTP \(httpResponse.statusCode).")
        }
    }
}

private nonisolated struct ESVPassageResponse: Decodable {
    let query: String
    let canonical: String
    let passages: [String]
}

private nonisolated struct ESVSearchResponse: Decodable {
    let query: String?
    let results: [ESVSearchResult]
}

private nonisolated struct ESVSearchResult: Decodable {
    let reference: String
    let content: String
}

private nonisolated struct APIBiblePassageResponse: Decodable {
    let data: APIBiblePassageData
}

private nonisolated struct APIBiblePassageData: Decodable {
    let id: String
    let bibleId: String
    let orgId: String?
    let reference: String
    let content: String
    let copyright: String?
}

private nonisolated struct APIBibleSearchResponse: Decodable {
    let data: APIBibleSearchData
}

private nonisolated struct APIBibleSearchData: Decodable {
    let query: String
    let verses: [APIBibleSearchVerse]
}

private nonisolated struct APIBibleSearchVerse: Decodable {
    let id: String
    let reference: String
    let text: String
}

enum ScriptureReferenceNormalizer {
    nonisolated private static let bookIDs: [String: String] = [
        "genesis": "GEN", "gen": "GEN", "ge": "GEN",
        "exodus": "EXO", "exod": "EXO", "exo": "EXO", "ex": "EXO",
        "leviticus": "LEV", "lev": "LEV", "le": "LEV",
        "numbers": "NUM", "num": "NUM", "nu": "NUM",
        "deuteronomy": "DEU", "deut": "DEU", "deu": "DEU", "dt": "DEU",
        "joshua": "JOS", "josh": "JOS", "jos": "JOS",
        "judges": "JDG", "judg": "JDG", "jdg": "JDG",
        "ruth": "RUT", "rut": "RUT", "ru": "RUT",
        "1 samuel": "1SA", "1samuel": "1SA", "1 sam": "1SA", "1sam": "1SA", "i samuel": "1SA", "first samuel": "1SA",
        "2 samuel": "2SA", "2samuel": "2SA", "2 sam": "2SA", "2sam": "2SA", "ii samuel": "2SA", "second samuel": "2SA",
        "1 kings": "1KI", "1kings": "1KI", "1 kgs": "1KI", "1kgs": "1KI", "i kings": "1KI", "first kings": "1KI",
        "2 kings": "2KI", "2kings": "2KI", "2 kgs": "2KI", "2kgs": "2KI", "ii kings": "2KI", "second kings": "2KI",
        "1 chronicles": "1CH", "1chronicles": "1CH", "1 chron": "1CH", "1chron": "1CH", "1 chr": "1CH", "1chr": "1CH", "first chronicles": "1CH",
        "2 chronicles": "2CH", "2chronicles": "2CH", "2 chron": "2CH", "2chron": "2CH", "2 chr": "2CH", "2chr": "2CH", "second chronicles": "2CH",
        "ezra": "EZR", "ezr": "EZR",
        "nehemiah": "NEH", "neh": "NEH",
        "esther": "EST", "esth": "EST", "est": "EST",
        "job": "JOB",
        "psalms": "PSA", "psalm": "PSA", "ps": "PSA", "psa": "PSA", "psalm of david": "PSA",
        "proverbs": "PRO", "prov": "PRO", "pro": "PRO", "pr": "PRO",
        "ecclesiastes": "ECC", "eccl": "ECC", "ecc": "ECC",
        "song of solomon": "SNG", "song solomon": "SNG", "song of songs": "SNG", "songs": "SNG", "sos": "SNG", "song": "SNG",
        "isaiah": "ISA", "isa": "ISA",
        "jeremiah": "JER", "jer": "JER",
        "lamentations": "LAM", "lam": "LAM",
        "ezekiel": "EZK", "ezek": "EZK", "ezk": "EZK",
        "daniel": "DAN", "dan": "DAN",
        "hosea": "HOS", "hos": "HOS",
        "joel": "JOL", "joe": "JOL", "jol": "JOL",
        "amos": "AMO", "amo": "AMO",
        "obadiah": "OBA", "obad": "OBA", "oba": "OBA",
        "jonah": "JON", "jon": "JON",
        "micah": "MIC", "mic": "MIC",
        "nahum": "NAM", "nah": "NAM", "nam": "NAM",
        "habakkuk": "HAB", "hab": "HAB",
        "zephaniah": "ZEP", "zeph": "ZEP", "zep": "ZEP",
        "haggai": "HAG", "hag": "HAG",
        "zechariah": "ZEC", "zech": "ZEC", "zec": "ZEC",
        "malachi": "MAL", "mal": "MAL",
        "matthew": "MAT", "matt": "MAT", "mat": "MAT", "mt": "MAT",
        "mark": "MRK", "mrk": "MRK", "mk": "MRK",
        "luke": "LUK", "luk": "LUK", "lk": "LUK",
        "john": "JHN", "jhn": "JHN", "jn": "JHN",
        "acts": "ACT", "act": "ACT", "ac": "ACT",
        "romans": "ROM", "rom": "ROM", "ro": "ROM",
        "1 corinthians": "1CO", "1corinthians": "1CO", "1 cor": "1CO", "1cor": "1CO", "i corinthians": "1CO", "first corinthians": "1CO",
        "2 corinthians": "2CO", "2corinthians": "2CO", "2 cor": "2CO", "2cor": "2CO", "ii corinthians": "2CO", "second corinthians": "2CO",
        "galatians": "GAL", "gal": "GAL",
        "ephesians": "EPH", "eph": "EPH",
        "philippians": "PHP", "phil": "PHP", "php": "PHP",
        "colossians": "COL", "col": "COL",
        "1 thessalonians": "1TH", "1thessalonians": "1TH", "1 thess": "1TH", "1thess": "1TH", "first thessalonians": "1TH",
        "2 thessalonians": "2TH", "2thessalonians": "2TH", "2 thess": "2TH", "2thess": "2TH", "second thessalonians": "2TH",
        "1 timothy": "1TI", "1timothy": "1TI", "1 tim": "1TI", "1tim": "1TI", "first timothy": "1TI",
        "2 timothy": "2TI", "2timothy": "2TI", "2 tim": "2TI", "2tim": "2TI", "second timothy": "2TI",
        "titus": "TIT", "tit": "TIT",
        "philemon": "PHM", "philem": "PHM", "phm": "PHM",
        "hebrews": "HEB", "heb": "HEB",
        "james": "JAS", "jas": "JAS", "jam": "JAS",
        "1 peter": "1PE", "1peter": "1PE", "1 pet": "1PE", "1pet": "1PE", "first peter": "1PE",
        "2 peter": "2PE", "2peter": "2PE", "2 pet": "2PE", "2pet": "2PE", "second peter": "2PE",
        "1 john": "1JN", "1john": "1JN", "1 jn": "1JN", "1jn": "1JN", "first john": "1JN",
        "2 john": "2JN", "2john": "2JN", "2 jn": "2JN", "2jn": "2JN", "second john": "2JN",
        "3 john": "3JN", "3john": "3JN", "3 jn": "3JN", "3jn": "3JN", "third john": "3JN",
        "jude": "JUD", "jud": "JUD",
        "revelation": "REV", "rev": "REV", "re": "REV"
    ]

    nonisolated static func displayReference(from reference: String) throws -> String {
        let trimmed = reference.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw ScriptureServiceError.emptyReference }
        return trimmed.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    }

    nonisolated static func apiBiblePassageID(from reference: String) throws -> String {
        let reference = try displayReference(from: reference)
        if isAPIBibleID(reference) {
            return reference.uppercased()
        }

        let chapterOnlyPattern = #"^([1-3]?\s*[A-Za-z]+(?:\s+of)?(?:\s+[A-Za-z]+)*?)\s+(\d+)$"#
        let chapterOnlyRegex = try NSRegularExpression(pattern: chapterOnlyPattern, options: [.caseInsensitive])
        let chapterOnlyRange = NSRange(reference.startIndex..<reference.endIndex, in: reference)
        if let match = chapterOnlyRegex.firstMatch(in: reference, options: [], range: chapterOnlyRange),
           match.numberOfRanges == 3 {
            let bookName = normalizedBookName(String(reference[Range(match.range(at: 1), in: reference)!]))
            guard let bookID = bookIDs[bookName] else {
                throw ScriptureServiceError.invalidReference(reference)
            }
            let chapter = String(reference[Range(match.range(at: 2), in: reference)!])
            return "\(bookID).\(chapter)"
        }

        let pattern = #"^([1-3]?\s*[A-Za-z]+(?:\s+of)?(?:\s+[A-Za-z]+)*?)\s+(\d+):(\d+)(?:\s*-\s*(?:(\d+):)?(\d+))?$"#
        let regex = try NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        let range = NSRange(reference.startIndex..<reference.endIndex, in: reference)
        guard let match = regex.firstMatch(in: reference, options: [], range: range), match.numberOfRanges == 6 else {
            throw ScriptureServiceError.invalidReference(reference)
        }

        let bookName = normalizedBookName(String(reference[Range(match.range(at: 1), in: reference)!]))
        guard let bookID = bookIDs[bookName] else {
            throw ScriptureServiceError.invalidReference(reference)
        }

        let chapter = String(reference[Range(match.range(at: 2), in: reference)!])
        let startVerse = String(reference[Range(match.range(at: 3), in: reference)!])
        guard match.range(at: 5).location != NSNotFound else {
            return "\(bookID).\(chapter).\(startVerse)"
        }

        let endChapter = match.range(at: 4).location == NSNotFound
            ? chapter
            : String(reference[Range(match.range(at: 4), in: reference)!])
        let endVerse = String(reference[Range(match.range(at: 5), in: reference)!])
        return "\(bookID).\(chapter).\(startVerse)-\(bookID).\(endChapter).\(endVerse)"
    }

    nonisolated static func validateLookupSize(_ reference: String, maxVerses: Int) throws {
        let pattern = #":(\d+)\s*-\s*(?:(\d+):)?(\d+)"#
        let regex = try NSRegularExpression(pattern: pattern)
        let range = NSRange(reference.startIndex..<reference.endIndex, in: reference)
        guard let match = regex.firstMatch(in: reference, range: range), match.numberOfRanges == 4 else {
            return
        }

        let startVerse = Int(String(reference[Range(match.range(at: 1), in: reference)!])) ?? 0
        let endVerse = Int(String(reference[Range(match.range(at: 3), in: reference)!])) ?? 0
        let crossesChapter = match.range(at: 2).location != NSNotFound
        if crossesChapter || endVerse >= startVerse, max(1, endVerse - startVerse + 1) > maxVerses {
            throw ScriptureServiceError.referenceTooLong(maxVerses: maxVerses)
        }
    }

    nonisolated private static func isAPIBibleID(_ reference: String) -> Bool {
        let pattern = #"^[1-3]?[A-Z]{2,3}\.\d+\.\d+(?:-[1-3]?[A-Z]{2,3}\.\d+\.\d+)?$"#
        return reference.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    nonisolated private static func normalizedBookName(_ name: String) -> String {
        name
            .lowercased()
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum ScriptureVerseTextParser {
    nonisolated static func parse(_ rawText: String) -> [ScriptureVerse] {
        let cleanedText = rawText
            .replacingOccurrences(of: "\r", with: "\n")
            .replacingOccurrences(of: "\u{00A0}", with: " ")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanedText.isEmpty else { return [] }

        let bracketedVerses = parse(cleanedText, pattern: #"\[(\d{1,3})\]\s*([^\[]+)"#)
        if !bracketedVerses.isEmpty {
            return bracketedVerses
        }

        return parse(cleanedText, pattern: #"(?:(?<=^)|(?<=\s))(\d{1,3})\s+(.+?)(?=\s\d{1,3}\s+|$)"#)
    }

    nonisolated private static func parse(_ text: String, pattern: String) -> [ScriptureVerse] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = regex.matches(in: text, range: range)

        var verses: [ScriptureVerse] = []
        for match in matches where match.numberOfRanges == 3 {
            guard let numberRange = Range(match.range(at: 1), in: text),
                  let verseNumber = Int(text[numberRange]),
                  let textRange = Range(match.range(at: 2), in: text) else {
                continue
            }

            let verseText = text[textRange]
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: #"^\W+"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !verseText.isEmpty else { continue }
            verses.append(ScriptureVerse(number: verseNumber, text: verseText))
        }

        return verses
    }
}
