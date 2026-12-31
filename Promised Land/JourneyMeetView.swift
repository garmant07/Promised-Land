import SwiftUI

/// Which journeys' "Meet" cards have been shown, kept as a set of journey IDs in UserDefaults.
/// Reset progress clears it. Under `-uiTestStore`, `AppPreferences.defaults` is the isolated test suite.
enum JourneyMeetSeen {
    static func seen(in defaults: UserDefaults = AppPreferences.defaults) -> Set<String> {
        Set(defaults.stringArray(forKey: StorageKeys.journeyMeetSeen) ?? [])
    }

    static func isSeen(_ id: String, in defaults: UserDefaults = AppPreferences.defaults) -> Bool {
        seen(in: defaults).contains(id)
    }

    static func mark(_ id: String, in defaults: UserDefaults = AppPreferences.defaults) {
        defaults.set(seen(in: defaults).union([id]).sorted(), forKey: StorageKeys.journeyMeetSeen)
    }

    static func reset(in defaults: UserDefaults = AppPreferences.defaults) {
        defaults.removeObject(forKey: StorageKeys.journeyMeetSeen)
    }

    /// Meet opens by itself the first time a journey with visible Meet cards is opened.
    static func shouldOpenAutomatically(_ journey: CharacterJourney, in defaults: UserDefaults = AppPreferences.defaults,
                                        showsDrafts: Bool = ContentGate.showsDrafts) -> Bool {
        !journey.meetCards(showsDrafts: showsDrafts).isEmpty && !isSeen(journey.id, in: defaults)
    }
}

/// "Meet Paul": up to three short cards about the character, shown full screen over the journey map.
/// Start journey, Skip and back all close it, and all mark it as seen.
struct JourneyMeetView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let journey: CharacterJourney
    let cards: [JourneyBiographyCard]
    let onClose: () -> Void

    @State private var index: Int
    @State private var movingForward = true
    @State private var sourcesInfo: JourneySourcesInfo?

    /// `startIndex` is for previews; the app always starts on the first card.
    init(journey: CharacterJourney, cards: [JourneyBiographyCard], startIndex: Int = 0, onClose: @escaping () -> Void) {
        self.journey = journey
        self.cards = cards
        self.onClose = onClose
        _index = State(initialValue: max(0, min(startIndex, cards.count - 1)))
    }

    private var isLast: Bool { index >= cards.count - 1 }
    private var card: JourneyBiographyCard { cards[min(index, cards.count - 1)] }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    cardView
                        .id(index)
                        .transition(reduceMotion ? .identity : .asymmetric(
                            insertion: .move(edge: movingForward ? .trailing : .leading).combined(with: .opacity),
                            removal: .move(edge: movingForward ? .leading : .trailing).combined(with: .opacity)))
                    dots
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            // A sideways swipe changes card. Vertical drags still scroll.
            .simultaneousGesture(DragGesture(minimumDistance: 30).onEnded { drag in
                guard abs(drag.translation.width) > abs(drag.translation.height) * 1.5 else { return }
                go(drag.translation.width < 0 ? 1 : -1)
            })
        }
        .safeAreaInset(edge: .bottom) { bottomButton }
        .themedScreen()
        .sheet(item: $sourcesInfo) { JourneySourcesSheet(info: $0) }
    }

    // MARK: Pieces

    private var topBar: some View {
        HStack {
            Button(action: close) {
                Image(systemName: "chevron.left").font(.headline.weight(.semibold)).foregroundStyle(theme.text)
                    .frame(width: 44, height: 44).background(theme.chip, in: Circle())
            }
            .accessibilityLabel("Back to the journey")
            .accessibilityIdentifier("journey-meet-back")
            Spacer()
            DraftBadge(item: journey)
            Spacer()
            // On the last card Skip is hidden but keeps its space, so the Draft badge stays centred.
            Button("Skip", action: close)
                .font(.headline).foregroundStyle(theme.secondary)
                .frame(minWidth: 44, minHeight: 44)
                .opacity(isLast ? 0 : 1)
                .disabled(isLast)
                .accessibilityHidden(isLast)
                .accessibilityIdentifier("journey-meet-skip")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var header: some View {
        HStack(spacing: 14) {
            CharacterFigure(id: journey.characterId, look: Avatar(config: AvatarPresets.config(for: journey.characterId)))
                .frame(width: 76, height: 112)
            VStack(alignment: .leading, spacing: 4) {
                Text("MEET").font(.subheadline.weight(.heavy)).tracking(1.5).foregroundStyle(theme.accent)
                Text(journey.name).font(.system(.largeTitle, weight: .heavy)).foregroundStyle(theme.text)
                    .minimumScaleFactor(0.7)
                Text(journey.subtitle).font(.subheadline).foregroundStyle(theme.secondary)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Meet \(journey.name). \(journey.subtitle)")
        // Marks the Meet screen for UI tests. Kept off the whole screen so the buttons keep their own identifiers.
        .accessibilityIdentifier("journey-meet")
    }

    private var cardView: some View {
        let sources = journey.sources(for: card.sourceIDs)
        return VStack(alignment: .leading, spacing: 14) {
            Text("\(index + 1) OF \(cards.count) · \(card.title.uppercased())")
                .font(.footnote.weight(.heavy)).tracking(0.8).foregroundStyle(theme.accent)
            Text(card.text).font(.body).lineSpacing(6).foregroundStyle(theme.text)
            HStack(alignment: .center, spacing: 12) {
                Text(card.references.joined(separator: " · "))
                    .font(.footnote).foregroundStyle(theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !sources.isEmpty {
                    JourneySourcesButton(count: sources.count) {
                        sourcesInfo = JourneySourcesInfo(title: "Meet \(journey.name) · \(card.title)",
                                                         sources: sources, references: card.references, item: journey)
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(theme.chip, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Card \(index + 1) of \(cards.count), \(card.title)")
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(cards.indices, id: \.self) { i in
                Capsule().fill(i == index ? theme.text : theme.faded.opacity(0.5))
                    .frame(width: i == index ? 22 : 8, height: 8)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private var bottomButton: some View {
        Button {
            if isLast { close() } else { go(1) }
        } label: {
            Text(isLast ? "Start journey" : "Next")
                .font(.headline.weight(.bold))
                .foregroundStyle(isLast ? theme.onText : theme.text)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(isLast ? theme.text : theme.card, in: Capsule())
                .overlay(Capsule().stroke(theme.chip, lineWidth: isLast ? 0 : 1.5))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(isLast ? "journey-meet-start" : "journey-meet-next")
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(theme.page)
    }

    /// Start journey, Skip and back all end here: remember Meet was shown, then show the map.
    private func close() {
        JourneyMeetSeen.mark(journey.id)
        onClose()
    }

    /// Moves one card, or stays put at either end. No slide with Reduce Motion.
    private func go(_ step: Int) {
        let next = index + step
        guard cards.indices.contains(next) else { return }
        movingForward = step > 0
        if reduceMotion {
            index = next
        } else {
            withAnimation(.snappy(duration: 0.3)) { index = next }
        }
    }
}

#Preview("Meet Paul") {
    if let paul = CharacterJourneys.journey(id: "paul") {
        JourneyMeetView(journey: paul, cards: paul.biography, onClose: {})
    }
}

#Preview("Meet Paul, last card") {
    if let paul = CharacterJourneys.journey(id: "paul") {
        JourneyMeetView(journey: paul, cards: paul.biography, startIndex: 2, onClose: {})
    }
}
