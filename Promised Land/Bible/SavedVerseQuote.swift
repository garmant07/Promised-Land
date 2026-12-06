import Foundation

/// Quoting Scripture never starts a network request or stores an extra text snippet.
struct SavedVerseQuote {
    let text: String
    let translation: String

    static func resolve(reference: String, service: any BibleService, translation: BibleTranslation?) -> Self? {
        guard let route = BibleReferenceParser.parse(reference), let number = route.verse else { return nil }
        let selected = translation ?? .asv
        let saved = service.cachedChapter(bookID: route.reference.bookID, chapter: route.reference.chapter, translation: selected)
        let chapter: ChapterText?
        if let saved, saved.translation == selected.abbreviation || saved.translation == "ASV" {
            chapter = saved
        } else {
            chapter = service.cachedChapter(bookID: route.reference.bookID, chapter: route.reference.chapter, translation: .asv)
        }
        guard let chapter, let verse = chapter.verses.first(where: { $0.number == number }) else { return nil }
        return Self(text: verse.text, translation: chapter.translation)
    }
}
