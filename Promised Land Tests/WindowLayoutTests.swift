import Foundation
import Testing
import CoreGraphics
@testable import Promised_Land

/// Which layout a window gets is decided by its width alone (never the device), with one rule
/// shared by the reader, popovers and sheets.
struct WindowLayoutTests {
    @Test("Layout is chosen by window width, 700 pt and over is wide", arguments: [
        (375.0, false), (507.0, false), (639.0, false), (694.0, false), (699.9, false),
        (700.0, true), (744.0, true), (1024.0, true), (1366.0, true)
    ])
    func widthPolicy(width: Double, wide: Bool) {
        #expect(WindowLayout.isWide(width: width) == wide)
    }

    @Test("Bad widths never count as wide")
    func badWidths() {
        #expect(!WindowLayout.isWide(width: .nan))
        #expect(!WindowLayout.isWide(width: .infinity))
        #expect(!WindowLayout.isWide(width: 0))
        #expect(!WindowLayout.isWide(width: -10))
    }

    @Test("Narrow windows keep the iPhone reader numbers, even on an iPad")
    func narrowReaderMetrics() {
        for size in [CGSize(width: 375, height: 812), CGSize(width: 507, height: 1024), CGSize(width: 694, height: 1000), CGSize(width: 320, height: 300)] {
            let metrics = ReaderMetrics(windowSize: size)
            #expect(!metrics.isWide)
            #expect(metrics.sideMargin == 28)
            #expect(metrics.topBarMargin == 16)
            #expect(metrics.buttonSize == 44)
            #expect(metrics.counterHeight == 66)
            #expect(metrics.counterMaxWidth == .infinity)
            #expect(metrics.sizeKey == ReaderSettings.size)
            #expect(metrics.defaultTextSize == 19)
        }
    }

    @Test("iPad portrait: 40 pt margins, 50 pt buttons, 54 pt counter up to 560 pt, 22 pt text")
    func portraitMetrics() {
        let metrics = ReaderMetrics(windowSize: CGSize(width: 1032, height: 1376))
        #expect(metrics.isWide && !metrics.isLandscape)
        #expect(metrics.sideMargin == 40)
        #expect(metrics.topBarMargin == 40)
        #expect(metrics.buttonSize == 50)
        #expect(metrics.counterHeight == 54)
        #expect(metrics.counterMaxWidth == 560)
        #expect(metrics.finishMaxWidth == 620)
        #expect(metrics.defaultTextSize == 22)
        #expect(metrics.sizeKey == ReaderSettings.sizeIPadPortrait)
    }

    @Test("iPad landscape: 56 pt margins and 26 pt text, stored apart from portrait")
    func landscapeMetrics() {
        let metrics = ReaderMetrics(windowSize: CGSize(width: 1376, height: 1032))
        #expect(metrics.isWide && metrics.isLandscape)
        #expect(metrics.sideMargin == 56)
        #expect(metrics.defaultTextSize == 26)
        #expect(metrics.sizeKey == ReaderSettings.sizeIPadLandscape)
        #expect(ReaderSettings.sizeIPadLandscape != ReaderSettings.sizeIPadPortrait)
        #expect(ReaderSettings.sizeIPadLandscape != ReaderSettings.size)
    }

    @Test("A wide window narrowing past 700 pt goes back to the iPhone numbers and the iPhone text size")
    func resizeAcrossThreshold() {
        let wide = ReaderMetrics(windowSize: CGSize(width: 820, height: 1180))
        let narrow = ReaderMetrics(windowSize: CGSize(width: 678, height: 1180))
        #expect(wide.isWide && !narrow.isWide)
        #expect(narrow.sizeKey == ReaderSettings.size)
        #expect(narrow.defaultTextSize == 19)
    }

    @Test("The iPhone text size key is unchanged")
    func phoneKeyUnchanged() {
        #expect(ReaderSettings.size == "reader.textSize")
    }
}
