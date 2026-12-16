import Foundation
import Testing
@testable import Promised_Land

@MainActor
struct HapticsTests {
    private final class FakePlayer: Haptics.Player {
        var played: [Haptics.Feel] = []
        var delays: [TimeInterval] = []
        func play(_ feel: Haptics.Feel, startDelay: TimeInterval) {
            played.append(feel)
            delays.append(startDelay)
        }
    }

    private let events: [Haptics.Event] = [
        .selection, .confirm, .holdTick(progress: 0.5), .holdComplete,
        .answerRight, .answerMissed, .place, .streakKept, .deleteConfirmed
    ] + Haptics.Celebration.allCases.map { .celebrate($0) }

    @Test("Haptics default on; off blocks every event including celebrations")
    func enabledGate() throws {
        let name = "HapticsTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let player = FakePlayer()
        #expect(Haptics.isEnabled(in: defaults))
        Haptics.play(.confirm, defaults: defaults, player: player)
        #expect(player.played == [.light])
        player.played = []
        defaults.set(false, forKey: Haptics.settingsKey)
        for event in events {
            Haptics.play(event, startDelay: 0.3, defaults: defaults, player: player)
        }
        #expect(player.played.isEmpty)
        defaults.set(true, forKey: Haptics.settingsKey)
        Haptics.play(.answerMissed, defaults: defaults, player: player)
        #expect(player.played == [.soft])
    }

    @Test("Each event uses the map's feel; missed answers are soft, never an error")
    func eventMap() throws {
        let name = "HapticsTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let player = FakePlayer()
        for event in events {
            Haptics.play(event, startDelay: 0.2, defaults: defaults, player: player)
        }
        #expect(player.played == [
            .selection, .light, .rising(0.5), .success, .success, .soft,
            .soft, .doubleLight, .warning,
            .celebration(.chapter), .celebration(.book),
            .celebration(.character), .celebration(.crown)
        ])
        #expect(player.delays.allSatisfy { $0 == 0.2 })
        #expect(Haptics.feel(for: .holdTick(progress: -.infinity)) == .rising(0))
        #expect(Haptics.feel(for: .holdTick(progress: 2)) == .rising(1))
    }

    @Test("Each crown receipt is independent and cannot replay on reopening")
    func rewardReceipts() {
        var receipt = Haptics.Receipt()
        let claims = [
            receipt.claim("crown:ruth:1"),
            receipt.claim("crown:ruth:1"),
            receipt.claim("crown:ruth:2"),
            receipt.claim("crown:john:1"),
            receipt.claim("crown:ruth:1"),
            receipt.claim("crown:ruth:2")
        ]
        #expect(claims == [true, false, true, true, false, false])
    }

    @Test("Celebration peaks match notice/welcome timing; Reduce Motion drops the delay")
    func celebrationTiming() throws {
        for (kind, peakTime) in [
            (Haptics.Celebration.crown, 0.3), (.crown, 0.4),
            (.character, 0.6), (.character, 1.6)
        ] {
            let peak = try #require(Haptics.pulses(for: kind).last)
            let delay = Haptics.celebrationDelay(kind, peakAfter: peakTime, reduceMotion: false)
            #expect(abs(delay + peak.time - peakTime) < 0.0001)
            #expect(Haptics.celebrationDelay(kind, peakAfter: peakTime, reduceMotion: true) == 0)
        }
        #expect(Haptics.celebrationDelay(.book, peakAfter: 0, reduceMotion: false) == 0)
        #expect(Haptics.celebrationDelay(.chapter, peakAfter: .infinity, reduceMotion: false) == 0)
    }

    @Test("Only the first checked read of the day keeps the streak")
    func dailyStreakFeedback() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        // Across the autumn daylight-saving boundary: use calendar days, not 24-hour intervals.
        let today = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 2, hour: 12)))
        let yesterday = try #require(calendar.date(byAdding: .day, value: -1, to: today))
        let earlierToday = try #require(calendar.date(byAdding: .hour, value: -1, to: today))
        #expect(Haptics.keepsStreak(previousDates: [yesterday], currentDates: [yesterday, today], now: today, calendar: calendar))
        #expect(Haptics.keepsStreak(previousDates: [], currentDates: [today], now: today, calendar: calendar))
        #expect(!Haptics.keepsStreak(previousDates: [yesterday, earlierToday], currentDates: [yesterday, earlierToday, today], now: today, calendar: calendar))
        #expect(!Haptics.keepsStreak(previousDates: [yesterday], currentDates: [yesterday], now: today, calendar: calendar))
    }

    @Test("Celebrations are distinct, under a second, and build to one strongest tap")
    func celebrationPatterns() throws {
        var patterns: [[Haptics.Pulse]] = []
        for kind in Haptics.Celebration.allCases {
            let pulses = Haptics.pulses(for: kind)
            let peak = try #require(pulses.last)
            #expect(pulses.first?.time == 0)
            #expect(peak.time < 1)
            #expect(peak.intensity == 1)
            #expect(pulses.dropLast().allSatisfy { $0.intensity < peak.intensity })
            #expect(zip(pulses, pulses.dropFirst()).allSatisfy {
                $0.time < $1.time && $0.intensity < $1.intensity
            })
            #expect(!patterns.contains(pulses))
            patterns.append(pulses)
        }
    }
}
