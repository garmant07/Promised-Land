import SwiftUI

/// The one rule for which layout to use: the width of the app's window, never the device.
/// Under 700 pt (every iPhone, and an iPad's one-third or half Split View, Slide Over and small
/// Stage Manager windows) the app uses the iPhone layout exactly. Wider windows use the iPad layout.
nonisolated enum WindowLayout {
    static let wideThreshold: CGFloat = 700

    static func isWide(width: CGFloat) -> Bool { width.isFinite && width >= wideThreshold }
    static func isLandscape(_ size: CGSize) -> Bool { size.width > size.height }
}

/// The app window's size, set once at the root. Zero (previews, tests) counts as the iPhone layout.
extension EnvironmentValues {
    @Entry var windowSize: CGSize = .zero
}

extension View {
    /// Wide windows: lists, forms and text stay at a readable width, centred. Windows under 700 pt
    /// are narrower than any cap used here, so the iPhone layout is exactly unchanged.
    func readableWidth(_ maxWidth: CGFloat = 700) -> some View {
        frame(maxWidth: maxWidth).frame(maxWidth: .infinity)
    }
}

extension EnvironmentValues {
    var isWideWindow: Bool { WindowLayout.isWide(width: windowSize.width) }
}

/// Reader measurements for the current window. iPhone and narrow windows keep the original numbers.
nonisolated struct ReaderMetrics: Equatable {
    let isWide: Bool
    let isLandscape: Bool

    init(windowSize: CGSize) {
        isWide = WindowLayout.isWide(width: windowSize.width)
        isLandscape = WindowLayout.isLandscape(windowSize)
    }

    /// Text margin: 28 (iPhone), 40 (iPad portrait), 56 (iPad landscape). The top bar uses the same edges on iPad.
    var sideMargin: CGFloat { isWide ? (isLandscape ? 56 : 40) : 28 }
    var topBarMargin: CGFloat { isWide ? sideMargin : 16 }
    var buttonSize: CGFloat { isWide ? 50 : 44 }
    var counterHeight: CGFloat { isWide ? 54 : 66 }
    var counterMaxWidth: CGFloat { isWide ? 560 : .infinity }
    var finishMaxWidth: CGFloat { isWide ? 620 : .infinity }

    /// Which stored size applies: one for iPhone and narrow windows, and one per iPad orientation.
    @MainActor var sizeKey: String { ReaderSettings.sizeKey(wide: isWide, landscape: isLandscape) }
    @MainActor var defaultTextSize: Double { ReaderSettings.defaultSize(wide: isWide, landscape: isLandscape) }
}

extension ReaderSettings {
    static let sizeIPadPortrait = "reader.textSize.ipadPortrait"
    static let sizeIPadLandscape = "reader.textSize.ipadLandscape"

    static func sizeKey(wide: Bool, landscape: Bool) -> String {
        guard wide else { return size }
        return landscape ? sizeIPadLandscape : sizeIPadPortrait
    }

    static func defaultSize(wide: Bool, landscape: Bool) -> Double {
        guard wide else { return 19 }
        return landscape ? 26 : 22
    }
}
