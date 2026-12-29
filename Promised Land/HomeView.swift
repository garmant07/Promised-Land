import SwiftUI
import SwiftData

/// Everything that opens over the island. Only one is ever open at a time.
enum ActiveSheet: Identifiable, Equatable {
    case read
    case journeys
    case friends
    case profile
    case library
    case insight(InsightSubject)
    /// Reading one chapter (from a character's story link or a building's inside).
    case chapter(ChapterRef)
    /// A character has just come to the island.
    case character(String)
    /// A character's journey map.
    case journey(String)
    /// Your basket of produce.
    case basket

    var id: String {
        switch self {
        case .read: "read"
        case .journeys: "journeys"
        case .friends: "friends"
        case .profile: "profile"
        case .library: "library"
        case .insight(let subject): "insight-\(subject.id)"
        case .chapter(let ref): "chapter-\(ref.id)"
        case .character(let id): "character-\(id)"
        case .journey(let id): "journey-\(id)"
        case .basket: "basket"
        }
    }

    /// Reading opens full screen, with no island strip above it.
    var isReading: Bool {
        switch self {
        case .read, .chapter: true
        default: false
        }
    }

    /// Reading, journals and celebrations open full height; other sheets start at half.
    var detents: Set<PresentationDetent> {
        switch self {
        case .library, .chapter, .character, .journey: [.large]
        default: [.medium, .large]
        }
    }
}

/// The main screen: your island, always full screen, with a small status in the corner and a
/// floating bar for Read, Journeys, Friends and Profile. Features unlock as buildings on the island.
struct HomeView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.isWideWindow) private var isWideWindow
    @CurrentAvatar private var avatar: Avatar
    @ProgressQuery private var progress: GameProgress
    @Query private var chapterReads: [ChapterRead]
    @Query private var quizAttempts: [QuizPass]
    @Query private var versesMemorised: [VerseMemorised]
    @Query private var journal: [JournalEntry]
    @Query private var booksStarted: [BookStarted]
    @Query private var placedItems: [PlacedItem]
    @Query private var produceCollected: [ProduceCollection]
    @Query private var placedExtras: [PlacedExtra]
    #if DEBUG
    @AppStorage("debug.fpsOverlay") private var showsFPS = false
    #else
    private let showsFPS = false
    #endif
    @Environment(\.modelContext) private var context
    @Environment(\.presentationGate) private var gate
    @Environment(\.appLinks) private var appLinks

    @State private var activeSheet: ActiveSheet?
    @AppStorage(FirstJourneyStore.stepKey) private var firstJourneyStepRaw = FirstJourneyStep.notStarted.rawValue
    @State private var firstJourneyLibraryBounds: CGRect = .zero
    /// A Place requested by a catalogue card, held until the outer presentation is gone.
    @State private var placeFocus = PlaceFocusState()
    @State private var selectedItem: Int?
    /// The cloud cover over the island while it loads, and whether the island says it's ready.
    @State private var cloudsUp = true
    @State private var waitingGrowth: [Int: CGFloat] = [:]
    @State private var islandLoaded = false
    @State private var islandMounted = false
    #if DEBUG
    static let launchTime = CACurrentMediaTime()
    #endif
    /// How far the open sheet is pulled up (half or full height).
    @State private var sheetDetent: PresentationDetent = .medium
    #if DEBUG
    @State private var debugReflection: ChapterRef?
    @State private var debugGallery = false
    @State private var debugCreator = false
    @State private var debugDelayed = false
    @State private var debugGrowth = DebugGrowthPlayback()
    @State private var playingDebugGrowth = false
    @AppStorage(SceneSystem.previewBookKey) private var debugPreviewBook = ""
    #endif

    /// Items on the island when it was last seen (-1: never), so new things can build in.
    @AppStorage(StorageKeys.gardenSeenChapters) private var gardenSeen = -1
    /// Each building's chapters when last seen ("book:count,…"), so growth can be shown.
    @AppStorage(StorageKeys.islandProgressSeen) private var progressSeen = ""
    @AppStorage(StorageKeys.starterTileSeen) private var starterTileSeen = false
    @State private var reveal: [RevealStep] = []
    @State private var revealInitial: [Int: CGFloat] = [:]
    @State private var revealID = 0
    /// The beat of the "see it built" moment playing now (for its caption).
    @State private var revealing: RevealStep?
    @State private var revealLandingHaptic: Task<Void, Never>?
    /// A short note under the status pill (e.g. produce collected).
    @State private var toast: String?
    /// The Library's stage when the island was last seen (-1: never), so its growth can be shown.
    @AppStorage("library.stageSeen") private var libraryStageSeen = -1
    /// True from when a "see it built" moment is planned until it has finished.
    @State private var revealActive = false
    @State private var firstJourneyBannerVisible = false
    @State private var firstJourneyClosingVisible = false
    /// The status bar's height (the island is drawn under it).
    @State private var safeTop: CGFloat = 0

    // Collect All
    @State private var collectFlight: CollectFlight?
    @State private var collectBounce = 0
    @State private var collectSummary: String?
    @State private var collectTarget: CGRect = .zero
    @State private var pendingSummary: String?
    /// The count the button keeps showing while a Collect All lands.
    @State private var collectHolding: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Edit mode
    @State private var editingIsland = false
    @State private var draft: [String: IslandPlacement] = [:]
    @State private var editSelected: String?
    @State private var dragBase: IslandPlacement?
    @State private var dragStartDraft: [String: IslandPlacement]?
    @State private var draftExtras: [PlacedExtraInfo] = []
    @State private var extraDragBase: PlacedExtraInfo?
    /// Earlier states while editing, for Undo.
    @State private var undoStack: [(placements: [String: IslandPlacement], extras: [PlacedExtraInfo])] = []

    // Stepping inside a building
    @State private var visitIndex: Int?
    @State private var interior: InteriorRef?

    /// Unlocks already announced (so each banner shows once).
    @AppStorage("unlocks.seen") private var unlocksSeen = ""
    /// False until the first check, when what you already had is noted silently.
    @AppStorage("unlocks.ready") private var unlocksReady = false
    /// Banners waiting to be shown, oldest first.
    @State private var notices: [UnlockNotice] = []
    @State private var crownHaptics = Haptics.Receipt()
    @Environment(\.scenePhase) private var scenePhase
    @State private var noticeAppearDuration = 0.4
    @State private var pendingCharacterHaptic: String?

    /// Characters already welcomed (so each celebration shows once).
    @AppStorage("characters.celebrated") private var celebratedCharacters = ""
    /// False until the first check, when characters you already had are noted silently.
    @AppStorage("characters.ready") private var charactersReady = false
    /// Same for the character journeys (they replaced the first character unlocks).
    @AppStorage("characters.journeysReady") private var journeysReady = false
    /// Same for crowns (announced since the master build).
    @AppStorage("unlocks.crownsReady") private var crownsReady = false

    /// True while the island itself is on screen, so the status bar follows its sky rather than the theme.
    private var showingIslandSky: Bool { activeSheet == nil && interior == nil && !islandCovered }

    /// A full-screen view covers the island, so its animation can hold still.
    private var islandCovered: Bool {
        #if DEBUG
        if debugGallery { return true }
        #endif
        if interior != nil || IslandCovers.shared.covered > 0 { return true }
        // Reading is full screen; a sheet at full height covers the island too.
        guard let activeSheet else { return false }
        if activeSheet.isReading { return true }
        return !activeSheet.detents.contains(.medium) || sheetDetent == .large
    }

    /// The open sheet's height, kept to one of its own detents.
    private func detentBinding(_ sheet: ActiveSheet) -> Binding<PresentationDetent> {
        Binding(get: { sheet.detents.contains(sheetDetent) ? sheetDetent : .large },
                set: { sheetDetent = $0 })
    }

    /// `activeSheet` seen as a sheet (everything but reading) or as the full-screen reading cover.
    /// Only one of the two ever holds a value.
    private func activeSheetBinding(reading: Bool) -> Binding<ActiveSheet?> {
        Binding(get: { activeSheet.flatMap { usesFullScreen($0) == reading ? $0 : nil } },
                set: { newValue in
                    if let newValue { activeSheet = newValue }
                    else if let activeSheet, usesFullScreen(activeSheet) == reading { self.activeSheet = nil }
                })
    }

    private func usesFullScreen(_ sheet: ActiveSheet) -> Bool {
        if case .character = sheet, isWideWindow { return true }
        return sheet.isReading
    }

    /// Characters whose journeys are complete.
    private var unlockedCharacters: [CharacterJourney] { progress.unlockedJourneys }

    private var firstJourneyStep: FirstJourneyStep {
        FirstJourneyStep(rawValue: firstJourneyStepRaw) ?? .notStarted
    }

    private var firstJourneyLibraryLocked: Bool {
        firstJourneyStep == .library
    }

    /// Every piece of reading, in order, laid out on the island. A book's quiz grows one
    /// fruit tree (its first pass), however many times it's taken.
    private var island: Island {
        let firstPasses = Dictionary(grouping: quizAttempts.filter(\.passed), by: \.bookID)
            .compactMap { $0.value.min { $0.date < $1.date } }
        return Island.build(chapters: chapterReads.map { ($0.bookID, $0.chapterNumber, $0.date) },
                            started: booksStarted.map { ($0.bookID, $0.date) },
                            quizzes: firstPasses.map { ($0.bookID, $0.date) },
                            verses: versesMemorised.map { ($0.bookID, $0.date) },
                            // The Library is the reading hub, so it's always there.
                            features: progress.hasCompletedBible ? [.library, .throne] : [.library],
                            placements: editingIsland ? draft : savedPlacements,
                            unchecked: chapterReads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) },
                            extras: editingIsland ? draftExtras : savedExtras,
                            journalNotes: journal.count,
                            // While editing, the Library keeps the size it has (dropping a Place on it
                            // is a conflict, not a reason for it to shrink).
                            libraryAvoid: editingIsland ? savedPlacements : nil)
    }

    /// Extras you've placed (saved in edit mode).
    private var savedExtras: [PlacedExtraInfo] {
        placedExtras.compactMap { e in
            ExtraKind(rawValue: e.kind).map { PlacedExtraInfo(id: e.uid, kind: $0, x: CGFloat(e.x), y: CGFloat(e.y), rotation: e.rotation) }
        }.sorted { $0.id < $1.id }
    }

    /// Extras earned by reading streaks, less those already placed.
    private var extrasLeft: [ExtraKind: Int] {
        let dates = chapterReads.map(\.date)
        let earned = RewardData.extrasEarned(longestStreak: Streak.longest(from: dates),
                                             readingDays: ProduceRules.readingDays(dates).count)
        var left = earned
        for e in draftExtras { left[e.kind, default: 0] -= 1 }
        return left
    }

    /// Where you've put things (saved in edit mode).
    private var savedPlacements: [String: IslandPlacement] {
        Dictionary(placedItems.map { ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation, moved: $0.moved)) },
                   uniquingKeysWith: { a, _ in a })
    }

    var body: some View {
        let island = PerfProbe.measure("home") { island }
        let baskets = baskets(island)
        let waiting = baskets.values.reduce(0, +)
        let revealStepHandler: (RevealStep?) -> Void = { step in
            revealLandingHaptic?.cancel()
            if let step {
                revealLandingHaptic = Task { @MainActor in
                    if !reduceMotion {
                        // The Library and other legacy reveals land after the original rise or spread.
                        try? await Task.sleep(for: .seconds(step.playLength ?? (step.kind == .grow ? 0.85 : 1.05)))
                    }
                    guard !Task.isCancelled else { return }
                    Haptics.play(.place)
                }
            }
            withAnimation(.easeInOut(duration: 0.35)) { revealing = step }
            if step == nil {
                revealActive = false
                #if DEBUG
                if playingDebugGrowth {
                    playingDebugGrowth = false
                    reveal = []
                    revealInitial = [:]
                    return
                }
                #endif
                // Finished or skipped: whatever waited behind the reveal can show now.
                gate.revealEnded()
                showArrivals()
                if firstJourneyStep == .reveal {
                    firstJourneyBannerVisible = true
                }
            }
        }
        let focusConsumed: () -> Void = { placeFocus.consume() }
        let handleTap: (Int?) -> Void = { index in
            if firstJourneyLibraryLocked {
                guard isFirstJourneyLibraryTap(index, in: island) else { return }
                FirstJourneyStore.advance()
                activeSheet = .chapter(ChapterRef(bookID: "psalms", chapter: 1))
                return
            }
            open(index, in: island)
        }
        ZStack {
            Earthy.sea.ignoresSafeArea()
            // Added a moment after the clouds are up, so its first (heaviest) frame happens under them.
            if islandMounted {
            PlatformScene(avatar: avatar, island: island, reveal: reveal, revealInitial: revealInitial,
                          waitingGrowth: waitingGrowth, onRevealStarted: { waitingGrowth = [:] }, revealID: revealID,
                          onRevealStep: revealStepHandler,
                          // The island fills the whole screen, under the status bar too; the insets
                          // only keep it clear of the status pill and the bar when fitting it.
                          insets: EdgeInsets(top: 70 + safeTop, leading: 8, bottom: 118, trailing: 8),
                          selected: $selectedItem,
                          persistsCamera: true, editing: editingIsland ? editing : nil,
                          onLongPress: { index in startEditing(island.items[index].plotKey) },
                          characters: IslandCharacter.make(unlockedCharacters, island: island),
                          onViewJourney: { activeSheet = .journey($0) },
                          visit: visitIndex,
                          onArrived: { index in
                              guard island.items.indices.contains(index) else { return }
                              let item = island.items[index]
                              switch item.kind {
                              case .piece, .flourish: if let id = item.source.bookID { interior = InteriorRef(id: id) }
                              case .library: interior = InteriorRef(id: InteriorRef.library)
                              case .throne: interior = InteriorRef(id: InteriorRef.throne)
                              default: break
                              }
                          },
                          life: IslandLife.make(island: island, baskets: baskets),
                          onBasket: { collect($0, island: island) },
                          onCrowd: { activeSheet = .basket },
                          collectFlight: collectFlight,
                          collectTarget: collectTarget,
                          onCollectLanded: collectLanded,
                          showsFPS: showsFPS,
                          paused: islandCovered,
                          throttled: activeSheet != nil,
                          onLoaded: {
                              islandLoaded = true
                              #if DEBUG
                              print(String(format: "ISLAND loaded %.2f s after launch", CACurrentMediaTime() - Self.launchTime))
                              #endif
                          },
                          holdsBackgroundWork: cloudsUp,
                          onTap: handleTap,
                          gesturesLocked: firstJourneyLibraryLocked,
                          onLibraryBounds: { bounds in
                              guard bounds.origin.x.isFinite, bounds.origin.y.isFinite,
                                    bounds.width.isFinite, bounds.height.isFinite,
                                    bounds.width >= 0, bounds.height >= 0 else { return }
                              firstJourneyLibraryBounds = bounds
                          },
                          focusBookID: firstJourneyLibraryLocked ? "library" : placeFocus.activeBookID,
                          onFocusConsumed: focusConsumed)
                .ignoresSafeArea()
            }
        }
        .task {
            #if DEBUG
            _ = Self.launchTime
            #endif
            // Two screen refreshes: the clouds are on screen before the island is built under them.
            await FrameTicker.shared.nextFrame()
            await FrameTicker.shared.nextFrame()
            updateWaitingGrowth(island)
            islandMounted = true
        }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { safeTop = $0 }
        .onChange(of: firstJourneyStepRaw) { _, raw in
            if raw == FirstJourneyStep.library.rawValue {
                firstJourneyLibraryBounds = .zero
            }
        }
        // The status pill is read-only, so touches on it go through to the island.
        .overlay(alignment: .topLeading) { if !editingIsland { status.allowsHitTesting(false) } }
        .overlay {
            if firstJourneyStep == .welcome || firstJourneyStep == .library ||
                (firstJourneyStep == .reveal && firstJourneyClosingVisible && !firstJourneyBannerVisible) {
                FirstJourneyOverlay(
                    step: firstJourneyStep,
                    libraryBounds: firstJourneyLibraryBounds,
                    onWelcome: { FirstJourneyStore.advance() },
                    onExplore: {
                        firstJourneyClosingVisible = false
                        FirstJourneyStore.advance()
                        showArrivals()
                    }
                )
            }
        }
        .overlay {
            if firstJourneyBannerVisible {
                FirstPlaceBanner {
                    firstJourneyBannerVisible = false
                    firstJourneyClosingVisible = true
                }
                .padding(.horizontal, 16)
            }
        }
        .overlay(alignment: .bottom) {
            if let revealing, !editingIsland {
                RevealCaption(step: revealing)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 92)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .id(revealing.id)
            }
        }
        .overlay(alignment: .bottomLeading) {
            // Collect All: just above the bar, only while something is ready and nothing else is open.
            // While produce flies in (and a moment after it lands), the button stays to catch it.
            let shownTotal = collectHolding ?? waiting
            let visible = CollectAll.isButtonVisible(total: shownTotal, editing: editingIsland, revealing: revealActive || revealing != nil,
                                                     sheetOpen: activeSheet != nil || interior != nil || visitIndex != nil)
            VStack(alignment: .leading, spacing: 10) {
                if let collectSummary {
                    CollectSummaryToast(text: collectSummary)
                        .transition(.opacity)
                        .allowsHitTesting(false)
                }
                HStack(spacing: visible ? 12 : 0) {
                    if !visible { Spacer(minLength: 54) }
                    if visible {
                        CollectAllButton(total: shownTotal, bounce: collectBounce) { collectAll(island) }
                            .disabled(collectHolding != nil)
                            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { bounds in
                                guard bounds.minX.isFinite, bounds.minY.isFinite,
                                      bounds.width.isFinite, bounds.height.isFinite,
                                      bounds.width > 0, bounds.height > 0,
                                      abs(bounds.minX - collectTarget.minX) > 0.5 ||
                                      abs(bounds.minY - collectTarget.minY) > 0.5 ||
                                      abs(bounds.width - collectTarget.width) > 0.5 ||
                                      abs(bounds.height - collectTarget.height) > 0.5 else { return }
                                collectTarget = bounds
                            }
                            .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                    }
                    // Growth captions use this same row until the reveal finishes.
                    if !editingIsland && !firstJourneyLibraryLocked && !cloudsUp && !revealActive && revealing == nil,
                       let suggestion = ReadingSuggestion.make(from: progress) {
                        ContinueReadingButton(suggestion: suggestion) {
                            appLinks?.open(.read(suggestion.ref))
                        }
                        .id(reduceMotion ? visible : false)
                        .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                    }
                    // Keep 12 pt clear of Find me (44 pt wide, 14 pt from the window edge).
                    // Equal spacers keep Continue centred when there is no basket.
                    Spacer(minLength: visible ? 42 : 54)
                }
                .frame(maxWidth: .infinity, alignment: visible ? .leading : .center)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 92)
            .animation(reduceMotion ? nil : .spring(duration: 0.35), value: visible)
            .animation(.easeInOut(duration: 0.3), value: collectSummary)
        }
        .hapticFeedback(.place, trigger: collectBounce)
        .overlay(alignment: .top) { if editingIsland { editBar(island) } }
        .overlay(alignment: .bottom) { if editingIsland { extrasTray } }
        .overlay(alignment: .top) {
            if !editingIsland, let notice = notices.first {
                UnlockBanner(notice: notice, more: notices.count - 1,
                             onSee: notice.itemIndex.map { index in { showUnlock(index) } },
                             onDismiss: nextNotice)
                    .padding(.horizontal, 12)
                    .padding(.top, 54)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .id(notice.id)
                    .onChange(of: showingIslandSky && scenePhase == .active, initial: true) { _, visible in
                        if visible, notice.id.hasPrefix("crown:"), crownHaptics.claim(notice.id) {
                            Haptics.celebrate(.crown, peakAfter: noticeAppearDuration, reduceMotion: reduceMotion)
                        }
                    }
                    .task(id: notice.id) {
                        // Moves on by itself after a while.
                        try? await Task.sleep(for: .seconds(7))
                        if !Task.isCancelled, notices.first?.id == notice.id { nextNotice() }
                    }
            }
        }
        .journalSaveNotice(isVisible: activeSheet == nil && interior == nil)
        .overlay(alignment: .bottom) {
            if !editingIsland && !firstJourneyLibraryLocked {
                MainBar(active: activeSheet) { sheet in
                    // Read walks you into the Library, where every book is.
                    if sheet == .read, let library = island.index(of: .library) {
                        visitIndex = library
                    } else {
                        activeSheet = sheet
                    }
                }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 6)
            }
        }
        // Soft clouds while the island loads; they part once it's drawn and running smoothly.
        .overlay {
            if cloudsUp {
                CloudCover(loaded: islandLoaded) {
                    #if DEBUG
                    print(String(format: "CLOUDS cleared %.2f s after launch", CACurrentMediaTime() - Self.launchTime))
                    PerfProbe.growthPhase("clouds")
                    if let request = DebugSeed.growthRequest,
                       let delay = OpenTiming.argument("-playGrowthDelay").flatMap(Double.init),
                       delay.isFinite, delay > 0 {
                        cloudsUp = false
                        waitingGrowth = [:]
                        Task {
                            try? await Task.sleep(for: .seconds(delay))
                            guard !Task.isCancelled else { return }
                            playDebugGrowth(request)
                        }
                        return
                    }
                    if let request = DebugSeed.growthRequest, playDebugGrowth(request) {
                        cloudsUp = false
                        return
                    }
                    #endif
                    cloudsUp = false
                    if canStartGrowth { showNewGrowth() }
                }
                .transition(.identity)
            }
        }
        // The status bar follows the island's sky while the island is what you see; sheets and covers use the theme.
        .onChange(of: showingIslandSky, initial: true) { _, showing in IslandSkyState.shared.showingIsland = showing }
        .onDisappear {
            IslandSkyState.shared.showingIsland = false
            revealLandingHaptic?.cancel()
        }
        .sheet(item: activeSheetBinding(reading: false), onDismiss: handleSheetDismissed) { sheet in
            content(for: sheet)
                // A chapter opened from an Insight Card or a journey map: the reader's back goes to the Library.
                .environment(\.readerExit, CloseReadingAction(action: { activeSheet = .read }))
                .environment(\.closeReading, CloseReadingAction(action: { activeSheet = nil }))
                .environment(\.focusReadPlace, FocusReadPlaceAction(action: { placeFocus.request($0) }))
                .presentationDetents(isWideWindow ? [.large] : sheet.detents,
                                     selection: isWideWindow ? .constant(.large) : detentBinding(sheet))
                .presentationDragIndicator(.visible)
                // Wide windows: a centred card at a readable width, not a half-height sheet.
                .readerCard(width: 700, height: 900)
        }
        // Reading covers the whole screen; the island stays mounted underneath.
        .fullScreenCover(item: activeSheetBinding(reading: true), onDismiss: handleSheetDismissed) { sheet in
            content(for: sheet)
        }
        .onChange(of: activeSheet) { _, sheet in
            guard sheet == nil else { return }
            sheetDetent = .medium
            selectedItem = nil
            showNewGrowth()
        }
        .fullScreenCover(item: $interior, onDismiss: handlePresentationDismissed) { ref in
            if ref.id == InteriorRef.library {
                LibraryHubView(onClose: { interior = nil }, onFocusPlace: { bookID in
                    placeFocus.request(bookID)
                    interior = nil
                })
            } else if ref.id == InteriorRef.throne {
                ThroneRoomView()
            } else {
                InteriorView(bookID: ref.id) { interior = nil }
            }
        }
        .onAppear {
            // The new growth is shown once the clouds have parted.
            if !cloudsUp { showNewGrowth() }
            #if DEBUG
            debugOpen(island)
            #endif
        }
        .onChange(of: appLinks?.chapterRequest?.id, initial: true) { _, _ in
            guard let request = appLinks?.chapterRequest else { return }
            activeSheet = .chapter(request.ref)
        }
        .onChange(of: gate.avatarUpdateShowing) { _, showing in
            if !showing { showArrivals() }
        }
        .onChange(of: GrowthObservation(signature: Self.signature(island), starterFilled: island.hasFilledStarter)) { _, _ in
            if canStartGrowth {
                showNewGrowth()
            } else {
                updateWaitingGrowth(island)
            }
        }
        #if DEBUG
        .onChange(of: debugGrowth.request) { _, request in
            if request != nil { activeSheet = nil }
        }
        .fullScreenCover(isPresented: $debugGallery) { AvatarGallery() }
        .sheet(isPresented: $debugCreator) { AvatarCustomizeView() }
        .sheet(item: $debugReflection) { ref in
            if let book = BibleCatalog.book(id: ref.bookID) { ReflectionCard(book: book, chapter: ref.chapter) }
        }
        #endif
    }

    private func isFirstJourneyLibraryTap(_ index: Int?, in island: Island) -> Bool {
        guard let index, island.items.indices.contains(index) else { return false }
        return FirstJourneyLibraryTap.isAllowed(island.items[index].source)
    }

    /// Small and unobtrusive: streak and places.
    private var status: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Label("\(progress.streak)", systemImage: "flame.fill")
                    .accessibilityLabel("Reading streak: \(progress.streak) \(progress.streak == 1 ? "day" : "days")")
                Text("·").foregroundStyle(theme.text.opacity(0.5))
                Label("\(progress.startedCount)", systemImage: "mappin.and.ellipse")
                    .accessibilityLabel("\(progress.startedCount) \(progress.startedCount == 1 ? "place" : "places") begun")
            }
            .font(.footnote.weight(.semibold).monospacedDigit())
            .foregroundStyle(theme.text)
            .labelStyle(CompactLabelStyle())
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .modifier(IslandBarGlass(shape: Capsule()))
            if let toast {
                Label(toast, systemImage: "basket.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(theme.text)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .modifier(IslandBarGlass(shape: Capsule()))
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.leading, 16)
        .padding(.top, 8)
    }

    /// Hands a catalogue focus request to the island only after its outer presentation is gone.
    private func beginPendingPlaceFocus() {
        guard let bookID = placeFocus.pendingBookID else { return }
        let available = bookID == "psalms" ? (island.placeIndex(bookID) != nil || island.index(of: .starter) != nil)
            : island.placeIndex(bookID) != nil
        placeFocus.begin(isAvailable: available)
    }

    private func handleSheetDismissed() {
        #if DEBUG
        if let request = debugGrowth.request {
            debugGrowth.request = nil
            if playDebugGrowth(request) { return }
        }
        #endif
        if firstJourneyStep == .reading {
            FirstJourneyStore.returnToLibrary()
        }
        beginPendingPlaceFocus()
    }

    private func handlePresentationDismissed() {
        beginPendingPlaceFocus()
        visitIndex = nil
        selectedItem = nil
        showNewGrowth()
    }

    @ViewBuilder
    private func content(for sheet: ActiveSheet) -> some View {
        switch sheet {
        case .read:
            LibraryHubView(onClose: { activeSheet = nil },
                           onFocusPlace: { bookID in
                               placeFocus.request(bookID)
                               activeSheet = nil
                           })
        case .journeys:
            JourneysSheet()
        case .friends:
            FriendsView()
        case .profile:
            ProfileView(onEditIsland: {
                activeSheet = nil
                startEditing(nil)
            }, island: island)
            #if DEBUG
            .environment(\.debugGrowthControls, DebugGrowthControls(
                bookIDs: BibleCatalog.books.map(\.id).filter { island.placeIndex($0) != nil && SceneSystem.isSceneBook($0) },
                playback: debugGrowth
            ))
            #endif
        case .library:
            JournalHomeView()
        case .basket:
            BasketView()
        case .insight(let subject):
            ObjectInsightCard(subject: subject)
        case .chapter(let ref):
            LibraryHubView(onClose: { activeSheet = nil }, onFocusPlace: { bookID in
                placeFocus.request(bookID)
                activeSheet = nil
            }, startAt: ref)
        case .character(let id):
            if let journey = CharacterJourneys.journey(id: id) {
                CharacterUnlockView(journey: journey, onReveal: { duration in
                    guard pendingCharacterHaptic == journey.id else { return }
                    pendingCharacterHaptic = nil
                    Haptics.celebrate(.character, peakAfter: duration, reduceMotion: reduceMotion)
                }) {
                    Task { try? await Task.sleep(for: .milliseconds(450)); activeSheet = .journey(journey.id) }
                }
            }
        case .journey(let id):
            if let journey = CharacterJourneys.journey(id: id) {
                NavigationStack {
                    JourneyMapView(journey: journey)
                        .readingDestinations()
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) { Button("Done") { activeSheet = nil }.tint(theme.accent) }
                        }
                }
                .environment(\.closeReading, CloseReadingAction(action: { activeSheet = nil }))
            }
        }
    }

    /// A tapped island item: the Library building opens the Library; anything else its Insight Card.
    private func open(_ index: Int?, in island: Island) {
        guard let index, island.items.indices.contains(index) else { selectedItem = nil; return }
        let item = island.items[index]
        selectedItem = index
        if case .feature = item.source {
            if case .feature(.starter) = item.source, let subject = InsightSubject.island(item) {
                activeSheet = .insight(subject)
                return
            }
            // Walk to the Library's (or throne room's) door and step inside, like any building.
            visitIndex = index
        } else if case .place = item.source {
            // Step inside: walk to the Place, then open its page.
            visitIndex = index
        } else if let subject = InsightSubject.island(item) {
            activeSheet = .insight(subject)
        }
    }

    // MARK: Produce

    /// What waits in each complete Place's basket: one per reading day since it was completed
    /// (or last collected), up to a small cap.
    private func baskets(_ island: Island) -> [String: Int] {
        ProduceRules.baskets(completed: island.completed, readDates: chapterReads.filter(\.checked).map(\.date),
                             collections: produceCollected.map { ($0.bookID, $0.date) })
    }

    /// Collect All: empties every basket on the island (on screen or not) into your store at once;
    /// the on-screen ones fly into the button, then a summary shows.
    private func collectAll(_ island: Island) {
        let baskets = baskets(island)
        let plan = CollectAll.plan(baskets)
        guard !plan.entries.isEmpty else { return }
        let totals = context.collectAllProduce(baskets)
        collectSummary = nil
        collectHolding = totals.values.reduce(0, +)
        pendingSummary = CollectAll.summary(totals)
        if !reduceMotion { SoftSound.whoosh() }
        collectFlight = CollectFlight(id: (collectFlight?.id ?? 0) + 1, entries: plan.entries)
    }

    /// The produce has landed in the button: a bounce, then the summary.
    private func collectLanded() {
        collectBounce += 1
        collectFlight = nil
        Task {
            // A moment to see the bounce, then it fades away (nothing is left to collect).
            try? await Task.sleep(for: .milliseconds(450))
            collectHolding = nil
        }
        guard let text = pendingSummary else { return }
        pendingSummary = nil
        collectSummary = text
        AccessibilityNotification.Announcement("Collected \(text)").post()
        Task {
            try? await Task.sleep(for: .seconds(2.6))
            if collectSummary == text { collectSummary = nil }
        }
    }

    private func collect(_ bookID: String, island: Island) {
        let n = baskets(island)[bookID] ?? 0
        guard n > 0 else { return }
        let kind = PlaceData.spec(for: bookID).produce
        context.collectProduce(bookID, kind: kind, amount: n)
        withAnimation(.spring(duration: 0.4)) { toast = "\(n) \(kind.name.lowercased()) from \(PlaceData.spec(for: bookID).name)" }
        Task {
            try? await Task.sleep(for: .seconds(3))
            withAnimation(.easeOut(duration: 0.5)) { toast = nil }
        }
    }

    // MARK: Edit mode

    private var editing: IslandEditing {
        IslandEditing(selected: editSelected, placements: draft,
                      onDrag: { key, dx, dy, ended in editDrag(key, dx, dy, ended: ended) },
                      onSelect: { editSelected = $0 })
    }

    /// Freezes every plot where it is now, so only what you move changes.
    private func startEditing(_ key: String?) {
        let saved = savedPlacements
        var current = island.placements
        for k in current.keys { current[k]?.moved = saved[k]?.moved ?? false }
        draft = current
        draftExtras = savedExtras
        undoStack = []
        editSelected = key
        selectedItem = nil
        withAnimation(.easeInOut(duration: 0.25)) { editingIsland = true }
    }

    private func remember() {
        undoStack.append((draft, draftExtras))
        if undoStack.count > 50 { undoStack.removeFirst() }
    }

    private func undo() {
        guard let last = undoStack.popLast() else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            draft = last.placements
            draftExtras = last.extras
        }
    }

    private func editDrag(_ key: String, _ dx: Int, _ dy: Int, ended: Bool) {
        if key.hasPrefix("extra:") { extraDrag(String(key.dropFirst(6)), dx, dy, ended: ended); return }
        if dragBase == nil { dragBase = draft[key]; dragStartDraft = draft; remember() }
        guard let base = dragBase else { return }
        editSelected = key
        var p = base
        p.x += dx
        p.y += dy
        if dx != 0 || dy != 0 { p.moved = true }
        if draft[key] != p { draft[key] = p }
        guard ended else { return }
        // Dropped somewhere it doesn't fit, or too far from every other core: back to where it started.
        let overlaps = island.conflicts.contains(key)
        let sizes = draft.reduce(into: [String: Int]()) { result, entry in
            if entry.key == Island.starterKey {
                result[entry.key] = island.starterPlot.size
            } else if entry.key == IslandPlacement.libraryKey {
                result[entry.key] = LibraryStage.hut.size
            } else if let size = IslandPlacer.size(of: entry.key) {
                result[entry.key] = size
            }
        }
        let tooFar = IslandCoreGap.gap(for: key, in: draft, sizes: sizes).map { $0 > 5 } ?? false
        let starterWasFree = dragStartDraft.map { Island.starterCellsAreFree($0, size: IslandPlacer.starterAreaSize) } ?? false
        let starterIsNowBlocked = !Island.starterCellsAreFree(draft, size: IslandPlacer.starterAreaSize)
        let drop = StarterTileRules.dropResult(conflict: overlaps, tooFar: tooFar,
                                               starterWasFree: starterWasFree,
                                               starterIsNowBlocked: starterIsNowBlocked)
        if drop != .accepted {
            withAnimation(.easeOut(duration: 0.2)) { draft[key] = base }
        }
        if (dx != 0 || dy != 0), drop == .accepted { Haptics.play(.place) }
        if dx == 0 && dy == 0 { _ = undoStack.popLast() } // just a tap
        dragBase = nil
        dragStartDraft = nil
    }

    private func extraDrag(_ id: String, _ dx: Int, _ dy: Int, ended: Bool) {
        guard let index = draftExtras.firstIndex(where: { $0.id == id }) else { return }
        if extraDragBase == nil { extraDragBase = draftExtras[index]; remember() }
        guard let base = extraDragBase else { return }
        editSelected = "extra:\(id)"
        let moved = PlacedExtraInfo(id: id, kind: base.kind, x: base.x + CGFloat(dx), y: base.y + CGFloat(dy), rotation: base.rotation)
        if draftExtras[index] != moved { draftExtras[index] = moved }
        guard ended else { return }
        let fits = !island.conflicts.contains("extra:\(id)")
        if !fits {
            withAnimation(.easeOut(duration: 0.2)) { draftExtras[index] = base }
        }
        if (dx != 0 || dy != 0), fits { Haptics.play(.place) }
        if dx == 0 && dy == 0 { _ = undoStack.popLast() }
        extraDragBase = nil
    }

    /// Puts a new extra from the tray on the nearest open land to the plaza (then drag it).
    private func addExtra(_ kind: ExtraKind) {
        guard (extrasLeft[kind] ?? 0) > 0 else { return }
        let island = island
        let taken = Set(draftExtras.map { Island.Tile(x: Int(floor($0.x)), y: Int(floor($0.y))) })
        let origin = IslandPlacer.starterOrigin(island.placements)
        let starter = CGRect(x: origin.x, y: origin.y,
                             width: IslandPlacer.starterAreaSize, height: IslandPlacer.starterAreaSize)
        let openLand = Set(island.tiles.filter(island.isOpenLand))
        guard let spot = StarterTileRules.extraCell(tiles: island.tiles, openLand: openLand, taken: taken,
                                                    starter: starter, reference: CGPoint(x: starter.midX, y: starter.midY)) else { return }
        remember()
        let extra = PlacedExtraInfo(id: UUID().uuidString, kind: kind, x: CGFloat(spot.x) + 0.5, y: CGFloat(spot.y) + 0.5)
        draftExtras.append(extra)
        editSelected = "extra:\(extra.id)"
        Haptics.play(.place)
    }

    private func removeSelectedExtra() {
        guard let key = editSelected, key.hasPrefix("extra:") else { return }
        remember()
        draftExtras.removeAll { "extra:\($0.id)" == key }
        editSelected = nil
    }

    /// Lays out again everything you haven't moved yourself.
    private func tidyUp() {
        remember()
        let keepLegacyPsalms = chapterReads.filter(\.checked).contains {
            $0.bookID == "psalms" && $0.chapterNumber == 1
        } && !chapterReads.filter(\.checked).contains {
            $0.bookID == "psalms" && $0.chapterNumber != 1
        }
        draft = Island.placementsAfterTidyUp(draft, keepLegacyPsalms: keepLegacyPsalms)
        // Freeze the new layout, keeping the moved flags.
        var fresh = island.placements
        for k in fresh.keys { fresh[k]?.moved = draft[k]?.moved ?? false }
        draft = fresh
    }

    private func finishEditing(save: Bool) {
        if save {
            let chapters = chapterReads.map { ($0.bookID, $0.chapterNumber, $0.date) }
            let unchecked = chapterReads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) }
            let wasFilled = Island.starterIsFilled(chapters: chapters, unchecked: unchecked,
                                                   placements: savedPlacements)
            var final = island.placements
            for k in final.keys { final[k]?.moved = draft[k]?.moved ?? false }
            let isFilled = Island.starterIsFilled(chapters: chapters, unchecked: unchecked,
                                                  placements: final)
            context.savePlacements(final)
            context.saveExtras(draftExtras)
            try? IslandBackfill.repairStarterExtras(context)
            if StarterTileRules.fillsQuietly(wasFilled: wasFilled, isFilled: isFilled) {
                starterTileSeen = true
            }
        }
        withAnimation(.easeInOut(duration: 0.25)) { editingIsland = false }
        draft = [:]
        draftExtras = []
        undoStack = []
        dragBase = nil
        extraDragBase = nil
        editSelected = nil
    }

    private func editBar(_ island: Island) -> some View {
        let blocked = !island.conflicts.isEmpty
        let extraPicked = editSelected?.hasPrefix("extra:") == true
        return VStack(spacing: 8) {
            HStack(spacing: 6) {
                Button("Cancel") { finishEditing(save: false) }
                    .buttonStyle(EditChipStyle())
                Button { undo() } label: { Image(systemName: "arrow.uturn.backward").accessibilityLabel("Undo") }
                    .buttonStyle(EditChipStyle())
                    .disabled(undoStack.isEmpty)
                Spacer(minLength: 0)
                if extraPicked {
                    Button { removeSelectedExtra() } label: { Label("Remove", systemImage: "trash").labelStyle(.iconOnly) }
                        .buttonStyle(EditChipStyle())
                        .accessibilityLabel("Remove")
                }
                Button("Tidy up") { tidyUp() }
                    .buttonStyle(EditChipStyle())
                Spacer(minLength: 0)
                Button("Done") { finishEditing(save: true) }
                    .buttonStyle(EditChipStyle())
                    .disabled(blocked)
            }
            Text(editSelected == nil ? "Drag a Place or an extra to move it."
                 : blocked ? "That spot overlaps something, or isn't on land." : "Green means it fits. Tap Done when finished.")
                .font(.footnote)
                .foregroundStyle(theme.secondary)
        }
        .padding(12)
        .background(theme.page.opacity(0.96), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }

    /// Each Place's chapters, as "book:count,…".
    private static func signature(_ island: Island) -> String {
        island.items.compactMap { item -> String? in
            if item.kind == .library { return "library:\(Int(item.growth))" }
            guard case .place(let id, 0) = item.source else { return nil }
            return "\(id):\(item.progress)"
        }.joined(separator: ",")
    }

    /// Builds in whatever's new since the island was last seen: new buildings pop up, and
    /// buildings that gained chapters bounce.
    /// Welcomes a newly unlocked character (one at a time).
    private func welcomeCharacters() {
        let unlocked = unlockedCharacters.map(\.id)
        var seen = Set(celebratedCharacters.split(separator: ",").map(String.init))
        guard charactersReady, journeysReady else {
            journeysReady = true
            celebratedCharacters = unlocked.joined(separator: ",")
            charactersReady = true
            return
        }
        guard activeSheet == nil, let new = unlocked.first(where: { !seen.contains($0) }) else { return }
        seen.insert(new)
        celebratedCharacters = seen.sorted().joined(separator: ",")
        pendingCharacterHaptic = new
        activeSheet = .character(new)
    }

    /// Queues a banner for each unlock not announced before.
    private func announceUnlocks(_ island: Island) {
        // Character journeys get their own celebration; the world map's routes aren't announced.
        let crowns = Dictionary(uniqueKeysWithValues: BibleCatalog.books.map { ($0.id, progress.crownsEarned($0.id)) })
        let all = UnlockNotices.all(island: island, crowns: crowns)
        var seen = Set(unlocksSeen.split(separator: ",").map(String.init))
        guard unlocksReady else {
            // The first time, what you already have is noted without announcing it.
            unlocksSeen = all.map(\.id).joined(separator: ",")
            unlocksReady = true
            return
        }
        if !crownsReady {
            // Crowns earned before crowns were announced are noted silently.
            seen.formUnion(all.filter { $0.id.hasPrefix("crown:") }.map(\.id))
            crownsReady = true
            unlocksSeen = seen.sorted().joined(separator: ",")
        }
        let new = all.filter { !seen.contains($0.id) }
        guard !new.isEmpty else { return }
        seen.formUnion(new.map(\.id))
        unlocksSeen = seen.sorted().joined(separator: ",")
        if notices.isEmpty { noticeAppearDuration = 0.4 }
        withAnimation(.spring(duration: 0.4)) { notices += new.filter { n in !notices.contains { $0.id == n.id } } }
    }

    private func nextNotice() {
        guard !notices.isEmpty else { return }
        noticeAppearDuration = 0.3
        withAnimation(.easeInOut(duration: 0.3)) { _ = notices.removeFirst() }
    }

    /// "See it": centres the island on the new thing and gives it a bounce.
    private func showUnlock(_ index: Int) {
        selectedItem = nil
        Task {
            try? await Task.sleep(for: .milliseconds(30))
            selectedItem = index
        }
        nextNotice()
    }

    /// A character's welcome, then unlock banners. They wait while a reveal is queued or playing
    /// (or the avatar update is up), and show once it is over, in this same order.
    private func showArrivals() {
        #if DEBUG
        // "-quiet" skips welcomes and banners (for screenshots).
        if ProcessInfo.processInfo.arguments.contains("-quiet") { return }
        #endif
        guard firstJourneyStep != .reveal, gate.canShowArrivals else { return }
        welcomeCharacters()
        announceUnlocks(island)
    }

    private func showNewGrowth() {
        guard canStartGrowth else { return }
        #if DEBUG
        guard !playingDebugGrowth else { return }
        #endif
        let island = island
        let signature = Self.signature(island)
        let libraryStage = island.index(of: .library).map { LibraryArt.stage(of: island.items[$0]) }
        let librarySeen = libraryStageSeen
        defer {
            gardenSeen = island.items.count
            progressSeen = signature.split(separator: ",").filter { !$0.hasPrefix("library:") }.joined(separator: ",")
            if let libraryStage { libraryStageSeen = libraryStage.rawValue }
        }
        guard gardenSeen >= 0 else {
            waitingGrowth = [:]
            if StarterTileRules.revealDecision(gardenSeen: gardenSeen,
                                               starterSeen: starterTileSeen,
                                               starterFilled: island.hasFilledStarter) == .markSeen {
                starterTileSeen = true
            }
            showArrivals()
            return
        }
        let starterDecision = StarterTileRules.revealDecision(gardenSeen: gardenSeen,
                                                               starterSeen: starterTileSeen,
                                                               starterFilled: island.hasFilledStarter)
        if starterDecision == .markSeen { starterTileSeen = true }
        let before = Dictionary(progressSeen.split(separator: ",").compactMap { pair -> (String, Int)? in
            let parts = pair.split(separator: ":")
            guard parts.count == 2, let n = Int(parts[1]) else { return nil }
            return (String(parts[0]), n)
        }, uniquingKeysWith: { a, _ in a })
        var plan = RevealPlanner.plan(island: island, before: before, chapterOrder: chapterOrder)
        if starterDecision == .play,
           let step = RevealPlanner.starterStep(island: island) {
            plan.steps.insert(step, at: 0)
            plan.initial[step.focus] = 0
            starterTileSeen = true
        }
        // The Library growing plays last, as the biggest moment (the first look at it is quiet).
        if librarySeen >= 0, let seen = LibraryStage(rawValue: librarySeen),
           let step = RevealPlanner.libraryStep(island: island, seen: seen) {
            plan.steps.append(step)
            for change in step.changes { plan.initial[change.index] = change.from }
        }
        guard !plan.steps.isEmpty else {
            if !revealActive { waitingGrowth = [:] }
            if firstJourneyStep == .reveal { firstJourneyClosingVisible = true }
            showArrivals()
            return
        }
        reveal = plan.steps
        revealInitial = plan.initial
        revealActive = true
        // The reveal comes first: arrivals and the avatar update wait until it ends.
        gate.revealQueued()
        revealID += 1
    }

    private var canStartGrowth: Bool {
        Self.canStartGrowth(cloudsUp: cloudsUp, sheetOpen: activeSheet != nil, interiorOpen: interior != nil)
    }

    static func canStartGrowth(cloudsUp: Bool, sheetOpen: Bool, interiorOpen: Bool) -> Bool {
        !cloudsUp && !sheetOpen && !interiorOpen
    }

    struct GrowthObservation: Equatable {
        let signature: String
        let starterFilled: Bool
    }

    private func updateWaitingGrowth(_ island: Island) {
        waitingGrowth = Self.pendingSceneGrowth(island, gardenSeen: gardenSeen, progressSeen: progressSeen,
                                                starterSeen: starterTileSeen, chapterOrder: chapterOrder)
    }

    static func pendingSceneGrowth(_ island: Island, gardenSeen: Int, progressSeen: String,
                                   starterSeen: Bool, chapterOrder: [String: [Int]]) -> [Int: CGFloat] {
        guard gardenSeen >= 0 else { return [:] }
        let before = Dictionary(progressSeen.split(separator: ",").compactMap { pair -> (String, Int)? in
            let parts = pair.split(separator: ":")
            guard parts.count == 2, let count = Int(parts[1]) else { return nil }
            return (String(parts[0]), count)
        }, uniquingKeysWith: { first, _ in first })
        var held = RevealPlanner.plan(island: island, before: before, chapterOrder: chapterOrder).initial
            .filter { island.items.indices.contains($0.key) && island.items[$0.key].source.bookID.map(SceneSystem.isSceneBook) == true }
        if StarterTileRules.revealDecision(gardenSeen: gardenSeen, starterSeen: starterSeen,
                                           starterFilled: island.hasFilledStarter) == .play,
           let index = island.index(of: .starter) {
            held[index] = 0
        }
        return held
    }

    /// Each book's distinct checked chapters, in the order first read.
    private var chapterOrder: [String: [Int]] {
        var out: [String: [Int]] = [:]
        var seen: Set<String> = []
        for read in chapterReads.filter(\.checked).sorted(by: { $0.date < $1.date }) where seen.insert("\(read.bookID)#\(read.chapterNumber)").inserted {
            out[read.bookID, default: []].append(read.chapterNumber)
        }
        return out
    }

    #if DEBUG
    @discardableResult
    private func playDebugGrowth(_ request: DebugGrowthRequest) -> Bool {
        guard !revealActive, let step = RevealPlanner.debugStep(island: island, request: request),
              let change = step.changes.first else { return false }
        debugPreviewBook = ""
        SceneSystem.previewBookID = nil
        SceneSystem.previewStage = nil
        playingDebugGrowth = true
        revealActive = true
        reveal = [step]
        revealInitial = [change.index: change.from]
        waitingGrowth = revealInitial
        revealID += 1
        return true
    }

    private func debugOpen(_ island: Island) {
        // "-openDelay 3" opens things 3 s after launch, so "OPEN …" timings aren't mixed up with launch.
        let delay = OpenTiming.launchDelay
        if delay > 0, !debugDelayed {
            debugDelayed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { debugOpen(self.island) }
            return
        }
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-openRead") || args.contains("-openHub") || args.contains("-openPlace") { OpenTiming.begin(args.contains("-openRead") ? "Read" : args.contains("-openHub") ? "Library" : "Place") }
        // "-openPlace ruth" steps inside a book's building (as if tapped).
        if let id = OpenTiming.argument("-openPlace") { interior = InteriorRef(id: id) }
        if args.contains("-openLibrary") { activeSheet = .library }
        if args.contains("-openFriends") { activeSheet = .friends }
        if args.contains("-openProfile") { activeSheet = .profile }
        if args.contains("-openJourneys") { activeSheet = .journeys }
        if args.contains("-openRead") { activeSheet = .read }
        if args.contains("-editIsland") { startEditing(island.plots.first?.bookID) }
        if args.contains("-openHub") { interior = InteriorRef(id: InteriorRef.library) }
        if args.contains("-avatarGallery") { debugGallery = true }
        if let i = args.firstIndex(of: "-openJourneyMap"), i + 1 < args.count { activeSheet = .journey(args[i + 1]) }
        if args.contains("-openCreator") { debugCreator = true }
        if let i = args.firstIndex(of: "-celebrate"), i + 1 < args.count { activeSheet = .character(args[i + 1]) }
        if let i = args.firstIndex(of: "-openChapter"), i + 1 < args.count {
            let parts = args[i + 1].split(separator: ":")
            if parts.count == 2, let ch = Int(parts[1]) { activeSheet = .chapter(ChapterRef(bookID: String(parts[0]), chapter: ch)) }
        }
        if let i = args.firstIndex(of: "-openReflection"), i + 1 < args.count {
            let parts = args[i + 1].split(separator: ":")
            if parts.count == 2, let book = BibleCatalog.book(id: String(parts[0])), let ch = Int(parts[1]) {
                debugReflection = ChapterRef(bookID: book.id, chapter: ch)
            }
        }
        // "-tapKind place|banner|lantern|library" taps the first island item of that kind.
        if let i = args.firstIndex(of: "-tapKind"), i + 1 < args.count {
            let wanted = args[i + 1]
            let index = island.items.firstIndex { item in
                switch item.source {
                case .place: wanted == "place"
                case .flourish: wanted == "flourish"
                case .quiz: wanted == "banner"
                case .verse: wanted == "lantern"
                case .feature: wanted == "library"
                case .extra: wanted == "extra"
                }
            }
            open(index, in: island)
        }
        // "-tapItem 3" opens the Insight Card for island item 3 (as if tapped).
        if let i = args.firstIndex(of: "-tapItem"), i + 1 < args.count, let index = Int(args[i + 1]) {
            open(index, in: island)
        }
    }
    #endif

    /// The Extras tray: decorations earned through reading streaks.
    private var extrasTray: some View {
        let left = extrasLeft
        return VStack(alignment: .leading, spacing: 6) {
            Text("Extras").font(.caption.weight(.bold)).foregroundStyle(theme.secondary).textCase(.uppercase)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ExtraKind.allCases, id: \.self) { kind in
                        let n = max(0, left[kind] ?? 0)
                        Button { addExtra(kind) } label: {
                            VStack(spacing: 2) {
                                Image(systemName: kind.symbol).font(.title3)
                                Text("\(kind.name) ×\(n)").font(.caption2.weight(.semibold))
                            }
                            .foregroundStyle(theme.accent.opacity(n > 0 ? 1 : 0.4))
                            .frame(width: 76, height: 56)
                            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(n == 0)
                        .accessibilityHint(n == 0 ? RewardData.extraHint(kind) : "Places one on the island")
                    }
                }
            }
            if left.values.allSatisfy({ $0 <= 0 }) {
                Text("Keep a reading streak to earn paths, fences, benches, trees and lamps.")
                    .font(.caption).foregroundStyle(theme.secondary)
            }
        }
        .padding(12)
        .background(theme.page.opacity(0.96), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.bottom, 10)
    }
}

/// A building being visited (for the full-screen inside page).
struct InteriorRef: Identifiable, Equatable {
    let id: String
    static let library = "feature:library"
    static let throne = "feature:throne"
}

/// Compact buttons for the edit-mode bar.
private struct EditChipStyle: ButtonStyle {
    @Environment(\.appTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(theme.accent.opacity(isEnabled ? 1 : 0.4))
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(theme.card.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
            .hoverEffect(.highlight)
    }
}

/// Icon and number close together, for the small status pill.
private struct CompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            configuration.title
        }
    }
}

// MARK: - Bottom bar

/// The floating bar: Read, Journeys, Friends, Profile.
struct MainBar: View {
    @Environment(\.appTheme) private var theme
    let active: ActiveSheet?
    var open: (ActiveSheet) -> Void

    private let items: [(ActiveSheet, String, String)] = [
        (.read, "Read", "book.fill"),
        (.journeys, "Journeys", "point.topleft.down.to.point.bottomright.curvepath.fill"),
        (.friends, "Friends", "person.2.fill"),
        (.profile, "Profile", "person.crop.circle.fill"),
    ]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items, id: \.1) { item in
                let selected = active == item.0
                Button { open(item.0) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.2)
                            .font(.system(size: 19, weight: .semibold))
                        Text(item.1)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(selected ? theme.onText : theme.text)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(selected ? theme.text : Color.clear,
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.1)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        // Like the system tab bar, the bar stops growing at a large size so a label never breaks mid-word.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(6)
        .modifier(IslandBarGlass(shape: RoundedRectangle(cornerRadius: 26, style: .continuous)))
    }
}

// MARK: - Reading suggestion

/// What to read next: the book you're in the middle of, or a gentle suggestion.
struct ReadingSuggestion {
    enum Kind { case continuing, suggested }

    let kind: Kind
    let book: Book
    let chapter: Int
    let read: Int

    var ref: ChapterRef { ChapterRef(bookID: book.id, chapter: chapter) }

    /// First verse of the chapter if it's on the device, otherwise where it fits in the world.
    func preview(using bible: any BibleService) -> String {
        let selected = BibleTranslation(rawValue: AppPreferences.defaults.string(forKey: StorageKeys.bibleTranslation) ?? "ASV") ?? .asv
        if let text = bible.cachedChapter(bookID: book.id, chapter: chapter, translation: selected),
           let verse = text.verses.first {
            return "\(verse.text) (\(text.translation))"
        }
        let place = WorldData.landmark(bookID: book.id)?.name ?? book.name
        return bible.isLive ? "Builds \(place)." : "Builds \(place). Read it in your own Bible, then answer the chapter’s quick question or reflection."
    }

    static func make(from progress: GameProgress) -> ReadingSuggestion? {
        func nextUnread(_ book: Book) -> Int? {
            book.chapterNumbers.first { !progress.isRead(book.id, chapter: $0) }
        }
        // 1. The book you read most recently, if it isn't finished.
        if let id = progress.newestBookID, let book = BibleCatalog.book(id: id), let next = nextUnread(book) {
            return ReadingSuggestion(kind: .continuing, book: book, chapter: next, read: progress.chaptersRead(id))
        }
        // 2. Any other book you've started.
        let started = BibleCatalog.books
            .filter { progress.chaptersRead($0.id) > 0 && nextUnread($0) != nil }
            .max { progress.fraction($0.id) < progress.fraction($1.id) }
        if let book = started, let next = nextUnread(book) {
            return ReadingSuggestion(kind: .continuing, book: book, chapter: next, read: progress.chaptersRead(book.id))
        }
        // 3. Somewhere to begin: prefer books with bundled text, starting at their first sample chapter.
        let fresh = BibleCatalog.books.filter { progress.chaptersRead($0.id) == 0 }
        guard let book = fresh.first(where: \.hasSampleText) ?? fresh.first else { return nil }
        let chapter = SampleText.chapters[book.id]?.first?.number ?? 1
        return ReadingSuggestion(kind: .suggested, book: book, chapter: chapter, read: 0)
    }
}


#Preview {
    HomeView()
        .modelContainer(PreviewData.container)
}

/// The caption under the "see it built" moment: what the chapter built, and how far the Place is.
struct RevealCaption: View {
    @Environment(\.appTheme) private var theme
    let step: RevealStep

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if step.kind == .found || step.kind == .complete || step.kind == .library {
                Text(step.kind == .found ? "A new Place is founded" : step.kind == .library ? "The Library grows" : "Complete!")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(theme.text)
                    .textCase(.uppercase)
            }
            Text(step.caption)
                .font(.serifTitle(.headline))
                .foregroundStyle(theme.text)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                ProgressView(value: step.progress).tint(Color.olive)
                Text(step.progressLabel)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(theme.secondary)
                    .lineLimit(1)
                    .layoutPriority(1)
            }
            Text("Tap anywhere to skip")
                .font(.caption2)
                .foregroundStyle(theme.secondary.opacity(0.7))
        }
        .padding(16)
        .frame(maxWidth: 420, alignment: .leading)
        .background(theme.page.opacity(0.97), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: theme.accent.opacity(0.16), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
    }
}


/// Only the island's controls (bars, chip, toasts, Collect All) wear this glass; the world beneath them keeps its own palette.
struct IslandBarGlass<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.appTheme) private var theme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var opacity: Double {
        switch theme { case .cream: 0.66; case .clay: 0.70; case .night: 0.72 }
    }

    private var edge: Color {
        switch theme {
        case .cream: .white.opacity(0.70)
        case .clay: theme.accent.opacity(0.35)
        case .night: theme.text.opacity(0.16)
        }
    }

    func body(content: Content) -> some View {
        Group {
            if reduceTransparency {
                content.background(theme.card, in: shape)
            } else {
                content.glassEffect(.regular.tint(theme.card.opacity(opacity)), in: shape)
            }
        }
        .overlay { shape.strokeBorder(edge, lineWidth: 1) }
        .shadow(color: Color(hex: "28140A").opacity(0.20), radius: 14, y: 10)
    }
}
