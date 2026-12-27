import SwiftUI
import TipKit
import SwiftData
import UIKit

struct ReaderLoadingView: View {
    let title: String
    @Environment(\.appTheme) private var theme
    var body: some View {
        VStack(spacing: 24) {
            ProgressView().controlSize(.large).tint(theme.accent)
            Text(title).font(ReaderFonts.ui(20, weight: .semibold))
            Text("The page is getting ready.").font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(theme.text)
        .background(theme.page.ignoresSafeArea())
    }
}

/// Where the current touch began: in the row, and in the reader. Plain stored values, not
/// observed, so following a touch never redraws the chapter.
/// The reader's own coordinate space, so a press can be placed on screen.
private let readerCoordinateSpace = "reader"

/// Press and hold is Apple's context menu on each row's text (UIKit, so scrolling is never held up by a
/// SwiftUI drag). This hands the text view what the menu offers, and keeps the tap-versus-hold bookkeeping.
@MainActor
final class ReaderPressTracker {
    /// What a hold at a point in a row's text offers: the row and the point in the text. `nil` means
    /// the hold landed on no verse, so there is no menu.
    var menuProvider: ((Int, CGPoint) -> ReaderHoldMenu?)?
    /// The menu is open, or closed a moment ago: lifting the finger is not a tap.
    private(set) var holdActive = false
    private var holdEndedAt = Date.distantPast
    var isHoldTouch: Bool { holdActive || Date.now.timeIntervalSince(holdEndedAt) < 0.35 }

    func holdBegan() { holdActive = true }
    func holdEnded() { holdActive = false; holdEndedAt = .now }
}

private struct ReaderPressKey: EnvironmentKey { static let defaultValue: ReaderPressTracker? = nil }
extension EnvironmentValues {
    var readerPress: ReaderPressTracker? {
        get { self[ReaderPressKey.self] }
        set { self[ReaderPressKey.self] = newValue }
    }
}

@MainActor
final class ReaderEndTracker {
    private(set) var fired = false
    func lastBlockBecameVisible(_ action: () -> Void) {
        guard !fired else { return }
        fired = true
        action()
    }
}

struct ReaderScrollLayout {
    static let topInset: CGFloat = 64
    static let bottomInset: CGFloat = 82

    static func contentInsets(controlsVisible: Bool) -> EdgeInsets {
        EdgeInsets(top: topInset, leading: 0, bottom: bottomInset, trailing: 0)
    }
}

private struct ReaderScrollSample: Equatable {
    let offsetBucket: Int
}

@MainActor
private final class ReaderScrollTracker {
    var previousOffsetBucket = 0
    var directionalTravel: CGFloat = 0
    var lastControlToggle = Date.distantPast
}

struct ReaderVerseCounter {
    static func verse(visibleRows: [Int], rows: [PassageRow], lastVerse: Int, endAreaVisible: Bool) -> Int {
        guard !endAreaVisible else { return lastVerse }
        let visibleVerses = visibleRows.sorted().flatMap { index in
            rows.indices.contains(index) ? rows[index].block.runs.compactMap(\.verse) : []
        }
        guard !visibleVerses.isEmpty else { return 1 }
        return visibleVerses[min(visibleVerses.count - 1, visibleVerses.count / 3)]
    }
}

extension EnvironmentValues {
    /// Where the reader's back button goes: always the Library, in one tap. Each screen that can hold
    /// the reader sets this (the Library pops to its root; other sheets switch to the Library).
    @Entry var readerExit: CloseReadingAction? = nil
}

/// Keeps scroll updates local; only lifecycle boundaries publish the latest eligible position.
@MainActor
final class ReaderPositionSaver {
    enum Boundary { case idle, background, disappear, chapterChange, finish }
    private var pending: (bookID: String, chapter: Int, verse: Int)?

    func update(verse: Int, bookID: String, chapter: Int, jumping: Bool) {
        // Preserve the existing resume rule: programmatic jumps and verse 1 do not replace it.
        guard verse > 1, !jumping else { return }
        pending = (bookID, chapter, verse)
    }

    func save(on boundary: Boundary, defaults: UserDefaults? = nil) {
        guard let pending else { return }
        if ReaderResumeStore.verse(bookID: pending.bookID, chapter: pending.chapter, defaults: defaults) != pending.verse {
            ReaderResumeStore.save(verse: pending.verse, bookID: pending.bookID, chapter: pending.chapter, defaults: defaults)
        }
    }
}

/// One reader's derived chapter data. Formatting changes rebuild rows, never the word totals.
@MainActor
final class ReaderChapterCache {
    private var text: ChapterText?
    private var layout: ReaderTextLayout?
    private var showHeadings: Bool?
    private(set) var blocks: [PassageBlock] = []
    private(set) var rows: [PassageRow] = []
    private(set) var dropCapIndex: Int?
    private var suffixWords: [Int] = []

    func prepare(text: ChapterText, layout: ReaderTextLayout, showHeadings: Bool) {
        let chapterChanged = self.text != text
        if chapterChanged {
            let last = text.verses.map(\.number).max() ?? 0
            suffixWords = Array(repeating: 0, count: max(0, last) + 2)
            for verse in text.verses where verse.number >= 0 {
                suffixWords[verse.number] += ReadingGate.words([verse])
            }
            if last >= 0 {
                for verse in stride(from: last, through: 0, by: -1) {
                    suffixWords[verse] += suffixWords[verse + 1]
                }
            }
        }
        guard chapterChanged || self.layout != layout || self.showHeadings != showHeadings else { return }
        self.text = text
        self.layout = layout
        self.showHeadings = showHeadings
        blocks = PassageLayout.blocks(for: text, layout: layout, showHeadings: showHeadings)
        rows = PassageLayout.rows(for: blocks)
        dropCapIndex = PassageLayout.dropCapIndex(in: blocks)
    }

    func wordsLeft(at verse: Int) -> Int {
        suffixWords.indices.contains(max(0, verse)) ? suffixWords[max(0, verse)] : 0
    }
}

struct ContinuousReaderView<Footer: View>: View {
    let book: Book
    let text: ChapterText
    let session: ReadingSession
    let isRead: (Int) -> Bool
    var readCount: (Int) -> Int = { _ in 0 }
    @Binding var isCovered: Bool
    let isOfflineFallback: Bool
    let retry: () -> Void
    let stayOnFallback: () -> Void
    let navigate: (ReaderRoute) -> Void
    let initialVerse: Int?
    var reviewJump: ReaderVerseJump? = nil
    /// False while a card above the reader (questions, deep dive) owns the keyboard.
    var keysEnabled = true
    let onDeepDive: (Verse) -> Void
    let onReachedEnd: () -> Void
    @ViewBuilder let footer: (@escaping () -> Void) -> Footer

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @Environment(\.readerExit) private var readerExit
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    @Environment(\.windowSize) private var windowSize
    /// Text size: one value for iPhone and narrow windows, and one for each iPad orientation.
    @AppStorage(ReaderSettings.size) private var phoneTextSize = 19.0
    @AppStorage(ReaderSettings.sizeIPadPortrait) private var padPortraitTextSize = 22.0
    @AppStorage(ReaderSettings.sizeIPadLandscape) private var padLandscapeTextSize = 26.0
    @AppStorage(ReaderSettings.font) private var fontRaw = ReaderFontChoice.serif.rawValue
    @AppStorage(ReaderSettings.layout) private var layoutRaw = ReaderTextLayout.paragraphs.rawValue
    @AppStorage(ReaderSettings.verseNumbers) private var showVerseNumbers = true
    @AppStorage(ReaderSettings.headings) private var showHeadings = true
    @AppStorage(ReaderSettings.italics) private var showItalics = true
    @AppStorage(HighlightSettings.everyTranslation) private var everyTranslation = true
    @AppStorage(HighlightSettings.hiddenPresets) private var hiddenPresetsRaw = ""
    @AppStorage(HighlightSettings.customColours) private var customColoursRaw = ""
    @Environment(\.modelContext) private var modelContext
    /// Journal pages that remember a verse (made from Note). Live, so deleting a page removes its mark.
    @Query(filter: #Predicate<JournalEntry> { $0.verseStart != nil }) private var verseNotes: [JournalEntry]
    @State private var controlsVisible = true
    @State private var scrollTracker = ReaderScrollTracker()
    @State private var positionSaver = ReaderPositionSaver()
    @State private var chapterCache = ReaderChapterCache()
    @State private var measuredVerse: Int?
    @State private var followsScroll = false
    private var visibleVerse: Int {
        get {
            measuredVerse ?? initialVerse ?? ReaderResumeRule.welcomeVerse(
                savedVerse: ReaderResumeStore.verse(bookID: book.id, chapter: text.chapter),
                lastVerse: text.verses.last?.number ?? text.verses.count, openedAtVerse: initialVerse) ?? 1
        }
        nonmutating set { measuredVerse = newValue }
    }
    @State private var scrollPhase = ScrollPhase.idle
    @State private var endAreaVisible = false
    @State private var showsQuick = false
    @State private var showsMore = false
    @State private var showsChapters = false
    @State private var endTracker = ReaderEndTracker()
    @State private var highlightedVerse: Int?
    @State private var jumping = false
    @State private var welcomeVerse: Int?
    /// Where the chapter heading is, read only by the Welcome back pill. A holder class (not @State) so
    /// measuring it never re-renders the reader, which would disturb the saved-verse jump.
    @State private var headingFrame = ReaderHeadingFrame()
    /// Verse actions: the verse held, the colours showing on this chapter's verses (base hex), and
    /// the screens the menu opens. None of this touches reading counts or the gate.
    /// VoiceOver's "Verse actions": the same items as the hold menu, in a dialog.
    @State private var verseMenu: VerseActionTarget?
    @State private var marks: [Int: String] = [:]
    @State private var showsColours = false
    @State private var shareTarget: VerseActionTarget?
    @State private var noteTarget: VerseActionTarget?
    /// Verses picked by tapping, and the "Copied …" toast.
    @State private var selection = VerseSelection()
    @State private var copiedMessage: String?
    @State private var toastGeneration = 0
    /// Share and Note started from the action bar clear the selection when they finish.
    @State private var shareClearsSelection = false
    @State private var noteClearsSelection = false
    @State private var notesRoute: VerseNotesRoute?
    @State private var press = ReaderPressTracker()
    @State private var scrollWidth: CGFloat = 0
    /// iPad: the reader's other pieces (popovers, search) and the reading position kept across a resize.
    @State private var showsAllBooks = false
    @State private var searchTarget: ReaderSearchTarget?
    @State private var settledVerse = 1
    @State private var resizing = false
    @State private var resizeGeneration = 0
    @State private var settledKey = ""
    @State private var keyScroll = KeyScrollHandle()

    private var metrics: ReaderMetrics { ReaderMetrics(windowSize: windowSize) }
    @ScaledMetric(relativeTo: .body) private var systemTextScale = 1.0
    private var textSize: Double { baseTextSize * min(systemTextScale, 2) }
    private var baseTextSize: Double {
        guard metrics.isWide else { return phoneTextSize }
        return metrics.isLandscape ? padLandscapeTextSize : padPortraitTextSize
    }
    private var textSizeBinding: Binding<Double> {
        Binding(get: { baseTextSize }, set: { value in
            if !metrics.isWide { phoneTextSize = value }
            else if metrics.isLandscape { padLandscapeTextSize = value }
            else { padPortraitTextSize = value }
        })
    }
    /// Changes whenever the window or (on iPad) the text size changes the line breaks.
    private var layoutKey: String { "\(Int(windowSize.width))x\(Int(windowSize.height))-\(Int(textSize * 100))" }

    @Environment(\.appTheme) private var theme
    private var fontChoice: ReaderFontChoice { ReaderFontChoice(rawValue: fontRaw) ?? .serif }
    private var textLayout: ReaderTextLayout { ReaderTextLayout(rawValue: layoutRaw) ?? .paragraphs }
    private var chapterName: String { book.id == "psalms" ? "Psalm \(text.chapter)" : "\(book.name) \(text.chapter)" }
    private var title: String { book.id == "psalms" ? "Psalm \(text.chapter)" : "Chapter \(text.chapter)" }

    var body: some View {
        let _ = chapterCache.prepare(text: text, layout: textLayout, showHeadings: showHeadings)
        let blocks = chapterCache.blocks
        let rows = chapterCache.rows
        let dropCapIndex = chapterCache.dropCapIndex
        let style = PassageStyle(theme: theme, size: textSize, fontChoice: fontChoice,
                                 showNumbers: showVerseNumbers, showItalics: showItalics,
                                 welcomeHighlight: welcomeVerse)
        let notes = chapterNotes
        let _ = press.menuProvider = { rowID, textPoint in
            guard rows.indices.contains(rowID) else { return nil }
            let row = rows[rowID]
            return holdMenu(row: row, style: style, dropCap: row.id == dropCapIndex, noteVerses: row.noteVerses(in: notes),
                            textPoint: textPoint)
        }
        ZStack {
            theme.page.ignoresSafeArea()
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if isOfflineFallback { offlineBanner }
                        readerHeading.id("reader-top")
                        ForEach(rows) { row in
                            PassageBlockView(block: row.block, style: style, dropCap: row.id == dropCapIndex,
                                             highlightedVerse: highlightedVerse, inheritedVerse: row.inheritedVerse,
                                             marks: rowMarks(row), noteVerses: row.noteVerses(in: notes), rowID: row.id,
                                             selected: rowSelected(row))
                                .equatable()
                                .padding(.top, PassageLayout.topPadding(blocks, index: row.id))
                                .contentShape(Rectangle())
                                .onTapGesture(coordinateSpace: .local) { location in
                                    // A hold that opened the menu never counts as a tap.
                                    guard !press.isHoldTouch else { return }
                                    let noteVerses = row.noteVerses(in: notes)
                                    if let verse = ReaderVerseLocation.noteMark(row: row, style: style, dropCap: row.id == dropCapIndex,
                                                                                 width: max(1, scrollWidth - metrics.sideMargin * 2),
                                                                                 point: CGPoint(x: location.x, y: location.y - PassageLayout.topPadding(blocks, index: row.id)),
                                                                                 noteVerses: noteVerses) {
                                        openNotes(verse: verse, notes: notes)
                                        return
                                    }
                                    // Text selects the verse under the finger; empty space shows or hides the bars.
                                    let width = max(1, scrollWidth - metrics.sideMargin * 2)
                                    let point = CGPoint(x: location.x, y: location.y - PassageLayout.topPadding(blocks, index: row.id))
                                    if let verse = ReaderVerseLocation.tappedVerse(row: row, style: style, dropCap: row.id == dropCapIndex,
                                                                                   width: width, point: point, noteVerses: noteVerses) {
                                        toggleSelection(verse)
                                    } else {
                                        toggleControls()
                                    }
                                }
                                .accessibilityElement(children: .combine)
                                .accessibilityValue(rowSelected(row).isEmpty ? "" : "Selected")
                                .accessibilityAddTraits(rowSelected(row).isEmpty ? [] : .isSelected)
                                .accessibilityActions {
                                    ForEach(row.shownVerses, id: \.self) { number in
                                        let on = selection.contains(number)
                                        Button(on ? "Deselect verse \(number)" : "Select verse \(number)") { toggleSelection(number) }
                                    }
                                    ForEach(row.noteVerses(in: notes), id: \.self) { number in
                                        Button(row.noteVerses(in: notes).count > 1 ? "Your note, verse \(number)" : "Your note") {
                                            openNotes(verse: number, notes: notes)
                                        }
                                    }
                                    ForEach(row.shownVerses, id: \.self) { number in
                                        Button(row.shownVerses.count > 1 ? "Verse actions, verse \(number)" : "Verse actions") {
                                            showVerseActions(verse: number)
                                        }
                                    }
                                }
                                #if DEBUG
                                .overlay(alignment: .topLeading) {
                                    // UI tests ("-exposeVerseTargets"): invisible markers over each verse's first words.
                                    // They don't take touches, so a test's tap lands on the real text.
                                    if ProcessInfo.processInfo.arguments.contains("-exposeVerseTargets") {
                                        let width = max(1, scrollWidth - metrics.sideMargin * 2)
                                        let top = PassageLayout.topPadding(blocks, index: row.id)
                                        ForEach(ReaderVerseLocation.debugTapPoints(row: row, style: style, dropCap: row.id == dropCapIndex,
                                                                                   width: width, noteVerses: row.noteVerses(in: notes)), id: \.verse) { target in
                                            Color.clear.frame(width: 8, height: 8)
                                                .accessibilityElement().accessibilityIdentifier(row.continuedVerse == target.verse ? "verse-\(target.verse)-continuation-\(row.id)" : "verse-\(target.verse)")
                                                .position(x: target.point.x, y: target.point.y + top)
                                                .allowsHitTesting(false)
                                        }
                                        ForEach(ReaderVerseLocation.debugNoteMarkPoints(row: row, style: style, dropCap: row.id == dropCapIndex,
                                                                                        width: width, noteVerses: row.noteVerses(in: notes)), id: \.verse) { target in
                                            Color.clear.frame(width: 8, height: 8)
                                                .accessibilityElement().accessibilityIdentifier("note-mark-\(target.verse)")
                                                .position(x: target.point.x, y: target.point.y + top)
                                                .allowsHitTesting(false)
                                        }
                                    }
                                }
                                #endif
                                .onScrollVisibilityChange(threshold: 0.1) { isVisible in
                                    if isVisible && row.id == rows.count - 1 {
                                        endTracker.lastBlockBecameVisible(onReachedEnd)
                                    }
                                }
                                .id(row.id)
                        }
                        footer { positionSaver.save(on: .finish) }
                            .padding(.top, 24)
                            .onScrollVisibilityChange(threshold: 0.01) { isVisible in
                                setEndAreaVisible(isVisible, rows: rows)
                            }
                    }
                    .scrollTargetLayout()
                    .background(KeyScrollFinder(handle: keyScroll))
                    .padding(.horizontal, metrics.sideMargin)
                    .padding(.top, 20)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                    if width.isFinite, width > 0, abs(width - scrollWidth) > 0.5 { scrollWidth = width }
                }
                .safeAreaPadding(ReaderScrollLayout.contentInsets(controlsVisible: controlsVisible))
                .onScrollGeometryChange(for: ReaderScrollSample.self) { geometry in
                    ReaderScrollSample(offsetBucket: Int((geometry.contentOffset.y + geometry.contentInsets.top) / 2))
                } action: { _, sample in
                    updateControls(for: sample)
                }
                .onScrollPhaseChange { _, newPhase, context in
                    scrollPhase = newPhase
                    if newPhase == .idle { positionSaver.save(on: .idle) }
                    if newPhase == .interacting {
                        followsScroll = true
                        dismissVerseMenu()
                        dismissWelcome()
                        scrollTracker.previousOffsetBucket = Int((context.geometry.contentOffset.y + context.geometry.contentInsets.top) / 2)
                        scrollTracker.directionalTravel = 0
                    }
                }
                .onScrollTargetVisibilityChange(idType: Int.self, threshold: 0.01) { visibleRows in
                    updateVisibleVerse(visibleRows: visibleRows, rows: rows)
                }
                // Taps on the margin or outside any text show or hide the bars (a tap on text is the row's).
                .onTapGesture {
                    guard !press.isHoldTouch else { return }
                    toggleControls()
                }
                .onAppear {
                    if let request = reviewJump {
                        if let verse = request.verse { jump(to: verse, in: blocks, proxy: proxy) }
                        else { visibleVerse = 1; followsScroll = true; proxy.scrollTo("reader-top", anchor: .top) }
                    } else {
                        open(in: blocks, proxy: proxy)
                    }
                    #if DEBUG
                    debugAutoScroll(proxy: proxy, targetRow: rows.count * 3 / 5)
                    // DEBUG: "-selectVerses 3,5" starts the reader with those verses selected (for screenshots).
                    if let list = OpenTiming.argument("-selectVerses") {
                        list.split(separator: ",").compactMap { Int($0) }.forEach { if !selection.contains($0) { selection.toggle($0) } }
                    }
                    #endif
                }
                .onChange(of: reviewJump) { _, request in
                    if let request {
                        if let verse = request.verse { jump(to: verse, in: blocks, proxy: proxy) }
                        else {
                            highlightedVerse = nil
                            visibleVerse = 1
                            followsScroll = true
                            proxy.scrollTo("reader-top", anchor: .top)
                        }
                    }
                }
                .onChange(of: layoutKey) { _, _ in restorePosition(in: blocks, proxy: proxy) }
                .overlay(alignment: .top) {
                    if let welcomeVerse {
                        WelcomePillPlacement(heading: headingFrame, defaultTop: metrics.isWide ? 72 : 64) {
                          WelcomeBackPill(verse: welcomeVerse, theme: theme) {
                            dismissWelcome()
                            visibleVerse = 1
                            settledVerse = 1
                            followsScroll = false
                            jumping = true
                            proxy.scrollTo("reader-top", anchor: .top)
                            Task {
                                try? await Task.sleep(for: .milliseconds(300))
                                jumping = false
                            }
                          }
                        }
                        .transition(.opacity)
                    }
                }
            }
            StatusBarFade(color: theme.page, extra: controlsVisible ? 52 : 0)
            if controlsVisible { controls.transition(.opacity) }
            // First time here: "Tap a verse to select it". Never again once closed or after a first selection.
            TipView(TapSelectTip(), arrowEdge: nil)
                .tipViewStyle(ReaderTipStyle(theme: theme))
                .padding(.horizontal, 16).padding(.top, 120)
                .frame(maxWidth: metrics.isWide ? 560 : .infinity, maxHeight: .infinity, alignment: .top)
                .frame(maxWidth: .infinity)
            selectionOverlay
        }
        .coordinateSpace(.named(readerCoordinateSpace))
        .shortcuts(readerShortcuts, enabled: keysEnabled && !readerHasCardOpen)
        .environment(\.readerPress, press)
        .task(id: marksKey) { refreshMarks() }
        .foregroundStyle(theme.text)
        .toolbar(.hidden, for: .navigationBar)
        // VoiceOver's "Verse actions": the hold menu's items in a dialog (a system menu can't be opened by code).
        .confirmationDialog(verseMenu?.reference ?? "", isPresented: Binding(get: { verseMenu != nil }, set: { if !$0 { verseMenu = nil } }),
                            titleVisibility: .visible, presenting: verseMenu) { target in
            let clears = selection.contains(target.verse)
            Button("Copy") { copy(target, clearsSelection: clears) }
            Button("Share…") { shareClearsSelection = clears; shareTarget = target }
            Button("Note") { noteClearsSelection = clears; noteTarget = target }
            if let dive = deepDiveAction(for: target) {
                Button("Deep Dive", action: dive)
            } else {
                Button("Deep Dive, coming soon") {}.disabled(true)
            }
        }
        // The hidden navigation bar turns off the system edge swipe, so the reader supplies its own:
        // the same action as the back button.
        .overlay(alignment: .leading) {
            Color.clear
                .frame(width: 22)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 24).onEnded { drag in
                    if drag.translation.width > 60, abs(drag.translation.height) < drag.translation.width { goBack() }
                })
                .accessibilityHidden(true)
        }
        .sheet(isPresented: Binding(get: { showsChapters && !metrics.isWide }, set: { showsChapters = $0 })) {
            ReaderNavigatorSheet(book: book, chapter: text.chapter, isRead: isRead, readCount: readCount) { route in
                showsChapters = false
                navigateSavingPosition(route)
            }
        }
        // iPad: "All books" from the chapter popover opens Go to on its own.
        .sheet(isPresented: $showsAllBooks) {
            GoToView(currentBook: book, currentChapter: text.chapter, theme: theme) { route in
                showsAllBooks = false
                navigateSavingPosition(route)
            }
        }
        .readerSearchPresentation(item: $searchTarget) { target in
            ReaderSearchView(target: target, theme: theme, navigate: { route in
                searchTarget = nil
                navigateSavingPosition(route)
            })
        }
        .sheet(isPresented: $showsMore) { ReaderFormattingView().readerCard(width: 560, height: 700) }
        .sheet(isPresented: $showsColours) { HighlightColoursSheet(theme: theme) }
        .sheet(item: $shareTarget, onDismiss: {
            if shareClearsSelection { shareClearsSelection = false; clearSelection() }
        }) { VerseShareSheet(target: $0) }
        .sheet(item: $noteTarget, onDismiss: { noteClearsSelection = false }) { target in
            VerseNoteSheet(target: target, book: book, chapter: text.chapter, theme: theme) {
                if noteClearsSelection { clearSelection() }
            }
        }
        .sheet(item: $notesRoute) { VerseNotesSheet(route: $0, theme: theme).readerCard(width: 580, height: 700) }
        .onChange(of: showsQuick, initial: true) { _, _ in updateCovered() }
        .onChange(of: showsMore, initial: true) { _, _ in updateCovered() }
        .onChange(of: showsChapters, initial: true) { _, _ in updateCovered() }
        .onChange(of: showsAllBooks) { _, _ in updateCovered() }
        .onChange(of: searchTarget?.id) { _, _ in updateCovered() }
        .onChange(of: showsColours) { _, _ in updateCovered() }
        .onChange(of: shareTarget) { _, _ in updateCovered() }
        .onChange(of: noteTarget) { _, _ in updateCovered() }
        .onChange(of: notesRoute?.id) { _, _ in updateCovered() }
        // A new chapter, book or translation starts with nothing selected; so does closing the reader.
        .onChange(of: "\(book.id).\(text.chapter).\(text.translation)") { _, _ in clearSelection() }
        .onDisappear {
            positionSaver.save(on: .disappear)
            isCovered = false
            clearSelection()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { positionSaver.save(on: .background) }
        }
        .onChange(of: text) { _, _ in positionSaver.save(on: .chapterChange) }
    }

    // MARK: Tap to select

    /// The selected verses inside one row (a continued verse counts in every row it appears in).
    private func rowSelected(_ row: PassageRow) -> Set<Int> {
        guard !selection.isEmpty else { return [] }
        return Set(row.shownVerses.filter { selection.contains($0) })
    }

    private func toggleSelection(_ verse: Int) {
        guard text.verses.contains(where: { $0.number == verse }) else { return }
        selection.toggle(verse)
        TapSelectTip().invalidate(reason: .actionPerformed)
        Haptics.play(.selection)
        copiedMessage = nil
        dismissVerseMenu()
    }

    private func clearSelection() {
        guard !selection.isEmpty else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { selection.clear() }
    }

    private func toggleControls() { setControlsVisible(!controlsVisible, respectingInterval: false) }

    private func showCopiedToast(_ message: String) {
        toastGeneration += 1
        let generation = toastGeneration
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { copiedMessage = message }
        Task {
            try? await Task.sleep(for: .seconds(2))
            guard generation == toastGeneration else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { copiedMessage = nil }
        }
    }

    /// The action bar (in the progress pill's place) and the "Copied" toast above it.
    @ViewBuilder
    private var selectionOverlay: some View {
        if !selection.isEmpty {
            let reference = selection.reference(bookID: book.id, bookName: book.name, chapter: text.chapter)
            let shown = selection.verses.compactMap { marks[$0] }
            let shared = shown.count == selection.count && Set(shown).count == 1 ? shown.first : nil
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [theme.page.opacity(0), theme.page], startPoint: .top, endPoint: .init(x: 0.5, y: 0.45))
                    .frame(height: 300).frame(maxHeight: .infinity, alignment: .bottom)
                    .ignoresSafeArea().allowsHitTesting(false)
                VerseActionBar(theme: theme, reference: reference, countText: selection.countText,
                               swatches: HighlightSettings.menu(hiddenRaw: hiddenPresetsRaw, customRaw: customColoursRaw),
                               sharedColour: shared,
                               onDone: clearSelection,
                               onColour: applyColour,
                               onManage: { showsColours = true },
                               onCopy: copySelection,
                               onShare: shareSelection,
                               onNote: noteSelection)
                    .frame(maxWidth: metrics.isWide ? 560 : .infinity)
                    .padding(.horizontal, 16).padding(.bottom, 8)
            }
            .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .bottom)))
        }
        if let copiedMessage {
            VerseCopiedToast(theme: theme, message: copiedMessage)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 8 + metrics.counterHeight + 14)
                .allowsHitTesting(false)
                .transition(.opacity)
        }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-exposeVerseTargets") {
            // Keep the clipboard observable after the short-lived toast disappears.
            Color.clear.frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityIdentifier("copied-verse-text")
                .accessibilityLabel(UIPasteboard.general.string ?? "")
                .allowsHitTesting(false)
        }
        #endif
    }

    /// Colour: removes it from every selected verse if they all have it, otherwise gives it to all of them.
    private func applyColour(_ base: String) {
        guard !selection.isEmpty else { return }
        if let updated = try? HighlightStore.apply(in: modelContext, bookID: book.id, chapter: text.chapter,
                                                   verses: selection.verses, colorHex: base,
                                                   translation: text.translation, everyTranslation: everyTranslation) {
            marks = updated
            Haptics.play(.confirm)
            clearSelection()
        }
    }

    private func copySelection() {
        guard let target = selection.target(book: book, text: text) else { return }
        copy(target, clearsSelection: true)
    }

    private func shareSelection() {
        guard let target = selection.target(book: book, text: text) else { return }
        shareClearsSelection = true
        shareTarget = target
    }

    private func noteSelection() {
        guard let target = selection.target(book: book, text: text) else { return }
        noteClearsSelection = true
        noteTarget = target
    }

    // MARK: Verse actions and highlights

    private var marksKey: String { "\(book.id).\(text.chapter).\(text.translation).\(everyTranslation)" }

    /// Display colours (for the current theme) of the highlighted verses inside one block.
    private func rowMarks(_ row: PassageRow) -> [Int: String] {
        guard !marks.isEmpty else { return [:] }
        var result: [Int: String] = [:]
        for verse in row.shownVerses {
            if let base = marks[verse] { result[verse] = HighlightPalette.display(base: base, theme: theme) }
        }
        return result
    }

    private func refreshMarks() {
        let records = HighlightStore.records(in: modelContext, bookID: book.id, chapter: text.chapter)
        marks = HighlightStore.visible(records, translation: text.translation, everyTranslation: everyTranslation)
    }

    /// Journal pages about this chapter's verses, by the verse their note mark sits after.
    private var chapterNotes: [Int: [JournalEntry]] {
        VerseNote.grouped(verseNotes, bookID: book.id, chapter: text.chapter)
    }

    private func openNotes(verse: Int, notes: [Int: [JournalEntry]]) {
        guard let entries = notes[verse], !entries.isEmpty else { return }
        Haptics.play(.confirm)
        notesRoute = VerseNotesRoute(verse: verse, reference: VerseQuote.reference(bookID: book.id, bookName: book.name,
                                                                                  chapter: text.chapter, verse: verse),
                                     entries: entries)
    }

    /// The target a hold or VoiceOver acts on: the whole selection when `verse` is in it, otherwise just
    /// that verse (and any selection is left alone). `clearsSelection` says whether finishing clears it.
    private func actionTarget(forVerse verse: Int) -> (target: VerseActionTarget, clearsSelection: Bool)? {
        selection.holdTarget(verse: verse, book: book, text: text)
    }

    /// Deep Dive for a target: only for a single verse, and only when there is something to open.
    private func deepDiveAction(for target: VerseActionTarget) -> (() -> Void)? {
        guard target.lastVerse == nil,
              VerseDeepDiveRule.entry(bookID: book.id, chapter: text.chapter, verse: target.verse) != nil,
              let verse = text.verses.first(where: { $0.number == target.verse }) else { return nil }
        return { onDeepDive(verse) }
    }

    /// What Apple's menu offers for a hold at `textPoint` in a row's text.
    private func holdMenu(row: PassageRow, style: PassageStyle, dropCap: Bool, noteVerses: [Int], textPoint: CGPoint) -> ReaderHoldMenu? {
        let width = max(1, scrollWidth - metrics.sideMargin * 2)
        guard let held = ReaderVerseLocation.hit(row: row, style: style, dropCap: dropCap, width: width,
                                                 textPoint: textPoint, noteVerses: noteVerses),
              let (target, clears) = actionTarget(forVerse: held.hit.verse) else { return nil }
        let lifted = selection.contains(held.hit.verse) ? row.shownVerses.filter { selection.contains($0) } : [held.hit.verse]
        let rects = ReaderVerseLocation.lineRects(row: row, style: style, dropCap: dropCap, width: width, verses: lifted, noteVerses: noteVerses)
        let verses = clears ? selection.verses : [held.hit.verse]
        let showing = verses.compactMap { marks[$0] }
        let shared = showing.count == verses.count && Set(showing).count == 1 ? showing.first : nil
        return ReaderHoldMenu(lineRects: rects,
                              previewText: VerseHoldPreview.text(target: target, chapter: text),
                              font: style.bodyFont, textColor: UIColor(theme.text), cardColor: UIColor(theme.card),
                              swatches: HighlightSettings.menu(hiddenRaw: hiddenPresetsRaw, customRaw: customColoursRaw),
                              theme: theme, sharedColour: shared,
                              onColour: { base in
                                  if let updated = try? HighlightStore.apply(in: modelContext, bookID: book.id, chapter: text.chapter,
                                                                            verses: verses, colorHex: base, translation: text.translation,
                                                                            everyTranslation: everyTranslation) {
                                      marks = updated
                                      Haptics.play(.confirm)
                                      if clears { clearSelection() }
                                  }
                              },
                              onManage: { showsColours = true },
                              onCopy: { copy(target, clearsSelection: clears) },
                              onShare: { shareClearsSelection = clears; shareTarget = target },
                              onNote: { noteClearsSelection = clears; noteTarget = target },
                              onDeepDive: deepDiveAction(for: target))
    }

    private func showVerseActions(verse: Int) {
        guard let (target, _) = actionTarget(forVerse: verse) else { return }
        verseMenu = target
    }

    private func dismissVerseMenu() { verseMenu = nil }

    private func copy(_ target: VerseActionTarget, clearsSelection: Bool) {
        UIPasteboard.general.string = target.copyText
        showCopiedToast("Copied \(target.reference)")
        if clearsSelection { clearSelection() }
    }

    private func open(in blocks: [PassageBlock], proxy: ScrollViewProxy) {
        if initialVerse != nil {
            jump(to: initialVerse, in: blocks, proxy: proxy)
            return
        }
        let saved = ReaderResumeStore.verse(bookID: book.id, chapter: text.chapter)
        guard let verse = ReaderResumeRule.welcomeVerse(
            savedVerse: saved,
            lastVerse: text.verses.last?.number ?? text.verses.count,
            openedAtVerse: initialVerse
        ) else { followsScroll = true; return }
        welcomeVerse = verse
        jump(to: verse, in: blocks, proxy: proxy, clearsHighlight: false)
        Task {
            try? await Task.sleep(for: ReaderWelcomeTiming.lifetime)
            dismissWelcome()
        }
    }

    #if DEBUG
    /// DEBUG: "-autoScrollReader" scrolls the chapter down to about 60% and back, three times by default, a few
    /// seconds after it opens, to measure scrolling with `-perfLog`. It stops short of the end of the
    /// chapter. A programmatic scroll, so it has no finger-down or deceleration phases.
    private func debugAutoScroll(proxy: ScrollViewProxy, targetRow: Int) {
        guard ProcessInfo.processInfo.arguments.contains("-autoScrollReader"), targetRow > 0 else { return }
        Task {
            try? await Task.sleep(for: .seconds(5))
            // "-autoScrollReaderPasses 30" repeats it (each pass is about 18 seconds), e.g. for a memory run.
            let passes = OpenTiming.argument("-autoScrollReaderPasses").flatMap(Int.init) ?? 3
            for pass in 1...max(1, passes) {
                print("SCROLL start pass \(pass)")
                withAnimation(.linear(duration: 8)) { proxy.scrollTo(targetRow, anchor: .center) }
                try? await Task.sleep(for: .seconds(9))
                withAnimation(.linear(duration: 8)) { proxy.scrollTo("reader-top", anchor: .top) }
                try? await Task.sleep(for: .seconds(9))
                print("SCROLL end pass \(pass)")
            }
        }
    }
    #endif

    /// Centre the verse line, retaining earlier text above it, and mark it briefly.
    private func jump(to verse: Int?, in blocks: [PassageBlock], proxy: ScrollViewProxy,
                      clearsHighlight: Bool = true) {
        guard let verse, let index = PassageLayout.blockIndex(containing: verse, in: blocks) else { return }
        highlightedVerse = verse
        visibleVerse = verse
        settledVerse = verse
        followsScroll = false
        jumping = true
        Task {
            defer { jumping = false }
            try? await Task.sleep(for: .milliseconds(120))
            // A swipe during the jump wins: the reader must never pull itself back to the verse.
            guard scrollPhase != .interacting else { return }
            // Rows are identified by their offset in the ForEach; the lazy stack can only reach
            // rows it hasn't drawn yet by that identity.
            let id = index
            let anchor = UnitPoint.center
            proxy.scrollTo(id, anchor: anchor)
            // The lazy stack only estimates rows it hasn't drawn; once they are laid out, settle again.
            try? await Task.sleep(for: .milliseconds(250))
            guard scrollPhase != .interacting, scrollPhase != .decelerating else { return }
            proxy.scrollTo(ReaderVerseAnchorID(verse: verse), anchor: .center)
            try? await Task.sleep(for: .milliseconds(80))
            visibleVerse = verse
            try? await Task.sleep(for: .milliseconds(300))
            jumping = false
            if clearsHighlight {
                try? await Task.sleep(for: .seconds(3))
                withAnimation(.easeOut(duration: 0.8)) { highlightedVerse = nil }
            }
        }
    }

    /// The window or text size changed the line breaks: put the verse the reader was on back at the top,
    /// and again once the lazy rows have settled. A swipe in the meantime wins.
    private func restorePosition(in blocks: [PassageBlock], proxy: ScrollViewProxy) {
        let verse = settledVerse
        resizeGeneration += 1
        let generation = resizeGeneration
        resizing = true
        Task {
            for delay in [60, 320] {
                try? await Task.sleep(for: .milliseconds(delay))
                guard generation == resizeGeneration, scrollPhase != .interacting else { break }
                if verse <= 1 {
                    proxy.scrollTo("reader-top", anchor: .top)
                } else if let index = PassageLayout.blockIndex(containing: verse, in: blocks) {
                    proxy.scrollTo(index, anchor: .top)
                    proxy.scrollTo(ReaderVerseAnchorID(verse: verse), anchor: .top)
                }
            }
            if generation == resizeGeneration { resizing = false; settledKey = layoutKey }
        }
    }

    private func dismissWelcome() {
        guard welcomeVerse != nil else { return }
        withAnimation(.easeOut(duration: 0.35)) {
            welcomeVerse = nil
            highlightedVerse = nil
        }
    }

    /// Something is open above the text, so Space and the arrows are not the reader's.
    private var readerHasCardOpen: Bool {
        showsQuick || showsMore || showsChapters || showsAllBooks || searchTarget != nil || showsColours
            || shareTarget != nil || noteTarget != nil || notesRoute != nil || verseMenu != nil
    }

    /// Space, arrows, ⌘F and ⌘[ (see `Shortcuts.reader`).
    private var readerShortcuts: [(ShortcutSpec, () -> Void)] {
        [(Shortcuts.pageDown, { followsScroll = true; keyScroll.page(1) }),
         (Shortcuts.pageUp, { followsScroll = true; keyScroll.page(-1) }),
         (Shortcuts.lineDown, { followsScroll = true; keyScroll.scroll(by: KeyScroll.lineDelta) }),
         (Shortcuts.lineUp, { followsScroll = true; keyScroll.scroll(by: -KeyScroll.lineDelta) }),
         (Shortcuts.previousChapter, { stepChapter(-1) }),
         (Shortcuts.nextChapter, { stepChapter(1) }),
         (Shortcuts.search, { showsAllBooks = true }),
         (Shortcuts.back, goBack),
         (Shortcuts.escapeBack, { if selection.isEmpty { goBack() } else { clearSelection() } })]
    }

    private func navigateSavingPosition(_ route: ReaderRoute) {
        positionSaver.save(on: .chapterChange)
        navigate(route)
    }

    private func stepChapter(_ delta: Int) {
        guard let step = ChapterStepper.step(bookID: book.id, chapter: text.chapter, by: delta) else { return }
        navigateSavingPosition(ReaderRoute(reference: ChapterRef(bookID: step.bookID, chapter: step.chapter)))
    }

    private func updateCovered() {
        isCovered = showsQuick || showsMore || showsChapters || showsAllBooks || searchTarget != nil || showsColours || shareTarget != nil || noteTarget != nil || notesRoute != nil
    }

    /// Focus mode waits for a deliberate change of direction. Rubber-band movement at either
    /// edge is ignored, so a bounce never flashes the controls.
    private func updateControls(for sample: ReaderScrollSample) {
        let delta = CGFloat(sample.offsetBucket - scrollTracker.previousOffsetBucket) * 2
        scrollTracker.previousOffsetBucket = sample.offsetBucket
        guard scrollPhase == .interacting, !showsQuick, !jumping, !endAreaVisible else {
            scrollTracker.directionalTravel = 0
            return
        }
        guard delta != 0 else { return }
        if scrollTracker.directionalTravel == 0 || scrollTracker.directionalTravel.sign == delta.sign {
            scrollTracker.directionalTravel += delta
        } else {
            scrollTracker.directionalTravel = delta
        }
        if controlsVisible, scrollTracker.directionalTravel > 20 {
            scrollTracker.directionalTravel = 0
            setControlsVisible(false, respectingInterval: true)
        } else if !controlsVisible, scrollTracker.directionalTravel < -11 {
            scrollTracker.directionalTravel = 0
            setControlsVisible(true, respectingInterval: true)
        }
    }

    private func setControlsVisible(_ visible: Bool, respectingInterval: Bool = true) {
        guard visible != controlsVisible else { return }
        let now = Date()
        guard !respectingInterval || now.timeIntervalSince(scrollTracker.lastControlToggle) >= 0.3 else { return }
        scrollTracker.lastControlToggle = now
        withAnimation(reduceMotion ? .linear(duration: 0.15) : .easeOut(duration: 0.22)) {
            controlsVisible = visible
        }
    }

    private func setEndAreaVisible(_ isVisible: Bool, rows: [PassageRow]) {
        guard isVisible != endAreaVisible else { return }
        endAreaVisible = isVisible
        if isVisible, followsScroll, !jumping {
            scrollTracker.directionalTravel = 0
            visibleVerse = text.verses.last?.number ?? text.verses.count
            positionSaver.update(verse: visibleVerse, bookID: book.id, chapter: text.chapter, jumping: jumping)
            setControlsVisible(true, respectingInterval: false)
        }
    }

    private func updateVisibleVerse(visibleRows: [Int], rows: [PassageRow]) {
        // Lazy layout can briefly report no targets while settling at the bottom. Keep the
        // last reading position until a real row (or the finish area) supplies the next one.
        guard !visibleRows.isEmpty || endAreaVisible else { return }
        // While the window is being resized the lines re-flow; don't treat that as the reader moving.
        guard !resizing, !jumping, followsScroll else { return }
        let next = ReaderVerseCounter.verse(
            visibleRows: visibleRows,
            rows: rows,
            lastVerse: text.verses.last?.number ?? text.verses.count,
            endAreaVisible: endAreaVisible
        )
        // Only remember the reading position while the layout is the one it was measured in; a resize
        // re-flows the lines before `restorePosition` runs, and that must not move the anchor.
        if settledKey.isEmpty { settledKey = layoutKey }
        if settledKey == layoutKey { settledVerse = next }
        guard next != visibleVerse else { return }
        visibleVerse = next
        positionSaver.update(verse: next, bookID: book.id, chapter: text.chapter, jumping: jumping)
    }

    private func goBack() {
        if let readerExit { readerExit() } else { dismiss() }
    }

    private var readerHeading: some View {
        VStack(spacing: 14) {
            TranslationMenu(readerTheme: theme)
            if readCount(text.chapter) > 0 { RereadReaderNote(count: readCount(text.chapter), theme: theme) }
            Text(title).font(ReaderFonts.ui(42, weight: .black)).frame(maxWidth: .infinity)
            if readCount(text.chapter) > 0 {
                Text("**Fresh eyes.** Look for one thing you missed last time.")
                    .font(ReaderFonts.ui(16)).foregroundStyle(Color(hex: theme.freshInkHex))
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(hex: theme.freshFillHex), in: RoundedRectangle(cornerRadius: 20))
            }
            if let title = text.title, !title.isEmpty {
                Text(title).font(ReaderFonts.bible(textSize - 2, choice: fontChoice, italic: true)).foregroundStyle(theme.secondary).multilineTextAlignment(.center)
            }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(readerCoordinateSpace)) } action: { headingFrame.update($0) }
        .onDisappear { headingFrame.clear() }
        .padding(.bottom, 20)
    }

    private var selectedTranslation: String { AppPreferences.defaults.string(forKey: StorageKeys.bibleTranslation) ?? "ASV" }

    private var offlineBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("You're offline", systemImage: "wifi.slash").font(ReaderFonts.ui(18, weight: .black)).foregroundStyle(theme.accent)
            Text("The \(selectedTranslation) needs the internet, so this is the built-in ASV. Your reading still counts.").font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
            HStack {
                Button("Try \(selectedTranslation) again", action: retry).buttonStyle(ReaderPillButtonStyle(theme: theme, filled: true))
                Button("Stay on ASV", action: stayOnFallback).buttonStyle(ReaderPillButtonStyle(theme: theme, filled: false))
            }
        }
        .padding(18).background(theme.card, in: RoundedRectangle(cornerRadius: 22)).padding(.bottom, 8)
    }

    private var controls: some View {
        let button = metrics.buttonSize
        return ZStack(alignment: .topTrailing) {
            if showsQuick && !metrics.isWide {
                // Tapping anywhere outside the panel closes it.
                Color.clear.contentShape(Rectangle()).ignoresSafeArea()
                    .onTapGesture { withAnimation(.easeOut(duration: 0.18)) { showsQuick = false } }
            }
            VStack(spacing: 0) {
                HStack {
                    Button(action: goBack) {
                        Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold))
                            .frame(width: button, height: button).background(theme.chip, in: Circle())
                    }
                    .accessibilityLabel("Back to Library")
                    Spacer()
                    Button { showsQuick = false; showsChapters = true } label: {
                        HStack(spacing: 8) {
                            Text(chapterName).font(ReaderFonts.ui(16, weight: .semibold))
                            Image(systemName: "chevron.down").font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(theme.onText).frame(width: button - 14, height: button - 14).background(theme.text, in: Circle())
                        }
                        .padding(.leading, 18).padding(.trailing, 7).frame(height: button).background(theme.chip, in: Capsule())
                    }
                    .accessibilityLabel("\(chapterName). Switch chapter")
                    .popover(isPresented: Binding(get: { showsChapters && metrics.isWide }, set: { showsChapters = $0 }), arrowEdge: .top) {
                        ReaderChapterPopover(book: book, chapter: text.chapter, theme: theme, isRead: isRead, readCount: readCount,
                                             navigate: { route in showsChapters = false; navigateSavingPosition(route) },
                                             allBooks: { showsChapters = false; showsAllBooks = true },
                                             search: { target in showsChapters = false; searchTarget = target })
                    }
                    Spacer()
                    Button { withAnimation(.easeOut(duration: 0.18)) { showsQuick.toggle() } } label: {
                        Text("Aa").font(ReaderFonts.ui(16, weight: .black))
                            .frame(width: button, height: button)
                            .background(showsQuick ? theme.card : theme.chip, in: Circle())
                            .overlay { if showsQuick { Circle().stroke(theme.text, lineWidth: 2) } }
                    }
                    .accessibilityLabel(showsQuick ? "Close text and colours" : "Text and colours")
                    .popover(isPresented: Binding(get: { showsQuick && metrics.isWide }, set: { showsQuick = $0 }), arrowEdge: .top) {
                        ReaderAaPopover(theme: theme, themeRaw: $themeRaw, textSize: textSizeBinding, fontRaw: $fontRaw) {
                            showsQuick = false
                            showsMore = true
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, metrics.topBarMargin).padding(.top, 4)
                if showsQuick && !metrics.isWide {
                    ReaderQuickPanel(themeRaw: $themeRaw, textSize: $phoneTextSize, fontRaw: $fontRaw) {
                        showsQuick = false
                        showsMore = true
                    }
                    .padding(.top, 12).padding(.trailing, 12)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topTrailing)))
                }
                Spacer()
                // iPad: at the end of the chapter the finish panel takes the counter's place.
                if !(metrics.isWide && endAreaVisible) && selection.isEmpty {
                ReaderProgressPill(theme: theme, verse: visibleVerse, total: text.verses.count,
                                   readCount: readCount(text.chapter), wordsLeft: chapterCache.wordsLeft(at: visibleVerse),
                                   height: metrics.counterHeight)
                    .frame(maxWidth: metrics.counterMaxWidth)
                    .padding(.horizontal, 16).padding(.bottom, 8)
                }
            }
        }
        .foregroundStyle(theme.text)
        .transition(.opacity)
    }
}

/// A short page-colour band behind the status bar so text never runs under the clock; while the
/// top controls show it also sits behind them (`extra`).
private struct StatusBarFade: View {
    let color: Color
    var extra: CGFloat = 0
    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                color.frame(height: proxy.safeAreaInsets.top + extra)
                LinearGradient(colors: [color, color.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 18)
                Spacer(minLength: 0)
            }
            .ignoresSafeArea(edges: .top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// How long the Welcome back pill stays, and where it sits so it never covers the translation chip or
/// the chapter title. The pill fades on the reader's first scroll or after `lifetime`, whichever is first.
nonisolated enum ReaderWelcomeTiming {
    static let lifetime: Duration = .seconds(4)

    static func isShowing(elapsed: Duration, hasScrolled: Bool) -> Bool {
        !hasScrolled && elapsed < lifetime
    }
}

nonisolated enum ReaderWelcomePlacement {
    static let gap: CGFloat = 8
    static let pillHeight: CGFloat = 44

    /// The pill's top edge, in the reader's coordinates. Normally `defaultTop` (under the top bar); if the
    /// chapter heading (chip and title) is on screen there, just below the title instead.
    static func top(defaultTop: CGFloat, heading: CGRect?) -> CGFloat {
        guard let heading, !heading.isNull,
              heading.minY.isFinite, heading.maxY.isFinite, heading.height > 0 else { return defaultTop }
        let covers = heading.maxY > defaultTop && heading.minY < defaultTop + pillHeight
        return covers ? heading.maxY + gap : defaultTop
    }
}

/// The chapter heading's frame, kept out of the reader's own state so only the pill redraws when it moves.
@Observable
final class ReaderHeadingFrame {
    private(set) var frame: CGRect?

    func update(_ new: CGRect) {
        guard new.minY.isFinite, new.maxY.isFinite, new.height > 0 else { return }
        if let frame, abs(frame.minY - new.minY) < 0.5, abs(frame.maxY - new.maxY) < 0.5 { return }
        frame = new
    }

    /// The heading scrolled away (lazy rows are removed), so it can no longer be covered.
    func clear() { if frame != nil { frame = nil } }
}

/// Places the pill from the heading's position. Reads the heading frame here, not in the reader's body.
private struct WelcomePillPlacement<Content: View>: View {
    let heading: ReaderHeadingFrame
    let defaultTop: CGFloat
    @ViewBuilder let content: Content
    /// Top of this overlay in the reader's coordinates (it may sit inside a safe area).
    @State private var overlayTop: CGFloat = 0

    var body: some View {
        let wanted = ReaderWelcomePlacement.top(defaultTop: overlayTop + defaultTop, heading: heading.frame)
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(readerCoordinateSpace)).minY } action: { top in
                    if top.isFinite, abs(top - overlayTop) > 0.5 { overlayTop = top }
                }
            content.padding(.top, max(defaultTop, wanted - overlayTop))
        }
    }
}

private struct WelcomeBackPill: View {
    let verse: Int
    let theme: ReaderTheme
    let fromStart: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("Welcome back · verse \(verse)")
                .font(ReaderFonts.ui(14, weight: .semibold))
            Button("From the start", action: fromStart)
                .font(ReaderFonts.ui(13, weight: .semibold))
                .padding(.horizontal, 12)
                .frame(height: 34)
                .background(theme == .cream ? Color(hex: "5A3E2E") : Color(hex: "4A3628"), in: Capsule())
                .foregroundStyle(Color(hex: theme == .night ? "F1E3CC" : "FBEFE2"))
        }
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .frame(height: 44)
        .foregroundStyle(Color(hex: theme == .cream ? "F7EEDD" : "2B1A10"))
        .background(theme == .cream ? Color(hex: "3B2417") : Color(hex: theme == .clay ? "FBEFE2" : "F1E3CC"), in: Capsule())
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Passage layout

/// Which blocks to show, how far apart, and where the drop capital goes.
enum PassageLayout {
    static let proseKinds: Set<String> = ["p", "m", "pi", "nb", "verse"]
    static let poetryKinds: Set<String> = ["q1", "q2", "q3"]

    static func blocks(for text: ChapterText, layout: ReaderTextLayout, showHeadings: Bool) -> [PassageBlock] {
        guard layout == .paragraphs, let source = text.layout else {
            // Verse by verse (and API chapters without structure): one block per verse.
            return text.verses.map { PassageBlock(kind: "verse", runs: [PassageRun(verse: $0.number, text: nil, italic: nil, wordsOfJesus: nil),
                                                                        PassageRun(verse: nil, text: $0.text, italic: nil, wordsOfJesus: nil)]) }
        }
        return source.filter { showHeadings || $0.kind != "s" }
    }

    static func rows(for blocks: [PassageBlock]) -> [PassageRow] {
        // A poetry line or paragraph can carry on a verse begun in an earlier block, so each row
        // knows which verse it starts inside.
        var current: Int?
        var rows = blocks.enumerated().map { index, block in
            let numbers = block.runs.compactMap(\.verse)
            let row = PassageRow(id: index, block: block, inheritedVerse: current, verses: numbers)
            if let last = numbers.last { current = last }
            return row
        }
        // A verse's note mark goes after its last word, so each row needs to know whether its last
        // verse carries on into the next block of text.
        for index in rows.indices {
            guard let last = rows[index].shownVerses.last,
                  let next = rows[(index + 1)...].first(where: { !$0.shownVerses.isEmpty }) else { continue }
            rows[index].continuesLastVerse = next.continuedVerse == last
        }
        return rows
    }

    /// Blocks that hold Bible text (headings, Selah and the like never take a highlight).
    static func isScripture(_ kind: String) -> Bool { proseKinds.contains(kind) || poetryKinds.contains(kind) }

    /// The first block of running text, only when it starts the chapter (verse 1).
    static func dropCapIndex(in blocks: [PassageBlock]) -> Int? {
        guard let index = blocks.firstIndex(where: { proseKinds.contains($0.kind) || poetryKinds.contains($0.kind) }),
              proseKinds.contains(blocks[index].kind), blocks[index].firstVerse == 1 else { return nil }
        return index
    }

    static func topPadding(_ blocks: [PassageBlock], index: Int) -> CGFloat {
        guard index > 0 else { return 0 }
        let block = blocks[index], previous = blocks[index - 1]
        if block.kind == "b" { return 0 }
        if previous.kind == "b" { return 0 }
        if poetryKinds.contains(block.kind) {
            // Poetry lines sit close; a new verse gets a small gap (FmtPsalm), stanzas come from `b`.
            guard poetryKinds.contains(previous.kind) else { return 14 }
            return block.firstVerse != nil ? 10 : 0
        }
        if block.kind == "verse" { return 10 }
        return 14
    }


    static func blockIndex(containing verse: Int, in blocks: [PassageBlock]) -> Int? {
        // Blocks are in verse order: the last block that starts at or before the verse holds it.
        blocks.lastIndex { ($0.firstVerse ?? .max) <= verse }
    }
}

struct PassageRow: Identifiable, Equatable {
    let id: Int
    let block: PassageBlock
    /// The verse this block continues, when it starts part-way through one.
    var inheritedVerse: Int? = nil
    /// Every verse number that starts in this block.
    var verses: [Int] = []
    /// True when the last verse shown here carries on into the next block of text.
    var continuesLastVerse = false

    /// The verse this block picks up from an earlier block, if it starts part-way through one.
    var continuedVerse: Int? {
        guard PassageLayout.isScripture(block.kind) else { return nil }
        let first = block.runs.first { $0.verse != nil || $0.displayedText != nil }
        return first?.verse == nil ? inheritedVerse : nil
    }

    /// The verses whose text appears in this block, in order (including a continued one).
    var shownVerses: [Int] {
        guard PassageLayout.isScripture(block.kind) else { return [] }
        return (continuedVerse.map { [$0] } ?? []) + verses
    }

    /// Verses with a note whose last word is in this block (where the note mark goes).
    func noteVerses(in notes: [Int: [JournalEntry]]) -> [Int] {
        guard !notes.isEmpty else { return [] }
        return shownVerses.enumerated().compactMap { offset, verse in
            guard notes[verse] != nil, !(continuesLastVerse && offset == shownVerses.count - 1) else { return nil }
            return verse
        }
    }
}

extension PassageBlock {
    var firstVerse: Int? { runs.lazy.compactMap(\.verse).first }
}

struct PassageStyle: Equatable {
    let theme: ReaderTheme
    let size: Double
    let fontChoice: ReaderFontChoice
    let showNumbers: Bool
    let showItalics: Bool
    var welcomeHighlight: Int? = nil

    var bodyFont: UIFont { ReaderFonts.bibleUIFont(size, choice: fontChoice) }
    /// Line height is 1.7 × the font size, baseline to baseline. Literata's own line height is
    /// already tall, so only the difference is added.
    var lineSpacing: CGFloat { max(0, size * 1.7 - bodyFont.lineHeight) }
    var numberSize: CGFloat { max(10, size * 0.58) }
    var numberRaise: CGFloat { size * 0.32 }
    /// Three-digit verses still fit when Dynamic Type scales the Aa base size.
    var numberColumn: CGFloat {
        guard showNumbers else { return 0 }
        let font = ReaderFonts.uiUIFont(numberSize, weight: .black)
        return max(26, ceil(("888" as NSString).size(withAttributes: [.font: font]).width) + 4)
    }
    var highlight: Color { Color(hex: HighlightPalette.display(base: "E9B949", theme: theme)) }
    var highlightInk: Color? { Color(hex: HighlightPalette.ink) }
}

/// One piece of a passage: running text or a verse number, in the order it is shown.
struct PassagePiece: Equatable {
    enum Kind: Equatable { case text(italic: Bool), number, space }
    var kind: Kind
    var string: String
    var verse: Int?

    /// Joins runs with single spaces: a space before each verse number, none after it, and none
    /// before punctuation. `hiding` drops one verse number (the drop capital's).
    static func pieces(for runs: [PassageRun], showNumbers: Bool, showItalics: Bool, hiding hiddenVerse: Int? = nil,
                       startingVerse: Int? = nil) -> [PassagePiece] {
        var pieces: [PassagePiece] = []
        var verse = startingVerse
        var afterNumber = false
        for run in runs {
            if let number = run.verse {
                verse = number
                guard showNumbers, number != hiddenVerse else { continue }
                if let last = pieces.last, !last.string.hasSuffix(" ") {
                    pieces.append(PassagePiece(kind: .space, string: " ", verse: nil))
                }
                pieces.append(PassagePiece(kind: .number, string: "\(number)", verse: number))
                afterNumber = true
                continue
            }
            guard let raw = run.displayedText else { continue }
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
            guard !value.isEmpty else { continue }
            let needsSpace = !pieces.isEmpty && !afterNumber && !(pieces.last?.string.hasSuffix(" ") ?? true)
                && !(value.first.map { ",.;:!?)]’”'".contains($0) } ?? false)
                && !(pieces.last?.string.last.map { "([‘“".contains($0) } ?? false)
            let italic = showItalics && run.italic != nil
            pieces.append(PassagePiece(kind: .text(italic: italic), string: (needsSpace ? " " : "") + value, verse: verse))
            afterNumber = false
        }
        return pieces
    }

    /// Removes the first letter (with any opening quote) for the drop capital.
    static func removingDropLetter(from pieces: [PassagePiece]) -> (letter: String, rest: [PassagePiece])? {
        guard let index = pieces.firstIndex(where: { if case .text = $0.kind { true } else { false } }) else { return nil }
        let string = pieces[index].string
        guard let letterIndex = string.firstIndex(where: \.isLetter) else { return nil }
        let end = string.index(after: letterIndex)
        var rest = pieces
        rest[index].string = String(string[end...])
        // Nothing before the first text piece but numbers: drop leading spaces.
        rest.removeFirst(index)
        return (String(string[..<end]).trimmingCharacters(in: .whitespaces), rest)
    }
}

private struct PassageBlockView: View, Equatable {
    let block: PassageBlock
    let style: PassageStyle
    let dropCap: Bool
    let highlightedVerse: Int?
    /// The verse this block starts inside (a poetry line or paragraph that continues a verse).
    var inheritedVerse: Int? = nil
    /// Display colour (hex) per verse for the reader's highlights, only for verses in this block.
    var marks: [Int: String] = [:]
    /// Verses in this block that get a note mark after their last word.
    var noteVerses: [Int] = []
    /// The row this block is, so a hold on its text can say where it happened.
    var rowID = -1
    /// Verses in this block that are selected (tapped).
    var selected: Set<Int> = []

    private var theme: ReaderTheme { style.theme }
    private var size: Double { style.size }

    var body: some View {
        Group {
            switch block.kind {
            case "b": Color.clear.frame(height: 16)
            case "qs":
                Text(joinedText).font(ReaderFonts.bible(size - 2, choice: style.fontChoice, italic: true))
                    .foregroundStyle(theme.secondary).frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 2)
            case "qc": acrosticHeading
            case "ms":
                HStack(spacing: 12) { line; Text(joinedText).font(ReaderFonts.bible(size - 4, choice: style.fontChoice)).tracking(3).fixedSize(); line }
                    .foregroundStyle(theme.secondary).padding(.vertical, 10)
            case "s":
                Text(joinedText).font(ReaderFonts.ui(size - 1, weight: .semibold)).foregroundStyle(theme.secondary).padding(.top, 8)
            case "colophon":
                Text(joinedText).font(ReaderFonts.bible(size - 3, choice: style.fontChoice, italic: true)).foregroundStyle(theme.faded)
                    .frame(maxWidth: .infinity, alignment: .center).padding(.top, 14)
            case "q1", "q2", "q3", "verse": gutterLine
            default: prose
            }
        }
        .overlay(alignment: .topLeading) {
            if let verse = highlightedVerse, block.runs.contains(where: { $0.verse == verse }) {
                ReaderVerseAnchor(block: block, style: style, dropCap: dropCap, verse: verse)
            }
        }
    }

    @ViewBuilder private var prose: some View {
        let pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers, showItalics: style.showItalics,
                                         hiding: dropCap ? block.firstVerse : nil, startingVerse: inheritedVerse)
        if dropCap, let drop = PassagePiece.removingDropLetter(from: pieces) {
            DropCapitalParagraph(letter: drop.letter, pieces: drop.rest, style: style, highlightedVerse: highlightedVerse,
                                 marks: marks, noteVerses: noteVerses, firstVerse: block.firstVerse, rowID: rowID,
                                 selected: selected)
                .readerBleed()
                .accessibilityElement()
                .accessibilityLabel(drop.letter + drop.rest.map(\.string).joined())
        } else {
            HangingLine(pieces: pieces, style: style, highlightedVerse: highlightedVerse, verse: nil,
                        hangingIndent: 0, marks: marks, noteVerses: noteVerses, rowID: rowID, selected: selected)
                .readerBleed()
                .accessibilityElement()
                .accessibilityLabel(pieces.map(\.string).joined())
                .padding(.leading, block.kind == "pi" ? 16 : 0)
        }
    }

    /// Poetry lines and verse-by-verse: the verse number sits in a narrow column at the left.
    private var gutterLine: some View {
        let verse = block.firstVerse
        let pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers, showItalics: style.showItalics, hiding: verse,
                                         startingVerse: inheritedVerse)
        // TextKit views have no SwiftUI baseline, so the number is placed from the font metrics:
        // its baseline a little above the line's first baseline.
        let numberFont = ReaderFonts.uiUIFont(style.numberSize, weight: .black)
        let numberTop = style.bodyFont.ascender - numberFont.ascender - style.numberRaise * 0.5
        let column = style.numberColumn
        // A highlighted verse's stroke runs back over its number, which sits in the gutter.
        let isSelected = verse.map { selected.contains($0) } ?? false
        let numberInside = style.showNumbers && verse != nil && (marks[verse ?? 0] != nil || highlightedVerse == verse || isSelected)
        let numberInk = marks[verse ?? 0] != nil && !isSelected ? Color(hex: HighlightPalette.ink) : theme.accent
        return ZStack(alignment: .topLeading) {
            // Wrapped parts of a poetry line hang further in, so they don't read as new lines.
            HangingLine(pieces: pieces, style: style, highlightedVerse: highlightedVerse, verse: verse ?? inheritedVerse,
                        hangingIndent: block.kind == "verse" ? 0 : 22, marks: marks, noteVerses: noteVerses,
                        leadingReach: numberInside ? column + indent : 0, rowID: rowID, selected: selected)
                .readerBleed(reach: numberInside ? column + indent : 0)
                .accessibilityElement()
                .accessibilityLabel(pieces.map(\.string).joined())
                .padding(.leading, column + indent)
            if style.showNumbers {
                Text(verse.map(String.init) ?? " ")
                    .font(ReaderFonts.ui(style.numberSize, weight: .black)).foregroundStyle(numberInk)
                    .padding(.top, max(0, numberTop))
                    .frame(width: column, alignment: .leading)
                    .accessibilityHidden(verse == nil)
            }
        }
    }

    private var indent: CGFloat {
        switch block.kind {
        case "q2": 22
        case "q3": 44
        case "q1": block.firstVerse == nil ? 22 : 0
        default: 0
        }
    }

    private var line: some View { Rectangle().fill(theme.secondary.opacity(0.45)).frame(height: 1) }
    private var acrosticHeading: some View {
        let parts = joinedText.split(separator: " ", maxSplits: 1).map(String.init)
        return HStack(spacing: 10) {
            if let first = parts.first { Text(first).font(ReaderFonts.bible(size, choice: style.fontChoice)).foregroundStyle(theme.accent) }
            if parts.count > 1 { Text(parts[1]).tracking(2) }
        }
        .font(ReaderFonts.bible(size - 5, choice: style.fontChoice))
        .environment(\.layoutDirection, .leftToRight)
        .foregroundStyle(theme.secondary).frame(maxWidth: .infinity, alignment: .center).padding(.top, 22).padding(.bottom, 6)
    }
    private var joinedText: String { block.runs.compactMap(\.displayedText).joined(separator: " ") }
}

extension View {
    /// Cancels the room `DropCapTextView` reaches past its text, so layout is the same as the text alone.
    func readerBleed(reach: CGFloat = 0) -> some View {
        padding(.leading, -(DropCapTextView.sideBleed + reach)).padding(.trailing, -DropCapTextView.sideBleed)
            .padding(.vertical, -DropCapTextView.verticalBleed)
    }
}

/// Builds the styled string for a passage, for TextKit (every Bible paragraph and poetry line).
enum PassageText {
    /// Marker strokes (`HlPolish`): the fill colour of a highlighted verse, and which verse it is, so
    /// two neighbouring verses of the same colour still get separate strokes.
    static let strokeKey = NSAttributedString.Key("readerStroke")
    static let strokeVerseKey = NSAttributedString.Key("readerStrokeVerse")
    /// Extra room after the space in front of a verse number, so a highlight's rounded end never
    /// touches the next verse's highlight.
    static let numberGap: CGFloat = 3

    /// The stroke colour a verse shows, if it has one: the brief jump highlight, or the reader's marker.
    static func fill(style: PassageStyle, highlightedVerse: Int?, marks: [Int: String], verse: Int?) -> UIColor? {
        guard let verse else { return nil }
        if verse == highlightedVerse { return UIColor(style.highlight) }
        return marks[verse].map { UIColor(Color(hex: $0)) }
    }

    /// For each verse in `verses`, the index of its last text piece: the note mark goes right after it.
    static func noteMarkPieces(_ pieces: [PassagePiece], verses: [Int], verseForAll: Int? = nil) -> [Int: Int] {
        guard !verses.isEmpty else { return [:] }
        var result: [Int: Int] = [:]
        for (index, piece) in pieces.enumerated() {
            guard case .text = piece.kind, let verse = piece.verse ?? verseForAll, verses.contains(verse) else { continue }
            result[verse] = index
        }
        return Dictionary(uniqueKeysWithValues: result.map { ($0.value, $0.key) })
    }

    static func attributed(_ pieces: [PassagePiece], style: PassageStyle, highlightedVerse: Int?,
                           verseForAll: Int? = nil, hangingIndent: CGFloat = 0,
                           marks: [Int: String] = [:], noteVerses: [Int] = [],
                           selected: Set<Int> = []) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = style.lineSpacing
        paragraph.headIndent = hangingIndent
        let result = NSMutableAttributedString()
        let notes = noteMarkPieces(pieces, verses: noteVerses, verseForAll: verseForAll)
        for (index, piece) in pieces.enumerated() {
            var attributes: [NSAttributedString.Key: Any] = [.paragraphStyle: paragraph]
            switch piece.kind {
            case .number:
                attributes[.font] = ReaderFonts.uiUIFont(style.numberSize, weight: .black)
                attributes[.foregroundColor] = UIColor(style.theme.accent)
                attributes[.baselineOffset] = style.numberRaise
            case .text(let italic):
                attributes[.font] = ReaderFonts.bibleUIFont(style.size, choice: style.fontChoice, italic: italic)
                attributes[.foregroundColor] = UIColor(style.theme.text)
            case .space:
                attributes[.font] = style.bodyFont
                attributes[.kern] = numberGap
            }
            let verse = piece.verse ?? verseForAll
            if piece.kind != .space, let verse, selected.contains(verse) {
                // Selected: a soft accent tint and an accent underline, in place of any highlight, so it
                // never reads as one. The words keep the theme's text colour.
                attributes[strokeKey] = style.theme.selectTint
                attributes[strokeVerseKey] = verse
                if case .text = piece.kind {
                    attributes[.underlineStyle] = NSUnderlineStyle.single.rawValue
                    attributes[.underlineColor] = UIColor(style.theme.accent)
                }
            } else if piece.kind != .space, let fill = fill(style: style, highlightedVerse: highlightedVerse, marks: marks, verse: verse) {
                attributes[strokeKey] = fill
                attributes[strokeVerseKey] = verse ?? 0
                // Highlighted words and their verse number are always dark ink.
                if verse == highlightedVerse {
                    if let ink = style.highlightInk { attributes[.foregroundColor] = UIColor(ink) }
                } else {
                    attributes[.foregroundColor] = UIColor(Color(hex: HighlightPalette.ink))
                }
            }
            result.append(NSAttributedString(string: piece.string, attributes: attributes))
            if let verse = notes[index] {
                let mark = NSMutableAttributedString(attachment: NoteMarkIcon.attachment(verse: verse, color: UIColor(style.theme.accent)))
                mark.addAttributes([.paragraphStyle: paragraph, .font: style.bodyFont], range: NSRange(location: 0, length: mark.length))
                result.append(mark)
            }
        }
        return result
    }
}

/// The chapter's first paragraph: a large accent letter at the top left. Only the lines beside it
/// wrap around it (a TextKit exclusion path); the rest of the paragraph uses the full width. The
/// letter's baseline sits on the second line's baseline. When verse 1 is highlighted the letter gets a
/// matching rounded tile and turns dark ink.
private struct DropCapitalParagraph: UIViewRepresentable {
    let letter: String
    let pieces: [PassagePiece]
    let style: PassageStyle
    let highlightedVerse: Int?
    var marks: [Int: String] = [:]
    var noteVerses: [Int] = []
    /// The chapter's first verse, whose highlight the tile follows.
    var firstVerse: Int?
    var rowID = -1
    var selected: Set<Int> = []

    func makeUIView(context: Context) -> DropCapTextView { DropCapTextView() }

    func updateUIView(_ view: DropCapTextView, context: Context) {
        view.listen(row: rowID, press: context.environment.readerPress, card: UIColor(style.theme.card))
        // A selected first verse puts the selection tint behind the big letter, never a highlight colour.
        let isSelected = firstVerse.map { selected.contains($0) } ?? false
        let tile = isSelected ? style.theme.selectTint
            : PassageText.fill(style: style, highlightedVerse: highlightedVerse, marks: marks, verse: firstVerse)
        view.configure(letter: letter,
                       text: PassageText.attributed(pieces, style: style, highlightedVerse: highlightedVerse, marks: marks,
                                                    noteVerses: noteVerses, selected: selected),
                       letterColor: tile == nil || isSelected ? UIColor(style.theme.dropCap) : UIColor(Color(hex: HighlightPalette.ink)),
                       bodyFont: style.bodyFont, tile: tile)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: DropCapTextView, context: Context) -> CGSize? {
        uiView.size(forProposedWidth: proposal.width ?? 340)
    }
}

/// A paragraph or poetry line laid out by TextKit, so wrapped parts can hang and highlights can be
/// rounded strokes. The view reaches a little past the text on every side to draw them.
struct HangingLine: UIViewRepresentable {
    let pieces: [PassagePiece]
    let style: PassageStyle
    let highlightedVerse: Int?
    let verse: Int?
    let hangingIndent: CGFloat
    var marks: [Int: String] = [:]
    var noteVerses: [Int] = []
    /// How far the first line's stroke reaches left to take in a verse number sitting beside the text.
    var leadingReach: CGFloat = 0
    var rowID = -1
    var selected: Set<Int> = []

    func makeUIView(context: Context) -> DropCapTextView { DropCapTextView() }

    func updateUIView(_ view: DropCapTextView, context: Context) {
        view.listen(row: rowID, press: context.environment.readerPress, card: UIColor(style.theme.card))
        view.configure(letter: nil, text: PassageText.attributed(pieces, style: style, highlightedVerse: highlightedVerse,
                                                                  verseForAll: verse, hangingIndent: hangingIndent,
                                                                  marks: marks, noteVerses: noteVerses, selected: selected),
                       letterColor: .clear, bodyFont: style.bodyFont, leadingReach: leadingReach)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: DropCapTextView, context: Context) -> CGSize? {
        uiView.size(forProposedWidth: proposal.width ?? 340)
    }
}

/// TextKit text for the reader: the drop capital paragraph (with `letter`), prose paragraphs and
/// hanging poetry lines.
///
/// Highlights are drawn here as marker strokes (`HlPolish`): each line of a highlighted verse is its
/// own rounded rectangle, 5 pt corners, 2 pt above and below and 3 pt either side of the words, so
/// there is air between lines and between verses. The view is bigger than its text by `bleed` so the
/// strokes can reach past the text column; SwiftUI cancels that with negative padding (`readerBleed`).
final class DropCapTextView: UIView, UIContextMenuInteractionDelegate {
    /// How far past the text the view reaches (left and right, top and bottom).
    static let sideBleed: CGFloat = 8
    static let verticalBleed: CGFloat = 4
    static let strokePadX: CGFloat = 3, strokePadY: CGFloat = 2, strokeRadius: CGFloat = 5, tileRadius: CGFloat = 10

    private let storage = NSTextStorage()
    private let layoutManager = NSLayoutManager()
    private let container = NSTextContainer(size: .zero)
    private let letterLabel = UILabel()
    private var bodyFont = UIFont.systemFont(ofSize: 19)
    private var laidOutWidth: CGFloat = -1
    private var letterFrame = CGRect.zero
    private var cachedHeights: [CGFloat: CGFloat] = [:]
    private var configuredLetter: String?
    private var configuredText = NSAttributedString()
    private var configuredLetterColor = UIColor.clear
    private var configuredTile: UIColor?
    private var leadingReach: CGFloat = 0
    private var rowID = -1
    private weak var press: ReaderPressTracker?
    /// The lines the open menu was made for, and the card colour behind them when they lift.
    private var heldRects: [CGRect] = []
    private var holdCard = UIColor.clear
    private var heldMenu: ReaderHoldMenu?

    private var bleedLeft: CGFloat { Self.sideBleed + leadingReach }
    private var bleedRight: CGFloat { Self.sideBleed }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
        // Press and hold is Apple's context menu, so it works alongside the scroll view the way
        // every system menu does.
        addInteraction(UIContextMenuInteraction(delegate: self))
        container.lineFragmentPadding = 0
        layoutManager.addTextContainer(container)
        storage.addLayoutManager(layoutManager)
        letterLabel.isAccessibilityElement = false
        addSubview(letterLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func listen(row: Int, press: ReaderPressTracker?, card: UIColor = .clear) {
        rowID = row
        self.press = press
        holdCard = card
    }

    // MARK: Press and hold (Apple's menu)

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction,
                                configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        let textPoint = CGPoint(x: location.x - bleedLeft, y: location.y - Self.verticalBleed)
        guard let hold = press?.menuProvider?(rowID, textPoint), !hold.lineRects.isEmpty else { return nil }
        heldRects = hold.lineRects.map { $0.offsetBy(dx: bleedLeft, dy: Self.verticalBleed) }
        heldMenu = hold
        let configuration = UIContextMenuConfiguration(identifier: nil, previewProvider: {
            VerseHoldPreview.controller(for: hold, width: min(380, max(200, self.bounds.width)))
        }) { _ in VerseHoldMenuBuilder.menu(for: hold) }
        configuration.preferredMenuElementOrder = .fixed
        return configuration
    }

    /// The verse lifts as its own lines on a card (the same for opening and closing).
    private func heldPreview() -> UITargetedPreview? {
        guard let heldMenu, let rect = heldRects.first else { return nil }
        let controller = VerseHoldPreview.controller(for: heldMenu, width: min(380, max(200, bounds.width)))
        let parameters = UIPreviewParameters()
        parameters.backgroundColor = heldMenu.cardColor
        let target = UIPreviewTarget(container: self, center: CGPoint(x: rect.midX, y: rect.midY))
        return UITargetedPreview(view: controller.view, parameters: parameters, target: target)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction,
                                previewForHighlightingMenuWithConfiguration configuration: UIContextMenuConfiguration) -> UITargetedPreview? { heldPreview() }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction,
                                previewForDismissingMenuWithConfiguration configuration: UIContextMenuConfiguration) -> UITargetedPreview? { heldPreview() }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration,
                               animator: UIContextMenuInteractionAnimating?) { press?.holdBegan() }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willEndFor configuration: UIContextMenuConfiguration,
                               animator: UIContextMenuInteractionAnimating?) {
        press?.holdEnded()
        heldRects = []
        heldMenu = nil
    }

    func configure(letter: String?, text: NSAttributedString, letterColor: UIColor, bodyFont: UIFont,
                   tile: UIColor? = nil, leadingReach: CGFloat = 0) {
        guard letter != configuredLetter
                || !configuredText.isEqual(to: text)
                || letterColor != configuredLetterColor
                || tile != configuredTile
                || leadingReach != self.leadingReach
                || self.bodyFont != bodyFont else { return }
        configuredLetter = letter
        configuredText = text.copy() as? NSAttributedString ?? text
        configuredLetterColor = letterColor
        configuredTile = tile
        self.leadingReach = leadingReach
        self.bodyFont = bodyFont
        storage.setAttributedString(text)
        letterLabel.text = letter
        letterLabel.textColor = letterColor
        laidOutWidth = -1
        cachedHeights.removeAll(keepingCapacity: true)
        setNeedsLayout()
        setNeedsDisplay()
    }

    func height(forWidth width: CGFloat) -> CGFloat {
        if let height = cachedHeights[width] { return height }
        layout(forWidth: width)
        let used = layoutManager.usedRect(for: container)
        let height = ceil(max(used.maxY, letterFrame.maxY))
        cachedHeights[width] = height
        return height
    }

    /// The size SwiftUI should give this view when offered `width` (which already includes the bleed).
    func size(forProposedWidth width: CGFloat) -> CGSize {
        let textWidth = max(1, width - bleedLeft - bleedRight)
        return CGSize(width: width, height: height(forWidth: textWidth) + 2 * Self.verticalBleed)
    }

    /// Lays out once without the letter to find the first two baselines, sizes the letter so its
    /// cap height spans from the first line's cap height to the second baseline, then lays out
    /// again with the letter's column excluded for those two lines only.
    private func layout(forWidth width: CGFloat) {
        guard width != laidOutWidth else { return }
        laidOutWidth = width
        container.size = CGSize(width: width, height: .greatestFiniteMagnitude)
        container.exclusionPaths = []
        layoutManager.ensureLayout(for: container)
        guard letterLabel.text?.isEmpty == false else { letterFrame = .zero; return }

        let lineHeight = bodyFont.lineHeight + ((storage.length > 0 ? storage.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle : nil)?.lineSpacing ?? 0)
        var baselines: [CGFloat] = []
        var fragments: [CGRect] = []
        layoutManager.enumerateLineFragments(forGlyphRange: layoutManager.glyphRange(for: container)) { rect, _, _, range, stop in
            let location = self.layoutManager.location(forGlyphAt: range.location)
            baselines.append(rect.minY + location.y)
            fragments.append(rect)
            if baselines.count == 2 { stop.pointee = true }
        }
        let first = baselines.first ?? bodyFont.ascender
        let second = baselines.count > 1 ? baselines[1] : first + lineHeight
        let secondBottom = fragments.count > 1 ? fragments[1].maxY : first - bodyFont.ascender + 2 * lineHeight

        let capTop = first - bodyFont.capHeight
        let probe = ReaderFonts.uiUIFont(100, weight: .black)
        let letterFont = probe.withSize(100 * (second - capTop) / probe.capHeight)
        letterLabel.font = letterFont
        let letterWidth = ceil(((letterLabel.text ?? "") as NSString).size(withAttributes: [.font: letterFont]).width)
        letterFrame = CGRect(x: 0, y: second - letterFont.ascender, width: letterWidth, height: letterFont.lineHeight)
        // Room for the letter's tile (it reaches 8 pt either side of the letter) and 5 pt of air before the text.
        container.exclusionPaths = [UIBezierPath(rect: CGRect(x: 0, y: 0, width: letterWidth + 16, height: secondBottom - 1))]
        layoutManager.ensureLayout(for: container)
    }

    func lineOffset(character: Int, width: CGFloat) -> CGFloat {
        guard width.isFinite, width > 0, storage.length > 0 else { return 0 }
        layout(forWidth: width)
        let index = max(0, min(character, storage.length - 1))
        let glyph = layoutManager.glyphIndexForCharacter(at: index)
        let offset = layoutManager.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil).minY
        return offset.isFinite ? max(0, offset) : 0
    }

    /// The character under a point (in this view's coordinates) once laid out at `width`.
    func characterIndex(at point: CGPoint, width: CGFloat) -> Int? {
        guard width.isFinite, width > 0, storage.length > 0 else { return nil }
        layout(forWidth: width)
        let index = layoutManager.characterIndex(for: point, in: container, fractionOfDistanceBetweenInsertionPoints: nil)
        return min(max(0, index), storage.length - 1)
    }

    /// The area covered by a run of characters, in this view's coordinates.
    func boundingRect(characters range: NSRange, width: CGFloat) -> CGRect {
        guard width.isFinite, width > 0, storage.length > 0, range.length > 0 else { return .zero }
        layout(forWidth: width)
        let glyphs = layoutManager.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
        var union = CGRect.null
        layoutManager.enumerateEnclosingRects(forGlyphRange: glyphs, withinSelectedGlyphRange: NSRange(location: NSNotFound, length: 0),
                                              in: container) { rect, _ in union = union.union(rect) }
        return union.isNull ? .zero : union
    }

    /// One rectangle per line of `range` (text coordinates), for lifting a verse.
    func lineRects(characters range: NSRange, width: CGFloat) -> [CGRect] {
        guard width.isFinite, width > 0, storage.length > 0, range.length > 0 else { return [] }
        layout(forWidth: width)
        let glyphs = layoutManager.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
        var rects: [CGRect] = []
        layoutManager.enumerateEnclosingRects(forGlyphRange: glyphs, withinSelectedGlyphRange: NSRange(location: NSNotFound, length: 0),
                                              in: container) { rect, _ in rects.append(rect) }
        return rects
    }

    /// Where each note icon sits (text coordinates), with the verse it belongs to.
    func noteMarkRects(width: CGFloat) -> [(verse: Int, rect: CGRect)] {
        guard width.isFinite, width > 0, storage.length > 0 else { return [] }
        layout(forWidth: width)
        var result: [(verse: Int, rect: CGRect)] = []
        storage.enumerateAttribute(.attachment, in: NSRange(location: 0, length: storage.length)) { value, range, _ in
            guard let mark = value as? NoteMarkAttachment else { return }
            let glyph = layoutManager.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
            var rect = layoutManager.boundingRect(forGlyphRange: glyph, in: container)
            // Only the icon itself, not the 4 pt of air in front of it.
            rect.origin.x += NoteMarkIcon.leadingGap
            rect.size.width = NoteMarkIcon.side
            result.append((mark.verse, rect))
        }
        return result
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layout(forWidth: max(1, bounds.width - bleedLeft - bleedRight))
        letterLabel.frame = letterFrame.offsetBy(dx: bleedLeft, dy: Self.verticalBleed)
    }

    override func draw(_ rect: CGRect) {
        layout(forWidth: max(1, bounds.width - bleedLeft - bleedRight))
        let range = layoutManager.glyphRange(for: container)
        let origin = CGPoint(x: bleedLeft, y: Self.verticalBleed)
        drawTile(at: origin)
        drawStrokes(at: origin)
        layoutManager.drawGlyphs(forGlyphRange: range, at: origin)
    }

    // MARK: Marker strokes

    /// The rounded tile behind a highlighted big first letter (10 pt corners).
    private func drawTile(at origin: CGPoint) {
        guard let tile = configuredTile, letterFrame != .zero else { return }
        let font = letterLabel.font ?? bodyFont
        let baseline = letterFrame.minY + font.ascender
        let scale = bodyFont.pointSize / 19
        // HlPolish proportions, centred on the existing letter: highlighting never reflows text.
        let rect = CGRect(x: letterFrame.midX - 23 * scale,
                          y: baseline - font.capHeight / 2 - 29 * scale,
                          width: 46 * scale, height: 58 * scale)
            .offsetBy(dx: origin.x, dy: origin.y)
        tile.setFill()
        UIBezierPath(roundedRect: rect, cornerRadius: Self.tileRadius).fill()
    }

    /// One rounded stroke per line of each highlighted verse, never touching the next one.
    private func drawStrokes(at origin: CGPoint) {
        guard storage.length > 0 else { return }
        let string = storage.string as NSString
        var strokes: [(rect: CGRect, colour: UIColor, line: CGFloat)] = []
        let full = NSRange(location: 0, length: storage.length)
        storage.enumerateAttribute(PassageText.strokeVerseKey, in: full) { value, run, _ in
            guard value != nil, let colour = storage.attribute(PassageText.strokeKey, at: run.location, effectiveRange: nil) as? UIColor else { return }
            let glyphs = layoutManager.glyphRange(forCharacterRange: trimmed(run, in: string), actualCharacterRange: nil)
            guard glyphs.length > 0 else { return }
            layoutManager.enumerateLineFragments(forGlyphRange: glyphs) { fragment, _, _, fragmentGlyphs, _ in
                let part = NSIntersectionRange(fragmentGlyphs, glyphs)
                guard part.length > 0 else { return }
                let characters = self.layoutManager.characterRange(forGlyphRange: part, actualGlyphRange: nil)
                let kept = self.trimmed(characters, in: string)
                guard kept.length > 0 else { return }
                let keptGlyphs = self.layoutManager.glyphRange(forCharacterRange: kept, actualCharacterRange: nil)
                // A range starting with a raised number can include the whole line fragment.
                // Measure individual glyphs and take the baseline from the unraised body text.
                var box = CGRect.null
                var baselineGlyph = keptGlyphs.location
                for glyph in keptGlyphs.location..<NSMaxRange(keptGlyphs) {
                    let character = self.layoutManager.characterIndexForGlyph(at: glyph)
                    let attributes = self.storage.attributes(at: character, effectiveRange: nil)
                    if ((attributes[.baselineOffset] as? NSNumber)?.doubleValue ?? 0) == 0 {
                        baselineGlyph = glyph
                    }
                    box = box.union(self.layoutManager.boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: self.container))
                }
                let baseline = fragment.minY + self.layoutManager.location(forGlyphAt: baselineGlyph).y
                var left = box.minX
                // A verse number in the gutter beside the first line belongs to the same stroke.
                if self.leadingReach > 0, fragmentGlyphs.location == 0, keptGlyphs.location == fragmentGlyphs.location { left = -self.leadingReach }
                let top = baseline - self.bodyFont.ascender - Self.strokePadY
                let height = self.bodyFont.ascender - self.bodyFont.descender + 2 * Self.strokePadY
                strokes.append((CGRect(x: left - Self.strokePadX, y: top, width: box.maxX - left + 2 * Self.strokePadX, height: height),
                                colour, fragment.minY))
            }
        }
        // Keep a small gap where one verse's stroke ends and the next begins on the same line.
        let minGap: CGFloat = 3
        for index in strokes.indices.dropFirst() where strokes[index].line == strokes[index - 1].line {
            let gap = strokes[index].rect.minX - strokes[index - 1].rect.maxX
            guard gap < minGap else { continue }
            let trim = (minGap - gap) / 2
            strokes[index - 1].rect.size.width -= trim
            strokes[index].rect.origin.x += trim
            strokes[index].rect.size.width -= trim
        }
        for stroke in strokes {
            stroke.colour.setFill()
            UIBezierPath(roundedRect: stroke.rect.offsetBy(dx: origin.x, dy: origin.y), cornerRadius: Self.strokeRadius).fill()
        }
    }

    /// `range` without the spaces and line breaks at either end.
    private func trimmed(_ range: NSRange, in string: NSString) -> NSRange {
        var start = range.location, end = NSMaxRange(range)
        while start < end, isBlank(string.character(at: start)) { start += 1 }
        while end > start, isBlank(string.character(at: end - 1)) { end -= 1 }
        return NSRange(location: start, length: end - start)
    }

    private func isBlank(_ unit: unichar) -> Bool {
        guard let scalar = Unicode.Scalar(unit) else { return false }
        return CharacterSet.whitespacesAndNewlines.contains(scalar)
    }
}

// MARK: - Bottom pill

private struct ReaderProgressPill: View {
    let theme: ReaderTheme; let verse: Int; let total: Int; let readCount: Int; let wordsLeft: Int
    var height: CGFloat = 66
    var body: some View {
        HStack(spacing: 12) {
            ZStack { Circle().stroke(theme.secondary.opacity(0.35), lineWidth: 5); Circle().trim(from: 0, to: min(1, Double(verse) / Double(max(1, total)))).stroke(Color(hex: "E9A23B"), style: StrokeStyle(lineWidth: 5, lineCap: .round)).rotationEffect(.degrees(-90)) }.frame(width: 38, height: 38)
            VStack(alignment: .leading, spacing: 0) {
                Text("Verse \(verse) of \(total)").font(ReaderFonts.ui(16, weight: .semibold))
                Text("about \(max(1, Int(ceil(Double(wordsLeft) / ReadingGate.wordsPerMinute)))) min left").font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary)
            }
            Spacer()
            if readCount > 0 {
                HStack(spacing: 6) {
                    SeedTile(chapter: 0, count: readCount, size: 24, showsNumber: false)
                    Image(systemName: "arrow.right").font(.system(size: 12))
                    SeedTile(chapter: 0, count: readCount + 1, size: 28, showsNumber: false)
                }.accessibilityElement(children: .ignore)
                    .accessibilityLabel("Next level: \(SeedToHarvest(count: readCount + 1).title)")
            }
        }.padding(.horizontal, 20).frame(height: height).background(theme.card, in: Capsule())
    }
}

// MARK: - Aa quick panel (PolishQuick)

private struct ReaderQuickPanel: View {
    @Binding var themeRaw: String; @Binding var textSize: Double; @Binding var fontRaw: String; let more: () -> Void
    @Environment(\.appTheme) private var theme
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                sizeButton("A−", size: 15, label: "Smaller text") { textSize = max(15, textSize - 1) }
                Text("\(Int(textSize))").font(ReaderFonts.ui(22, weight: .black)).frame(maxWidth: .infinity)
                    .accessibilityLabel("Text size \(Int(textSize))")
                sizeButton("A+", size: 20, label: "Larger text") { textSize = min(30, textSize + 1) }
            }
            HStack(spacing: 8) {
                ForEach(AppThemeChoice.allCases) { choice in
                    AppThemeTile(choice: choice, selection: $themeRaw, compact: true)
                }
            }
            .padding(.horizontal, 4)
            ReaderSegmentedControl(selection: $fontRaw, theme: theme, options: [
                (ReaderFontChoice.serif.rawValue, "Serif", ReaderFonts.bible(15, choice: .serif)),
                (ReaderFontChoice.sans.rawValue, "Sans", ReaderFonts.ui(15, weight: .semibold))
            ])
            Button(action: more) {
                HStack {
                    Text("More: spacing, verse numbers, translation").multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold))
                }
                .padding(.horizontal, 6).frame(minHeight: 40)
            }
            .font(ReaderFonts.ui(15, weight: .semibold))
        }
        .buttonStyle(.plain)
        .padding(14)
        .frame(width: 300)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 26))
        .shadow(color: Color(red: 40 / 255, green: 20 / 255, blue: 10 / 255).opacity(0.22), radius: 16, y: 12)
        .foregroundStyle(theme.text)
    }

    private func sizeButton(_ title: String, size: CGFloat, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(ReaderFonts.ui(size, weight: .black)).frame(width: 52, height: 48)
                .background(theme.chip, in: RoundedRectangle(cornerRadius: 16))
        }
        .accessibilityLabel(label)
    }
}

/// A two-way choice drawn from theme tokens (never the system segmented control).
struct ReaderSegmentedControl: View {
    @Binding var selection: String
    let theme: ReaderTheme
    let options: [(value: String, title: String, font: Font)]
    var selectedInk: Color? = nil
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let selected = selection == option.value
                Button { selection = option.value } label: {
                    Text(option.title).font(option.font)
                        .foregroundStyle(selected ? (selectedInk ?? theme.card) : theme.text)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(selected ? theme.text : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .hoverEffect(.highlight)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4).background(theme.chip, in: Capsule())
    }
}

/// Text-coloured (filled) or chip-coloured pill buttons used in the reader's sheets.
struct ReaderPillButtonStyle: ButtonStyle {
    let theme: ReaderTheme
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ReaderFonts.ui(15, weight: .semibold))
            .foregroundStyle(filled ? theme.onText : theme.text)
            .padding(.horizontal, 16).frame(minHeight: 44)
            .background(filled ? theme.text : theme.chip, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .hoverEffect(.highlight)
    }
}

/// The theme's switch: green when on, sand when off, white knob (FmtSettings).
struct ReaderSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack(spacing: 12) {
                configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                Capsule().fill(Color(hex: configuration.isOn ? ReaderTheme.switchOnHex : ReaderTheme.switchOffHex))
                    .frame(width: 50, height: 30)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(.white).frame(width: 24, height: 24).padding(3)
                            .shadow(color: .black.opacity(0.15), radius: 1, y: 1)
                    }
                    .animation(.easeOut(duration: 0.15), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}

// MARK: - Text layout sheet (FmtSettings)

private struct ReaderFormattingView: View {
    @State private var showingTranslation = false
    private var translation = TranslationChoice()
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ReaderSettings.font) private var fontRaw = ReaderFontChoice.serif.rawValue
    @AppStorage(ReaderSettings.layout) private var layout = ReaderTextLayout.paragraphs.rawValue
    @AppStorage(ReaderSettings.verseNumbers) private var numbers = true
    @AppStorage(ReaderSettings.headings) private var headings = true
    @AppStorage(ReaderSettings.italics) private var italics = true
    @Environment(\.appTheme) private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Text layout").font(ReaderFonts.ui(28, weight: .black))
                    Spacer()
                    Button("Done") { dismiss() }.buttonStyle(ReaderPillButtonStyle(theme: theme))
                }
                preview.padding(.top, 4)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Layout").font(ReaderFonts.ui(14, weight: .semibold))
                    ReaderSegmentedControl(selection: $layout, theme: theme, options: [
                        (ReaderTextLayout.paragraphs.rawValue, "Paragraphs", ReaderFonts.ui(15, weight: .semibold)),
                        (ReaderTextLayout.verses.rawValue, "Verse by verse", ReaderFonts.ui(15, weight: .semibold))
                    ])
                }
                .padding(.top, 4)
                settingRow("Verse numbers", isOn: $numbers)
                settingRow("Supplied words in italics", detail: "Words the translators added for sense", isOn: $italics)
                settingRow("Section headings", detail: "Where the translation has them, like the BSB", isOn: $headings)
                Button { showingTranslation = true } label: {
                    HStack(spacing: 6) {
                        Text("Translation").foregroundStyle(theme.text)
                        Spacer()
                        Text(translation.current?.abbreviation ?? "ASV").foregroundStyle(theme.secondary)
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).foregroundStyle(theme.secondary)
                    }
                    .font(ReaderFonts.ui(16, weight: .semibold))
                    .padding(.horizontal, 16).frame(minHeight: 52)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 18))
                }
                .sheet(isPresented: $showingTranslation) { TranslationPickerView(theme: theme).readerCard(width: 560, height: 700) }
                .accessibilityLabel("Translation, \(translation.current?.name ?? "ASV")")
            }
            .padding(.horizontal, 20).padding(.top, 24).padding(.bottom, 20)
        }
        .foregroundStyle(theme.text)
        .tint(theme.text)
        .presentationBackground(theme.page)
        .modifier(ReaderAppearanceScheme())
        .presentationDragIndicator(.visible)
    }

    /// Genesis 1:29–30 drawn by the reader's own passage view, so every choice shows live.
    private var preview: some View {
        let style = PassageStyle(theme: theme, size: 17, fontChoice: ReaderFontChoice(rawValue: fontRaw) ?? .serif,
                                 showNumbers: numbers, showItalics: italics, welcomeHighlight: nil)
        let blocks = ReaderLayoutPreview.blocks(layout: ReaderTextLayout(rawValue: layout) ?? .paragraphs)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                PassageBlockView(block: block, style: style, dropCap: false, highlightedVerse: nil)
                    .padding(.top, PassageLayout.topPadding(blocks, index: index))
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: 236, maxHeight: 236, alignment: .topLeading)
        .clipped()
        .background(theme.card, in: RoundedRectangle(cornerRadius: 24))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Preview")
    }

    private func settingRow(_ title: String, detail: String? = nil, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(ReaderFonts.ui(16, weight: .semibold))
                if let detail { Text(detail).font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary) }
            }
        }
        .toggleStyle(ReaderSwitchStyle())
        .padding(.horizontal, 16).frame(minHeight: detail == nil ? 52 : 64)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 18))
    }
}

enum ReaderLayoutPreview {
    private static let runs: [PassageRun] = [
        PassageRun(verse: 29, text: nil, italic: nil, wordsOfJesus: nil),
        PassageRun(verse: nil, text: "And God said, Behold, I have given you every herb yielding seed, which is upon the face of all the earth, and every tree, in which is the fruit of a tree yielding seed; to you it shall be for food:", italic: nil, wordsOfJesus: nil),
        PassageRun(verse: 30, text: nil, italic: nil, wordsOfJesus: nil),
        PassageRun(verse: nil, text: "and to every beast of the earth, and to every bird of the heavens, and to everything that creepeth upon the earth, wherein there is life,", italic: nil, wordsOfJesus: nil),
        PassageRun(verse: nil, text: nil, italic: "I have given", wordsOfJesus: nil),
        PassageRun(verse: nil, text: "every green herb for food: and it was so.", italic: nil, wordsOfJesus: nil)
    ]

    static func blocks(layout: ReaderTextLayout) -> [PassageBlock] {
        guard layout == .verses else { return [PassageBlock(kind: "p", runs: runs)] }
        return [PassageBlock(kind: "verse", runs: Array(runs[0...1])), PassageBlock(kind: "verse", runs: Array(runs[2...]))]
    }
}

// MARK: - Chapter sheet (PolishChapters) and Go to (Jump)

/// One sheet for getting around: the chapter grid first, Go to (every book) behind All books.
/// Choosing anything hands the route back to the reader, which swaps its text in place.
struct ReaderNavigatorSheet: View {
    let book: Book
    let chapter: Int
    let isRead: (Int) -> Bool
    var readCount: (Int) -> Int = { _ in 0 }
    let navigate: (ReaderRoute) -> Void
    @State private var showsAllBooks = false
    @State private var detent = PresentationDetent.fraction(0.78)
    /// iPad: opened from "All books" in the chapter popover, so it starts on Go to.
    var startsOnAllBooks = false
    @Environment(\.appTheme) private var theme

    var body: some View {
        Group {
            if showsAllBooks {
                GoToView(currentBook: book, currentChapter: chapter, theme: theme, navigate: navigate)
            } else {
                ChapterGridView(book: book, chapter: chapter, theme: theme, isRead: isRead, readCount: readCount, navigate: navigate) {
                    withAnimation(.easeInOut(duration: 0.25)) { showsAllBooks = true; detent = .large }
                }
            }
        }
        .foregroundStyle(theme.text)
        .tint(theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background((showsAllBooks ? theme.page : theme.card).ignoresSafeArea())
        .presentationDetents([.fraction(0.78), .large], selection: $detent)
        .presentationDragIndicator(.visible)
        .presentationBackground(showsAllBooks ? theme.page : theme.card)
        .modifier(ReaderAppearanceScheme())
        .presentationCornerRadius(32)
        .onAppear { if startsOnAllBooks { showsAllBooks = true; detent = .large } }
    }
}

struct ChapterGridView: View {
    let book: Book; let chapter: Int; let theme: ReaderTheme; let isRead: (Int) -> Bool; let readCount: (Int) -> Int
    let navigate: (ReaderRoute) -> Void
    let allBooks: () -> Void
    /// iPad popover: 8 tiles per row (iPhone 6), and search opens from the reader, not from inside the popover.
    var columnCount = 6
    var onSearch: ((ReaderSearchTarget) -> Void)? = nil
    private var columns: [GridItem] { Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ReferenceSearch(theme: theme, placeholder: "Go to John 3:16, or search", background: theme.field, border: theme.line, navigate: navigate,
                                onSearch: onSearch)
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(book.name).font(ReaderFonts.ui(24, weight: .black))
                        Text("\(book.chapterNumbers.filter(isRead).count) of \(book.chapterCount) read · reading chapter \(chapter)")
                            .font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
                    }
                    Spacer()
                    Button("All books", action: allBooks).buttonStyle(ReaderPillButtonStyle(theme: theme))
                }
                .padding(.top, 16)
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(book.chapterNumbers, id: \.self) { number in
                        ChapterTile(number: number, count: readCount(number), current: number == chapter, ring: 3) {
                            navigate(ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: number)))
                        }
                    }
                }
                .padding(.top, 14)
            }
            .padding(.horizontal, 18).padding(.top, 24).padding(.bottom, 24)
        }
    }
}

/// A chapter tile: unread or read colour (stage 30 adds the Seed to Harvest levels), ringed when current.
private struct ChapterTile: View {
    let number: Int; let count: Int; let current: Bool; let ring: CGFloat; let action: () -> Void
    var body: some View {
        Button(action: action) {
            SeedTile(chapter: number, count: count)
                .frame(maxWidth: .infinity)
                .overlay {
                    if current {
                        RoundedRectangle(cornerRadius: 14).strokeBorder(Color(hex: ReaderTheme.tileInkHex), lineWidth: ring)
                    }
                }
        }
        .buttonStyle(.plain)
        .pointerHover()
        .accessibilityValue(current ? "Reading now" : "")
    }
}

/// "Go to John 3:16": a typed reference goes straight there; anything else waits for word search.
struct ReferenceSearch: View {
    let theme: ReaderTheme
    let placeholder: String
    let background: Color
    let border: Color?
    let navigate: (ReaderRoute) -> Void
    var fieldHeight: CGFloat = 48
    /// When set, a word search is handed to the caller instead of opening here (used inside popovers).
    var onSearch: ((ReaderSearchTarget) -> Void)? = nil
    @State private var query = ""
    @State private var searchTarget: ReaderSearchTarget?
    private var translation = TranslationChoice()

    private var route: ReaderRoute? { BibleReferenceParser.resolved(query, translation: translation.current ?? .asv) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").font(.system(size: 16, weight: .bold)).foregroundStyle(theme.secondary)
                TextField("", text: $query, prompt: Text(placeholder).foregroundStyle(theme.secondary))
                    .font(ReaderFonts.ui(16))
                    .foregroundStyle(theme.text)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit(submit)
                    .accessibilityLabel("Go to a reference or search")
            }
            .padding(.horizontal, 16).frame(height: fieldHeight)
            .background(background, in: Capsule())
            .overlay { if let border { Capsule().strokeBorder(border, lineWidth: 1) } }
            if let route, let book = BibleCatalog.book(id: route.reference.bookID) {
                Button { navigate(route) } label: {
                    HStack {
                        Text("Go to \(book.id == "psalms" ? "Psalm" : book.name) \(route.reference.chapter)\(route.verse.map { ":\($0)" } ?? "")")
                        Spacer()
                        Image(systemName: "arrow.right").font(.system(size: 14, weight: .bold))
                    }
                    .font(ReaderFonts.ui(15, weight: .semibold))
                    .padding(.horizontal, 16).frame(minHeight: 44)
                    .background(theme.chip, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .readerSearchPresentation(item: $searchTarget) { target in
            ReaderSearchView(target: target, theme: theme, navigate: navigate)
        }
    }

    private func submit() {
        if let route { navigate(route) } else if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let target = ReaderSearchTarget(query: query, translation: translation.current ?? .asv)
            if let onSearch { onSearch(target) } else { searchTarget = target }
        }
    }
}

struct GoToView: View {
    let currentBook: Book
    let currentChapter: Int
    let theme: ReaderTheme
    let navigate: (ReaderRoute) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isWideWindow) private var isWide
    @State private var searchTarget: ReaderSearchTarget?
    @Query(filter: #Predicate<ChapterRead> { $0.checked }) private var reads: [ChapterRead]
    @State private var testament: String
    @State private var expandedBookID: String?
    private var translation = TranslationChoice()

    init(currentBook: Book, currentChapter: Int, theme: ReaderTheme, navigate: @escaping (ReaderRoute) -> Void) {
        self.currentBook = currentBook; self.currentChapter = currentChapter; self.theme = theme; self.navigate = navigate
        _testament = State(initialValue: currentBook.testament.rawValue)
        _expandedBookID = State(initialValue: currentBook.id)
    }

    private var chapterCounts: [String: [Int: Int]] {
        DailyReadRule.counted(reads).reduce(into: [:]) { $0[$1.bookID, default: [:]][$1.chapterNumber, default: 0] += 1 }
    }

    private var readChapters: [String: Set<Int>] {
        reads.reduce(into: [:]) { $0[$1.bookID, default: []].insert($1.chapterNumber) }
    }

    var body: some View {
        let read = readChapters
        let counts = chapterCounts
        ScrollViewReader { proxy in
          VStack(spacing: 0) {
            // The title, field and testament switch stay put; the books scroll beneath them.
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Go to").font(ReaderFonts.ui(isWide ? 26 : 32, weight: .black))
                    Spacer()
                    Button { dismiss() } label: {
                        if isWide {
                            Text("Done").font(ReaderFonts.ui(15, weight: .semibold))
                                .padding(.horizontal, 16).frame(height: 44).background(theme.chip, in: Capsule())
                        } else {
                        Image(systemName: "xmark").font(.system(size: 15, weight: .bold))
                            .frame(width: 44, height: 44).background(theme.chip, in: Circle())
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }
                ReferenceSearch(theme: theme, placeholder: "Search words, or type John 3:16", background: theme.card, border: theme.line, navigate: navigate, fieldHeight: 52,
                                onSearch: isWide ? { searchTarget = $0 } : nil)
                    .padding(.top, 16)
                HStack(spacing: 10) {
                    ReaderSegmentedControl(selection: $testament, theme: theme, options: [
                        (Testament.old.rawValue, "Old Testament", ReaderFonts.ui(15, weight: .semibold)),
                        (Testament.new.rawValue, "New", ReaderFonts.ui(15, weight: .semibold))
                    ], selectedInk: theme.onText)
                    translationChip
                }
                .padding(.top, 14).padding(.bottom, 6)
            }
            .zIndex(1)
            .background(theme.page)
            .padding(.horizontal, isWide ? 24 : 20).padding(.top, isWide ? 22 : 28)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(BibleBookSection.allCases.filter { $0.testament.rawValue == testament }) { section in
                        let total = section.books.reduce(0) { $0 + $1.chapterCount }
                        let done = section.books.reduce(0) { $0 + (read[$1.id]?.count ?? 0) }
                        HStack(alignment: .firstTextBaseline) {
                            Text(section.title.uppercased()).font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6)
                            Spacer()
                            Text("\(done) of \(total) chapters").font(ReaderFonts.ui(13))
                        }
                        .foregroundStyle(theme.secondary)
                        .padding(.horizontal, 4).padding(.top, 20).padding(.bottom, 10)
                        .id("section-\(section.id)")
                        ForEach(section.books) { book in
                            BookJumpRow(book: book, read: read[book.id] ?? [], counts: counts[book.id] ?? [:], current: book.id == currentBook.id ? currentChapter : nil,
                                        expanded: expandedBookID == book.id, theme: theme,
                                        toggle: {
                                            withAnimation(.easeInOut(duration: 0.2)) { expandedBookID = expandedBookID == book.id ? nil : book.id }
                                            // An opened book brings its chapters into view.
                                            if expandedBookID == book.id {
                                                Task { try? await Task.sleep(for: .milliseconds(220)); withAnimation { proxy.scrollTo(book.id, anchor: .top) } }
                                            }
                                        },
                                        navigate: navigate)
                                .id(book.id)
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 24)
            }
            .onAppear {
                Task {
                    try? await Task.sleep(for: .milliseconds(150))
                    proxy.scrollTo(initialScrollID, anchor: .top)
                }
            }
            .onChange(of: testament) { _, value in
                expandedBookID = value == currentBook.testament.rawValue ? currentBook.id : nil
                // Back on the current testament: its book; otherwise the start of the list.
                if value == currentBook.testament.rawValue {
                    proxy.scrollTo(initialScrollID, anchor: .top)
                } else if let first = BibleBookSection.allCases.first(where: { $0.testament.rawValue == value }) {
                    proxy.scrollTo("section-\(first.id)", anchor: .top)
                }
            }
          }
        }
        // This view also opens directly from the Library, outside ReaderNavigatorSheet.
        .foregroundStyle(theme.text)
        .tint(theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.page.ignoresSafeArea())
        .presentationBackground(theme.page)
        .preferredColorScheme(theme.colorScheme)
        .presentationCornerRadius(32)
        .overlay {
            if let searchTarget {
                ReaderSearchView(target: searchTarget, theme: theme, navigate: navigate,
                                 onBack: { self.searchTarget = nil })
            }
        }
        .readerCard(width: searchTarget == nil ? 580 : 620, height: searchTarget == nil ? 700 : 740, narrowRadius: 32)
        .presentationCompactAdaptation(searchTarget == nil ? .automatic : .fullScreenCover)
    }

    private var initialScrollID: String {
        if let section = BibleBookSection.allCases.first(where: { $0.books.first?.id == currentBook.id }) {
            return "section-\(section.id)"
        }
        return currentBook.id
    }

    private var translationChip: some View { TranslationMenu(readerTheme: theme) }

}

private struct BookJumpRow: View {
    let book: Book; let read: Set<Int>; let counts: [Int: Int]; let current: Int?; let expanded: Bool; let theme: ReaderTheme
    let toggle: () -> Void
    let navigate: (ReaderRoute) -> Void
    @Environment(\.isWideWindow) private var isWide
    private var columns: [GridItem] { Array(repeating: GridItem(.flexible(), spacing: 8), count: isWide ? 10 : 6) }

    private var detail: String {
        let grown = counts.values.filter { $0 >= 2 }.count
        let readDetail = "\(read.count) of \(book.chapterCount) read"
        return grown > 0 ? "\(readDetail) · \(grown) grown past once" : readDetail
    }

    var body: some View {
        if expanded {
            VStack(spacing: 14) {
                Button(action: toggle) {
                    HStack(spacing: 12) {
                        marker(height: 40)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(book.name).font(ReaderFonts.ui(19, weight: .black))
                            Text(detail).font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.up").font(.system(size: 15, weight: .bold))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(book.name), \(detail)")
                .accessibilityHint("Hides the chapters")
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(book.chapterNumbers, id: \.self) { chapter in
                        ChapterTile(number: chapter, count: counts[chapter] ?? 0, current: chapter == current, ring: 2) {
                            navigate(ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: chapter)))
                        }
                    }
                }
                growthLegend
            }
            .padding(14)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 24))
            .padding(.vertical, 4)
        } else {
            Button(action: toggle) {
                HStack(spacing: 12) {
                    marker(height: 30)
                    Text(book.name).font(ReaderFonts.ui(17, weight: .semibold))
                    Spacer()
                    Text("\(book.chapterCount)").font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary)
                }
                .padding(.horizontal, 14).frame(height: 54)
                .contentShape(Rectangle())
                .overlay(alignment: .bottom) { theme.line.frame(height: 1) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(book.name), \(book.chapterCount) \(book.chapterCount == 1 ? "chapter" : "chapters")")
            .accessibilityHint("Shows the chapters")
        }
    }

    private var growthLegend: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                ForEach(0..<6) { level in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: SeedToHarvest(count: level).fillHex()))
                        .frame(maxWidth: .infinity)
                        .frame(height: 8)
                        .overlay {
                            if level == 0 {
                                RoundedRectangle(cornerRadius: 4)
                                    .strokeBorder(Color(hex: ReaderTheme.tileBorderHex), lineWidth: 1)
                            }
                        }
                }
            }
            .accessibilityHidden(true)
            HStack {
                Text("Unread")
                Spacer()
                Text("Sown")
                Spacer()
                Text("Growing")
                Spacer()
                Text("Harvest")
            }
            .font(ReaderFonts.ui(12))
            .foregroundStyle(theme.secondary)
        }
    }

    private func marker(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4).fill(Color(hex: ReaderTheme.bookMarkerHex)).frame(width: 12, height: height)
            .accessibilityHidden(true)
    }
}

/// A repeated jump to the same verse still needs to scroll and highlight again.
struct ReaderVerseJump: Equatable {
    let id = UUID()
    let verse: Int?
}

struct ReaderVerseAnchorID: Hashable {
    let verse: Int
}

/// A zero-impact scroll target inside a paragraph. Measuring the cited line avoids jumping
/// to a paragraph's beginning when its later verses are more than a screen away.
private struct ReaderVerseAnchor: View {
    let block: PassageBlock
    let style: PassageStyle
    let dropCap: Bool
    let verse: Int

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Color.clear.frame(height: ReaderVerseLocation.offset(block: block, style: style,
                                                                     dropCap: dropCap, verse: verse, width: geometry.size.width))
                Color.clear.frame(height: 1).id(ReaderVerseAnchorID(verse: verse))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

enum ReaderVerseLocation {
    static func offset(block: PassageBlock, style: PassageStyle, dropCap: Bool, verse: Int, width: CGFloat) -> CGFloat {
        guard width.isFinite, width > 0 else { return 0 }
        // Poetry/verse rows already start at the target verse; only prose needs an internal target.
        guard !["q1", "q2", "q3", "verse"].contains(block.kind) else { return 0 }
        var pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers,
                                        showItalics: style.showItalics, hiding: dropCap ? block.firstVerse : nil)
        var letter: String?
        if dropCap, let drop = PassagePiece.removingDropLetter(from: pieces) {
            letter = drop.letter
            pieces = drop.rest
        }
        guard let first = pieces.firstIndex(where: { $0.verse == verse }) else { return 0 }
        let character = pieces.prefix(first).reduce(0) { $0 + $1.string.utf16.count }
        let view = DropCapTextView()
        view.configure(letter: letter, text: PassageText.attributed(pieces, style: style, highlightedVerse: nil),
                       letterColor: .clear, bodyFont: style.bodyFont)
        return view.lineOffset(character: character, width: max(1, width - (block.kind == "pi" ? 16 : 0)))
    }
}

/// Which verse a press landed on, and where that verse sits inside its block.
struct ReaderVerseHit: Equatable {
    let verse: Int
    /// The verse's area in the block's own coordinates.
    let rect: CGRect
}

extension ReaderVerseLocation {
    /// A row laid out the way it is shown, for finding what a touch landed on.
    private struct Measured {
        let view: DropCapTextView
        let pieces: [PassagePiece]
        let origin: CGPoint
        let textWidth: CGFloat
        let verses: [Int]
        let noteVerses: [Int]
        /// Offset of each piece's first character, counting the note icons put in the text.
        let offsets: [Int]
    }

    private static func measure(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat, noteVerses: [Int]) -> Measured? {
        guard width.isFinite, width > 0, PassageLayout.isScripture(row.block.kind) else { return nil }
        let block = row.block
        let gutter = ["q1", "q2", "q3", "verse"].contains(block.kind)
        var pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers, showItalics: style.showItalics,
                                         hiding: dropCap ? block.firstVerse : (gutter ? block.firstVerse : nil),
                                         startingVerse: row.inheritedVerse)
        var letter: String?
        if dropCap, let drop = PassagePiece.removingDropLetter(from: pieces) {
            letter = drop.letter
            pieces = drop.rest
        }
        let verses = row.shownVerses
        guard let only = verses.first else { return nil }
        var textOrigin = CGPoint.zero
        var textWidth = width
        if gutter {
            let indent: CGFloat = switch block.kind {
            case "q2": 22
            case "q3": 44
            case "q1": block.firstVerse == nil ? 22 : 0
            default: 0
            }
            let number = style.numberColumn
            textOrigin.x = number + indent
            textWidth = max(1, width - number - indent)
        } else if block.kind == "pi" {
            textOrigin.x = 16
            textWidth = max(1, width - 16)
        }
        let view = DropCapTextView()
        view.configure(letter: letter, text: PassageText.attributed(pieces, style: style, highlightedVerse: nil,
                                                                    verseForAll: gutter ? only : nil, hangingIndent: gutter && block.kind != "verse" ? 22 : 0,
                                                                    noteVerses: noteVerses),
                       letterColor: .clear, bodyFont: style.bodyFont)
        let notes = PassageText.noteMarkPieces(pieces, verses: noteVerses, verseForAll: gutter ? only : nil)
        var offsets: [Int] = []
        var offset = 0
        for (index, piece) in pieces.enumerated() {
            offsets.append(offset)
            offset += piece.string.utf16.count + (notes[index] == nil ? 0 : 1)
        }
        return Measured(view: view, pieces: pieces, origin: textOrigin, textWidth: textWidth, verses: verses,
                        noteVerses: noteVerses, offsets: offsets)
    }

    /// Finds the verse under `point` (in the block's coordinates) for a block that is `width` wide.
    /// Poetry and verse-by-verse lines hold one verse; prose is measured with TextKit, the same way
    /// the scroll targets above are.
    static func hit(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat, point: CGPoint,
                    noteVerses: [Int] = []) -> ReaderVerseHit? {
        guard let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses),
              let only = measured.verses.first else { return nil }
        let view = measured.view
        let textOrigin = measured.origin, textWidth = measured.textWidth
        let local = CGPoint(x: point.x - textOrigin.x, y: point.y - textOrigin.y)
        if measured.verses.count == 1 {
            let height = view.height(forWidth: textWidth)
            return ReaderVerseHit(verse: only, rect: CGRect(x: 0, y: 0, width: width, height: max(1, height)))
        }
        guard let character = view.characterIndex(at: local, width: textWidth) else { return nil }
        // Walk the pieces to find the verse owning that character.
        var hitVerse = only
        var ranges: [Int: NSRange] = [:]
        for (index, piece) in measured.pieces.enumerated() {
            let offset = measured.offsets[index]
            let length = piece.string.utf16.count
            if let verse = piece.verse {
                if case .text = piece.kind {
                    if let existing = ranges[verse] {
                        ranges[verse] = NSRange(location: existing.location, length: offset + length - existing.location)
                    } else {
                        ranges[verse] = NSRange(location: offset, length: length)
                    }
                }
                if character >= offset && character < offset + length { hitVerse = verse }
            }
        }
        guard let range = ranges[hitVerse] else { return nil }
        var rect = view.boundingRect(characters: range, width: textWidth)
        rect.origin.x += textOrigin.x
        rect.origin.y += textOrigin.y
        return ReaderVerseHit(verse: hitVerse, rect: rect)
    }

    /// The verse a tap on the text landed on, or nil when the tap is in empty space: between paragraphs,
    /// below the text, or in a row with no Bible text (a heading). `point` is in the block's coordinates.
    static func tappedVerse(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat, point: CGPoint,
                            noteVerses: [Int] = []) -> Int? {
        guard let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses) else { return nil }
        let height = measured.view.height(forWidth: measured.textWidth)
        guard point.x >= 0, point.x <= width, point.y >= 0, point.y <= height + measured.origin.y else { return nil }
        return hit(row: row, style: style, dropCap: dropCap, width: width, point: point, noteVerses: noteVerses)?.verse
    }

    /// `hit` for a press reported in the text's own coordinates (UIKit). Also returns the same point in
    /// the row's coordinates, to place the verse on screen.
    static func hit(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat, textPoint: CGPoint,
                    noteVerses: [Int] = []) -> (hit: ReaderVerseHit, rowPoint: CGPoint)? {
        guard let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses) else { return nil }
        let rowPoint = CGPoint(x: textPoint.x + measured.origin.x, y: textPoint.y + measured.origin.y)
        guard let found = hit(row: row, style: style, dropCap: dropCap, width: width, point: rowPoint, noteVerses: noteVerses) else { return nil }
        return (found, rowPoint)
    }

    /// The lines of `verses` inside this row, in the text view's coordinates (what a held verse lifts).
    static func lineRects(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat, verses: [Int],
                          noteVerses: [Int] = []) -> [CGRect] {
        guard !verses.isEmpty,
              let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses) else { return [] }
        // A row of one verse lifts all of its text.
        if measured.verses.count == 1 {
            let total = (measured.offsets.last ?? 0) + (measured.pieces.last?.string.utf16.count ?? 0) + 1
            return measured.view.lineRects(characters: NSRange(location: 0, length: total), width: measured.textWidth)
        }
        var rects: [CGRect] = []
        for (index, piece) in measured.pieces.enumerated() {
            guard let verse = piece.verse, verses.contains(verse), case .text = piece.kind else { continue }
            let range = NSRange(location: measured.offsets[index], length: piece.string.utf16.count)
            rects += measured.view.lineRects(characters: range, width: measured.textWidth)
        }
        return rects
    }

    #if DEBUG
    /// DEBUG, for UI tests ("-exposeVerseTargets"): a point inside the first words of each verse in this row,
    /// in the block's coordinates. The UI test taps these points on screen with a real touch.
    static func debugTapPoints(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat,
                               noteVerses: [Int] = []) -> [(verse: Int, point: CGPoint)] {
        guard let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses) else { return [] }
        var first: [Int: NSRange] = [:]
        var order: [Int] = []
        for (index, piece) in measured.pieces.enumerated() {
            guard let verse = piece.verse, case .text = piece.kind, first[verse] == nil else { continue }
            let length = piece.string.utf16.count
            guard length > 0 else { continue }
            first[verse] = NSRange(location: measured.offsets[index], length: min(5, length))
            order.append(verse)
        }
        return order.compactMap { verse in
            guard let range = first[verse] else { return nil }
            // The first line only: if the first words wrap, a box around both lines centres on the line
            // break, and a tap there can land on the verse before.
            guard let rect = measured.view.lineRects(characters: range, width: measured.textWidth).first,
                  rect != .zero else { return nil }
            return (verse, CGPoint(x: rect.midX + measured.origin.x, y: rect.midY + measured.origin.y))
        }
    }

    /// The real attachment's centre, so automation taps the icon through a non-interactive marker.
    static func debugNoteMarkPoints(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat,
                                   noteVerses: [Int]) -> [(verse: Int, point: CGPoint)] {
        guard !noteVerses.isEmpty,
              let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses) else { return [] }
        return measured.view.noteMarkRects(width: measured.textWidth).map {
            ($0.verse, CGPoint(x: $0.rect.midX + measured.origin.x, y: $0.rect.midY + measured.origin.y))
        }
    }
    #endif

    /// The verse whose note icon `point` (in the block's coordinates) lands on, with a finger-sized
    /// target around the 15 pt icon.
    static func noteMark(row: PassageRow, style: PassageStyle, dropCap: Bool, width: CGFloat, point: CGPoint,
                         noteVerses: [Int]) -> Int? {
        guard !noteVerses.isEmpty,
              let measured = measure(row: row, style: style, dropCap: dropCap, width: width, noteVerses: noteVerses) else { return nil }
        let local = CGPoint(x: point.x - measured.origin.x, y: point.y - measured.origin.y)
        return measured.view.noteMarkRects(width: measured.textWidth)
            .first { $0.rect.insetBy(dx: -12, dy: -12).contains(local) }?.verse
    }
}

#Preview("Go to") {
    GoToView(currentBook: BibleCatalog.books[0], currentChapter: 1, theme: .clay) { _ in }
        .modelContainer(PreviewData.container)
}
