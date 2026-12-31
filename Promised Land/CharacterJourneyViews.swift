import SwiftUI
import SwiftData

/// The Journeys sheet: every character journey as a card, shortest first.
struct CharacterJourneysView: View {
    @Environment(\.appTheme) private var theme
    @ProgressQuery private var progress: GameProgress
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    Text("Follow one person's story through the Bible. Finish a journey to welcome them to your island.")
                        .font(.subheadline)
                        .foregroundStyle(theme.secondary)
                    ForEach(CharacterJourneys.all) { journey in
                        NavigationLink(value: JourneyLink(id: journey.id)) {
                            JourneyCardRow(journey: journey, progress: progress.journeyProgress(journey))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("journey-row-\(journey.id)")
                    }
                }
                .padding(16)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .themedScreen()
            .navigationTitle("Journeys")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: JourneyLink.self) { link in
                if let journey = CharacterJourneys.journey(id: link.id) { JourneyMapView(journey: journey) }
            }
            .readingDestinations()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.tint(theme.accent) }
            }
        }
    }
}

/// Opens a journey's map.
struct JourneyLink: Hashable, Identifiable { let id: String }

/// A journey card: portrait (locked until complete), name, rarity, progress and next stop.
struct JourneyCardRow: View {
    @Environment(\.appTheme) private var theme
    let journey: CharacterJourney
    let progress: JourneyProgress
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 14) {
            CharacterFigure(id: journey.characterId, look: Avatar(config: AvatarPresets.config(for: journey.characterId)))
                .frame(width: 56, height: 80)
                .layoutPriority(1)
                .saturation(progress.isComplete ? 1 : 0)
                .opacity(progress.isComplete ? 1 : 0.45)
                .overlay(alignment: .bottomTrailing) {
                    if !progress.isComplete {
                        Image(systemName: "lock.fill").font(.caption).foregroundStyle(theme.secondary)
                            .padding(5).background(theme.page, in: Circle())
                    }
                }
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(journey.name).font(.headline).foregroundStyle(theme.text)
                    RarityBadge(rarity: journey.rarity)
                }
                Text(journey.subtitle).font(.footnote).foregroundStyle(theme.secondary)
                ProgressView(value: progress.fraction)
                    .tint(progress.isComplete ? Earthy.gold : Color.olive)
                Text(progress.isComplete ? "Complete: \(journey.name) walks your island"
                     : "\(progress.read) of \(progress.required) chapters · Next: \(progress.nextStop?.title ?? "")")
                    .font(.caption)
                    .foregroundStyle(theme.secondary)
                    // One line normally; at the largest text sizes the line wraps instead of being cut off.
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(theme.secondary.opacity(0.6))
        }
        .padding(12)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct RarityBadge: View {
    @Environment(\.appTheme) private var theme
    let rarity: Rarity

    var body: some View {
        Text(rarity.title.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(1)
            .foregroundStyle(theme.text)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(color.opacity(0.14), in: Capsule())
    }

    var color: Color {
        switch rarity {
        case .common: Color.olive
        case .rare: Color(hex: "#7C67A8")
        case .legendary: Color(hex: "#B07A2A")
        }
    }
}

// MARK: - The level map

/// One journey as a winding dotted path of stops: done stops filled and glowing, the next one
/// pulsing, your avatar standing on the latest one done; "Continue" opens the next chapter.
struct JourneyMapView: View {
    @Environment(\.appTheme) private var theme
    let journey: CharacterJourney
    @ProgressQuery private var progress: GameProgress
    @CurrentAvatar private var avatar: Avatar
    @State private var openStop: JourneyStopData?
    @State private var readingChapter: ChapterRef?
    /// "Meet <name>" cards: open by themselves the first time, and again from the person button.
    @State private var showMeet: Bool

    private let rowHeight: CGFloat = 118

    init(journey: CharacterJourney) {
        self.journey = journey
        _showMeet = State(initialValue: JourneyMeetSeen.shouldOpenAutomatically(journey))
    }

    var body: some View {
        let p = progress.journeyProgress(journey)
        ScrollView {
            VStack(spacing: 16) {
                header(p)
                path(p)
                if let next = p.nextChapter {
                    Button { readingChapter = next } label: {
                        Label("Continue: \(BibleCatalog.book(id: next.bookID)?.name ?? next.bookID) \(next.chapter)", systemImage: "book")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                HStack(spacing: 6) {
                    Text(journey.reference).font(.caption).foregroundStyle(theme.secondary)
                    DraftBadge(item: journey)
                }
            }
            .padding(16)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .themedScreen()
        .navigationTitle(journey.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !journey.meetCards().isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showMeet = true } label: { Image(systemName: "person.circle") }
                        .accessibilityLabel("Meet \(journey.name)")
                        .accessibilityIdentifier("journey-person")
                }
            }
        }
        .sheet(item: $openStop) { stop in StopCardView(stop: stop, journey: journey) }
        .fullScreenReading(item: $readingChapter)
        .fullScreenCover(isPresented: $showMeet) {
            JourneyMeetView(journey: journey, cards: journey.meetCards()) { showMeet = false }
        }
    }

    private func header(_ p: JourneyProgress) -> some View {
        HStack(spacing: 14) {
            CharacterFigure(id: journey.characterId, look: Avatar(config: AvatarPresets.config(for: journey.characterId)))
                .frame(width: 72, height: 100)
                .saturation(p.isComplete ? 1 : 0)
                .opacity(p.isComplete ? 1 : 0.5)
            VStack(alignment: .leading, spacing: 6) {
                Text(journey.title).font(.serifTitle(.title2)).foregroundStyle(theme.text)
                HStack(spacing: 6) {
                    RarityBadge(rarity: journey.rarity)
                    Text("\(p.read) of \(p.required) chapters").font(.footnote).foregroundStyle(theme.secondary)
                }
                ProgressView(value: p.fraction).tint(p.isComplete ? Earthy.gold : Color.olive)
            }
        }
        .cardStyle()
    }

    private func path(_ p: JourneyProgress) -> some View {
        GeometryReader { geo in
            let points = journey.stops.indices.map { stopPoint($0, width: geo.size.width) }
            let latestDone = journey.stops.lastIndex { p.completedStops.contains($0.id) }
            ZStack(alignment: .topLeading) {
                Canvas { c, _ in
                    guard points.count > 1 else { return }
                    let route = Path { r in
                        r.move(to: points[0])
                        for i in 1..<points.count {
                            let a = points[i - 1], b = points[i]
                            r.addCurve(to: b, control1: CGPoint(x: a.x, y: (a.y + b.y) / 2), control2: CGPoint(x: b.x, y: (a.y + b.y) / 2))
                        }
                    }
                    c.stroke(route, with: .color(Color.lavender.opacity(0.7)), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [2, 11]))
                }
                ForEach(Array(journey.stops.enumerated()), id: \.element.id) { i, stop in
                    let done = p.completedStops.contains(stop.id)
                    let isNext = p.nextStop?.id == stop.id
                    Button { openStop = stop } label: {
                        StopMarker(index: i + 1, done: done, isNext: isNext)
                    }
                    .buttonStyle(.plain)
                    .position(points[i])
                    .accessibilityLabel("\(stop.title), \(done ? "complete" : isNext ? "next" : "not yet")")
                    Text(stop.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(done || isNext ? theme.text : theme.secondary)
                        .multilineTextAlignment(points[i].x < geo.size.width / 2 ? .leading : .trailing)
                        .frame(width: geo.size.width * 0.42, alignment: points[i].x < geo.size.width / 2 ? .leading : .trailing)
                        .position(x: points[i].x < geo.size.width / 2 ? points[i].x + 46 + geo.size.width * 0.21 : points[i].x - 46 - geo.size.width * 0.21,
                                  y: points[i].y)
                        .accessibilityHidden(true)
                }
                if let latestDone {
                    AvatarFigure(avatar: avatar)
                        .frame(width: 34, height: 54)
                        .position(x: points[latestDone].x + 26, y: points[latestDone].y - 30)
                        .accessibilityLabel("You are here")
                }
            }
        }
        .frame(height: CGFloat(journey.stops.count) * rowHeight + 20)
    }

    private func stopPoint(_ i: Int, width: CGFloat) -> CGPoint {
        let left = i % 2 == 0
        return CGPoint(x: width * (left ? 0.22 : 0.78), y: CGFloat(i) * rowHeight + 60)
    }
}

/// A stop on the map: filled and glowing when done, gently pulsing when next.
private struct StopMarker: View {
    @Environment(\.appTheme) private var theme
    let index: Int
    let done: Bool
    let isNext: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            if done { Circle().fill(Earthy.gold.opacity(0.3)).frame(width: 74, height: 74) }
            if isNext {
                Circle().stroke(Color.terracotta.opacity(0.5), lineWidth: 3)
                    .frame(width: 66, height: 66)
                    .scaleEffect(pulse ? 1.15 : 0.95)
                    .opacity(pulse ? 0.3 : 0.9)
            }
            Circle()
                .fill(done ? theme.text : theme.page)
                .frame(width: 52, height: 52)
                .overlay(Circle().stroke(done ? Color.terracotta : (isNext ? Color.terracotta : Color.lavender), lineWidth: 3))
            Text("\(index)").font(.headline.monospacedDigit()).foregroundStyle(done ? theme.onText : theme.text)
        }
        .frame(width: 80, height: 80)
        .contentShape(Circle())
        .onAppear {
            guard isNext, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

/// A stop's context card: the place, its chapters (with read counts), what happened there,
/// what it may have looked like, and a Read button.
struct StopCardView: View {
    @Environment(\.appTheme) private var theme
    let stop: JourneyStopData
    let journey: CharacterJourney
    @ProgressQuery private var progress: GameProgress
    @Environment(\.dismiss) private var dismiss
    @State private var readingChapter: ChapterRef?

    /// Unreviewed text is shown only in DEBUG (with a Draft badge).
    private var showsText: Bool { stop.reviewed || ContentGate.showsDrafts }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        if !stop.placeType.isEmpty && showsText {
                            Text(stop.placeType.uppercased()).font(.caption.weight(.bold)).tracking(1).foregroundStyle(theme.text)
                        }
                        Text(stop.title).font(.serifTitle(.title)).foregroundStyle(theme.text)
                        Text(stop.place).font(.subheadline).foregroundStyle(theme.secondary)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Chapters").font(.headline).foregroundStyle(theme.text)
                        ForEach(chapters, id: \.self) { ref in
                            let n = progress.readCount(ref.bookID, chapter: ref.chapter)
                            Button { readingChapter = ref } label: {
                                HStack {
                                    Image(systemName: n > 0 ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(n > 0 ? theme.text : theme.secondary)
                                    Text("\(BibleCatalog.book(id: ref.bookID)?.name ?? ref.bookID) \(ref.chapter)").foregroundStyle(theme.text)
                                    Spacer()
                                    Text(n == 0 ? "Read" : n == 1 ? "Read once" : "Read \(n) times")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(n == 0 ? theme.accent : theme.secondary)
                                }
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .cardStyle()
                    if showsText {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(stop.happened).font(.body).foregroundStyle(theme.text)
                            if !stop.lookedLike.isEmpty {
                                Text("What it may have looked like").font(.caption.weight(.semibold)).foregroundStyle(theme.secondary)
                                Text(stop.lookedLike).font(.subheadline).italic().foregroundStyle(theme.secondary)
                            }
                            if !stop.whyItMatters.isEmpty {
                                Text("Why it matters").font(.caption.weight(.semibold)).foregroundStyle(theme.secondary)
                                Text(stop.whyItMatters).font(.subheadline).foregroundStyle(theme.text)
                            }
                            HStack(spacing: 6) {
                                Text(stop.reference).font(.caption).foregroundStyle(theme.secondary)
                                DraftBadge(item: stop)
                            }
                        }
                        .cardStyle()
                    } else {
                        Text("Read these chapters to light this stop on \(journey.name)'s journey.")
                            .font(.subheadline).foregroundStyle(theme.secondary)
                    }
                }
                .padding(16)
            }
            .themedScreen()
            .navigationBarTitleDisplayMode(.inline)
            .readingDestinations()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.tint(theme.accent) }
            }
        }
        .fullScreenReading(item: $readingChapter)
    }

    private var chapters: [ChapterRef] {
        var out: [ChapterRef] = []
        for span in stop.spans {
            for ch in span.chapters where out.count < 60 { out.append(ChapterRef(bookID: span.bookID, chapter: ch)) }
        }
        return out
    }
}

#Preview("Journeys") {
    CharacterJourneysView()
        .modelContainer(PreviewData.container)
}

#Preview("Ruth's map") {
    NavigationStack { JourneyMapView(journey: CharacterJourneys.all[0]) }
        .modelContainer(PreviewData.container)
}
