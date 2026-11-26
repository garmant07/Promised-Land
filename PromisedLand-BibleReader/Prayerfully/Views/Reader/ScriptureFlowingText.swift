import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

struct FlowingVersesText: View {
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2) private var markerSize: CGFloat = 11
    @ScaledMetric(relativeTo: .footnote) private var omittedSize: CGFloat = 13
    @ScaledMetric(relativeTo: .body) private var wordSpacing: CGFloat = 4
    @Binding var selectedVerseNumbers: Set<Int>

    let tokens: [ScriptureWordToken]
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
        FlowLayout(
            horizontalSpacing: 0,
            verticalSpacing: verseLineSpacing * fontScale
        ) {
            ForEach(tokens) { token in
                ScriptureWordTokenView(
                    token: token,
                    readerTheme: readerTheme,
                    bodyFont: bodyFont,
                    omittedFont: omittedFont,
                    markerFont: markerFont,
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
                    } ?? 0
                ) {
                    onTapAttachedIcon(attachedMomentsByVerse[token.verseNumber] ?? [])
                } onTapVerse: {
                    toggleVerseSelection(token.verseNumber)
                }
                .modifier(
                    ScriptureVerseScrollAnchorModifier(
                        verseNumber: token.isFirstWordInVerse ? token.verseNumber : nil
                    )
                )
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bodyFont: Font {
        .system(size: bodySize * fontScale, design: .default)
    }

    private var omittedFont: Font {
        .system(size: omittedSize * fontScale, design: .default)
    }

    private var markerFont: Font {
        .system(size: markerSize * fontScale, weight: .semibold, design: .default)
    }

    private func toggleVerseSelection(_ verseNumber: Int) {
        onVerseSelectionChanged()
        if selectedVerseNumbers.contains(verseNumber) {
            selectedVerseNumbers.remove(verseNumber)
        } else {
            selectedVerseNumbers.insert(verseNumber)
        }
    }
}

struct ScriptureWordTokenView: View {
    let token: ScriptureWordToken
    let readerTheme: ReaderTheme
    let bodyFont: Font
    let omittedFont: Font
    let markerFont: Font
    let fontScale: CGFloat
    let wordSpacing: CGFloat
    let verticalHighlightPadding: CGFloat
    let isSelected: Bool
    let attachedMomentCount: Int
    let highlightColorHex: String?
    let previousTokenColorHex: String?
    let nextTokenColorHex: String?
    let navigationGlowOpacity: Double
    let onTapAttachedIcon: () -> Void
    let onTapVerse: () -> Void

    var body: some View {
        let isRunStart = highlightColorHex != nil && previousTokenColorHex != highlightColorHex
        let isRunEnd = highlightColorHex != nil && nextTokenColorHex != highlightColorHex

        HStack(alignment: .firstTextBaseline, spacing: 0) {
            if token.isFirstWordInVerse {
                Text("\(token.verseNumber) ")
                    .font(markerFont)
                    .foregroundStyle(readerTheme.secondaryText)
                    .baselineOffset(6 * fontScale)
                    .onTapGesture(perform: onTapVerse)

                if attachedMomentCount > 0 {
                    Button(action: onTapAttachedIcon) {
                        Image(systemName: "link.circle.fill")
                            .font(markerFont)
                            .foregroundStyle(readerTheme.secondaryText)
                            .baselineOffset(5 * fontScale)
                            .padding(.trailing, 2)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(attachedMomentCount == 1 ? "Open attached entry" : "Choose attached entry")
                }
            }

            tokenText
                .underline(isSelected, color: readerTheme.activeTint)
                .onTapGesture(perform: onTapVerse)
        }
        .padding(.horizontal, wordSpacing * fontScale / 2)
        .padding(.vertical, verticalHighlightPadding)
        .background {
            if navigationGlowOpacity > 0 {
                PrayerfullyTheme.Palette.prayerBlue
                    .opacity(navigationGlowOpacity)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            } else if let highlightColorHex {
                let displayStyle = HighlightColorDisplay.style(forStoredHex: highlightColorHex, readerTheme: readerTheme)
                displayStyle.color
                    .opacity(displayStyle.opacity)
                    .clipShape(
                        .rect(
                            topLeadingRadius: isRunStart ? 4 : 0,
                            bottomLeadingRadius: isRunStart ? 4 : 0,
                            bottomTrailingRadius: isRunEnd ? 4 : 0,
                            topTrailingRadius: isRunEnd ? 4 : 0
                        )
                    )
            }
        }
        .contentShape(Rectangle())
    }

    private var tokenText: Text {
        var attributed = AttributedString()
        for segment in token.segments {
            let font = token.isOmittedVerse
                ? omittedFont
                : (segment.isDivineName ? bodyFont.smallCaps() : bodyFont)
            let color = token.isOmittedVerse
                ? readerTheme.secondaryText
                : (segment.isWordsOfJesus
                    ? readerTheme.wordsOfJesusColor(onHighlight: highlightColorHex)
                    : readerTheme.primaryText)
            var part = AttributedString(segment.text)
            part.font = font
            part.foregroundColor = color
            attributed.append(part)
        }
        return Text(attributed)
    }
}
