import SwiftUI

/// The cutoff is an instant, never midnight. Legacy records retain every unit of credit.
struct DailyReadRule {
    static let key = "reading.dailyRuleFirstRun"
    @AppStorage(key) private var firstRunSeconds = 0.0

    init(store: UserDefaults = AppPreferences.defaults) {
        _firstRunSeconds = AppStorage(wrappedValue: 0, Self.key, store: store)
    }

    static var firstRun: Date { storedStart(in: AppPreferences.defaults) }

    static func storedStart(in store: UserDefaults) -> Date {
        let stored = DailyReadRule(store: store).firstRunSeconds
        return stored == 0 ? .distantFuture : Date(timeIntervalSince1970: stored)
    }

    static func start(now: Date = .now, store: UserDefaults = AppPreferences.defaults) {
        let storage = DailyReadRule(store: store)
        if storage.firstRunSeconds == 0 { storage.firstRunSeconds = now.timeIntervalSince1970 }
    }

    /// Callers supply their existing eligible set (checked only, or all reads).
    /// Keep all legacy reads and the earliest new read per chapter/local day.
    static func counted<T>(_ reads: [T], since cutoff: Date = firstRun, calendar: Calendar = .current,
                           book: (T) -> String, chapter: (T) -> Int, date: (T) -> Date) -> [T] {
        var days: [String: Set<Date>] = [:]
        return reads.sorted { date($0) < date($1) }.filter { read in
            guard date(read) >= cutoff else { return true }
            let key = "\(book(read))#\(chapter(read))"
            return days[key, default: []].insert(calendar.startOfDay(for: date(read))).inserted
        }
    }

    static func counted(_ reads: [ChapterRead], since cutoff: Date = firstRun,
                        calendar: Calendar = .current) -> [ChapterRead] {
        counted(reads, since: cutoff, calendar: calendar, book: { $0.bookID },
                chapter: { $0.chapterNumber }, date: { $0.date })
    }
}
