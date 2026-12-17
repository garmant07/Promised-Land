import SwiftUI

/// Only the new, separate quote field is interpreted. Legacy note text is never parsed.
struct JournalQuoteContent: Equatable {
    let reference: String
    let words: String

    init(quote: String) {
        if let separator = quote.range(of: " — ", options: .backwards) {
            words = String(quote[..<separator.lowerBound])
            let citation = String(quote[separator.upperBound...])
            if let space = citation.lastIndex(of: " ") {
                reference = "\(citation[..<space]) · \(citation[citation.index(after: space)...])"
            } else {
                reference = citation
            }
        } else {
            words = quote
            reference = ""
        }
    }

    struct Run: Identifiable {
        let id: Int
        let firstVerse: String
        let words: String
    }

    func runs(verseRuns: String?) -> [Run] {
        let starts = (verseRuns ?? "").split(separator: ",").map { String($0.split(separator: "-").first ?? "") }
        return words.components(separatedBy: " … ").enumerated().map { index, words in
            Run(id: index, firstVerse: starts.indices.contains(index) ? starts[index] : "", words: words)
        }
    }
}

struct JournalQuoteBlock: View {
    @Environment(\.appTheme) private var theme
    let entry: JournalEntry
    var beforeOpen: () -> Bool = { true }
    var referenceIdentifier = "journal-quote-reference"
    var showsOpenButton = true
    @State private var reader: JournalReaderRoute?

    var body: some View {
        if let quote = entry.quote {
            let content = JournalQuoteContent(quote: quote)
            VStack(alignment: .leading, spacing: 6) {
                ViewThatFits(in: .horizontal) {
                    HStack {
                        Text(content.reference.uppercased())
                            .accessibilityIdentifier(referenceIdentifier)
                        Spacer(minLength: 12)
                        if showsOpenButton {
                            JournalQuoteOpenButton(entry: entry, beforeOpen: beforeOpen, reader: $reader)
                        }
                    }
                    VStack(alignment: .leading) {
                        Text(content.reference.uppercased())
                            .accessibilityIdentifier(referenceIdentifier)
                        if showsOpenButton {
                            JournalQuoteOpenButton(entry: entry, beforeOpen: beforeOpen, reader: $reader)
                        }
                    }
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(theme.accent)
                ForEach(content.runs(verseRuns: entry.verseRuns)) { run in
                    if run.id > 0 {
                        Text("…").foregroundStyle(theme.faded).padding(.vertical, 2)
                            .accessibilityLabel("Verses left out")
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        if !run.firstVerse.isEmpty {
                            Text(run.firstVerse).font(.caption2.bold()).baselineOffset(5)
                                .foregroundStyle(theme.accent)
                        }
                        Text(run.words)
                            .font(.system(.body, design: .serif))
                            .lineSpacing(6)
                            .foregroundStyle(theme.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 18))
            .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(theme.line) }
            .sheet(item: $reader) { route in
                NavigationStack {
                    if let book = BibleCatalog.book(id: route.route.reference.bookID) {
                        ChapterReaderView(book: book, chapter: route.route.reference.chapter, initialVerse: route.route.verse)
                    }
                }
                // A journal opened from the Library inherits its reader exit action.
                // This independent reader must dismiss back to the editor instead.
                .environment(\.readerExit, nil)
                .environment(\.closeReading, nil)
            }
        }
    }
}

private struct JournalReaderRoute: Identifiable {
    let id = UUID()
    let route: ReaderRoute
}

private struct JournalQuoteOpenButton: View {
    let entry: JournalEntry
    let beforeOpen: () -> Bool
    @Binding var reader: JournalReaderRoute?

    var body: some View {
        Button {
            guard beforeOpen(), let bookID = entry.bookID, let chapter = entry.chapter else { return }
            reader = JournalReaderRoute(route: ReaderRoute(reference: ChapterRef(bookID: bookID, chapter: chapter),
                                                           verse: entry.verseStart))
        } label: {
            Text("Open").frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel("Open quoted verses in the reader")
        .disabled(entry.bookID == nil || entry.chapter == nil)
    }
}
