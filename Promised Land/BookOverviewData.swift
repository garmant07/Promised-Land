import Foundation

struct BookOverviewDocument: Decodable {
    let source: String
    let books: [BookOverview]
}

struct BookOverview: Decodable, Identifiable, ReviewableContent {
    struct VerseReference: Decodable, Equatable {
        let book: String
        let ref: String

        var chapterAndVerse: (chapter: Int, verse: Int)? {
            let components = ref.split(separator: ":")
            guard components.count == 2,
                  let chapter = Int(components[0]),
                  let verse = Int(components[1].split(whereSeparator: { $0 == "–" || $0 == "-" }).first ?? "") else { return nil }
            return (chapter, verse)
        }
    }

    struct Part: Decodable, Equatable {
        let chapters: String
        let title: String
        let detail: String
    }

    let id: String
    let usfm: String
    let name: String
    let section: String
    let about: String
    let writtenBy: String
    let writtenTo: String
    let covers: String
    let lookFor: String
    let verse: VerseReference
    let parts: [Part]
    let reviewed: Bool

    var reference: String { "\(name) \(verse.ref)" }
    var source: String { "Content/BookOverviews.json" }

    var cards: [String] { [writtenBy, writtenTo, covers, lookFor] }
}

enum BookOverviewStore {
    static let document: BookOverviewDocument = {
        guard let url = Bundle.main.url(forResource: "BookOverviews", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let document = try? JSONDecoder().decode(BookOverviewDocument.self, from: data) else {
            assertionFailure("BookOverviews.json is missing or unreadable")
            return BookOverviewDocument(source: "", books: [])
        }
        return document
    }()

    static func overview(for bookID: String) -> BookOverview? {
        document.books.first { $0.id == bookID }
    }
}

enum BookContinueRule {
    static func chapter(chapterCount: Int, readChapters: Set<Int>) -> Int {
        guard chapterCount > 0 else { return 1 }
        guard let lastRead = readChapters.filter({ (1...chapterCount).contains($0) }).max() else { return 1 }
        if lastRead < chapterCount { return lastRead + 1 }
        return (1...chapterCount).first { !readChapters.contains($0) } ?? chapterCount
    }
}

enum LibraryBookFilter: String, CaseIterable, Identifiable {
    case all = "All books"
    case inProgress = "In progress"
    case readAgain = "Read again"

    var id: Self { self }

    func includes(book: Book, readChapters: Set<Int>) -> Bool {
        switch self {
        case .all:
            true
        case .inProgress:
            !readChapters.isEmpty && readChapters.count < book.chapterCount
        case .readAgain:
            readChapters.count >= book.chapterCount
        }
    }
}

nonisolated enum ReaderResumeRule {
    static func welcomeVerse(savedVerse: Int?, lastVerse: Int, openedAtVerse: Int?) -> Int? {
        guard openedAtVerse == nil, let savedVerse, savedVerse > 1, savedVerse < lastVerse else { return nil }
        return savedVerse
    }
}

enum ReaderResumeStore {
    private static let prefix = "reader.resume."
    static let defaults: UserDefaults = {
        if AppPreferences.isUITest { return AppPreferences.defaults }
        guard let store = UserDefaults(suiteName: "PromisedLand.ReaderPosition") else {
            preconditionFailure("Cannot open reader position preferences")
        }
        migrate(from: AppPreferences.defaults, to: store)
        return store
    }()

    /// Copy once without publishing a standard-defaults change or deleting the old positions.
    static func migrate(from legacy: UserDefaults, to store: UserDefaults) {
        let marker = "migration.standardPositionsCopied"
        guard !store.bool(forKey: marker) else { return }
        for (key, value) in legacy.dictionaryRepresentation() where key.hasPrefix(prefix) {
            if store.object(forKey: key) == nil { store.set(value, forKey: key) }
        }
        store.set(true, forKey: marker)
    }

    static func verse(bookID: String, chapter: Int, defaults: UserDefaults? = nil) -> Int? {
        let defaults = defaults ?? Self.defaults
        let value = defaults.integer(forKey: key(bookID: bookID, chapter: chapter))
        return value > 0 ? value : nil
    }

    static func save(verse: Int, bookID: String, chapter: Int, defaults: UserDefaults? = nil) {
        let defaults = defaults ?? Self.defaults
        defaults.set(max(1, verse), forKey: key(bookID: bookID, chapter: chapter))
    }

    static func clear(bookID: String, chapter: Int, defaults: UserDefaults? = nil) {
        let defaults = defaults ?? Self.defaults
        defaults.removeObject(forKey: key(bookID: bookID, chapter: chapter))
    }

    private static func key(bookID: String, chapter: Int) -> String {
        "\(prefix)\(bookID).\(chapter)"
    }
}
