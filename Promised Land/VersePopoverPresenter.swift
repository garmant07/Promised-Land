import SwiftUI

/// Presents the iPad verse menu as a native popover (rounded corners and an arrow, like Aa and the
/// chapter picker) pointing at the held verse. The anchor is the reader's full bounds with the verse
/// rect inside it, so the held point stays in one coordinate space after a window resize.
///
/// The popover sits above the verse, or below it when there is no room above. "Room" means room for
/// the tallest page (the colour sheet this same popover grows into), so ··· never has to jump to the
/// other side; the content is also told how tall it may be on the chosen side.
struct VersePopoverPresenter<PopoverContent: View>: View {
    @Binding var target: VerseActionTarget?
    let sourceRect: CGRect
    let background: Color
    /// The tallest page (the colour sheet).
    let tallest: CGFloat
    var onDismiss: () -> Void = {}
    /// The target, and the most height the popover may use on the side it opens.
    @ViewBuilder let popoverContent: (VerseActionTarget, CGFloat) -> PopoverContent

    @State private var bounds: CGSize = .zero

    /// Space the popover needs beyond its content: the arrow and a margin from the screen edge.
    private static var fringe: CGFloat { 28 }

    private var roomAbove: CGFloat { sourceRect.minY - Self.fringe }
    private var roomBelow: CGFloat { bounds.height - sourceRect.maxY - Self.fringe }

    /// `.bottom` puts the arrow at the popover's bottom edge: the popover is above the verse.
    private var arrowEdge: Edge {
        guard bounds.height > 0 else { return .bottom }
        if roomAbove >= tallest { return .bottom }
        if roomBelow >= tallest { return .top }
        return roomAbove >= roomBelow ? .bottom : .top
    }

    private var available: CGFloat {
        guard bounds.height > 0 else { return tallest }
        return max(260, min(tallest, arrowEdge == .bottom ? roomAbove : roomBelow))
    }

    var body: some View {
        Color.clear
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                guard size.width.isFinite, size.height.isFinite, size.height > 0,
                      abs(size.height - bounds.height) > 0.5 || abs(size.width - bounds.width) > 0.5 else { return }
                bounds = size
            }
            .accessibilityHidden(true)
            .popover(item: $target, attachmentAnchor: .rect(.rect(sourceRect)), arrowEdge: arrowEdge) { target in
                popoverContent(target, available)
                    .presentationCompactAdaptation(.popover)
                    .presentationBackground(background)
                    .onDisappear {
                        // Share and Note wait until this presentation has left the screen.
                        if self.target == nil { onDismiss() }
                    }
            }
    }
}
