import SwiftUI
import SwiftData

/// The verses picked by tapping, for the open chapter. Kept in order, one entry per verse.
/// It clears on Done, on a new chapter, book or translation, and when the reader closes;
/// scrolling and hiding the bars keep it.
struct VerseSelection: Equatable {
    private(set) var verses: [Int] = []

    var isEmpty: Bool { verses.isEmpty }
    var count: Int { verses.count }
    func contains(_ verse: Int) -> Bool { verses.contains(verse) }

    /// Selects the verse, or deselects it if it was selected. Returns true when it is now selected.
    @discardableResult
    mutating func toggle(_ verse: Int) -> Bool {
        if let index = verses.firstIndex(of: verse) {
            verses.remove(at: index)
            return false
        }
        verses.insert(verse, at: verses.firstIndex { $0 > verse } ?? verses.endIndex)
        return true
    }

    mutating func clear() { verses.removeAll() }

    /// Blocks of neighbouring verses: [3, 4, 5, 8] is 3...5 and 8...8.
    var runs: [ClosedRange<Int>] {
        var result: [ClosedRange<Int>] = []
        for verse in verses {
            if let last = result.last, last.upperBound + 1 == verse {
                result[result.count - 1] = last.lowerBound...verse
            } else {
                result.append(verse...verse)
            }
        }
        return result
    }

    /// "Genesis 1:3", "Genesis 1:3–5", "Genesis 1:3, 5", "Genesis 1:3–5, 8".
    func reference(bookID: String, bookName: String, chapter: Int) -> String {
        VerseQuote.reference(bookID: bookID, bookName: bookName, chapter: chapter, runs: runs)
    }

    /// "1 verse selected" / "3 verses selected".
    var countText: String { count == 1 ? "1 verse selected" : "\(count) verses selected" }

    /// The selected verses' words, in order: neighbours joined with a space, gaps marked " … ".
    func quoteText(from chapterVerses: [Verse]) -> String {
        runs.map { run in
            chapterVerses.filter { run.contains($0.number) }.map { VerseQuote.clean($0.text) }.joined(separator: " ")
        }
        .filter { !$0.isEmpty }
        .joined(separator: " … ")
    }

    /// Holds use chapter verse text, exactly like the action bar; rows only identify the verse.
    func holdTarget(verse: Int, book: Book, text: ChapterText) -> (target: VerseActionTarget, clearsSelection: Bool)? {
        if contains(verse) {
            guard let target = target(book: book, text: text) else { return nil }
            return (target, true)
        }
        var single = VerseSelection()
        single.toggle(verse)
        guard var target = single.target(book: book, text: text) else { return nil }
        target.lastVerse = nil
        return (target, false)
    }

    /// What Copy, Share and Note act on, for the selected verses of this chapter.
    func target(book: Book, text: ChapterText) -> VerseActionTarget? {
        guard let first = verses.first, let last = verses.last else { return nil }
        let words = quoteText(from: text.verses)
        guard !words.isEmpty else { return nil }
        return VerseActionTarget(verse: first, text: words,
                                 reference: reference(bookID: book.id, bookName: book.name, chapter: text.chapter),
                                 translation: text.translation, rect: nil, lastVerse: last,
                                 verseRuns: runs.map { $0.lowerBound == $0.upperBound ? "\($0.lowerBound)" : "\($0.lowerBound)-\($0.upperBound)" }.joined(separator: ","))
    }
}

extension VerseQuote {
    /// "Genesis 1:3–5, 8". A run of one verse is just the number; a longer run uses an en dash.
    static func reference(bookID: String, bookName: String, chapter: Int, runs: [ClosedRange<Int>]) -> String {
        let parts = runs.map { $0.lowerBound == $0.upperBound ? "\($0.lowerBound)" : "\($0.lowerBound)–\($0.upperBound)" }
        return "\(bookID == "psalms" ? "Psalm" : bookName) \(chapter):\(parts.joined(separator: ", "))"
    }
}

extension HighlightStore {
    /// Tap a colour with several verses selected. If every one already shows that colour it is removed
    /// from all of them; otherwise every selected verse gets it. Returns the colours now showing.
    @discardableResult
    static func apply(in context: ModelContext, bookID: String, chapter: Int, verses: [Int], colorHex: String,
                      translation: String, everyTranslation: Bool, now: Date = .now) throws -> [Int: String] {
        let colour = HighlightPalette.normalized(colorHex)
        var showing = visible(records(in: context, bookID: bookID, chapter: chapter), translation: translation,
                              everyTranslation: everyTranslation)
        let allHaveIt = !verses.isEmpty && verses.allSatisfy { showing[$0] == colour }
        for verse in verses where allHaveIt || showing[verse] != colour {
            showing = try toggle(in: context, bookID: bookID, chapter: chapter, verse: verse, colorHex: colour,
                                 translation: translation, everyTranslation: everyTranslation, now: now)
        }
        return showing
    }
}
