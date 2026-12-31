import SwiftUI

/// What a Sources sheet shows: the works behind one Meet card or one part of a stop, plus any Bible references.
/// Bible references are shown as references only, never as Bible wording.
struct JourneySourcesInfo: Identifiable {
    /// What the sheet is for, e.g. "Corinth · The world back then" or "Meet Paul · Between two worlds".
    let title: String
    let sources: [JourneySource]
    let references: [String]
    /// Drives the Draft badge (Debug builds only ever show unreviewed content).
    let item: any ReviewableContent

    var id: String { title }

    /// "1 source" or "3 sources", as written on the buttons that open the sheet.
    static func countLabel(_ count: Int) -> String { count == 1 ? "1 source" : "\(count) sources" }
}

/// One line for a source's publication details, e.g. "(Zondervan, 2005), p. 12". Leaves out whatever the file doesn't have.
func journeySourceDetail(_ source: JourneySource) -> String {
    let published = [source.publisher, source.year].filter { !$0.isEmpty }.joined(separator: ", ")
    var line = source.title
    if !published.isEmpty { line += " (\(published))" }
    if !source.pages.isEmpty { line += ", p. \(source.pages)" }
    return line
}

/// The Sources sheet: one row per source (author, degree, title, publisher, year, page), then "The Bible" row.
struct JourneySourcesSheet: View {
    @Environment(\.appTheme) private var theme
    let info: JourneySourcesInfo

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Sources").font(.system(.title, weight: .heavy)).foregroundStyle(theme.text)
                    Spacer()
                    DraftBadge(item: info.item)
                }
                Text(info.title).font(.subheadline).foregroundStyle(theme.secondary).padding(.top, 4)
                ForEach(info.sources, id: \.id) { source in
                    VStack(alignment: .leading, spacing: 4) {
                        (Text(source.author).font(.headline).foregroundStyle(theme.text)
                         + Text(source.degree.isEmpty ? "" : " · \(source.degree)").font(.subheadline).foregroundStyle(theme.secondary))
                        Text(journeySourceDetail(source)).font(.subheadline).italic().foregroundStyle(theme.text)
                    }
                    .accessibilityElement(children: .combine)
                    .padding(.vertical, 14)
                    Divider().overlay(theme.chip)
                }
                if !info.references.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("The Bible").font(.headline).foregroundStyle(theme.text)
                        Text(info.references.joined(separator: " · ")).font(.subheadline).italic().foregroundStyle(theme.text)
                    }
                    .accessibilityElement(children: .combine)
                    .padding(.vertical, 14)
                }
                Text("Every source is by a Christian scholar with an MDiv, ThD, PhD or DPhil.")
                    .font(.footnote).foregroundStyle(theme.secondary)
                    .padding(.top, 10)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 24)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .themedScreen()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .accessibilityIdentifier("journey-sources-sheet")
    }
}

/// The "N sources" pill on a Meet card or a stop's context card.
struct JourneySourcesButton: View {
    @Environment(\.appTheme) private var theme
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(JourneySourcesInfo.countLabel(count))
                .font(.footnote.weight(.bold))
                .foregroundStyle(theme.text)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .overlay(Capsule().stroke(theme.chip, lineWidth: 1).frame(height: 32))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("journey-sources-button")
    }
}

#Preview("Sources") {
    let source = JourneySource(id: "S1", author: "Eckhard J. Schnabel", degree: "PhD", title: "Paul the Missionary",
                               publisher: "IVP Academic", year: "2008", pages: "12–14")
    JourneySourcesSheet(info: JourneySourcesInfo(title: "Meet Paul · Between two worlds", sources: [source],
                                                 references: ["Acts 22:3", "Philippians 3:5"],
                                                 item: CharacterJourneys.all[0]))
}
