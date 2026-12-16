import Foundation
import Testing
@testable import Promised_Land

/// Stage 37: every text/background pair the themed screens use must be readable in every theme.
/// Body text and controls need 4.5:1; large titles, non-text graphics and disabled rows 3:1.
@Suite("Stage 37 theme contrast")
struct AppThemeContrastTests {
    private func ratio(_ a: String, _ b: String) -> Double { HighlightPalette.contrast(a, b) }

    /// `top` painted at `alpha` over `base`, as a hex string.
    private func blend(_ top: String, alpha: Double, over base: String) -> String {
        func parts(_ hex: String) -> [Double] {
            let h = hex.replacingOccurrences(of: "#", with: "")
            return stride(from: 0, to: 6, by: 2).map { i in
                let s = h.index(h.startIndex, offsetBy: i)
                return Double(Int(h[s..<h.index(s, offsetBy: 2)], radix: 16) ?? 0)
            }
        }
        let t = parts(top), b = parts(base)
        return (0..<3).map { String(format: "%02X", Int((t[$0] * alpha + b[$0] * (1 - alpha)).rounded())) }.joined()
    }

    @Test("Text, secondary, detail, faded and accent read on page, card and chip", arguments: ReaderTheme.allCases)
    func textOnSurfaces(theme: ReaderTheme) {
        let surfaces = [("page", theme.pageHex), ("card", theme.cardHex), ("chip", theme.chipHex)]
        let inks = [("text", theme.textHex), ("secondary", theme.displaySecondaryHex),
                    ("detail", theme.detailHex), ("accent", theme.displayAccentHex)]
        for (inkName, ink) in inks {
            for (surfaceName, surface) in surfaces {
                // On a chip, accent text uses `chipAccent` (checked below).
                if inkName == "accent" && surfaceName == "chip" { continue }
                let value = ratio(ink, surface)
                #expect(value >= 4.5, "\(theme) \(inkName) on \(surfaceName) is \(value)")
            }
        }
    }

    @Test("Accent on a chip uses the chip accent; faded (chevrons, disabled rows) keeps 3:1", arguments: ReaderTheme.allCases)
    func chipAndFaded(theme: ReaderTheme) {
        #expect(ratio(theme.chipAccentHex, theme.chipHex) >= 4.5)
        // Faded is only for chevrons and disabled rows (graphics and inactive controls: 3:1).
        for surface in [theme.pageHex, theme.cardHex, theme.chipHex] {
            #expect(ratio(theme.displayFadedHex, surface) >= 3)
        }
    }

    @Test("Text reads on fields", arguments: ReaderTheme.allCases)
    func textOnField(theme: ReaderTheme) {
        #expect(ratio(theme.textHex, theme.fieldHex) >= 4.5)
        #expect(ratio(theme.displaySecondaryHex, theme.fieldHex) >= 4.5)
    }

    @Test("Filled primary buttons: onText on the text colour", arguments: ReaderTheme.allCases)
    func onTextOnText(theme: ReaderTheme) {
        #expect(ratio(theme.onTextHex, theme.textHex) >= 4.5)
    }

    @Test("The chapter-read cover: page-coloured text on the accent fill", arguments: ReaderTheme.allCases)
    func chapterReadCover(theme: ReaderTheme) {
        let value = ratio(theme.pageHex, theme.displayAccentHex)
        #expect(value >= 4.5, "\(theme) cover text is \(value)")
    }

    @Test("Hairlines are visible against the page and card (3:1 is not required for decoration)", arguments: ReaderTheme.allCases)
    func linesDiffer(theme: ReaderTheme) {
        #expect(theme.lineHex != theme.pageHex)
        #expect(theme.lineHex != theme.cardHex)
    }

    @Test("Rarity badges: theme text on the tinted chip", arguments: ReaderTheme.allCases)
    func rarityBadges(theme: ReaderTheme) {
        // The badge label uses theme.text; the content colour only tints the chip behind it.
        for (name, hex) in [("common", "A9B47C"), ("rare", "7C67A8"), ("legendary", "B07A2A")] {
            let chip = blend(hex, alpha: 0.14, over: theme.cardHex)
            let value = ratio(theme.textHex, chip)
            #expect(value >= 4.5, "\(theme) \(name) rarity label is \(value)")
        }
    }
}
