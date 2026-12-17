import Foundation
import SwiftData
import Testing
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct JournalHomeTests {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Schema(AppSchema.models), configurations:
            ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
    }

    @Test("Grouping includes midnight and the exact seven/thirty day edges, then newest months")
    func dateBoundaries() throws {
        let now = try date(2026, 12, 17, 12)
        let dates = [
            try date(2026, 12, 17), try date(2026, 12, 16, 23),
            try date(2026, 12, 10), try date(2026, 12, 9, 23),
            try date(2026, 11, 17), try date(2026, 11, 16, 23),
            try date(2026, 10, 31, 23)
        ]
        let entries = dates.map { JournalEntry(text: "Words", date: $0) }
        let groups = JournalStore.dateSections(entries, sort: .created, grouped: true, now: now, calendar: calendar)
        #expect(groups.map(\.entries.count) == [1, 2, 2, 1, 1])
        #expect(groups.prefix(3).map(\.title) == ["Today", "Previous 7 days", "Previous 30 days"])
        #expect(groups[3].entries.first?.created == dates[5])
        entries[6].pinned = true
        #expect(JournalStore.dateSections(entries, sort: .created, grouped: true, now: now,
                                         calendar: calendar).first?.title == "Pinned")
        #expect(JournalStore.dateSections(entries, sort: .created, grouped: false).count == 1)
        entries[5].edited = now
        let edited = JournalStore.dateSections(entries, sort: .edited, grouped: true, now: now, calendar: calendar)
        #expect(edited.first(where: { $0.title == "Today" })?.entries.count == 2)
    }

    @Test("Month changes and calendar days, including daylight-saving time, are not fixed seconds")
    func monthAndDaylightSaving() throws {
        let now = try date(2027, 1, 1)
        let entry = JournalEntry(text: "Yesterday", date: try date(2026, 12, 31, 23))
        #expect(JournalStore.dateSections([entry], sort: .created, grouped: true, now: now,
                                         calendar: calendar).first?.title == "Previous 7 days")
        var pacific = Calendar(identifier: .gregorian)
        pacific.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        let dstNow = try #require(pacific.date(from: DateComponents(year: 2026, month: 3, day: 9)))
        let edge = try #require(pacific.date(byAdding: .day, value: -7, to: dstNow))
        entry.created = edge
        #expect(JournalStore.dateSections([entry], sort: .created, grouped: true, now: dstNow,
                                         calendar: pacific).first?.title == "Previous 7 days")
    }

    @Test("Titles use the optional title, otherwise the first nonempty line; previews omit that line")
    func firstLineTitles() {
        let entry = JournalEntry(text: "\nFirst line\nSecond line\nThird")
        #expect(JournalStore.entryTitle(entry) == "First line")
        #expect(JournalStore.entryPreview(entry) == "Second line Third")
        entry.title = "  My title  "
        #expect(JournalStore.entryTitle(entry) == "My title")
        #expect(JournalStore.entryPreview(entry) == "First line Second line Third")
        entry.title = " "
        entry.text = ""
        #expect(JournalStore.entryTitle(entry) == "Untitled")
    }

    @Test("Created, edited-fallback and title sorts differ; recent is always newest first and capped at twenty")
    func sortingAndRecent() throws {
        let container = try container()
        let context = container.mainContext
        let a = JournalEntry(text: "Zebra", date: try date(2026, 12, 1))
        let b = JournalEntry(text: "Beta", date: try date(2026, 12, 2))
        a.edited = try date(2026, 12, 3)
        context.insert(a); context.insert(b)
        try context.save()
        #expect(try JournalStore.homeEntries(in: context, sort: .created).map(\.id) == [b.id, a.id])
        #expect(try JournalStore.homeEntries(in: context, sort: .edited).map(\.id) == [a.id, b.id])
        #expect(try JournalStore.homeEntries(in: context, sort: .title).map(\.id) == [b.id, a.id])
        for index in 0..<23 {
            context.insert(JournalEntry(text: "A\(index)", date: Date.now.addingTimeInterval(Double(index))))
        }
        try context.save()
        let recent = try JournalStore.homeEntries(in: context, filter: .recent, sort: .title)
        #expect(recent.count == 20)
        #expect(recent.first?.text == "A22")
    }

    @Test("All, pinned, book and notebook filters compose without leaking other entries; By book ignores folders")
    func filtersAndCounts() throws {
        let container = try container()
        let context = container.mainContext
        let shelf = JournalShelf(label: "Test")
        context.insert(shelf)
        let notebook = JournalNotebook(name: "Prayer", shelf: shelf)
        context.insert(notebook)
        let other = JournalNotebook(name: "John", shelf: shelf)
        context.insert(other)
        let a = try JournalStore.save(in: context, notebook: notebook, text: "John", bookID: "john")
        let b = try JournalStore.save(in: context, notebook: other, text: "Ruth", bookID: "ruth")
        _ = try JournalStore.save(in: context, notebook: notebook, text: "No reference")
        try JournalStore.setPinned(a, true)
        #expect(try JournalStore.homeEntries(in: context).count == 3)
        #expect(try JournalStore.homeEntries(in: context, filter: .pinned).map(\.id) == [a.id])
        #expect(try JournalStore.homeEntries(in: context, filter: .book("ruth")).map(\.id) == [b.id])
        #expect(try JournalStore.homeEntries(in: context, scope: .notebook(notebook.id, notebook.name)).count == 2)
        #expect(try JournalStore.homeEntries(in: context, scope: .book("john"), filter: .book("ruth")).isEmpty)
        let summary = try JournalStore.journalSummary(in: context)
        #expect(summary.total == 3 && summary.pinned == 1 && summary.recent == 3)
        #expect(summary.books.map(\.id) == ["ruth", "john"])
        #expect(summary.books.map(\.count) == [1, 1])
    }

    @Test("View choice defaults to List and survives a new defaults instance")
    func rememberedView() throws {
        let name = "JournalHomeTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(defaults.string(forKey: JournalHomePreferences.viewKey) ?? JournalHomePreferences.defaultView == "list")
        defaults.set("shelves", forKey: JournalHomePreferences.viewKey)
        let reopened = try #require(UserDefaults(suiteName: name))
        #expect(reopened.string(forKey: JournalHomePreferences.viewKey) == "shelves")
        #expect(JournalHomePreferences.viewKey == "journal.viewAs")
    }

    @Test("Move preserves the words, reference, dates and reading history; delete requires confirmation")
    func moveAndConfirmedDelete() throws {
        let container = try container()
        let context = container.mainContext
        let shelf = JournalShelf(label: "Test")
        context.insert(shelf)
        let first = JournalNotebook(name: "One", shelf: shelf)
        let second = JournalNotebook(name: "Two", shelf: shelf)
        context.insert(first); context.insert(second)
        let entry = try JournalStore.save(in: context, notebook: first, text: "Words", bookID: "john",
                                         chapter: 3, title: "Title", quote: "Quote", verseRuns: "16,18")
        let read = ChapterRead(bookID: "john", chapterNumber: 3)
        context.insert(read)
        try context.save()
        let original = (entry.created, entry.updated, entry.edited, entry.id)
        try JournalStore.moveEntries([entry], to: second, in: context)
        #expect(entry.notebook?.id == second.id)
        #expect(entry.text == "Words" && entry.title == "Title" && entry.quote == "Quote")
        #expect(entry.bookID == "john" && entry.chapter == 3 && entry.verseRuns == "16,18")
        #expect(entry.created == original.0 && entry.updated == original.1 && entry.edited == original.2)
        try JournalStore.deleteEntries([entry], in: context, confirmed: false)
        #expect(try JournalStore.homeEntries(in: context).count == 1)
        try JournalStore.deleteEntries([entry], in: context, confirmed: true)
        #expect(try JournalStore.homeEntries(in: context).isEmpty)
        #expect(try context.fetchCount(FetchDescriptor<ChapterRead>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<JournalNotebook>()) == 2)
    }

    @Test("Five hundred entries fetch, group and switch filters within an interactive budget")
    func fiveHundredEntries() throws {
        let container = try container()
        let context = container.mainContext
        let shelf = JournalShelf(label: "Test")
        context.insert(shelf)
        let notebook = JournalNotebook(name: "My notes", shelf: shelf)
        context.insert(notebook)
        for index in 0..<500 {
            let entry = JournalEntry(bookID: index.isMultiple(of: 2) ? "john" : "ruth",
                                     chapter: 3, text: "Entry \(index)\nA longer thought to return to.",
                                     date: .now.addingTimeInterval(Double(-index * 3600)))
            entry.pinned = index.isMultiple(of: 10)
            entry.notebook = notebook
            context.insert(entry)
        }
        try context.save()
        for filter in [JournalFilter.all, .recent, .pinned, .book("john")] {
            let clock = ContinuousClock()
            let elapsed = try clock.measure {
                let entries = try JournalStore.homeEntries(in: context, filter: filter)
                let sections = JournalStore.dateSections(entries, sort: .edited, grouped: true)
                #expect(!sections.isEmpty)
                _ = try JournalStore.journalSummary(in: context)
                #expect(entries.count == (filter == .all ? 500 : filter == .recent ? 20 : filter == .pinned ? 50 : 250))
            }
            print("STAGE41 500 entries \(filter): \(elapsed)")
            #expect(elapsed < .seconds(0.25))
        }
    }
}
