import Foundation

/// Serves scripture from PrayerfullyBible.sqlite for BSB and KJV.
///
/// All reads are synchronous SQLite calls wrapped by BundledBibleReader.
/// The struct is nonisolated so reads run on the cooperative pool, never
/// on the MainActor, matching the pattern of ESVScriptureProvider.
struct BundledScriptureProvider: ScriptureService {

    nonisolated private static let bsbCopyright = ScriptureCopyrightText.bsb

    nonisolated private static let kjvCopyright = ScriptureCopyrightText.kjv

    nonisolated init() {}

    // MARK: - ScriptureService conformance

    nonisolated func fetchPassage(
        canonicalRef: String,
        translation: String
    ) async throws -> ScripturePassage {
        let display = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        let rows = try fetchRows(ref: canonicalRef, translationCode: translation)
        guard !rows.isEmpty else {
            throw BundledBibleError.referenceNotFound(display)
        }
        let text = rows.map { $0.text }.joined(separator: " ")
        return ScripturePassage(
            reference: display,
            translationCode: translation.uppercased(),
            text: text,
            copyrightNotice: copyrightNotice(for: translation)
        )
    }

    nonisolated func fetchVersePassage(
        canonicalRef: String,
        translation: String
    ) async throws -> ScriptureVersePassage {
        let display = try ScriptureReferenceNormalizer.displayReference(from: canonicalRef)
        let rows = try fetchRows(ref: canonicalRef, translationCode: translation)
        guard !rows.isEmpty else {
            throw BundledBibleError.referenceNotFound(display)
        }
        let verses = rows.map { ScriptureVerse(number: $0.verse, text: $0.text) }
        return ScriptureVersePassage(
            reference: display,
            translationCode: translation.uppercased(),
            verses: verses,
            copyrightNotice: copyrightNotice(for: translation)
        )
    }

    /// Keyword search implemented via SQLite LIKE query (case-insensitive for ASCII).
    nonisolated func search(
        query: String,
        translation: String
    ) async throws -> ScriptureSearchResponse {
        let displayQuery = try ScriptureReferenceNormalizer.displayReference(from: query)
        let xlat = translation.uppercased()
        let rows = try BundledBibleReader.search(translation: xlat, query: displayQuery)
        guard !rows.isEmpty else { throw ScriptureServiceError.notFound }
        let results = rows.map { row in
            ScriptureSearchResult(
                id: "\(xlat)-\(row.bookID).\(row.chapter).\(row.verse)",
                reference: "\(row.bookID) \(row.chapter):\(row.verse)",
                text: row.text,
                translationCode: xlat
            )
        }
        return ScriptureSearchResponse(
            query: displayQuery,
            translationCode: xlat,
            results: results,
            copyrightNotice: copyrightNotice(for: translation)
        )
    }

    // MARK: - Internal verse loader

    private nonisolated func fetchRows(
        ref: String,
        translationCode: String
    ) throws -> [(verse: Int, text: String)] {
        let apiID = try ScriptureReferenceNormalizer.apiBiblePassageID(from: ref)
        let parsed = try Self.parseAPIBibleID(apiID)
        let xlat = translationCode.uppercased()

        if parsed.startChapter == parsed.endChapter {
            let sv = parsed.startVerse ?? 1
            let ev = parsed.endVerse ?? Int.max
            // Use chapter-only query when no verse restriction is present
            if parsed.startVerse == nil {
                return try BundledBibleReader.verses(
                    translation: xlat, bookID: parsed.bookID, chapter: parsed.startChapter)
            }
            return try BundledBibleReader.verses(
                translation: xlat, bookID: parsed.bookID,
                chapter: parsed.startChapter, startVerse: sv, endVerse: ev)
        }

        // Cross-chapter: query each chapter in the range and combine
        var result: [(verse: Int, text: String)] = []
        for chap in parsed.startChapter...parsed.endChapter {
            let sv = chap == parsed.startChapter ? (parsed.startVerse ?? 1) : 1
            let ev = chap == parsed.endChapter   ? (parsed.endVerse ?? Int.max) : Int.max
            let rows = try BundledBibleReader.verses(
                translation: xlat, bookID: parsed.bookID,
                chapter: chap, startVerse: sv, endVerse: ev)
            result.append(contentsOf: rows)
        }
        return result
    }

    // MARK: - Reference parsing

    private struct ParsedRef {
        let bookID: String
        let startChapter: Int
        let startVerse: Int?
        let endChapter: Int
        let endVerse: Int?
    }

    /// Parses an API Bible–style ID ("JHN.3", "JHN.3.16", "JHN.3.16-JHN.3.36").
    private nonisolated static func parseAPIBibleID(_ id: String) throws -> ParsedRef {
        guard let hyphen = id.firstIndex(of: "-") else {
            // Single reference — no range
            let (book, ch, v) = try parseSide(id)
            return ParsedRef(bookID: book, startChapter: ch, startVerse: v,
                             endChapter: ch, endVerse: v)
        }
        let startStr = String(id[..<hyphen])
        let endStr   = String(id[id.index(after: hyphen)...])
        let (book, startCh, startV) = try parseSide(startStr)
        let (_,    endCh,   endV)   = try parseSide(endStr)
        return ParsedRef(bookID: book, startChapter: startCh, startVerse: startV,
                         endChapter: endCh, endVerse: endV)
    }

    private nonisolated static func parseSide(
        _ s: String
    ) throws -> (bookID: String, chapter: Int, verse: Int?) {
        let parts = s.components(separatedBy: ".")
        guard parts.count >= 2, let chapter = Int(parts[1]) else {
            throw ScriptureServiceError.invalidReference(s)
        }
        return (bookID:  parts[0],
                chapter: chapter,
                verse:   parts.count >= 3 ? Int(parts[2]) : nil)
    }

    private nonisolated func copyrightNotice(for translation: String) -> String {
        switch translation.uppercased() {
        case "KJV": Self.kjvCopyright
        default:    Self.bsbCopyright
        }
    }
}
