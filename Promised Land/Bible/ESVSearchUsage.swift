#if DEBUG
import Foundation
import Observation

/// The existing Developer usage overlay also shows ESV search calls against its daily quota.
/// Stores counts only; queries and verse text are never saved.
@MainActor @Observable
final class ESVSearchUsage {
    static let shared = ESVSearchUsage()
    static let dailyLimit = 5_000
    private(set) var calls: Int
    private var day: String
    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = AppPreferences.defaults, key: String = "bible.esvSearchUsage", now: Date = .now) {
        self.defaults = defaults
        self.key = key
        let today = Self.day(now)
        day = today
        calls = defaults.string(forKey: key + ".day") == today ? defaults.integer(forKey: key + ".count") : 0
    }

    func record(_ now: Date = .now) {
        let today = Self.day(now)
        if today != day { day = today; calls = 0 }
        calls += 1
        defaults.set(day, forKey: key + ".day")
        defaults.set(calls, forKey: key + ".count")
    }

    private static func day(_ date: Date) -> String {
        let components = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return "\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
    }
}
#endif
