import SwiftUI
import UIKit

/// The activity controller uses the Share button's own view as its iPad popover anchor.
struct VerseActivityPresenter: UIViewControllerRepresentable {
    let image: UIImage
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isPresented: $isPresented) }

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.backgroundColor = .clear
        return controller
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        guard isPresented, controller.presentedViewController == nil, controller.view.window != nil else { return }
        let activity = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        activity.modalPresentationStyle = .popover
        if let popover = activity.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = controller.view.bounds
            popover.permittedArrowDirections = [.up, .down]
        }
        activity.completionWithItemsHandler = { _, _, _, _ in
            Task { @MainActor in context.coordinator.isPresented.wrappedValue = false }
        }
        activity.presentationController?.delegate = context.coordinator
        controller.present(activity, animated: true)
    }

    final class Coordinator: NSObject, UIAdaptivePresentationControllerDelegate {
        let isPresented: Binding<Bool>

        init(isPresented: Binding<Bool>) { self.isPresented = isPresented }

        func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
            isPresented.wrappedValue = false
        }
    }
}
