import SwiftUI
import WidgetKit

nonisolated struct ReadingEntry: TimelineEntry {
    let date: Date
    let reading: WidgetSnapshot.Reading?
    let theme: String
    let streak: Int
    let verse: WidgetSnapshot.Verse?

    init(date: Date, snapshot: WidgetSnapshot?, calendar: Calendar = WidgetSnapshot.calendar()) {
        self.date = date
        reading = snapshot?.reading
        theme = snapshot?.theme ?? "system"
        streak = snapshot?.streak(at: date, calendar: calendar) ?? 0
        verse = snapshot?.verses.first { $0.day == WidgetSnapshot.key(date, calendar: calendar) }
    }

    static func sample(theme: String = "cream") -> Self {
        let now = Date.now
        let calendar = WidgetSnapshot.calendar()
        let days = (0..<12).compactMap { calendar.date(byAdding: .day, value: -$0, to: now) }
        let sample = WidgetSnapshot(readingDays: WidgetSnapshot.days(days, now: now, calendar: calendar),
                                    reading: .init(bookID: "john", chapter: 4, title: "John 4",
                                                   kind: .continuing, read: 3, total: 21, minutes: 6),
                                    theme: theme, verses: [
                                        .init(day: WidgetSnapshot.key(now, calendar: calendar), bookID: "psalms",
                                              chapter: 23, reference: "Psalm 23:1",
                                              text: "Jehovah is my shepherd; I shall not want.", translation: "ASV")
                                    ])
        return Self(date: now, snapshot: sample)
    }

    var dayUnit: String { streak == 1 ? String(localized: "day") : String(localized: "days") }

    var continueURL: URL? { URL(string: "promisedland://continue") }
    var readingURL: URL? {
        guard let reading else { return nil }
        return URL(string: "promisedland://read/\(reading.bookID)/\(reading.chapter)")
    }
    var verseURL: URL? {
        guard let verse else { return nil }
        return URL(string: "promisedland://read/\(verse.bookID)/\(verse.chapter)")
    }
}

struct ReadingWidgetView: View {
    let entry: ReadingEntry
    let family: WidgetFamily
    @Environment(\.colorScheme) private var scheme
    @ScaledMetric(relativeTo: .body) private var scale = 1.0

    private var palette: WidgetPalette { .resolve(entry.theme, dark: scheme == .dark) }
    private var ink: Color { palette.color(\.text) }
    private var muted: Color { palette.color(\.secondary) }
    private var accent: Color { palette.color(\.accent) }

    private func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size * min(scale, 1.25), weight: weight)
    }

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                VStack(spacing: 0) {
                    Image(systemName: "flame.fill").font(.system(size: 16)).widgetAccentable()
                    Text("\(entry.streak)").font(font(17, .bold))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Streak \(entry.streak) \(entry.dayUnit)")
                .widgetURL(entry.continueURL)
            case .accessoryRectangular:
                rectangular.widgetURL(entry.readingURL)
            case .systemMedium:
                medium
            default:
                small.widgetURL(entry.readingURL)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("Promised Land").font(font(12, .semibold)).opacity(0.8)
            if let reading = entry.reading {
                Group {
                    if let minutes = reading.minutes {
                        Text("\(reading.title) · \(minutes) min")
                    } else {
                        Text(reading.title)
                    }
                }
                .font(font(16, .bold))
                .accessibilityLabel("Continue \(reading.title)")
            } else {
                Text("Open the app to start reading").font(font(12)).lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Promised Land").font(font(16, .bold)).foregroundStyle(ink).lineLimit(2)
            Text("Open the app to start reading").font(font(13)).foregroundStyle(muted).lineLimit(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func progress(_ reading: WidgetSnapshot.Reading, compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: compact ? 4 : 6) {
                Image(systemName: "flame.fill").font(.system(size: 16))
                    .foregroundStyle(entry.streak == 0 ? muted : accent)
                Text("\(entry.streak)").font(font(compact ? 18 : 26, .heavy)).foregroundStyle(ink)
                if !compact { Text(entry.dayUnit).font(font(13, .semibold)).foregroundStyle(muted) }
            }
            Spacer(minLength: 4)
            Text("CONTINUE").font(font(12, .bold)).foregroundStyle(accent)
            Text(reading.title).font(font(compact ? 17 : 20, .heavy)).foregroundStyle(ink)
                .lineLimit(2).padding(.top, 2)
            if !compact, let minutes = reading.minutes {
                Text("about \(minutes) min").font(font(12)).foregroundStyle(muted).padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var small: some View {
        if let reading = entry.reading {
            progress(reading, compact: false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Small widget: \(entry.streak) day streak, continue \(reading.title)")
        } else { empty }
    }

    @ViewBuilder private var medium: some View {
        if let verse = entry.verse, let url = entry.verseURL {
            HStack(spacing: 16) {
                Link(destination: url) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("VERSE OF THE DAY").font(font(12, .bold)).foregroundStyle(accent)
                        Text(verse.text)
                            .font(.system(size: 15 * min(scale, 1.25), design: .serif))
                            .lineLimit(5).minimumScaleFactor(0.75)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                            .foregroundStyle(ink)
                        Text("\(verse.reference) · \(verse.translation)").font(font(12, .bold)).foregroundStyle(muted)
                    }
                    .contentShape(Rectangle())
                }
                .accessibilityLabel("\(verse.text) \(verse.reference) \(verse.translation)")
                if let reading = entry.reading, let destination = entry.continueURL {
                    Rectangle().fill(palette.color(\.line)).frame(width: 1)
                    Link(destination: destination) { progress(reading, compact: true) }
                        .frame(width: 92)
                        .accessibilityLabel("Streak \(entry.streak) \(entry.dayUnit), Continue \(reading.title)")
                }
            }
            .buttonStyle(.plain)
            .multilineTextAlignment(.leading)
        } else if let reading = entry.reading {
            progress(reading, compact: false).widgetURL(entry.continueURL)
        } else { empty }
    }
}

#Preview {
    ReadingWidgetView(entry: .sample(), family: .systemMedium)
        .padding(16).frame(width: 338, height: 158)
        .background(WidgetPalette.resolve("cream", dark: false).color(\.card))
}
