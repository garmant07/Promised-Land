import Foundation
import SwiftData
import WidgetKit

struct DailyVerseReference: Decodable, Hashable {
    let bookID: String
    let chapter: Int
    let verse: Int

    static let list: [Self] = {
        guard let url = Bundle.main.url(forResource: "VerseOfTheDay", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Self].self, from: data)) ?? []
    }()

    static func reference(for date: Date, calendar: Calendar) -> Self? {
        guard let day = calendar.ordinality(of: .day, in: .year, for: date),
              list.indices.contains(day - 1) else { return nil }
        return list[day - 1]
    }

    func resolve(day: String, bible: any BibleService, translation: BibleTranslation?) -> WidgetSnapshot.Verse? {
        guard let book = BibleCatalog.book(id: bookID) else { return nil }
        let name = bookID == "psalms" ? "Psalm" : book.name
        let reference = "\(name) \(chapter):\(verse)"
        // A cache miss can return the reader's ASV fallback. Use bundled BSB instead.
        for choice in [translation, .bsb].compactMap({ $0 }) {
            let source: any BibleService = choice == .bsb ? LocalBibleService.shared : bible
            guard let text = source.cachedChapter(bookID: bookID, chapter: chapter, translation: choice),
                  text.translation == choice.abbreviation,
                  let line = text.verses.first(where: { $0.number == verse }),
                  !line.text.isEmpty else { continue }
            return .init(day: day, bookID: bookID, chapter: chapter, reference: reference,
                         text: VerseQuote.clean(line.text), translation: text.translation)
        }
        return nil
    }
}

@MainActor
final class WidgetSnapshotWriter {
    static let shared = WidgetSnapshotWriter()
    private var pending: Task<Void, Never>?
    private let url: URL?
    private let reload: () -> Void
    private let defaults: UserDefaults
    private let resetKey = "widgets.progressReset"

    static func requiresIsolation(uiTest: Bool, unitTest: Bool) -> Bool {
        uiTest || unitTest
    }

    static var isolated: Bool {
        requiresIsolation(uiTest: AppPreferences.isUITest,
                          unitTest: ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil ||
                              NSClassFromString("XCTestCase") != nil)
    }

    convenience init() {
        if Self.isolated && !AppPreferences.isUITest {
            guard let temporary = UserDefaults(suiteName: "WidgetTests." + UUID().uuidString) else {
                preconditionFailure("Could not isolate widget test settings")
            }
            self.init(isolated: true, defaults: temporary)
        } else {
            self.init(isolated: Self.isolated, defaults: AppPreferences.defaults)
        }
    }

    init(isolated: Bool, defaults: UserDefaults, groupFile: () -> URL? = { WidgetSnapshot.fileURL },
         reload: @escaping () -> Void = { WidgetCenter.shared.reloadAllTimelines() }) {
        self.defaults = defaults
        if isolated {
            url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + ".json")
            self.reload = {}
        } else {
            url = groupFile()
            self.reload = reload
        }
    }

    func schedule(_ context: ModelContext, immediately: Bool = false) {
        pending?.cancel()
        if immediately {
            refresh(context)
        } else {
            pending = Task { [weak self, weak context] in
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                if let context { self?.refresh(context) }
            }
        }
    }

    func reset() {
        pending?.cancel()
        defaults.set(true, forKey: resetKey)
        if let url, FileManager.default.fileExists(atPath: url.path) {
            do { try FileManager.default.removeItem(at: url) }
            catch { print("Could not clear the widget snapshot.") }
        }
        reload()
    }

    private func refresh(_ context: ModelContext) {
        guard let reads = try? context.fetch(FetchDescriptor<ChapterRead>()) else { return }
        // A background notification after reset must not recreate the deleted snapshot.
        if reads.isEmpty && defaults.bool(forKey: resetKey) { return }
        if !reads.isEmpty { defaults.removeObject(forKey: resetKey) }
        let bible = BibleServices.shared
        let stored = defaults.string(forKey: StorageKeys.bibleTranslation) ?? BibleTranslation.asv.rawValue
        let translation = BibleTranslation.choose(stored: stored, available: bible.translations)
        let progress = GameProgress(reads: reads, quizzes: [], memorised: [])
        let reading = ReadingSuggestion.make(from: progress).map { next in
            let label = ContinueReadingLabel(suggestion: next, bible: bible, translation: translation)
            return WidgetSnapshot.Reading(bookID: next.book.id, chapter: next.chapter, title: label.chapterTitle,
                                          kind: next.kind == .continuing ? .continuing : .suggested,
                                          read: next.read, total: next.book.chapterCount, minutes: label.minutes)
        }
        let now = Date.now
        let calendar = WidgetSnapshot.calendar()
        let verses = (0..<7).compactMap { offset -> WidgetSnapshot.Verse? in
            guard let date = calendar.date(byAdding: .day, value: offset, to: now),
                  let ref = DailyVerseReference.reference(for: date, calendar: calendar) else { return nil }
            return ref.resolve(day: WidgetSnapshot.key(date, calendar: calendar), bible: bible, translation: BibleTranslation(rawValue: stored))
        }
        let snapshot = WidgetSnapshot(readingDays: WidgetSnapshot.days(reads.map(\.date), now: now, calendar: calendar),
                                      reading: reading, theme: defaults.string(forKey: ReaderSettings.theme) ?? "system",
                                      verses: verses)
        do { try write(snapshot) }
        catch { print("Could not save the widget snapshot.") }
    }

    var snapshot: WidgetSnapshot? { WidgetSnapshot.load(from: url) }

    func write(_ value: WidgetSnapshot) throws {
        guard let url, snapshot != value else { return }
        try JSONEncoder().encode(value).write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        reload()
    }
}
