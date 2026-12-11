import SwiftUI
import UIKit

/// Uses the reader's own TextKit marker drawing, including per-line rounding and bleed.
struct SearchResultText: UIViewRepresentable {
    let text: String
    let query: String
    let theme: ReaderTheme

    func makeUIView(context: Context) -> DropCapTextView {
        let view = DropCapTextView()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: DropCapTextView, context: Context) {
        view.configure(letter: nil, text: Self.attributed(text, query: query, theme: theme),
                       letterColor: .clear, bodyFont: ReaderFonts.bibleUIFont(16, choice: .serif))
        view.isAccessibilityElement = true
        view.accessibilityLabel = text
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: DropCapTextView, context: Context) -> CGSize? {
        uiView.size(forProposedWidth: proposal.width ?? 320)
    }

    static func attributed(_ text: String, query: String, theme: ReaderTheme) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 5
        let value = NSMutableAttributedString(string: text, attributes: [
            .font: ReaderFonts.bibleUIFont(16, choice: .serif),
            .foregroundColor: UIColor(theme.text), .paragraphStyle: paragraph
        ])
        for range in BibleSearchWords.ranges(in: text, query: query) {
            value.addAttributes([
                PassageText.strokeKey: UIColor(Color(hex: HighlightPalette.display(base: "E9B949", theme: theme))),
                PassageText.strokeVerseKey: 1,
                .foregroundColor: UIColor(Color(hex: HighlightPalette.ink))
            ], range: range)
        }
        return value
    }
}

#Preview {
    SearchResultText(text: "Let there be light: and there was light.", query: "light", theme: .cream)
        .readerBleed().padding(24)
}
