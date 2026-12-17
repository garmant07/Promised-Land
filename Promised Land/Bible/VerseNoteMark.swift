import SwiftUI
import SwiftData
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
    /// Exact stored runs take precedence over the legacy bounding range.
    static func runs(for entry: JournalEntry) -> [ClosedRange<Int>] {
        if let encoded = entry.verseRuns, !encoded.isEmpty {
            let parts = encoded.split(separator: ",", omittingEmptySubsequences: false)
            let runs: [ClosedRange<Int>] = parts.compactMap { part in
                let bounds = part.trimmingCharacters(in: .whitespaces).split(separator: "-", omittingEmptySubsequences: false)
                guard (1...2).contains(bounds.count), let start = Int(bounds[0]), start > 0,
                      let end = Int(bounds.last ?? ""), end >= start else { return nil }
                return start...end
            }
            if runs.count == parts.count { return runs }
        }
        guard let start = entry.verseStart, start > 0 else { return [] }
        return [start...max(start, entry.verseEnd ?? start)]
    }

    static func reference(for entry: JournalEntry) -> String? {
        guard let id = entry.bookID, let book = BibleCatalog.book(id: id), let chapter = entry.chapter else { return entry.reference }
        let runs = runs(for: entry)
        guard !runs.isEmpty else { return entry.reference }
        return VerseQuote.reference(bookID: id, bookName: book.name, chapter: chapter, runs: runs)
    }

    /// One entry belongs to one mark, after the last selected verse, including selections with gaps.
    static func grouped(_ entries: [JournalEntry], bookID: String, chapter: Int) -> [Int: [JournalEntry]] {
        var result: [Int: [JournalEntry]] = [:]
        for entry in entries where entry.bookID == bookID && entry.chapter == chapter {
            guard let last = runs(for: entry).map(\.upperBound).max() else { continue }
            result[last, default: []].append(entry)
        }
        return result
    }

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

/// Notes opened from a reader mark use the same content and editor as the journal.
struct VerseNotesSheet: View {
    let route: VerseNotesRoute
    let theme: ReaderTheme
    @Environment(\.dismiss) private var dismiss
    @State private var editing: JournalEntry?

    private var entries: [JournalEntry] {
        route.entries.filter { $0.modelContext != nil && !$0.isDeleted }.sorted { $0.created > $1.created }
    }

    static func title(entries: [JournalEntry], fallback: String) -> String {
        var references: [String] = []
        for entry in entries {
            if let reference = VerseNote.reference(for: entry), !references.contains(reference) { references.append(reference) }
        }
        return "NOTES · \(references.isEmpty ? fallback.uppercased() : references.joined(separator: " · ").uppercased())"
    }

    var body: some View {
        // Note marks stay visible in the reader; only the notes' text is behind the journal lock.
        JournalLockGate { notes }
            .foregroundStyle(theme.text)
            .tint(theme.accent)
            .background(theme.page.ignoresSafeArea())
            .presentationBackground(theme.page)
            .preferredColorScheme(theme.colorScheme)
            .presentationDetents([.medium, .large])
            .environment(\.appTheme, theme)
            .sheet(item: $editing) { entry in
                JournalEditor(entry: entry, bookID: entry.bookID)
                    .environment(\.appTheme, theme)
            }
    }

    private var notes: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline) {
                    Text(Self.title(entries: entries, fallback: route.reference))
                        .font(.caption.weight(.semibold)).tracking(1.6)
                        .foregroundStyle(theme.secondary)
                        .accessibilityIdentifier("verse-notes-reference")
                    Spacer(minLength: 8)
                    Button("Done") { dismiss() }
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("verse-notes-done")
                }
                ForEach(entries) { entry in
                    VerseNotePageContent(entry: entry) { editing = entry }
                }
                Text("Tap a note to edit it. Changes save on their own.")
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 24).padding(.top, 18).padding(.bottom, 24)
        }
    }
}

private struct VerseNotePageContent: View {
    @Environment(\.appTheme) private var theme
    let entry: JournalEntry
    let edit: () -> Void

    private var date: String { entry.created.formatted(date: .abbreviated, time: .omitted) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // The title row is tappable too, so the whole card opens the editor; the Edit chip
            // is its own button so VoiceOver can find it.
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    if let title = entry.title {
                        Text(title).font(.title.bold())
                        Text(date).font(.footnote).foregroundStyle(theme.secondary)
                    } else {
                        Text([date, VerseNote.reference(for: entry)].compactMap { $0 }.joined(separator: " · "))
                            .font(.footnote.weight(.semibold)).foregroundStyle(theme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture(perform: edit)
                Button(action: edit) {
                    Label("Edit", systemImage: "pencil")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.chipAccent)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(theme.chip, in: Capsule())
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit note")
            }
            Button(action: edit) {
                VStack(alignment: .leading, spacing: 16) {
                    if entry.quote != nil {
                        JournalQuoteBlock(entry: entry, showsOpenButton: false)
                    }
                    Text(entry.text)
                        .font(entry.quote == nil ? .system(.body, design: .serif) : .body)
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("verse-note-\(entry.id)")
            .accessibilityHint("Opens this note for editing")
        }
        .foregroundStyle(theme.text)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 12)
    }
}

#Preview("Reader notes") {
    let entry: JournalEntry = {
        let entry = JournalEntry(bookID: "psalms", chapter: 23, text: "A thought to return to.")
        entry.verseStart = 1
        entry.verseEnd = 2
        PreviewData.container.mainContext.insert(entry)
        return entry
    }()
    VerseNotesSheet(route: VerseNotesRoute(verse: 2, reference: "Psalm 23:2", entries: [entry]), theme: .cream)
        .modelContainer(PreviewData.container)
}
