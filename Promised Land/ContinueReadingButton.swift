import SwiftUI

/// Copy shared by the island button and the widget snapshot. Never requests text online.
struct ContinueReadingLabel: Equatable {
    let action: String
    let bookName: String
    let chapter: Int
    var chapterTitle: String { "\(bookName) \(chapter)" }
    let subtitle: String
    let minutes: Int?

    var title: String { "\(action) · \(chapterTitle)" }
    var accessibilityLabel: String { "\(action) reading \(chapterTitle)" }

    init(suggestion: ReadingSuggestion, bible: any BibleService, translation: BibleTranslation?) {
        action = suggestion.kind == .continuing ? "Continue" : "Start"
        bookName = suggestion.book.id == "psalms" ? "Psalm" : suggestion.book.name
        chapter = suggestion.chapter
        minutes = bible.cachedChapter(bookID: suggestion.book.id, chapter: suggestion.chapter,
                                      translation: translation).map { Self.minutes(words: $0.words) }
        if suggestion.kind == .suggested {
            subtitle = "A place to begin"
        } else {
            let total = suggestion.book.chapterCount
            let chapters = "\(suggestion.read) of \(total) \(total == 1 ? "chapter" : "chapters")"
            subtitle = chapters + (minutes.map { " · about \($0) min" } ?? "")
        }
    }

    static func minutes(words: Int) -> Int {
        max(1, Int(ceil(Double(words) / ReadingGate.wordsPerMinute)))
    }
}

struct ContinueReadingButton: View {
    let suggestion: ReadingSuggestion
    var action: () -> Void
    @Environment(\.appTheme) private var theme
    @Environment(\.bibleService) private var bible
    private var translation = TranslationChoice()
    @ScaledMetric(relativeTo: .subheadline) private var titleSize = 16
    @ScaledMetric(relativeTo: .caption) private var subtitleSize = 12

    var body: some View {
        let label = ContinueReadingLabel(suggestion: suggestion, bible: bible, translation: translation.current)
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "book")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(theme.onText)
                    .frame(width: 38, height: 38)
                    .background(theme.text, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 4) {
                        // Keep the navigation word intact; only the book title can truncate.
                        Text("\(label.action) ·")
                            .fixedSize()
                        Text(label.bookName)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Text("\(label.chapter)")
                            .fixedSize()
                    }
                    .font(ReaderFonts.ui(min(titleSize, 20), weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    Text(label.subtitle)
                        .font(ReaderFonts.ui(min(subtitleSize, 14), weight: .semibold))
                        .foregroundStyle(theme.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .foregroundStyle(theme.text)
                .multilineTextAlignment(.leading)
            }
            .padding(.leading, 8)
            .padding(.trailing, 20)
            .frame(height: 52)
            .modifier(IslandBarGlass(shape: Capsule()))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label.accessibilityLabel)
        .accessibilityHint("Opens this chapter")
        .accessibilityIdentifier("island-continue-reading")
    }
}

#Preview {
    ContinueReadingButton(suggestion: ReadingSuggestion(
        kind: .continuing, book: BibleCatalog.books[42], chapter: 4, read: 3
    )) {}
    .padding()
    .background(Earthy.sea)
}
