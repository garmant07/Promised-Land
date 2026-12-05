import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

struct ReaderView: View {
    @Environment(\.modelContext) var modelContext
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(ReaderNavigationRouter.self) var readerNavigationRouter
    @State var networkStatus = BibleReaderNetworkStatus()
    @State var chapterStore = BibleChapterStore()
    @State var renderingCache = BibleReaderRenderingCache()
    @State var showJumpPicker = false
    @State var showTranslationSwitcher = false
    @State var showReaderSettings = false
    @State var showHighlightColorSettings = false
    @State var selectedPage: Int
    @State var settledPage: Int
    @State var allowsLongPageJump = false
    @State var arrowsVisible = true
    @State var scrollTracker = BibleReaderScrollTracker()
    @State var arrowsVisibilityTask: Task<Void, Never>?
    @State var committedPageOffset: CGFloat = 0
    @State var isPageTransitionAnimating = false
    @State var pageTransitionID = 0
    @State var selectedVerseNumbers: Set<Int> = []
    @State var navigationTarget: ReaderNavigationRequest?
    @State var navigationGlowOpacity: Double = 0
    @State var navigationGlowTask: Task<Void, Never>?
    @State var momentToOpen: Moment?
    @State var momentsToChooseFrom: [Moment] = []
    @State var journalSelections: [SavedPromiseScriptureSelection] = []
    @State var showJournalChoices = false
    @GestureState var pagerDragTranslation: CGFloat = 0
    @Query var allAttachedVerses: [AttachedVerse]
    @Query var allVerseHighlights: [VerseHighlight]

    @AppStorage("bibleReader.lastBookID") var storedBookID = "JHN"
    @AppStorage("bibleReader.lastChapter") var storedChapter = 1
    @AppStorage("bibleReader.translation") var storedTranslationCode = ScriptureTranslation.bsb.rawValue
    @AppStorage("bibleReader.fontScale") var readerFontScale = ReaderFontScale.defaultValue
    @AppStorage("bibleReader.readingTheme") var readerThemeRawValue = ReaderTheme.light.rawValue
    @AppStorage("bibleReader.hiddenPresetHighlightColors") var hiddenPresetHighlightColorsJSON = HighlightColorOptions.defaultHiddenPresetHexesJSON
    @AppStorage("bibleReader.customHighlightColors") var customHighlightColorsJSON = "[]"

    let openPromiseArchive: () -> Void
    let startPromiseFlow: () -> Void
    let saveVersesAsPromise: (_ selections: [SavedPromiseScriptureSelection]) -> Void
    let attachExistingMoment: (_ selections: [SavedPromiseScriptureSelection], _ onMomentChosen: @escaping (Moment) -> Void) -> Void
    let addUpdateToMoment: (_ selections: [SavedPromiseScriptureSelection]) -> Void
    let createNewMomentFromVerse: (_ selections: [SavedPromiseScriptureSelection]) -> Void
    let startLectioDivina: (_ reference: String, _ text: String, _ translationCode: String) -> Void
    let onChromeVisibilityChange: (Bool) -> Void

    let chapters = BibleChapterPosition.all

    enum Layout {
        static let tabBarHeight: CGFloat = 72
        static let arrowTabBarSpacing = PrayerfullyTheme.Spacing.md
        static let arrowButtonSize: CGFloat = 44
        static let arrowBottomPadding = tabBarHeight + arrowTabBarSpacing
        static let selectionActionSheetHeight: CGFloat = 340
        static let arrowOverlayHeight = arrowButtonSize + arrowBottomPadding
        static let arrowOverlayZIndex: Double = 10
        static let chromeOverlayZIndex: Double = 11
        static let chromeAnimation = PrayerfullyTheme.Motion.gentleEase
        static let readerHeaderHeight: CGFloat = 62
        static let verseLineSpacing: CGFloat = 6
        static let chromeScrollThreshold: CGFloat = 24
        static let pageDragMinimumDistance: CGFloat = 18
        static let pageDragResistance: CGFloat = 0.28
        static let pageSettleAnimation = Animation.interactiveSpring(response: 0.35, dampingFraction: 0.86, blendDuration: 0.25)
    }

    init(
        openPromiseArchive: @escaping () -> Void = {},
        startPromiseFlow: @escaping () -> Void = {},
        saveVersesAsPromise: @escaping (_ selections: [SavedPromiseScriptureSelection]) -> Void = { _ in },
        attachExistingMoment: @escaping (_ selections: [SavedPromiseScriptureSelection], _ onMomentChosen: @escaping (Moment) -> Void) -> Void = { _, _ in },
        addUpdateToMoment: @escaping (_ selections: [SavedPromiseScriptureSelection]) -> Void = { _ in },
        createNewMomentFromVerse: @escaping (_ selections: [SavedPromiseScriptureSelection]) -> Void = { _ in },
        startLectioDivina: @escaping (_ reference: String, _ text: String, _ translationCode: String) -> Void = { _, _, _ in },
        onChromeVisibilityChange: @escaping (Bool) -> Void = { _ in }
    ) {
        self.openPromiseArchive = openPromiseArchive
        self.startPromiseFlow = startPromiseFlow
        self.saveVersesAsPromise = saveVersesAsPromise
        self.attachExistingMoment = attachExistingMoment
        self.addUpdateToMoment = addUpdateToMoment
        self.createNewMomentFromVerse = createNewMomentFromVerse
        self.startLectioDivina = startLectioDivina
        self.onChromeVisibilityChange = onChromeVisibilityChange
        let initialPage = BibleChapterPosition.index(bookID: "JHN", chapter: 1)
        _selectedPage = State(initialValue: initialPage)
        _settledPage = State(initialValue: initialPage)
    }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                chapterPager(size: proxy.size)
            }
        }
        .overlay(alignment: .top) {
            chromeHeader
                .zIndex(Layout.chromeOverlayZIndex)
        }
        .overlay(alignment: .topTrailing) {
            FloatingVerseCopyControl(
                passage: selectedPagePassage,
                selectedVerseNumbers: selectedVerseNumbers,
                controlSurface: readerTheme.controlSurface,
                controlBorder: readerTheme.controlBorder,
                activeTint: readerTheme.activeTint,
                shadowOpacity: readerTheme.shadowOpacity
            )
        }
        .overlay(alignment: .bottomLeading) {
            floatingPreviousChapterArrow
                .padding(.leading, PrayerfullyTheme.Spacing.screenHorizontal)
                .padding(.bottom, arrowBottomPadding)
                .opacity(arrowsVisible ? 1 : 0)
                .allowsHitTesting(arrowsVisible)
                .animation(PrayerfullyTheme.Motion.gentleEase, value: arrowsVisible)
                .zIndex(Layout.arrowOverlayZIndex)
        }
        .overlay(alignment: .bottomTrailing) {
            floatingNextChapterArrow
                .padding(.trailing, PrayerfullyTheme.Spacing.screenHorizontal)
                .padding(.bottom, arrowBottomPadding)
                .opacity(arrowsVisible ? 1 : 0)
                .allowsHitTesting(arrowsVisible)
                .animation(PrayerfullyTheme.Motion.gentleEase, value: arrowsVisible)
                .zIndex(Layout.arrowOverlayZIndex)
        }
        .background(readerTheme.background.ignoresSafeArea())
        .onAppear {
            restoreStoredPosition()
            refreshChapterWindow()
            refreshRenderingCache()
            onChromeVisibilityChange(scrollTracker.isChromeVisible)
            handleReaderNavigationRequest(readerNavigationRouter.pendingRequest)
        }
        .onDisappear {
            pageTransitionID += 1
            isPageTransitionAnimating = false
            scrollTracker.stopTracking()
            navigationGlowTask?.cancel()
        }
        .onChange(of: storedTranslationCode) { _, newValue in
            selectedVerseNumbers.removeAll()
            if ScriptureTranslation(rawValue: newValue) == nil {
                storedTranslationCode = ScriptureTranslation.bsb.rawValue
            }
            refreshChapterWindow()
        }
        .onChange(of: readerNavigationRouter.pendingRequest) { _, request in
            handleReaderNavigationRequest(request)
        }
        .onChange(of: selectedPage) {
            refreshRenderingCache()
        }
        .onChange(of: attachedVerseCacheSignature) {
            refreshRenderingCache()
        }
        .onChange(of: highlightCacheSignature) { _, newSignature in
            if renderingCache.highlightSignature != newSignature {
                refreshRenderingCache()
            }
        }
        .onChange(of: readerThemeRawValue) { _, newValue in
            if ReaderTheme(rawValue: newValue) == nil {
                readerThemeRawValue = ReaderTheme.light.rawValue
            }
        }
        .onChange(of: readerFontScale) { _, newValue in
            readerFontScale = min(max(newValue, ReaderFontScale.minimum), ReaderFontScale.maximum)
        }
        .onChange(of: scrollTracker.isChromeVisible) { _, newValue in
            onChromeVisibilityChange(newValue)
        }
        .onChange(of: networkStatus.isConnected) { _, isConnected in
            if !isConnected && !selectedTranslation.isBundled {
                chapterStore.keepOnlyCurrent(
                    position: chapters[selectedPage],
                    translation: selectedTranslation
                )
            }
            refreshChapterWindow()
        }
        .sheet(
            isPresented: $showJumpPicker,
            onDismiss: { allowsLongPageJump = false }
        ) {
            BibleJumpPicker(
                selectedPosition: chapters[selectedPage]
            ) { position in
                allowsLongPageJump = true
                jumpToPosition(position)
            }
            .prayerfullySheetPresentation()
        }
        .sheet(isPresented: $showTranslationSwitcher) {
            BibleTranslationSwitcher(
                selectedTranslation: selectedTranslation,
                onlineAvailable: networkStatus.isConnected
            ) { translation in
                storedTranslationCode = translation.rawValue
            }
            .prayerfullySheetPresentation()
        }
        .sheet(isPresented: $showReaderSettings) {
            ReaderSettingsSheet(
                selectedThemeRawValue: $readerThemeRawValue,
                fontScale: $readerFontScale,
                hiddenPresetHighlightColorsJSON: $hiddenPresetHighlightColorsJSON,
                customHighlightColorsJSON: $customHighlightColorsJSON
            )
            .prayerfullySheetPresentation([.large])
        }
        .sheet(isPresented: Binding(
            get: { hasSelectedVerses },
            set: { if !$0 { selectedVerseNumbers.removeAll() } }
        )) {
            if #available(iOS 16.4, *) {
                selectionActionSheet
                    .prayerfullySheetPresentation([.height(Layout.selectionActionSheetHeight)])
                    .presentationBackgroundInteraction(.enabled(upThrough: .height(Layout.selectionActionSheetHeight)))
            } else {
                selectionActionSheet
                    .prayerfullySheetPresentation([.height(Layout.selectionActionSheetHeight)])
            }
        }
        .confirmationDialog("Notes", isPresented: $showJournalChoices, titleVisibility: .visible) {
            Button("Start a new note") {
                let selections = journalSelections
                journalSelections = []
                createNewMomentFromVerse(selections)
            }
            Button("Add an Update to an entry") {
                let selections = journalSelections
                journalSelections = []
                addUpdateToMoment(selections)
            }
            Button("Attach to an entry") {
                let selections = journalSelections
                journalSelections = []
                attachExistingMoment(selections) { _ in }
            }
            Button("Cancel", role: .cancel) { journalSelections = [] }
        }
        .sheet(item: $momentToOpen) { moment in
            MomentDetailView(moment: moment)
                .prayerfullySheetPresentation()
        }
        .sheet(isPresented: Binding(
            get: { !momentsToChooseFrom.isEmpty },
            set: { if !$0 { momentsToChooseFrom = [] } }
        )) {
            AttachedMomentChoiceSheet(moments: momentsToChooseFrom) { moment in
                momentsToChooseFrom = []
                momentToOpen = moment
            }
            .prayerfullySheetPresentation([.medium])
        }
    }

    var selectedTranslation: ScriptureTranslation {
        ScriptureTranslation(rawValue: storedTranslationCode) ?? .bsb
    }

    var readerTheme: ReaderTheme {
        ReaderTheme(rawValue: readerThemeRawValue) ?? .light
    }

    var selectedPagePassage: ScriptureVersePassage? {
        guard case .loaded(let passage, _) = chapterStore.state(
            for: chapters[selectedPage],
            translation: selectedTranslation
        ) else { return nil }
        return passage
    }

    var hasSelectedVerses: Bool {
        !selectedVerseNumbers.isEmpty
    }

    var arrowBottomPadding: CGFloat {
        Layout.arrowBottomPadding
    }

    var chapterScrollBottomPadding: CGFloat {
        if hasSelectedVerses {
            return Layout.selectionActionSheetHeight + PrayerfullyTheme.Spacing.screenBottom
        }
        return PrayerfullyTheme.Spacing.screenBottom + Layout.arrowOverlayHeight
    }

    var previousPosition: BibleChapterPosition? {
        guard selectedPage > 0 else { return nil }
        return chapters[selectedPage - 1]
    }

    var nextPosition: BibleChapterPosition? {
        guard selectedPage < chapters.count - 1 else { return nil }
        return chapters[selectedPage + 1]
    }

}
