import Foundation

struct ScriptureDocumentService: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) { self.session = session }

    func fetch(reference: String, translation: ScriptureTranslation) async throws -> ScriptureDocument {
        if let cached = await ScriptureDocumentCache.shared.document(reference: reference, translation: translation.rawValue) {
            return cached
        }

        let document: ScriptureDocument
        switch translation {
        case .esv:
            document = try await fetchESV(reference: reference)
        case .niv, .nlt, .csb:
            document = try await fetchAPIBible(reference: reference, translation: translation)
        case .bsb, .kjv:
            throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }
        await ScriptureDocumentCache.shared.insert(document, reference: reference, translation: translation.rawValue)
        return document
    }

    private func fetchESV(reference: String) async throws -> ScriptureDocument {
        var components = URLComponents(string: "https://api.esv.org/v3/passage/html/")
        components?.queryItems = [
            URLQueryItem(name: "q", value: reference),
            URLQueryItem(name: "include-passage-references", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "true"),
            URLQueryItem(name: "include-first-verse-numbers", value: "true"),
            URLQueryItem(name: "include-footnotes", value: "false"),
            URLQueryItem(name: "include-headings", value: "true"),
            URLQueryItem(name: "include-short-copyright", value: "false")
        ]
        guard let url = components?.url else { throw ScriptureServiceError.invalidReference(reference) }
        var request = URLRequest(url: url)
        request.setValue("Token \(APISecrets.crosswayESVAPIKey)", forHTTPHeaderField: "Authorization")
        let data = try await data(for: request)
        let response = try JSONDecoder().decode(ESVHTMLResponse.self, from: data)
        guard let html = response.passages.first else { throw ScriptureServiceError.notFound }
        return try ESVDocumentParser.parse(
            html: html,
            reference: response.canonical.isEmpty ? reference : response.canonical,
            copyright: ScriptureCopyrightText.esv
        )
    }

    private func fetchAPIBible(reference: String, translation: ScriptureTranslation) async throws -> ScriptureDocument {
        let bibleID: String
        switch translation {
        case .niv: bibleID = APISecrets.nivBibleID
        case .nlt: bibleID = APISecrets.nltBibleID
        case .csb: bibleID = APISecrets.csbBibleID
        default: throw ScriptureServiceError.unsupportedTranslation(translation.rawValue)
        }
        let passageID = try ScriptureReferenceNormalizer.apiBiblePassageID(from: reference)
        var components = URLComponents(string: "https://rest.api.bible/v1/bibles/\(bibleID)/passages/\(passageID)")
        components?.queryItems = [
            URLQueryItem(name: "content-type", value: "json"),
            URLQueryItem(name: "include-titles", value: "true"),
            URLQueryItem(name: "include-verse-spans", value: "true"),
            URLQueryItem(name: "include-verse-numbers", value: "true"),
            URLQueryItem(name: "include-notes", value: "false"),
            URLQueryItem(name: "include-chapter-numbers", value: "false")
        ]
        guard let url = components?.url else { throw ScriptureServiceError.invalidReference(reference) }
        var request = URLRequest(url: url)
        request.setValue(APISecrets.apiBibleAPIKey, forHTTPHeaderField: "api-key")
        let data = try await data(for: request)
        return try APIBibleDocumentParser.parse(data: data, translation: translation.rawValue)
    }

    private func data(for request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do { (data, response) = try await session.data(for: request) }
        catch { throw ScriptureServiceError.networkUnavailable }
        guard let http = response as? HTTPURLResponse else { throw ScriptureServiceError.invalidResponse }
        guard http.statusCode == 200 else {
            if http.statusCode == 429 { throw ScriptureServiceError.rateLimited }
            throw ScriptureServiceError.providerMessage("The Scripture provider returned HTTP \(http.statusCode).")
        }
        return data
    }
}

private struct ESVHTMLResponse: Decodable {
    let canonical: String
    let passages: [String]
}
