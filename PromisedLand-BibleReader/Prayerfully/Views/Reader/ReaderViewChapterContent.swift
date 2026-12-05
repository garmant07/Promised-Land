import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

extension ReaderView {
    var attachedVerseCacheSignature: [String] {
        allAttachedVerses.map {
            "\($0.id.uuidString)|\($0.scriptureCanonicalRef ?? "")|\($0.moment?.id.uuidString ?? "")"
        }
    }

    var highlightCacheSignature: [String] {
        BibleReaderRenderingCache.highlightSignature(for: allVerseHighlights)
    }

    func refreshRenderingCache() {
        renderingCache.refresh(
            chapterReference: chapters[selectedPage].displayReference,
            attachedVerses: allAttachedVerses,
            highlights: allVerseHighlights
        )
    }

    var selectionHighlightColorHex: String? {
        guard !selectedVerseNumbers.isEmpty else { return nil }
        let mapped = selectedVerseNumbers.map { renderingCache.highlightColorByVerse[$0] }
        guard let first = mapped.first, let firstColor = first else { return nil }
        guard mapped.allSatisfy({ $0 == firstColor }) else { return nil }
        return firstColor
    }

    func chapterPager(size: CGSize) -> some View {
        HStack(spacing: 0) {
            chapterPage(for: selectedPage - 1, size: size)
            chapterPage(for: selectedPage, size: size)
            chapterPage(for: selectedPage + 1, size: size)
        }
        .frame(width: size.width * 3, height: size.height)
        .offset(x: -size.width + pagerOffset(for: size.width))
        .frame(width: size.width, height: size.height, alignment: .leading)
        .clipped()
        .contentShape(Rectangle())
        .simultaneousGesture(chapterPagerGesture(width: size.width))
    }

    @ViewBuilder
    func chapterPage(for index: Int, size: CGSize) -> some View {
        if chapters.indices.contains(index) {
            let chapter = chapters[index]
            BibleChapterPage(
                position: chapter,
                translation: selectedTranslation,
                loadingState: chapterStore.state(for: chapter, translation: selectedTranslation),
                readerTheme: readerTheme,
                fontScale: CGFloat(readerFontScale),
                verseLineSpacing: Layout.verseLineSpacing,
                onScrollActivityChanged: handleChapterScrollActivity,
                onScrollDragChanged: handleScrollDragChange,
                onScrollOffsetChanged: handleScrollOffsetChange,
                onProgrammaticScrollStarted: suppressProgrammaticScrollChromeChanges,
                topContentMargin: Layout.readerHeaderHeight,
                bottomContentPadding: chapterScrollBottomPadding,
                selectedVerseNumbers: $selectedVerseNumbers,
                attachedMomentsByVerse: index == selectedPage ? renderingCache.attachedMomentsByVerse : [:],
                highlightColorByVerse: index == selectedPage ? renderingCache.highlightColorByVerse : [:],
                navigationTarget: index == selectedPage ? navigationTarget : nil,
                navigationGlowOpacity: index == selectedPage ? navigationGlowOpacity : 0,
                onTapAttachedIcon: openAttachedMoments,
                onVerseSelectionChanged: revealChrome
            )
            .equatable()
            .frame(width: size.width, height: size.height)
            .clipped()
        } else {
            Color.clear
                .frame(width: size.width, height: size.height)
        }
    }

    func chapterPagerGesture(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: Layout.pageDragMinimumDistance, coordinateSpace: .local)
            .updating($pagerDragTranslation) { value, state, _ in
                guard !isPageTransitionAnimating,
                      isHorizontalPageDrag(value) else {
                    state = 0
                    return
                }
                state = resistedPageTranslation(value.translation.width)
            }
            .onEnded { value in
                handleChapterPagerDragEnded(value, width: width)
            }
    }

    func pagerOffset(for width: CGFloat) -> CGFloat {
        if isPageTransitionAnimating {
            return committedPageOffset
        }
        return resistedPageTranslation(pagerDragTranslation)
    }

    func resistedPageTranslation(_ translation: CGFloat) -> CGFloat {
        if translation > 0 && previousPosition == nil {
            return translation * Layout.pageDragResistance
        }
        if translation < 0 && nextPosition == nil {
            return translation * Layout.pageDragResistance
        }
        return translation
    }

    func isHorizontalPageDrag(_ value: DragGesture.Value) -> Bool {
        abs(value.translation.width) > abs(value.translation.height)
    }

    func handleChapterPagerDragEnded(_ value: DragGesture.Value, width: CGFloat) {
        guard !isPageTransitionAnimating,
              isHorizontalPageDrag(value) else {
            snapPagerBack()
            return
        }

        let threshold = max(width * 0.22, 72)
        let projectedTranslation = abs(value.predictedEndTranslation.width) > abs(value.translation.width)
            ? value.predictedEndTranslation.width
            : value.translation.width
        let shouldAdvance = abs(value.translation.width) >= threshold || abs(projectedTranslation) >= threshold

        guard shouldAdvance else {
            snapPagerBack()
            return
        }

        if projectedTranslation < 0 {
            commitPagerDrag(direction: 1, width: width)
        } else {
            commitPagerDrag(direction: -1, width: width)
        }
    }

    func snapPagerBack() {
        withAnimation(Layout.pageSettleAnimation) {
            committedPageOffset = 0
        }
    }

    func commitPagerDrag(direction: Int, width: CGFloat) {
        let targetPage = selectedPage + direction
        guard chapters.indices.contains(targetPage) else {
            snapPagerBack()
            return
        }

        isPageTransitionAnimating = true
        pageTransitionID += 1
        let transitionID = pageTransitionID

        withAnimation(
            Layout.pageSettleAnimation,
            completionCriteria: .removed
        ) {
            committedPageOffset = CGFloat(-direction) * width
        } completion: {
            guard isPageTransitionAnimating,
                  pageTransitionID == transitionID else { return }
            finalizePagerTransition(to: targetPage)
        }
    }

    func finalizePagerTransition(to page: Int) {
        guard chapters.indices.contains(page) else {
            committedPageOffset = 0
            isPageTransitionAnimating = false
            return
        }

        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            selectedPage = page
            settledPage = page
            committedPageOffset = 0
            isPageTransitionAnimating = false
            scrollTracker.reset()
            selectedVerseNumbers.removeAll()
        }

        persist(position: chapters[page])
        refreshChapterWindow()
        showArrowsSoon()
        fireChapterChangeHaptic()
    }

}
