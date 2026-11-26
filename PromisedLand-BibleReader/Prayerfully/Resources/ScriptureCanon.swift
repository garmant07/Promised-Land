import Foundation

struct ScriptureBook: Identifiable, Hashable, Sendable {
    enum Testament: String, Sendable {
        case old = "Old Testament"
        case new = "New Testament"
    }

    let id: String
    let name: String
    let abbreviation: String
    let testament: Testament
    let order: Int
    let chapterCount: Int
}

enum ScriptureCanon {
    static let books: [ScriptureBook] = [
        ScriptureBook(id: "GEN", name: "Genesis", abbreviation: "Gen", testament: .old, order: 1, chapterCount: 50),
        ScriptureBook(id: "EXO", name: "Exodus", abbreviation: "Exod", testament: .old, order: 2, chapterCount: 40),
        ScriptureBook(id: "LEV", name: "Leviticus", abbreviation: "Lev", testament: .old, order: 3, chapterCount: 27),
        ScriptureBook(id: "NUM", name: "Numbers", abbreviation: "Num", testament: .old, order: 4, chapterCount: 36),
        ScriptureBook(id: "DEU", name: "Deuteronomy", abbreviation: "Deut", testament: .old, order: 5, chapterCount: 34),
        ScriptureBook(id: "JOS", name: "Joshua", abbreviation: "Josh", testament: .old, order: 6, chapterCount: 24),
        ScriptureBook(id: "JDG", name: "Judges", abbreviation: "Judg", testament: .old, order: 7, chapterCount: 21),
        ScriptureBook(id: "RUT", name: "Ruth", abbreviation: "Ruth", testament: .old, order: 8, chapterCount: 4),
        ScriptureBook(id: "1SA", name: "1 Samuel", abbreviation: "1 Sam", testament: .old, order: 9, chapterCount: 31),
        ScriptureBook(id: "2SA", name: "2 Samuel", abbreviation: "2 Sam", testament: .old, order: 10, chapterCount: 24),
        ScriptureBook(id: "1KI", name: "1 Kings", abbreviation: "1 Kgs", testament: .old, order: 11, chapterCount: 22),
        ScriptureBook(id: "2KI", name: "2 Kings", abbreviation: "2 Kgs", testament: .old, order: 12, chapterCount: 25),
        ScriptureBook(id: "1CH", name: "1 Chronicles", abbreviation: "1 Chr", testament: .old, order: 13, chapterCount: 29),
        ScriptureBook(id: "2CH", name: "2 Chronicles", abbreviation: "2 Chr", testament: .old, order: 14, chapterCount: 36),
        ScriptureBook(id: "EZR", name: "Ezra", abbreviation: "Ezra", testament: .old, order: 15, chapterCount: 10),
        ScriptureBook(id: "NEH", name: "Nehemiah", abbreviation: "Neh", testament: .old, order: 16, chapterCount: 13),
        ScriptureBook(id: "EST", name: "Esther", abbreviation: "Esth", testament: .old, order: 17, chapterCount: 10),
        ScriptureBook(id: "JOB", name: "Job", abbreviation: "Job", testament: .old, order: 18, chapterCount: 42),
        ScriptureBook(id: "PSA", name: "Psalms", abbreviation: "Ps", testament: .old, order: 19, chapterCount: 150),
        ScriptureBook(id: "PRO", name: "Proverbs", abbreviation: "Prov", testament: .old, order: 20, chapterCount: 31),
        ScriptureBook(id: "ECC", name: "Ecclesiastes", abbreviation: "Eccl", testament: .old, order: 21, chapterCount: 12),
        ScriptureBook(id: "SNG", name: "Song of Solomon", abbreviation: "Song", testament: .old, order: 22, chapterCount: 8),
        ScriptureBook(id: "ISA", name: "Isaiah", abbreviation: "Isa", testament: .old, order: 23, chapterCount: 66),
        ScriptureBook(id: "JER", name: "Jeremiah", abbreviation: "Jer", testament: .old, order: 24, chapterCount: 52),
        ScriptureBook(id: "LAM", name: "Lamentations", abbreviation: "Lam", testament: .old, order: 25, chapterCount: 5),
        ScriptureBook(id: "EZK", name: "Ezekiel", abbreviation: "Ezek", testament: .old, order: 26, chapterCount: 48),
        ScriptureBook(id: "DAN", name: "Daniel", abbreviation: "Dan", testament: .old, order: 27, chapterCount: 12),
        ScriptureBook(id: "HOS", name: "Hosea", abbreviation: "Hosea", testament: .old, order: 28, chapterCount: 14),
        ScriptureBook(id: "JOL", name: "Joel", abbreviation: "Joel", testament: .old, order: 29, chapterCount: 3),
        ScriptureBook(id: "AMO", name: "Amos", abbreviation: "Amos", testament: .old, order: 30, chapterCount: 9),
        ScriptureBook(id: "OBA", name: "Obadiah", abbreviation: "Obad", testament: .old, order: 31, chapterCount: 1),
        ScriptureBook(id: "JON", name: "Jonah", abbreviation: "Jonah", testament: .old, order: 32, chapterCount: 4),
        ScriptureBook(id: "MIC", name: "Micah", abbreviation: "Micah", testament: .old, order: 33, chapterCount: 7),
        ScriptureBook(id: "NAM", name: "Nahum", abbreviation: "Nahum", testament: .old, order: 34, chapterCount: 3),
        ScriptureBook(id: "HAB", name: "Habakkuk", abbreviation: "Hab", testament: .old, order: 35, chapterCount: 3),
        ScriptureBook(id: "ZEP", name: "Zephaniah", abbreviation: "Zeph", testament: .old, order: 36, chapterCount: 3),
        ScriptureBook(id: "HAG", name: "Haggai", abbreviation: "Hag", testament: .old, order: 37, chapterCount: 2),
        ScriptureBook(id: "ZEC", name: "Zechariah", abbreviation: "Zech", testament: .old, order: 38, chapterCount: 14),
        ScriptureBook(id: "MAL", name: "Malachi", abbreviation: "Mal", testament: .old, order: 39, chapterCount: 4),
        ScriptureBook(id: "MAT", name: "Matthew", abbreviation: "Matt", testament: .new, order: 40, chapterCount: 28),
        ScriptureBook(id: "MRK", name: "Mark", abbreviation: "Mark", testament: .new, order: 41, chapterCount: 16),
        ScriptureBook(id: "LUK", name: "Luke", abbreviation: "Luke", testament: .new, order: 42, chapterCount: 24),
        ScriptureBook(id: "JHN", name: "John", abbreviation: "John", testament: .new, order: 43, chapterCount: 21),
        ScriptureBook(id: "ACT", name: "Acts", abbreviation: "Acts", testament: .new, order: 44, chapterCount: 28),
        ScriptureBook(id: "ROM", name: "Romans", abbreviation: "Rom", testament: .new, order: 45, chapterCount: 16),
        ScriptureBook(id: "1CO", name: "1 Corinthians", abbreviation: "1 Cor", testament: .new, order: 46, chapterCount: 16),
        ScriptureBook(id: "2CO", name: "2 Corinthians", abbreviation: "2 Cor", testament: .new, order: 47, chapterCount: 13),
        ScriptureBook(id: "GAL", name: "Galatians", abbreviation: "Gal", testament: .new, order: 48, chapterCount: 6),
        ScriptureBook(id: "EPH", name: "Ephesians", abbreviation: "Eph", testament: .new, order: 49, chapterCount: 6),
        ScriptureBook(id: "PHP", name: "Philippians", abbreviation: "Phil", testament: .new, order: 50, chapterCount: 4),
        ScriptureBook(id: "COL", name: "Colossians", abbreviation: "Col", testament: .new, order: 51, chapterCount: 4),
        ScriptureBook(id: "1TH", name: "1 Thessalonians", abbreviation: "1 Thess", testament: .new, order: 52, chapterCount: 5),
        ScriptureBook(id: "2TH", name: "2 Thessalonians", abbreviation: "2 Thess", testament: .new, order: 53, chapterCount: 3),
        ScriptureBook(id: "1TI", name: "1 Timothy", abbreviation: "1 Tim", testament: .new, order: 54, chapterCount: 6),
        ScriptureBook(id: "2TI", name: "2 Timothy", abbreviation: "2 Tim", testament: .new, order: 55, chapterCount: 4),
        ScriptureBook(id: "TIT", name: "Titus", abbreviation: "Titus", testament: .new, order: 56, chapterCount: 3),
        ScriptureBook(id: "PHM", name: "Philemon", abbreviation: "Phlm", testament: .new, order: 57, chapterCount: 1),
        ScriptureBook(id: "HEB", name: "Hebrews", abbreviation: "Heb", testament: .new, order: 58, chapterCount: 13),
        ScriptureBook(id: "JAS", name: "James", abbreviation: "James", testament: .new, order: 59, chapterCount: 5),
        ScriptureBook(id: "1PE", name: "1 Peter", abbreviation: "1 Pet", testament: .new, order: 60, chapterCount: 5),
        ScriptureBook(id: "2PE", name: "2 Peter", abbreviation: "2 Pet", testament: .new, order: 61, chapterCount: 3),
        ScriptureBook(id: "1JN", name: "1 John", abbreviation: "1 John", testament: .new, order: 62, chapterCount: 5),
        ScriptureBook(id: "2JN", name: "2 John", abbreviation: "2 John", testament: .new, order: 63, chapterCount: 1),
        ScriptureBook(id: "3JN", name: "3 John", abbreviation: "3 John", testament: .new, order: 64, chapterCount: 1),
        ScriptureBook(id: "JUD", name: "Jude", abbreviation: "Jude", testament: .new, order: 65, chapterCount: 1),
        ScriptureBook(id: "REV", name: "Revelation", abbreviation: "Rev", testament: .new, order: 66, chapterCount: 22)
    ]

    static func books(in testament: ScriptureBook.Testament) -> [ScriptureBook] {
        books.filter { $0.testament == testament }
    }

    static func book(id: String) -> ScriptureBook? {
        books.first { $0.id == id }
    }

    static func normalizedSortName(for book: ScriptureBook) -> String {
        book.name
            .replacingOccurrences(of: #"^[1-3]\s+"#, with: "", options: .regularExpression)
            .localizedLowercase
    }

    static func sortOrdinal(for book: ScriptureBook) -> Int {
        guard let first = book.name.first, first.isNumber else { return 0 }
        return Int(String(first)) ?? 0
    }
}

struct ScriptureBookSuggestion: Identifiable, Hashable, Sendable {
    var id: String { book.id }
    let book: ScriptureBook
}

enum ScriptureBookAutocomplete {
    private struct MatchCandidate: Sendable {
        let book: ScriptureBook
        let text: String
        let kind: MatchKind
    }

    private enum MatchKind: Int, Sendable {
        case canonical = 0
        case alias = 1
        case misspelling = 2
    }

    private static let aliasesByBookID: [String: [String]] = [
        "GEN": ["gen", "ge"],
        "EXO": ["exod", "exo", "ex"],
        "LEV": ["lev", "le"],
        "NUM": ["num", "nu"],
        "DEU": ["deut", "deu", "dt"],
        "JOS": ["josh", "jos"],
        "JDG": ["judg", "jdg"],
        "RUT": ["rut", "ru"],
        "1SA": ["1 sam", "1sam", "i samuel", "first samuel"],
        "2SA": ["2 sam", "2sam", "ii samuel", "second samuel"],
        "1KI": ["1 kgs", "1kgs", "i kings", "first kings"],
        "2KI": ["2 kgs", "2kgs", "ii kings", "second kings"],
        "1CH": ["1 chron", "1chron", "1 chr", "1chr", "first chronicles"],
        "2CH": ["2 chron", "2chron", "2 chr", "2chr", "second chronicles"],
        "EZR": ["ezr"],
        "NEH": ["neh"],
        "EST": ["esth", "est"],
        "PSA": ["psalm", "ps", "psa"],
        "PRO": ["prov", "pro", "pr"],
        "ECC": ["eccl", "ecc"],
        "SNG": ["song of songs", "song solomon", "songs", "sos", "song"],
        "ISA": ["isa"],
        "JER": ["jer"],
        "LAM": ["lam"],
        "EZK": ["ezek", "ezk"],
        "DAN": ["dan"],
        "HOS": ["hos"],
        "JOL": ["joe", "jol"],
        "AMO": ["amo"],
        "OBA": ["obad", "oba"],
        "JON": ["jon"],
        "MIC": ["mic"],
        "NAM": ["nah", "nam"],
        "HAB": ["hab"],
        "ZEP": ["zeph", "zep"],
        "HAG": ["hag"],
        "ZEC": ["zech", "zec"],
        "MAL": ["mal"],
        "MAT": ["matt", "mat", "mt"],
        "MRK": ["mrk", "mk"],
        "LUK": ["luk", "lk"],
        "JHN": ["jhn", "jn"],
        "ACT": ["act", "ac"],
        "ROM": ["rom", "ro"],
        "1CO": ["1 cor", "1cor", "i corinthians", "first corinthians"],
        "2CO": ["2 cor", "2cor", "ii corinthians", "second corinthians"],
        "GAL": ["gal"],
        "EPH": ["eph"],
        "PHP": ["phil", "php"],
        "COL": ["col"],
        "1TH": ["1 thess", "1thess", "first thessalonians"],
        "2TH": ["2 thess", "2thess", "second thessalonians"],
        "1TI": ["1 tim", "1tim", "first timothy"],
        "2TI": ["2 tim", "2tim", "second timothy"],
        "TIT": ["tit"],
        "PHM": ["philem", "phm"],
        "HEB": ["heb"],
        "JAS": ["jas", "jam"],
        "1PE": ["1 pet", "1pet", "first peter"],
        "2PE": ["2 pet", "2pet", "second peter"],
        "1JN": ["1 jn", "1jn", "1 jo", "1jo", "first john"],
        "2JN": ["2 jn", "2jn", "2 jo", "2jo", "second john"],
        "3JN": ["3 jn", "3jn", "3 jo", "3jo", "third john"],
        "JUD": ["jud"],
        "REV": ["rev", "re"]
    ]

    private static let misspellingsByBookID: [String: [String]] = [
        "DEU": ["deuteronmy", "deutronomy"],
        "ECC": ["ecclesiates", "ecclesiasticus"],
        "SNG": ["song of soloman", "songs of solomon"],
        "ISA": ["isiah"],
        "JER": ["jerimiah"],
        "EZK": ["ezekial"],
        "ZEP": ["zepheniah"],
        "ZEC": ["zechariah"],
        "MAT": ["mathew"],
        "JHN": ["jon"],
        "1CO": ["1 corin", "1 corinth"],
        "2CO": ["2 corin", "2 corinth"],
        "EPH": ["efesians", "ephisians", "ephesions"],
        "PHP": ["philipians", "phillipians", "philippans"],
        "COL": ["collosians"],
        "1TH": ["1 thessolonians"],
        "2TH": ["2 thessolonians"],
        "PHM": ["phileman"],
        "REV": ["revelations", "revalation"]
    ]

    static func suggestions(for input: String, limit: Int = 5) -> [ScriptureBookSuggestion] {
        let normalizedInput = normalized(input)
        guard !normalizedInput.isEmpty,
              !containsChapterOrVerseNumber(afterBookPrefixIn: normalizedInput) else {
            return []
        }

        let compactInput = compact(normalizedInput)
        var bestMatchesByBookID: [String: (book: ScriptureBook, rank: Int)] = [:]

        for candidate in candidates {
            guard matches(input: normalizedInput, compactInput: compactInput, candidate: candidate.text) else { continue }
            let rank = rank(input: normalizedInput, compactInput: compactInput, candidate: candidate)
            if let existing = bestMatchesByBookID[candidate.book.id], existing.rank <= rank {
                continue
            }
            bestMatchesByBookID[candidate.book.id] = (candidate.book, rank)
        }

        return bestMatchesByBookID.values
            .sorted {
                if $0.rank != $1.rank { return $0.rank < $1.rank }
                return $0.book.order < $1.book.order
            }
            .prefix(limit)
            .map { ScriptureBookSuggestion(book: $0.book) }
    }

    private static var candidates: [MatchCandidate] {
        ScriptureCanon.books.flatMap { book in
            [MatchCandidate(book: book, text: book.name, kind: .canonical)]
                + (aliasesByBookID[book.id] ?? []).map { MatchCandidate(book: book, text: $0, kind: .alias) }
                + (misspellingsByBookID[book.id] ?? []).map { MatchCandidate(book: book, text: $0, kind: .misspelling) }
        }
    }

    private static func matches(input: String, compactInput: String, candidate: String) -> Bool {
        let normalizedCandidate = normalized(candidate)
        return normalizedCandidate.hasPrefix(input) || compact(normalizedCandidate).hasPrefix(compactInput)
    }

    private static func rank(input: String, compactInput: String, candidate: MatchCandidate) -> Int {
        let normalizedCandidate = normalized(candidate.text)
        let compactCandidate = compact(normalizedCandidate)
        if normalizedCandidate == input || compactCandidate == compactInput { return candidate.kind.rawValue }
        if candidate.kind == .alias { return 10 }
        if candidate.kind == .canonical { return 20 }
        return 30
    }

    private static func containsChapterOrVerseNumber(afterBookPrefixIn input: String) -> Bool {
        candidates.contains { candidate in
            let candidateText = normalized(candidate.text)
            let compactCandidateText = compact(candidateText)
            let compactInput = compact(input)
            let remainder: String
            if input.hasPrefix(candidateText + " ") {
                remainder = String(input.dropFirst(candidateText.count + 1))
            } else if compactInput.hasPrefix(compactCandidateText), compactInput.count > compactCandidateText.count {
                remainder = String(compactInput.dropFirst(compactCandidateText.count))
            } else {
                return false
            }
            return remainder.range(of: #"^\d"#, options: .regularExpression) != nil
        }
    }

    private static func normalized(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(of: #"[^a-z0-9]+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    }

    private static func compact(_ value: String) -> String {
        normalized(value).replacingOccurrences(of: " ", with: "")
    }
}
