import SwiftUI

/// The island, filling the screen and set in the sea: pinch to zoom, drag to pan,
/// tap an object to inspect it. Your
/// character strolls around on it at a constant size, so it looks smaller as the island grows.
struct PlatformScene: View {
    let avatar: Avatar
    let island: Island
    /// The "see it built" moment: these beats play when `revealID` changes, starting from
    /// `revealInitial` (the growth each changing item showed before).
    var reveal: [RevealStep] = []
    var revealInitial: [Int: CGFloat] = [:]
    var waitingGrowth: [Int: CGFloat] = [:]
    var onRevealStarted: (() -> Void)? = nil
    var revealID = 0
    /// Told which beat is playing (nil when none), for the caption.
    var onRevealStep: ((RevealStep?) -> Void)? = nil
    /// Room kept clear of the island (for the status pill and the bottom bar).
    var insets = EdgeInsets()
    var selected: Binding<Int?> = .constant(nil)
    /// Your own island keeps its camera (zoom and pan) between launches and shows the
    /// "Find me" button. Friends' islands don't.
    var persistsCamera = false
    /// Shows the "Find me" button (your island, and friends' islands).
    var showsControls: Bool? = nil
    /// Edit mode: plots can be dragged (see `IslandEditing`). Nil = not editing.
    var editing: IslandEditing? = nil
    /// Holding a building for half a second (outside edit mode) reports its index.
    var onLongPress: ((Int) -> Void)? = nil
    /// Unlocked Bible characters strolling around their books' plots.
    var characters: [IslandCharacter] = []
    /// "Read their story" in a character's speech bubble.
    var onViewJourney: ((String) -> Void)? = nil
    /// Visiting a building: your character walks to its door while the camera eases in,
    /// then `onArrived` is called. Setting it back to nil restores the camera.
    var visit: Int? = nil
    var onArrived: ((Int) -> Void)? = nil
    /// Villagers, travellers, smoke and baskets (paused while editing; only what's on screen moves).
    var life = IslandLife()
    /// Tapping a basket of produce above a Place (its book id).
    var onBasket: ((String) -> Void)? = nil
    /// Tapping the crowd in the plaza.
    var onCrowd: (() -> Void)? = nil
    /// Collect All: the produce flying from on-screen baskets into the button, whose frame (in
    /// global coordinates) is `collectTarget`. `onCollectLanded` is called when it has all landed.
    var collectFlight: CollectFlight? = nil
    var collectTarget: CGRect = .zero
    var onCollectLanded: (() -> Void)? = nil
    /// DEBUG: a frames-per-second readout.
    var showsFPS = false
    /// Covered by a full-screen view (an interior, or a sheet pulled to full height): all animation
    /// holds still until it closes.
    var paused = false
    /// Partly covered (a half-height sheet): villagers and characters move at a lower frame rate,
    /// leaving the main thread to the sheet.
    var throttled = false
    /// Called once the island is ready to show: the pictures around the first view are made and
    /// everything is placed (for the cloud cover; see `CloudCover`).
    var onLoaded: (() -> Void)? = nil
    /// The loading clouds are still up: background work waits until they've gone, so it can't
    /// disturb the first smooth frames or the reveal.
    var holdsBackgroundWork = false
    /// Called with the tapped item's index (nil for empty ground). Nil callback = read-only.
    var onTap: ((Int?) -> Void)? = nil
    /// Temporarily prevents pan, zoom, double-tap zoom, long-press and island controls.
    var gesturesLocked = false
    /// Reports the settled Library bounds for guided spotlighting.
    var onLibraryBounds: ((CGRect) -> Void)? = nil
    /// A catalogue request to centre on a Place without opening or visiting it.
    var focusBookID: String? = nil
    var onFocusConsumed: (() -> Void)? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale
    @AppStorage(StorageKeys.playerName) private var playerName = ""
    @Environment(\.scenePhase) private var scenePhase

    // Camera
    @State private var zoom: CGFloat = 1
    @State private var zoomStart: CGFloat = 1
    @State private var pan: CGSize = .zero
    @State private var panStart: CGSize = .zero
    @State private var isPanning = false
    /// Set while a pinch is under way, so lifting the fingers never selects.
    @State private var pinched = false
    @State private var cameraLoaded = false
    // Touches: long press, and dragging plots in edit mode.
    @State private var touchID = 0
    @State private var touchDown = false
    @State private var longPressed = false
    @State private var draggingPlot: (key: String, start: CGPoint)?
    /// The character talking, and since when (they stand still while talking).
    @State private var speaking: (id: String, since: Date)?
    /// The camera before a visit, to come back to.
    @State private var cameraBeforeVisit: (zoom: CGFloat, pan: CGSize)?
    @State private var walkToken = 0
    /// Bumped to start (or cancel) a camera glide.
    @State private var cameraGlide = 0
    /// A tap-to-zoom move is playing: touches are ignored until it lands.
    @State private var cameraLocked = false
    /// The drag in progress (see `DragPan`).
    @State private var dragPan = DragPan()
    /// A camera glide is playing (for `cameraMoving`).
    @State private var gliding = false
    /// The whole-island overview and the pictures around the first view have been made.
    @State private var preloaded = false
    /// The view's size (for camera moves started outside the geometry reader).
    @State private var viewSize: CGSize = .zero
    @State private var cameraInsets = EdgeInsets()
    /// The last tap on empty ground, for double-tap to zoom.
    @State private var lastGroundTap: (time: Date, at: CGPoint)?
    /// While revealing: the growth each changing item shows (0 = hidden), and the beat playing.
    @State private var overrides: [Int: CGFloat] = [:]
    @State private var beat: (step: RevealStep, start: Date, scenes: [Int: GrowthMoment.SceneDrawing])?
    @State private var revealToken = 0
    /// Level of detail and each figure's own clock (see IslandLOD.swift).
    @State private var director = LifeDirector()
    @State private var lastLibraryBounds: CGRect = .null
    /// Items in drawing order, sorted only when something changes (see IslandLayers.swift).
    @State private var depthOrder = IslandDepthOrder()
    /// The pinch under way (see `PinchPan`); nil when there isn't one.
    @State private var pinch: PinchPan?
    /// Where the current drag started: a new start while `touchDown` is still set means the last drag
    /// was cancelled by the system (SwiftUI doesn't call `onEnded` then), so what it left is cleared.
    @State private var dragStart: CGPoint?
    /// True while the drag gesture is live. It resets after `onEnded` on a normal lift, so a reset
    /// while `touchDown` is still set means the system cancelled the drag.
    @GestureState private var dragLive = false
    // Collect All in flight.
    @State private var flight: (sprites: [CollectFlightPlan.Sprite], start: Date)?
    /// The view's frame in global coordinates (to aim the flight at the button).
    @State private var globalOrigin: CGPoint = .zero

    // Character
    @State private var spot = CGPoint(x: 1, y: 1)
    @State private var walkFrom = CGPoint(x: 1, y: 1)
    @State private var walkStart = Date.distantPast
    @State private var walkDuration: TimeInterval = 0
    @State private var walking = false
    @State private var walkFacing: VillagerFacing = .downLeft
    @State private var blockPictureSize: BlockPeoplePictures.Size = .one
    @State private var blockPictures = BlockPeoplePictures()

    // Selection
    @State private var bounceStart = Date.distantPast
    @State private var bouncing = false
    @State private var playerSelected = false
    @State private var bounceTargets: Set<Int> = []

    private var interactive: Bool { onTap != nil }

    /// How far beyond the screen villagers, travellers and characters are looked after (points).
    static let lifeMargin: CGFloat = 140

    var body: some View {
        GeometryReader { geo in
            // `base` is the camera without the pan (for touches, which subtract the pan);
            // `layout` has the pan built in, for drawing.
            let base = IslandLayout(island: island, size: geo.size, insets: insets, zoom: zoom)
            let layout = base.panned(pan)
            let pictureSize = VillagerPictures.Size(unit: IslandLife.pictureUnit(layout.u), displayScale: displayScale)
            let blockSize = BlockPeoplePictures.blockSize(layout.u)
            let moving = Set(beat?.step.changes.map(\.index) ?? [])
            let held = overrides.isEmpty && beat == nil ? waitingGrowth : overrides
            // Back-to-front order, worked out only when something is added or moves.
            let _ = depthOrder.update(island: island, layout: layout, overrides: held, hidden: moving)
            let ordered = depthOrder.all
            #if DEBUG
            let _ = { if PerfProbe.enabled { RenderStats.nodes = island.items.count + life.villagers.count + life.travellers.count + characters.count } }()
            #endif
            // The still layers are always worked out from the camera now (position and zoom), so
            // whatever comes into view, zooming out too, is there at once.
            let drawPan = PanStep.drawPan(pan)
            let slide = PanStep.offset(pan)
            // Mid-zoom (a pinch, or a glide to a new zoom), detail level stays at the settled zoom.
            let zooming = pinch != nil || zoom != zoomStart
            let settledU = layout.u * zoomStart / max(0.001, zoom)
            let pictureGeneration = blockPictures.generation
            let settledPictureSize = !zooming && cameraLoaded
                ? BlockPeoplePictures.Size(blockSize: blockSize, displayScale: displayScale) : nil
            let blockSizeChoice = settledPictureSize ?? blockPictureSize
            let blockRequest = scenePhase == .active && cameraLoaded
                ? BlockPeoplePictures.Request(player: avatar.config, characters: characters.map(\.characterId),
                                              size: blockSizeChoice, reload: blockPictures.reload)
                : nil

            ZStack(alignment: .topLeading) {
                Earthy.sea
                ZStack(alignment: .topLeading) {
                    // The waves and the still island are drawn at a rounded pan and slid into place,
                    // so panning only moves them (see IslandLayers.swift).
                    // The sea follows the camera itself, even mid-zoom, so it always fills the screen.
                    IslandWavesLayer(key: .init(signature: island.signature, zoom: zoom, pan: PanStep.drawPan(pan), size: geo.size,
                                                insets: insets, reduceMotion: reduceMotion,
                                                // Far out the surf is too small to see move: it holds still.
                                                paused: paused || director.isIdleFarOut),
                                     island: island)
                        .equatable()
                        // Bigger than the screen: overflow down and right, never resizing the stack.
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                        .offset(PanStep.offset(pan))
                    // Far out (everyone faded away) nothing moving is big enough to see: no frames are
                    // spent on the people layer until something happens or you zoom back in.
                    TimelineView(.animation(minimumInterval: throttled ? 1.0 / 30 : nil, paused: paused || (!walking && beat == nil && !bouncing && flight == nil
                                            && (characters.isEmpty || director.isIdleFarOut)
                                            && (life.isEmpty || editing != nil || reduceMotion || director.isIdleFarOut)))) { context in
                        let now = context.date
                        let pos = position(at: now)
                        let feet = layout.point(pos.x, pos.y)
                        let t = now.timeIntervalSinceReferenceDate
                        let screen = CGRect(origin: .zero, size: geo.size)
                        // One visible rect with a generous margin, for people and buildings alike:
                        // things are picked up (and people faded in) well before they come into view,
                        // and only added or dropped as they cross it.
                        let viewport = screen.insetBy(dx: -Self.lifeMargin, dy: -Self.lifeMargin)
                        let lifeTime = reduceMotion ? 0 : t
                        // Level of detail changes only once a zoom settles, never on every step of a pinch.
                        let tier = director.begin(now: lifeTime, u: zooming ? settledU / layout.lodFactor : layout.lodU)
                        let shown: [LifeDirector.Shown] = editing == nil ? PerfProbe.measure("tick.plan") {
                            let figures: () -> [LifeDirector.Figure] = {
                                life.figures(layout: layout, viewport: viewport) + characterFigures(layout: layout, blockSize: blockSize, now: now)
                            }
                            return director.plan(figures(), now: lifeTime, viewport: viewport, screen: screen,
                                                 noFade: reduceMotion)
                        } : []
                        let shownCharacters: [String: LifeDirector.Shown] = Self.characterMap(shown)
                        let lifeOn = editing == nil && !life.isEmpty
                        let lifeShown = lifeOn ? shown.filter { !$0.id.hasPrefix("c:") } : []
                        let blockFigures = self.blockFigures(at: feet, shown: shownCharacters, time: t, now: now,
                                                        blockSize: blockSize, size: blockSizeChoice)
                        let blocksByID: [String: BlockFigure] = Dictionary(uniqueKeysWithValues: blockFigures.map {
                            ($0.figure.id, $0)
                        })

                        // People over the still island. Anyone standing behind a building gets the
                        // island in front of them drawn again, clipped to just their own rect, in the
                        // island's own back-to-front order: buildings are never copied anywhere else.
                        let people = orderedFigures(blockFigures, villagers: lifeShown, u: layout.u)
                        let near = people.reduce(CGRect.null) { $0.union($1.rect) }.intersection(viewport)
                        let nearItems = near.isNull ? [] : PerfProbe.measure("tick.items") {
                            IslandWorld.visibleItems(ordered, layout: layout, visible: near)
                        }
                        let over: [[Int]] = PerfProbe.measure("tick.order") {
                            people.map { IslandWorld.itemsOver($0, items: nearItems, layout: layout) }
                        }
                        let lifeByID = Dictionary(lifeShown.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
                        let basketsOn = editing == nil && !life.baskets.isEmpty && layout.u >= IslandLife.minimumBasketU
                        #if DEBUG
                        let _ = { if PerfProbe.enabled { RenderStats.figures = people.count; RenderStats.life = over.reduce(0) { $0 + $1.count } } }()
                        #endif

                        let places = Self.peoplePositions(people, slide: slide)
                        let poses = blockFigures.map(\.pose)
                        let peopleIDs = people.map(\.id)
                        let villagerGeneration = lifeOn ? VillagerPictures.shared.generation : 0
                        let peopleKey = PeopleLayerKey(drawPan: drawPan, zoom: zoom, time: t, people: peopleIDs,
                                                       places: places, over: over, poses: poses, avatar: avatar.hashValue,
                                                       blockPictures: pictureGeneration, blockSize: blockSizeChoice,
                                                       villagerPictures: villagerGeneration, villagerSize: pictureSize,
                                                       villagersActive: scenePhase == .active, villagersStill: reduceMotion,
                                                       zooming: zooming, size: geo.size)
                        let canvasSize = PanStep.canvasSize(geo.size)
                        ZStack(alignment: .topLeading) {
                        // The world: ground, buildings, people, effects, birds and baskets, all drawn in
                        // one place (the ground's own coordinates) from the same camera in the same
                        // update, and moved into view together by one offset. Nothing on the island is
                        // positioned in screen space on its own, so nothing can drift against the land.
                        ZStack(alignment: .topLeading) {
                            IslandGroundLayer(key: .init(signature: island.signature, zoom: zoom, pan: drawPan, size: geo.size,
                                                         insets: insets, selected: selected.wrappedValue, editing: editing != nil,
                                                         editSelected: editing?.selected, draggedKey: draggingPlot?.key,
                                                         overrides: held, hidden: moving,
                                                         rendered: IslandRenderProgress.shared.generation + SceneSystem.renderGeneration),
                                              island: island, ordered: ordered, editing: editing)
                                .equatable()
                                .zIndex(-1)
                            if beat != nil || !overrides.isEmpty {
                                // The rest of the island dims a little while something is built.
                                Color.black.opacity(0.16).frame(width: canvasSize.width, height: canvasSize.height)
                                    .allowsHitTesting(false).transition(.opacity).zIndex(IslandLayer.dim.z)
                            }
                            // Drawn again only when what it shows changes: a pan within a step only moves it.
                            KeyedLayer(key: peopleKey) {
                            Canvas { c, _ in
                                // Worked out in view points; drawn in the world's coordinates.
                                c.translateBy(x: -slide.width, y: -slide.height)
                                if lifeOn && tier == .far {
                                    PerfProbe.measure("figures") {
                                        _ = IslandLife.drawFarBoats(&c, life: life, director: director, layout: layout, time: lifeTime, visible: viewport,
                                                                  size: pictureSize, reduceMotion: reduceMotion)
                                    }
                                }
                                // Smoke rises above the roofs (under the people, as before).
                                if lifeOn {
                                    PerfProbe.measure("smoke") {
                                        _ = IslandLife.drawSmoke(&c, life: life, tier: tier, layout: layout, time: lifeTime, visible: viewport)
                                    }
                                }
                                drawPeople(&c, people: people, blocks: blocksByID, villagers: lifeByID,
                                           over: over, nearItems: nearItems, layout: layout,
                                           blockSize: blockSize, villagerSize: pictureSize, zooming: zooming)
                            }
                            .frame(width: canvasSize.width, height: canvasSize.height)
                            }
                            .equatable()
                            .allowsHitTesting(false)
                            .zIndex(IslandLayer.people.z)

                            if playerSelected, !playerName.isEmpty {
                                Text(playerName)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(Color.bodyText)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.card.opacity(0.94), in: Capsule())
                                    .shadow(color: Color.primaryBrown.opacity(0.16), radius: 6, y: 2)
                                    .position(Self.playerNamePoint(feet: feet, slide: slide, blockSize: blockSize))
                                    .zIndex(IslandLayer.bubbles.z)
                                    .allowsHitTesting(false)
                            }

                            if beat != nil || bouncing {
                                Canvas { c, _ in
                                    c.translateBy(x: -slide.width, y: -slide.height)
                                    // The piece being built, and the selected item's bounce.
                                    if let beat {
                                        PerfProbe.measure("growth.draw") {
                                            Self.drawBeat(&c, beat.step, elapsed: now.timeIntervalSince(beat.start),
                                                          scenes: beat.scenes, island: island, layout: layout, reduceMotion: reduceMotion)
                                        }
                                    }
                                    if bouncing {
                                        let e = now.timeIntervalSince(bounceStart)
                                        let s = 1 + 0.16 * sin(min(1, e / 0.5) * .pi) * (1 - min(1, e / 0.5))
                                        for index in bounceTargets.sorted() where island.items.indices.contains(index) {
                                            IslandPainter.drawItem(&c, island.items[index], layout: layout, scale: s)
                                        }
                                    }
                                }
                                .frame(width: canvasSize.width, height: canvasSize.height)
                                .allowsHitTesting(false)
                                .zIndex(IslandLayer.effects.z)
                            }
                            if lifeOn && tier != .far {
                                // Birds: their own layer, above everything on the island (never
                                // depth-sorted); far out they're too small to see and aren't drawn.
                                Canvas { c, _ in
                                    c.translateBy(x: -slide.width, y: -slide.height)
                                    IslandLife.birds(&c, layout: layout, sky: life.sky, visible: viewport, time: lifeTime)
                                }
                                .frame(width: canvasSize.width, height: canvasSize.height)
                                .allowsHitTesting(false)
                                .zIndex(IslandLayer.birds.z)
                            }
                            if basketsOn {
                                Canvas { c, _ in
                                    c.translateBy(x: -slide.width, y: -slide.height)
                                    PerfProbe.measure("front") {
                                        // Baskets go on top of everything, so they're always easy to see and tap.
                                        IslandLife.drawBaskets(&c, life: life, layout: layout, time: reduceMotion ? 0 : t,
                                                               visible: screen.insetBy(dx: -30, dy: -30))
                                    }
                                }
                                .frame(width: canvasSize.width, height: canvasSize.height)
                                .allowsHitTesting(false)
                                .zIndex(IslandLayer.baskets.z)
                            }
                        }
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                        .offset(slide)
                            if flight != nil {
                                // Collect All: produce flies from the island to a button on screen.
                                Canvas { c, _ in
                                    PerfProbe.measure("front") {
                                        if let flight {
                                            let target = CGPoint(x: collectTarget.midX - globalOrigin.x, y: collectTarget.midY - globalOrigin.y)
                                            _ = CollectFlightPlan.draw(&c, sprites: flight.sprites, elapsed: now.timeIntervalSince(flight.start),
                                                                       layout: layout, target: target)
                                        }
                                    }
                                }
                                .allowsHitTesting(false)
                                .zIndex(IslandLayer.baskets.z)
                            }
                            if let speaking, let c = characters.first(where: { $0.id == speaking.id }),
                               now.timeIntervalSince(speaking.since) < 7, let time = director.peek("c:\(c.id)") {
                                let p = c.position(at: time)
                                SpeechBubblePlacement(ground: layout.point(p.x, p.y), blockSize: blockSize) {
                                    SpeechBubble(name: c.name, line: c.line, content: CharacterJourneys.journey(id: c.id)) {
                                        self.speaking = nil
                                        onViewJourney?(c.id)
                                    }
                                }
                                .zIndex(IslandLayer.bubbles.z)
                            }
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .onAppear {
                viewSize = geo.size
                cameraInsets = insets
                globalOrigin = geo.frame(in: .global).origin
                // A saved zoom from a bigger island can't go past this one's limit.
                let limit = maxZoom(geo.size)
                if zoom > limit { zoom = limit; zoomStart = limit; pan = clamp(pan, size: geo.size); panStart = pan }
            }
            .onChange(of: settledPictureSize, initial: true) { _, size in
                if let size { blockPictureSize = size }
            }
            .task(id: blockRequest) {
                if let blockRequest { await prepareBlockPictures(blockRequest) }
            }
            .onChange(of: geo.size) { oldSize, size in
                reconcileCamera(from: oldSize, to: size)
                viewSize = size
                globalOrigin = geo.frame(in: .global).origin
            }
            .onChange(of: insets) { _, _ in reconcileCamera(from: viewSize, to: geo.size) }
            .onChange(of: geo.frame(in: .global).origin) { _, origin in globalOrigin = origin }
            .onChange(of: collectFlight?.id) { _, _ in
                if let collectFlight { startFlight(collectFlight, layout: layout, size: geo.size) }
            }
            .gesture(interactive ? dragGesture(layout: base, size: geo.size) : nil)
            .onChange(of: dragLive) { _, live in
                if !live, touchDown { dragCancelled() }
            }
            .gesture(zoomGesture(enabled: interactive && !gesturesLocked, size: geo.size))
            .highPriorityGesture(interactive && !gesturesLocked && WindowLayout.isWide(width: geo.size.width)
                                 ? TapGesture(count: 2).onEnded { resetWideCamera() } : nil)
            #if DEBUG
            .overlay(alignment: .topTrailing) {
                if showsFPS { FPSMeter().padding(.top, insets.top - 8).padding(.trailing, 12).allowsHitTesting(false) }
            }
            #endif
            .overlay(alignment: .bottomTrailing) {
                if interactive && !gesturesLocked && (showsControls ?? persistsCamera) && editing == nil && beat == nil && overrides.isEmpty {
                    controls(layout: base, size: geo.size)
                        .padding(.trailing, 14)
                        .padding(.bottom, insets.bottom + 6)
                }
            }
            .onChange(of: visit) { _, index in
                if let index, island.items.indices.contains(index) {
                    startVisit(island.items[index], index: index, size: geo.size)
                } else if let before = cameraBeforeVisit {
                    animateCamera(zoom: before.zoom, pan: before.pan, duration: 0.5)
                    cameraBeforeVisit = nil
                }
            }
            .onChange(of: selected.wrappedValue) { _, index in
                guard let index, island.items.indices.contains(index) else { return }
                // A building you step into is centred by the visit (one glide, not two racing), and
                // doesn't bounce: it would be drawn again over its neighbours mid-zoom.
                if visit != index {
                    centre(on: island.items[index], size: geo.size)
                    if !reduceMotion { startBounce([index]) }
                }
            }
            .onChange(of: focusBookID, initial: true) { _, bookID in
                guard let bookID else { return }
                let index = bookID == "library" ? island.index(of: .library)
                    : bookID == "psalms" ? (island.placeIndex(bookID) ?? island.index(of: .starter))
                    : island.placeIndex(bookID)
                guard let index,
                      island.items.indices.contains(index) else {
                    onFocusConsumed?()
                    return
                }
                let guidedLibrary = bookID == "library"
                centre(on: island.items[index], size: geo.size,
                       duration: guidedLibrary ? 1.7 : 0.45,
                       lock: guidedLibrary) {
                    reportLibraryBounds(layout: IslandLayout(island: island, size: geo.size, insets: insets, zoom: zoom).panned(pan))
                    onFocusConsumed?()
                }
            }
        }
        .onAppear {
            loadCamera()
            placeCharacter()
            #if DEBUG
            // "-autoPan" keeps the camera circling, for measuring frame rate while panning.
            // "-autoZoom" pinches in and out (1.6 s each way, about a point off centre) through the
            // same code as a real pinch, once per screen refresh, for measuring zoom.
            if ProcessInfo.processInfo.arguments.contains("-autoZoom") {
                Task {
                    try? await Task.sleep(for: .seconds(2))
                    while true {
                        let size = viewSize
                        let at = CGPoint(x: size.width * 0.4, y: size.height * 0.45)
                        for (from, to) in [(1.0, 3.0), (1.0, 1 / 3.0)] {
                            let start = CACurrentMediaTime()
                            while true {
                                let t = min(1, (CACurrentMediaTime() - start) / 1.6)
                                pinchChanged(magnification: from + (to - from) * t, at: at, size: size)
                                if t >= 1 { break }
                                await FrameTicker.shared.nextFrame()
                            }
                            pinchEnded(size: size)
                            try? await Task.sleep(for: .seconds(0.6))
                        }
                    }
                }
            }
            // "-autoZoomOut" pinches from close in (start with -islandZoom) all the way out once.
            if ProcessInfo.processInfo.arguments.contains("-autoZoomOut") {
                Task {
                    try? await Task.sleep(for: .seconds(2.5))
                    let size = viewSize
                    let at = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    let target = IslandLayout.minZoom / max(zoom, 1)
                    let start = CACurrentMediaTime()
                    while true {
                        let t = min(1, (CACurrentMediaTime() - start) / 1.2)
                        pinchChanged(magnification: 1 + (target - 1) * t, at: at, size: size)
                        if t >= 1 { break }
                        await FrameTicker.shared.nextFrame()
                    }
                    pinchEnded(size: size)
                    print("ZOOMOUT ended")
                }
            }
            if ProcessInfo.processInfo.arguments.contains("-autoPan") {
                Task {
                    // "-autoPanAfter 1.5" waits that long first (a first pan a moment after launch).
                    if let wait = OpenTiming.argument("-autoPanAfter").flatMap(Double.init) { try? await Task.sleep(for: .seconds(wait)) }
                    let start = Date.now
                    // Circles around where it started (`-islandPan` to start somewhere else).
                    let base = CGSize(width: pan.width - 160, height: pan.height)
                    // Counts as a moving camera, as a finger on the screen would.
                    gliding = true
                    while true {
                        let t = Date.now.timeIntervalSince(start)
                        pan = CGSize(width: base.width + cos(t * 0.8) * 160, height: base.height + sin(t * 0.8) * 220)
                        // Once per screen refresh, like a finger (a fixed sleep drifts against the display).
                        await FrameTicker.shared.nextFrame()
                    }
                }
            }
            #endif
        }
        .onChange(of: island.signature) { _, _ in placeCharacter() }
        .onChange(of: scenePhase) { _, phase in if phase != .active { saveCamera() } }
        .onDisappear { saveCamera() }
        // Nothing is rendered in the background while the camera moves (see `IslandRenderCache.interacting`).
        .onChange(of: cameraMoving, initial: true) { _, moving in IslandRenderCache.shared.interacting = moving }
        // When the island first appears: the whole-island overview (the last stand-in at any zoom),
        // then the pictures around the starting view, between frames, so the first pan is smooth.
        .task(id: island.signature) { await preload() }
        .task(id: reduceMotion) {
            guard !reduceMotion else { return }
            await wander()
        }
        .onChange(of: revealID) { _, _ in startReveal() }
        .onChange(of: editing != nil) { _, isEditing in
            if isEditing && (beat != nil || !overrides.isEmpty) { skipReveal() }
        }
        .overlay {
            // Tap anywhere to skip the moment.
            if beat != nil || !overrides.isEmpty {
                Color.clear.contentShape(Rectangle()).onTapGesture { skipReveal() }
                    .accessibilityLabel("Skip")
                    .accessibilityAddTraits(.isButton)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Your island")
        .accessibilityValue(island.items.isEmpty ? "Bare ground" :
            "\(island.items.count) \(island.items.count == 1 ? "thing" : "things") on it")
    }

    // MARK: Controls

    private func controls(layout: IslandLayout, size: CGSize) -> some View {
        VStack(spacing: 8) {
            controlButton("scope", label: "Find me") { findMe(layout: layout, size: size) }
        }
    }

    private func controlButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.primaryBrown)
                .frame(width: 44, height: 44)
                .background(Color.cream.opacity(0.94), in: Circle())
                .shadow(color: Color.primaryBrown.opacity(0.12), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// How long the move up to a building takes (position and zoom together, eased in and out).
    static let visitGlide = 0.7

    /// Recentres on your character, zooming in if far out.
    private func findMe(layout: IslandLayout, size: CGSize) {
        let newZoom = max(zoom, 2.6)
        animateCamera(zoom: newZoom, pan: IslandCamera.pan(toCentre: spot, island: island, size: size, insets: insets,
                                                           zoom: newZoom), duration: 0.5)
    }


    /// The camera is moving: a finger down, a pinch, or a glide.
    private var cameraMoving: Bool { touchDown || pinch != nil || gliding }

    /// Makes the whole-island overviews (the ground alone: a handful of pictures, the stand-in close in;
    /// then the ground with the buildings baked in, made in slices, the stand-in far out), then the
    /// ground and Places around the starting view (half a screen further each way), one picture per
    /// frame while the camera is still, never re-planning while pictures are still being made.
    private func preload() async {
        // Not built yet (signature 0): this runs again once it is (the task is keyed by the signature).
        guard island.signature != 0 else { return }
        guard !preloaded else { onLoaded?(); return }
        while viewSize == .zero { try? await Task.sleep(for: .seconds(0.05)) }
        let cache = IslandRenderCache.shared
        let everything = CGRect(x: -20_000, y: -20_000, width: 40_000, height: 40_000)
        let canvas = CGRect(origin: .zero, size: PanStep.canvasSize(viewSize))
        let around = canvas.insetBy(dx: -viewSize.width / 2, dy: -viewSize.height / 2)
        // First, under the loading clouds (nothing on screen to keep smooth, so up to 40 ms of each
        // frame): the whole-island overview (the ground alone), then every picture the first view needs.
        var overviewDone = false, viewDone = false
        while !Task.isCancelled, !(overviewDone && viewDone) {
            let end = CACurrentMediaTime() + 0.04
            while CACurrentMediaTime() < end, !(overviewDone && viewDone) {
                if !overviewDone {
                    overviewDone = cache.prewarm(island: island, size: viewSize, insets: insets, zoom: IslandRenderCache.overviewZoom,
                                                 pan: .zero, bake: false, viewport: everything, groundOnly: true)
                } else if cache.pendingCount > 0 {
                    cache.drainFor(seconds: end - CACurrentMediaTime())   // far-out chunks, made in slices
                } else {
                    viewDone = cache.prewarm(island: island, size: viewSize, insets: insets, zoom: zoom,
                                             pan: PanStep.drawPan(pan), bake: editing == nil, viewport: canvas)
                }
            }
            await FrameTicker.shared.nextFrame()
        }
        guard !Task.isCancelled else { return }
        onLoaded?()

        // Then, once it's showing, between frames and only while nothing moves: half a screen further
        // each way, and last the overview with the buildings baked in (far out it stands in whole, so
        // they needn't be drawn one by one meanwhile; it's never used under sharp buildings).
        var aroundDone = false, bakedOverviewDone = false
        while !Task.isCancelled, !(aroundDone && bakedOverviewDone) {
            if !cameraMoving, !holdsBackgroundWork, cache.pendingCount == 0 {
                PerfProbe.measure("preload") {
                    if !aroundDone {
                        aroundDone = cache.prewarm(island: island, size: viewSize, insets: insets, zoom: zoom,
                                                   pan: PanStep.drawPan(pan), bake: editing == nil, viewport: around)
                    } else {
                        bakedOverviewDone = cache.prewarm(island: island, size: viewSize, insets: insets, zoom: IslandRenderCache.overviewZoom,
                                                          pan: .zero, bake: true, viewport: everything)
                    }
                }
            }
            await FrameTicker.shared.nextFrame()
        }
        preloaded = true
    }

    /// Glides the camera to a new zoom and pan. Done frame by frame, because the island's
    /// drawing has the camera built in (SwiftUI can't interpolate a Canvas on its own).
    /// A new touch or camera move cancels a glide in progress.
    private func animateCamera(zoom toZoom: CGFloat, pan toPan: CGSize, duration: Double, easeOut: Bool = false, lock: Bool = false,
                               completion: (() -> Void)? = nil) {
        cameraGlide += 1
        cameraLocked = lock && !reduceMotion && duration > 0.05
        let token = cameraGlide
        let fromZoom = zoom, fromPan = pan
        zoomStart = toZoom
        panStart = toPan
        guard !reduceMotion, duration > 0.05 else { zoom = toZoom; pan = toPan; gliding = false; completion?(); return }
        let glide = CameraGlide(fromZoom: fromZoom, toZoom: toZoom, fromPan: fromPan, toPan: toPan,
                                start: CACurrentMediaTime(), duration: duration, easeOut: easeOut)
        gliding = true
        Task {
            // Once per screen refresh, from the clock: the camera is always exactly where the glide
            // says at that moment, however the frames fall (a fixed sleep drifted against the
            // display and juddered, worst on 120 Hz screens).
            while cameraGlide == token {
                let now = CACurrentMediaTime()
                let c = glide.camera(at: now)
                zoom = c.zoom
                pan = c.pan
                if glide.isDone(at: now) { break }
                await FrameTicker.shared.nextFrame()
            }
            if cameraGlide == token {
                cameraLocked = false
                gliding = false
                completion?()
            }
        }
    }

    // MARK: Camera persistence

    private enum Keys {
        static let zoom = "island.camera.zoom", panX = "island.camera.panX", panY = "island.camera.panY"
        // Legacy camera rotation storage is intentionally retained in UserDefaults but ignored.
        static let quarter = "island.camera.quarter"
    }

    private func loadCamera() {
        guard !cameraLoaded else { return }
        cameraLoaded = true
        if persistsCamera {
            let d = AppPreferences.defaults
            if d.object(forKey: Keys.zoom) != nil {
                zoom = min(Self.zoomCeiling, max(IslandLayout.minZoom, d.double(forKey: Keys.zoom)))
                pan = CGSize(width: d.double(forKey: Keys.panX), height: d.double(forKey: Keys.panY))
            } else if island.plots.count >= 3 {
                // First look at a big island: start a little closer, so buildings read clearly.
                zoom = min(2, 1 + CGFloat(island.plots.count) * 0.12)
            }
        }
        #if DEBUG
        // "-islandZoom 3" starts zoomed in.
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-islandZoom"), i + 1 < args.count, let z = Double(args[i + 1]) {
            zoom = min(Self.zoomCeiling, max(IslandLayout.minZoom, z)); pan = .zero
        }
        // "-islandPan 300,-200" starts panned (for checking the edges when zoomed in).
        if let i = args.firstIndex(of: "-islandPan"), i + 1 < args.count {
            let v = args[i + 1].split(separator: ",").compactMap { Double($0) }
            if v.count == 2 { pan = CGSize(width: v[0], height: v[1]) }
        }
        #endif
        zoomStart = zoom
        panStart = pan
    }

    /// Writes the camera (zoom and pan) for next launch. Only when the app leaves the
    /// foreground or the island goes away: every UserDefaults write makes the home screen
    /// recompute (its `@AppStorage`), which with a full Bible is a visible hitch mid-gesture.
    private func saveCamera() {
        guard persistsCamera, cameraLoaded else { return }
        let d = AppPreferences.defaults
        d.set(Double(zoomStart), forKey: Keys.zoom)
        d.set(Double(panStart.width), forKey: Keys.panX)
        d.set(Double(panStart.height), forKey: Keys.panY)
    }

    // MARK: Gestures

    private func reconcileCamera(from oldSize: CGSize, to size: CGSize) {
        defer { cameraInsets = insets }
        // Narrow-to-narrow changes keep the existing iPhone camera behaviour.
        guard WindowLayout.isWide(width: oldSize.width) || WindowLayout.isWide(width: size.width),
              let next = IslandCamera.resized(island: island, from: oldSize, to: size,
                                              oldInsets: cameraInsets, insets: insets, zoom: zoom, pan: pan) else { return }
        cancelCameraGestures()
        zoom = next.zoom
        zoomStart = next.zoom
        pan = clampPan(next.pan, zoom: next.zoom, size: size)
        panStart = pan
    }

    private func cancelCameraGestures() {
        endPlotDrag()
        cameraGlide += 1
        cameraLocked = false
        gliding = false
        isPanning = false
        touchDown = false
        pinch = nil
        pinched = false
        dragPan = DragPan()
        lastGroundTap = nil
    }

    private func resetWideCamera() {
        cancelCameraGestures()
        animateCamera(zoom: IslandLayout.minZoom, pan: .zero, duration: 0.35)
    }

    /// One drag gesture tells taps from pans: under 10pt of movement is a tap.
    private func dragGesture(layout: IslandLayout, size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($dragLive) { _, live, _ in live = true }
            .onChanged { value in
                // A tap-to-zoom move is playing: touches wait until it lands.
                if cameraLocked { return }
                // Fallback for a cancel that `dragLive` missed: a new start with the old touch still set.
                if touchDown, value.startLocation != dragStart { dragCancelled() }
                if !touchDown {
                    dragStart = value.startLocation
                    if gesturesLocked {
                        touchDown = true
                        dragPan = DragPan()
                        cameraGlide += 1
                        gliding = false
                    } else {
                        touchBegan(at: value.startLocation, layout: layout)
                    }
                }
                if gesturesLocked { return }
                // In edit mode, dragging a plot moves it (in whole tiles) instead of panning.
                if let drag = draggingPlot, let editing {
                    let g = layout.grid(CGPoint(x: value.location.x - pan.width, y: value.location.y - pan.height))
                    editing.onDrag(drag.key, Int((g.x - drag.start.x).rounded()), Int((g.y - drag.start.y).rounded()), false)
                    return
                }
                // While pinching, only the pinch moves the camera (about the fingers, and with a finger
                // left down after it); the drag waits until every finger has lifted.
                if pinch != nil || pinched { return }
                // 1:1 with the finger, from where it stopped being a tap.
                if let next = dragPan.pan(start: panStart, translation: value.translation) {
                    isPanning = true
                    pan = clamp(next, size: size)
                }
            }
            .onEnded { value in
                defer { pinched = false; touchDown = false; longPressed = false; draggingPlot = nil }
                if cameraLocked || !touchDown { return }
                if let drag = draggingPlot, let editing {
                    let g = layout.grid(CGPoint(x: value.location.x - pan.width, y: value.location.y - pan.height))
                    let moved = !TapClassifier.isTap(translation: value.translation)
                    editing.onDrag(drag.key, Int((g.x - drag.start.x).rounded()), Int((g.y - drag.start.y).rounded()), true)
                    if !moved { editing.onSelect(drag.key) }
                    return
                }
                if isPanning {
                    isPanning = false
                    // Keep gliding in the direction of the flick, starting at the finger's own speed.
                    let target = clamp(DragPan.glideTarget(from: pan, velocity: value.velocity), size: size)
                    if hypot(target.width - pan.width, target.height - pan.height) > 8 {
                        animateCamera(zoom: zoom, pan: target, duration: DragPan.glideDuration, easeOut: true)
                    } else {
                        panStart = pan
                    }
                } else if !pinched, !longPressed, TapClassifier.isTap(translation: value.translation) {
                    if let editing {
                        editing.onSelect(nil)
                    } else if let book = basket(at: value.location, layout: layout, fallbackOnly: false) {
                        onBasket?(book)
                    } else if onCrowd != nil, crowdTapped(value.location, layout: layout) {
                        onCrowd?()
                    } else if playerIsTapped(at: value.location, layout: layout) {
                        playerSelected.toggle()
                        speaking = nil
                    } else if let c = character(at: value.location, layout: layout, directOnly: true) {
                        playerSelected = false
                        speaking = (c.id, .now)
                    } else if let hit = IslandHitTester.directHit(point: value.location, layout: layout, pan: pan,
                                                                    items: island.items, plots: island.allPlots) {
                        playerSelected = false
                        speaking = nil
                        onTap?(hit)
                    } else {
                        switch fallbackTarget(at: value.location, layout: layout) {
                        case .basket(let book):
                            onBasket?(book)
                        case .character(let id):
                            speaking = (id, .now)
                        case .item(let index):
                            onTap?(index)
                        case nil:
                            playerSelected = false
                            speaking = nil
                            onTap?(nil)
                            groundTapped(at: value.location, size: size)
                        }
                    }
                }
            }
    }

    /// Double-tap empty ground to zoom in there (or back out when already close in).
    private func groundTapped(at point: CGPoint, size: CGSize) {
        // Wide windows use the canvas-wide double-tap reset above. iPhone keeps tap-to-zoom.
        guard !WindowLayout.isWide(width: size.width) else { return }
        defer { lastGroundTap = (.now, point) }
        guard let last = lastGroundTap, Date.now.timeIntervalSince(last.time) < 0.35,
              hypot(point.x - last.at.x, point.y - last.at.y) < 30 else { return }
        lastGroundTap = nil
        let limit = maxZoom(size)
        let newZoom: CGFloat = zoom >= limit * 0.85 ? IslandLayout.minZoom : min(limit, zoom * 1.8)
        // Keep the tapped spot under the finger (zoom scales about the free area's centre).
        let centre = CGPoint(x: insets.leading + (size.width - insets.leading - insets.trailing) / 2,
                             y: insets.top + (size.height - insets.top - insets.bottom) / 2)
        let k = newZoom / zoom
        let newPan = CGSize(width: point.x - centre.x - (point.x - pan.width - centre.x) * k,
                            height: point.y - centre.y - (point.y - pan.height - centre.y) * k)
        let target = newZoom == IslandLayout.minZoom ? .zero : clampPan(newPan, zoom: newZoom, size: size)
        animateCamera(zoom: newZoom, pan: target, duration: 0.35)
    }

    private static func peoplePositions(_ people: [IslandWorld.Figure], slide: CGSize) -> [Int] {
        people.flatMap { person in
            let x = (person.feet.x - slide.width) * 8
            let y = (person.feet.y - slide.height) * 8
            return [Int(x.rounded()), Int(y.rounded())]
        }
    }

    private func orderedFigures(_ blocks: [BlockFigure], villagers: [LifeDirector.Shown], u: CGFloat) -> [IslandWorld.Figure] {
        var figures = blocks.map(\.figure)
        figures.reserveCapacity(blocks.count + villagers.count)
        for villager in villagers {
            let rect = life.figureRect(villager, u: u, reduceMotion: reduceMotion)
            figures.append(IslandWorld.Figure(id: villager.id, feet: villager.point, rect: rect))
        }
        figures.sort { $0.feet.y < $1.feet.y }
        return figures
    }

    private func drawPeople(_ c: inout GraphicsContext, people: [IslandWorld.Figure],
                            blocks: [String: BlockFigure], villagers: [String: LifeDirector.Shown],
                            over: [[Int]], nearItems: [(item: Island.Item, bounds: CGRect)],
                            layout: IslandLayout, blockSize: CGFloat, villagerSize: VillagerPictures.Size,
                            zooming: Bool) {
        for (k, person) in people.enumerated() {
            PerfProbe.measure("figures") {
                if let block = blocks[person.id] {
                    var g = c
                    g.opacity = block.opacity
                    block.frame.draw(in: g, at: person.feet, blockSize: blockSize)
                } else if let shown = villagers[person.id] {
                    IslandLife.drawFigure(&c, shown, life: life, layout: layout,
                                          size: villagerSize, reduceMotion: reduceMotion)
                }
            }
            // The island in front of them, over them, inside their rect only.
            if !over[k].isEmpty {
                PerfProbe.measure("pieces.front") {
                    var g = c
                    let clip = blocks[person.id] == nil
                        ? person.rect.insetBy(dx: -1, dy: -1) : person.rect
                    g.clip(to: Path(clip))
                    for i in over[k] {
                        // Mid-zoom, drawn directly rather than rendering a new picture each step.
                        if nearItems[i].item.source.bookID.map(SceneSystem.isSceneBook) == true {
                            let item = nearItems[i].item
                            let sceneDepth = IslandWorld.sceneDepth(for: person.feet, item: item, layout: layout)
                            let itemOrigin = layout.point(item.gx, item.gy)
                            let localPersonRect = clip.offsetBy(dx: -itemOrigin.x, dy: -itemOrigin.y)
                            IslandRenderCache.shared.drawItem(&g, item, layout: layout,
                                                              sceneLayer: .front(sceneDepth, localPersonRect))
                        } else if zooming {
                            IslandPainter.drawItem(&g, nearItems[i].item, layout: layout)
                        } else {
                            IslandRenderCache.shared.drawItem(&g, nearItems[i].item, layout: layout)
                        }
                    }
                }
            }
        }
    }

    private struct BlockFigure {
        let figure: IslandWorld.Figure
        let pose: BlockPeoplePictures.Pose
        let frame: BlockPeoplePictures.Frame
        let opacity: Double
    }

    private func playerPose(at time: TimeInterval) -> BlockPeoplePictures.Pose {
        .island(facing: walkFacing, time: time, moving: walking, reduceMotion: reduceMotion)
    }

    private func prepareBlockPictures(_ request: BlockPeoplePictures.Request) async {
        let now = Date.now
        var facings: [String: VillagerFacing] = [:]
        for character in characters {
            let time = director.peek("c:" + character.id) ?? 0
            facings[character.characterId] = character.pose(at: time, talking: isTalking(character.id, at: now),
                                                           reduceMotion: reduceMotion).facing
        }
        let facing = playerPose(at: now.timeIntervalSinceReferenceDate).facing
        await blockPictures.prepare(request, playerFacing: facing, characterFacings: facings)
    }

    private func blockFigures(at feet: CGPoint, shown: [String: LifeDirector.Shown], time: TimeInterval, now: Date,
                              blockSize: CGFloat, size: BlockPeoplePictures.Size) -> [BlockFigure] {
        func figure(_ person: BlockPeoplePictures.Person, id: String, pose: BlockPeoplePictures.Pose,
                    point: CGPoint, opacity: Double) -> BlockFigure? {
            guard let picture = blockPictures.frame(for: person, pose: pose, size: size) else { return nil }
            let bounds = picture.figureRect(at: point, blockSize: blockSize)
            return BlockFigure(figure: IslandWorld.Figure(id: id, feet: point, rect: bounds),
                               pose: pose, frame: picture, opacity: opacity)
        }

        var figures: [BlockFigure] = []
        if let player = figure(.player(avatar.config), id: "me", pose: playerPose(at: time), point: feet, opacity: 1) {
            figures.append(player)
        }
        for character in characters {
            guard let shown = shown[character.id] else { continue }
            let pose = character.pose(at: shown.time, talking: isTalking(character.id, at: now), reduceMotion: reduceMotion)
            if let block = figure(.character(character.characterId), id: shown.id, pose: pose,
                                  point: shown.point, opacity: shown.opacity) {
                figures.append(block)
            }
        }
        return figures
    }

    private func isTalking(_ id: String, at now: Date) -> Bool {
        speaking.map { $0.id == id && now.timeIntervalSince($0.since) < 7 } ?? false
    }

    /// The Bible characters showing this frame, by character id.
    private static func characterMap(_ shown: [LifeDirector.Shown]) -> [String: LifeDirector.Shown] {
        var out: [String: LifeDirector.Shown] = [:]
        for f in shown where f.id.hasPrefix("c:") && out[String(f.id.dropFirst(2))] == nil { out[String(f.id.dropFirst(2))] = f }
        return out
    }

    /// Bible characters for the level of detail (ids "c:<id>"); each stands still while talking.
    private func characterFigures(layout: IslandLayout, blockSize: CGFloat, now: Date) -> [LifeDirector.Figure] {
        characters.map { c in
            let a = layout.point(c.home.x - c.radius, c.home.y - c.radius), b = layout.point(c.home.x + c.radius, c.home.y + c.radius)
            let l = layout.point(c.home.x - c.radius, c.home.y + c.radius), r = layout.point(c.home.x + c.radius, c.home.y - c.radius)
            let home = CGRect(x: l.x - 50 * blockSize, y: a.y - 84 * blockSize,
                              width: r.x - l.x + 100 * blockSize, height: b.y - a.y + 100 * blockSize)
            let talking = isTalking(c.id, at: now)
            return LifeDirector.Figure(id: "c:\(c.id)", home: home,
                                       position: { t in let g = c.position(at: t); return layout.point(g.x, g.y) }, frozen: talking)
        }
    }

    /// Collect All: the baskets on screen fly into the button (nearest first); the rest were
    /// simply collected. With Reduce Motion nothing flies.
    private func startFlight(_ f: CollectFlight, layout: IslandLayout, size: CGSize) {
        let view = CGRect(origin: .zero, size: size)
        let target = CGPoint(x: collectTarget.midX - globalOrigin.x, y: collectTarget.midY - globalOrigin.y)
        var onScreen: [(grid: CGPoint, kind: ProduceKind, count: Int, distance: CGFloat)] = []
        for e in f.entries {
            guard let index = island.placeIndex(e.bookID) else { continue }
            let item = island.items[index]
            let s = IslandLife.basketPoint(layout.point(item.gx, item.gy), u: layout.u, time: 0)
            guard view.contains(s) else { continue }
            onScreen.append((CGPoint(x: item.gx, y: item.gy), e.kind, e.amount, hypot(s.x - target.x, s.y - target.y)))
        }
        let sprites = reduceMotion ? [] : CollectFlightPlan.sprites(onScreen.sorted { $0.distance < $1.distance }.map { ($0.grid, $0.kind, $0.count) })
        guard !sprites.isEmpty else { onCollectLanded?(); return }
        let start = Date.now
        flight = (sprites, start)
        Task {
            try? await Task.sleep(for: .seconds(CollectFlightPlan.length(sprites)))
            if flight?.start == start { flight = nil }
            onCollectLanded?()
        }
    }

    /// The basket under a tap, if any (generous target).
    private func basket(at location: CGPoint, layout: IslandLayout, fallbackOnly: Bool = false) -> String? {
        guard layout.u >= IslandLife.minimumBasketU else { return nil }
        let p = CGPoint(x: location.x - pan.width, y: location.y - pan.height)
        let t = Date.now.timeIntervalSinceReferenceDate
        let radius = fallbackOnly ? max(24, 18 * layout.u) : 18 * layout.u
        return life.baskets.first { b in
            let s = IslandLife.basketPoint(layout.point(b.point.x, b.point.y), u: layout.u, time: t)
            return hypot(s.x - p.x, s.y - p.y) < radius
        }?.bookID
    }

    /// A tap on the plaza's crowd.
    private func crowdTapped(_ location: CGPoint, layout: IslandLayout) -> Bool {
        guard life.villagers.contains(where: { $0.id.hasPrefix("crowd") }) else { return false }
        let g = layout.grid(CGPoint(x: location.x - pan.width, y: location.y - pan.height))
        let plaza = island.starterPlot.rect
        return plaza.insetBy(dx: -0.2, dy: -0.2).contains(g)
    }

    static func personTapRect(at feet: CGPoint, blockSize: CGFloat) -> CGRect {
        CGRect(x: feet.x - 26 * blockSize, y: feet.y - 76 * blockSize,
               width: 52 * blockSize, height: 86 * blockSize)
    }

    static func playerNamePoint(feet: CGPoint, slide: CGSize, blockSize: CGFloat) -> CGPoint {
        // The figure already includes the camera pan. The stack adds the slide after layout.
        CGPoint(x: feet.x - slide.width, y: feet.y - slide.height - 80 * blockSize - 12)
    }

    private func characterCandidates(layout: IslandLayout) -> [HitCandidate<String>] {
        let blockSize = BlockPeoplePictures.blockSize(layout.u)
        return characters.compactMap { c -> HitCandidate<String>? in
            guard let time = director.peek("c:\(c.id)"), director.opacity("c:\(c.id)") > 0.5 else { return nil }
            let g = c.position(at: time)
            let feet = layout.point(g.x, g.y)
            return HitCandidate(id: c.id, depth: feet.y, onGround: false,
                                bounds: Self.personTapRect(at: feet, blockSize: blockSize))
        }
    }

    private func playerIsTapped(at location: CGPoint, layout: IslandLayout) -> Bool {
        let p = CGPoint(x: location.x - pan.width, y: location.y - pan.height)
        let player = position(at: .now)
        let feet = layout.point(player.x, player.y)
        return Self.personTapRect(at: feet, blockSize: BlockPeoplePictures.blockSize(layout.u)).contains(p)
    }

    /// The character under a tap, if any (44pt minimum target).
    private func character(at location: CGPoint, layout: IslandLayout, directOnly: Bool) -> IslandCharacter? {
        let p = CGPoint(x: location.x - pan.width, y: location.y - pan.height)
        let candidates = characterCandidates(layout: layout)
        let id = directOnly
            ? HitPicker.direct(p, from: candidates)
            : HitPicker.nearestFallback(p, from: candidates, minimumTarget: IslandHitTester.minimumTarget)
        return id.flatMap { id in characters.first { $0.id == id } }
    }

    private nonisolated enum TapFallback: Hashable {
        case basket(String)
        case character(String)
        case item(Int)
    }

    private func fallbackTarget(at location: CGPoint, layout: IslandLayout) -> TapFallback? {
        let p = CGPoint(x: location.x - pan.width, y: location.y - pan.height)
        let t = Date.now.timeIntervalSinceReferenceDate
        let basketCandidates = life.baskets.map { basket in
            let center = IslandLife.basketPoint(layout.point(basket.point.x, basket.point.y), u: layout.u, time: t)
            let size = max(48, 36 * layout.u)
            return HitCandidate(id: TapFallback.basket(basket.bookID), depth: 0, onGround: false,
                                bounds: CGRect(x: center.x - size / 2, y: center.y - size / 2,
                                               width: size, height: size))
        }
        let characterCandidates = characterCandidates(layout: layout).map {
            HitCandidate(id: TapFallback.character($0.id), depth: $0.depth, onGround: false, bounds: $0.bounds)
        }
        let itemCandidates = IslandHitTester.candidates(at: p, layout: layout, items: island.items, plots: island.allPlots).map {
            HitCandidate(id: TapFallback.item($0.id), depth: $0.depth, onGround: false,
                         bounds: $0.bounds, art: $0.art, allowsFallback: $0.allowsFallback)
        }
        let all = basketCandidates + characterCandidates + itemCandidates
        return HitPicker.nearestFallback(p, from: all, minimumTarget: IslandHitTester.minimumTarget)
    }

    /// The system cancelled the drag (`onEnded` never ran): clear what the touch left behind.
    private func dragCancelled() {
        touchDown = false
        isPanning = false
        pinched = pinch != nil
        longPressed = false
        endPlotDrag()
    }

    /// Ends a held plot drag without moving it. A drag with no offset puts the plot back where it
    /// started, clears the drag's base and drops its unused undo step (HomeView's `editDrag`).
    private func endPlotDrag() {
        guard let drag = draggingPlot else { return }
        editing?.onDrag(drag.key, 0, 0, true)
        draggingPlot = nil
    }

    /// A finger went down: in edit mode, grab the plot under it; otherwise watch for a long press.
    private func touchBegan(at location: CGPoint, layout: IslandLayout) {
        touchDown = true
        dragPan = DragPan()
        if zoom != zoomStart || pan != panStart { zoomStart = zoom; panStart = pan }
        cameraGlide += 1
        gliding = false
        touchID += 1
        let id = touchID
        let p = CGPoint(x: location.x - pan.width, y: location.y - pan.height)
        let g = layout.grid(p)
        if editing != nil {
            // Mid-pinch, the fingers move the camera, never a plot.
            guard pinch == nil else { return }
            // The plot under the finger, or the one whose building was touched.
            let hitKey = IslandHitTester.hit(point: location, layout: layout, pan: pan, items: island.items, plots: island.allPlots)
                .flatMap { island.items[$0].plotKey }
            let plots = island.allPlots
            if let key = hitKey ?? plots.first(where: { CGRect(x: $0.x, y: $0.y, width: $0.size, height: $0.size).contains(g) })?.bookID {
                draggingPlot = (key, g)
            }
            return
        }
        guard let onLongPress else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(500))
            guard touchDown, touchID == id, !isPanning, !pinched, pinch == nil,
                  let index = IslandHitTester.hit(point: location, layout: layout, pan: pan, items: island.items, plots: island.allPlots),
                  island.items[index].plotKey != nil else { return }
            longPressed = true
            onLongPress(index)
        }
    }

    /// The furthest in you can zoom on this island, at this size.
    private func maxZoom(_ size: CGSize) -> CGFloat { IslandLayout.maxZoom(island: island, size: size, insets: insets) }

    /// Saved zooms are trusted only up to this before the view's size is known.
    static let zoomCeiling: CGFloat = 80

    /// Pinch to zoom about the point between your fingers, which also moves the island with them.
    /// Past either limit it gives a little (rubber-band), then eases back when you let go.
    private func zoomGesture(enabled: Bool, size: CGSize) -> IslandPinchGesture {
        IslandPinchGesture(isEnabled: enabled,
                           onChange: { scale, location, touches in
                               pinchChanged(magnification: scale, at: location, touches: touches, size: size)
                           },
                           onEnd: { pinchEnded(size: size) })
    }

    /// A pinch moved: zoom about the point between the fingers, and follow it as it moves.
    private func pinchChanged(magnification: CGFloat, at location: CGPoint, touches: Int = 2, size: CGSize) {
        if cameraLocked { return }
        pinched = true
        if pinch == nil {
            // A plot held when the pinch began goes back: the pinch moves the camera instead.
            endPlotDrag()
            cameraGlide += 1
            gliding = false
            isPanning = false
            pinch = PinchPan(zoom: zoom, pan: pan, at: location, scale: magnification, touches: touches)
        }
        guard var next = pinch else { return }
        // Smoothed (a wobbling finger doesn't twitch the island), with the pan that keeps the spot
        // under the fingers between them. Nothing else moves the camera meanwhile; it's kept inside
        // its limits once the last finger lifts.
        let camera = next.update(scale: magnification, at: location, touches: touches, zoom: zoom, pan: pan,
                                 maxZoom: maxZoom(size), centre: freeCentre(size))
        pinch = next
        zoom = camera.zoom
        pan = camera.pan
    }


    /// The pinch ended (the last finger lifted, or it was cancelled): settle inside the limits.
    private func pinchEnded(size: CGSize) {
        defer {
            pinch = nil
            // No drag still under way (its finger lifted first, or it was cancelled): nothing else
            // would clear this, and the next drag must pan. Otherwise the drag's own end clears it,
            // so lifting that finger isn't taken as a tap.
            if !touchDown { pinched = false }
        }
        guard let current = pinch else { return }
        let limit = maxZoom(size)
        let settled = min(limit, max(IslandLayout.minZoom, zoom))
        if settled != zoom {
            // Ease back inside the limit, about where the fingers were last.
            let target = clampPan(current.released(zoom: zoom, pan: pan, settled: settled, centre: freeCentre(size)), zoom: settled, size: size)
            animateCamera(zoom: settled, pan: settled == IslandLayout.minZoom ? clampPan(target, zoom: settled, size: size) : target,
                          duration: 0.35, easeOut: true)
        } else {
            let clamped = clamp(pan, size: size)
            if clamped != pan { animateCamera(zoom: zoom, pan: clamped, duration: 0.3, easeOut: true) } else { zoomStart = zoom; panStart = pan }
        }
    }

    /// The middle of the free area (zoom scales about it).
    private func freeCentre(_ size: CGSize) -> CGPoint {
        CGPoint(x: insets.leading + (size.width - insets.leading - insets.trailing) / 2,
                y: insets.top + (size.height - insets.top - insets.bottom) / 2)
    }

    /// The pan that keeps `anchor` (a point on screen) over the same spot of the island when
    /// zooming from `from` to `toZoom`.
    static func panKeeping(_ anchor: CGPoint, from: (zoom: CGFloat, pan: CGSize), toZoom z: CGFloat, centre: CGPoint) -> CGSize {
        let k = z / from.zoom
        return CGSize(width: anchor.x - centre.x - (anchor.x - from.pan.width - centre.x) * k,
                      height: anchor.y - centre.y - (anchor.y - from.pan.height - centre.y) * k)
    }

    /// Past a limit, zoom gives only a little (and less the further you push).
    static func rubberBand(_ z: CGFloat, min lo: CGFloat, max hi: CGFloat) -> CGFloat {
        if z > hi { return hi * pow(z / hi, 0.25) }
        if z < lo { return lo * pow(z / lo, 0.25) }
        return z
    }

    /// Keeps the island on screen however far you zoom.
    private func clamp(_ p: CGSize, size: CGSize) -> CGSize { clampPan(p, zoom: zoom, size: size) }

    private func clampPan(_ p: CGSize, zoom: CGFloat, size: CGSize, slack: CGFloat = 0) -> CGSize {
        let z = max(1, zoom)
        // Always far enough to centre any Place (tapping one, Find me, a reveal) in the fixed view.
        let reach = IslandCamera.reach(island: island, size: size, insets: insets, zoom: z)
        let maxX = max((z - 1) * size.width / 2 + size.width * 0.25, reach.width) + slack
        let maxY = max((z - 1) * size.height / 2 + size.height * 0.25, reach.height) + slack
        return CGSize(width: min(maxX, max(-maxX, p.width)), height: min(maxY, max(-maxY, p.height)))
    }

    /// Centres a selected item in the visible area. The first-journey Library gets a
    /// deliberately wider overview so its complete drawing remains visible with surrounding land.
    private func centre(on item: Island.Item, size: CGSize, duration: Double = 0.45, lock: Bool = false,
                           completion: (() -> Void)? = nil) {
        let target = IslandCamera.freeCentre(size: size, insets: insets)
        let targetZoom: CGFloat
        let targetGrid: CGPoint

        if item.kind == .library {
            let overview = IslandLayout(island: island, size: size, insets: insets, zoom: 1)
            let bounds = IslandPainter.drawnBounds(of: item, layout: overview)
            let available = CGSize(width: max(1, size.width - insets.leading - insets.trailing),
                                   height: max(1, size.height - insets.top - insets.bottom))
            let widthZoom = available.width * 0.55 / max(1, bounds.width)
            let heightZoom = available.height * 0.55 / max(1, bounds.height)
            let limit = maxZoom(size)
            targetZoom = min(limit, max(IslandLayout.minZoom, min(widthZoom, heightZoom)))
            let zoomedLayout = IslandLayout(island: island, size: size, insets: insets, zoom: targetZoom)
            let drawnBounds = IslandPainter.drawnBounds(of: item, layout: zoomedLayout)
            let drawnCentre = CGPoint(x: drawnBounds.midX, y: drawnBounds.midY)
            targetGrid = zoomedLayout.grid(drawnCentre)
        } else {
            targetZoom = zoom
            targetGrid = IslandCamera.focus(of: item, in: island)
        }

        let targetPan = IslandCamera.pan(toCentre: targetGrid, island: island, size: size,
                                         insets: insets, zoom: targetZoom, target: target)
        animateCamera(zoom: targetZoom, pan: targetPan, duration: duration, lock: lock, completion: completion)
    }

    private func reportLibraryBounds(layout: IslandLayout) {
        guard let index = island.index(of: .library), island.items.indices.contains(index) else { return }
        let bounds = IslandPainter.drawnBounds(of: island.items[index], layout: layout)
        guard bounds.origin.x.isFinite, bounds.origin.y.isFinite, bounds.width.isFinite, bounds.height.isFinite,
              bounds.width >= 0, bounds.height >= 0 else { return }
        guard lastLibraryBounds.isNull || abs(bounds.midX - lastLibraryBounds.midX) > 1 ||
                abs(bounds.midY - lastLibraryBounds.midY) > 1 ||
                abs(bounds.width - lastLibraryBounds.width) > 1 ||
                abs(bounds.height - lastLibraryBounds.height) > 1 else { return }
        lastLibraryBounds = bounds
        onLibraryBounds?(bounds)
    }

    private func startBounce(_ targets: Set<Int>, duration: Double = 0.55) {
        bounceTargets = targets
        bounceStart = .now
        bouncing = true
        Task {
            try? await Task.sleep(for: .seconds(duration))
            bouncing = false
        }
    }

    /// Edit mode: a faint tile grid, and each plot outlined (green when picked and free,
    /// red where it would overlap another).
    static func drawEditGrid(_ c: inout GraphicsContext, island: Island, layout: IslandLayout,
                              editing: IslandEditing, draggedKey: String?) {
        let grid = Path { p in
            for t in island.tiles {
                p.addLines([layout.point(CGFloat(t.x), CGFloat(t.y)), layout.point(CGFloat(t.x + 1), CGFloat(t.y)),
                            layout.point(CGFloat(t.x + 1), CGFloat(t.y + 1)), layout.point(CGFloat(t.x), CGFloat(t.y + 1))])
                p.closeSubpath()
            }
        }
        c.stroke(grid, with: .color(Color.primaryBrown.opacity(0.12)), lineWidth: 0.6)
        let sizes = island.allPlots.reduce(into: [String: Int]()) { result, plot in
            result[plot.bookID] = plot.size
        }
        let draggedPlaceIsTooFar = draggedKey.flatMap { key in
            IslandCoreGap.gap(for: key, in: editing.placements, sizes: sizes).map { $0 > 5 }
        } ?? false
        for plot in island.allPlots {
            let x0 = CGFloat(plot.x), y0 = CGFloat(plot.y), x1 = x0 + CGFloat(plot.size), y1 = y0 + CGFloat(plot.size)
            let outline = Path { $0.addLines([layout.point(x0, y0), layout.point(x1, y0), layout.point(x1, y1), layout.point(x0, y1)]); $0.closeSubpath() }
            if island.conflicts.contains(plot.bookID) || (draggedPlaceIsTooFar && draggedKey == plot.bookID) {
                c.fill(outline, with: .color(Color.red.opacity(0.22)))
                c.stroke(outline, with: .color(Color.red.opacity(0.8)), lineWidth: 2)
            } else if editing.selected == plot.bookID {
                c.fill(outline, with: .color(Color.green.opacity(0.16)))
                c.stroke(outline, with: .color(Color(hex: "#5E8C4A")), lineWidth: 2)
            } else {
                c.stroke(outline, with: .color(Color.primaryBrown.opacity(0.35)), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            }
        }
    }

    /// Extras in edit mode: a ring under each, green when picked, red where it can't go.
    static func drawExtraRings(_ c: inout GraphicsContext, island: Island, layout: IslandLayout, editing: IslandEditing) {
        for item in island.items {
            guard case .extra(let id) = item.source else { continue }
            let key = "extra:\(id)"
            let base = layout.point(item.gx, item.gy)
            let w = layout.scale * 0.9
            let ring = Path(ellipseIn: CGRect(x: base.x - w / 2, y: base.y - w * 0.22, width: w, height: w * 0.44))
            if island.conflicts.contains(key) {
                c.fill(ring, with: .color(Color.red.opacity(0.22))); c.stroke(ring, with: .color(Color.red.opacity(0.8)), lineWidth: 2)
            } else if editing.selected == key {
                c.fill(ring, with: .color(Color.green.opacity(0.16))); c.stroke(ring, with: .color(Color(hex: "#5E8C4A")), lineWidth: 2)
            } else {
                c.stroke(ring, with: .color(Color.primaryBrown.opacity(0.35)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
        }
    }

    /// Ground pictures, each a stand-in only inside the gap it fills.
    static func drawGround(_ c: inout GraphicsContext, _ ground: [(image: CGImage, rect: CGRect, clip: CGRect?)]) {
        for g in ground {
            if let clip = g.clip {
                var inside = c
                inside.clip(to: Path(clip))
                inside.draw(Image(decorative: g.image, scale: 1), in: g.rect)
            } else {
                c.draw(Image(decorative: g.image, scale: 1), in: g.rect)
            }
        }
    }

    static func drawHighlight(_ c: inout GraphicsContext, _ item: Island.Item, layout: IslandLayout) {
        c.fill(Path(ellipseIn: highlightRect(item, layout: layout)), with: .color(Color.wheat.opacity(0.55)))
    }

    /// The selection ring: an ellipse on the ground around the item's base.
    static func highlightRect(_ item: Island.Item, layout: IslandLayout) -> CGRect {
        let base = layout.point(item.gx, item.gy)
        let w = max(item.footprint.width, 0.5) * layout.scale * 2.2
        return CGRect(x: base.x - w / 2, y: base.y - w * 0.22, width: w, height: w * 0.44)
    }

    /// The things that stand over the selection ring (the selected building and its neighbours),
    /// back to front: drawn again over it, inside the ring only, when the buildings are baked into
    /// the ground below it (far out), so the ring stays on the ground under them.
    static func itemsOverRing(_ item: Island.Item, ordered: [Island.Item], layout: IslandLayout) -> [Island.Item] {
        let ring = highlightRect(item, layout: layout)
        return ordered.filter { IslandWorld.pictureRect($0, layout: layout).intersects(ring) }
    }

    #if DEBUG
    /// `-showHitBoxes`: Place plots in blue, art rectangles in red, and fallbacks in grey.
    static let showHitBoxes = ProcessInfo.processInfo.arguments.contains("-showHitBoxes")

    static func drawHitBoxes(_ c: inout GraphicsContext, island: Island, layout: IslandLayout) {
        for item in island.items {
            let bounds = IslandPainter.drawnBounds(of: item, layout: layout)
            if !item.source.isPlace {
                c.stroke(Path(HitPicker.expanded(bounds, to: IslandHitTester.minimumTarget)),
                         with: .color(.gray.opacity(0.5)), lineWidth: 1)
            }
            c.stroke(Path(bounds), with: .color(.red), lineWidth: 1)
            if let bookID = item.source.bookID, let plot = island.allPlots.first(where: { $0.bookID == bookID }) {
                let f = plot.rect
                var ground = Path()
                ground.move(to: layout.point(f.minX, f.minY))
                ground.addLine(to: layout.point(f.maxX, f.minY))
                ground.addLine(to: layout.point(f.maxX, f.maxY))
                ground.addLine(to: layout.point(f.minX, f.maxY))
                ground.closeSubpath()
                c.stroke(ground, with: .color(.blue), lineWidth: 1)
            } else {
                let f = item.footprint
                var ground = Path()
                ground.move(to: layout.point(f.minX, f.minY))
                ground.addLine(to: layout.point(f.maxX, f.minY))
                ground.addLine(to: layout.point(f.maxX, f.maxY))
                ground.addLine(to: layout.point(f.minX, f.maxY))
                ground.closeSubpath()
                c.stroke(ground, with: .color(.blue), lineWidth: 1)
            }
        }
    }
    #endif

    private static func overshoot(_ t: Double) -> CGFloat {
        let c1 = 1.7, c3 = c1 + 1
        return CGFloat(1 + c3 * pow(t - 1, 3) + c1 * pow(t - 1, 2))
    }

    // MARK: Walking

    /// Start somewhere sensible: the starting square.
    private func placeCharacter() {
        let currentTile = Island.Tile(x: Int(floor(spot.x)), y: Int(floor(spot.y)))
        let starter = island.starterPlot.rect
        if island.hasFilledStarter && starter.contains(spot) {
            let edge = island.tiles.filter { tile in
                let point = CGPoint(x: CGFloat(tile.x) + 0.5, y: CGFloat(tile.y) + 0.5)
                let beside = tile.x == Int(starter.minX) - 1 || tile.x == Int(starter.maxX)
                    || tile.y == Int(starter.minY) - 1 || tile.y == Int(starter.maxY)
                return beside && !starter.contains(point) && island.isOpenLand(tile)
            }.min { hypot(CGFloat($0.x) + 0.5 - spot.x, CGFloat($0.y) + 0.5 - spot.y)
                < hypot(CGFloat($1.x) + 0.5 - spot.x, CGFloat($1.y) + 0.5 - spot.y) }
            if let edge {
                walking = false
                walkToken += 1
                spot = CGPoint(x: Double(edge.x) + 0.5, y: Double(edge.y) + 0.5)
                walkFrom = spot
                return
            }
        }
        guard !island.tiles.contains(currentTile) else { return }
        let tile = island.tiles.first { !island.hasFilledStarter || !starter.contains(CGPoint(x: CGFloat($0.x) + 0.5, y: CGFloat($0.y) + 0.5)) }
        guard let tile else { return }
        spot = CGPoint(x: Double(tile.x) + 0.5, y: Double(tile.y) + 0.5)
        walkFrom = spot
    }

    private func position(at date: Date) -> CGPoint {
        guard walking, walkDuration > 0 else { return spot }
        let t = min(1, max(0, date.timeIntervalSince(walkStart) / walkDuration))
        let e = t * t * (3 - 2 * t)
        return CGPoint(x: walkFrom.x + (spot.x - walkFrom.x) * e, y: walkFrom.y + (spot.y - walkFrom.y) * e)
    }

    /// Stroll to a nearby spot on the island, pause, repeat.
    private func wander() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(Double.random(in: 1.2...3.5)))
            guard !Task.isCancelled else { return }
            let starter = island.starterPlot.rect
            let nearby = island.tiles.filter {
                hypot(Double($0.x) + 0.5 - spot.x, Double($0.y) + 0.5 - spot.y) < 2.6
                    && (!island.hasFilledStarter || !starter.contains(CGPoint(x: Double($0.x) + 0.5, y: Double($0.y) + 0.5)))
            }
            guard let tile = nearby.randomElement() else { continue }
            let target = CGPoint(x: Double(tile.x) + Double.random(in: 0.2...0.8), y: Double(tile.y) + Double.random(in: 0.2...0.8))
            guard visit == nil else { continue } // stay at the door while visiting
            // Far out you're a few pixels tall: no strolling (it would keep the people layer redrawing
            // every frame for nothing). Zoom in and you carry on.
            guard !director.isIdleFarOut else { continue }
            await walk(to: target)
        }
    }

    /// Walks the character to a grid point at a stroll.
    private func walk(to target: CGPoint, speed: Double = 0.55, maxDuration: Double = 30) async {
        guard !island.hasFilledStarter || !StarterTileRules.walkCrossesStarter(from: position(at: .now),
                                                                                to: target,
                                                                                rect: island.starterPlot.rect) else { return }
        let distance = hypot(target.x - spot.x, target.y - spot.y)
        guard distance > 0.3 else { return }
        walkToken += 1
        let token = walkToken
        walkFrom = position(at: .now)
        walkFacing = VillagerFacing(dx: target.x - walkFrom.x, dy: target.y - walkFrom.y)
        walkDuration = min(maxDuration, max(0.8, distance / speed))
        walkStart = .now
        spot = target
        walking = true
        try? await Task.sleep(for: .seconds(walkDuration))
        if walkToken == token { walking = false }
    }

    private func pathCrossesStarter(from: CGPoint, to: CGPoint) -> Bool {
        island.hasFilledStarter && StarterTileRules.walkCrossesStarter(from: from, to: to,
                                                                        rect: island.starterPlot.rect)
    }

    /// Walks to a building's door (just in front of it) while easing the camera in.
    private func startVisit(_ item: Island.Item, index: Int, size: CGSize) {
        speaking = nil
        if cameraBeforeVisit == nil { cameraBeforeVisit = (zoom, pan) }
        // Just in front of its door (bigger buildings, like the Library, have the door further out).
        let out = max(0.62, item.footprint.width / 2 + 0.15)
        let door = CGPoint(x: item.gx + out, y: item.gy + out)
        // Right up to it: its Place fills most of the screen's width, centred, in one smooth eased
        // move of position and zoom together; touches wait until it lands.
        let newZoom = IslandCamera.visitZoom(for: item, in: island, size: size, insets: insets)
        let walkTime = min(2.2, max(0.6, hypot(door.x - spot.x, door.y - spot.y) / 2.2))
        animateCamera(zoom: newZoom, pan: IslandCamera.pan(toCentre: IslandCamera.focus(of: item, in: island), island: island,
                                                           size: size, insets: insets, zoom: newZoom),
                      duration: Self.visitGlide, lock: true)
        Task {
            if reduceMotion {
                spot = door; walkFrom = door
            } else {
                if island.hasFilledStarter && pathCrossesStarter(from: spot, to: door) {
                    let starter = island.starterPlot
                    let corner = StarterTileRules.cornerToWalkAround(from: spot, to: door, rect: starter.rect)
                    if let corner { await walk(to: corner, speed: 2.2, maxDuration: walkTime / 2) }
                }
                await walk(to: door, speed: 2.2, maxDuration: walkTime)
                try? await Task.sleep(for: .milliseconds(150))
            }
            onArrived?(index)
        }
    }

    /// The "see it built" moment. For each beat: the camera glides to the Place, the new piece
    /// rises with a bounce, dust and sparkles (or a field or village spreads), the caption shows,
    /// your character walks over to look; then the next beat, and the camera eases back.
    private func startReveal() {
        guard !reveal.isEmpty else { return }
        revealToken += 1
        let token = revealToken
        let steps = reveal
        let before = (zoom: zoomStart, pan: panStart)
        withAnimation(.easeInOut(duration: 0.3)) { overrides = revealInitial }
        onRevealStarted?()
        #if DEBUG
        let glideOnly = DebugSeed.growthRequest != nil &&
            ProcessInfo.processInfo.arguments.contains("-growthGlideOnly")
        #endif
        Task {
            // Let the reading sheet slide away first.
            try? await Task.sleep(for: .milliseconds(350))
            for step in steps {
                guard revealToken == token else { return }
                let focus = island.items.indices.contains(step.focus) ? island.items[step.focus] : nil
                let glide = !reduceMotion && persistsCamera && viewSize != .zero && focus != nil
                let glideDeadline = ContinuousClock.now + .milliseconds(750)
                if let focus, glide {
                    #if DEBUG
                    PerfProbe.growthPhase("glide")
                    #endif
                    let newZoom = max(zoom, step.kind == .combined ? 2 : 2.6)
                    animateCamera(zoom: newZoom, pan: IslandCamera.pan(toCentre: IslandCamera.focus(of: focus, in: island), island: island,
                                                                       size: viewSize, insets: insets, zoom: newZoom),
                                  duration: 0.6)
                }
                let scenes = GrowthMoment.sceneDrawings(for: step, in: island)
                await GrowthMoment.prepare(moment: step.moment, scenes: scenes, reduceMotion: reduceMotion,
                                           duringGlide: glide, isCurrent: { revealToken == token })
                if glide {
                    try? await Task.sleep(until: glideDeadline, clock: .continuous)
                }
                guard revealToken == token else { return }
                #if DEBUG
                if glideOnly {
                    PerfProbe.growthPhase("wait")
                    try? await Task.sleep(for: .seconds(step.beatDuration(reduceMotion: reduceMotion)))
                    continue
                }
                PerfProbe.growthPhase("beat")
                #endif
                beat = (step, .now, scenes)
                #if DEBUG
                if PerfProbe.logging { print("GROWTH start \(step.bookID)") }
                #endif
                onRevealStep?(step)
                if let focus, !reduceMotion {
                    Task {
                        try? await Task.sleep(for: .milliseconds(700))
                        guard revealToken == token else { return }
                    let target: CGPoint
                    if step.kind == .starter {
                        let plot = island.starterPlot
                        target = CGPoint(x: plot.rect.maxX + 0.25, y: plot.rect.maxY + 0.25)
                    } else {
                        target = CGPoint(x: focus.gx + 0.6, y: focus.gy + 0.5)
                    }
                    await walk(to: target, speed: 1.8, maxDuration: 1.4)
                    }
                }
                try? await Task.sleep(for: .seconds(step.beatDuration(reduceMotion: reduceMotion)))
                guard revealToken == token else { return }
                for change in step.changes { overrides[change.index] = change.to }
                beat = nil
                #if DEBUG
                if PerfProbe.logging { print("GROWTH end \(step.bookID)") }
                #endif
            }
            guard revealToken == token else { return }
            finishReveal(cameraBack: before, duration: 0.7)
        }
    }

    private func skipReveal() {
        revealToken += 1
        finishReveal(cameraBack: nil, duration: 0.3)
    }

    private func finishReveal(cameraBack: (zoom: CGFloat, pan: CGSize)?, duration: Double) {
        beat = nil
        SpriteMotion.clearCache()
        withAnimation(.easeOut(duration: 0.3)) { overrides = [:] }
        onRevealStep?(nil)
        if let cameraBack, visit == nil, persistsCamera {
            #if DEBUG
            PerfProbe.growthPhase("return")
            #endif
            animateCamera(zoom: cameraBack.zoom, pan: cameraBack.pan, duration: duration) {
                #if DEBUG
                PerfProbe.growthPhase("returned")
                #endif
            }
        }
    }

    /// Draws the changing tiles at the current beat time.
    private static func drawBeat(_ c: inout GraphicsContext, _ step: RevealStep, elapsed: Double,
                                 scenes: [Int: GrowthMoment.SceneDrawing], island: Island, layout: IslandLayout,
                                 reduceMotion: Bool) {
        let big = step.kind != .grow
        let t = min(1, max(0, (elapsed - 0.15) / (big ? 0.9 : 0.7)))
        let fade = CGFloat(min(1, max(0, elapsed / step.originalBeatDuration)))
        for change in step.changes.filter({ island.items.indices.contains($0.index) }).sorted(by: { a, b in
            let ia = island.items[a.index], ib = island.items[b.index]
            return layout.depth(ia.gx, ia.gy) < layout.depth(ib.gx, ib.gy)
        }) {
            var item = island.items[change.index]
            let e = 1 - pow(1 - t, 3)
            let base = layout.point(item.gx, item.gy)
            if let drawing = scenes[change.index] {
                var scene = c
                scene.translateBy(x: base.x, y: base.y)
                SceneSystem.drawReveal(&scene, item: item, u: layout.u, drawing: drawing,
                                       elapsed: elapsed, fade: fade, reduceMotion: reduceMotion)
            } else if item.kind == .starter, !reduceMotion, let moment = step.moment {
                StarterTileArt.draw(&c, at: base, tileWidth: 44 * layout.u, moment: moment, elapsed: elapsed)
            } else if item.kind == .library {
                // The new stage rises out of the old: the old fades as the new one grows up.
                if t < 1 {
                    var old = item
                    old.growth = change.from
                    var g = c
                    g.opacity = 1 - t
                    IslandPainter.drawItem(&g, old, layout: layout)
                }
                guard t > 0 else { continue }
                item.growth = change.to
                var g = c
                g.translateBy(x: 0, y: t < 1 ? (1 - t) * 24 * layout.u : 0)
                g.opacity = min(1, t * 2)
                IslandPainter.drawItem(&g, item, layout: layout, scale: t < 1 ? overshoot(t) : 1)
            } else if reduceMotion || (step.kind == .combined && change.index != step.focus) {
                GrowthMoment.crossfade(&c, item: item, change: change, layout: layout, progress: fade)
            } else if change.from == 0 {
                // Pops up: rises out of the ground with a little bounce.
                guard t > 0 else { continue }
                item.growth = change.to
                var g = c
                g.translateBy(x: 0, y: t < 1 ? (1 - t) * 14 * layout.u : 0)
                IslandPainter.drawItem(&g, item, layout: layout, scale: t < 1 ? overshoot(t) : 1)
            } else {
                // Spreads outward.
                item.growth = change.from + (change.to - change.from) * CGFloat(e)
                IslandPainter.drawItem(&c, item, layout: layout)
            }
            guard !reduceMotion || item.kind == .library else { continue }
            drawDust(&c, at: base, progress: (elapsed - 0.15) / 0.45, u: layout.u,
                     sparkles: change.index == step.focus, burst: step.kind == .library ? 3 : big ? 2 : 1,
                     spread: item.kind == .library ? item.span / 2 : 1,
                     showPuffs: scenes[change.index] == nil && item.kind != .starter)
        }
    }

    /// A puff of dust at the base while something builds in, and sparkles for the focus.
    private static func drawDust(_ c: inout GraphicsContext, at base: CGPoint, progress: Double, u: CGFloat, sparkles: Bool,
                                 burst: Int = 1, spread: CGFloat = 1, showPuffs: Bool) {
        guard progress > 0, progress < 1.6 + Double(burst - 1) * 0.8 else { return }
        let t = CGFloat(min(1, progress / 1.6))
        let puffs = showPuffs ? (spread > 1 ? 9 : 5) : 0
        for i in 0..<puffs {
            let a = CGFloat(i) / CGFloat(puffs) * .pi * 2
            let r = (6 + 16 * t) * u * max(1, spread)
            let p = CGPoint(x: base.x + cos(a) * r, y: base.y + sin(a) * r * 0.45)
            let s = (5 + 4 * t) * u
            c.fill(Path(ellipseIn: CGRect(x: p.x - s, y: p.y - s * 0.6, width: 2 * s, height: 1.2 * s)),
                   with: .color(Earthy.stone.opacity(Double(0.7 * (1 - t)))))
        }
        guard sparkles else { return }
        for i in 0..<(6 * burst) {
            let x = base.x + CGFloat(i - 3) * 6 * u + sin(CGFloat(i) * 1.7) * 4 * u
            let y = base.y - (18 + CGFloat(i % 3) * 8 + 30 * t) * u
            let s = (2.4 + CGFloat(i % 2)) * u
            let star = Path { p in
                p.move(to: CGPoint(x: x, y: y - s)); p.addLine(to: CGPoint(x: x + s * 0.3, y: y - s * 0.3))
                p.addLine(to: CGPoint(x: x + s, y: y)); p.addLine(to: CGPoint(x: x + s * 0.3, y: y + s * 0.3))
                p.addLine(to: CGPoint(x: x, y: y + s)); p.addLine(to: CGPoint(x: x - s * 0.3, y: y + s * 0.3))
                p.addLine(to: CGPoint(x: x - s, y: y)); p.addLine(to: CGPoint(x: x - s * 0.3, y: y - s * 0.3)); p.closeSubpath()
            }
            c.fill(star, with: .color(Earthy.gold.opacity(Double(1 - t))))
        }
    }
}

// MARK: - Speech bubble placement

/// Places a speaking character's bubble by its bottom: the tip of its tail sits `gap` points above
/// the line 80 blocks over the ground point, however tall the line or the text size makes it.
/// A zero-size anchor at that point carries the bubble as a bottom-aligned overlay, so the bubble
/// grows upwards through layout alone, with nothing measured into state.
struct SpeechBubblePlacement<Bubble: View>: View {
    let ground: CGPoint
    let blockSize: CGFloat
    @ViewBuilder var bubble: Bubble

    /// Space between the tail's tip and the head line.
    static var gap: CGFloat { 4 }

    /// The line over the character's head that the bubble sits above.
    var headLine: CGFloat { ground.y - 80 * blockSize }

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .overlay(alignment: .bottom) {
                bubble
                    .fixedSize()
                    .padding(.bottom, SpeechBubble.tailHang + Self.gap)
            }
            .position(x: ground.x, y: headLine)
    }
}
