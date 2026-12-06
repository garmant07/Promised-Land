import SwiftUI
import UIKit

/// The small note icon shown right after a verse you wrote about (`HlPolish`, verse 3). It is part of
/// the text, so it follows the verse when the text wraps.
final class NoteMarkAttachment: NSTextAttachment {
    /// The verse this icon belongs to.
    var verse = 0
}

enum NoteMarkIcon {
    /// Icon size in points, and the space before it (the mockup's 4 pt left margin).
    static let side: CGFloat = 15
    static let leadingGap: CGFloat = 4

    /// The mockup's page-with-lines path (24 × 24 box, 2.2 stroke, round caps), drawn at 15 pt.
    static func image(color: UIColor) -> UIImage {
        let size = CGSize(width: leadingGap + side, height: side)
        return UIGraphicsImageRenderer(size: size).image { _ in
            let scale = side / 24
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 5, y: 4)); path.addLine(to: CGPoint(x: 15, y: 4)); path.addLine(to: CGPoint(x: 19, y: 8))
            path.addLine(to: CGPoint(x: 19, y: 20)); path.addLine(to: CGPoint(x: 5, y: 20)); path.close()
            path.move(to: CGPoint(x: 9, y: 12)); path.addLine(to: CGPoint(x: 15, y: 12))
            path.move(to: CGPoint(x: 9, y: 16)); path.addLine(to: CGPoint(x: 13, y: 16))
            path.apply(CGAffineTransform(translationX: leadingGap / scale, y: 0))
            path.apply(CGAffineTransform(scaleX: scale, y: scale))
            path.lineWidth = 2.2 * scale
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            color.setStroke()
            path.stroke()
        }
    }

    /// An attachment for `verse`, sitting 1 pt below the baseline like the mockup.
    static func attachment(verse: Int, color: UIColor) -> NoteMarkAttachment {
        let attachment = NoteMarkAttachment()
        attachment.verse = verse
        attachment.image = image(color: color)
        attachment.bounds = CGRect(x: 0, y: -1, width: leadingGap + side, height: side)
        return attachment
    }
}

extension VerseNote {
    /// The reader's own words: the page text without the quoted verse the Note sheet put on top.
    static func ownText(_ text: String) -> String {
        guard text.hasPrefix("“"), let split = text.range(of: "\n\n") else { return text }
        return String(text[split.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// What a tap on a note icon opens: every journal page saved about that verse.
struct VerseNotesRoute: Identifiable {
    let id = UUID()
    let verse: Int
    let reference: String
    let entries: [JournalEntry]
}

/// A note opened from its mark: one note shows directly; several show a short list (date and first
/// line) to pick from.
struct VerseNotesSheet: View {
    let route: VerseNotesRoute
    let theme: ReaderTheme
    @Environment(\.dismiss) private var dismiss
    @State private var opened: JournalEntry?

    private var entries: [JournalEntry] { route.entries.sorted { $0.created > $1.created } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("NOTES · \(route.reference.uppercased())")
                        .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6).foregroundStyle(theme.secondary)
                    Spacer()
                    Button(shown == nil || entries.count == 1 ? "Done" : "Back") {
                        if opened != nil, entries.count > 1 { opened = nil } else { dismiss() }
                    }
                    .font(ReaderFonts.ui(15, weight: .semibold)).foregroundStyle(theme.secondary)
                }
                if let entry = shown { page(entry) } else { list }
            }
            .padding(.horizontal, 22).padding(.top, 26).padding(.bottom, 24)
        }
        .foregroundStyle(theme.text)
        .background(theme.card.ignoresSafeArea())
        .presentationBackground(theme.card)
        .preferredColorScheme(theme.colorScheme)
        .presentationDetents([.medium, .large])
    }

    /// The page being read: the only note, or the one picked from the list.
    private var shown: JournalEntry? { entries.count == 1 ? entries.first : opened }

    private var list: some View {
        VStack(spacing: 10) {
            ForEach(entries, id: \.id) { entry in
                Button { opened = entry } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.created.formatted(date: .abbreviated, time: .omitted))
                            .font(ReaderFonts.ui(13, weight: .semibold)).foregroundStyle(theme.secondary)
                        Text(firstLine(entry)).font(ReaderFonts.ui(16)).lineLimit(2).multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .overlay { RoundedRectangle(cornerRadius: 16).stroke(theme.line, lineWidth: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Your note, \(entry.created.formatted(date: .abbreviated, time: .omitted)). \(firstLine(entry))")
            }
        }
        .padding(.top, 16)
    }

    private func page(_ entry: JournalEntry) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(entry.created.formatted(date: .abbreviated, time: .omitted))
                .font(ReaderFonts.ui(14, weight: .semibold)).foregroundStyle(theme.secondary)
            Text(entry.text).font(ReaderFonts.bible(17, choice: .serif)).lineSpacing(5)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 16)
    }

    private func firstLine(_ entry: JournalEntry) -> String {
        let own = VerseNote.ownText(entry.text)
        return own.split(whereSeparator: \.isNewline).first.map(String.init) ?? own
    }
}
