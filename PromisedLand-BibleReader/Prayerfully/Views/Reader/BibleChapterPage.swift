import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

struct BibleChapterPage: View {
    let position: BibleChapterPosition
    let translation: ScriptureTranslation
    let loadingState: BibleChapterLoadingState
    let readerTheme: ReaderTheme
    let fontScale: CGFloat
    let verseLineSpacing: CGFloat
    let onScrollActivityChanged: (Bool) -> Void
    let onScrollDragChanged: (Bool) -> Void
    let onScrollOffsetChanged: (CGFloat) -> Void
    let onProgrammaticScrollStarted: () -> Void
    let topContentMargin: CGFloat
    let bottomContentPadding: CGFloat
    @Binding var selectedVerseNumbers: Set<Int>
    let attachedMomentsByVerse: [Int: [Moment]]
    let highlightColorByVerse: [Int: String]
    let navigationTarget: ReaderNavigationRequest?
    let navigationGlowOpacity: Double
    let onTapAttachedIcon: ([Moment]) -> Void
    let onVerseSelectionChanged: () -> Void

    var body: some View {
        Group {
            switch loadingState {
            case .loading:
                ProgressView()
                    .tint(readerTheme.primaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityLabel("Loading chapter")
            case .loaded(let passage, let tokens):
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: PrayerfullyTheme.Spacing.lg) {
                            FlowingVersesText(
                                selectedVerseNumbers: bibleReaderSelectionBinding(
                                    selection: $selectedVerseNumbers,
                                    passage: passage,
                                    onProgrammaticScrollStarted: onProgrammaticScrollStarted
                                ) { targetVerse in
                                    proxy.scrollTo(scriptureVerseScrollAnchorID(targetVerse), anchor: .center)
                                },
                                tokens: tokens,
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
                            .frame(maxWidth: 680, alignment: .leading)

                            if !passage.copyrightNotice.isEmpty {
                                ScriptureCopyrightDisclosure(notice: passage.copyrightNotice)
                                    .frame(maxWidth: 680, alignment: .leading)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal, PrayerfullyTheme.Spacing.screenHorizontal)
                        .padding(.top, PrayerfullyTheme.Spacing.lg)
                        .padding(.bottom, bottomContentPadding)
                    }
                    .scrollIndicators(.hidden)
                    .contentMargins(.top, topContentMargin, for: .scrollContent)
                    .background(readerTheme.background)
                    .task(id: navigationTarget?.id) {
                        guard let navigationTarget else { return }
                        await Task.yield()
                        proxy.scrollTo(scriptureVerseScrollAnchorID(navigationTarget.firstVerse), anchor: .top)
                    }
                    .onScrollPhaseChange { _, newPhase in
                        onScrollActivityChanged(newPhase.isScrolling)
                        onScrollDragChanged(newPhase == .interacting)
                    }
                    .onScrollGeometryChange(for: CGFloat.self) { geometry in
                        geometry.contentOffset.y
                    } action: { _, newOffset in
                        onScrollOffsetChanged(newOffset)
                    }
                }
            case .document(let passage, let blocks):
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            ScriptureDocumentText(
                                selectedVerseNumbers: bibleReaderSelectionBinding(
                                    selection: $selectedVerseNumbers,
                                    passage: passage,
                                    onProgrammaticScrollStarted: onProgrammaticScrollStarted
                                ) { targetVerse in
                                    scrollToDocumentVerse(targetVerse, blocks: blocks, proxy: proxy)
                                },
                                blocks: blocks,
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
                            .frame(maxWidth: 680, alignment: .leading)

                            if !passage.copyrightNotice.isEmpty {
                                Text(passage.copyrightNotice)
                                    .font(.system(size: 12 * fontScale))
                                    .foregroundStyle(readerTheme.secondaryText)
                                    .padding(.top, 24 * fontScale)
                                    .frame(maxWidth: 680, alignment: .leading)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal, PrayerfullyTheme.Spacing.screenHorizontal)
                        .padding(.top, PrayerfullyTheme.Spacing.lg)
                        .padding(.bottom, bottomContentPadding)
                    }
                    .scrollIndicators(.hidden)
                    .contentMargins(.top, topContentMargin, for: .scrollContent)
                    .background(readerTheme.background)
                    .task(id: navigationTarget?.id) {
                        guard let navigationTarget else { return }
                        await Task.yield()
                        scrollToDocumentVerse(navigationTarget.firstVerse, blocks: blocks, proxy: proxy, anchor: .top)
                    }
                    .onScrollPhaseChange { _, newPhase in
                        onScrollActivityChanged(newPhase.isScrolling)
                        onScrollDragChanged(newPhase == .interacting)
                    }
                    .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, newOffset in
                        onScrollOffsetChanged(newOffset)
                    }
                }
            case .error(let message, let systemImage):
                VStack(spacing: PrayerfullyTheme.Spacing.md) {
                    Image(systemName: systemImage)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(readerTheme.secondaryText)
                    Text(message)
                        .font(.system(size: 17 * fontScale, design: .default))
                        .foregroundStyle(readerTheme.secondaryText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .frame(maxWidth: 320)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(PrayerfullyTheme.Spacing.xl)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(readerTheme.background)
        .id("\(position.id)-\(translation.rawValue)-\(loadingState.viewID)")
    }

    private func scrollToDocumentVerse(
        _ verseNumber: Int,
        blocks: [PreparedScriptureBlock],
        proxy: ScrollViewProxy,
        anchor: UnitPoint = .center
    ) {
        guard let block = blocks.first(where: { prepared in
            prepared.tokens.contains(where: { $0.verseNumber == verseNumber })
        }) else {
            proxy.scrollTo(scriptureVerseScrollAnchorID(verseNumber), anchor: anchor)
            return
        }

        proxy.scrollTo(scriptureBlockScrollAnchorID(block.id), anchor: anchor)
        Task { @MainActor in
            await Task.yield()
            proxy.scrollTo(scriptureVerseScrollAnchorID(verseNumber), anchor: anchor)
        }
    }

}

extension BibleChapterPage: Equatable {
    static func == (lhs: BibleChapterPage, rhs: BibleChapterPage) -> Bool {
        lhs.position == rhs.position
            && lhs.translation == rhs.translation
            && lhs.loadingState.viewID == rhs.loadingState.viewID
            && lhs.readerTheme == rhs.readerTheme
            && lhs.fontScale == rhs.fontScale
            && lhs.verseLineSpacing == rhs.verseLineSpacing
            && lhs.topContentMargin == rhs.topContentMargin
            && lhs.bottomContentPadding == rhs.bottomContentPadding
            && lhs.selectedVerseNumbers == rhs.selectedVerseNumbers
            && lhs.highlightColorByVerse == rhs.highlightColorByVerse
            && lhs.navigationTarget == rhs.navigationTarget
            && lhs.navigationGlowOpacity == rhs.navigationGlowOpacity
            && attachedMomentIDs(lhs.attachedMomentsByVerse) == attachedMomentIDs(rhs.attachedMomentsByVerse)
    }

    private static func attachedMomentIDs(_ momentsByVerse: [Int: [Moment]]) -> [Int: [UUID]] {
        momentsByVerse.mapValues { $0.map(\.id) }
    }
}

enum BibleChapterLoadingState {
    case loading
    case loaded(ScriptureVersePassage, tokens: [ScriptureWordToken])
    case document(ScriptureVersePassage, blocks: [PreparedScriptureBlock])
    case error(String, systemImage: String)

    var viewID: String {
        switch self {
        case .loading:
            "loading"
        case .loaded(let passage, _):
            "loaded-\(passage.reference)-\(passage.translationCode)"
        case .document(let passage, _):
            "document-\(passage.reference)-\(passage.translationCode)"
        case .error(let message, let systemImage):
            "error-\(message)-\(systemImage)"
        }
    }
}
