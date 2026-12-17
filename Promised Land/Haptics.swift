import SwiftUI
import UIKit
import CoreHaptics

/// Haptics confirm something the user did or earned. Later stages use this helper too.
@MainActor
enum Haptics {
    static let settingsKey = "settings.haptics"

    enum Celebration: CaseIterable, Equatable {
        case chapter, book, character, crown
    }

    enum Event: Equatable {
        case selection, confirm
        case holdTick(progress: Double), holdComplete
        case answerRight, answerMissed
        case celebrate(Celebration)
        case place, streakKept, deleteConfirmed
    }

    enum Feel: Equatable {
        case selection, light, rising(Double), success, soft, doubleLight, warning
        case celebration(Celebration)
    }

    /// Shared by the imperative and SwiftUI paths, and exercised with a fake player.
    static func feel(for event: Event) -> Feel {
        switch event {
        case .selection: .selection
        case .confirm: .light
        case .holdTick(let progress): .rising(progress.isFinite ? min(1, max(0, progress)) : 0)
        case .holdComplete, .answerRight: .success
        case .answerMissed, .place: .soft
        case .celebrate(let kind): .celebration(kind)
        case .streakKept: .doubleLight
        case .deleteConfirmed: .warning
        }
    }

    static func isEnabled(in defaults: UserDefaults = AppPreferences.defaults) -> Bool {
        defaults.object(forKey: settingsKey) == nil || defaults.bool(forKey: settingsKey)
    }

    static func play(_ event: Event, startDelay: TimeInterval = 0) {
        play(event, startDelay: startDelay, defaults: AppPreferences.defaults, player: SystemPlayer.shared)
    }

    static func play(_ event: Event, startDelay: TimeInterval = 0,
                     defaults: UserDefaults, player: any Player) {
        guard isEnabled(in: defaults) else { return }
        player.play(feel(for: event), startDelay: startDelay.isFinite ? max(0, startDelay) : 0)
    }

    /// Consumed by UI-owned sessions, so rebuilding or reopening a view cannot replay a reward.
    struct Receipt {
        private var claimed: Set<String> = []
        mutating func claim(_ id: String) -> Bool { claimed.insert(id).inserted }
    }

    static func celebrationDelay(_ kind: Celebration, peakAfter: TimeInterval, reduceMotion: Bool) -> TimeInterval {
        guard !reduceMotion, peakAfter.isFinite else { return 0 }
        return max(0, peakAfter - (pulses(for: kind).last?.time ?? 0))
    }

    static func celebrate(_ kind: Celebration, peakAfter: TimeInterval = 0, reduceMotion: Bool) {
        play(.celebrate(kind), startDelay: celebrationDelay(kind, peakAfter: peakAfter, reduceMotion: reduceMotion))
    }

    /// A checked read on a new calendar day keeps the streak; a second read that day does not.
    static func keepsStreak(previousDates: [Date], currentDates: [Date], now: Date = .now,
                            calendar: Calendar = .current) -> Bool {
        !previousDates.contains { calendar.isDate($0, inSameDayAs: now) }
            && currentDates.contains { calendar.isDate($0, inSameDayAs: now) }
            && Streak.days(from: currentDates, now: now, calendar: calendar) > 0
    }

    static func settingsChanged() {
        if !isEnabled() { SystemPlayer.shared.stop() }
    }

    protocol Player {
        func play(_ feel: Feel, startDelay: TimeInterval)
    }

    /// Relative times keep the strongest tap at the end, under one second in every pattern.
    struct Pulse: Equatable {
        let time: TimeInterval
        let intensity: Float
        let sharpness: Float
    }

    static func pulses(for kind: Celebration) -> [Pulse] {
        let times: [Double] = switch kind {
        case .chapter: [0, 0.10, 0.24]
        case .book: [0, 0.12, 0.26, 0.44]
        case .character: [0, 0.09, 0.22, 0.38]
        case .crown: [0, 0.07, 0.16, 0.26]
        }
        return times.enumerated().map { index, time in
            Pulse(time: time, intensity: index == times.count - 1 ? 1 : Float(index + 1) * 0.16,
                  sharpness: index == times.count - 1 ? 0.65 : 0.3)
        }
    }

    private static func sensory(for event: Event) -> SensoryFeedback? {
        switch feel(for: event) {
        case .selection: .selection
        case .light: .impact(weight: .light)
        case .rising(let progress): .impact(weight: .medium, intensity: 0.55 + 0.45 * progress)
        case .success: .success
        case .soft: .impact(flexibility: .soft, intensity: 0.6)
        case .warning: .warning
        case .doubleLight, .celebration: nil
        }
    }

    private final class SystemPlayer: Player {
        static let shared = SystemPlayer()
        private var engine: CHHapticEngine?
        private var pending: [UUID: Task<Void, Never>] = [:]

        func play(_ feel: Feel, startDelay: TimeInterval) {
            guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
            let id = UUID()
            pending[id] = Task { @MainActor in
                defer { pending[id] = nil }
                if startDelay > 0 {
                    try? await Task.sleep(for: .seconds(startDelay))
                }
                guard !Task.isCancelled, Haptics.isEnabled(),
                      UIApplication.shared.applicationState == .active else { return }
                switch feel {
                case .selection:
                    UISelectionFeedbackGenerator().selectionChanged()
                case .light:
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                case .rising(let progress):
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.55 + 0.45 * progress)
                case .success:
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                case .soft:
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
                case .warning:
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                case .doubleLight:
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    try? await Task.sleep(for: .milliseconds(100))
                    guard !Task.isCancelled, Haptics.isEnabled(),
                      UIApplication.shared.applicationState == .active else { return }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                case .celebration(let kind):
                    playCelebration(kind)
                }
            }
        }

        func stop() {
            pending.values.forEach { $0.cancel() }
            pending.removeAll()
            engine?.stop(completionHandler: nil)
        }

        private func playCelebration(_ kind: Celebration) {
            do {
                if engine == nil {
                    let created = try CHHapticEngine()
                    created.playsHapticsOnly = true
                    created.isAutoShutdownEnabled = true
                    // A reset discards players. Every play creates a fresh one and restarts the engine.
                    created.resetHandler = {
                        Task { @MainActor in SystemPlayer.shared.restartIfNeeded() }
                    }
                    created.stoppedHandler = { _ in
                        // Restart lazily on the next earned event, never replay the interrupted reward.
                    }
                    engine = created
                }
                guard let engine else { return }
                try engine.start()
                let events = Haptics.pulses(for: kind).map { pulse in
                    CHHapticEvent(eventType: .hapticTransient, parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: pulse.intensity),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: pulse.sharpness)
                    ], relativeTime: pulse.time)
                }
                let pattern = try CHHapticPattern(events: events, parameters: [])
                try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
            } catch {
                // Unsupported or interrupted hardware is silent; the visual confirmation still works.
            }
        }

        private func restartIfNeeded() {
            guard Haptics.isEnabled(), UIApplication.shared.applicationState == .active else { return }
            try? engine?.start()
        }
    }

    struct FeedbackModifier<Trigger: Equatable>: ViewModifier {
        let trigger: Trigger
        let event: (Trigger, Trigger) -> Event?
        @AppStorage(Haptics.settingsKey) private var enabled = true

        func body(content: Content) -> some View {
            content
                .sensoryFeedback(trigger: trigger) { old, new in
                    guard enabled, Haptics.isEnabled(),
                          CHHapticEngine.capabilitiesForHardware().supportsHaptics,
                          let value = event(old, new) else { return nil }
                    return Haptics.sensory(for: value)
                }
                .onChange(of: trigger) { old, new in
                    guard let value = event(old, new), Haptics.sensory(for: value) == nil else { return }
                    Haptics.play(value)
                }
        }
    }
}

extension View {
    func hapticFeedback<Trigger: Equatable>(_ event: Haptics.Event, trigger: Trigger) -> some View {
        modifier(Haptics.FeedbackModifier(trigger: trigger, event: { _, _ in event }))
    }

    func hapticFeedback<Trigger: Equatable>(trigger: Trigger,
                                           event: @escaping (Trigger, Trigger) -> Haptics.Event?) -> some View {
        modifier(Haptics.FeedbackModifier(trigger: trigger, event: event))
    }
}
