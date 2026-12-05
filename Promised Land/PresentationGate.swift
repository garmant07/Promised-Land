import SwiftUI

/// Keeps the "see it built" reveal first. From when reading closes with a reveal queued until it
/// finishes or is skipped, nothing else may present: not the avatar update, not a character's
/// arrival, not unlock banners. They wait, then show in their usual order (avatar update first,
/// then the character, then banners).
@Observable
final class PresentationGate {
    /// True from when a reveal is queued until it has finished or been skipped.
    private(set) var revealHolding = false
    /// True while the avatar update is on screen (a character's arrival waits for it).
    var avatarUpdateShowing = false

    /// What previews and tests that skip `ContentView` fall back to.
    static let fallback = PresentationGate()

    func revealQueued() { revealHolding = true }
    func revealEnded() { revealHolding = false }

    /// The avatar update waits only for the reveal.
    var canShowAvatarUpdate: Bool { !revealHolding }

    /// Character arrivals and unlock banners wait for the reveal and for the avatar update.
    var canShowArrivals: Bool { !revealHolding && !avatarUpdateShowing }
}

extension EnvironmentValues {
    /// One gate for the whole app, set by `ContentView`.
    @Entry var presentationGate = PresentationGate.fallback
}
