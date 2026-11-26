import Observation
import SwiftUI

@MainActor
@Observable
final class BibleReaderScrollTracker {
    private(set) var isChromeVisible = true

    @ObservationIgnored private var lastScrollOffset: CGFloat?
    @ObservationIgnored private var accumulatedScrollDelta: CGFloat = 0
    @ObservationIgnored private var isUserDragging = false
    @ObservationIgnored private var isProgrammaticScrollSuppressed = false
    @ObservationIgnored private var isChromeChangeSuppressed = false
    @ObservationIgnored private var programmaticScrollSuppressionTask: Task<Void, Never>?
    @ObservationIgnored private var chromeChangeSuppressionTask: Task<Void, Never>?

    func reset() {
        lastScrollOffset = nil
        accumulatedScrollDelta = 0
    }

    func setDragging(_ isDragging: Bool) {
        isUserDragging = isDragging
    }

    func stopTracking() {
        programmaticScrollSuppressionTask?.cancel()
        programmaticScrollSuppressionTask = nil
        chromeChangeSuppressionTask?.cancel()
        chromeChangeSuppressionTask = nil
        isProgrammaticScrollSuppressed = false
        isChromeChangeSuppressed = false
        isUserDragging = false
        reset()
    }

    func handleOffsetChange(_ newOffset: CGFloat, threshold: CGFloat, animation: Animation) {
        if newOffset <= 0 {
            revealChrome(animation: animation)
            accumulatedScrollDelta = 0
            lastScrollOffset = newOffset
            return
        }

        if isChromeChangeSuppressed || !isUserDragging || isProgrammaticScrollSuppressed {
            lastScrollOffset = newOffset
            accumulatedScrollDelta = 0
            return
        }

        guard let previousOffset = lastScrollOffset else {
            lastScrollOffset = newOffset
            return
        }

        let delta = newOffset - previousOffset
        lastScrollOffset = newOffset

        if delta != 0,
           accumulatedScrollDelta != 0,
           (delta > 0) != (accumulatedScrollDelta > 0) {
            accumulatedScrollDelta = 0
        }

        accumulatedScrollDelta += delta

        if accumulatedScrollDelta > threshold {
            hideChrome(animation: animation)
            suppressChromeChangeOffsetFeedback()
        } else if accumulatedScrollDelta < -threshold {
            revealChrome(animation: animation)
            suppressChromeChangeOffsetFeedback()
        }
    }

    func suppressProgrammaticScrollChromeChanges() {
        programmaticScrollSuppressionTask?.cancel()
        isProgrammaticScrollSuppressed = true
        accumulatedScrollDelta = 0
        programmaticScrollSuppressionTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            self?.isProgrammaticScrollSuppressed = false
        }
    }

    func revealChrome(animation: Animation) {
        guard !isChromeVisible else { return }
        withAnimation(animation) {
            isChromeVisible = true
        }
    }

    private func hideChrome(animation: Animation) {
        guard isChromeVisible else { return }
        withAnimation(animation) {
            isChromeVisible = false
        }
    }

    private func suppressChromeChangeOffsetFeedback() {
        chromeChangeSuppressionTask?.cancel()
        reset()
        isChromeChangeSuppressed = true
        chromeChangeSuppressionTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(120))
            guard !Task.isCancelled else { return }
            self?.isChromeChangeSuppressed = false
        }
    }
}
