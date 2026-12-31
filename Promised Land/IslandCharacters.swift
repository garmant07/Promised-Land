import SwiftUI
import SwiftData

/// A character whose journey is complete, strolling on the island near their story's buildings.
struct IslandCharacter: Identifiable, Equatable {
    /// The journey's id (also the character's).
    let id: String
    let characterId: String
    let name: String
    let line: String
    let look: Avatar
    /// Grid centre of the plot they walk around, and how far out they walk.
    let home: CGPoint
    let radius: CGFloat

    /// Where they are at a moment: a slow loop around their home, easing and pausing.
    func position(at time: TimeInterval) -> CGPoint {
        let phase = Double(Island.hash(id) % 628) / 100
        let t = time * 0.16 + phase
        let theta = t + 0.6 * sin(t * 0.7)
        return CGPoint(x: home.x + cos(theta) * radius, y: home.y + sin(theta) * radius)
    }

    func pose(at time: TimeInterval, talking: Bool, reduceMotion: Bool) -> BlockPeoplePictures.Pose {
        let start = position(at: time)
        let next = position(at: time + 0.1)
        let facing = VillagerFacing(dx: next.x - start.x, dy: next.y - start.y)
        return .island(facing: facing, time: time, moving: !talking, reduceMotion: reduceMotion)
    }

    /// Characters to show, from the journeys completed, each beside one of their story's plots.
    static func make(_ journeys: [CharacterJourney], island: Island) -> [IslandCharacter] {
        journeys.map { j in
            let plot = j.homeBooks.lazy.compactMap { id in island.plots.first { $0.bookID == id } }.first
            let line = j.reviewed || ContentGate.showsDrafts ? "\u{201C}\(j.unlockLine)\u{201D} (\(j.unlockReference))" : "Finished \(j.name)'s journey."
            return IslandCharacter(id: j.id, characterId: j.characterId, name: j.name, line: line,
                                   look: Avatar(config: AvatarPresets.config(for: j.characterId)),
                                   home: plot?.centre ?? CGPoint(x: 1, y: 1), radius: CGFloat(plot?.size ?? 2) / 2 + 0.25)
        }
    }
}

/// A Journey character standing in the requested direction.
struct CharacterFigure: View {
    let id: String
    let look: Avatar
    var facing = 1

    var body: some View {
        let people = BlockPeople.shared
        if people.characterIDs.contains(id) {
            BlockPersonCanvas(figure: people.character(id, facing: facing))
                .accessibilityHidden(true)
        } else {
            AvatarView(config: look.config, facing: facing)
        }
    }
}

/// What a character says when tapped, with a link to their journey.
struct SpeechBubble: View {
    @Environment(\.appTheme) private var theme
    let name: String
    let line: String
    /// The content behind the line (for the Draft badge).
    var content: (any ReviewableContent)?
    var onView: () -> Void
    /// How far the tip of the tail hangs below the bubble's bottom edge.
    static let tailHang: CGFloat = 8

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(name).font(.subheadline.weight(.bold)).foregroundStyle(theme.text)
                if let content { DraftBadge(item: content) }
            }
            Text(line)
                .font(.footnote)
                .foregroundStyle(theme.text)
                .fixedSize(horizontal: false, vertical: true)
            Button("View journey", action: onView)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(theme.accent)
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .frame(width: 220, alignment: .leading)
        .background(theme.page, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(alignment: .bottom) {
            Triangle().fill(theme.page).frame(width: 16, height: 9).offset(y: Self.tailHang)
        }
        .shadow(color: theme.accent.opacity(0.15), radius: 8, y: 3)
    }

    private struct Triangle: Shape {
        func path(in r: CGRect) -> Path {
            Path { p in p.move(to: CGPoint(x: r.minX, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.minY)); p.addLine(to: CGPoint(x: r.midX, y: r.maxY)); p.closeSubpath() }
        }
    }
}

// MARK: - Unlock celebration

/// Shown once when a journey is completed and its character comes to your island. Scaled to
/// rarity: a soft sparkle for common, a burst for rare, a golden glow for legendary.
struct CharacterUnlockView: View {
    let journey: CharacterJourney
    var onReveal: (TimeInterval) -> Void = { _ in }
    var onView: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.windowSize) private var windowSize
    private var isWide: Bool { WindowLayout.isWide(width: windowSize.width) }
    @State private var appeared = Date.now
    @State private var revealed = false

    @State private var showsLook = false
    @Environment(\.appTheme) private var theme

    var body: some View {
        ZStack {
            if isWide {
                ReaderIslandBackdrop().ignoresSafeArea()
                Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()
                    .onTapGesture { dismiss() }
            } else {
                theme.characterPage.ignoresSafeArea()
            }
            if journey.rarity == .legendary {
                RadialGradient(colors: [Earthy.gold.opacity(revealed ? 0.45 : 0), .clear], center: .center, startRadius: 10, endRadius: 360)
                    .ignoresSafeArea()
            }
            if !reduceMotion {
                Confetti(start: appeared, count: journey.rarity == .common ? 18 : journey.rarity == .rare ? 70 : 110,
                         golden: journey.rarity == .legendary)
                    .ignoresSafeArea().allowsHitTesting(false)
            }
            ScrollView {
                VStack(spacing: 14) {
                    Text("YOU FINISHED \(journey.title.uppercased())")
                        .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6).foregroundStyle(theme.milestoneSecondary)
                    CharacterFigure(id: journey.characterId, look: Avatar(config: AvatarPresets.config(for: journey.characterId)))
                        .frame(width: 170, height: 220)
                        // Room for the halo's outer ring, so it doesn't paint over the line above.
                        .padding(.vertical, 14)
                        .background {
                            Circle().fill(theme.finishChip).frame(width: 220, height: 220)
                                .overlay { Circle().stroke(theme.finishChip.opacity(0.5), lineWidth: 30).padding(-15) }
                        }
                        .scaleEffect(revealed ? 1 : 0.6).opacity(revealed ? 1 : 0)
                    Text("\(journey.name) joins your island")
                        .font(ReaderFonts.ui(38, weight: .black)).multilineTextAlignment(.center)
                    Text(journey.rarity.title).font(ReaderFonts.ui(13, weight: .black)).tracking(1)
                        .padding(.horizontal, 14).padding(.vertical, 7).background(theme.finishChip, in: Capsule())
                    if journey.reviewed || ContentGate.showsDrafts {
                        VStack(spacing: 8) {
                            Text(journey.unlockLine).font(ReaderFonts.bible(16, choice: .serif)).lineSpacing(6)
                            HStack(spacing: 6) {
                                Text(journey.unlockReference).font(ReaderFonts.ui(13, weight: .black))
                                DraftBadge(item: journey)
                            }
                        }.multilineTextAlignment(.center).foregroundStyle(Color(hex: ReaderTheme.quoteInkHex))
                            .padding(18).frame(maxWidth: .infinity)
                            .background(Color(hex: ReaderTheme.quotePaperHex), in: RoundedRectangle(cornerRadius: 22))
                    }
                    Spacer(minLength: 26)
                    Button("Meet \(journey.name) on my island") { dismiss() }
                        .buttonStyle(FinishActionStyle(theme: theme, onBrown: true))
                    HStack(spacing: 10) {
                        Button("View journey") { dismiss(); onView() }
                            .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true))
                        Button("Try their look") { showsLook = true }
                            .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true))
                    }
                }.padding(.horizontal, 24).padding(.top, 40).padding(.bottom, 24)
            }.scrollIndicators(.hidden)
                .frame(maxWidth: isWide ? 560 : .infinity, maxHeight: isWide ? min(740, max(0, windowSize.height - 64)) : .infinity)
                .background(theme.characterPage)
                .clipShape(RoundedRectangle(cornerRadius: isWide ? 30 : 0))
        }
        .foregroundStyle(theme.finishInk)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showsLook) { CharacterLookPreview(journey: journey) }

        .onAppear {
            guard !revealed else { return }
            // Legendary characters are revealed slowly and reverently.
            let duration = reduceMotion ? 0 : journey.rarity == .legendary ? 1.6 : 0.6
            onReveal(duration)
            withAnimation(.easeOut(duration: duration)) { revealed = true }
        }
    }
}

/// Soft paper confetti drifting down for a few seconds.
private struct Confetti: View {
    let start: Date
    var count = 70
    var golden = false

    var body: some View {
        TimelineView(.animation) { context in
            Canvas { c, size in
                let t = context.date.timeIntervalSince(start)
                guard t < 6 else { return }
                let colours = golden ? [Earthy.gold, Earthy.goldShine, Color.wheat] : [Color.terracotta, Color.lavender, Color.wheat, Color.olive, Earthy.gold]
                for i in 0..<count {
                    let seed = Double(i)
                    let x = (sin(seed * 12.9898) * 43758.5453).truncatingRemainder(dividingBy: 1)
                    let speed = 120 + 80 * abs(sin(seed * 3.1))
                    let y = -20 + (t - abs(sin(seed)) * 0.8) * speed
                    guard y > -20, y < size.height + 20 else { continue }
                    let px = abs(x) * size.width + sin(t * 2 + seed) * 18
                    var g = c
                    g.translateBy(x: px, y: y)
                    g.rotate(by: .radians(t * 3 + seed))
                    g.opacity = max(0, min(1, (6 - t) / 1.5))
                    g.fill(Path(roundedRect: CGRect(x: -4, y: -2.5, width: 8, height: 5), cornerRadius: 1.5),
                           with: .color(colours[i % colours.count]))
                }
            }
        }
    }
}

struct CharacterLookPreview: View {
    @Environment(\.appTheme) private var theme
    let journey: CharacterJourney
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                AvatarView(config: AvatarPresets.config(for: journey.characterId))
                    .frame(width: 170, height: 240)
                Text("\(journey.name)'s look").font(.title.bold())
                Button("Use this look") {
                    AvatarProfile.ensure(in: context).apply(AvatarPresets.config(for: journey.characterId))
                    try? context.save()
                    dismiss()
                }.buttonStyle(PrimaryButtonStyle())
                Button("Keep my look") { dismiss() }.frame(minHeight: 44)
            }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(theme.text).background(theme.page.ignoresSafeArea())
        }
        .preferredColorScheme(.light)
    }
}

#Preview("Character joins") {
    if let journey = CharacterJourneys.all.first {
        CharacterUnlockView(journey: journey, onView: {})
    }
}

extension BlockPeoplePictures.Pose {
    nonisolated static func island(facing: VillagerFacing, time: TimeInterval, moving: Bool,
                                   reduceMotion: Bool) -> Self {
        guard moving, !reduceMotion else { return Self(facing: facing.towardViewer) }
        let tick = Int(floor(time * 5).truncatingRemainder(dividingBy: 4))
        return Self(facing: facing, step: [0, 1, 0, -1][(tick + 4) % 4], walking: true)
    }
}
