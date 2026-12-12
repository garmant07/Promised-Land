#if DEBUG
import SwiftUI
import SwiftData

/// Temporary Stage 30 review harness. Its launch path opens only this in-memory store.
enum Stage30Preview {
    static var enabled: Bool { ProcessInfo.processInfo.arguments.contains("-stage30Screens") }
    static func container() throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV5.self)
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration("Stage30", schema: schema, isStoredInMemoryOnly: true))
        let context = container.mainContext
        let counts = [2, 5, 4, 3, 3, 2, 1, 1, 1, 1, 1, 1, 1, 1]
        for (index, count) in counts.enumerated() {
            for read in 0..<count {
                context.insert(ChapterRead(bookID: "genesis", chapterNumber: index + 1,
                                           date: Date.now.addingTimeInterval(Double(-10 + read) * 86_400)))
            }
        }
        try context.save()
        return container
    }
}

struct Stage30PreviewView: View {
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.clay.rawValue
    @State private var selection: PreviewSelection?
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .clay }
    private let book = BibleCatalog.books[0]
    init() {
        let args = ProcessInfo.processInfo.arguments
        let name = args.firstIndex(of: "-stage30Case").flatMap { index in index + 1 < args.count ? args[index + 1] : nil }
        _selection = State(initialValue: name.map { PreviewSelection(id: $0) })
    }
    private var result: ChapterReadResult {
        ChapterReadResult(growth: ChapterGrowthStep(book: book, step: 14), chapter: 1,
                          firstRead: false, detail: "3 questions answered", streak: 4,
                          previousCount: selection?.id == "Read again today" ? 3 : 2, currentCount: 3, crownChapters: 6)
    }
    var body: some View {
        GeometryReader { geometry in
        NavigationStack {
            List {
                Picker("Theme", selection: $themeRaw) {
                    ForEach(ReaderTheme.allCases, id: \.rawValue) { Text($0.rawValue).tag($0.rawValue) }
                }
                ForEach(["Book field", "Reread reader", "Library", "Go to", "Share", "Note", "Tips", "Questions", "Island", "Chapter read", "Chapter grows a level", "Read again today", "Book finished", "Character joins"], id: \.self) { name in
                    Button(name) { selection = PreviewSelection(id: name) }
                }
            }.navigationTitle("Stage 30 review")
                .fullScreenCover(item: $selection) { selected in
                    NavigationStack {
                        Group {
                            switch selected.id {
                            case "Book field": BookOpeningPage(book: book).readingDestinations()
                            case "Reread reader": ChapterReaderView(book: book, chapter: 1, initialVerse: 1).readingDestinations()
                            case "Library": LibraryHubView(onClose: { selection = nil })
                            case "Island": FullBiblePreviewView { selection = nil }
                            case "Go to", "Share", "Note", "Tips", "Questions":
                                Stage34CardReview(kind: selected.id, theme: theme)
                            case "Chapter read":
                                ChapterReadView(book: book,
                                                result: ChapterReadResult(growth: ChapterGrowthStep(book: book, step: 15), chapter: 15,
                                                                          firstRead: true, detail: "3 questions answered", streak: 4),
                                                theme: theme, onNext: { selection = nil }, onIsland: { selection = nil })
                            case "Chapter grows a level", "Read again today":
                                RereadEndView(book: book, result: result, theme: theme, onNext: { selection = nil }, onField: { selection = PreviewSelection(id: "Book field") })
                            case "Book finished": BookDoneView(book: book, theme: theme, onIsland: { selection = nil }, onNextBook: { _ in selection = nil })
                            default:
                                if let journey = CharacterJourneys.all.first(where: { $0.characterId == "ruth" }) {
                                    CharacterUnlockView(journey: journey, onView: { selection = nil })
                                }
                            }
                        }
                        .toolbar {
                            if !ProcessInfo.processInfo.arguments.contains("-stage30Clean") {
                                ToolbarItem(placement: .topBarTrailing) { Button("Review menu") { selection = nil } }
                            }
                        }
                    }
                }
        }
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            if let i = args.firstIndex(of: "-stage34Theme"), i + 1 < args.count,
               let value = ReaderTheme(rawValue: args[i + 1]) { themeRaw = value.rawValue }
            else { themeRaw = ReaderTheme.clay.rawValue }
        }
        .environment(\.windowSize, geometry.size)
        }
    }
}

private struct PreviewSelection: Identifiable { let id: String }
#Preview { if let container = try? Stage30Preview.container() { Stage30PreviewView().modelContainer(container) } }
#endif
