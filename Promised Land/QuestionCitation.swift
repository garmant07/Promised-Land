import Foundation

/// Reads only explicit citations in the question text. It never infers an answer verse
/// from the question's topic, lesson or chapter-only metadata.
struct QuestionCitation: Equatable {
    struct Span: Equatable {
        let bookID: String
        let firstChapter: Int
        let firstVerse: Int
        let lastChapter: Int
        let lastVerse: Int

        func contains(chapter: Int, verse: Int) -> Bool {
            chapter >= firstChapter && chapter <= lastChapter
                && (chapter != firstChapter || verse >= firstVerse)
                && (chapter != lastChapter || verse <= lastVerse)
        }
    }

    let chapter: ChapterRef
    let spans: [Span]

    var firstRoute: ReaderRoute {
        guard let first = spans.first else { return ReaderRoute(reference: chapter) }
        return ReaderRoute(reference: ChapterRef(bookID: first.bookID, chapter: first.firstChapter), verse: first.firstVerse)
    }

    static func parse(text: String, bookID: String, chapter: Int) -> Self {
        let fallback = ChapterRef(bookID: bookID, chapter: chapter)
        // Supports single verses, hyphen/en-dash ranges, cross-chapter ranges, and
        // comma continuations such as "(2:8–9, 15–25; Revelation 22:1–5)".
        let pattern = #"(?<![\d:])(\d+):(\d+)(?:\s*[-–—]\s*(?:(\d+):)?(\d+))?"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let continuation = try? NSRegularExpression(pattern: #"^\s*,\s*(\d+)(?:\s*[-–—]\s*(\d+))?(?![\d:])"#) else {
            return Self(chapter: fallback, spans: [])
        }
        let nsText = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsText.length))
        var spans: [Span] = []
        var currentBook = bookID
        for match in matches {
            let prefix = nsText.substring(to: match.range.location)
            currentBook = explicitBook(atEndOf: prefix) ?? currentBook
            func number(_ group: Int) -> Int? {
                let range = match.range(at: group)
                return range.location == NSNotFound ? nil : Int(nsText.substring(with: range))
            }
            guard let firstChapter = number(1), let firstVerse = number(2) else { continue }
            let lastChapter = number(3) ?? firstChapter
            let lastVerse = number(4) ?? firstVerse
            guard let book = BibleCatalog.book(id: currentBook),
                  firstChapter > 0, lastChapter >= firstChapter, lastChapter <= book.chapterCount,
                  firstVerse > 0, lastVerse > 0,
                  lastChapter > firstChapter || lastVerse >= firstVerse else { continue }
            let span = Span(bookID: currentBook, firstChapter: firstChapter, firstVerse: firstVerse,
                            lastChapter: lastChapter, lastVerse: lastVerse)
            if !spans.contains(span) { spans.append(span) }
            var end = NSMaxRange(match.range)
            while end < nsText.length {
                let suffix = nsText.substring(from: end)
                let nsSuffix = suffix as NSString
                guard let extra = continuation.firstMatch(in: suffix, range: NSRange(location: 0, length: nsSuffix.length)),
                      let lower = Int(nsSuffix.substring(with: extra.range(at: 1))) else { break }
                let upperRange = extra.range(at: 2)
                let upper = upperRange.location == NSNotFound ? lower : Int(nsSuffix.substring(with: upperRange)) ?? lower
                guard lower > 0, upper >= lower else { break }
                let extraSpan = Span(bookID: currentBook, firstChapter: lastChapter, firstVerse: lower,
                                     lastChapter: lastChapter, lastVerse: upper)
                if !spans.contains(extraSpan) { spans.append(extraSpan) }
                end += NSMaxRange(extra.range)
            }
        }
        return Self(chapter: fallback, spans: spans)
    }

    private static let bookNames: [(name: String, id: String)] = {
        BibleCatalog.books.flatMap { book in
            ([book.name, book.id] + (BibleReferenceParser.abbreviations[book.id] ?? []))
                .map { (name: $0, id: book.id) }
        }.sorted { $0.name.count > $1.name.count }
    }()

    private static let bookPattern: NSRegularExpression? = {
        let names = bookNames.map { NSRegularExpression.escapedPattern(for: $0.name) }.joined(separator: "|")
        return try? NSRegularExpression(pattern: #"\b("# + names + #")\.?\s*$"#, options: .caseInsensitive)
    }()

    private static func explicitBook(atEndOf text: String) -> String? {
        let nsText = text as NSString
        guard let match = bookPattern?.firstMatch(in: text, range: NSRange(location: 0, length: nsText.length)) else { return nil }
        return BibleReferenceParser.bookID(for: nsText.substring(with: match.range(at: 1)))
    }

}

/// Display data is separate from citation parsing. Bible wording always comes from the selected
/// translation's passage or service, never from imported question text.
struct QuestionVerseEvidence {
    let citation: QuestionCitation
    let text: String
    let heading: String

    static func chapterFallback(_ citation: QuestionCitation) -> Self {
        let name = BibleCatalog.book(id: citation.chapter.bookID)?.name ?? citation.chapter.bookID
        return Self(citation: citation, text: "", heading: "Not quite. It's in \(name) \(citation.chapter.chapter).")
    }

    static func resolve(question: ChapterQuestion, passage: ChapterText?, service: any BibleService,
                        translation: BibleTranslation?) -> Self {
        let citation = QuestionCitation.parse(text: question.prompt, bookID: question.bookID, chapter: question.chapter)
        guard !citation.spans.isEmpty else { return chapterFallback(citation) }
        let quotes = citation.spans.flatMap { span -> [String] in
            (span.firstChapter...span.lastChapter).flatMap { chapter -> [String] in
                let text = passage.flatMap { $0.bookID == span.bookID && $0.chapter == chapter ? $0 : nil }
                    ?? service.cachedChapter(bookID: span.bookID, chapter: chapter, translation: translation)
                return text?.verses.filter { span.contains(chapter: chapter, verse: $0.number) }
                    .map { "\($0.number) \($0.text) (\(text?.translation ?? "ASV"))" } ?? []
            }
        }
        return Self(citation: citation, text: quotes.joined(separator: "\n"), heading: "Not quite. Here's where it is:")
    }

    static func load(question: ChapterQuestion, passage: ChapterText?, service: any BibleService,
                     translation: BibleTranslation?) async -> Self {
        let citation = QuestionCitation.parse(text: question.prompt, bookID: question.bookID, chapter: question.chapter)
        guard !citation.spans.isEmpty else { return chapterFallback(citation) }
        var quotes: [String] = []
        var shown: Set<String> = []
        for span in citation.spans {
            for chapter in span.firstChapter...span.lastChapter {
                let text: ChapterText?
                if let passage, passage.bookID == span.bookID && passage.chapter == chapter {
                    text = passage
                } else if let saved = service.cachedChapter(bookID: span.bookID, chapter: chapter, translation: translation) {
                    text = saved
                } else {
                    // Built-in ASV only: displaying a quote never makes a network request.
                    text = try? await service.chapter(bookID: span.bookID, chapter: chapter, translation: .asv)
                }
                for verse in text?.verses ?? [] where span.contains(chapter: chapter, verse: verse.number) {
                    let key = "\(span.bookID).\(chapter).\(verse.number)"
                    if shown.insert(key).inserted { quotes.append("\(verse.number) \(verse.text) (\(text?.translation ?? "ASV"))") }
                }
            }
        }
        return Self(citation: citation, text: quotes.joined(separator: "\n"), heading: "Not quite. Here's where it is:")
    }
}
