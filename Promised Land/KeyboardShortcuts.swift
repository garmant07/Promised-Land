import SwiftUI
import UIKit

// Keyboard and pointer support for iPad (DESIGN_SPEC §11). Everything here is a plain name plus a key,
// so the ⌘-hold overlay lists every shortcut in words. Nothing changes on a phone without a keyboard.

/// One shortcut: the plain name shown in the ⌘-hold overlay, and its key.
nonisolated struct ShortcutSpec: Equatable {
    let title: String
    let key: KeyEquivalent
    let modifiers: EventModifiers
}

nonisolated enum Shortcuts {
    // Reader
    static let pageDown = ShortcutSpec(title: "Scroll down a page", key: .space, modifiers: [])
    static let pageUp = ShortcutSpec(title: "Scroll up a page", key: .space, modifiers: .shift)
    static let lineDown = ShortcutSpec(title: "Scroll down", key: .downArrow, modifiers: [])
    static let lineUp = ShortcutSpec(title: "Scroll up", key: .upArrow, modifiers: [])
    static let previousChapter = ShortcutSpec(title: "Previous chapter", key: .leftArrow, modifiers: [])
    static let nextChapter = ShortcutSpec(title: "Next chapter", key: .rightArrow, modifiers: [])
    static let search = ShortcutSpec(title: "Search the Bible", key: "f", modifiers: .command)
    static let back = ShortcutSpec(title: "Back", key: "[", modifiers: .command)
    static let escapeBack = ShortcutSpec(title: "Back (Escape)", key: .escape, modifiers: [])
    static let reader = [pageDown, pageUp, lineDown, lineUp, previousChapter, nextChapter, search, back, escapeBack]

    // Notes and written reflections
    static let saveNote = ShortcutSpec(title: "Save", key: .return, modifiers: .command)
    static let note = [saveNote]

    // Questions
    static let answers = (1...4).map { ShortcutSpec(title: "Pick answer \($0)", key: KeyEquivalent(Character("\($0)")), modifiers: []) }
    static let checkAnswer = ShortcutSpec(title: "Check answer, or go on", key: .return, modifiers: [])
    static let questions = answers + [checkAnswer]

    // Search results
    static let resultDown = ShortcutSpec(title: "Next result", key: .downArrow, modifiers: [])
    static let resultUp = ShortcutSpec(title: "Previous result", key: .upArrow, modifiers: [])
    static let openResult = ShortcutSpec(title: "Open result", key: .return, modifiers: [])
    static let searchResults = [resultDown, resultUp, openResult]
}

/// What a key press does inside the reader's text. Pure, so it can be tested without a keyboard.
nonisolated enum KeyScroll {
    /// The new vertical offset after moving by `delta`, kept inside the content.
    static func target(offset: CGFloat, delta: CGFloat, contentHeight: CGFloat, viewportHeight: CGFloat,
                       insetTop: CGFloat, insetBottom: CGFloat) -> CGFloat {
        let minOffset = -insetTop
        let maxOffset = max(minOffset, contentHeight + insetBottom - viewportHeight)
        return min(max(offset + delta, minOffset), maxOffset)
    }

    /// A page is a little less than the window, so one line of context stays on screen.
    static func pageDelta(viewportHeight: CGFloat) -> CGFloat { max(0, viewportHeight * 0.88) }
    static let lineDelta: CGFloat = 64
}

/// The chapter before or after this one, going on into the next book (and back into the last).
enum ChapterStepper {
    static func step(bookID: String, chapter: Int, by delta: Int) -> (bookID: String, chapter: Int)? {
        let books = BibleCatalog.books
        guard let index = books.firstIndex(where: { $0.id == bookID }) else { return nil }
        let next = chapter + delta
        if next >= 1 && next <= books[index].chapterCount { return (bookID, next) }
        if next < 1, index > 0 { let previous = books[index - 1]; return (previous.id, previous.chapterCount) }
        if next > books[index].chapterCount, index + 1 < books.count { return (books[index + 1].id, 1) }
        return nil
    }
}

/// Finds the scroll view a reader's text sits in, so Space and the arrow keys can move it
/// without putting the scroll position into view state (which would redraw the reader on every frame).
@MainActor
final class KeyScrollHandle {
    weak var scrollView: UIScrollView?

    func scroll(by delta: CGFloat) {
        guard let scrollView else { return }
        let target = KeyScroll.target(offset: scrollView.contentOffset.y, delta: delta,
                                      contentHeight: scrollView.contentSize.height,
                                      viewportHeight: scrollView.bounds.height,
                                      insetTop: scrollView.adjustedContentInset.top,
                                      insetBottom: scrollView.adjustedContentInset.bottom)
        scrollView.setContentOffset(CGPoint(x: scrollView.contentOffset.x, y: target), animated: true)
    }

    func page(_ direction: CGFloat) {
        guard let scrollView else { return }
        scroll(by: direction * KeyScroll.pageDelta(viewportHeight: scrollView.bounds.height))
    }
}

/// Put this in the background of the scrolled content; it hands the handle its scroll view.
struct KeyScrollFinder: UIViewRepresentable {
    let handle: KeyScrollHandle

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        DispatchQueue.main.async { [weak view] in
            guard let view else { return }
            var next = view.superview
            while let candidate = next, !(candidate is UIScrollView) { next = candidate.superview }
            handle.scrollView = next as? UIScrollView
        }
    }
}

/// Invisible buttons that own the shortcuts. Using real shortcut buttons (not raw key events) is
/// what puts each one, with its plain name, into the iPad's ⌘-hold overlay.
private struct ShortcutHost: ViewModifier {
    let items: [(ShortcutSpec, () -> Void)]
    let enabled: Bool

    func body(content: Content) -> some View {
        content.background {
            ZStack {
                ForEach(items.indices, id: \.self) { index in
                    let (spec, action) = items[index]
                    Button(spec.title, action: action)
                        .keyboardShortcut(spec.key, modifiers: spec.modifiers)
                        .disabled(!enabled)
                }
            }
            .frame(width: 0, height: 0).opacity(0).allowsHitTesting(false).accessibilityHidden(true)
        }
    }
}

extension View {
    /// Attach keyboard shortcuts. `enabled: false` (a card is open above) switches them all off.
    func shortcuts(_ items: [(ShortcutSpec, () -> Void)], enabled: Bool = true) -> some View {
        modifier(ShortcutHost(items: items, enabled: enabled))
    }

    /// The standard pointer hover effect for buttons, chips, tiles and spines. No effect without a pointer.
    func pointerHover(cornerRadius: CGFloat = 14) -> some View {
        contentShape(.hoverEffect, RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .hoverEffect(.highlight)
    }
}

/// Holding Space or Return (or a trackpad click-and-hold) finishes a chapter once, never twice.
/// The button owns one of these; the rules live here so they can be tested.
nonisolated struct KeyHoldTracker: Equatable {
    private(set) var isKeyDown = false
    private(set) var finished = false

    /// A key went down. False when a hold is already running, or the chapter already finished.
    mutating func keyDown() -> Bool {
        guard !isKeyDown, !finished else { return false }
        isKeyDown = true
        return true
    }

    /// Key released, focus lost or app left the foreground before the hold ended. True if a hold was running.
    @discardableResult
    mutating func cancel() -> Bool {
        let was = isKeyDown
        isKeyDown = false
        return was
    }

    /// The hold time passed. True exactly once, and only if the key is still down.
    mutating func complete() -> Bool {
        guard isKeyDown, !finished else { return false }
        isKeyDown = false
        finished = true
        return true
    }
}
