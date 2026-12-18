import SwiftUI

enum ProfileRows {
    static let history = SettingsRowSpec(id: "history", label: "Reading history",
        detail: "Every chapter, rereads and your most-read books", symbol: "chart.bar")
    static let basket = SettingsRowSpec(id: "basket", label: "Your basket",
        detail: "Produce you've collected from your island", symbol: "basket")
    static let editIsland = SettingsRowSpec(id: "editIsland", label: "Edit island",
        detail: "Move and place things on your island", symbol: "pencil")
}

struct ProfileCharacterCard: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let avatar: Avatar
    let readingSince: Date?
    let edit: () -> Void
    let share: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            Button(action: edit) {
                ZStack {
                    SandPlot().frame(width: 150, height: 86).offset(y: 40)
                    AvatarFigure(avatar: avatar).frame(width: 80, height: 128).offset(y: -6)
                }
                .frame(height: 150)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit your character")
            Text(avatar.name.isEmpty ? "Your character" : avatar.name)
                .font(.serifTitle(.title2))
                .foregroundStyle(theme.text)
            if let readingSince {
                Text("Reading since \(readingSince.formatted(.dateTime.month(.wide).year()))")
                    .font(.custom("BricolageGrotesque-Regular", size: 14, relativeTo: .subheadline))
                    .foregroundStyle(theme.secondary)
            }
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button("Edit avatar", action: edit)
                Button(action: share) { Label("Share", systemImage: "square.and.arrow.up") }
            }
            .buttonStyle(ProfilePillStyle())
            .padding(.top, 8)
        }
        .cardStyle()
    }
}

struct ProfileStatsGrid: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let streak: Int
    let chapters: Int
    let fraction: Double
    let places: Int

    var body: some View {
        let columns = typeSize.isAccessibilitySize
            ? [GridItem(.flexible())] : [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        LazyVGrid(columns: columns, spacing: 10) {
            ProfileStatTile(value: "\(streak)", label: "day streak", symbol: "flame")
            ProfileStatTile(value: "\(chapters)", label: "chapters this year", symbol: "book.closed")
            ProfileStatTile(value: "\(Int((fraction * 100).rounded(.down)))%", label: "of the Bible", symbol: "chart.pie")
            ProfileStatTile(value: "\(places)", label: "places on your island", symbol: "mappin.and.ellipse")
        }
    }
}

private struct ProfileStatTile: View {
    @Environment(\.appTheme) private var theme
    let value: String
    let label: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(theme.accent)
                .accessibilityHidden(true)
            Text(value)
                .font(.custom("BricolageGrotesque-ExtraBold", size: 26, relativeTo: .title2).monospacedDigit())
                .foregroundStyle(theme.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                .foregroundStyle(theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}

struct ProfileJourneysCard: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let completed: Set<String>
    let open: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            layout {
                Text("Your journeys")
                    .font(.custom("BricolageGrotesque-ExtraBold", size: 17, relativeTo: .headline))
                    .foregroundStyle(theme.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(completed.count) of \(CharacterJourneys.all.count) done")
                    .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                    .foregroundStyle(theme.secondary)
            }
            Text("Follow a person through the Bible. Tap one to open their journey.")
                .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                .foregroundStyle(theme.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 8) {
                    ForEach(CharacterJourneys.all) { journey in
                        let done = completed.contains(journey.id)
                        Button { open(journey.id) } label: {
                            VStack(spacing: 4) {
                                CharacterFigure(id: journey.characterId,
                                                look: Avatar(config: AvatarPresets.config(for: journey.characterId)))
                                    .frame(width: 54, height: 72)
                                    .saturation(done ? 1 : 0)
                                    .opacity(done ? 1 : 0.35)
                                Text(journey.name)
                                    .font(.custom("BricolageGrotesque-SemiBold", size: 11, relativeTo: .caption2))
                                    .foregroundStyle(done ? theme.text : theme.secondary)
                            }
                            .frame(minWidth: 58)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(journey.name), \(done ? "completed" : "not completed"). Open journey")
                    }
                }
            }
        }
        .cardStyle()
    }
}

struct ProfileCrownsCard: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let earned: Int
    let canEnterThrone: Bool
    let seeCrowns: () -> Void
    let throneRoom: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "crown")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(hex: "2B1A10"))
                    .frame(width: 32, height: 32)
                    .background(Color(hex: "E0A43A"), in: RoundedRectangle(cornerRadius: 9))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Crowns")
                        .font(.custom("BricolageGrotesque-ExtraBold", size: 17, relativeTo: .headline))
                        .foregroundStyle(theme.text)
                    Text("\(earned) earned · read a whole book again to earn one")
                        .font(.custom("BricolageGrotesque-Regular", size: 13, relativeTo: .footnote))
                        .foregroundStyle(theme.secondary)
                }
            }
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button("See your crowns", action: seeCrowns)
                if canEnterThrone {
                    Button("Throne room", action: throneRoom)
                }
            }
            .buttonStyle(ProfilePillStyle())
        }
        .cardStyle()
    }
}

/// Compact, themed pills shared by the avatar and crowns cards.
private struct ProfilePillStyle: ButtonStyle {
    @Environment(\.appTheme) private var theme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.custom("BricolageGrotesque-SemiBold", size: 15, relativeTo: .subheadline))
            .foregroundStyle(theme.text)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.horizontal, 10)
            .background(theme.chip.opacity(configuration.isPressed ? 0.6 : 1), in: Capsule())
    }
}

#Preview("Profile sections") {
    ScrollView {
        VStack(spacing: 12) {
            ProfileCharacterCard(avatar: .default, readingSince: .now, edit: {}, share: {})
            ProfileStatsGrid(streak: 12, chapters: 48, fraction: 0.06, places: 9)
            ProfileJourneysCard(completed: []) { _ in }
            ProfileCrownsCard(earned: 3, canEnterThrone: true, seeCrowns: {}, throneRoom: {})
        }
        .padding(16)
    }
    .themedScreen()
}
