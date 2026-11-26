import SwiftUI

func bibleReaderSelectionBinding(
    selection: Binding<Set<Int>>,
    passage: ScriptureVersePassage,
    onProgrammaticScrollStarted: @escaping () -> Void,
    scrollToVerse: @escaping (Int) -> Void
) -> Binding<Set<Int>> {
    Binding(
        get: { selection.wrappedValue },
        set: { newSelection in
            guard newSelection != selection.wrappedValue else { return }
            let selectedVerse = newSelection.max()
            let lastVerse = passage.verses.last?.number
            let targetVerse = selectedVerse.map { min($0 + 1, lastVerse ?? $0) }
            let shouldScroll = targetVerse.map { target in
                passage.verses.contains(where: { $0.number == target })
            } ?? false
            if shouldScroll {
                onProgrammaticScrollStarted()
            }
            withAnimation(PrayerfullyTheme.Motion.gentleEase) {
                selection.wrappedValue = newSelection
                if let targetVerse, shouldScroll {
                    scrollToVerse(targetVerse)
                }
            }
        }
    )
}
