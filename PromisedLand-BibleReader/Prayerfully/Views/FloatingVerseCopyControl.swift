import SwiftUI

struct FloatingVerseCopyControl: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let passage: ScriptureVersePassage?
    let selectedVerseNumbers: Set<Int>
    let controlSurface: Color
    let controlBorder: Color
    let activeTint: Color
    let shadowOpacity: Double

    private var isVisible: Bool {
        passage != nil && !selectedVerseNumbers.isEmpty
    }

    var body: some View {
        Group {
            if isVisible {
                VerseCopyButton(
                    passage: passage,
                    selectedVerseNumbers: selectedVerseNumbers,
                    controlSurface: controlSurface,
                    controlBorder: controlBorder,
                    activeTint: activeTint,
                    shadowOpacity: shadowOpacity
                )
                .accessibilitySortPriority(1)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: 680, alignment: .trailing)
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.horizontal, PrayerfullyTheme.Spacing.screenHorizontal)
        .padding(.top, 62 + PrayerfullyTheme.Spacing.lg)
        .animation(
            reduceMotion ? nil : PrayerfullyTheme.Motion.calm(reduceMotion),
            value: isVisible
        )
    }
}
