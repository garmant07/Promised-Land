import Foundation
import SwiftUI
import Testing
import WidgetKit
@testable import Promised_Land

@MainActor
struct WidgetTests {
    @Test func actualStoreIsPrivate() throws {
        let store = try #require(MyApp.storeURL).resolvingSymlinksInPath()
        let group = try #require(WidgetSnapshot.groupURL).resolvingSymlinksInPath()
        #expect(!store.pathComponents.starts(with: group.pathComponents))
        #expect(store.pathComponents.starts(with: URL.applicationSupportDirectory.resolvingSymlinksInPath().pathComponents))
        #expect(FileManager.default.fileExists(atPath: store.path))
    }

    @Test func referenceList() throws {
        let list = DailyVerseReference.list
        #expect(list.count == 366)
        #expect(Set(list).count == 366)
        let books = Dictionary(grouping: list, by: \.bookID)
        #expect(books.values.allSatisfy { $0.count <= 40 })
        #expect(books["psalms"] != nil && books["john"] != nil)
        for refs in books.values {
            for ref in refs {
                let verse = try #require(ref.resolve(day: "2026-01-01", bible: LocalBibleService.shared, translation: .bsb))
                #expect(verse.translation == "BSB")
                #expect(!verse.reference.contains("-"))
                #expect(!verse.text.isEmpty)
            }
        }
    }

    @Test func dayOfYear() throws {
        let calendar = WidgetSnapshot.calendar()
        for (year, month, day, index) in [(2024, 2, 29, 59), (2024, 12, 31, 365), (2025, 12, 31, 364), (2026, 1, 1, 0)] {
            let date = try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
            let expected = try #require(DailyVerseReference.list.dropFirst(index).first)
            #expect(DailyVerseReference.reference(for: date, calendar: calendar) == expected)
        }
    }

    @Test func localVerseAndFallback() throws {
        let ref = DailyVerseReference(bookID: "psalms", chapter: 23, verse: 1)
        let bible = MockBibleService()
        for code in ["NIV", "ASV"] {
            bible.cached["psalms.23"] = ChapterText(bookID: "psalms", chapter: 23, translation: code,
                                                     verses: [Verse(number: 1, text: "Fixture")],
                                                     copyright: "", fetched: .now)
            let result = try #require(ref.resolve(day: "2026-12-23", bible: bible, translation: .niv))
            #expect(result.translation == (code == "NIV" ? "NIV" : "BSB"))
            if code == "ASV" { #expect(result.text != "Fixture") }
            #expect(result.reference == "Psalm 23:1")
        }
        #expect(bible.requests == 0)
        #expect(ref.resolve(day: "", bible: LocalBibleService.shared, translation: .kjv)?.translation == "KJV")
        #expect(ref.resolve(day: "", bible: LocalBibleService.shared, translation: .niv)?.translation == "BSB")
        #expect(ref.resolve(day: "", bible: LocalBibleService.shared, translation: nil)?.translation == "BSB")
        #expect(ref.resolve(day: "", bible: LocalBibleService.shared, translation: .asv)?.translation == "ASV")
    }

    @Test func midnightEntries() throws {
        let zone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        let calendar = WidgetSnapshot.calendar(in: zone)
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 16)))
        let dates = WidgetSnapshot.timelineDates(now: now, calendar: calendar)
        #expect(dates.count == 3)
        #expect(dates.dropFirst().allSatisfy { calendar.component(.hour, from: $0) == 0 })
        let verses = dates.compactMap { date in
            DailyVerseReference.reference(for: date, calendar: calendar)?.resolve(
                day: WidgetSnapshot.key(date, calendar: calendar), bible: LocalBibleService.shared, translation: .asv)
        }
        for (days, expected) in [(["2026-03-06"], [1, 0, 0]), (["2026-03-07"], [1, 1, 0])] {
            let snapshot = WidgetSnapshot(readingDays: days, reading: nil, theme: "system", verses: verses)
            let entries = dates.map { ReadingEntry(date: $0, snapshot: snapshot, calendar: calendar) }
            #expect(entries.map(\.streak) == expected)
            #expect(entries.map(\.dayUnit) == expected.map { $0 == 1 ? "day" : "days" })
            #expect(entries.compactMap(\.verse) == verses)
        }
        let history = (-405...1).compactMap { calendar.date(byAdding: .day, value: $0, to: now) }
        #expect(WidgetSnapshot.days(history + [now], now: now, calendar: calendar).count == 400)
    }

    @Test func isolatedSnapshotAndReset() throws {
        #expect(WidgetSnapshotWriter.isolated)
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let uiTest = WidgetSnapshotWriter.requiresIsolation(uiTest: true, unitTest: false)
        #expect(uiTest)
        #expect(!WidgetSnapshotWriter.requiresIsolation(uiTest: false, unitTest: false))
        let writer = WidgetSnapshotWriter(isolated: uiTest, defaults: defaults, groupFile: {
            Issue.record("Touched the production group")
            return nil
        }, reload: { Issue.record("Reloaded real widgets") })
        let entry = ReadingEntry.sample()
        let verse = try #require(entry.verse)
        var snapshot = WidgetSnapshot(readingDays: [verse.day], reading: entry.reading, theme: "clay", verses: [verse])
        let data = try JSONEncoder().encode(snapshot)
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(Set(object.keys) == ["version", "readingDays", "reading", "theme", "verses"])
        #expect(!String(decoding: data, as: UTF8.self).lowercased().contains("journal"))
        #expect(snapshot.version == 1)
        try writer.write(snapshot)
        #expect(writer.snapshot == snapshot)
        writer.reset()
        #expect(writer.snapshot == nil)
        snapshot.version += 1
        try writer.write(snapshot)
        #expect(writer.snapshot == nil)
        writer.reset()
    }

    @Test func widgetLinks() throws {
        let entry = ReadingEntry.sample()
        #expect(AppLink(url: try #require(entry.readingURL)) == .read(ChapterRef(bookID: "john", chapter: 4)))
        #expect(AppLink(url: try #require(entry.verseURL)) == .read(ChapterRef(bookID: "psalms", chapter: 23)))
        #expect(AppLink(url: try #require(entry.continueURL)) == .continueReading)
    }

    @Test func palettes() {
        for theme in ReaderTheme.allCases {
            let colors = WidgetPalette.resolve(theme.rawValue, dark: false)
            #expect(colors.card == theme.cardHex)
            #expect(colors.text == theme.textHex)
            #expect(colors.secondary == theme.displaySecondaryHex)
            #expect(colors.accent == theme.displayAccentHex)
            #expect(colors.line == theme.lineHex)
        }
        #expect(WidgetPalette.resolve("system", dark: true).card == ReaderTheme.night.cardHex)
        #expect(WidgetPalette.resolve("system", dark: false).card == ReaderTheme.cream.cardHex)
    }
}

extension ImageRenderingTests {
    @MainActor @Test func widgetFamilies() throws {
        for theme in ReaderTheme.allCases {
            for large in [false, true] {
                let panel = WidgetPanel(entry: .sample(theme: theme.rawValue))
                    .environment(\.dynamicTypeSize, large ? .accessibility5 : .large)
                let renderer = ImageRenderer(content: panel)
                renderer.scale = 2
                let image = try #require(renderer.uiImage)
                #expect(image.size == CGSize(width: 390, height: 844))
                let png = try #require(image.pngData())
                #expect(png.count > 10_000)
                let name = "Widgets-\(theme.rawValue)\(large ? "-large" : "").png"
                Attachment.record(png, named: name)
            }
        }
    }
}

private struct WidgetPanel: View {
    let entry: ReadingEntry

    var body: some View {
        let card = WidgetPalette.resolve(entry.theme, dark: false).color(\.card)
        VStack(alignment: .leading, spacing: 0) {
            Text("HOME SCREEN").font(.system(size: 13, weight: .bold)).padding(.bottom, 10)
            ReadingWidgetView(entry: entry, family: .systemSmall)
                .padding(16).frame(width: 158, height: 158).background(card, in: RoundedRectangle(cornerRadius: 26))
            ReadingWidgetView(entry: entry, family: .systemMedium)
                .padding(.vertical, 16).padding(.horizontal, 18).frame(width: 338, height: 158)
                .background(card, in: RoundedRectangle(cornerRadius: 26)).padding(.top, 18)
            Text("LOCK SCREEN").font(.system(size: 13, weight: .bold)).padding(.top, 34).padding(.bottom, 10)
            VStack(spacing: 18) {
                Text("9:41").font(.system(size: 72, weight: .semibold))
                HStack(spacing: 12) {
                    ReadingWidgetView(entry: entry, family: .accessoryCircular)
                        .frame(width: 64, height: 64).background(.white.opacity(0.16), in: Circle())
                    ReadingWidgetView(entry: entry, family: .accessoryRectangular)
                        .padding(.horizontal, 12).frame(width: 170, height: 64)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 16))
                }
            }
            .frame(width: 338, height: 202).background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 30))
        }
        .foregroundStyle(.white)
        .padding(.top, 60).frame(width: 390, height: 844, alignment: .top)
        .background(Color(red: 78/255, green: 104/255, blue: 120/255))
    }
}
