import Foundation
import Testing
@testable import Promised_Land

@MainActor
struct RereadTests {
    private var cutoff: Date {
        Calendar.current.startOfDay(for: Date(timeIntervalSince1970: 1_800_003_600)).addingTimeInterval(12 * 3600)
    }
    private func read(_ chapter: Int = 1, offset: Double, checked: Bool = true, book: String = "ruth") -> ChapterRead {
        ChapterRead(bookID: book, chapterNumber: chapter, date: cutoff.addingTimeInterval(offset), checked: checked)
    }

    @Test("First run stores the full instant once, across subsequent launches")
    func storedCutoff() throws {
        let name = "Stage30Tests-" + UUID().uuidString
        let store = try #require(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        DailyReadRule.start(now: cutoff.addingTimeInterval(0.123), store: store)
        DailyReadRule.start(now: cutoff.addingTimeInterval(86_400), store: store)
        let original = cutoff.addingTimeInterval(0.123)
        #expect(store.double(forKey: DailyReadRule.key) == original.timeIntervalSince1970)
        // Date's conversion between reference epochs may round by a fraction of a microsecond.
        #expect(abs(DailyReadRule.storedStart(in: store).timeIntervalSince(original)) < 0.000001)
    }

    @Test("Three new reads in one local day count once; three local days count three")
    func days() {
        let same = [read(offset: 1), read(offset: 2), read(offset: 3)]
        #expect(DailyReadRule.counted(same, since: cutoff).count == 1)
        let separate = [read(offset: 1), read(offset: 86_401), read(offset: 172_801)]
        #expect(DailyReadRule.counted(separate, since: cutoff).count == 3)
        #expect(DailyReadRule.counted(same + [read(2, offset: 2)], since: cutoff).count == 2)
    }

    @Test("Launch-day reads before the exact first-run moment retain all credit")
    func launchDay() {
        let old = [read(offset: -3), read(offset: -2), read(offset: -1)]
        #expect(Calendar.current.isDate(old[0].date, inSameDayAs: cutoff))
        #expect(DailyReadRule.counted(old, since: cutoff).count == 3)
        #expect(DailyReadRule.counted(old + [read(offset: 0), read(offset: 1)], since: cutoff).count == 4)
    }

    @Test("Legacy counts, richness, crowns and journeys are identical, including unchecked reads")
    func legacy() {
        let reads = (1...4).flatMap { chapter in
            [read(chapter, offset: -30), read(chapter, offset: -20), read(chapter, offset: -10, checked: false)]
        }
        let casts = [CrownCasting(cycle: 0, perBook: ["ruth": 1])]
        let before = GameProgress(reads: reads, quizzes: [], memorised: [], castings: casts, dailyRuleStart: .distantFuture)
        let after = GameProgress(reads: reads, quizzes: [], memorised: [], castings: casts, dailyRuleStart: cutoff)
        for chapter in 1...4 {
            #expect(before.readCount("ruth", chapter: chapter) == after.readCount("ruth", chapter: chapter))
            #expect(after.readCount("ruth", chapter: chapter) == 3)
        }
        #expect(before.crownsEarned("ruth") == after.crownsEarned("ruth"))
        #expect(before.crownsAvailable("ruth") == after.crownsAvailable("ruth"))
        #expect(after.crownsAvailable("ruth") >= 0)
        let overcast = GameProgress(reads: reads, quizzes: [], memorised: [],
                                    castings: [CrownCasting(cycle: 0, perBook: ["ruth": 99])], dailyRuleStart: cutoff)
        #expect(overcast.crownsAvailable("ruth") == 0)
        for journey in CharacterJourneys.all { #expect(before.journeyProgress(journey) == after.journeyProgress(journey)) }
        let chapters = reads.map { (book: $0.bookID, chapter: $0.chapterNumber, date: $0.date) }
        let unchecked = reads.filter { !$0.checked }.map { (book: $0.bookID, chapter: $0.chapterNumber) }
        let a = ReadTally(chapters: chapters, unchecked: unchecked, dailyRuleStart: .distantFuture)
        let b = ReadTally(chapters: chapters, unchecked: unchecked, dailyRuleStart: cutoff)
        #expect(a.total == b.total)
        #expect(a.distinct == b.distinct)
        #expect(b.total["ruth"] == 8)
        #expect(PlaceGrowth.richness(totalReads: a.total["ruth"] ?? 0, chapters: 4) == PlaceGrowth.richness(totalReads: b.total["ruth"] ?? 0, chapters: 4))
    }

    @Test("Daily counting preserves each caller's eligibility and first-read volumes")
    func eligibility() {
        let reads = [read(offset: 1, checked: false), read(offset: 2), read(offset: 3)]
        let progress = GameProgress(reads: reads, quizzes: [], memorised: [], dailyRuleStart: cutoff)
        #expect(progress.readCount("ruth", chapter: 1) == 1)
        let tally = ReadTally(chapters: reads.map { ($0.bookID, $0.chapterNumber, $0.date) }, unchecked: [("ruth", 1)], dailyRuleStart: cutoff)
        #expect(tally.total["ruth"] == 1)
        #expect(tally.distinct["ruth"] == 1)
        #expect(!ChapterReadResult.earnsVolume(checkedChapters: [1], chapter: 1))
        #expect(ChapterReadResult.earnsVolume(checkedChapters: [1], chapter: 2))
    }

    @Test("Reread outcomes grow only on a counted read and never earn volumes")
    func outcomes() {
        #expect(ChapterReadResult.screen(firstRead: false, previous: 2, current: 3, completedBook: false) == .rereadEnd)
        #expect(ChapterReadResult.screen(firstRead: false, previous: 3, current: 3, completedBook: false) == .rereadToday)
        #expect(ChapterReadResult.screen(firstRead: true, previous: 0, current: 1, completedBook: true) == .bookDone)
        #expect(ChapterReadResult.screen(firstRead: true, previous: 0, current: 1, completedBook: false) == .chapterRead)
        #expect(!ChapterReadResult.earnsVolume(checkedChapters: [1], chapter: 1))
    }

    @Test("Seed to Harvest levels, dots and star", arguments: 0...6)
    func tiles(count: Int) {
        let tile = SeedToHarvest(count: count)
        #expect(tile.level == min(count, 5))
        #expect(tile.marks == (count >= 5 ? "★" : String(repeating: "•", count: count)))
        #expect(tile.fillHex(onBrown: true) == (count == 0 ? "6B4433" : count >= 5 ? "E9764A" : tile.fillHex()))
    }

    @Test("Book field appears only after a second counted read")
    func field() {
        #expect(!SeedToHarvest.showsField(counts: [0, 1, 1]))
        #expect(SeedToHarvest.showsField(counts: [0, 1, 2]))
    }

    @Test("Milestone text and tiles meet contrast in all themes", arguments: ReaderTheme.allCases)
    func contrast(theme: ReaderTheme) {
        for background in [theme.finishPageHex, theme.finishChipHex] {
            #expect(ReaderContrast.ratio(theme.finishInkHex, background) >= 4.5)
            #expect(ReaderContrast.ratio(theme.milestoneSecondaryHex, background) >= 4.5)
        }
        #expect(ReaderContrast.ratio(theme.freshInkHex, theme.freshFillHex) >= 4.5)
        #expect(ReaderContrast.ratio("3B2417", "FFF9EE") >= 4.5)
        #expect(ReaderContrast.ratio("7A5A45", "FFF9EE") >= 4.5)
        for count in 0...6 {
            let tile = SeedToHarvest(count: count)
            for brown in [false, true] { #expect(ReaderContrast.ratio(tile.inkHex(onBrown: brown), tile.fillHex(onBrown: brown)) >= 4.5) }
        }
    }
}
