import Foundation

/// Plain search responses do not go through a chapter cache or a URL response cache.
enum OnlineBibleSearch {
    static let pageSize = 20

    static func esvRequest(query: String, page: Int, key: String) throws -> URLRequest {
        var url = URLComponents(string: "https://api.esv.org/v3/passage/search/")
        url?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "page-size", value: String(pageSize)),
            URLQueryItem(name: "page", value: String(page))
        ]
        guard let endpoint = url?.url else { throw BibleError.unreadable }
        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.setValue("Token \(key)", forHTTPHeaderField: "Authorization")
        return request
    }

    static func esvPage(_ data: Data, page: Int) throws -> BibleSearchPage {
        struct Response: Decodable {
            struct Result: Decodable { let reference: String; let content: String }
            let results: [Result]
            let total_results: Int
            let total_pages: Int
        }
        let response = try JSONDecoder().decode(Response.self, from: data)
        let hits = try response.results.map { item in
            guard let route = BibleReferenceParser.parse(item.reference), let verse = route.verse else { throw BibleError.unreadable }
            return BibleSearchHit(bookID: route.reference.bookID, chapter: route.reference.chapter, verse: verse, text: item.content)
        }
        return BibleSearchPage(hits: hits, total: response.total_results,
                               nextPage: page < response.total_pages ? page + 1 : nil)
    }

    static func apiQuery(_ query: String, page: Int, scope: BibleSearchScope = .all) -> [URLQueryItem] {
        var items = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "limit", value: String(pageSize)),
            URLQueryItem(name: "offset", value: String((page - 1) * pageSize)),
            URLQueryItem(name: "sort", value: "canonical"),
            URLQueryItem(name: "fuzziness", value: "0")
        ]
        if scope != .all {
            items.append(URLQueryItem(name: "range", value: scope == .old ? "GEN.1.1-MAL.4.6" : "MAT.1.1-REV.22.21"))
        }
        return items
    }

    struct APIResponse: Decodable {
        struct Payload: Decodable {
            struct Result: Decodable { let id: String; let text: String }
            let verses: [Result]
            let total: Int
        }
        let data: Payload

        func page(_ page: Int) throws -> BibleSearchPage {
            let hits = try data.verses.map { item in
                let parts = item.id.split(separator: ".")
                guard parts.count == 3, let bookID = BibleCatalog.books.first(where: { USFM.code(for: $0.id) == String(parts[0]) })?.id,
                      let chapter = Int(parts[1]), let verse = Int(parts[2]) else { throw BibleError.unreadable }
                return BibleSearchHit(bookID: bookID, chapter: chapter, verse: verse, text: item.text)
            }
            return BibleSearchPage(hits: hits, total: data.total,
                                   nextPage: page * pageSize < data.total && !hits.isEmpty ? page + 1 : nil)
        }
    }
}
