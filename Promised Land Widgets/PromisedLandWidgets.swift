import SwiftUI
import WidgetKit

private struct ReadingProvider: TimelineProvider {
    func placeholder(in context: Context) -> ReadingEntry { .sample() }

    func getSnapshot(in context: Context, completion: @escaping (ReadingEntry) -> Void) {
        completion(context.isPreview ? .sample() : ReadingEntry(date: .now, snapshot: .load(from: WidgetSnapshot.fileURL)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ReadingEntry>) -> Void) {
        let calendar = WidgetSnapshot.calendar()
        let snapshot = WidgetSnapshot.load(from: WidgetSnapshot.fileURL)
        let dates = WidgetSnapshot.timelineDates(now: .now, calendar: calendar)
        let entries = dates.map { ReadingEntry(date: $0, snapshot: snapshot, calendar: calendar) }
        completion(Timeline(entries: entries, policy: dates.dropFirst().first.map { .after($0) } ?? .atEnd))
    }
}

private struct WidgetContent: View {
    let entry: ReadingEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ReadingWidgetView(entry: entry, family: family)
            .containerBackground(for: .widget) {
                if family == .systemSmall || family == .systemMedium {
                    WidgetPalette.resolve(entry.theme, dark: scheme == .dark).color(\.card)
                } else {
                    Color.clear
                }
            }
    }
}

private struct ContinueWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "ContinueReading", provider: ReadingProvider()) { WidgetContent(entry: $0) }
            .configurationDisplayName("Continue reading")
            .description("Your streak and the next chapter.")
            .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
    }
}

private struct DailyVerseWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DailyVerse", provider: ReadingProvider()) { WidgetContent(entry: $0) }
            .configurationDisplayName("Verse of the day")
            .description("A verse each day, your streak and the next chapter.")
            .supportedFamilies([.systemMedium])
    }
}

@main
struct PromisedLandWidgets: WidgetBundle {
    var body: some Widget {
        ContinueWidget()
        DailyVerseWidget()
    }
}
