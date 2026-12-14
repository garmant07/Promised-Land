import SwiftUI
import SwiftData

// MARK: - Library

struct LibraryView: View {
    @ProgressQuery private var progress: GameProgress
    /// Opens straight into this chapter (with its book underneath), if given.
    var startAt: ChapterRef? = nil
    /// Shown as a close button when reading is presented from the home page.
    var onClose: (() -> Void)? = nil
    var onFocusPlace: (String) -> Void = { _ in }
    /// Shows "Continue reading" at the top (in the Read sheet).
    var showsSuggestion = false
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
          ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Text("Read")
                            .font(.serifTitle(.largeTitle))
                            .foregroundStyle(Color.bodyText)
                        Spacer()
                        StreakPill(days: progress.streak)
                        if let onClose {
                            Button(action: onClose) {
                                Image(systemName: "xmark")
                                    .font(.headline)
                                    .foregroundStyle(Color.primaryBrown)
                                    .frame(width: 44, height: 44)
                                    .background(Color.card, in: Circle())
                            }
                            .accessibilityLabel("Close reading")
                        }
                    }
                    .padding(.top, 8)
                    .id("top")
                    if showsSuggestion, let suggestion = ReadingSuggestion.make(from: progress) {
                        NavigationLink(value: suggestion.ref) { ReadingSuggestionCard(suggestion: suggestion) }
                            .buttonStyle(.plain)
                            .padding(.bottom, 4)
                    }
                    NavigationLink(value: CatalogLink()) {
                        HStack(spacing: 10) {
                            Image(systemName: "building.columns.fill")
                                .foregroundStyle(Color.terracotta)
                                .frame(width: 36, height: 36)
                                .background(Color.sand, in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text("What can I build?").font(.headline).foregroundStyle(Color.bodyText)
                                Text("Every book's building, artifacts and characters")
                                    .font(.footnote).foregroundStyle(Color.secondaryText)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Color.secondaryText)
                        }
                        .padding(12)
                        .background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Text("All 66 books, in any order. Each one builds a landmark in your world.")
                        .font(.subheadline)
                        .foregroundStyle(Color.secondaryText)
                        .padding(.bottom, 4)
                    ForEach(WorldData.regions) { region in
                        Text(region.name)
                            .font(.serifTitle(.title3))
                            .foregroundStyle(Color.bodyText)
                            .padding(.top, 12)
                        ForEach(WorldData.landmarks.filter { $0.regionID == region.id }) { landmark in
                            if let book = landmark.book {
                                NavigationLink(value: book) {
                                    BookRow(book: book, landmark: landmark, progress: progress)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .themedScreen()
            .debugAutoScroll(proxy, to: WorldData.landmarks.last(where: { $0.book != nil })?.id)
          }
            .debugOpenTiming("Read")
            .debugOpenBook($path)
            .navigationTitle("Read")
            .hiddenNavigationBar()
            .readingDestinations(onCatalogRead: { book in path.append(book) },
                                  onCatalogFocus: onFocusPlace)
        }
        .environment(\.focusReadPlace, FocusReadPlaceAction(action: onFocusPlace))
        .environment(\.closeReading, onClose.map(CloseReadingAction.init))
        // Opened straight into a chapter from the island: the reader's back goes to the island.
        .environment(\.readerExit, startAt == nil ? nil : onClose.map(CloseReadingAction.init))
        .onAppear {
            guard path.isEmpty, let startAt, let book = BibleCatalog.book(id: startAt.bookID) else { return }
            path.append(book)
            path.append(startAt)
        }
    }
}

extension View {
    /// Navigation destinations shared by every stack. Each screen gets a close button
    /// that leaves reading entirely, wherever you are.
    func readingDestinations(onCatalogRead: @escaping (Book) -> Void = { _ in },
                             onCatalogFocus: @escaping (String) -> Void = { _ in }) -> some View {
        self
            // Every stack that can hold the reader takes its colour scheme from the one shared value.
            .modifier(ReaderAppearanceScheme())
            .navigationDestination(for: Book.self) { BookView(book: $0).closeReadingButton() }
            .navigationDestination(for: CatalogLink.self) { _ in BuildCatalogView(onRead: onCatalogRead, onFocusPlace: onCatalogFocus) }
            .navigationDestination(for: Landmark.self) { PlaceDetailView(landmark: $0).closeReadingButton() }
            .navigationDestination(for: ChapterRef.self) { ref in
                if let book = BibleCatalog.book(id: ref.bookID) {
                    ChapterReaderView(book: book, chapter: ref.chapter).closeReadingButton()
                }
            }
            .navigationDestination(for: ReaderRoute.self) { route in
                if let book = BibleCatalog.book(id: route.reference.bookID) {
                    ChapterReaderView(book: book, chapter: route.reference.chapter, initialVerse: route.verse, initialNote: route.note)
                        .closeReadingButton()
                }
            }
    }

    /// Reading opened inside another sheet still gets the full-screen Library stack.
    func fullScreenReading(item: Binding<ChapterRef?>) -> some View {
        modifier(FullScreenReading(item: item))
    }

    /// Adds a ✕ that closes reading straight back to the home page (when reading was opened from there).
    func closeReadingButton() -> some View { modifier(CloseReadingButton()) }
}

private struct FullScreenReading: ViewModifier {
    @Binding var item: ChapterRef?
    @Environment(\.closeReading) private var closeReading
    @Environment(\.focusReadPlace) private var focusReadPlace

    func body(content: Content) -> some View {
        content.fullScreenCover(item: $item) { ref in
            LibraryHubView(onClose: {
                item = nil
                closeReading?()
            }, onFocusPlace: { bookID in
                item = nil
                focusReadPlace?(bookID)
                closeReading?()
            }, startAt: ref)
        }
    }
}

/// Closes the whole reading area. Always compares equal, so passing it down
/// the environment doesn't cause extra redraws.
struct FocusReadPlaceAction: Equatable {
    let action: (String) -> Void
    func callAsFunction(_ bookID: String) { action(bookID) }
    static func == (lhs: Self, rhs: Self) -> Bool { true }
}

struct CloseReadingAction: Equatable {
    let action: () -> Void
    func callAsFunction() { action() }
    static func == (lhs: Self, rhs: Self) -> Bool { true }
}

extension EnvironmentValues {
    /// Closes the whole reading area, from any screen inside it.
    @Entry var closeReading: CloseReadingAction? = nil
    @Entry var focusReadPlace: FocusReadPlaceAction? = nil
}

private struct CloseReadingButton: ViewModifier {
    @Environment(\.closeReading) private var closeReading

    func body(content: Content) -> some View {
        content.toolbar {
            if let closeReading {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { closeReading() } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.primaryBrown)
                    }
                    .accessibilityLabel("Close reading")
                }
            }
        }
    }
}

/// Opens "What can I build?".
struct CatalogLink: Hashable {}

struct ChapterRef: Hashable, Identifiable {
    var id: String { "\(bookID)#\(chapter)" }
    let bookID: String
    let chapter: Int
}

struct BookRow: View {
    let book: Book
    let landmark: Landmark
    let progress: GameProgress
    @Environment(\.bibleService) private var bible

    var body: some View {
        let read = progress.chaptersRead(book.id)
        HStack(spacing: 14) {
            LandmarkArtView(landmark: landmark, stage: progress.stage(of: book.id),
                            level: progress.level(of: book.id), size: 52, read: read)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(book.name)
                        .font(.headline)
                        .foregroundStyle(Color.bodyText)
                    if !bible.isLive && book.hasSampleText {
                        Text("Sample text")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.primaryBrown)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.sand, in: Capsule())
                    }
                }
                Text(landmark.name)
                    .font(.subheadline)
                    .foregroundStyle(Color.secondaryText)
                ProgressView(value: Double(read), total: Double(book.chapterCount))
                    .tint(Color.olive)
            }
            Text("\(read)/\(book.chapterCount)")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(Color.secondaryText)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.secondaryText.opacity(0.6))
        }
        .padding(12)
        .frame(minHeight: 64)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

// MARK: - Book

struct BookView: View {
    let book: Book

    var body: some View {
        BookOpeningPage(book: book)
    }
}

// MARK: - Reader

struct ChapterReaderView: View {
    @State private var route: ReaderRoute
    @State private var showsField = false

    init(book: Book, chapter: Int, initialVerse: Int? = nil, initialNote: String? = nil) {
        _route = State(initialValue: ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: chapter), verse: initialVerse, note: initialNote))
    }

    var body: some View {
        if let book = BibleCatalog.book(id: route.reference.bookID) {
            // One reader: another chapter or book swaps the content in place (a fresh reading
            // session, scrolled to the top), never a new screen on top. Back leaves in one tap.
            Group {
                if showsField {
                    BookOpeningPage(book: book, onRead: { newRoute in
                        route = newRoute
                        showsField = false
                    })
                } else {
                    ChapterReaderContent(book: book, chapter: route.reference.chapter, initialVerse: route.verse, referenceNote: route.note,
                                         onField: { showsField = true }) { newRoute in route = newRoute }
                        .id(route)
                }
            }
        }
    }

    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }
}

private struct ChapterReaderContent: View {
    let book: Book
    let chapter: Int
    let initialVerse: Int?
    let referenceNote: String?
    let navigate: (ReaderRoute) -> Void
    let onField: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.closeReading) private var closeReading
    @Environment(\.focusReadPlace) private var focusReadPlace
    @Query private var reads: [ChapterRead]
    @Query private var bookReads: [ChapterRead]
    @State private var deepDive: (dive: DeepDive, text: String)?
    @AppStorage(StorageKeys.readingStrictMode) private var strictMode = false
    @Environment(\.bibleService) private var bible
    private var translation = TranslationChoice()
    @State private var loader = ChapterLoader()
    #if DEBUG
    @AppStorage("debug.apiOverlay") private var showsAPIUsage = true
    #endif

    /// The reading gate (scroll the chapter's end into view, and spend the chapter's reading time). Owned by
    /// `ReadingSessions`, not this view, so nothing here can recreate or reset it. Time counts only
    /// while the text is on screen: loaded, this page in front, nothing over it, and the app open.
    private let session: ReadingSession
    @State private var onScreen = false
    @State private var asking = false
    @State private var ownBible: ChapterRef?
    @State private var counted = false
    @State private var chapterReadCoverVisible = false
    @AppStorage(FirstJourneyStore.stepKey) private var firstJourneyStepRaw = FirstJourneyStep.notStarted.rawValue
    @State private var readerGuideVisible = false
    @AppStorage(ReaderFirstTips.seenKey) private var firstTipsSeen = false

    private var isFirstJourneyPsalm1: Bool {
        firstJourneyStepRaw == FirstJourneyStep.reading.rawValue && book.id == "psalms" && chapter == 1
    }

    @Environment(\.windowSize) private var windowSize
    private var windowMetrics: ReaderMetrics { ReaderMetrics(windowSize: windowSize) }
    @State private var readerCovered = false
    @State private var finishSession = ChapterFinishSession()
    @State private var readResult: ChapterReadResult?
    @State private var reviewRoute: ReaderRoute?
    @State private var reviewLoader = ChapterLoader()
    @State private var reviewJump: ReaderVerseJump?
    @State private var reviewingQuestion = false
    @State private var pendingNext = false
    @State private var pendingRoute: ReaderRoute?
    @State private var pendingField = false
    @State private var finishInOwnBible = false

    init(book: Book, chapter: Int, initialVerse: Int?, referenceNote: String? = nil, onField: @escaping () -> Void, navigate: @escaping (ReaderRoute) -> Void) {
        self.book = book
        self.chapter = chapter
        self.initialVerse = initialVerse
        self.referenceNote = referenceNote
        self.navigate = navigate
        self.onField = onField
        self.session = ReadingSessions.shared.session(bookID: book.id, chapter: chapter)
        let id = book.id
        _reads = Query(filter: #Predicate<ChapterRead> { $0.bookID == id && $0.chapterNumber == chapter },
                       sort: \ChapterRead.date, order: .reverse)
        _bookReads = Query(filter: #Predicate<ChapterRead> { $0.bookID == id })
    }

    @AppStorage(ReaderSettings.theme) private var readerThemeRaw = ReaderTheme.cream.rawValue
    private var readerTheme: ReaderTheme { ReaderTheme(rawValue: readerThemeRaw) ?? .cream }
    private var usesReaderPage: Bool { if case .ownBible = loader.state { false } else { true } }

    private var isRead: Bool { !reads.isEmpty }
    /// A read from before the reading gate, still waiting for its quick check.
    private var needsCheck: Bool { reads.first.map { !$0.checked } ?? false }
    private var strictness: ReadingStrictness { strictMode ? .strict : .standard }

    private var displayedBook: Book { reviewRoute.flatMap { BibleCatalog.book(id: $0.reference.bookID) } ?? book }
    private var reviewingOtherChapter: Bool {
        reviewRoute.map { $0.reference != ChapterRef(bookID: book.id, chapter: chapter) } ?? false
    }

    var body: some View {
        let chapterCounts = DailyReadRule.counted(bookReads.filter(\.checked)).reduce(into: [Int: Int]()) {
            $0[$1.chapterNumber, default: 0] += 1
        }
        Group {
            switch reviewingOtherChapter ? reviewLoader.state : loader.state {
            case .loading:
                ReaderLoadingView(title: "Opening \(displayedBook.name) \(reviewRoute?.reference.chapter ?? chapter)…")
            case .loaded(let text):
                ContinuousReaderView(book: displayedBook, text: text, session: session,
                                     isRead: { number in displayedBook.id == book.id && bookReads.contains { $0.chapterNumber == number && $0.checked } },
                                     readCount: { number in displayedBook.id == book.id ? chapterCounts[number, default: 0] : 0 },
                                     isCovered: $readerCovered,
                                     isOfflineFallback: text.origin == .bundled && text.translation != translation.current?.abbreviation,
                                     retry: { Task { if reviewingOtherChapter { await loadReview() } else { await load() } } },
                                     stayOnFallback: { translation.select(.asv) },
                                     navigate: navigate,
                                     initialVerse: reviewRoute != nil ? reviewRoute?.verse : initialVerse,
                                     reviewJump: reviewJump,
                                     keysEnabled: !asking && ownBible == nil && deepDive == nil,
                                     onDeepDive: { verse in
                                         if let dive = DeepDiveData.entry(bookID: displayedBook.id, chapter: text.chapter, verse: verse.number) {
                                             deepDive = (dive, verse.text + " (" + text.translation + ")")
                                         }
                                     }, onReachedEnd: { if !reviewingOtherChapter { session.markReachedEnd() } }) { savePosition in
                    if reviewRoute != nil {
                        Button("Back to question", action: returnToQuestion)
                            .buttonStyle(FinishActionStyle(theme: readerTheme))
                    } else {
                        VStack(spacing: 10) {
                            Text("END OF \(book.name.uppercased()) \(chapter)")
                                .font(ReaderFonts.ui(13, weight: .semibold))
                                .tracking(1.6)
                                .foregroundStyle(readerTheme.secondary)
                            textNotice(text)
                            actions(compact: true, savePosition: savePosition)
                                .padding(.horizontal, windowMetrics.isWide ? 0 : -12)
                                .frame(maxWidth: windowMetrics.finishMaxWidth)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 24)
                        }
                    }
                }
                .id(reviewRoute?.reference ?? ChapterRef(bookID: book.id, chapter: chapter))
            case .failed(let error) where reviewingOtherChapter:
                ChapterUnavailableView(title: "\(displayedBook.name) \(reviewRoute?.reference.chapter ?? chapter)", error: error,
                                       retry: { Task { await loadReview() } }) {
                    Button("Back to question", action: returnToQuestion)
                        .buttonStyle(FinishActionStyle(theme: readerTheme))
                }
            case .ownBible where reviewingOtherChapter:
                VStack(spacing: 16) {
                    Text("Connect to the internet to load this chapter.")
                    Button("Back to question", action: returnToQuestion)
                        .buttonStyle(FinishActionStyle(theme: readerTheme))
                }
                .padding(24)
            case .failed(let error):
                ChapterUnavailableView(title: "\(book.name) \(chapter)", error: error, retry: { Task { await load() } }) {
                    actions(compact: false)
                }
            case .ownBible:
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("\(book.name) \(chapter)")
                            .font(.serifTitle(.largeTitle))
                            .foregroundStyle(Color.bodyText)
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Read it in your own Bible", systemImage: "book.closed")
                                .font(.headline)
                                .foregroundStyle(Color.primaryBrown)
                            Text("This chapter's text isn't available on this device. Connect to the internet to load it, or read it in your own Bible. Then choose “I read this in my own Bible” and answer a quick question or reflection to build your island.")
                                .foregroundStyle(Color.secondaryText)
                            #if DEBUG
                            if !bible.isLive {
                                Label("DEBUG: no API.Bible key is set. Choose ASV for the complete built-in Bible, or add a key for API translations (see README).",
                                      systemImage: "key")
                                    .font(.footnote)
                                    .foregroundStyle(Color.terracotta)
                            }
                            #endif
                        }
                        .cardStyle()
                        actions(compact: false)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
        }
        // The reader's page colour reaches every edge, safe areas included (the own-Bible page
        // keeps the app's cream look).
        .background((usesReaderPage ? readerTheme.page : Color.cream).ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 8) {
            if ReaderFirstTips.showsJourney(tipsSeen: firstTipsSeen, isJourneyPsalm: isFirstJourneyPsalm1, guideVisible: readerGuideVisible) {
                FirstJourneyBubble(
                    text: "Read to the end, then press and hold the button when you're done.",
                    buttonTitle: "Got it",
                    onButton: { readerGuideVisible = false }
                )
                .padding(.horizontal, 16)
            }
        }
        .onAppear { if isFirstJourneyPsalm1 { readerGuideVisible = true } }
        .accessibilityHidden(!firstTipsSeen)
        .overlay {
            if loader.text != nil && !firstTipsSeen {
                FirstTipsView(theme: readerTheme) { firstTipsSeen = true }
                    .ignoresSafeArea(.container, edges: .bottom)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if let referenceNote, firstTipsSeen {
                ReaderReferenceNote(note: referenceNote, theme: readerTheme)
            }
        }
        .toolbarBackground(usesReaderPage ? readerTheme.page : Color.cream, for: .navigationBar)
        .overlayPreferenceValue(HoldToFinishButtonBoundsKey.self) { anchor in
            GeometryReader { proxy in
                ChapterReadCover(
                    bookName: book.name,
                    chapter: chapter,
                    center: anchor.map { frame in
                        let rect = proxy[frame]
                        return CGPoint(x: rect.midX, y: rect.midY)
                    } ?? CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2),
                    startsWithFlood: true,
                    isVisible: $chapterReadCoverVisible
                )
            }
        }
        #if DEBUG
        .overlay(alignment: .top) { if showsAPIUsage && bible.isLive && firstTipsSeen && referenceNote == nil { APIUsageBadge().allowsHitTesting(false) } }
        #endif
        .task(id: translation.current) { await load() }
        .task(id: "\(reviewRoute?.reference.bookID ?? "")-\(reviewRoute?.reference.chapter ?? 0)-\(translation.current?.rawValue ?? "")") {
            if reviewingOtherChapter { await loadReview() }
        }
        .onAppear { context.recordBookStarted(book.id) }
        .onAppear { onScreen = true }
        .onDisappear { onScreen = false }
        .onChange(of: loader.text, initial: true) { _, text in
            if let text { session.setText(text, strictness: strictness) }
        }
        .onChange(of: strictness) { _, new in session.setStrictness(new) }
        .onChange(of: isReading, initial: true) { _, reading in
            session.setRunning(reading)
            #if DEBUG
            print("READER \(book.id) \(chapter): timer \(reading ? "running" : "paused") at \(Int(session.elapsed(at: .now)))s of \(Int(session.requiredSeconds))s (\(session.words ?? 0) words)")
            #endif
        }
        // The one ticker: about once a second while the time runs, then it stops.
        .task(id: isReading) {
            guard isReading else { return }
            while !Task.isCancelled && !session.timeUp {
                let wait = min(1, max(0.05, session.secondsToNextTick() + 0.02))
                try? await Task.sleep(for: .seconds(wait))
                session.tick()
            }
        }
        .overlay(alignment: .bottom) {
            if reviewingQuestion && !asking && ownBible == nil && readResult == nil {
                Button("Back to question", action: returnToQuestion)
                    .buttonStyle(FinishActionStyle(theme: readerTheme))
                    .padding(.horizontal, 28).padding(.bottom, 12)
            }
        }
        .readerFinishPresentation(isPresented: $asking, onDismiss: finishSheetDismissed) {
            finishSheet(ownBibleFlow: false)
        }
        .readerFinishPresentation(isPresented: Binding(get: { ownBible != nil }, set: { if !$0 { ownBible = nil } }), onDismiss: finishSheetDismissed) {
            finishSheet(ownBibleFlow: true)
        }
        .sheet(isPresented: Binding(get: { deepDive != nil }, set: { if !$0 { deepDive = nil } })) {
            if let deepDive { DeepDiveSheet(dive: deepDive.dive, verseText: deepDive.text) }
        }
    }

    private func loadReview() async {
        guard let route = reviewRoute else { return }
        await reviewLoader.load(bible, bookID: route.reference.bookID, chapter: route.reference.chapter, translation: translation.current)
    }

    private func load() async {
        await loader.load(bible, bookID: book.id, chapter: chapter, translation: translation.current)
    }

    /// At the bottom of every chapter: the translation's copyright, and a note when the text is
    /// an old copy or the built-in ASV fallback.
    private func textNotice(_ text: ChapterText) -> some View {
        VStack(spacing: 4) {
            switch text.origin {
            case .staleCache:
                Label("Saved copy (couldn't refresh it just now)", systemImage: "clock.arrow.circlepath")
            case .bundled where text.translation != translation.current?.abbreviation:
                Label("You're offline: showing the built-in ASV", systemImage: "wifi.slash")
            default:
                EmptyView()
            }
            Text(BibleTranslation(rawValue: text.translation)?.chapterNotice ?? text.copyright)
                .multilineTextAlignment(.center)
            if text.translation == "ESV" {
                Link("ESV · esv.org", destination: URL(string: "https://www.esv.org")!)
                    .foregroundStyle(readerTheme.accent)
            }
        }
        .font(.caption2)
        .foregroundStyle(readerTheme.secondary)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The chapter's text is actually being read: loaded and on screen, nothing covering it, and
    /// the app in the foreground.
    private var isReading: Bool {
        onScreen && scenePhase == .active && !reviewingOtherChapter && loader.text != nil && !asking && ownBible == nil && deepDive == nil && !readerCovered && firstTipsSeen && !counted
    }

    /// The end card stays inside the existing footer, leaving passage layout and focus rules alone.
    @ViewBuilder
    private func actions(compact: Bool, savePosition: @escaping () -> Void = {}) -> some View {
        let hasText = loader.text != nil
        let growth = ChapterGrowthStep.next(book: book, checkedChapters: Set(bookReads.filter(\.checked).map(\.chapterNumber)), chapter: chapter)
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                ChapterGrowthPicture(growth: growth, size: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Finish to grow your \(growth.placeName)").font(ReaderFonts.ui(13))
                    Text(growth.caption).font(ReaderFonts.ui(16, weight: .black))
                }
                Spacer(minLength: 0)
            }
            if !counted && hasText {
                SessionFinishButton(session: session, readBefore: isRead, theme: readerTheme) {
                    savePosition()
                    if finishSession.questions != nil { asking = true } else { startChapterReadMoment() }
                }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { endLinks }
                VStack(spacing: 0) { endLinks }
            }
            if isRead {
                let count = DailyReadRule.counted(reads.filter(\.checked)).count
                if count > 0 {
                    Text(count == 1 ? "You've read this chapter" : "You've read this chapter \(count) times")
                        .font(ReaderFonts.ui(14, weight: .semibold))
                }
                if needsCheck {
                    Button("Answer the question to count your earlier read") { asking = true }
                        .font(ReaderFonts.ui(14, weight: .semibold)).frame(minHeight: 44)
                }
                Button("Undo last read") { withAnimation { context.undoLastRead(book.id, chapter) } }
                    .font(ReaderFonts.ui(14)).frame(minHeight: 44)
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(hex: readerTheme.endInkHex))
        .padding(16)
        .background(Color(hex: readerTheme.endCardHex), in: RoundedRectangle(cornerRadius: 32))
    }

    @ViewBuilder
    private var endLinks: some View {
        if !counted && translation.current?.isBuiltIn != true {
            Button("I read this in my own Bible") { finishInOwnBible = true; ownBible = ChapterRef(bookID: book.id, chapter: chapter) }
                .font(ReaderFonts.ui(14, weight: .semibold)).frame(minHeight: 44)
        }
        if ChapterReadResult.nextChapter(chapter: chapter, total: book.chapterCount) != nil {
            Button {
                navigate(ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: chapter + 1)))
            } label: {
                HStack(spacing: 4) {
                    Text("Skip to \(book.name) \(chapter + 1)")
                    Image(systemName: "chevron.right")
                }
                .font(ReaderFonts.ui(14, weight: .semibold)).frame(minHeight: 44)
            }
        }
    }

    @ViewBuilder
    private func finishSheet(ownBibleFlow: Bool) -> some View {
        if let result = readResult, result.screen == .bookDone {
            BookDoneView(book: book, theme: readerTheme, onIsland: {
                focusReadPlace?(book.id)
                finishedReading()
            }) { nextBook in
                pendingRoute = ReaderRoute(reference: ChapterRef(bookID: nextBook.id, chapter: 1))
                pendingNext = true
                asking = false
                ownBible = nil
            }
        } else if let result = readResult, result.screen == .rereadEnd || result.screen == .rereadToday {
            RereadEndView(book: book, result: result, theme: readerTheme, onNext: {
                pendingNext = true
                asking = false
                ownBible = nil
            }, onField: {
                pendingField = true
                asking = false
                ownBible = nil
            })
        } else if let result = readResult {
            ChapterReadView(book: book, result: result, theme: readerTheme, onNext: {
                pendingNext = true
                asking = false
                ownBible = nil
            }, onIsland: finishedReading)
        } else {
            ReadingQuestionView(book: book, chapter: chapter, strictMode: strictMode,
                                session: finishSession, passage: loader.text,
                                onCounted: { detail in countRead(detail: detail, ownBibleFlow: ownBibleFlow || finishInOwnBible) },
                                onLookAgain: { route in
                                    asking = false
                                    ownBible = nil
                                    reviewingQuestion = true
                                    if let route {
                                        reviewRoute = route
                                        reviewJump = ReaderVerseJump(verse: route.verse)
                                    }
                                })
        }
    }

    private func returnToQuestion() {
        reviewRoute = nil
        reviewingQuestion = false
        asking = true
    }

    private func finishSheetDismissed() {
        if finishSession.questions != nil && !counted { reviewingQuestion = true }
        if pendingField {
            pendingField = false
            onField()
            return
        }
        guard pendingNext else { return }
        pendingNext = false
        let route = pendingRoute ?? ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: chapter + 1))
        pendingRoute = nil
        navigate(route)
    }

    private func startChapterReadMoment() {
        guard !chapterReadCoverVisible else { return }
        chapterReadCoverVisible = true
        UIAccessibility.post(
            notification: .announcement,
            argument: "\(book.name) \(chapter) read"
        )

        Task { @MainActor in
            try? await Task.sleep(
                for: .seconds(ChapterReadTimings.floodDuration + ChapterReadTimings.coverHoldDuration)
            )
            guard !Task.isCancelled else { return }
            chapterReadCoverVisible = false

            try? await Task.sleep(for: .seconds(ChapterReadTimings.coverFadeDuration))
            guard !Task.isCancelled else { return }
            asking = true
        }
    }

    /// Keep both existing persistence paths: an own-Bible read records a new checked read;
    /// the normal flow checks a pending old read before recording a new one.
    private func countRead(detail: String, ownBibleFlow: Bool) {
        guard !counted else { return }
        let checked = Set(bookReads.filter(\.checked).map(\.chapterNumber))
        let growth = ChapterGrowthStep.next(book: book, checkedChapters: checked, chapter: chapter)
        let firstRead = ChapterReadResult.earnsVolume(checkedChapters: checked, chapter: chapter)
        let previousCount = DailyReadRule.counted(reads.filter(\.checked)).count
        if !ownBibleFlow && needsCheck {
            context.markLatestChecked(book.id, chapter)
        } else {
            context.recordRead(book.id, chapter, checked: true)
        }
        if isFirstJourneyPsalm1 { FirstJourneyStore.advance() }
        counted = true
        reviewingQuestion = false
        session.reset()
        let allReads = (try? context.fetch(FetchDescriptor<ChapterRead>())) ?? []
        let checkedReads = allReads.filter(\.checked)
        let currentCount = DailyReadRule.counted(checkedReads.filter { $0.bookID == book.id && $0.chapterNumber == chapter }).count
        let progress = GameProgress(reads: allReads, quizzes: [], memorised: [])
        let target = max(2, progress.minimumReads(book.id) + 1)
        let crownChapters = book.chapterNumbers.filter { progress.readCount(book.id, chapter: $0) >= target }.count
        let dates = checkedReads.map(\.date)
        readResult = ChapterReadResult(growth: growth, chapter: chapter, firstRead: firstRead,
                                      detail: detail, streak: Streak.days(from: dates), previousCount: previousCount,
                                      currentCount: currentCount, crownChapters: crownChapters,
                                      completedBook: firstRead && checked.count + 1 == book.chapterCount)
    }

    /// The completion screen's explicit hand-off lets accumulated growth play on the island.
    private func finishedReading() {
        asking = false
        ownBible = nil
        closeReading?()
    }

}

/// Mark complete, driven by the chapter's reading session. Its own view, so the once-a-second
/// countdown redraws only this button, not the pages around it.
private struct SessionFinishButton: View {
    let session: ReadingSession
    let readBefore: Bool
    let theme: ReaderTheme
    let action: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            if ReadingGate.readingTimerEnabled {
                FinishButton(progress: session.progress, enabled: session.canFinish,
                             remaining: Double(session.secondsLeft), readBefore: readBefore,
                             readerTheme: theme, action: action)
                    // The ring moves once a second; easing each step keeps it smooth.
                    .animation(.linear(duration: 1), value: session.progress)
            } else {
                HoldToFinishButton(canFinish: session.canFinish, readerTheme: theme, action: action)
            }
            if ReadingGate.readingTimerEnabled {
                #if DEBUG
                // Developers: check the required time against the chapter's length.
                Text("DEBUG: \(session.words ?? 0) words → \(Int(session.requiredSeconds))s required (\(session.strictness.title))")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(theme.secondary)
                #endif
            }
        }
    }
}

/// Lets two different button styles be chosen at runtime.
struct AnyButtonStyle: ButtonStyle {
    private let make: (Configuration) -> AnyView
    init<S: ButtonStyle>(_ style: S) { make = { AnyView(style.makeBody(configuration: $0)) } }
    func makeBody(configuration: Configuration) -> some View { make(configuration) }
}

#Preview("Library") {
    LibraryView()
        .modelContainer(PreviewData.container)
}

#Preview("Reader") {
    NavigationStack {
        ChapterReaderView(book: BibleCatalog.book(id: "ruth")!, chapter: 1)
    }
    .modelContainer(PreviewData.container)
}

#Preview("Book") {
    NavigationStack {
        BookView(book: BibleCatalog.book(id: "genesis")!)
            .readingDestinations()
    }
    .modelContainer(PreviewData.container)
}
