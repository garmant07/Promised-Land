import SwiftUI

/// One palette and level rule for every chapter tile.
struct SeedToHarvest: Equatable {
    let count: Int
    var level: Int { min(5, max(0, count)) }
    var title: String { ["Unread soil", "Sown", "Sprouted", "Growing", "Golden grain", "Harvest"][level] }
    var marks: String { level == 5 ? "★" : String(repeating: "•", count: level) }
    func fillHex(onBrown: Bool = false) -> String {
        if onBrown && level == 0 { return "6B4433" }
        if onBrown && level == 5 { return "E9764A" }
        return ["F3E8D4", "DCE4BF", "A9BE7E", "5F8A4A", "C9932E", "8A3B1E"][level]
    }
    func inkHex(onBrown: Bool = false) -> String {
        if level == 0 && onBrown { return "FBEFE2" }
        if level == 3 { return "1A1008" }
        if level == 5 && !onBrown { return "FFF3E6" }
        // The source's white on Growing fails small-text contrast. Dark ink passes.
        return level == 0 || level == 1 ? "3B2417" : "2B1A10"
    }
    static func showsField(counts: [Int]) -> Bool { counts.contains { $0 >= 2 } }
    static func ordinal(_ count: Int) -> String {
        let tens = count % 100
        let suffix = (11...13).contains(tens) ? "th" : [1: "st", 2: "nd", 3: "rd"][count % 10] ?? "th"
        return "\(count)\(suffix)"
    }
    static func timeThrough(_ count: Int) -> String {
        switch count { case 2: "Second time through"; case 3: "Third time through"; case 4: "Fourth time through"; case 5: "Fifth time through"; default: "\(ordinal(count)) time through" }
    }
}

struct SeedTile: View {
    let chapter: Int
    let count: Int
    var onBrown = false
    var size: CGFloat = 46
    var showsNumber = true
    var body: some View {
        let tile = SeedToHarvest(count: count)
        VStack(spacing: max(1, size / 28)) {
            if showsNumber { Text("\(chapter)").font(ReaderFonts.ui(max(10, size * 0.34), weight: .black)) }
            if !tile.marks.isEmpty {
                Text(tile.marks).font(ReaderFonts.ui(max(6, size * 0.12), weight: .black)).tracking(size > 60 ? 2 : 0)
            }
        }
        .foregroundStyle(Color(hex: tile.inkHex(onBrown: onBrown)))
        .frame(width: size, height: size)
        .background(Color(hex: tile.fillHex(onBrown: onBrown)), in: RoundedRectangle(cornerRadius: size * 0.3))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chapter \(chapter), \(tile.title), \(count) counted reads")
    }
}

extension ReaderTheme {
    var milestoneSecondaryHex: String { self == .night ? "D6C3AA" : "F1DCC6" }
    var milestoneSecondary: Color { Color(hex: milestoneSecondaryHex) }
    var freshFillHex: String { self == .night ? "303D22" : "EDF2DC" }
    var freshInkHex: String { self == .night ? "CFDCA4" : "304C1E" }
    static let quotePaperHex = "FFF9EE"
    static let quoteInkHex = "3B2417"
    static let illustrationSkyHex = "F3D9A8"
    static let illustrationSunHex = "F5CE86"
    var characterPage: Color { self == .cream ? Color(hex: "3B2417") : finishPage }
    static let crownHex = "F2AE4E"
}

struct RereadReaderNote: View {
    let count: Int
    let theme: ReaderTheme
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                SeedTile(chapter: 0, count: count, size: 24, showsNumber: false).labelsHidden().accessibilityHidden(true)
                Text("\(SeedToHarvest.ordinal(count + 1)) time reading · \(SeedToHarvest(count: count).title)")
                    .font(ReaderFonts.ui(14, weight: .semibold))
            }
            .padding(10).background(theme.card, in: Capsule())
        }
    }
}

#Preview { HStack { ForEach(0..<6) { SeedTile(chapter: $0 + 1, count: $0) } } }
