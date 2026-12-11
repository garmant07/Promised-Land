import SwiftUI
import UIKit

struct SearchFallbackBanner: View {
    let translation: BibleTranslation
    let theme: ReaderTheme
    let retry: () -> Void
    let keep: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "wifi.slash").font(.system(size: 22, weight: .semibold)).foregroundStyle(theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("You're offline").font(ReaderFonts.ui(16, weight: .black))
                Text("Searching the \(translation.abbreviation) needs the internet, so these results are from the built-in ASV.")
                    .font(ReaderFonts.ui(14)).foregroundStyle(theme.detail)
                    .fixedSize(horizontal: false, vertical: true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { retryButton; keepButton }
                    VStack(alignment: .leading, spacing: 8) { retryButton; keepButton }
                }
                .padding(.top, 10)
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 24))
        .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(theme.line, lineWidth: 1) }
    }

    private var retryButton: some View {
        Button("Try \(translation.abbreviation) again", action: retry)
            .font(ReaderFonts.ui(14, weight: .semibold))
            .padding(.horizontal, 14).frame(height: 40)
            .foregroundStyle(theme.onText).background(theme.text, in: Capsule()).buttonStyle(.plain)
    }

    private var keepButton: some View {
        Button("Keep ASV results", action: keep)
            .font(ReaderFonts.ui(14, weight: .semibold))
            .padding(.horizontal, 14).frame(height: 40)
            .foregroundStyle(theme.text).background(theme.chip, in: Capsule()).buttonStyle(.plain)
    }
}

enum BibleSearchSuggestions {
    static func words(for query: String) -> [String] {
        guard !BibleReferenceParser.isReference(query), !query.contains(" "), !query.isEmpty else { return [] }
        let checker = UITextChecker()
        let range = NSRange(query.startIndex..., in: query)
        let misspelling = checker.rangeOfMisspelledWord(in: query, range: range, startingAt: 0, wrap: false, language: "en_US")
        guard misspelling.location != NSNotFound else { return [] }
        var candidates = checker.guesses(forWordRange: range, in: query, language: "en_US") ?? []
        // Prefer repairing an accidental repeated letter over changing a word's singular/plural form.
        let characters = Array(query)
        if characters.count > 1 {
            for index in 1..<characters.count where characters[index] == characters[index - 1] {
                var corrected = characters
                corrected.remove(at: index)
                let word = String(corrected)
                let misspelled = checker.rangeOfMisspelledWord(in: word, range: NSRange(word.startIndex..., in: word),
                                                              startingAt: 0, wrap: false, language: "en_US")
                if misspelled.location == NSNotFound { candidates.insert(word, at: 0) }
            }
        }
        return Array(candidates.filter { $0.lowercased() != query.lowercased() }.prefix(1))
    }

    static let references = ["Psalm 23", "John 10"]
}

struct SearchEmptyView: View {
    let query: String
    let theme: ReaderTheme
    let submit: (String) -> Void
    @State private var suggestions: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                SearchSprout().frame(width: 120, height: 110).accessibilityHidden(true)
                Text("Nothing found for\n“\(query)”")
                    .font(ReaderFonts.ui(28, weight: .black)).multilineTextAlignment(.center)
                    .padding(.top, 18)
                Text("Check the spelling, try fewer words, or type a reference.")
                    .font(ReaderFonts.ui(16)).foregroundStyle(theme.detail)
                    .multilineTextAlignment(.center).lineSpacing(4)
                    .frame(maxWidth: 300).padding(.top, 10)
            }
            .frame(maxWidth: .infinity)
            Text("TRY").font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6)
                .foregroundStyle(theme.secondary).padding(.top, 26).padding(.bottom, 10)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { chips }
                VStack(alignment: .leading, spacing: 8) { chips }
            }
        }
        .task(id: query) { suggestions = BibleSearchSuggestions.words(for: query) }
    }

    @ViewBuilder private var chips: some View {
        ForEach(suggestions, id: \.self) { word in
            Button(word) { submit(word) }
                .font(ReaderFonts.ui(15, weight: .semibold))
                .padding(.horizontal, 16).frame(height: 44)
                .foregroundStyle(theme.onText).background(theme.text, in: Capsule()).buttonStyle(.plain)
        }
        ForEach(BibleSearchSuggestions.references, id: \.self) { reference in
            Button(reference) { submit(reference) }
                .font(ReaderFonts.ui(15, weight: .semibold))
                .padding(.horizontal, 16).frame(height: 44)
                .foregroundStyle(theme.text).background(theme.chip, in: Capsule()).buttonStyle(.plain)
        }
    }
}

private struct SearchSprout: View {
    var body: some View {
        Canvas { context, _ in
            context.fill(Path(ellipseIn: CGRect(x: 12, y: 87, width: 96, height: 18)), with: .color(Color(hex: ReaderTheme.sproutGroundHex)))
            var mound = Path()
            mound.move(to: CGPoint(x: 32, y: 92))
            mound.addCurve(to: CGPoint(x: 60, y: 56), control1: CGPoint(x: 32, y: 70), control2: CGPoint(x: 44, y: 56))
            mound.addCurve(to: CGPoint(x: 88, y: 92), control1: CGPoint(x: 76, y: 56), control2: CGPoint(x: 88, y: 70))
            mound.closeSubpath()
            context.fill(mound, with: .color(Color(hex: SeedToHarvest(count: 2).fillHex())))
            var stem = Path()
            stem.move(to: CGPoint(x: 60, y: 56)); stem.addLine(to: CGPoint(x: 60, y: 30))
            stem.move(to: CGPoint(x: 60, y: 38))
            stem.addQuadCurve(to: CGPoint(x: 40, y: 34), control: CGPoint(x: 48, y: 28))
            stem.move(to: CGPoint(x: 60, y: 34))
            stem.addQuadCurve(to: CGPoint(x: 82, y: 28), control: CGPoint(x: 72, y: 22))
            context.stroke(stem, with: .color(Color(hex: SeedToHarvest(count: 3).fillHex())),
                           style: StrokeStyle(lineWidth: 5, lineCap: .round))
        }
    }
}

#Preview("No results") {
    SearchEmptyView(query: "shepherdd", theme: .cream, submit: { _ in })
        .padding(20).frame(maxHeight: .infinity).background(ReaderTheme.cream.page)
}
