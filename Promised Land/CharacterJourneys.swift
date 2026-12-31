import Foundation

// Character journeys: each follows one biblical character's story. Completing one (reading
// every required chapter) unlocks that character. Progress is worked out from every read
// ever recorded, so past reading counts.
//
// The journeys live in JSON files (Content/Journeys/<id>.json, with an identical copy in the app
// as Journeys/journey_<id>.json), decoded once at launch by `JourneyStore`.
//
// CONTENT RULE: every journey and stop is unreviewed (`reviewed: false`) until checked by a
// person. "What happened" follows the ASV text, with verse references. "What it may have
// looked like" is only filled where the text itself describes the scene; "why it matters" is
// left empty for review (see REVIEW.md). Release builds hide unreviewed text but keep the
// journeys working with plain wording.

/// A run of chapters in one book.
nonisolated struct ChapterSpan: Hashable, Sendable {
    let bookID: String
    let chapters: ClosedRange<Int>

    init(_ bookID: String, _ chapters: ClosedRange<Int>) { self.bookID = bookID; self.chapters = chapters }
    init(_ bookID: String, _ chapter: Int) { self.init(bookID, chapter...chapter) }
}

// MARK: - Optional history fields
// Stage 43 added room for these; Stage 44 shows the Meet cards, context and notes. Dates on the map and letters come later.

/// When a stop happened, e.g. "c. AD 50".
nonisolated struct JourneyDate: Hashable, Sendable, Codable {
    let label: String
    let approx: Bool
    /// The highlighted note at the top of a stop sheet, e.g. "The one fixed date…". Optional in the file.
    var note: String? = nil
}

/// A short book or article that a journey's facts rest on. `id` is only meaningful inside its own file.
nonisolated struct JourneySource: Hashable, Sendable, Codable {
    let id: String
    let author: String
    let degree: String
    let title: String
    let publisher: String
    let year: String
    let pages: String
}

/// One card on the character's Meet screen (at most three per journey).
nonisolated struct JourneyBiographyCard: Hashable, Sendable, Codable {
    let title: String
    let text: String
    /// Bible references shown under the card, e.g. "Acts 22:3". References only, never Bible wording. Optional in the file.
    var references: [String] = []
    let sourceIDs: [String]
}

extension JourneyBiographyCard {
    private enum CodingKeys: String, CodingKey { case title, text, references, sourceIDs }

    /// `references` may be missing in a file; it then reads as empty.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decode(String.self, forKey: .title)
        text = try c.decode(String.self, forKey: .text)
        references = try c.decodeIfPresent([String].self, forKey: .references) ?? []
        sourceIDs = try c.decode([String].self, forKey: .sourceIDs)
    }
}

/// Background for a stop: political, cultural or spiritual.
nonisolated struct JourneyContextItem: Hashable, Sendable, Codable {
    enum Kind: String, Sendable, Codable { case political, cultural, spiritual }
    let kind: Kind
    let text: String
    let sourceIDs: [String]
}

/// A note where scholars disagree.
nonisolated struct JourneyScholarsNote: Hashable, Sendable, Codable {
    let text: String
    let sourceIDs: [String]
}

/// The encouragement that goes with a letter stop. It only ever appears inside a `JourneyLetter`.
nonisolated struct JourneyEncouragement: Hashable, Sendable, Codable {
    let title: String
    let text: String
    let question: String
    let prayer: String
    let references: [String]
}

/// A stop about letters in the New Testament.
nonisolated struct JourneyLetter: Hashable, Sendable, Codable {
    let books: [String]
    let title: String
    let story: String
    let encouragement: JourneyEncouragement?
}

struct JourneyStopData: Identifiable, Hashable, ReviewableContent {
    let id: String
    let title: String
    /// Where it happened.
    let place: String
    /// What sort of place it was.
    var placeType = ""
    let spans: [ChapterSpan]
    let happened: String
    var lookedLike = ""
    /// TODO(review): left empty until a reviewed source is chosen.
    var whyItMatters = ""
    let reference: String
    var source = "ASV"
    var reviewed = false
    // New in Stage 43; empty for now and not shown yet.
    var date: JourneyDate?
    var context: [JourneyContextItem] = []
    var scholarsDiffer: JourneyScholarsNote?
    var letter: JourneyLetter?
    var sourceIDs: [String] = []
}

struct CharacterJourney: Identifiable, Hashable, ReviewableContent {
    let id: String
    /// Matches the char_ asset.
    let characterId: String
    let title: String
    let subtitle: String
    let rarity: Rarity
    let required: [ChapterSpan]
    let stops: [JourneyStopData]
    /// Said when the character is unlocked (ASV quotation).
    let unlockLine: String
    let unlockReference: String
    let reference: String
    let source: String
    var note = ""
    var reviewed = false
    /// Tie-break when two journeys need the same number of chapters. Fixed in the file so the order can't drift.
    var order = 0
    // New in Stage 43; empty for now and not shown yet.
    var biography: [JourneyBiographyCard] = []
    var sources: [JourneySource] = []

    var name: String { title.replacingOccurrences(of: "'s journey", with: "") }

    /// The Meet cards this build may show: none unless the journey is reviewed (or this is a Debug build).
    func meetCards(showsDrafts: Bool = ContentGate.showsDrafts) -> [JourneyBiographyCard] {
        reviewed || showsDrafts ? biography : []
    }

    /// The sources a card or stop cites, in the order cited. An ID that can't be found is skipped
    /// (the file tests make sure none ships).
    func sources(for ids: [String]) -> [JourneySource] {
        var seen: Set<String> = []
        return ids.compactMap { id in
            guard seen.insert(id).inserted else { return nil }
            return sources.first { $0.id == id }
        }
    }

    /// Every chapter the journey needs, in order.
    var requiredChapters: [(book: String, chapter: Int)] {
        var seen: Set<String> = []
        var out: [(book: String, chapter: Int)] = []
        for span in required {
            for ch in span.chapters where seen.insert("\(span.bookID)#\(ch)").inserted { out.append((span.bookID, ch)) }
        }
        return out
    }

    /// Books whose plots the character strolls around (in order of the journey).
    var homeBooks: [String] {
        var out: [String] = []
        for span in required where !out.contains(span.bookID) { out.append(span.bookID) }
        return out
    }
}

enum CharacterJourneys {
    static func journey(id: String) -> CharacterJourney? { all.first { $0.id == id } }

    /// Shortest first (by chapters needed; ties keep the `order` written in each file).
    static let all: [CharacterJourney] = JourneyStore.journeys
        .sorted { ($0.requiredChapters.count, $0.order) < ($1.requiredChapters.count, $1.order) }
}

// MARK: - Files

/// A span as written in a file. Leave out `from` and `to` for a whole book, or give both (inclusive).
struct JourneySpanFile: Decodable {
    let book: String
    let from: Int?
    let to: Int?

    /// Nil if the book is unknown, only one bound is given, or the range is empty or outside the book.
    func chapterSpan() -> ChapterSpan? {
        guard let count = BibleCatalog.book(id: book)?.chapterCount else { return nil }
        switch (from, to) {
        case (nil, nil): return ChapterSpan(book, 1...count)
        case let (from?, to?) where from >= 1 && from <= to && to <= count: return ChapterSpan(book, from...to)
        default: return nil
        }
    }
}

struct JourneyStopFile: Decodable {
    let id: String
    let title: String
    let place: String
    let placeType: String
    let date: JourneyDate?
    let reference: String
    let spans: [JourneySpanFile]
    let happened: String
    let lookedLike: String
    let whyItMatters: String
    let context: [JourneyContextItem]
    let scholarsDiffer: JourneyScholarsNote?
    let letter: JourneyLetter?
    let source: String
    let sourceIDs: [String]
    let reviewed: Bool
}

struct JourneyFile: Decodable {
    let schemaVersion: Int
    let id: String
    let characterId: String
    let order: Int
    let title: String
    let subtitle: String
    let rarity: String
    let reference: String
    let source: String
    let reviewed: Bool
    let note: String
    let unlockLine: String
    let unlockReference: String
    let required: [JourneySpanFile]
    let biography: [JourneyBiographyCard]
    let sources: [JourneySource]
    let stops: [JourneyStopFile]
}

enum JourneyFileError: Error, Equatable {
    case unsupportedSchema(Int)
    case unknownRarity(String)
    case badSpan(journey: String)
}

/// Loads the journey files once. A missing or unreadable file is a programmer error, as in `BookOverviewStore`;
/// the tests make sure that never ships.
enum JourneyStore {
    static let supportedSchemaVersion = 1

    /// One file per journey. Each is `Content/Journeys/<id>.json`, bundled as `journey_<id>.json`.
    static let journeyIDs = ["ruth", "jonah", "samson", "mary", "daniel", "sarah", "abraham", "solomon",
                             "david", "john", "paul", "moses", "jesus"]

    static func resourceName(for id: String) -> String { "journey_\(id)" }

    static func url(for id: String) -> URL? {
        Bundle.main.url(forResource: resourceName(for: id), withExtension: "json")
    }

    static let journeys: [CharacterJourney] = journeyIDs.compactMap { id in
        guard let url = url(for: id), let data = try? Data(contentsOf: url),
              let journey = try? journey(from: data), journey.id == id else {
            assertionFailure("Journey file \(resourceName(for: id)).json is missing or unreadable")
            return nil
        }
        return journey
    }

    static func journey(from data: Data) throws -> CharacterJourney {
        try journey(from: JSONDecoder().decode(JourneyFile.self, from: data))
    }

    static func journey(from file: JourneyFile) throws -> CharacterJourney {
        guard file.schemaVersion == supportedSchemaVersion else { throw JourneyFileError.unsupportedSchema(file.schemaVersion) }
        guard let rarity = Rarity(rawValue: file.rarity) else { throw JourneyFileError.unknownRarity(file.rarity) }
        func spans(_ files: [JourneySpanFile]) throws -> [ChapterSpan] {
            try files.map { file2 in
                guard let span = file2.chapterSpan() else { throw JourneyFileError.badSpan(journey: file.id) }
                return span
            }
        }
        let stops = try file.stops.map { stop in
            JourneyStopData(id: stop.id, title: stop.title, place: stop.place, placeType: stop.placeType,
                            spans: try spans(stop.spans), happened: stop.happened, lookedLike: stop.lookedLike,
                            whyItMatters: stop.whyItMatters, reference: stop.reference, source: stop.source,
                            reviewed: stop.reviewed, date: stop.date, context: stop.context,
                            scholarsDiffer: stop.scholarsDiffer, letter: stop.letter, sourceIDs: stop.sourceIDs)
        }
        return CharacterJourney(id: file.id, characterId: file.characterId, title: file.title, subtitle: file.subtitle,
                                rarity: rarity, required: try spans(file.required), stops: stops,
                                unlockLine: file.unlockLine, unlockReference: file.unlockReference,
                                reference: file.reference, source: file.source, note: file.note,
                                reviewed: file.reviewed, order: file.order,
                                biography: file.biography, sources: file.sources)
    }
}

// MARK: - Progress

/// How far along a journey is, worked out from every read ever recorded.
struct JourneyProgress: Equatable {
    let read: Int
    let required: Int
    /// Stops whose every chapter is read.
    let completedStops: Set<String>
    /// The first stop not yet complete.
    let nextStop: JourneyStopData?
    /// The first unread required chapter.
    let nextChapter: ChapterRef?

    var isComplete: Bool { read >= required }
    var fraction: Double { required == 0 ? 0 : Double(read) / Double(required) }

    static func make(_ journey: CharacterJourney, isRead: (String, Int) -> Bool) -> JourneyProgress {
        let chapters = journey.requiredChapters
        let read = chapters.filter { isRead($0.book, $0.chapter) }.count
        var done: Set<String> = []
        for stop in journey.stops where stop.spans.allSatisfy({ s in s.chapters.allSatisfy { isRead(s.bookID, $0) } }) {
            done.insert(stop.id)
        }
        let next = journey.stops.first { !done.contains($0.id) }
        let firstUnread = (next.map { stop in stop.spans.flatMap { s in s.chapters.map { (s.bookID, $0) } } } ?? [])
            .first { !isRead($0.0, $0.1) } ?? chapters.first { !isRead($0.book, $0.chapter) }.map { ($0.book, $0.chapter) }
        return JourneyProgress(read: read, required: chapters.count, completedStops: done, nextStop: next,
                               nextChapter: firstUnread.map { ChapterRef(bookID: $0.0, chapter: $0.1) })
    }
}

extension GameProgress {
    func journeyProgress(_ journey: CharacterJourney) -> JourneyProgress {
        JourneyProgress.make(journey) { isRead($0, chapter: $1) }
    }

    /// Characters whose journeys are complete.
    var unlockedJourneys: [CharacterJourney] {
        CharacterJourneys.all.filter { journeyProgress($0).isComplete }
    }
}
