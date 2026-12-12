import SwiftUI
import UIKit

/// UIKit uses the reader view's coordinate system directly for the held-verse anchor.
/// This avoids SwiftUI's transparent anchor accumulating padding after a window resize.
struct VersePopoverPresenter<PopoverContent: View>: UIViewControllerRepresentable {
    @Binding var target: VerseActionTarget?
    let sourceRect: CGRect
    let background: Color
    let maximumSize: CGSize
    var onDismiss: () -> Void = {}
    @ViewBuilder let popoverContent: (VerseActionTarget) -> PopoverContent

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.backgroundColor = .clear
        controller.view.isUserInteractionEnabled = false
        return controller
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        let coordinator = context.coordinator
        coordinator.dismissed = { target = nil }
        coordinator.finished = onDismiss
        guard let target else {
            let host = coordinator.host
            coordinator.host = nil
            host?.dismiss(animated: true) { coordinator.finished?() }
            return
        }
        let content = popoverContent(target)
        if let host = coordinator.host {
            host.rootView = content
            host.view.backgroundColor = .clear
            host.view.isOpaque = false
            host.preferredContentSize = host.sizeThatFits(in: maximumSize)
            host.popoverPresentationController?.sourceRect = sourceRect
            host.popoverPresentationController?.backgroundColor = UIColor(background)
        } else if controller.view.window != nil {
            let host = UIHostingController(rootView: content)
            // The native popover draws its rounded background and arrow. An opaque hosting
            // view would paint a square over that shape, including the arrow's inset.
            host.view.backgroundColor = .clear
            host.view.isOpaque = false
            host.modalPresentationStyle = .popover
            host.preferredContentSize = host.sizeThatFits(in: maximumSize)
            if let popover = host.popoverPresentationController {
                popover.sourceView = controller.view
                popover.sourceRect = sourceRect
                popover.backgroundColor = UIColor(background)
                popover.permittedArrowDirections = [.up, .down]
                popover.delegate = coordinator
            }
            host.presentationController?.delegate = coordinator
            coordinator.host = host
            controller.present(host, animated: true)
        }
    }

    static func dismantleUIViewController(_ controller: UIViewController, coordinator: Coordinator) {
        coordinator.dismissed = nil
        coordinator.finished = nil
        coordinator.host?.dismiss(animated: false)
        coordinator.host = nil
    }

    final class Coordinator: NSObject, UIPopoverPresentationControllerDelegate {
        var host: UIHostingController<PopoverContent>?
        var dismissed: (() -> Void)?
        var finished: (() -> Void)?

        func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle { .none }

        func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
            host = nil
            dismissed?()
            finished?()
        }
    }
}
