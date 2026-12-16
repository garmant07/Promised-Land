import UIKit
import SwiftUI

/// What press and hold on a verse offers (`HoldMenu`): Apple's own context menu, not a custom one.
/// The reader works out what a hold means (the whole selection, or just the verse under the finger)
/// and hands the text view one of these.
struct ReaderHoldMenu {
    /// Source rectangles anchor the lift; the preview itself contains the complete verse text.
    let lineRects: [CGRect]
    let previewText: String
    let font: UIFont
    let textColor: UIColor
    let cardColor: UIColor
    let swatches: [HighlightSettings.Swatch]
    let theme: ReaderTheme
    let sharedColour: String?
    let onColour: (String) -> Void
    let onManage: () -> Void
    let onCopy: () -> Void
    let onShare: () -> Void
    let onNote: () -> Void
    /// Opens Deep Dive. `nil` means there is nothing to open yet: the row shows "Coming soon".
    let onDeepDive: (() -> Void)?
}

/// The one place that decides whether Deep Dive has something for a verse. Today only unreviewed
/// examples exist, so the answer is "no" in Release; when real Deep Dive content arrives this is the
/// only function that changes, and selection and the menu don't.
enum VerseDeepDiveRule {
    static func entry(bookID: String, chapter: Int, verse: Int) -> DeepDive? {
        DeepDiveData.entry(bookID: bookID, chapter: chapter, verse: verse)
    }
}

enum VerseHoldMenuBuilder {
    /// Highlight palette above Copy, Share…, Note, with Deep Dive at the bottom.
    static func menu(for hold: ReaderHoldMenu) -> UIMenu {
        let copy = UIAction(title: "Copy", image: UIImage(systemName: "doc.on.doc")) { _ in hold.onCopy() }
        let share = UIAction(title: "Share…", image: UIImage(systemName: "square.and.arrow.up")) { _ in hold.onShare() }
        let note = UIAction(title: "Note", image: UIImage(systemName: "doc.text")) { _ in hold.onNote() }
        let dive = UIAction(title: "Deep Dive", subtitle: hold.onDeepDive == nil ? "Coming soon" : nil,
                            image: UIImage(systemName: "sparkles"),
                            attributes: hold.onDeepDive == nil ? .disabled : []) { _ in hold.onDeepDive?() }
        let colours = hold.swatches.map { swatch in
            let selected = hold.sharedColour == swatch.base
            let image = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 30)).image { _ in
                UIColor(Color(hex: HighlightPalette.display(base: swatch.base, theme: hold.theme))).setFill()
                UIBezierPath(ovalIn: CGRect(x: 1, y: 1, width: 28, height: 28)).fill()
                if selected {
                    let mark = UIImage(systemName: "xmark")?.withTintColor(UIColor(Color(hex: HighlightPalette.ink)), renderingMode: .alwaysOriginal)
                    mark?.draw(in: CGRect(x: 9, y: 9, width: 12, height: 12))
                }
            }.withRenderingMode(.alwaysOriginal)
            return UIAction(title: "\(selected ? "Remove" : "Highlight") \(swatch.name)", image: image) { _ in hold.onColour(swatch.base) }
        }
        let manage = UIAction(title: "Manage highlight colours", image: UIImage(systemName: "slider.horizontal.3")) { _ in hold.onManage() }
        let palette = UIMenu(options: [.displayInline, .displayAsPalette], children: colours + [manage])
        return UIMenu(children: [palette, UIMenu(options: .displayInline, children: [copy, share, note]),
                                 UIMenu(options: .displayInline, children: [dive])])
    }
}

/// Full verse words are independent of the row that received the hold. Preserve source line breaks
/// only when they contain exactly the same words as the action target.
enum VerseHoldPreview {
    static func text(target: VerseActionTarget, chapter: ChapterText) -> String {
        guard let blocks = chapter.layout else { return target.text }
        let selected = target.verse...(target.lastVerse ?? target.verse)
        var current: Int?
        var lines: [String] = []
        for block in blocks where PassageLayout.isScripture(block.kind) {
            var line = ""
            for run in block.runs {
                if let verse = run.verse { current = verse }
                if let current, selected.contains(current), let words = run.displayedText { line += words }
            }
            if !VerseQuote.clean(line).isEmpty { lines.append(VerseQuote.clean(line)) }
        }
        let preview = lines.joined(separator: "\n")
        return VerseQuote.clean(lines.joined(separator: " ")) == VerseQuote.clean(target.text) ? preview : target.text
    }

    static func controller(for hold: ReaderHoldMenu, width: CGFloat) -> UIViewController {
        let controller = UIViewController()
        let label = UILabel()
        label.numberOfLines = 0
        label.font = hold.font
        label.textColor = hold.textColor
        label.text = hold.previewText
        let textWidth = max(1, width - 32)
        let fullHeight = label.sizeThatFits(CGSize(width: textWidth, height: .greatestFiniteMagnitude)).height
        let height = min(fullHeight, 220)
        let card = UIView(frame: CGRect(x: 0, y: 0, width: width, height: height + 32))
        card.backgroundColor = hold.cardColor
        card.layer.cornerRadius = 16
        card.clipsToBounds = true
        label.frame = CGRect(x: 16, y: 16, width: textWidth, height: fullHeight)
        card.addSubview(label)
        if fullHeight > height {
            let fade = CAGradientLayer()
            fade.frame = card.bounds
            fade.colors = [UIColor.black.cgColor, UIColor.black.cgColor, UIColor.clear.cgColor]
            fade.locations = [0, 0.75, 1]
            card.layer.mask = fade
        }
        controller.view = card
        controller.preferredContentSize = card.bounds.size
        return controller
    }
}
