import Foundation
import SwiftData
import CoreGraphics

/// In-memory container with some progress, for SwiftUI previews.
enum PreviewData {
    static let container: ModelContainer = {
        let container = try! ModelContainer(
            for: Schema(AppSchema.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        for chapter in [1, 2] { context.insert(ChapterRead(bookID: "ruth", chapterNumber: chapter)) }
        context.insert(ChapterRead(bookID: "genesis", chapterNumber: 1, date: .now.addingTimeInterval(-86_400)))
        context.insert(ChapterRead(bookID: "john", chapterNumber: 1))
        context.insert(QuizPass(bookID: "ruth", score: 3))
        context.insert(JournalEntry(bookID: "ruth", chapter: 1, prompt: ReflectionData.general[0],
                                    text: "Ruth's loyalty to Naomi, even when it cost her everything."))
        context.insert(JournalEntry(text: "A free entry: thankful for a quiet morning."))
        do { try JournalStore.backfill(in: context) }
        catch { fatalError("Could not prepare preview journals: \(error)") }
        return container
    }()
}

#if DEBUG
struct DebugGrowthRequest: Equatable {
    let bookID: String
    let chapter: Int

    init(bookID: String, chapter: Int) {
        self.bookID = bookID
        self.chapter = chapter
    }

    init?(argument: String) {
        let parts = argument.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, let chapter = Int(parts[1]), chapter > 0 else { return nil }
        self.init(bookID: String(parts[0]), chapter: chapter)
    }
}

/// DEBUG-only helper so features can be checked in the simulator without tapping.
///
/// Launch arguments (all optional):
///   -resetProgress                       clear stored progress (Simulator only)
///   -skipOnboarding                      mark onboarding as seen
///   -seed ruth:1-4 genesis:1 john:15*3 quiz:ruth memo:ruth journal:ruth.1   (*3 = read three times)
///   -openReading <book:chapter>          open reading at a chapter on launch
///   -openLibrary / -openReflection book:ch   open the journal library or a reflection card
///   -resetProduce                        forget past Collect All / gifts, so produce waits again (use with -seed ruth:1-4*3 jonah:1-4*3)
///   -seedHighlights                      Genesis 1:1-4 highlighted, a note on verse 3
///   -playGrowth <book:chapter>           replay one growth beat after the clouds clear
///   -seedAll <n>                         read every chapter n times (crowns, throne room)
enum DebugSeed {
    static var growthRequest: DebugGrowthRequest? {
        guard let argument = OpenTiming.argument("-playGrowth") else { return nil }
        return DebugGrowthRequest(argument: argument)
    }

    static func apply(to context: ModelContext) {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-resetProgress") {
            #if targetEnvironment(simulator)
            context.resetAllProgress()
            AppPreferences.defaults.removeObject(forKey: StorageKeys.celebrated)
            AppPreferences.defaults.removeObject(forKey: StorageKeys.libraryRevealed)
            AppPreferences.defaults.removeObject(forKey: StorageKeys.journeyStopsSeen)
            AppPreferences.defaults.removeObject(forKey: StorageKeys.journeysCompleted)
            AppPreferences.defaults.removeObject(forKey: StorageKeys.throneRevealed)
            try? context.delete(model: JournalEntry.self)
            try? context.delete(model: VerseHighlight.self)
            #else
            NSLog("WARNING: -resetProgress ignored on a real device; saved data is protected.")
            #endif
        }
        // "-resetProduce" empties the collection and gift history so the baskets fill up again from the seeded
        // reading days. ("-resetProgress" leaves them alone, like Settings → Reset all progress.)
        if args.contains("-resetProduce") {
            #if targetEnvironment(simulator)
            try? context.delete(model: ProduceCollection.self)
            try? context.delete(model: ProduceGift.self)
            try? context.save()
            #else
            NSLog("WARNING: -resetProduce ignored on a real device; saved data is protected.")
            #endif
        }
        if args.contains("-skipOnboarding") {
            AppPreferences.defaults.set(true, forKey: StorageKeys.hasOnboarded)
            if AppPreferences.isUITest {
                // A fresh test store needs a completed avatar too; otherwise the legacy
                // avatar-update cover hides the screen requested by the UI test.
                AvatarProfile.ensure(in: context).apply(AvatarSexRules.defaults(for: .male))
                try? context.save()
            }
        }
        // "-seedHighlights" marks Genesis 1:1-4 in four colours and adds a note on verse 3 (for checking the reader).
        if args.contains("-seedHighlights") {
            let marked = HighlightStore.records(in: context, bookID: "genesis", chapter: 1)
            for (verse, hex) in [(1, "E9B949"), (2, "6FB2C2"), (3, "A98BD1"), (4, "9DB36A")] where marked.isEmpty {
                _ = try? HighlightStore.toggle(in: context, bookID: "genesis", chapter: 1, verse: verse, colorHex: hex,
                                               translation: "ASV", everyTranslation: true)
            }
            let hasNote = ((try? context.fetch(FetchDescriptor<JournalEntry>())) ?? []).contains { $0.bookID == "genesis" && $0.verseStart == 3 }
            if !hasNote, let notebook = try? JournalStore.preferredNotebook(in: context, bookID: "genesis") {
                _ = try? JournalStore.save(in: context, notebook: notebook, text: "“And God said, Let there be light”\n— Genesis 1:3 ASV\n\nLight comes first.",
                                           bookID: "genesis", chapter: 1, verseStart: 3, verseEnd: 3)
            }
        }
        // "-seedAll 2" reads every chapter of the Bible twice (for crowns and the throne room).
        if let i = args.firstIndex(of: "-seedAll"), i + 1 < args.count, let times = Int(args[i + 1]) {
            for book in BibleCatalog.books {
                for chapter in book.chapterNumbers {
                    for k in 0..<times {
                        context.insert(ChapterRead(bookID: book.id, chapterNumber: chapter,
                                                   date: .now.addingTimeInterval(-Double(times - k) * 86_400)))
                    }
                }
            }
            try? context.save()
        }
        guard let start = args.firstIndex(of: "-seed") else { return }
        for token in args[(start + 1)...].prefix(while: { !$0.hasPrefix("-") }) {
            let parts = token.split(separator: ":").map(String.init)
            guard parts.count == 2 else { continue }
            switch parts[0] {
            case "quiz": context.recordQuizAttempt(parts[1], score: 3, passed: true)
            case "quizfail": context.recordQuizAttempt(parts[1], score: 1, passed: false)
            case "open": context.recordBookStarted(parts[1])
            case "memo": context.recordMemorised(parts[1], reference: "debug")
            case "journal":
                // "journal:ruth.1" adds a sample reflection for Ruth 1.
                let ref = parts[1].split(separator: ".")
                context.insert(JournalEntry(bookID: String(ref[0]), chapter: ref.count > 1 ? Int(ref[1]) : nil,
                                            prompt: ReflectionData.general[0], text: "Sample reflection for testing."))
                try? context.save()
            default:
                // "john:15*3" reads John 15 three times, a day apart (most recent today).
                let spec = parts[1].split(separator: "*")
                let times = spec.count == 2 ? max(1, Int(spec[1]) ?? 1) : 1
                for chapter in chapters(String(spec[0])) {
                    for k in 0..<times {
                        context.recordRead(parts[0], chapter, date: .now.addingTimeInterval(-Double(times - 1 - k) * 86_400))
                    }
                }
            }
        }
    }

    /// Parses "1,2,5-7" into [1, 2, 5, 6, 7].
    private static func chapters(_ spec: String) -> [Int] {
        spec.split(separator: ",").flatMap { piece -> [Int] in
            let bounds = piece.split(separator: "-").compactMap { Int($0) }
            if bounds.count == 2, bounds[0] <= bounds[1] { return Array(bounds[0]...bounds[1]) }
            return bounds.count == 1 ? bounds : []
        }
    }
}
#endif
