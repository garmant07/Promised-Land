import SwiftData
import SwiftUI
import UIKit

nonisolated struct PreparedScriptureBlock: Identifiable, Sendable {
    let id: Int
    let block: ScriptureBlock
    let tokens: [ScriptureWordToken]
}

struct ScriptureDocumentText: View {
    @Binding var selectedVerseNumbers: Set<Int>
    let blocks: [PreparedScriptureBlock]
    let readerTheme: ReaderTheme
    let fontScale: CGFloat
    let verseLineSpacing: CGFloat
    let attachedMomentsByVerse: [Int: [Moment]]
    let highlightColorByVerse: [Int: String]
    let navigationTarget: ReaderNavigationRequest?
    let navigationGlowOpacity: Double
    let onTapAttachedIcon: ([Moment]) -> Void
    let onVerseSelectionChanged: () -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(blocks) { prepared in
                ScriptureBlockView(
                    prepared: prepared,
                    selectedVerseNumbers: $selectedVerseNumbers,
                    readerTheme: readerTheme,
                    fontScale: fontScale,
                    verseLineSpacing: verseLineSpacing,
                    attachedMomentsByVerse: attachedMomentsByVerse,
                    highlightColorByVerse: highlightColorByVerse,
                    navigationTarget: navigationTarget,
                    navigationGlowOpacity: navigationGlowOpacity,
                    onTapAttachedIcon: onTapAttachedIcon,
                    onVerseSelectionChanged: onVerseSelectionChanged
                )
                .id(scriptureBlockScrollAnchorID(prepared.id))
            }
        }
    }
}

private struct ScriptureBlockView: View {
    let prepared: PreparedScriptureBlock
    @Binding var selectedVerseNumbers: Set<Int>
    let readerTheme: ReaderTheme
    let fontScale: CGFloat
    let verseLineSpacing: CGFloat
    let attachedMomentsByVerse: [Int: [Moment]]
    let highlightColorByVerse: [Int: String]
    let navigationTarget: ReaderNavigationRequest?
    let navigationGlowOpacity: Double
    let onTapAttachedIcon: ([Moment]) -> Void
    let onVerseSelectionChanged: () -> Void

    var body: some View {
        switch prepared.block {
        case .heading(let text, let kind):
            ScriptureHeadingView(text: text, kind: kind, readerTheme: readerTheme, fontScale: fontScale, isFirst: prepared.id == 0)
        case .paragraph(let style, _):
            ScriptureTokenFlowView(
                tokens: prepared.tokens,
                selectedVerseNumbers: $selectedVerseNumbers,
                readerTheme: readerTheme,
                fontScale: fontScale,
                verseLineSpacing: verseLineSpacing,
                attachedMomentsByVerse: attachedMomentsByVerse,
                highlightColorByVerse: highlightColorByVerse,
                navigationTarget: navigationTarget,
                navigationGlowOpacity: navigationGlowOpacity,
                onTapAttachedIcon: onTapAttachedIcon,
                onVerseSelectionChanged: onVerseSelectionChanged
            )
            .padding(.leading, style == .blockIndent ? 20 * fontScale : 0)
            .padding(.bottom, 12 * fontScale)
        case .poetryLine(let indent, let centered, _):
            ScriptureTokenFlowView(
                tokens: prepared.tokens,
                selectedVerseNumbers: $selectedVerseNumbers,
                readerTheme: readerTheme,
                fontScale: fontScale,
                verseLineSpacing: verseLineSpacing,
                attachedMomentsByVerse: attachedMomentsByVerse,
                highlightColorByVerse: highlightColorByVerse,
                navigationTarget: navigationTarget,
                navigationGlowOpacity: navigationGlowOpacity,
                onTapAttachedIcon: onTapAttachedIcon,
                onVerseSelectionChanged: onVerseSelectionChanged
            )
            .padding(.leading, centered ? 0 : CGFloat(max(indent - 1, 0)) * 20 * fontScale)
            .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
            .padding(.bottom, 2 * fontScale)
        case .stanzaBreak:
            Color.clear.frame(height: 12 * fontScale)
        }
    }
}

private struct ScriptureTokenFlowView: View {
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2) private var markerSize: CGFloat = 11
    @ScaledMetric(relativeTo: .body) private var wordSpacing: CGFloat = 4
    let tokens: [ScriptureWordToken]
    @Binding var selectedVerseNumbers: Set<Int>
    let readerTheme: ReaderTheme
    let fontScale: CGFloat
    let verseLineSpacing: CGFloat
    let attachedMomentsByVerse: [Int: [Moment]]
    let highlightColorByVerse: [Int: String]
    let navigationTarget: ReaderNavigationRequest?
    let navigationGlowOpacity: Double
    let onTapAttachedIcon: ([Moment]) -> Void
    let onVerseSelectionChanged: () -> Void

    var body: some View {
        FlowLayout(horizontalSpacing: 0, verticalSpacing: verseLineSpacing * fontScale) {
            ForEach(tokens) { token in
                ScriptureWordTokenView(
                    token: token,
                    readerTheme: readerTheme,
                    bodyFont: .system(size: bodySize * fontScale),
                    omittedFont: .system(size: bodySize * fontScale),
                    markerFont: .system(size: markerSize * fontScale, weight: .semibold),
                    fontScale: fontScale,
                    wordSpacing: wordSpacing,
                    verticalHighlightPadding: verseLineSpacing * fontScale / 2,
                    isSelected: selectedVerseNumbers.contains(token.verseNumber),
                    attachedMomentCount: attachedMomentsByVerse[token.verseNumber]?.count ?? 0,
                    highlightColorHex: highlightColorByVerse[token.verseNumber],
                    previousTokenColorHex: token.previousVerseNumber.flatMap { highlightColorByVerse[$0] },
                    nextTokenColorHex: token.nextVerseNumber.flatMap { highlightColorByVerse[$0] },
                    navigationGlowOpacity: navigationTarget.map {
                        ($0.firstVerse...$0.lastVerse).contains(token.verseNumber) ? navigationGlowOpacity : 0
                    } ?? 0,
                    onTapAttachedIcon: { onTapAttachedIcon(attachedMomentsByVerse[token.verseNumber] ?? []) },
                    onTapVerse: {
                        onVerseSelectionChanged()
                        if selectedVerseNumbers.contains(token.verseNumber) { selectedVerseNumbers.remove(token.verseNumber) }
                        else { selectedVerseNumbers.insert(token.verseNumber) }
                    }
                )
                .modifier(ScriptureVerseScrollAnchorModifier(verseNumber: token.isFirstWordInVerse ? token.verseNumber : nil))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct ScriptureHeadingView: View {
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    let text: String
    let kind: ScriptureHeadingKind
    let readerTheme: ReaderTheme
    let fontScale: CGFloat
    let isFirst: Bool

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(readerTheme.primaryText)
            .padding(.top, topPadding)
            .padding(.bottom, bottomPadding)
    }

    private var font: Font {
        switch kind {
        case .psalmTitle: .system(size: (bodySize - 2) * fontScale).italic()
        case .acrostic: .system(size: (bodySize - 3) * fontScale, weight: .semibold).smallCaps()
        case .section, .subsection: .system(size: (bodySize - 2) * fontScale, weight: .semibold)
        }
    }
    private var topPadding: CGFloat { isFirst ? 0 : (kind == .acrostic ? 20 : (kind == .psalmTitle ? 0 : 24)) * fontScale }
    private var bottomPadding: CGFloat { (kind == .acrostic ? 6 : 8) * fontScale }
}

extension ReaderTheme {
    var wordsOfJesusColor: Color {
        switch self {
        case .light: Color(hex: "8F2025")
        case .sepia: Color(hex: "7A281C")
        case .dark: Color(hex: "FF9E96")
        }
    }

    func wordsOfJesusColor(onHighlight highlightHex: String?) -> Color {
        guard let highlightHex else { return wordsOfJesusColor }
        let background = UIColor(Color(hex: Self.backgroundHex(for: self)))
        let highlight = Self.displayHighlightColor(hex: highlightHex, theme: self)
        let opacity = self == .dark ? HighlightColorDisplay.darkOpacity : HighlightColorDisplay.standardOpacity
        let composite = Self.composite(foreground: highlight, background: background, opacity: opacity)
        let darkForeground = UIColor(Color(hex: "100002"))
        let lightForeground = UIColor(Color(hex: "FFFDFD"))
        let normalForeground = Self.contrast(darkForeground, composite) >= Self.contrast(lightForeground, composite)
            ? darkForeground
            : lightForeground
        let redHex = normalForeground == darkForeground
            ? (self == .sepia ? "7A281C" : "8F2025")
            : "FF9E96"
        let red = UIColor(Color(hex: redHex))
        guard Self.contrast(red, composite) >= 4.5 else { return Color(normalForeground) }
        return Color(red)
    }

    private static func backgroundHex(for theme: ReaderTheme) -> String {
        switch theme { case .light: "FAFAF8"; case .sepia: "F4ECD8"; case .dark: "15171C" }
    }

    private static func displayHighlightColor(hex: String, theme: ReaderTheme) -> UIColor {
        let base = UIColor(Color(hex: HighlightColorOption.normalizedHex(hex)))
        guard theme == .dark else { return base }
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        guard base.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) else { return base }
        return UIColor(
            hue: hue,
            saturation: min(saturation + HighlightColorDisplay.darkSaturationIncrease, 1),
            brightness: min(brightness + HighlightColorDisplay.darkBrightnessIncrease, 1),
            alpha: 1
        )
    }

    private static func composite(foreground: UIColor, background: UIColor, opacity: CGFloat) -> UIColor {
        let foreground = components(foreground)
        let background = components(background)
        return UIColor(
            red: foreground.0 * opacity + background.0 * (1 - opacity),
            green: foreground.1 * opacity + background.1 * (1 - opacity),
            blue: foreground.2 * opacity + background.2 * (1 - opacity),
            alpha: 1
        )
    }

    private static func contrast(_ first: UIColor, _ second: UIColor) -> CGFloat {
        let firstLuminance = luminance(first)
        let secondLuminance = luminance(second)
        return (max(firstLuminance, secondLuminance) + 0.05) / (min(firstLuminance, secondLuminance) + 0.05)
    }

    private static func luminance(_ color: UIColor) -> CGFloat {
        let values = components(color)
        func linear(_ value: CGFloat) -> CGFloat {
            value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(values.0) + 0.7152 * linear(values.1) + 0.0722 * linear(values.2)
    }

    private static func components(_ color: UIColor) -> (CGFloat, CGFloat, CGFloat) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return (red, green, blue)
    }
}
