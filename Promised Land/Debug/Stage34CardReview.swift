#if DEBUG
import SwiftUI
import SwiftData

/// Uses the existing Stage 30 in-memory store and the real presentation paths' content.
struct Stage34CardReview: View {
    let kind: String
    let theme: ReaderTheme
    @State private var shown = true
    @State private var session = ChapterFinishSession()
    private let book = BibleCatalog.books[0]
    private let target = VerseActionTarget(verse: 3, text: "And God said, Let there be light: and there was light.",
                                          reference: "Genesis 1:3", translation: "ASV", rect: nil)

    var body: some View {
        ZStack {
            theme.page.ignoresSafeArea()
            ChapterReaderView(book: book, chapter: 1, initialVerse: 1)
            if kind == "Tips", shown {
                FirstTipsView(theme: theme) { shown = false }
            }
        }
        .sheet(isPresented: Binding(get: { shown && kind != "Tips" && kind != "Questions" }, set: { shown = $0 })) {
            switch kind {
            case "Go to": GoToView(currentBook: book, currentChapter: 1, theme: theme, navigate: { _ in shown = false })
            case "Share": VerseShareSheet(target: target)
            default: VerseNoteSheet(target: target, book: book, chapter: 1, theme: theme)
            }
        }
        .readerFinishPresentation(isPresented: Binding(get: { shown && kind == "Questions" }, set: { shown = $0 }), onDismiss: {}) {
            ReadingQuestionView(book: book, chapter: 1, strictMode: false, session: session, passage: nil,
                                onCounted: { _ in shown = false }, onLookAgain: { _ in shown = false })
        }
    }
}

#Preview("Stage 34 card review") {
    if let container = try? Stage30Preview.container() {
        Stage34CardReview(kind: "Go to", theme: .cream)
            .modelContainer(container)
            .environment(\.windowSize, CGSize(width: 1024, height: 1366))
    }
}
#endif
