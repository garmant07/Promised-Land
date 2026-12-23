import Foundation
import SwiftData
import SwiftUI

// MARK: - Stored records

@Model
final class ChapterRead {
    var bookID: String
    var chapterNumber: Int
    var date: Date
    /// True once the quick reading check is done (a question, reflection or journal note).
    /// Only checked reads count toward a building's levels; earlier reads count as checked.
    var checked: Bool = true

    init(bookID: String, chapterNumber: Int, date: Date = .now, checked: Bool = true) {
        self.bookID = bookID
        self.chapterNumber = chapterNumber
        self.date = date
        self.checked = checked
    }
}

@Model
final class QuizPass {
    var bookID: String
    var score: Int
    var date: Date
    /// Every attempt is recorded; only passed ones count. (Records from before this field
    /// existed were all passes, so the default is true.)
    var passed: Bool = true

    init(bookID: String, score: Int, passed: Bool = true, date: Date = .now) {
        self.bookID = bookID
        self.score = score
        self.passed = passed
        self.date = date
    }
}

@Model
final class VerseMemorised {
    var bookID: String
    var reference: String
    var date: Date

    init(bookID: String, reference: String, date: Date = .now) {
        self.bookID = bookID
        self.reference = reference
        self.date = date
    }
}

/// A book you've started: opening any of its chapters lays its foundations.
@Model
final class BookStarted {
    var bookID: String
    var date: Date

    init(bookID: String, date: Date = .now) {
        self.bookID = bookID
        self.date = date
    }
}

// MARK: - Derived progress

/// How far a landmark's building has got, from the share of its book's chapters read.
nonisolated enum BuildStage: Int, Comparable, CaseIterable, Sendable {
    case plot = 0        // nothing read: dashed outline under fog
    case foundations     // at least one chapter
    case rising          // at least half: scaffolding
    case complete        // every chapter

    static func < (lhs: BuildStage, rhs: BuildStage) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .plot: "Not started"
        case .foundations: "Foundations laid"
        case .rising: "Rising"
        case .complete: "Complete"
        }
    }
}

/// Extra flourish earned through quizzes and memorising.
nonisolated enum GrowthLevel: Int, Comparable, CaseIterable, Sendable {
    case base = 1        // just reading
    case growing = 2     // quiz passed: trees and decorations
    case flourishing = 3 // verse memorised: flag, glow, people

    static func < (lhs: GrowthLevel, rhs: GrowthLevel) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .base: "Level 1"
        case .growing: "Growing"
        case .flourishing: "Flourishing"
        }
    }
}

/// A read-only snapshot of the player's progress, built from the stored records.
struct GameProgress: Equatable {
    static func == (lhs: GameProgress, rhs: GameProgress) -> Bool {
        lhs.readByBook == rhs.readByBook && lhs.countByChapter == rhs.countByChapter &&
            lhs.lastByChapter == rhs.lastByChapter && lhs.quizzes == rhs.quizzes && lhs.memorised == rhs.memorised &&
            lhs.castByBook == rhs.castByBook && lhs.cycle == rhs.cycle && lhs.started == rhs.started
    }

    private let readByBook: [String: Set<Int>]
    private let latestByBook: [String: Date]
    private let quizzes: Set<String>
    private let memorised: Set<String>
    private let readDates: [Date]
    /// Every read is kept (rereads included): counts and latest date per chapter.
    private let countByChapter: [String: Int]
    private let lastByChapter: [String: Date]
    private let thisYearByChapter: [String: Int]
    private let readsByBook: [String: Int]
    /// The most recent read of all: where the avatar heads after you finish a chapter.
    let latestRead: (bookID: String, chapter: Int, date: Date)?

    /// Crowns cast so far, per book, and which cycle of reading the whole Bible we're in.
    private let castByBook: [String: Int]
    let cycle: Int

    func crownsCast(_ bookID: String) -> Int { castByBook[bookID] ?? 0 }

    /// Books opened (foundations laid), even before any chapter is marked read.
    private let started: Set<String>

    func isStarted(_ bookID: String) -> Bool { started.contains(bookID) || chaptersRead(bookID) > 0 }

    init(reads: [ChapterRead], quizzes: [QuizPass], memorised: [VerseMemorised], castings: [CrownCasting] = [],
         started: [BookStarted] = [], now: Date = .now, dailyRuleStart: Date = DailyReadRule.firstRun) {
        self.started = Set(started.map(\.bookID))
        self.castByBook = castings.reduce(into: [:]) { result, cast in
            for (book, n) in cast.perBook { result[book, default: 0] += n }
        }
        self.cycle = castings.count
        var byBook: [String: Set<Int>] = [:]
        var latest: [String: Date] = [:]
        var counts: [String: Int] = [:], last: [String: Date] = [:], thisYear: [String: Int] = [:], perBook: [String: Int] = [:]
        var newest: (bookID: String, chapter: Int, date: Date)?
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        let countedReads = DailyReadRule.counted(reads, since: dailyRuleStart)
        for read in reads {
            byBook[read.bookID, default: []].insert(read.chapterNumber)
            latest[read.bookID] = max(latest[read.bookID] ?? .distantPast, read.date)
            let key = Self.key(read.bookID, read.chapterNumber)
            last[key] = max(last[key] ?? .distantPast, read.date)
            if read.date >= (newest?.date ?? .distantPast) { newest = (read.bookID, read.chapterNumber, read.date) }
        }
        for read in countedReads {
            let key = Self.key(read.bookID, read.chapterNumber)
            counts[key, default: 0] += 1
            if calendar.component(.year, from: read.date) == year { thisYear[key, default: 0] += 1 }
            perBook[read.bookID, default: 0] += 1
        }
        self.latestRead = newest
        self.readByBook = byBook
        self.latestByBook = latest
        self.countByChapter = counts
        self.lastByChapter = last
        self.thisYearByChapter = thisYear
        self.readsByBook = perBook
        self.quizzes = Set(quizzes.filter(\.passed).map(\.bookID))
        self.memorised = Set(memorised.map(\.bookID))
        self.readDates = reads.map(\.date)
    }

    static let empty = GameProgress(reads: [], quizzes: [], memorised: [])

    private static func key(_ bookID: String, _ chapter: Int) -> String { "\(bookID)#\(chapter)" }

    // MARK: Rereads & history

    /// How many times a chapter has been read (rereads count).
    func readCount(_ bookID: String, chapter: Int) -> Int { countByChapter[Self.key(bookID, chapter)] ?? 0 }
    func lastRead(_ bookID: String, chapter: Int) -> Date? { lastByChapter[Self.key(bookID, chapter)] }
    func readsThisYear(_ bookID: String, chapter: Int) -> Int { thisYearByChapter[Self.key(bookID, chapter)] ?? 0 }

    /// Every read this calendar year, rereads included.
    var totalReadsThisYear: Int { thisYearByChapter.values.reduce(0, +) }
    /// Distinct chapters read at least once this year.
    var chaptersReadThisYear: Int { thisYearByChapter.count }
    var totalReads: Int { countByChapter.values.reduce(0, +) }
    /// Reads beyond the first of each chapter.
    var rereads: Int { totalReads - countByChapter.count }
    var overallFraction: Double { Double(totalChaptersRead) / Double(max(1, totalChapters)) }

    /// Books ordered by how many reads they've had.
    var mostReadBooks: [(book: Book, reads: Int)] {
        readsByBook.compactMap { id, n in BibleCatalog.book(id: id).map { ($0, n) } }
            .sorted { ($0.reads, $1.book.id) > ($1.reads, $0.book.id) }
    }

    // MARK: Books

    func isRead(_ bookID: String, chapter: Int) -> Bool {
        readByBook[bookID]?.contains(chapter) ?? false
    }

    func chaptersRead(_ bookID: String) -> Int {
        guard let book = BibleCatalog.book(id: bookID), let read = readByBook[bookID] else { return 0 }
        return read.filter { book.chapterNumbers.contains($0) }.count
    }

    func fraction(_ bookID: String) -> Double {
        guard let book = BibleCatalog.book(id: bookID) else { return 0 }
        return Double(chaptersRead(bookID)) / Double(book.chapterCount)
    }

    func stage(of bookID: String) -> BuildStage {
        guard let book = BibleCatalog.book(id: bookID) else { return .plot }
        let read = chaptersRead(bookID)
        if read == 0 { return started.contains(bookID) ? .foundations : .plot }
        if read >= book.chapterCount { return .complete }
        return read * 2 >= book.chapterCount ? .rising : .foundations
    }

    func level(of bookID: String) -> GrowthLevel {
        guard quizzes.contains(bookID) else { return .base }
        return memorised.contains(bookID) ? .flourishing : .growing
    }

    func hasPassedQuiz(_ bookID: String) -> Bool { quizzes.contains(bookID) }
    func hasMemorised(_ bookID: String) -> Bool { memorised.contains(bookID) }

    // MARK: World

    /// The book most recently read from — the camera's "recentre" target.
    var newestBookID: String? {
        latestByBook.max { $0.value < $1.value }?.key
    }

    var completedCount: Int { WorldData.landmarks.filter { stage(of: $0.bookID) == .complete }.count }
    var startedCount: Int { WorldData.landmarks.filter { stage(of: $0.bookID) > .plot }.count }

    /// Consecutive days of reading, ending today or yesterday.
    var streak: Int { Streak.days(from: readDates) }

    var totalChaptersRead: Int { BibleCatalog.books.reduce(0) { $0 + chaptersRead($1.id) } }
    var totalChapters: Int { BibleCatalog.totalChapters }
}

/// Convenience reader for views that need the current progress. Every view shares one snapshot
/// (`GameProgressCache`), built only when the stored records change, so reading `progress` in a
/// list row or a chapter cell costs nothing.
@propertyWrapper
struct ProgressQuery: DynamicProperty {
    @Query private var reads: [ChapterRead]
    @Query private var quizzes: [QuizPass]
    @Query private var memorised: [VerseMemorised]
    @Query private var castings: [CrownCasting]
    @Query private var started: [BookStarted]
    @Environment(\.modelContext) private var context

    init() {}

    var wrappedValue: GameProgress {
        GameProgressCache.shared.progress(context: context, counts: [reads.count, quizzes.count, memorised.count, castings.count, started.count]) {
            GameProgress(reads: reads, quizzes: quizzes, memorised: memorised, castings: castings, started: started)
        }
    }
}

/// The one `GameProgress` snapshot every view reads. Building it walks every stored read (slow
/// through SwiftData with a long history), so it's rebuilt only when something changed: a save,
/// a record added or removed, a new day (streaks and "this year"), or a different store.
@MainActor
final class GameProgressCache {
    static let shared = GameProgressCache()

    private struct Key: Equatable {
        let context: ObjectIdentifier
        let saves: Int
        let counts: [Int]
        let day: Date
    }

    private var key: Key?
    private var value = GameProgress.empty
    /// Saves seen so far (any SwiftData save changes what progress could say).
    private var saves = 0
    private var observer: (any NSObjectProtocol)?
    #if DEBUG
    private(set) var builds = 0
    #endif

    init() {
        observer = NotificationCenter.default.addObserver(forName: ModelContext.didSave, object: nil, queue: nil) { _ in
            if Thread.isMainThread {
                MainActor.assumeIsolated { GameProgressCache.shared.invalidate() }
            } else {
                DispatchQueue.main.async { GameProgressCache.shared.invalidate() }
            }
        }
    }

    /// Something was saved: the next read builds a fresh snapshot.
    func invalidate() { saves += 1 }

    func progress(context: ModelContext, counts: [Int], now: Date = .now, build: () -> GameProgress) -> GameProgress {
        let key = Key(context: ObjectIdentifier(context), saves: saves, counts: counts, day: Calendar.current.startOfDay(for: now))
        if key == self.key { return value }
        value = build()
        self.key = key
        #if DEBUG
        if PerfProbe.enabled { builds += 1 }
        #endif
        return value
    }
}

// MARK: - Writing helpers

extension ModelContext {
    /// Records one read of a chapter. Every read is kept, so rereads count.
    /// Records a read. From the reader it starts unchecked, until the quick check is done.
    func recordRead(_ bookID: String, _ chapter: Int, date: Date = .now, checked: Bool = true) {
        insert(ChapterRead(bookID: bookID, chapterNumber: chapter, date: date, checked: checked))
        try? save()
        WidgetSnapshotWriter.shared.schedule(self)
    }

    /// Marks the most recent unchecked read of a chapter as checked (the quick check is done).
    func markLatestChecked(_ bookID: String, _ chapter: Int) {
        var descriptor = FetchDescriptor<ChapterRead>(
            predicate: #Predicate { $0.bookID == bookID && $0.chapterNumber == chapter && !$0.checked },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        if let latest = try? fetch(descriptor).first { latest.checked = true }
        try? save()
    }

    /// Lays a book's foundations the first time any of its chapters is opened.
    func recordBookStarted(_ bookID: String, date: Date = .now) {
        let existing = (try? fetch(FetchDescriptor<BookStarted>(predicate: #Predicate { $0.bookID == bookID }))) ?? []
        guard existing.isEmpty else { return }
        insert(BookStarted(bookID: bookID, date: date))
        try? save()
    }

    /// Removes the most recent read of a chapter (an "undo").
    func undoLastRead(_ bookID: String, _ chapter: Int) {
        var descriptor = FetchDescriptor<ChapterRead>(
            predicate: #Predicate { $0.bookID == bookID && $0.chapterNumber == chapter },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        if let latest = try? fetch(descriptor).first { delete(latest) }
        try? save()
        WidgetSnapshotWriter.shared.schedule(self)
    }

    func resetAllProgress() {
        try? delete(model: ChapterRead.self)
        try? delete(model: QuizPass.self)
        try? delete(model: VerseMemorised.self)
        try? delete(model: CrownCasting.self)
        try? delete(model: BookStarted.self)
        try? save()
        WidgetSnapshotWriter.shared.reset()
    }

    /// Records a quiz attempt (passed or not). Every attempt is kept; levels count passes.
    func recordQuizAttempt(_ bookID: String, score: Int, passed: Bool, date: Date = .now) {
        insert(QuizPass(bookID: bookID, score: score, passed: passed, date: date))
        try? save()
    }

    func recordMemorised(_ bookID: String, reference: String) {
        let existing = (try? fetch(FetchDescriptor<VerseMemorised>(
            predicate: #Predicate { $0.bookID == bookID }
        ))) ?? []
        if existing.isEmpty { insert(VerseMemorised(bookID: bookID, reference: reference)) }
        try? save()
    }
}
