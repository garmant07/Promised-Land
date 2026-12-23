import Foundation

nonisolated enum StreakMath {
    /// Consecutive days with at least one chapter read, ending today — or yesterday,
    /// so the streak doesn't look broken before the user has read today.
    static func days(from dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        let today = calendar.startOfDay(for: now)
        guard var day = days.contains(today) ? today : calendar.date(byAdding: .day, value: -1, to: today),
              days.contains(day) else { return 0 }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }
}
