import SwiftUI
import UIKit

/// The island's pinch: UIKit's pinch recogniser, which reports the zoom and the live point between
/// the fingers together (SwiftUI's `MagnifyGesture` only gives where the pinch started). It runs
/// alongside the island's drag and never takes its touches; once two fingers start it, it carries on
/// with one finger left down, and ends only when the last finger lifts (or the system cancels it).
struct IslandPinchGesture: UIGestureRecognizerRepresentable {
    var isEnabled: Bool
    /// The recogniser's scale, the point between the fingers (in the view's own space) and how many fingers.
    var onChange: (_ scale: CGFloat, _ location: CGPoint, _ touches: Int) -> Void
    /// The last finger lifted, or the pinch was cancelled.
    var onEnd: () -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPinchGestureRecognizer {
        let recognizer = UIPinchGestureRecognizer()
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesEnded = false
        recognizer.delegate = context.coordinator
        recognizer.isEnabled = isEnabled
        return recognizer
    }

    /// Turning it off mid-pinch cancels it, which ends the pinch through `onEnd`.
    func updateUIGestureRecognizer(_ recognizer: UIPinchGestureRecognizer, context: Context) {
        if recognizer.isEnabled != isEnabled { recognizer.isEnabled = isEnabled }
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPinchGestureRecognizer, context: Context) {
        switch recognizer.state {
        case .began, .changed:
            onChange(recognizer.scale, context.converter.location(in: .local), recognizer.numberOfTouches)
        case .ended, .cancelled, .failed:
            onEnd()
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        /// Alongside the drag (and anything else on the island): it never blocks them.
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }
}
