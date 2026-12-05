import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

extension ReaderView {
    @ViewBuilder
    var floatingPreviousChapterArrow: some View {
        if previousPosition != nil {
            floatingArrow(systemImage: "chevron.left", accessibilityLabel: "Previous chapter") {
                moveToPage(selectedPage - 1)
            }
        }
    }

    @ViewBuilder
    var floatingNextChapterArrow: some View {
        if nextPosition != nil {
            floatingArrow(systemImage: "chevron.right", accessibilityLabel: "Next chapter") {
                moveToPage(selectedPage + 1)
            }
        }
    }

    func floatingArrow(
        systemImage: String,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(readerTheme.primaryText)
                .frame(width: Layout.arrowButtonSize, height: Layout.arrowButtonSize)
                .background(readerTheme.controlSurface.opacity(0.94), in: Circle())
                .overlay {
                    Circle()
                        .stroke(readerTheme.controlBorder, lineWidth: 1)
                }
                .shadow(color: .black.opacity(readerTheme.shadowOpacity), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .contentShape(Circle())
        .accessibilityLabel(accessibilityLabel)
    }

    func moveToPage(_ page: Int) {
        applyPageChange(to: page, haptic: true)
    }

    func jumpToPosition(_ position: BibleChapterPosition) {
        applyPageChange(to: position.index, haptic: position.index != selectedPage)
        allowsLongPageJump = false
    }

    func applyPageChange(to page: Int, haptic: Bool) {
        guard chapters.indices.contains(page) else { return }

        pageTransitionID += 1
        committedPageOffset = 0
        isPageTransitionAnimating = false
        scrollTracker.reset()

        let didChange = page != selectedPage
        selectedPage = page
        settledPage = page
        if didChange {
            selectedVerseNumbers.removeAll()
        }
        persist(position: chapters[page])
        refreshChapterWindow()
        showArrowsSoon()

        if didChange && haptic {
            fireChapterChangeHaptic()
        }
    }

    func restoreStoredPosition() {
        let translation = ScriptureTranslation(rawValue: storedTranslationCode) ?? .bsb
        storedTranslationCode = translation.rawValue
        selectedPage = BibleChapterPosition.index(bookID: storedBookID, chapter: storedChapter)
        settledPage = selectedPage
        persist(position: chapters[selectedPage])
    }

    func handleChapterScrollActivity(_ isScrolling: Bool) {
        arrowsVisibilityTask?.cancel()
        if isScrolling {
            arrowsVisible = false
        } else {
            showArrowsSoon()
        }
    }

    func handleScrollDragChange(_ isDragging: Bool) {
        scrollTracker.setDragging(isDragging)
    }

    func handleScrollOffsetChange(_ newOffset: CGFloat) {
        scrollTracker.handleOffsetChange(newOffset, threshold: Layout.chromeScrollThreshold, animation: Layout.chromeAnimation)
    }

    func suppressProgrammaticScrollChromeChanges() {
        scrollTracker.suppressProgrammaticScrollChromeChanges()
    }

    func revealChrome() {
        scrollTracker.revealChrome(animation: Layout.chromeAnimation)
    }

    func showArrowsSoon() {
        arrowsVisibilityTask?.cancel()
        arrowsVisibilityTask = Task {
            try? await Task.sleep(for: .milliseconds(180))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                arrowsVisible = true
            }
        }
    }

    func fireChapterChangeHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    func persist(position: BibleChapterPosition) {
        storedBookID = position.book.id
        storedChapter = position.chapter
    }

    func refreshChapterWindow() {
        chapterStore.loadWindow(
            chapters: chapters,
            centerIndex: selectedPage,
            translation: selectedTranslation,
            onlineAvailable: networkStatus.isConnected
        )
    }
}
