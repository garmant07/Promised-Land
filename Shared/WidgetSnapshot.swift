import Foundation

/// Only these fields leave the app container. No model objects or personal notes.
nonisolated struct WidgetSnapshot: Codable, Equatable, Sendable {
    struct Reading: Codable, Equatable, Sendable {
        enum Kind: String, Codable, Sendable { case continuing, suggested }
        let bookID: String
        let chapter: Int
        let title: String
        let kind: Kind
        let read: Int
        let total: Int
        let minutes: Int?
    }

    struct Verse: Codable, Equatable, Sendable {
        let day: String
        let bookID: String
        let chapter: Int
        let reference: String
        let text: String
        let translation: String
    }

    static let currentVersion = 1
    var version = currentVersion
    let readingDays: [String]
    let reading: Reading?
    let theme: String
    let verses: [Verse]

    static var groupURL: URL? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "PLAppGroup") as? String,
              group.hasPrefix("group.") else { return nil }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
    }

    static var fileURL: URL? { groupURL?.appending(path: "WidgetSnapshot.json") }

    static func load(from url: URL?) -> Self? {
        guard let url, let data = try? Data(contentsOf: url),
              let value = try? JSONDecoder().decode(Self.self, from: data),
              value.version == currentVersion else { return nil }
        return value
    }

    // Use the local time zone, even when the user's display calendar isn't Gregorian.
    static func calendar(in zone: TimeZone = .current) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar
    }

    static func key(_ date: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func days(_ dates: [Date], now: Date, calendar: Calendar) -> [String] {
        let today = calendar.startOfDay(for: now)
        guard let first = calendar.date(byAdding: .day, value: -399, to: today) else { return [] }
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        return days.filter { first...today ~= $0 }.sorted().map { key($0, calendar: calendar) }
    }

    func streak(at date: Date, calendar: Calendar) -> Int {
        let dates = readingDays.compactMap { key -> Date? in
            let parts = key.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3 else { return nil }
            return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
        }
        return StreakMath.days(from: dates, now: date, calendar: calendar)
    }

    static func timelineDates(now: Date, calendar: Calendar) -> [Date] {
        [now] + [1, 2].compactMap {
            calendar.date(byAdding: .day, value: $0, to: calendar.startOfDay(for: now))
        }
    }
}
