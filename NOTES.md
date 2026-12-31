# Notes: decisions made during the master build

Where the prompt was ambiguous or conflicted with earlier instructions, the simplest sensible
option was chosen and noted here.

1. **The Library is always on the island and is the reading hub.** The master prompt says it
   appears after the first journal entry and that Read opens a sheet. A later direct request
   made the Library the reading hub ("each book of the Bible is in the library and that is the
   access portal"), so the Library is present from the start and the Read button walks the
   avatar into it. Reading opened from elsewhere (character links, interiors, journeys) still
   opens the chapter directly.
2. **Ground is sand, not grass.** The art direction canvas uses warm sand on two earth layers;
   the "3×3 grass square" start is a 2×2 sand starting square with a one-tile border (4×4 of
   land), which reads as the same small start.
3. **No VersionedSchema.** The store was created without a versioned schema. Every model
   change since has been additive with defaults (lightweight migration), and an upgrade from
   the pre-round build was tested (all progress kept). Introducing a VersionedSchema now would
   mean duplicating every model class; the additive approach is kept and new fields always
   have defaults.
4. **Model names.** The prompt's ReadingEvent / QuizResult / MemorisedVerse are the existing
   `ChapterRead` / `QuizPass` / `VerseMemorised` models (renaming would break saved data).
5. **Jonah stays as a bonus journey.** The 12 character journeys replace the old placeholder
   journeys, but Jonah's art was commissioned separately, so Jonah remains a 13th, short,
   common journey (Jonah 1–4).
6. **World-map routes.** The SpriteKit world map's dotted routes (Jonah, Paul to Rome, Galilee)
   are kept as map decoration only; journeys, progress and unlocks now come from
   CharacterJourneys.swift.
7. **Character art.** The art direction has drawings for all 12 characters; they are cut out
   (background removed) into `char_<id>` assets. "The disciples" became John.
8. **Journey context text.** "What happened" follows the ASV text; "what it may have looked
   like" and "why it matters" are only filled where the text itself describes it, otherwise
   left empty with a TODO (listed in REVIEW.md). Empty fields aren't shown.
9. **Throne room.** It already exists on the world map; it now also appears on the island at
   the far New Testament edge once every book is read in the current cycle.
10. **"Reading unlocks apps"** is a stored preference only; FamilyControls is not used.
11. **Deep dives.** Existing entries are kept (all unreviewed); John 15:13 is added.

## Round: growing Places, living island (Nov 2026)

12. **No CLAUDE.md.** The prompt says to read CLAUDE.md first; the repo has none, so this round
    follows the conventions in NOTES.md, AUDIT.md and the existing code.
13. **The island is drawn with SwiftUI `Canvas`, not SpriteKit.** SpriteKit is only used for the
    world map. The island keeps its Canvas renderer, with caching added for performance
    (Section 4), rather than a rewrite.
14. **Growth counts chapters, not which chapter.** A Place's pieces appear by the share of its
    book's chapters read (distinct, checked reads), whatever order they're read in, so no one
    ever stares at a bare plot after skipping ahead. The caption uses the chapter actually read
    ("Ruth 2: the barn is built"). Short books share steps (bigger increments); long books
    grow one piece a step. When every piece is full, a step adds flowers ("flourish") instead.
15. **Opening a book no longer lays foundations.** A Place is founded by its first read chapter,
    as the brief says. `BookStarted` is still recorded (other screens use it).
16. **Chapter artifacts and story objects are gone from the island.** They're replaced by the one
    growing Place per book. The world map still uses `ChapterLandmarks`, and `BuildingData` is
    kept for the world map; the island no longer draws `BuildingArt`/`ArtifactArt`/`StoryArt`.
17. **Richness** = checked reads of the book ÷ its chapters (1–5), so a reread counts as it goes.
18. **Shared forest** removed in Stage 27.
19. **Sections 1 and 2 were committed together**: the new Place builder needs the new placer.
20. **Layout migration.** `IslandMigration` (version 2, run once at launch) drops the old
    auto-pinned plot positions, keeps positions the reader chose if they still fit, and resets
    the "seen" markers so the first look is quiet. Reading history is never touched.
21. **"See it built".** After reading, HomeView compares each Place's chapter count with what was
    last seen and plays the beats (RevealPlan.swift). Up to three chapters play one after another,
    more play as one combined reveal. The rest of the island is held at its old growth until each
    beat plays. Rewards (banners, lanterns) and forest trees simply appear; the unlock banner's
    "See it" still points at them. With Reduce Motion the camera stays still and only the caption shows.
22. **VersionedSchema added.** `AppSchema.swift`: `SchemaV1` is exactly the 8 models stored before
    this round (unchanged, so the same classes serve both versions), `SchemaV2` adds
    `ProduceCollection`, `ProduceGift`, `PlacedExtra` and `ReadingPhoto`, and the plan has one
    lightweight stage. Tested by writing a store the old way (no version) and opening it through
    the plan: every record is kept. This replaces note 3.
23. **Villagers** are drawn with shapes each frame rather than cached sprites: each is four small
    fills, cheaper than looking up and drawing a scaled image. Everything else that's code-drawn
    is cached (see 25).
24. **Produce.** One per reading day since the Place was completed (or last collected), capped at
    3 a Place. "Save for a friend" only records the gift on this device (no networking). The
    plaza crowd (tap it, or Profile → Your basket) receives gifts; bread and fish together play
    the "feeding the crowd" moment (John 6:9 quote, unreviewed).
25. **Performance.** The island stays on SwiftUI `Canvas`; `IslandRenderCache` renders the ground
    into 512-pt chunks and each Place into one picture (keyed by its contents, so a moved Place
    reuses it), per zoom bucket and turn, in a memory-capped `NSCache`. Only on-screen chunks,
    Places, villagers (max 40) and travellers (max 6) are drawn; life pauses in edit mode. In the
    Simulator a fully built 66-Place island pans at ~56 fps (was 3 fps before caching). **Not
    yet measured on a real iPhone 11 / SE**: please check with Settings → Developer → FPS overlay.
    DEBUG `-autoPan` circles the camera for measuring.
26. **Edit mode extras.** Earned by reading (RewardData.extrasEarned: paths and trees by reading
    days, fences/benches/lamps by longest streak), placed from the Extras tray onto the open
    land nearest the plaza, then dragged (whole tiles) like Places. They can't go in the sea or
    inside a Place (red). Undo keeps the last 50 changes while editing; Cancel discards all.
27. **Reading that counts.** A chapter now counts only through the gate: reach the last page,
    spend the minimum time (≈200 words/min Standard, 160 Strict; floor 45/90 s, cap 8/10 min;
    paused while the app is in the background), then answer one question. The old one-tap
    "Mark as read" and its optional check are gone; reads saved before still count, and an old
    unchecked read can be counted by answering its question. Chapters without bundled text use
    a typical length (650 words). Relaxed skips the timer. Kids (Under 13) default to Strict;
    changing it on a Kids profile asks a grown-up a simple sum.
28. **Questions** exist for every bundled chapter and some well-known ones (QuestionData,
    unreviewed); other chapters get a reflection prompt (anything written counts, saved to the
    journal).
29. **Use my Bible** uses the Vision `RecognizeTextRequest` on device; the camera when there is
    one, otherwise a photo from the library (the Simulator has no camera). With the photo read,
    Strict also times the reading; picking the chapter by hand goes straight to the question.
    Photos are kept only if asked, as `ReadingPhoto` linked to a journal entry.
30. **Preview full Bible (DEBUG).** Settings → Developer → Preview full Bible (or launch with
    `-fullBiblePreview`). It builds an in-memory `ModelContainer` with a `ChapterRead` for every
    chapter and shows the complete island; richness, replay, jump-to-book, FPS and edit mode
    changes live only while it's open. Tested not to write to the real store.

31. **The world map is deleted** (by request). The SpriteKit map (`WorldView`, `WorldScene` and its
    layers) is gone, along with what only it showed: the dotted route journeys (`JourneyData`,
    Jonah / Paul to Rome / Galilee, and their Profile badges), the story objects
    (`ChapterLandmarks`, now unused since the island has Places), fog and connections, the
    "Reset map view" setting and the map's camera keys. Character journeys, the throne room and
    crowns live on the island and are unchanged. Kept from `World/`: `IsoMath.swift` (noise and
    iso maths), `LandmarkPainter.swift` (the Library and the small landmark pictures in the
    reading lists). Notes 6 and 9 above describe the map as it was. `WorldData` stays for book
    and landmark names.

## Round: Collect All, zoom and level of detail, the growing Library (Nov 2026)

32. **Still no CLAUDE.md**; this round follows NOTES.md, AUDIT.md and the existing code.
33. **Collect All.** A basket button floats above the bottom bar (bottom-left; the turn and Find me
    buttons stay bottom-right) only while something is waiting, with the total as a badge. One tap
    writes every Place's basket at once (`ModelContext.collectAllProduce`, one save); the baskets on
    screen fly into the button (at most 12 sprites, extras grouped as one "+N" bundle), off-screen
    ones are simply collected, then "+3 fish, +2 bread…" fades in. Hidden in edit mode, during a
    reveal and while any sheet, interior or visit is open. Reduce Motion skips the flight. The whoosh is
    synthesised on device (filtered noise through AVAudioEngine, "ambient" session, so the silent
    switch mutes it). `ProduceRules.baskets` is now shared by the island, tests and the preview; the
    reading-day rule and cap are unchanged. In Preview full Bible the button works on the preview's
    own baskets and in-memory store only.
34. **"Node count" = draw calls.** The island is a SwiftUI `Canvas`, not SpriteKit (note 13), so the
    DEBUG overlay shows draws per frame (images, items and figures; `RenderStats`) beside the fps.
35. **Zoom.** The zoom-in limit is now per island: at least 4×, and on big islands until a tile is
    about a quarter of the free width (`IslandLayout.maxZoom`), so a single Place fills the screen.
    Pinch zooms about the fingers, rubber-bands a little past either limit and eases back. Render
    buckets go up to 80×. Ground chunks draw only their own tiles.
36. **Level of detail** (IslandLOD.swift), by absolute size `u`: far (< 0.55/0.62) shows no figures,
    only up to 2 boats, birds, waves and one puff of smoke per chimney. Middle shows up to 15 near the
    middle of the screen. Close shows up to 30 on screen. The thresholds differ going in and out, and
    figures fade over 0.3 s. Each figure has its own clock that runs only while its home is on screen,
    so off screen nothing is worked out and it resumes where it left off. Bible characters count
    towards the caps. Far out, Places and items are baked into the ground chunks (a handful of
    images), except while editing or mid-reveal.
37. **Measured in the Simulator only** (iPhone 17, full Bible preview): about 56 fps far out
    (87 draws) and 58 fps close in (41 draws). **Not measured on a real iPhone 11 / SE**: please check
    with Settings → Developer → FPS overlay (and `-autoPan`).
38. **The Library grows** (LibraryData.swift). Volumes are distinct checked chapters, notes are
    journal entries, and points = volumes + 2 × notes. The stages unlock at 0 / 12 / 50 / 150 / 400 /
    900 points: hut 2×2, room 3×3, wings 4×4, second floor 5×5, reading tower 6×6, grand 7×7, each
    taller. Small touches come between stages (by volumes or notes). It's drawn in code
    (LibraryArt.swift), with art swap `bld_library_<stage>`.
39. **Where it grows.** The hut keeps its spot beside the plaza. Bigger stages spread away from the
    plaza (−x, −y, so back on screen), anchored at the hut's corner nearest the plaza, so it never
    covers the start square. Its edit-mode placement is still the hut's corner. Places you moved
    yourself are never touched: the Library shifts, or as a last resort stays a size smaller, to
    avoid them. Auto-placed Places are first laid out around the hut (exactly today's layout). Only
    those in the grown Library's way are nudged to the nearest free spot outward, so nothing else
    reshuffles. While editing, the Library keeps its saved size, so dropping a Place on it is a red
    conflict. Roads now start at the Library (the plaza joins it), so every road leads there.
40. **Library reveal.** When it reaches a new stage, the "see it built" moment plays last: the old
    building fades as the new one rises with a big dust burst and sparkles ("Your library added a
    reading tower"). The first look after updating is quiet (`library.stageSeen`).
41. **Inside the Library**: a stage card (volumes, notes, progress to the next stage), a Volumes shelf
    with a thin spine for every chapter read, and handwritten note slips tucked into each book that
    has journal entries.

42. **Layering.** People are never drawn on top of a building that stands in front of them. Villagers
    and travellers are drawn back to front together with the tall things (buildings, trees) that
    overlap them, so someone behind a house is hidden by it. Your avatar and Bible characters (drawn
    above the island) get the tall things in front of them drawn over them again, unless another
    figure there is in front of the thing. Those buildings come from cached pictures
    (`IslandRenderCache.drawItem`), so this costs about nothing per frame.
43. **Full screen.** The island now runs under the status bar too (it used to stop at the safe area).
    The status pill and banners still sit below the status bar, and fitting the island still keeps
    clear of them.
44. **Fixed:** near full zoom, the cached ground and Place pictures were a few percent too big (the
    zoom bucket was past the island's limit and got clamped). Pinching now visibly rubber-bands up to
    30% past either limit, then eases back.

## Round: performance pass (Nov 2026)

45. **No SpriteKit.** The brief was written for a SpriteKit scene; the island is a SwiftUI `Canvas`
    (notes 13, 34), so each step was mapped onto that instead of rewriting the renderer:
    - *Bake ground into chunks* and *cache code-drawn textures by key*: already done (`IslandRenderCache`,
      512-pt chunks, Place and item pictures). Added: the ground's extent and the wave spots are now
      remembered per island instead of walking every tile each frame.
    - *Only keep nodes for what's on screen*: there are no nodes; chunks, Places, items and figures were
      already culled to the screen. The still layers now don't even re-plan while panning (below).
    - *Pause off screen / cap figures*: clocks already paused off screen and caps were already 15/30
      figures and 6 travellers. Added: far out, once everyone has faded, villagers aren't listed at all;
      and the whole island (waves, life, characters) holds still while a full-screen view (an interior,
      the Library) covers it. It used to keep animating behind it at 60 fps.
    - *Re-sort depth only when something changes*: `IslandDepthOrder` sorts when the island, turn or a
      reveal changes, never per pan/zoom frame (depth order doesn't depend on them).
    - *No SwiftData per frame*: confirmed: nothing in the render path fetches; `HomeView.body` (the only
      place the `@Query`s are read) runs 0 times a second while panning.
    - *SpriteView not recreated*: `PlatformScene` keeps its identity, and its still layers are
      `Equatable`, so streak pill / sheet / bar changes don't redraw them.
    - *ignoresSiblingOrder / zPosition / shouldRasterize / atlases*: SpriteKit and CALayer settings with
      no Canvas equivalent. Draw order is explicit back-to-front, and the cached chunk and Place
      pictures play the part of rasterised layers and atlases.
46. **Panning slides layers instead of redrawing them** (`IslandLayers.swift`). The profile showed most
    of the main thread going to Core Animation redrawing up to seven full-screen canvases every frame.
    The ground and waves are drawn at the pan rounded to 96 pt onto canvases 96 pt bigger than the
    screen, and slid by the remainder; they redraw about twice a second while panning instead of every
    frame. The life, build, bounce, in-front, basket and Collect All canvases are merged into two, and
    a canvas with nothing to draw is left out.
47. **Measured** (simulator, iPhone 17, store seeded with every chapter, `-autoPan`, 600 nodes):

    | zoom | fps before → after | island main-thread ms/frame before → after |
    |---|---|---|
    | far (1×) | 25 (min 11) → 57 (min 52) | 12.7 → 0.7 |
    | middle (3×) | 45 → 58 | 7.8 → 0.7 |
    | close (8×) | 51 → 58 | 8.0 → 2.2 |
    | idle | 60 → 60 | 2.1 → 1.4 |
    | behind the Library | 59 → 60 | 1.9 → 0.0 |

    **Still not measured on a real iPhone 11** (none was attached). The CPU work per frame is now far
    under budget. What's left in the simulator is mostly waiting on its emulated GPU. Check on a device
    with Settings → Developer → FPS overlay (now `fps · nodes · draws · ms`). DEBUG `-perfLog` prints fps,
    nodes, draws and the time in each part of the island once a second.

## Round: live Bible text from API.Bible (Nov 2026)

48. **Bible text is the one thing that goes online.** It replaces the "fully offline" rule for
    Bible TEXT only; progress, island, journeys and journal are unchanged and work offline. Setup,
    caching and error handling are in README.md. Views only use `BibleService` (`\.bibleService`).
    `APIBibleService` is the live one; `BundledBibleService` (the ASV sample) is its fallback.
49. **Docs checked** (docs.api.bible, Nov 2026): base `https://rest.api.bible/v1`, header `api-key`.
    The docs don't document 429 or the error body. Checked against the live API: a wrong key answers
    **403** `{"statusCode":403,"error":"Forbidden","message":"Invalid API key"}`, not 401. So a 403
    whose message mentions the key is "bad key", and any other 403 is "not on your plan" (that
    translation is then hidden). 429 honours `Retry-After` when present.
50. **Text format.** `content-type=text` with verse numbers and no notes, titles or chapter
    numbers; verses are split on the `[n]` markers. Not yet seen with a real NIV/NLT/CSB response
    (no key here): if a translation formats differently, `ChapterParser` is the place to adjust.
51. **Questions from text.** Chapters without a hand-written question get one made from their saved
    text: a verse with its longest distinctive word blanked, and two other words from the chapter
    as choices (the same each time). It's mechanical, taken from Scripture itself, so it's marked
    reviewed. Chapters with no saved text still get a reflection prompt.
52. **Offline with nothing cached** shows the bundled ASV sample where one exists (with a note),
    otherwise the "Connect to the internet" message with Retry.
53. **Not done:** FUMS reporting. The docs require it for web apps, and say an app used only on
    mobile with no user-facing web part can skip it. Also not done: any server proxy for the key
    (see README).

## Round: connected roads (Nov 2026)

54. **Roads are one network.** Each road used to run from a Place to its nearest neighbour's edge
    and stop a tile inside it. Roads arriving at the same Place came in on different sides, so the
    full island had 63 separate pieces of road. Now the plaza–Library road is laid first. Each
    Place's road then runs from its nearest side to the nearest tile of the roads already there,
    and records where it joins (`IslandRoads.Link.join`). The full island is now one piece.
55. **The glitchy walking was the same bug.** A walk to the Library (Library readers, and some
    travellers) glued roads end to end. Where one ended inside a Place and the next began on
    another side, walkers slid straight through the building (63 of 66 routes, jumps of up to 8
    tiles). Walks now follow the road they join from the junction onward, so every step is to a
    neighbouring tile. Tested in `PlaceGrowthTests.roadsConnect`.

## Round: iOS 26 (Nov 2026)

56. **Runs on iOS 26.** The deployment target was 27.0; it's now 26.0. The only iOS 27-only calls were
    in the Collect All whoosh (`AVAudioEngine.connectNode`, `AVAudioPlayerNode.playAudio`). They use
    `connect(_:to:format:)` and `play()` instead, which do the same and exist on iOS 26. Compiled
    for iOS 26 with no warnings. Not yet run on an iOS 26 device or simulator (only iOS 27
    simulators are installed here).

## Round: smooth turning and panning (Nov 2026)

57. **Measured first** (simulator, full Bible seeded, 600 nodes; `-perfLog` now also logs the
    longest frame each second, and DEBUG `-autoTurn [seconds]` turns the island on a timer). Panning
    was ~59 fps. Turning was 22–38 fps, with a 0.4–0.75 s freeze on every quarter turn.
58. **Causes, from the profiler.** (1) The turn redrew the whole island from scratch at every
    in-between angle (nothing is cached between quarters). (2) Landing on a quarter rendered its
    ground chunks and Place pictures on the spot. Close in, the 160 MB picture cache had evicted
    them (NSCache evicts before its limit). (3) Every camera save (each turn, and the end of each
    pan or pinch) wrote UserDefaults, which made the whole home screen recompute (`@AppStorage`)
    with a full Bible. (4) Produce baskets were drawn from shapes and text every frame: 15% of
    the main thread at middle zoom.
59. **Fixes.** A turn switches quarter at once (only cached pictures, never in-between angles),
    while a picture of the old quarter turns away and fades out over 0.3 s (`TurnSnapshotView`).
    Only layer opacity and rotation animate. Turn taps during the animation queue at most one
    (`TurnQueue`). While the camera is still, the neighbouring quarters' pictures are rendered ahead,
    one per frame gap (`IslandRenderCache.prewarm`). The cache limit is 512 MB; the whole app
    measured ~150 MB with every quarter warm. The camera is saved only when the app leaves the
    foreground or the island goes away. Baskets are cached pictures. Depth order is still sorted
    once per turn.
60. **Tried and dropped:** stepping camera glides on the display link (`FrameTicker`) instead of a
    16 ms sleep. It added a second SwiftUI update each frame and measured slower (52 vs 58 fps), so
    glides keep the sleep. `FrameTicker` is used only for one-off "after the next frame" waits.
61. **After** (same runs): pan 58–60 fps at all zooms; turn 57–58 fps far and middle, 56–57 close
    in. Turns that used to freeze for 0.4–0.75 s now drop at most a few frames (worst 50 ms far
    and middle, up to 100 ms close in). Node count unchanged (600). Still not measured on a real
    iPhone 11.
62. **No SpriteKit.** The brief's SKCameraNode / SKShapeNode / zPosition items don't apply: the
    island is a SwiftUI `Canvas` (notes 13, 45). Panning already only slides two cached layers
    (note 46); the camera isn't written anywhere during a drag.

## Round: edit mode without gaps (Nov 2026)

63. **What went wrong.** Land is each Place plus a one-tile border, and only one-tile gaps between
    neighbours were filled. Moving a Place a little away from its neighbours left a 2–3 tile
    channel or inlet of sea cutting into the island, and dragging it further left a separate islet.
    Saved spots also had to keep a full tile from every neighbour, so dropping a Place close to
    another was refused (red). And when you dropped a Place onto one later in the list, only the
    other Place was flagged: yours stayed overlapping, and Done stayed disabled.
64. **Now.** Places you place yourself may sit right beside each other; only an actual overlap (or
    a bay on land) is refused, and it flags both Places, so the one you dropped always springs
    back. The land fills any straight gap of up to three tiles and any notch. A Place dragged out
    on its own is joined to the island by a three-tile strip, so the island is always one piece and
    every road still reaches the Library. Bays stay water, and tiles beside a bay are left as sea
    so it keeps its mouth onto open water. Tested in `EditGapTests`.
65. **Upgrade step.** `IslandMigration` still lets the first of two overlapping saved spots keep its
    place: it adds them in reading order and lets go of the one that causes an overlap.
66. **Bays have land along both sides.** A waterside Place's bay used to stick out two tiles past
    its one-tile land border, so its water merged into the open sea. The Place's land now runs down
    both sides of the bay to the end of the water, so the bay reads as its own small harbour, open
    to the sea only at its far end (`IslandPlacer.bays`). Tested in `BayBorderTests`. Changing the
    land's shape moved a close-in LOD test's camera slightly. That test now allows a figure that
    has just walked off screen to finish its 0.3 s fade-out (as designed); everyone fully shown is
    still on screen.
67. **Reading timer: 220 words a minute, nothing else.** The time needed before Finish unlocks is
    the chapter's words ÷ 220 × 60 seconds: no minimum or maximum, and the same pace for Standard
    and Strict. Strict still also times reading in your own Bible. Words come from the chapter's
    text on the device (live text once loaded, cached or bundled), or a typical 650 when there's
    none (about 3 minutes). This replaces note 27's 200/160 words a minute, 45/90 s floor and
    8/10 min cap.
68. **The reading button counts down.** While the reading time runs, the button says
    "Keep reading · 2:41" (time left, counting down every second; VoiceOver reads "2 minutes 41
    seconds left"). Once you've reached the last page and the time is up, it says "Mark complete",
    or "Mark complete again" for a chapter already read. At 220 words a minute a real chapter takes
    3–4 minutes, so without the countdown the button looked stuck. DEBUG `-readerLastPage` opens the
    reader on its last page (as a swipe would), for checking this.
69. **The reading timer runs only while you're reading.** It used to start when the reader was
    created and keep going while the text loaded, behind the question or a deep dive, and after
    moving on to the next chapter (the earlier reader stays in the navigation stack). It now counts
    only while the chapter's text is on screen with nothing covering it and the app open
    (`ReadingClock`).
70. **"Reached the end" can't be missed.** It was set only when the page index changed to the last
    page (or the chapter fit on one page when the reader first appeared). If the page count settled
    after the reader appeared, the last page could be showing without the index changing, so the
    button stayed on "Keep reading" at 0:00. It's now set whenever the last page is showing,
    including on first appearance and when the page count changes. DEBUG builds log
    "READER page x of y" and the timer's running/paused state to the Xcode console.

## Bug-fix round (Nov 2026)

### Bug-fix progress
- [x] Section 1: Reader timer
- [x] Section 2: Leftover text when flipping pages
- [x] Section 3: Lag opening sheets, buildings and the Library
- [x] Section 4: Island camera and rendering
- [x] Section 5: Friends and group islands
- [x] Section 4b: Island follow-up (buildings on their land, no flicker, birds on top)
- [x] Section 4c: Camera feel (zoom, pan shake, stepping up to a building)
- [x] Section 4d: Zoom and camera polish (sea to every edge, smooth tap-to-zoom, ring under buildings, last shake)
- [x] Section 4e: Island disappears when zooming out
- [x] Section 4f: Characters shake against the island
- [x] Section 4g: Zoom-out performance and first-pan stutter
- [x] Section 4h: Double image when zooming in; glitch while dragging
- [ ] Section 4i: Remaining shake and cloud loading screen (mostly done; see note 109)
- [x] Section 4j: Frame glitches while panning; zoom out before rotating

71. **Still no CLAUDE.md.** As note 12: this round follows NOTES.md, AUDIT.md and the existing code.
72. **The reading timer is a per-chapter `ReadingSession`** (`ReadingGate.swift`), kept in
    `ReadingSessions.shared` for the life of the app rather than in the reader's view state, so
    page turns, re-renders, sheets and the reader being rebuilt never reset it. Leaving a chapter
    and coming back carries on where it was; a counted read starts the next session from zero.
    The causes it replaces: a 30 fps `TimelineView` on the last page that re-counted every verse's
    words each frame (the stutter), and "Mark complete" being worked out only inside that
    TimelineView, which can stop ticking when the paged TabView recycles the page (the freeze
    at "15 seconds left"). Now a single ticker wakes about once a second, the gate latches
    "time's up" on every tick, pause and page reached, and only the button redraws.
73. **Pace: 200 words a minute, 30 s floor, 12 min cap.** This round asks for ~200 wpm with a floor
    and cap, replacing note 67's 220 with none. The words are counted once from the loaded text
    (again only if the translation changes), so the required time no longer jumps from the
    typical-650 guess to the real count as the text loads. DEBUG builds show
    "DEBUG: n words → s required" under the button. Relaxed still has no timer. The own-Bible
    scan flow keeps its existing timer (same pace rules).

74. **The reader's pages are no longer a paged `TabView`.** Its implicit `.animation(value: sheet)`
    animated the page contents on top of the TabView's own paging, and rapid taps started new turns
    mid-slide; the TabView's reused page cells could then keep another page's text on screen. The
    reader now holds only the current sheet in the view tree (`.id(index)`); a turn slides the old
    one out and removes it. `PageTurner` ignores taps and swipes while a turn animates (the lock
    lapses after 0.6 s at most, so it can't stick). Swipes are a horizontal drag (the page follows
    the finger a little, then slides); taps on verses still open deep dives; VoiceOver turns pages
    with a three-finger scroll.

75. **Why the Library took 5–10 seconds: `GameProgress` was rebuilt on every read of `progress`.**
    `ProgressQuery.wrappedValue` walked every stored `ChapterRead` (through SwiftData's slow
    property getters) each time a view touched `progress`, and the Library hub touches it once per
    book, the book page three times per chapter cell, and the home screen several times. Time
    Profiler (heavy history: every chapter read twice, 2,378 reads) showed 8.6 s of 12.4 s of
    main-thread time in it while the Library opened. Now every view shares one snapshot
    (`GameProgressCache`), rebuilt only when the records change: a SwiftData save, a record added
    or removed, a new day, or a different store.
76. **Smaller fixes in the same round.** The building interior counted its book's reads once per
    chapter cell, and the Library hub grouped the journal once per book; both now do it once.
    Book thumbnails in lists are drawn off the main thread and fade in, and their cache holds 240
    (it held 60, fewer than the 66 books, so scrolling back up redrew them all). The island holds
    still behind a sheet pulled to full height (as it already did behind an interior) and drops to
    30 fps behind a half-height sheet.
77. **Measuring.** The island is a SwiftUI `Canvas`, not SpriteKit (note 13), so there is no
    SpriteKit FPS instrument to use; frame rate comes from the app's display-link meter
    (`-perfLog`). The SwiftUI instrument records no data on the simulator (the full SwiftUI template
    fails: "Hitches is not supported on this platform"), so its numbers need a real device. DEBUG
    launch options added for timing: `-openDelay <s>` (open things a few seconds after launch),
    `-openPlace <bookID>`, `-openBook <bookID>`, `-autoScroll`; each screen prints
    "OPEN <name>: n ms" from being asked for to its first frame.

### Section 3 performance (iPhone 17 simulator, iOS 27, Debug, 2,378 reads)

| | Before | After |
|---|---|---|
| Open the Library (island building) | 7,490 ms | 357 ms |
| Tap a book in the Library (Psalms) | 9,280 ms | 205 ms |
| Open Read | 533 ms | 239 ms |
| Tap a book in Read (Psalms) | 3,462 ms | 158 ms |
| Open a building (Psalms) | 443 ms | 267 ms |
| Scroll the Read book list | 12–60 fps, one 2.9 s freeze | 52–59 fps, worst frame 50 ms |
| Main thread busy, launch + open Library (Time Profiler) | 12.4 s | 3.3 s (mostly launch) |
| `ProgressQuery.wrappedValue` during that | 8,622 ms | 58 ms |

Scrolling is measured with a programmatic animated scroll (`-autoScroll`), which is harsher than a
finger fling. App code is about 200 ms of the main thread's work across the whole scroll; the rest
is SwiftUI's own list layout.

78. **Tapping a building centres it.** Tapping a Place or the Library set both the selection and
    the visit, and each started its own camera glide (`centre(on:)` nudged 60% of the way to a point
    a third of the way down; the visit zoomed to the door at 55%), so whichever ran second cut the
    other off mid-zoom. Now a building you step into is moved only by the visit, and the camera puts
    the middle of its Place (`IslandCamera.focus`) at the middle of the free area, at the current turn.
    Find me and the after-reading reveal use the same maths. Other things you tap (trees, lanterns)
    open a card over the lower half, so they're centred a third of the way down, fully rather than
    60%. The pan limit now always allows centring any Place at any turn.
79. **People behind buildings.** "Behind" was "feet higher on screen than the building's anchor"
    (its middle), so someone walking behind its front half was drawn on top. It's now the
    footprint's front-most corner, on the turned grid: behind = not past its front edge on either
    axis (`IslandCamera.isBehind`), the same at all four turns, for you, Bible characters, villagers
    and travellers. Villagers sort against that corner too.
80. **Birds fly in the island's space** (a line across its grid, high above the ground), so they
    pan, zoom and turn with it. There are no cloud shadows in the app to move; none were added
    (fixes only).
81. **Edges and fast panning.** Villagers, travellers and characters were only looked at within
    30 pt of the screen, then faded in over 0.3 s, so they appeared late at the edges and flickered
    in and out on a shaky pan. They're now picked up 140 pt out (`PlatformScene.lifeMargin`), so the
    fade happens off screen; everyone on screen ranks ahead of the margin for the 30-figure cap, and
    figures already showing keep their place longer, so a wiggle doesn't swap them. Each time the pan
    crosses a step, the Place pictures and ground three steps ahead in that direction are rendered
    between frames. Positions were already worked out from the camera every frame. Auto-pan at zoom 4
    on the simulator: 18–33 fps before, 26–44 fps after (simulator numbers; relative only).


82. **Friend and group islands open full screen** (`VisitedIslandView`), drawn by the same
    `PlatformScene` as your own island with their data: pan, zoom, turn, Find me (their avatar),
    villagers. They used to be a fixed-height box inside a page pushed in the Friends sheet (the
    group's with touches turned off). A title bar shows whose it is ("Hannah's Island",
    "Sample Youth Group Island", with "Preview" for sample data), a Back button, and an info button
    for what the old pages showed (a friend's stats and shared notes; a group's "who read what").
    Tapping a Place works like yours: the camera centres it while the avatar walks over, then a
    read-only inside page opens (its art, which of the book's chapters they've read, and notes they
    shared). Anything else shows the small card as before. Nothing can be edited. Your own island
    holds still while theirs is open. Sample names drop "(sample)" in the title; the Preview tag
    says it instead. DEBUG: `-openFriends -visitIsland group|sample-hannah [-visitInside ruth]`.


83. **Section 4b: why buildings seemed to leave their land and blink while panning.** Someone
    standing behind a building had that building drawn again over them, whole, from its own
    picture. The still layer draws each Place as one picture with its pieces overlapping their
    neighbours; the copy was pasted on top of those neighbours (a pixel test found 8–32% of a copy
    differing from the island beneath it, mostly where pieces in front of it were covered), and it
    appeared and vanished as villagers walked in and out behind buildings. Section 4 made this far
    more frequent by looking after villagers 140 pt off screen. Now nothing is pasted: anyone
    standing behind a building gets the island in front of them redrawn **clipped to their own
    rect only**, in the island's own back-to-front order (`IslandWorld.itemsOver`), so the picture
    elsewhere is untouched and the overlap is exactly what the island shows.
84. **What 4b asked for, and how it maps onto this renderer.** The island is a SwiftUI `Canvas`
    (note 13), not SpriteKit, so there are no nodes; the same rules apply to what's drawn:
    - *Ground baked into chunks*: it already was (512-point chunks per zoom bucket and turn, 2× scale,
      1024 px textures: sharp up close and within device limits). Plain ground chunks are now keyed
      by the land alone (tiles, roads, plots), so a building growing no longer re-bakes them; adding
      land or turning does. Far out, still things are baked into the chunks too (as before), so
      those follow the whole island. Waves stay their own light layer on the sea.
    - *Everything from its grid point, one camera*: ground, Places, items and people are all placed
      from grid coordinates through the same layout and pan; nothing is moved by a gesture callback
      or culling code. A test pans hard at every turn and zoom and checks every picture moves by
      exactly the pan.
    - *One visible rect with a margin*: things are drawn when their picture reaches into it, not
      when their anchor does (loose trees, banners and lanterns at the edges used to be skipped
      until their anchor came on screen, so they appeared late). Some items' tap shapes ignore
      their position; their picture rects are now worked out the way their pictures are placed.
    - *Birds*: their own layer (`IslandLayer.birds`), above everything on the island and never
      depth-sorted; only baskets and speech bubbles are above them. There are no cloud shadows (note 80).
    - *One depth-sorted layer for buildings and people* was tried first: every building drawn each
      frame in one Canvas. With a full Bible that ran at 1–4 fps (about 440 pictures redrawn per
      frame on the CPU, and around 30 s to render them all after a zoom), so the clipped redraw
      above was used instead: same result on screen, at the cost of only what's behind each person.
    Simulator, full Bible, auto-pan: zoom 1: 18–22 fps before, 48–58 after; zoom 3: 23–31 before,
    60 after; zoom 6: 20–26 before, 54–59 after (simulator numbers; relative only).


85. **Section 4c: why zooming lagged.** Every step of a pinch changed the still layers' key, so the
    ground and Place pictures were planned and redrawn each frame, and each time the zoom crossed
    one of the ×1.25 picture buckets every chunk and Place picture on screen was rendered on the
    spot. Detail level also switched mid-pinch. Now, while a pinch or zoom glide is in progress, the
    still layers keep their drawing and are only scaled and moved as a picture about the free area's
    centre (`still`, `stillAnchor`; a test checks the scaled drawing lines up exactly with the camera
    at every turn). Once the zoom settles, or the picture is stretched past 1.6× either way, the
    pictures for the new zoom are rendered one per frame while the old drawing stays up, then
    swapped in. Detail level, the redraws over people and warming ahead all wait for the zoom to
    settle.
86. **Why pinching jittered, and zoom felt weak.** After a pinch, the finger left on the screen
    carried on panning with a translation measured from before the pinch, so the island jumped; it
    now pans only after it lifts. During a pinch the pan was clamped, which stopped the spot
    between the fingers staying put; it's now kept exactly, and clamped only once the fingers lift
    (as before). A finger's wobble is absorbed by a 2% dead band (`PinchSmoothing`), so the island
    no longer twitches in and out. You can zoom further in: fully in, a tile is over a third of the
    screen across (was a quarter).
87. **Why the island shook when panning.** The glide after every flick (and every camera move) was
    stepped by a fixed 16 ms sleep, which drifts against the display, so some frames didn't move
    and others moved double, worst on 120 Hz screens. Glides are now a pure function of time
    (`CameraGlide`) applied once per screen refresh; only one thing moves the camera at a time (a
    touch cancels a glide; a pinch takes over from a drag).
88. **Stepping up to a building** zooms until its Place fills three quarters of the screen's width
    (`IslandCamera.visitZoom`, worked out for the current turn, as the island's fit depends on it),
    centred, while your character walks to its door; then its page opens, and Back returns the
    camera to where it was.

### Section 4c measurements (iPhone 17 simulator, full Bible, `-autoZoom` pinching 1→3× and 1→⅓×)

| | Before (4b) | After |
|---|---|---|
| Pinch zoom, average fps | 48 | 51 |
| Pinch zoom, slowest second | 2 fps | 27 fps |
| Pinch zoom, worst single frame | 500 ms | 378 ms |
| Pan (`-autoPan`, zoom 3) | 60 fps, worst 44 ms | 60 fps, worst 50 ms |
| Time Profiler: busiest quarter second of main-thread work while pinching | 187 ms | 82 ms |
| Still layers planned (`scene.plan`) per second while pinching | 37–59 | 1–3 |

The worst single frames left are first-time renders of a far-out chunk with the island's
buildings baked in (one picture takes up to ~120 ms on the simulator); they now come one per
frame rather than all in one. Instruments' SwiftUI and frame-rate instruments don't record on the
simulator (note 77); frame rate comes from the app's own meter. `-autoZoom` (DEBUG) pinches in and
out through the same code as a real pinch.


89. **Section 4d: what was left of the shake.** Measured, not guessed: the warm-ahead added in
    Section 4 (rendering Place and ground pictures three pan steps ahead each time the pan crossed a
    step) ran while the finger was still moving and never caught up. Panning a cold island at zoom
    5 averaged 26 fps with a 1.8 s stall with it, 49–55 fps (worst 68–130 ms) without. It's gone;
    the still layer draws what the screen needs as each step comes into view, so nothing pops in.
    Also: the layout clamped zoom to 0.75×–1.3× its limits but the camera's own zoom (which scales
    the still layers mid-pinch) didn't, so pinched past a limit the scaled ground and the people
    drawn over it worked from different numbers. The camera now keeps its zoom in the same bounds
    (`IslandLayout.clampedZoom`). The camera is written in one place per frame: a drag, a pinch or a
    glide (each cancels the others); nothing nudges it after a gesture except settling back inside
    the limits.
90. **Blue edges when zooming out.** The sea's waves were only drawn along the coast, so further out
    the screen showed the plain sea colour; and in 4c the waves were part of the still drawing that
    only gets scaled while zooming, so zooming out left its edges bare. Now the open sea is a wave
    pattern tiled over the whole screen in one fill, anchored to the island's grid (it pans, zooms
    and turns with the island; the land covers it), drawn at the camera itself even mid-zoom. Drawn
    as hundreds of separate marks it cost the frame rate (pinch 50 → 32 fps, pan 59 → 40); as one
    tiled picture it costs nothing measurable.
91. **Tap-to-zoom** is one 0.7 s ease-in-out move of position and zoom together (`visitGlide`): no
    redrawing part-way (that showed as a step), no bounce of the building (it was drawn again over
    its neighbours mid-zoom), touches ignored until it lands, and any glide in progress cancelled.
    The ground and buildings are drawn sharp again once it lands.
92. **The selection ring** was drawn after the ground, and far out the buildings are baked into the
    ground, so it lay on top of them (and the move up to a building starts from that far-out
    drawing). Far out, the building and its neighbours are now drawn again over the ring, inside the
    ring only; close in they're already drawn after it. A pixel test checks the building hides it.

### Section 4d measurements (iPhone 17 simulator, full Bible, quiet machine)

| | 4c | 4d |
|---|---|---|
| Pinch zoom (`-autoZoom`), average / slowest second / worst frame | 50 / 26 fps / 399 ms | 50 / 28 fps / 354 ms |
| Pan (`-autoPan`, zoom 3) | 59 fps, worst 58 ms | 60 fps, worst 64 ms |
| Pan, cold island, zoom 5 (warm-ahead on / off) | 26 fps, worst 1.8 s | 49–55 fps, worst 68–130 ms |


93. **Section 4e: why the island vanished when zooming out.** The cause was Section 4c's
    scale-only zoom (`IslandView.swift`: `pinchChanged`, `redrawStillIfStretched`, `warmStill`).
    While zooming, the ground and Places kept the drawing made at the camera where the zoom started
    and were only scaled; that drawing covers just the screen as it was then. Zoomed out, that
    rectangle shrank in the middle of the sea, and the redraw at the new camera waited until every
    picture for the new zoom had been rendered in the background; `IslandRenderCache.prewarm` only
    counts as done when a pass renders nothing new, so with pictures being evicted (more likely on a
    phone) it could wait indefinitely. Reproduced on the simulator with `-autoZoomOut` (DEBUG: from
    `-islandZoom` close in, pinch all the way out once): the frames show the shrinking patch, and the
    rest only appeared about a second after the pinch ended.
94. **Now:** the scale-only drawing is gone. The ground and Places are worked out from the camera's
    position and zoom on every frame, pinches included. A picture this zoom hasn't rendered yet is
    drawn from the nearest zoom that has it (scaled into place) and rendered in the background one
    per screen refresh, redrawing as each lands (`IslandRenderProgress`); only if no zoom has it is
    it rendered on the spot. Far out, where the buildings are part of the ground, any ground standing
    in from a closer zoom gets its buildings drawn on it (from their pictures, or directly) until the
    far-out chunk is ready. So land and buildings on screen are never left out, during or after a
    zoom. Detail level still waits for the zoom to settle. Tests pinch right in and out, and
    tap-to-zoom up to a building and back, at all four turns from a cold cache, with no background
    rendering in between (the worst case), and check every frame draws ground under every tile in
    view and every Place in view. (People are drawn every frame from the camera and were never
    affected.)
95. **Cost:** iPhone 17 simulator, full Bible, quiet machine. Pinch zoom averages 51 fps (4d: 50),
    slowest second 18–29 fps (4d: 28), worst frame 433 ms (4d: 354): the price of drawing at the
    live camera. Panning is unchanged at 59–60 fps.


96. **Section 4f: why people shook against the island.** In `IslandView.swift` (`PlatformScene.body`)
    the ground and buildings (`IslandGroundLayer`) were drawn in one canvas, at the rounded pan, and
    moved into view by `.offset(slide)`; the people (you, Bible characters, villagers), smoke,
    effects, birds and baskets were drawn in separate canvases inside the `TimelineView`, in screen
    space, with no offset. Their positions came from the same camera numbers, but by two routes: the
    `TimelineView` content is updated on the display's schedule, the ground when the camera state
    changes, so on a moving camera the people could be drawn from a camera a frame apart from the
    land's (worse the faster the pan or zoom), and any rounding of the ground's offset wasn't applied
    to them. Now everything on the island is one world: the ground layer, the dimming, people,
    effects, birds and baskets sit in one container inside the `TimelineView`, are all drawn in the
    ground's own coordinates from the same camera in the same update, and are moved into view by the
    one `.offset(slide)`. Only the Collect All flight (it flies to a button) and speech bubbles stay in
    screen space. People were already placed only from their grid position (plus walking progress)
    and are never culled or re-added while on screen (`LifeDirector` keeps them with a margin;
    Section 4). Tests check that through shaky pans, pinches and walking, at all four turns, each
    person keeps exactly their place on their tile in the world's coordinates; those coordinate rules
    held before too, so the change is in how the layers are put on screen, which a unit test can't
    see: it needs checking on a device.
97. **What else could move the camera, checked:** a drag, a pinch and a glide each cancel the others,
    so the camera is written by one of them per frame; a pan is split exactly into the rounded part
    the world is drawn at and the slide, and that slide is now applied once to the whole world (the
    sea uses the same value). The pan follows the finger exactly (tested). Nothing else nudges it.
98. **Tests that render many pictures run one at a time** (`ImageRenderingTests`, `.serialized`). In
    parallel, the zoom-out coverage tests filled the shared picture cache with hundreds of megabytes
    while pixel tests rendered their own, and `ImageRenderer` returned blank images, failing the
    selection-ring and sea tests at random. (In the app the cache holds one view size and measured
    about 150 MB with a full Bible, per the note in `IslandRenderCache`.)
99. **`-autoPan`** (DEBUG) now circles around where it starts, so `-islandPan` can start it elsewhere.

Simulator, full Bible, quiet machine, after 4f: pinch zoom 50 fps average (slowest second 19, worst
frame 433 ms); pan 59 fps (slowest second 57, worst frame 71 ms). Same as 4e.


100. **Section 4g: why zooming out glitched (Time Profiler first).** A full zoom-out from close in
    (`-islandZoom 8 -autoZoomOut`, 4f build): 505 ms of main-thread work in the 1.3 s pinch, of which
    211 ms rendering ground chunks (`IslandRenderCache.render` → `IslandPainter.drawTiles`), 126 ms
    re-planning the ground layer each frame (`IslandRenderCache.frame`) and 58 ms in
    `IslandWorld.itemsOver`; then `PlatformScene.warmNextTurns` rendered the next quarter turn's
    pictures (224 ms in the next 1.5 s). The renders were the glitch: Section 4e renders pictures "in
    the background" one per frame, but that is still the main thread, and far out a chunk with the
    island's buildings baked in took 300–600 ms on its own, so each was a long frame.
101. **Now:**
    - **Nothing is rendered while the camera moves** (`IslandRenderCache.interacting`: a finger down,
      a pinch or a glide). Stand-ins come from any zoom that has the picture, and when the island
      first appears a whole-island overview (zoom 1) is made, so there's always one. A Place with no
      picture anywhere is drawn directly meanwhile. The pictures are made once the camera stops.
    - **Far-out chunks are made in slices**, one per frame: the ground, then the baked buildings and
      trees a dozen at a time, each over the last, combined with plain Core Graphics. A slice takes a
      few milliseconds; the chunk shows only when complete (the stand-in until then). Warming ahead
      (the next quarter turns, the startup preload) queues far-out chunks the same way.
    - **Far-out chunks are rendered at 1×** instead of 2× (a quarter of the pixels; too small on
      screen to tell). Zoom levels change only when a zoom settles (nothing is rendered mid-gesture).
    - **Far out, less is drawn and nothing invisible moves**: no birds; once villagers have faded,
      the people layer's frames and the surf's animation pause (`LifeDirector.isIdleFarOut`).
      Villagers were already hidden far out, buildings already single baked pictures, and the figure
      cap (30) already in place; levels switch with the existing two-threshold buffer.
    - **First pan:** when the island first appears, the overview and then the ground and Places a
      screen beyond the starting view each way are made between frames while nothing moves; warming
      the next quarter turn now waits 1.5 s after the camera stops (was 0.6 s), so a render doesn't
      land on the first frames of the next pan.
    - Not done: rendering off the main thread. SwiftUI's `ImageRenderer` and the painters'
      `GraphicsContext` only work on it; that would mean rewriting the ground painter in Core Graphics.
102. **Measurements** (iPhone 17 simulator, full Bible, quiet machine; per second of the run, frame
    rate / worst frame; fresh launch each time):

| | 4f | 4g (two runs) |
|---|---|---|
| Zoom-out, the 3 s after the pinch | 36 / 128 ms, **4 / 400 ms, 5 / 483 ms** | 38–40 / 67–83 ms, 6–7 / 450–467 ms, **52–53 / 49–50 ms** |
| First pan (starting 2 s after launch) | 57 / 49, 55 / 35, 60 / 18 ms | 52–53 / 43, 56–57 / 33, 60 / 17.5 ms |

    After the pinch, 4f spent two seconds at 4–5 fps; 4g has one bad second and is back to 52 fps.
    The worst single frame is still about 450 ms on the simulator, but Time Profiler shows no
    main-thread block that long (at most about 130 ms of work in any quarter second, spread over
    frames), so it's the simulator drawing the new pictures as they land; it needs checking on a
    device. Pans and the first pan are as before. Tests: a full pinch out renders nothing mid-gesture
    (all four turns), less is drawn far out, detail switches with a buffer, and after the island
    appears a first pan a screen each way needs nothing new. DEBUG: `-autoPanAfter <s>` delays
    `-autoPan`, which now counts as a moving camera.


103. **Section 4h: why zooming back in showed a blurry copy behind the sharp island.** In
    `IslandRenderCache.plan`, a ground chunk not yet rendered at the current zoom is drawn from
    another zoom meanwhile (Section 4e). That stand-in was taken from any zoom, so close in it was often
    a far-out chunk (or 4g's overview) with the buildings baked in, under the sharp Place pictures drawn
    on their own: a blurry copy of every building behind the sharp one. Stand-ins were also drawn whole,
    not just in the gap they fill, so they showed through the transparent parts (sea, sky above the
    land) of the chunks around it; and far out, buildings drawn on a ground-only stand-in weren't kept
    to it, so one on its edge could be drawn on top of its own baked copy next door.
104. **Now each part of the island has exactly one picture at a time:** a stand-in is only ever one
    drawn the same way (close in, ground alone; far out, ground with buildings, or failing that ground
    alone with its buildings drawn on it); every stand-in is clipped to exactly the gap it fills
    (`Frame.ground[].clip`), and buildings drawn on a far-out stand-in are clipped to it
    (`Frame.layerClip`). There's no crossfade; a chunk's own picture replaces the stand-in in the
    redraw where it's ready. When the island first appears it makes two overviews: the ground alone
    (a handful of pictures; the stand-in close in) and then, in slices, the ground with the buildings
    baked in (the stand-in far out). Tests zoom fully out and back in, by pinch and by tap-to-zoom, at
    all four turns, mid-gesture (stand-ins everywhere), and check every frame: no baked stand-in close
    in, no two ground pictures overlapping, and no building drawn over its baked copy. With the old
    stand-in choice put back, the test fails at every turn.
105. **Found on the way: 4g's startup preload never finished.** It made the overview with every
    building baked in (hundreds of slices for a full Bible) and re-planned the whole island every
    frame while waiting, so for a minute or more after launch the app ran long frames and one CPU core
    near 100% (seen as an app left running at 70–100% CPU for 11 minutes). Now the ground-alone
    overview comes first (a few pictures), nothing re-plans while pictures are still being made, and
    the area prepared around the first view is half a screen each way. A plain launch left alone
    settles at about 9–10% of a core (the island's own animation).
106. **Why dragging glitched, and the hand-off on release** (`dragGesture` in `IslandView.swift`):
    the first 10 points of a touch tell a tap from a pan, and when the finger passed them the camera
    jumped to the start plus the whole translation: a 10-point leap in one frame at the start of every
    pan. On release, the glide aimed at 0.6 × SwiftUI's predicted end point, not the finger's speed,
    so it sped up or slowed down as you let go. Now `DragPan`: the camera follows the finger 1:1 from
    the gesture's translation (not added-up steps), starting where it was the moment it became a pan
    (the slop is taken off, as UIScrollView does), and the glide (eased out) starts at exactly the
    finger's speed (`velocity × duration ÷ 3`). Checked: the camera is set once per frame by one owner
    (a drag, pinch or glide; each cancels the others), nothing is rendered mid-gesture (4g), and no
    leftover glide runs during a drag. Tests: slow, medium and fast drags move the island exactly as far
    as the finger with no leap; the glide starts where the finger left it, at its speed, and lands on target.

### Section 4h measurements (iPhone 17 simulator, full Bible, quiet machine, same day, same scripts)

Per second of each run, frame rate / worst frame. The simulator was slower than in the 4g notes'
runs (and the 4g build has the preload problem above), so both are measured again here.

| | 4g | 4h |
|---|---|---|
| Zoom-out (`-autoZoomOut` from zoom 8) and after | 18/246, 37/50, 32/108, 17/183, 35/70, 37/100 ms | 35/141, 38/67, 28/83, 19/150, 37/50, 44/83 ms |
| First pan, from 2 s after launch | 22/117, 35/53, 57/33, 44/72, 39/62 ms | 39/77, 41/67, 52/47, 51/35, 39/68 ms |
| Pinch in and out (`-autoZoom`): average, slowest second, worst frame | 40 fps, 11 fps, 450 ms | 37 fps, 4 fps, 350 ms |
| Pan (`-autoPan`, zoom 3) | 60 fps, worst 33 ms | 59 fps, worst 34 ms |
| Idle CPU after launch | about 100% of a core for minutes | about 10% |


107. **Section 4i: the shake fully zoomed out, measured.** Recorded pans and a still island were
    compared frame by frame: two parts of the island and the sea moved by the same pixel shift in
    every frame but one (off by a pixel), and a still island doesn't move. So nothing moves out of
    step and nothing is rounded differently (the pan is split exactly; one offset moves the world).
    What it was: dropped frames (judder). The people layer (`IslandView.swift`, the canvas in
    `PlatformScene.body`) is a full-screen canvas that was redrawn every frame of a pan with almost
    nothing in it far out, and the avatar's wandering (`wander`) kept the animation clock, and so that
    redraw, running. Now the layer is redrawn only when what it shows changes (`KeyedLayer`,
    `PeopleLayerKey`: a pan within a step only moves it, like the ground), the avatar doesn't stroll far
    out, and the ground and sea are cached as GPU textures (`.drawingGroup()`). Simulator, zoom 1 pan:
    50–52 fps (slowest second 34–44) before, 54–55 (slowest 44–50) after; close in 60. `-autoPan` now
    steps once per screen refresh (a fixed sleep drifted against the display and looked like judder).
108. **Cloud loading screen** (`CloudCover`, `LoadingGate`): soft pastel clouds cover the island when
    the app opens and on friend and group islands. The island is built under them a moment after they
    appear; its preload first makes, at up to 40 ms a frame (nothing visible to keep smooth), the
    whole-island overview and every picture the first view needs, then reports ready (`onLoaded`).
    The clouds part once it's ready and a dozen frames in a row have been quick, never sooner than
    0.9 s, never later than 8 s, drifting off the sides over 1.2 s (fading with Reduce Motion). Work
    after that (half a screen around the view, the far-out baked overview) waits until they've gone.
    Simulator, full Bible: ready about 2.7–2.9 s after launch, clouds clear at 4.2–4.9 s. The new
    growth reveal plays after they clear. Also fixed: an island not yet built (signature 0) reported
    ready at once.
109. **Not done in 4i (usage limit reached):** for the first ~1.5 s after launch the system launch
    screen (plain cream, `LaunchBackground`) shows before the app's first frame, so the clouds appear
    after it. Planned: lay the clouds out at fixed distances from the screen's centre and use a
    picture of them as the launch image, so the clouds show from the first moment with no visible
    hand-off. Also not measured: the first pan right after the clouds clear (the 4g test covers that a
    first pan near the starting view needs no new pictures).


110. **Section 4j: glitch frames while panning — what was looked at.** Recorded pans on the simulator
    were checked frame by frame for a wrong picture or a jump (`glitch.swift`: best shift and match of a
    patch between consecutive frames). With the tool's own bug fixed (it scored a cut-short search
    against the wrong sample count), no frame shows a wrong picture or a jump beyond the recorder's own
    dropped frames; the device glitches don't reproduce on the simulator. Three causes in the code that
    can produce exactly them were fixed instead:
    - **Pictures on screen evicted mid-pan** (`IslandRenderCache.plan`). The picture cache is an
      `NSCache`, which iOS empties at any moment under memory pressure (likely on a phone, not on a Mac
      simulator). The next pan frame then found the on-screen chunks and Places gone and drew stand-ins
      from another zoom (blurrier, or with the buildings baked in) until the pan stopped: random wrong
      images. Now the pictures drawn in the last frame are held outside the cache (`held`), so what's
      on screen can never vanish. A test empties the cache mid-pan and checks no stand-in is drawn and
      nothing is rendered (it fails with the hold removed).
    - **People a frame behind** (`PeopleLayerKey`, 4i). The people layer was redrawn only when its key
      changed, and the key had the animation clock but not where anyone stood: someone setting off
      between ticks (a walk, a visit) kept their old spot for a frame. The key now includes everyone's
      position in the world's own coordinates (unchanged by a pure pan, so pans still don't redraw it).
    - **`.drawingGroup()` on the ground and sea** (4i) rendered them into offscreen GPU textures that
      can update a frame after the world's offset moves: one frame of the old picture in the new place
      (a jump of up to a pan step). Removed (its gain was small: 52 → 54 fps zoomed out).
    The camera is set in one place per frame (a drag, pinch or glide; each cancels the others), and
    entities are drawn from the same camera, in the same update, in the same world as the land (4f).
111. **Turning zooms out first** (`RotatePlan`, `turn(by:)`): from closer in (or panned away), the
    rotate buttons or a twist first ease the camera out to the whole island (0.5 s), then turn, and it
    stays at the whole island; already there, it turns at once. Touches, and further turns, are held
    until the turn has finished. Checked on the simulator from zoom 3: out, turned, stayed out.
112. Simulator, full Bible, measured after the loading clouds have gone: pan (zoom 3) 58 fps, slowest
    second 50; pinch zoom 40 fps average, slowest second 30, worst frame 82 ms. (Measuring from launch
    now includes the cloud cover, when frames are deliberately long under the clouds.)


113. **Own-Bible reading without photos.** Supersedes note 29: every chapter offers
    "I read this in my own Bible", secondary with loaded text and primary without it.
    It opens the existing quick question/reflection for that chapter directly, preserving the
    manual path's checked-read behavior without a picker or timer. Camera capture, photo selection,
    Vision detection, optional photo saving and the automatic "Read in my own Bible." journal note
    are removed, along with the camera permission description. Reader-written reflections still
    save through the existing question flow. ReadingPhoto, SchemaV2, the migration plan, existing
    photos, journal entries and reading history are unchanged. Strictness cases, defaults,
    descriptions, grown-up sum, timing values and shared gate helpers are unchanged; redesigning
    Strict mode is outside this decision. No-text screens point to the own-Bible option and
    suggest connecting to the internet. Release behavior on an iPhone still needs owner checks.

114. **Journal shelves, round A (data only).** V1 and V2 now own frozen JournalEntry
    definitions. V3 adds JournalShelf, JournalNotebook, and optional notebook/verse links;
    every relationship nullifies in both directions, never cascades. Existing properties keep
    their names and types. The app opens V3 through the lightweight migration plan, then files
    unassigned entries synchronously before creating ContentView. DEBUG seeding runs first.
    The default shelf is "My journals", with Bible-book journals and "My notes" for free entries.
    Filing is repeatable and preserves existing notebook assignments, entry fields and photo links.
    Unknown legacy book IDs keep their ID as the journal name instead of dropping the entry.
    Current shelves, interiors, badges and Library growth still group/count exactly as before.
    JournalStore.save trims and rejects blank notes, saves to the chosen notebook and never
    records reading. The three existing entry writers use the default destination until round B.
    ReflectionCard and JournalEditor retain text on save failure; a partly saved reflection retries
    only unsaved answers. ReadingQuestionView still counts after a note-save failure at the same
    time as before; an island notice reports the unsaved note after the reading flow closes.
    Tests cover V2 migration, exact old fields/photo data, filing and reopening on disk, repeatable
    backfill, non-cascading deletion, default destinations, verse references and note-only saves.
    Final Debug suite: 283 passed; the only failure is the owner-accepted pre-existing
    HeldPictureTests.survivesMemoryWarning (PanGlitchTests.swift:64). The unchanged LibrarySummary,
    ObjectInsight and Library tests pass. Frozen V2 also reproduces an in-memory-store quirk where
    updated reads as the reference-date epoch after saving; backfill tests compare persisted
    snapshots, while disk migration tests verify exact timestamps before and after filing.
    The command-line Release attempt stopped before compilation: sandbox access to DerivedData
    and CoreSimulator was denied. Physical iPhone Release upgrade checks and save-failure UI
    checks remain for the owners.

115. **Owner-approved chapter question import.** The eight approved Markdown exports in
    `QuestionSource/` are converted by `swift Tools/QuestionMarkdownImport/main.swift` into a
    staging folder before the 66 bundled book files are replaced. The approved export contains
    1,189 chapters / 9,512 questions, eight per chapter (three Easy, three Medium and two Hard),
    with no unmapped books or parse failures. Multiple-choice answer positions use the converter's
    fixed seed and finish evenly at 1,528 each for A, B, C and D. The app loads one JSON book
    at a time into its in-memory cache; each quiz still chooses three questions and builds
    fill-in chips then.

116. **Island rotation removed (one fixed angle) to prepare for sprite art.** The island now
    always uses the former turn-0 projection. Rotation controls, twist gestures, turn animation,
    edit-mode footprint rotation, rotation-only debug flags, quarter-turn cache keys, odd-turn
    mirroring and rotated asset lookup were removed. Existing camera and footprint rotation values
    remain stored but are ignored; no schema or reading history changes.

117. **DEBUG sprite-base export.** Settings → Developer and `-exportSprites` write the current
    code-drawn island pieces to `Documents/SpriteBases/` as 256 × 384 px transparent PNGs, with
    `index.csv` and a cream contact sheet. The exporter temporarily forces `obj_` assets back to
    code art and resets the DEBUG switch after the run. Remove `SpriteBaseExporter.swift`, its
    Settings button and launch argument before release if sprite authoring is complete.

118. **Stage 19: timer off, one Strict switch and quiz Skip.** Supersedes the earlier reading
    setting and timer decisions in `NOTES.md:92–103`, `NOTES.md:324–350` and
    `NOTES.md:367–385`. The reading timer code remains in place, including its pace math in
    `ReadingGate.timedMinimumSeconds`, but `ReadingGate.readingTimerEnabled` is deliberately
    `false`; `minimumSeconds` is therefore zero while the last-page gate remains required.
    The ring, countdown, Keep reading state and DEBUG required-time label are hidden while the
    switch is off. A new `reading.strictMode` Boolean replaces the three-level UI; the legacy
    `reading.strictness` key is retained only for the one-time migration, recorded by
    `reading.strictMode.migrated`. Legacy `strict` maps to on; `relaxed`, `standard`, empty and
    unknown values, plus new users, map to off. The migration runs in `MyApp.init()` before any
    view reads the setting, and never overwrites a later user change. Strict is off by default for
    every profile, including Kids, and no grown-up sum is involved. With Strict off, the quiz's
    top-right Skip item appears for questions and reflections in both normal and own-Bible flows;
    it uses the existing count path, creates no QuizPass and saves no reflection. Strict on keeps
    questions and reflections required. Back to reading still does not count. No SwiftData schema,
    reading-history, island, Library or GameProgress rules changed. The request to add a
    press-and-hold button is a separate later stage and is not included here.

119. **Stage 5: hold to say “I read this.”** The normal reader's end-of-chapter action is now a
    1.5-second press-and-hold in `HoldToFinishButton.swift`. Its brown fill animates across the
    light card track, releases before completion animate back to empty, and Reduce Motion uses a
    full-colour fade instead of a sliding fill. A light impact starts the hold and a heavy impact
    confirms completion; early releases are silent. VoiceOver exposes “I read this” with the
    finish hint and completes immediately through its action. The old ring/countdown `FinishButton`
    remains behind `ReadingGate.readingTimerEnabled`, including its `canFinish` gate. No schema,
    reading-history or chapter-count rules changed.

120. **Stage 5b: slim hold bar and chapter-read cover.** The normal reader's hold control is a
    48-point capsule with 12-point side insets; its former square shape came from an unconstrained
    `GeometryReader` and `minHeight` frames. Completion now announces the chapter, floods brown
    from the button's anchor-resolved centre over 0.45 seconds, holds the checkmark moment for one
    second, and fades into the existing question/reflection sheet over 0.35 seconds. The sheet is
    opened transactionally without presentation animation under the same cover, so there is no
    reader flash or sheet slide. Reduce Motion fades the cover in instead of growing the circle;
    the cover blocks input while visible. Tests cover exactly-once cover/finish completion and
    early-release no-op behavior. No schema, reading-history or chapter-count rules changed.

121. **Stage 5c: one chapter-read cover and standard hold button.** The hold control now reuses
    `PrimaryButtonStyle`, including its 52-point height, 18-point continuous corners, padding,
    headline font and standard colors; the brown progress sweep is clipped inside that shape.
    The chapter-read cover remains over the reader for its flood and hold, fades out, and only
    then presents the question/reflection sheet with the normal sheet animation. The duplicate
    cover inside the sheet and the disabled sheet transaction were removed. No schema,
    reading-history or chapter-count rules changed.

    Stage 5d found that wrapping the hold view in a `Button(action: {})` caused the Button's
    gesture handling to compete with the outer long-press gesture: the fill updated, but the
    long-press completion was not reliable on device. The shared primary-button appearance is
    now a reusable modifier, so the hold view keeps the same look without a Button wrapper.

122. **Stage 25 scene-frame measurement and remaining limit.** Scene shadows were removed from
    the scene renderer; `shadowWidth` remains decoded but is unused for drawing. A DEBUG-only
    headless benchmark draws a fully built island with 18 scene books and six villager/occlusion
    cases at far, middle and close zooms, with a scene-off switch. On the test iPhone 16 run,
    scene-on versus scene-off averaged 2.65/1.29 ms at zoom 1, 2.66/1.33 ms at zoom 4 and
    2.72/1.39 ms at max zoom (about 2.05×, 1.99× and 1.96×; not within the 25% target).
    Before the fix, repeated automatic tall decisions caused 174/120/66 opaque measurements;
    after caching active events and tall decisions they were 0 at all three steady-frame zooms.
    Scene occlusion now uses current-scale-bucket tall-piece pictures, and the direct all-scene
    launch prewarm was removed. No scene-picture renders or alpha/opaque measurements occurred
    in the measured steady frames; tall-layer redraws were 27 on versus 63 equivalent ordinary
    tall redraws off. The remaining gap is the cost of drawing scene content in this synthetic
    headless comparison; no additional non-approved optimization was attempted.

## Round: built-in ASV (stage 1 of public-domain Bibles) (Nov 2026)

123. **The complete ASV is built in and offline.** The source is eBible.org's public-domain
    `eng-asv_usfm.zip` (`https://ebible.org/Scriptures/eng-asv_usfm.zip`, details at
    `https://ebible.org/details.php?id=eng-asv`). `LocalBibleService` loads one book only when a
    chapter in it opens and holds up to three decoded books in `NSCache`, which can discard them
    under memory pressure. `RoutedBibleService` sends ASV to that service and NIV/NLT/CSB to
    `APIBibleService`; the views still use only `\.bibleService`. ASV never calls the network and is
    never written to `Application Support/BibleText/`. A fresh install, no key, or no available API
    translations chooses ASV; an available saved choice is preserved.
124. **Development-time import.** `Tools/BibleImport/import_bible.py` uses only Python's standard
    library. The source archive belongs in gitignored `Tools/BibleSources/`. From the repository root:
    `python3 Tools/BibleImport/import_bible.py Tools/BibleSources/eng-asv_usfm.zip ASV`.
    The deterministic output is 66 files in `Promised Land/Bible/Texts/ASV/`, named
    `ASV_<USFM BOOK>.json`. Each file is `{ "chapters": { "1": { "verses":
    [{ "n": 1, "t": "…" }], "title": "…" } } }`; `title` is optional. The importer keeps the
    source verse numbers, rejects non-integer or duplicate verse numbers, strips notes,
    cross-references, headings, word metadata and paragraph markup, and retains all 116
    straightforward Psalm `\d` titles. No verse-numbering quirks were found in this source.
125. **Size and resource naming.** The 66 JSON files total 4,631,076 bytes (4.5 MiB on disk), below
    the roughly 6 MB compression threshold, so they are not compressed. Xcode's synchronized group
    flattens JSON resources into the app bundle. Plain `JOB.json` collided with the existing
    `Questions/job.json` on the case-insensitive build filesystem, so every built-in Bible resource
    must be named `<TRANSLATION>_<BOOK>.json` (for example `ASV_JOB.json`). Tests check that bundle
    JSON names are unique and that every catalogued built-in translation has all 66 prefixed files.
126. **Adding KJV or BSB later:** put its approved public-domain USFM zip in
    `Tools/BibleSources/`; run the same script with its abbreviation; add the generated prefixed
    files; then add one `TranslationCatalog.Entry` (name, abbreviation, `.bundled(folder:)`, and
    end-of-chapter notice) in `BibleService.swift`. Do not add API ids, cache paths, view cases or
    project folder settings. Run the corpus, exact-source, markup, offline, resource-name and
    reading-session word-count switching tests. The retained small `SampleText` and
    `BundledBibleService` remain for deep dives, existing review records and direct API-service
    fallback tests; they were not deleted.

## Round: Formatted built-in Bibles (stage 26) (Nov 2026)

127. **Built-in text keeps source formatting.** The standard-library importer now stores each
    chapter as ordered blocks (`p`, `m`, `pi`, `nb`, `q1`–`q3`, `d`, `qs`, `qc`, `ms`, `s`, `b`)
    containing verse markers plus plain, supplied-word and words-of-Jesus runs. `LocalBibleService`
    exposes those blocks and derives the old flat verse list from them, so the existing reader,
    reading timer, questions, gate, search and copy paths keep using the same interface. API.Bible
    chapters have no layout yet. No SwiftData or saved-choice key changed.
128. **Three complete offline translations.** ASV uses eBible.org `eng-asv_usfm.zip`, KJV uses
    `eng-kjv2006_usfm.zip`, and BSB uses `engbsb_usfm.zip`. Only the 66 Protestant books are
    imported. The generated sizes are ASV 5,091,093 bytes, KJV 5,151,373 bytes and BSB 5,585,425
    bytes: 15,827,891 bytes total, 11,196,815 bytes more than the former flat ASV. This is below the
    approximately 20 MB limit, so the resources remain uncompressed one-book JSON files.
129. **Source cleanup and parity.** Footnotes, cross references, Strong's data, parallel-passage
    lines and unused markup are removed. ASV's stray `[` before Selah is stripped and Selah is a
    separate `qs` block containing exactly `Selah`. The derived ASV text matches the previously
    shipped corpus except for Selah and 21 Psalm 119 stanza-ending verses: the old importer had
    incorrectly appended the following Hebrew letter heading to verses 8 through 168. Those 22
    headings are now `qc` blocks. The source verse numbers are retained; 16 empty ASV verse markers
    remain empty rather than being renumbered or invented, and every chapter still contains text.

## Round: New reading screen (stage 27) (Nov 2026)

130. **The reader is one continuous scroll.** `ChapterReaderView` now presents
    `ContinuousReaderView` instead of `PageReaderView`. A lazy stack renders the stage 26 passage
    blocks as paragraphs, indented poetry, Psalm titles, Selah, acrostic headings, Psalms book
    dividers, source section headings and KJV colophons. API chapters fall back to one block per
    verse. The existing `ReadingSession`, question/reflection sheets, own-Bible action, deep dives,
    hold-to-finish control, chapter-read cover and footer actions remain the gate and completion
    path. “Reached the end” now latches once when the final display block first becomes visible,
    instead of when the last page is selected.
131. **Reader appearance is saved separately.** Cream, Clay and Night use reader-only tokens;
    text size, serif/sans, paragraph/verse layout, verse numbers, source headings and supplied-word
    italics use new `reader.*` UserDefaults keys. Literata and Bricolage Grotesque are bundled and
    registered in `Info.plist`; their SIL licence notice is in Settings → About. The design-source
    Clay secondary and Cream faded pairs did not meet the prompt's WCAG thresholds (4.05:1 and
    2.51:1 respectively), so readable text uses the nearest existing theme ink for those roles.
    Clay accent was later lightened to `#FFDDC9`; it now passes 4.5:1 on the Clay page and is used
    directly for verse numbers, links and the drop capital.
132. **Reader controls pause reading time.** The top controls and progress pill fade while moving
    down and return while moving up or after a tap. Opening Aa, formatting or chapter choices marks
    the text covered, so the existing reading clock pauses just as it does for questions and deep
    dives. The bottom estimate uses `ReadingGate.wordsPerMinute` rather than a second pace.
133. **Psalm 119 Simulator check.** On the 402 × 874 iOS 27 Simulator, ASV Psalm 119 loaded as
    lazy continuous blocks and scrolled smoothly in the two manual swipes exercised. Scrolling
    down hid both control bars, scrolling up restored them, and Aa showed size, theme, font and
    More controls. That check found and prompted fixes for three issues: the progress pill covering
    text, visible-verse progress lagging after a reverse scroll, and bidirectional layout reversing
    Hebrew acrostic headings. No trustworthy `-perfLog` fps, slowest-second or worst-frame figures
    appeared in the captured logs, so none are claimed. A physical iPhone 11 / SE was not measured.
134. **Stage 27 final visual check.** On the 402 × 874 iOS 27 Simulator, Clay verse numbers use the
    light accent; the chapter sheet covers the bottom edge; Psalm 119 poetry keeps wrapped lines on
    a hanging indent; and the existing finish, next-chapter and copyright area uses Clay colours.
    Controls hid after a downward scroll and returned after roughly 15 points upward or a tap. The
    island-origin Back check could not be exercised: the DEBUG `-openPlace genesis` launch route
    stayed on the island and its Canvas did not expose a tappable Place through accessibility.
135. **Reader scrolling no longer feeds control changes back into layout.** The continuous reader
    always reserves the full 64-point top and 82-point bottom control space, whether the overlay is
    visible or hidden. Focus mode reads two-point scroll buckets only while the phase is
    `interacting`, requires 0.3 seconds between visibility changes, and holds the controls visible
    while the finish area is on screen. Visible rows have stable identities and equatable content;
    the progress pill updates only when its reading-line verse changes and shows the chapter's last
    verse in the finish area. TextKit passage views skip identical configurations and cache their
    final height per width. A build-for-testing succeeded and the two targeted inset/counter tests
    passed. Release Instruments hitch measurements remain to be run; no physical device was
    measured.

## Round: Library and book opening pages (stage 28) (Nov 2026)

136. **The Library and every book share the reader themes.** The island's Read action now opens the
    themed Library hub. Its existing growth card, reading desk, catalog, journals, volume count and
    cached summaries remain in place; the shelves wrap seven spines per row and can be filtered by
    all books, books in progress or completed books.
137. **Book opening pages use one reviewed data file.** All 66 approved overviews decode once from
    the bundled `BookOverviews.json`. The book page and Library Continue card use the bundled
    `book_<bookID>` picture with a ground-coloured hill. A missing picture shows the ground colour.
    Key verses load through `BibleService` in the selected translation, with ASV as the offline fallback.
    No Bible wording is stored in the overview file.
138. **Reader position is lightweight, not reading history.** The last visible part-way verse is
    saved in `UserDefaults` per book and chapter. Reopening returns there with the Wheat marker and
    Welcome back pill; explicit verse jumps do not show it. This adds no SwiftData model or migration
    and cannot change checked reads.

## Round: Finishing a chapter (stage 29) (Dec 2026)

139. **One growth caption for reading and the island.** Rome approved using a book's authored
    scene caption when the growth step has one, falling back to the existing Place caption and
    its content gate. `ChapterGrowthStep` is the shared lookup for the end card, Chapter read
    card and reveal. Genesis's first step now says “The tree of life sprouts” in all three.
    Only reveal text changes: its steps, duration, focus, animation and saved growth are unchanged.
    Growth still follows distinct checked chapters in first-read order, not the chapter number.
140. **Finish screens use the reader themes.** The end card keeps copyright under the passage,
    previews the next growth, keeps the existing 1.5-second hold and brown flood, and offers an uncounted skip to the next chapter.
    The own-Bible action retains its existing visibility rule (hidden for built-in translations).
    Questions, true/false and fill-in-the-blank now share selected answer rows and Check answer.
    Wrong answers show Answer / Your pick and the reference's verse from the reader's selected
    passage. Read it again goes to that verse; Back to question restores the same set, index and
    checked answer. Next question continues after a wrong answer. The final question counts once.
141. **Reading can continue before returning to the island.** Counting keeps the normal
    `markLatestChecked` / `recordRead` paths and opens Chapter read. Next swaps chapters in the
    same reader; See it built closes reading so the existing accumulated reveal can play.
    +1 volume appears only for a first checked read. No SwiftData model, migration, reading gate,
    timer setting, Strict default, reread rule or saved reveal state changed. Written reflections
    still require two trimmed characters, use the existing journal picker/save path and count
    even on note-save failure. A failed save says “Reflection counted” rather than “Reflection saved”.
142. **Finish-screen contrast.** Cream, Clay and Night use the source theme colours. Dark text
    replaces light text on the hold button's gold progress fill so that pair passes 4.5:1.
    The new tests cover all finish screen text/fill pairs, including Answer / Your pick colours.
    The existing imported question set is kept intact: all answer options are shown even though
    the Missed mockup illustrates only three. Existing draft content badges remain visible in Debug.

143. **Question citations are read from the prompt, never guessed.** Rome approved the
    rewritten design rule: `QuestionCitation` parses the explicit citations in the question text,
    including single verses, hyphen/en-dash ranges, comma continuations, cross-chapter ranges
    and named cross references. The corpus test checks all 9,512 imported questions against the
    bundled ASV: 9,416 cite existing verses and exactly 96 have no verse citation. Those 96 show
    “Not quite. It's in <Book> <Chapter>.” without verse text; Read it again opens the chapter top.
    Ranges show every cited verse in the reader's translation and open the first verse. The
    reader retains its question session while showing a cited chapter, including another book.
    The selected passage or cached text is reused; an explicitly opened citation not already
    on the device is loaded one chapter at a time through the existing Bible service.

144. **Stage 29 verification.** The full Swift Testing suite passes 415 tests, including the
    entire citation corpus, count-once flow, reflection-save failure, first-read volume, final
    chapter navigation, shared captions, unchanged reveal beats and contrast in all three themes.
    Debug Simulator checks in Clay/ASV exercised early-release versus completed hold, missed
    answers and both citation/fallback returns, same-question resumption, three-question count,
    Next from Genesis 1 to 2, Strict hiding Skip, two-character reflection validation and saving,
    and hiding the volume chip on a reread. Read it again now uses an invisible line target inside
    long paragraphs; Genesis 1:27 is fully visible rather than below the screen. The overlay
    changes no text layout or reserved control space. Answer rows lock without system disabled
    fading so their readable feedback colours remain intact. Debug and Release builds succeeded.
    Clay screenshots cover the five stage screens. Long real questions and verses can scroll;
    the existing large-sheet host leaves an island strip above its top edge. See it built closes
    reading, but the existing avatar-update screen interrupted the subsequent reveal; playback
    itself and physical iPhone 11 / SE behaviour were not verified. No FPS measurements are claimed.

145. **The reveal comes first, and reading is full screen.** (Fixes the two problems noted in 144.)
    - `PresentationGate` (`PresentationGate.swift`, set by `ContentView`) holds anything that
      would present over a "see it built" reveal. From when `HomeView.showNewGrowth()` queues a
      reveal until it finishes or is skipped (both end through `onRevealStep(nil)`), the avatar
      update, a character's welcome and unlock banners all wait. Afterwards they show in this
      order: avatar update, then the character, then banners. A character's welcome also waits
      while the avatar update is on screen. With no reveal queued nothing changes. The welcome
      and banner calls moved out of the start of `showNewGrowth()` into `showArrivals()`.
    - Reading opens full screen, with no island strip above it: `.read` and `.chapter` in
      `HomeView` are now a `fullScreenCover` (the other sheets are unchanged; `activeSheetBinding`
      splits `activeSheet` between the two), and the reader opened from inside a Place
      (`InteriorView`) is a `fullScreenCover` too. Back and ✕ run the same closures as before, the
      island stays mounted underneath, and `islandCovered` counts reading as covering it. Checked
      in the reader's Cream, Clay and Night themes. Still a sheet with the island strip: a reader
      pushed inside the journey map, an Insight Card, the profile's journey sheet or a place's
      detail page, because those are pushes inside non-reading sheets. `readingSizing` in
      `PageReaderView.swift` is now unused.
    - Checks run: full suite `xcodebuild test` = **365 tests in 70 suites, all passing** (343
      `@Test` before this work on `main`, 22 added: 13 `ChapterFinishTests`, 5
      `PresentationGateTests`, 4 `QuestionCitationTests`; no test file was removed or disabled).
      144 says 415; that figure could not be reproduced. The log shows 354 passed test functions,
      365 as the run reports it and 386 counting every parameterized case. Treat 365 as the
      measured count. One expectation changed in `RevealTests`: the Ruth 2 caption is now
      "Ruth gleans in Boaz's field" (was "the barn is built"). In the Simulator (iPhone 18 Pro,
      Debug), a chapter opened from inside Eden Garden filled the screen; Back returned to the
      Place; closing the Place left the island underneath; after Genesis 3 the reveal played
      fully with nothing over it. The avatar-update and welcome waiting after a reveal is covered
      by `PresentationGateTests` only; neither was due in that profile, so it was not seen on
      screen. Physical iPhone 11 / SE not measured.
    - **The shared scheme must ship with `-seedAll` and `-openPlace genesis` unticked.** They sit
      in `Promised Land.xcscheme` → Run → Arguments, and the Run action is now set to **Debug**
      (it was Release) so those DEBUG-only arguments take effect. Before release: untick (or delete)
      both arguments and set Run back to Release, otherwise every launch seeds the Bible and
      jumps into a Place.

## Round: sync GitHub main with the Stage 27–29 reader

146. **First-time journey retained in the new reader.** The guided Library tap opens Psalm 1
    in the continuous reader. Tyler's reading and quiz guidance is retained, and counting
    advances to the first-Place reveal while keeping the themed Stage 29 completion screen.
    The presentation gate still holds arrivals behind reveals; the journey's closing bubble
    finishes before arrivals. Existing onboarding/avatar behavior and Settings features from
    both branches are retained. No schema or reading-history rules changed. NOTES, REVIEW
    and ART_ASSETS merged without numbered-entry clashes; no renumbering was necessary.
147. **Signing defaults belong to Rome.** Config.xcconfig defaults to PL_TEAM DDZ22PMRX2
    and PL_BUNDLE_ID com.Rome.PromisedLand. App and test targets resolve those settings;
    tests append .tests. Other developers copy Local.example.xcconfig to gitignored
    Local.xcconfig. Rome needs no local file. The unused project-level SNB4Z68T65 team
    remains unchanged as requested; target-level PL_TEAM overrides it. Tyler's display name,
    iPhone/iPad support and build number 1 are retained. REGISTER_APP_GROUPS is a Boolean,
    not a group identifier; no explicit entitlement, app-group or keychain-group files exist.
148. **Merge verification.** Xcode Build Project succeeded with no Local.xcconfig,
    resolving Rome's bundle ID and team. Full xcodebuild test on iPhone 17 / iOS 27.2 passed:
    375 tests, 430 executions including parameterized cases, no failures or skips; all nine
    FirstJourneyTests passed. Initial sandboxed command-line testing could not access
    DerivedData/CoreSimulator; the permitted rerun succeeded. Fresh-install Debug Simulator
    verification on a dedicated iPhone 18 Pro / iOS 27 passed onboarding, the welcome and Library
    spotlight, Psalm 1 in the new reader, both guidance bubbles, a full hold, all three questions,
    the chapter-read screen, island reveal, first-Place banner and Start exploring. The session
    was closed; no launch flags were saved. The new-art -seedAll check was not run because
    the prophet art is not bundled (note 149). No physical-device signing or Release flow
    was tested.
149. **Prophet art awaits Tyler's readiness confirmation.** The prophet sprites and scene JSON
    files are present in `Art/Sprites` but are not yet bundled into the app's assets and scene
    resources. Rome directed that this merge leave them unbundled. Tyler will confirm whether
    they are ready; importing and verifying them is a separate task.
150. **Question quotation labels need a later fix.** Some question quotations are labelled WEB
    while the reader shows ASV. This was observed during the fresh-install Psalm 1 walkthrough
    and is retained unchanged in this merge for a later fix.

## Round: Rereading and Seed to Harvest (stage 30, Dec 2026)

151. **Daily reread credit starts at an exact first-run instant.** `DailyReadRule.swift` stores
    `reading.dailyRuleFirstRun` through AppStorage before the app opens its store. Its shared helper
    keeps every earlier record and counts later records once per chapter per local calendar day.
    Every feature supplies its existing eligible set: GameProgress/crowns/journeys keep all reads;
    Place richness and Library volumes retain checked-read eligibility. Reading history, recordRead,
    undoLastRead, schema versions, migrations and crown castings are unchanged. Latest-read dates
    and streaks still use the original records, so an uncredited same-day visit remains in history.
    Profile and object-insight reread totals, interiors, reader tiles and Go to use the helper too.
    Counts are prepared once per view update rather than sorted again for every chapter tile.

152. **Investigation and completion handoff.** Relevant counting paths:
    - `Persistence.swift` GameProgress initializer/readCount/chaptersRead: total counts use eligible
      records; isRead and chaptersRead are distinct chapters. Crowns.swift minimumReads uses the
      smallest per-chapter count; earned crowns are that minus one, available crowns clamp to zero.
    - `CharacterJourneys.swift` JourneyProgress.make/journeyProgress: distinct required chapters via
      GameProgress.isRead, including legacy unchecked records. `Streak.swift` counts distinct local
      dates. `LibrarySummaries.swift` volumes and `HomeView.swift` chapterOrder use distinct checked
      chapters; the reveal's ordered growth remains unchanged. `IslandModel.swift` ReadTally.total
      supplies checked-read totals to PlaceGrowth.richness (`PlaceData.swift`).
    - `ReadingViews.swift` isRead keeps its existing any-record test for the finish button's
      read-before wording; its chapter tile/read-count UI uses checked reads. The Stage 27 tiles were
      only read/unread booleans. They now share SeedToHarvest's six levels, dots and Harvest star.
    - There was no dedicated book-complete screen: UnlockNotices generated a built:<book> banner.
      It granted no rewards or growth. Its See it action selected the island item and removed the
      notice. BookDone replaces that banner on the final distinct checked chapter. See the garden
      uses the existing Place-focus request and closes reading for the unchanged accumulated reveal.
      Other crown/richness/reward notices remain. Character welcomes still wait behind the reveal
      and avatar update; their rarity, 18/70/110 confetti scaling, reveal durations and Reduce Motion
      behavior are retained.
    Applying the daily cap retroactively would lower tiles, richness and crowns, and could leave
    cast crowns above earned crowns. The timestamp boundary and legacy regression tests avoid this.

153. **Reader and milestone screens.** A second counted checked read enables Your field, the next
    crown's progress and related character journeys. Field taps and chapter choices reuse the current
    reader when opened from a reread result. Reread chips and Fresh eyes are fixed reading content;
    controls retain their existing insets/show-hide behavior. Counted rereads show the old/new tiles;
    same-day rereads show Read again today; neither earns another volume. Harvest stays capped while
    later counted reads still advance crowns. BookDone and character welcomes use dark theme tokens.
    Try their look previews the named character and requires Use this look before saving the avatar.
    All 19 stage images and corresponding source themes were reviewed. Differences from mockups:
    field tiles have requested chapter numbers/dots/star; Growing uses dark #1A1008 ink because source
    white fails small-text 4.5:1; existing journey quote text/content gates are retained. Book/place
    names, next books, crown cycles and rarity are real data. Long content scrolls.

154. **Stage 30 verification.** Xcode Build Project (including tests) and the final Release Simulator
    build succeed. Full xcodebuild test
    on iPhone 17 / iOS 27.2: 384 tests in 72 suites, one failing test with two assertions. All Stage 30
    tests pass, including timestamp persistence, pre-launch-day reads, legacy counts/richness/crowns/
    journeys, daily grouping, nonnegative available crowns, six tile levels, reread outcome/volume
    rules, field threshold and contrast in Cream/Clay/Night. The sole failure is the unchanged
    QuestionCitationTests.entireCorpus: 8,994 parsed / 518 fallbacks versus expected 9,416 / 96.
    A separate untouched HEAD archive in /tmp reproduced it (four citation tests, same two failures).
    Earlier attempts included a sandbox/CoreSimulator denial and a test-bundle installation failure;
    the reported final run used isolated build output. The timestamp test compares the stored Double
    exactly and allows sub-microsecond Date epoch-conversion rounding.
    iPhone 18 Pro / iOS 27 Debug verification used a separate in-memory Stage 30 preview store:
    field taps, chapter-sheet opening/selection, reader control hiding/restoring, actual Common rarity
    and Ruth look preview were exercised. Six clean Clay screenshots are in Artifacts/Stage30.
    Result screens were inspected through fixtures; the approximately four-minute reading gate and
    the complete save/result/reveal flow were not exercised. No physical iPhone 11 / SE or Release
    runtime flow was measured. No new REVIEW items or biblical content were added.

## Round: Online translations (stage 31) (5 Dec 2026)

155. **Fixed online sources and key availability.** ESV uses Crossway's HTML passage endpoint;
    NIV (`78a9f6124f344018-01`, the NIV11 edition), NLT (`d6e14a625393b4da-01`) and CSB
    (`a556c5305ee15c3f-01`) use API.Bible JSON. These IDs were verified against Rome's directory
    response; the runtime `/bibles` lookup is removed by owner instruction, superseding note 49's
    original discovery approach. `Config.xcconfig` includes the ignored Secrets file. Info.plist
    forwards API_BIBLE_KEY as APIBibleKey and ESV_API_KEY as ESVAPIKey. Keys are never logged.
    A key makes its online translations available without a network call; without a key they show
    Coming soon in the grouped picker. ASV remains the default. No schema or stored-choice key changed.

156. **Formatting, notices and quotes.** API JSON nodes map paragraphs, poetry, headings, Psalm
    titles and words of Jesus to stage 26 runs. Unknown metadata is ignored; CSB's literal # line
    markers are removed. ESV HTML maps headings/paragraphs/indented lines/Psalm titles/Jesus spans;
    its API footnotes and both copyright options are disabled. Jesus text uses existing j runs and
    styling, with no new red-letter setting. Central notices live in BibleNotices; every chapter
    and Settings About use them, with ESV's esv.org link. The notices use Crossway's API terms and
    API.Bible publisher notices (CSB expanded to Holman's full 2017 credit line). References:
    https://api.esv.org/ and https://csbible.com/wp-content/uploads/2018/03/CSB_Pew_Bible_2nd_Printing.pdf.
    Look for, question evidence, deep dives, reading suggestions and memorising views label the
    actual translation. SavedVerseQuote performs no network requests; an unsaved choice uses ASV.
    Memorised history still stores the same reference, never a new ESV snippet. The existing share
    card shares island art/stats, not verses; the verse share-card feature remains stage 32.

157. **Saved-copy rules replace the old indefinite stale fallback.** API.Bible chapters are fresh
    for less than 30 days. Expired copies are removed on access and refreshed on opening; any failure
    shows ASV with the generalized offline banner. Fresh chapters never refetch. ESVChapterCache
    is the sole persistent ESV text cache, capped at 500 verses across all chapters; it removes the
    least-recently-opened chapters before saving and persists recency across launches. Online text
    never prefetches. URLSession uses an ephemeral configuration so HTTP responses do not create a
    second disk text cache. Built-in cachedChapter can load its book resource from disk, still using
    the three-book memory cache, so quotes always have an offline ASV fallback. Reading gate rules,
    counts, rereads, crowns, richness, island and journal persistence are unchanged.

158. **Stage 31 verification.** Final Xcode Build Project including test targets succeeds. Full
    test plan: 455 tests, 454 passed, one failed. All Stage 31 tests pass (eight saved response
    fixtures, paragraph/poetry/Jesus mapping, request options, cache reuse/expiry, ASV fallback with
    no key/network, persistent 500-verse LRU cap and quote labels/no HTTP). The only failure is the
    known untouched citation-corpus expectation: 8,994 parsed / 518 fallbacks versus 9,416 / 96.
    First full run also exposed array-valued API metadata and old quote-label test expectations;
    those Stage 31 failures were fixed before the final run. A focused intermediate run passed 19/19.
    Simulator Debug, iPhone 17 / iOS 27.2: John 3 and Psalm 23 in ESV/NIV/NLT/CSB, each in Cream,
    Clay and Night (24 combinations). All four chapter notices were checked; ESV's link opened
    esv.org in Safari. NIV → NLT through Aa → More → Translation retained the same passage around
    verses 12–13. The grouped picker displays publishers/checkmarks; its final accessibility rows
    expose names/abbreviations and selected traits, with mutually exclusive button actions.
    CSB Psalm 23's source # markers were found during this pass and fixed in the mapper; a fresh
    iPhone 18 Pro / iOS 27.2 run confirmed the corrected chapter without altering saved progress.
    DEBUG -bibleOffline verified cached NIV John 3 and ESV Psalm 23 stay in their translation,
    while uncached NIV/ESV John 5 show ASV with the correct banner and retry/stay buttons. This
    blocks Bible requests; it does not disable the Simulator/host network interface. Genuine device
    airplane mode, physical iPhone 11/SE, Release runtime, missing-key picker UI and expired-cache
    UI were not exercised; missing keys/expiry are covered by unit tests. No chapter completion,
    reset-progress, schema, signing or shared-scheme change was made. No new REVIEW items.
    On a real phone, open an online chapter, switch translation mid-passage, then use airplane mode:
    reopen the saved chapter and open an unsaved one; check the ASV banner and Stay on ASV/Retry.
    Recheck the picker with missing keys and the ESV link in Settings About before release.

159. **Stage 31 ESV launch crash and its fix.** `ESVChapterCache.init` did file work (reading the
    cache folder and trimming it) and crashed at launch when the folder was empty or missing. The
    fix: nothing touches files in `init`; trimming to the 500-verse cap happens only inside `save`;
    the folder listing is safe (a missing or empty folder is an empty list, never an error). Test
    `esvEmptyCacheFolder` in `OnlineTranslationTests.swift` covers it. Saved chapters, reading
    history and the cap itself are unchanged.

## Round: Verse actions and highlights (stage 32) (5 Dec 2026)

160. **Verse actions, Marker highlights, SchemaV6.** Press and hold a verse (0.4 s) opens the lifted-card
    menu: colours, sliders button, Copy, Share, Note. The held verse is found with TextKit at the row's
    width (like the scroll targets in `ReaderVerseLocation`); a press never touches the gate, counts
    or the verse counter. Highlights are `VerseHighlight` records (book, chapter, verse, base hex,
    translation, date) in **SchemaV6** (lightweight, additive; test opens a V5 store). The colour list
    (hidden presets, up to 6 own colours) and the "Same highlights in every translation" switch (default
    on) are `@AppStorage` (`highlights.*`); no CloudKit. On: the newest highlight shows whatever the
    translation, and removing clears the verse everywhere (an older colour would otherwise reappear).
    Off: only this translation's highlights show and removal affects only it. Display colour is picked
    per theme at draw time; custom colours follow the HlPicker script (tested to 7:1 on all themes).
    Rows now know the verse they continue (`PassageRow.inheritedVerse`), so a poetry line without a number
    highlights with its verse. Note saves a normal journal page (verse quoted first, verse range set) only
    on Save. Save image needed `NSPhotoLibraryAddUsageDescription` in `Info.plist`.
    Not in this stage: highlights/notes in the Library, Search in the menu. Differences from the mockups:
    marker corners are square (TextKit), and the drop capital's first letter on verse 1 is not highlighted.
    Verification: 469 tests, 468 pass; the one failure is the known citation-corpus expectation. Simulator
    (iPhone 17, iOS 27.2, Cream, Psalm 23 verse 6): menu, highlight across wrapped poetry lines, remove,
    colour sheet, Share card, Note sheet and Cancel were seen working. NOT checked: Clay/Night, John 3,
    switching translation, VoiceOver action, Psalm 119 smoothness, real device.

## Before monetizing

- These online translations are used under free non-commercial terms (Rome, 5 Dec 2026). Before
  ads, subscriptions, in-app purchases or a price, Rome must obtain a Crossway licence for ESV,
  a Biblica licence for NIV, and API.Bible Pro for NLT/CSB. Recheck publisher terms before launch.
- API.Bible has one shared 5,000-call monthly allowance across all users. The DEBUG usage counter
  is per installation, not an aggregate quota service. Cache fresh chapters, refresh at 30 days,
  and never prefetch/download whole books. Server errors and exhausted quotas fall back to ASV.
- Crossway allows at most 500 verses in local storage; general API terms also mention half-book
  restrictions, 500 verses per request (or half a book, with exceptions for one-/two-chapter books),
  and throttling at 5,000/day, 1,000/hour and 60/minute. Preserve all required notices and esv.org
  links; never publish/share the access key. Source: https://api.esv.org/.

161. **Stage 32 polish: marker strokes, note mark, menu position (HlPolish, VerseMenu).**
    - Every Bible paragraph and poetry line is now drawn by TextKit (`HangingLine` / `DropCapTextView`),
      not SwiftUI `Text`, so a highlight can be a rounded stroke: 5 pt corners, 2 pt above and below,
      3 pt either side, one stroke per line, at least 3 pt of air between two verses on the same line.
      Strokes are drawn past the text column (`readerBleed` cancels that in layout), so highlighting
      never moves any text. Verse numbers sit inside their stroke in dark ink; on poetry lines the first
      stroke reaches back over the gutter number. A highlighted verse 1 puts a 10 pt rounded tile behind
      the big first letter and turns it `#2B1A10`. The big-letter column is now 6 pt wider (always).
    - Note mark: no schema change was needed. `JournalEntry` already stores `bookID`, `chapter`,
      `verseStart` and `verseEnd` (SchemaV5) and Note already fills them in. The reader reads them
      with a live `@Query`, so deleting the page removes the mark. Tap on the icon is found by
      measuring the row (`ReaderVerseLocation.noteMark`); several notes open a short list.
    - Press and hold is now read by a UIKit recogniser inside the text view. The two zero-distance
      SwiftUI `DragGesture`s that used to record the touch are gone. Quick tap = Deep dive; a hold
      never also counts as a tap (`ReaderPressTracker.isHoldTouch`).
    - The first-use tip shows the first time the menu opens, then never again, at the bottom
      (20 pt sides, 30 pt up). The card sits where the verse was with the menu directly under it, above
      only when there is no room.
    - `jump(to:)` no longer calls `scrollTo` once the reader has started a swipe (possible cause of the
      reported jump back to the end of Psalm 23; not reproduced, see the stage report).

162. **Stage 32 final pass (5 Dec 2026).** The big-letter tile is 46 × 58 pt at 19 pt body
    text, scaled with the body size and centred on the existing letter; toggling a highlight does not
    move text. The colour-sheet sample now uses the reader's rounded TextKit strokes, including the
    dark verse number, as the lifted menu verse already does. The hold recognizer permits the reader's
    scroll pan simultaneously: the same held finger can dismiss the menu and scroll. Accessibility
    combines each passage row before attaching verse/note actions, and the menu supports Escape.
    Empty lazy-stack visibility samples no longer reset the counter to verse 1 while layout settles.

    Verification: final Xcode build passed. Final full suite on iPhone 17 / iOS 27.2 Simulator:
    407 tests, 406 passed, one known QuestionCitationTests.entireCorpus failure (two expectations).
    Including parameterized runs: 471 passed, one failed; no skips or runtime warnings in the result bundle.
    V5→V6 migration, note storage, highlights and existing reading-gate/counter tests passed.
    No schema, reading history, signing, key handling or design-source changes in this pass.

    Performance: main versus final stage, iPhone 17e / iOS 27.2 Simulator, ASV, Cream, serif,
    19 pt reader setting, empty in-memory store. Disposable source copies in /tmp/pl32-validation
    mount the real ChapterReaderView after a one-second launch settling delay. Opening is measured
    from requesting the chapter through the second display-link callback after the loaded reader
    appears (includes chapter load and layout, excludes island/navigation presentation). Existing
    PerfProbe and debugAutoScroll run the same three-second down/back animations in both copies;
    mean fps is the mean of the one-second SCROLL-window readings, worst gap is the largest
    display-link gap in those readings. Peak memory is task_vm_info.phys_footprint sampled each frame,
    from reader appearance through the end of the run. PerfProbe is enabled in Release ONLY in the
    disposable copies; shipped Release instrumentation is unchanged. These are representative
    individual runs, not statistical benchmarks or physical-device measurements.
    Default = system Large; AX XXXL = accessibilityExtraExtraExtraLarge, confirmed in runtime logs.
    Both main and stage use fixed reader fonts, so the largest system setting does not enlarge Bible
    text; the app's own text-size control is separate. This pre-existing limitation was not expanded
    into a Dynamic Type redesign. Each cell below is **main → stage**.

| Build | System text size | Chapter | Open ms | Mean fps | Worst gap ms | Peak MiB |
|---|---|---|---|---|---|---|
| Debug | Default | Psalm 119 | 179 → 190 | 58.4 → 58.6 | 66.7 → 66.7 | 34.8 → 35.7 |
| Debug | Default | Genesis 1 | 172 → 150 | 59.6 → 59.6 | 49.5 → 33.4 | 69.0 → 60.6 |
| Debug | Default | John 3 | 149 → 137 | 59.1 → 59.3 | 50.0 → 50.0 | 69.2 → 64.1 |
| Debug | AX XXXL | Psalm 119 | 167 → 165 | 58.7 → 58.4 | 66.7 → 50.0 | 35.0 → 36.1 |
| Debug | AX XXXL | Genesis 1 | 184 → 142 | 59.6 → 59.4 | 33.4 → 33.3 | 69.1 → 61.0 |
| Debug | AX XXXL | John 3 | 132 → 153 | 59.3 → 59.6 | 50.0 → 49.9 | 69.5 → 64.3 |
| Release | Default | Psalm 119 | 174 → 165 | 59.3 → 58.9 | 50.0 → 50.0 | 34.2 → 35.4 |
| Release | Default | Genesis 1 | 132 → 128 | 59.6 → 59.7 | 33.3 → 33.3 | 68.9 → 60.4 |
| Release | Default | John 3 | 149 → 127 | 59.1 → 59.4 | 50.0 → 50.0 | 68.9 → 63.9 |
| Release | AX XXXL | Psalm 119 | 130 → 157 | 59.1 → 58.7 | 50.0 → 50.0 | 34.7 → 35.7 |
| Release | AX XXXL | Genesis 1 | 144 → 157 | 59.9 → 59.4 | 33.3 → 33.4 | 69.0 → 60.6 |
| Release | AX XXXL | John 3 | 126 → 165 | 59.6 → 59.3 | 50.0 → 50.0 | 69.2 → 63.9 |

    The initial, earlier stage build had one 333.3 ms Debug/AX Psalm 119 gap; the final repeat was
    50 ms, with no comparable Release hitch. It was not reproduced or attributed to a cause.
    Time Profiler could not attach by Simulator process name or host PID, so no profiler diagnosis
    is claimed. Additional paired statistical repeats were not completed. Final measured scrolling
    is at parity within these runs; Psalm peak memory is about 1 MiB higher and prose is 5–8 MiB lower.
    Worst opening difference is +39 ms (Release/AX John 3); individual opening times vary, so this
    does not establish a statistically significant regression. ASV gate word counts match main:
    Psalm 119 = 2,444; Genesis 1 = 785; John 3 = 771. Rendering never changes ChapterText.words.

    Runtime on iPhone 17 / iOS 27.2 Simulator: hold then drag dismissed the menu and scrolled in
    one motion; colour preview and lifted highlighted verse showed rounded strokes with dark numbers;
    John 3 counter stayed 36/36 and Psalm 23 stayed 6/6 in repeated bottom-overscroll snapshots;
    a 2.5-second Finish hold completed Psalm 23. Snapshots cannot exclude a transient flash between
    captures. VoiceOver was actually enabled: Note, Done, the colour switch and the “Your note” editor
    responded to focus/double-tap; unsaved typing was cancelled. Scripture accessibility labels remain
    ordinary verse text, without attachment replacement characters. Speech audio and custom-actions
    rotor invocation could not be verified with the available interaction tools. VoiceOver restored off.

    NOTICED BUT NOT FIXED: John 3 saved verse 6 opens at verse 6 but the counter settles to 1/36;
    reproduced on main as well as stage. “From the start” did not move text in the stage Simulator
    check; main comparison for that button remains unverified. Reader Dynamic Type limitation above
    predates this stage. Compared with the short-verse mockups, long lifted verses use a scrollable
    card capped at 36% of available height, and overflowing colour swatches scroll horizontally.
    No new REVIEW items or Remove-before-release code: measurement harnesses live outside the repo.
    iPhone follow-up: check saved-position/From-the-start behaviour, bottom counter during repeated
    overscroll, hold→drag, highlight/remove without text movement, tile at different reader sizes,
    and VoiceOver Actions rotor → Verse actions / Your note plus normal highlighted-verse speech.

## Round: Go to themes (9 Dec 2026)

163. **Go to owns its sheet appearance.** The Library opens `GoToView` directly, so relying
    on `ReaderNavigatorSheet` for foreground and presentation colours left that route on system
    grey. Go to now sets its own theme text, tint, full-page background, presentation background
    and colour scheme. Its search field uses the mockup card fill, and its selected testament
    uses the theme's on-text ink. Seed to Harvest tiles are unchanged. Initial navigation to the
    first book in a section keeps that section's heading and chapter total visible.
    Existing contrast-adjusted secondary ink (note 131) is retained.
    Xcode Build Project passed. The complete Debug suite ran 408 tests: the only failing test
    was the known `QuestionCitationTests.entireCorpus` (two count assertions). The new Go to
    contrast test passed for Cream, Clay and Night. Earlier attempts returned no results or
    were killed before connecting; the completed run is `/private/tmp/goto-theme-tests-final.xcresult`.
    iPhone 17 / iOS 27.2 Simulator checks passed for all three routes in all three themes:
    Library shortcut, reader title → All books, and book page → Read a chapter again → All books
    (the book route used the existing in-memory Stage 30 fixture). Live theme changes while
    Go to stays open, Release and physical-device behaviour were not exercised.
    **10 Dec follow-up:** Expanded book cards now show the Jump legend: unread soil plus
    the five growth colours from `SeedToHarvest`, 8 pt bars with 6 pt gaps, and Unread / Sown /
    Growing / Harvest labels in readable secondary ink. The detail adds “z grown past once”
    only when at least one chapter has two or more counted reads, using the same
    `DailyReadRule.counted` counts as the book page field. Go to's search field is now 52 pt;
    the separate chapter-sheet field keeps its existing height. Xcode Build Project passed;
    all 475 tests ran, with 474 passing and only the known citation-corpus test failing its
    two count assertions. On iPhone 17 / iOS 27.2 Simulator, Cream, Clay and Night each showed
    an untruncated “14 of 50 read · 6 grown past once” and the full readable legend below
    the grid. Library's zero-growth case showed only “0 of 50 read”. The 52 pt search field,
    rounded card, full grid and theme ink were checked; no new visual issues were observed.
    Remaining differences from Jump mockups: native sheet/status bar/grabber; all 50 Genesis
    tiles rather than 18 sample tiles, pushing the legend and later rows below the fold.
    Themed readable placeholder/secondary ink replaces the mockup's grey placeholder and
    lower-contrast Clay secondary. No saved reading data, schema, signing or keys changed.

## Round: Reader search (stage 33) (10 Dec 2026)

164. **Search uses the translation being read.** Go to and the chapter sheet now submit words to
    a separate search screen. ASV/KJV/BSB scan one bundled book at a time on a cancellable detached
    task; only matching verses are retained. Typing cancels the old task and its late answer cannot
    replace a newer query. The loading state remains responsive; local results arrive together.
    Search uses whole words, ignores case, requires every word, and accepts a quoted phrase.
    Reference recognition and bounds use no HTTP: all existing aliases remain supported; John 3:99
    opens verse 36 with "John 3 has 36 verses" for five seconds, while John 30 shows the no-results
    screen and reference chips. Normal loading of the destination chapter is unchanged.

    ESV uses Crossway's search endpoint; NIV/NLT/CSB use their existing stage-31 API.Bible IDs.
    Submission or a new filter tap fetches the first page; subsequent 20-result pages require
    scrolling. At most 100 verses are displayed, with no more than half of any book. Fetching can
    continue beyond 100 raw hits to fill the selected testament. The short-book limits are checked
    against the bundled verse markers; the ASV count
    is conservative for 3 John in editions with verse 15. Results stay in screen memory; neither
    chapter cache nor HTTP disk cache receives them. The footer uses BibleNotices and ESV's esv.org
    link. API.Bible calls use its existing counter; the same DEBUG overlay adds a separate daily
    ESV search count. Counters are device-local, not a meter of all users' shared quota.
    One search page consumes one call. A typical five-page search uses 0.1% of the 5,000-call budget;
    ESV stops after ten calls per submission/filter tap (0.2% of its daily allowance). API.Bible can
    need more pages when book caps discard hits; opening a result may separately load its chapter.
    Local filters use the loaded results. Online filters start an independent search: API.Bible
    sends its testament range; ESV keeps only matching-testament hits from each page. Further calls
    require scrolling, even while no matching hits have been found. At ten ESV calls, an unfinished
    search retains its hits and shows "Type more words to narrow the search". Only an exhausted
    testament with zero matches shows NoResults. An error, provider rate limit, missing key or
    offline response replaces results with the same ASV query and the themed banner.
    Retry searches the original translation; Keep ASV results dismisses the banner without changing
    the reader's selected translation. Rounded Wheat strokes reuse the existing reader renderer.

    FirstTips is a new screen, approved by Rome after investigation found it was absent. Its new
    reader.firstTipsSeen preference is set on Start reading. Until then reading time is paused and
    the Psalm 1 journey bubble waits; the separate verse-menu tip is untouched. No stored model,
    schema, reading count, gate requirement, reread rule, highlight/note record, chapter caching,
    notice text, signing, key handling, deployment target or project configuration changed.

    **Measurement:** an initial main-actor chapter-by-chapter scan for "light" took 1.153 s ASV,
    0.884 s KJV and 0.829 s BSB in Xcode's runtime snippet. ASV's resident-memory increase was about
    17 MiB; matching verse strings used 29,634 UTF-8 bytes. These are process-level estimates, not
    an Instruments allocation profile. The completed background scan, compiling its matching
    expressions once, took 199 ms ASV (230 verses), 213 ms KJV (235) and 240 ms BSB (199).
    No physical iPhone 11/SE measurement was made.

    **Automated checks:** Xcode Build Project including test targets passed. Full Debug suite:
    514 tests, 513 passed; only the known QuestionCitationTests.entireCorpus failed (8,994 parsed /
    518 fallbacks versus 9,416 / 96). All new Stage 33 tests passed: aliases and invalid references,
    local search, cancellation and stale responses, synthetic saved response fixtures, requests,
    page/display/book caps, no chapter-cache persistence, errors/offline ASV fallback, filters,
    no-results/suggestions, marker colours and tips/journey exclusion. Tests make no HTTP calls.
    Search fixture text is synthetic. No new REVIEW or temporary-debug-removal items were added.
    After the final UI adjustments, a focused Xcode run passed 21 selected test cases; the tool's
    method selectors chose only some arguments for several parameterized tests, so the full-suite
    result above remains the evidence for all parameter combinations.
    A focused run of filters/suggestions passed after adding the valid-word regression check.
    Following the independent-testament change, the full suite passed all 39 Stage 33 cases.
    A final focused run passed four cases: the paged testament fixture scenarios (including zero
    matches at the ten-call cutoff) and NIV/NLT/CSB range requests. API.Bible range values use
    passage IDs GEN.1.1-MAL.4.6 and MAT.1.1-REV.22.21, not bare book names. The final count-label
    adjustment also passed its focused fixture regression: known totals retain the mock's first-100
    label while pages load; ESV testament counts use only their matching hits.
    Simulator verification then found a fast-submit ordering issue: SwiftUI could deliver the field
    change after Return, canceling the new search while old visible cards remained. Submission now
    clears both hit collections; field changes cancel only a different submitted value. The final
    build passed and a focused run passed 23 cases, including the new ordering/empty-results
    regression. The earlier full-suite result covers all parameter combinations of the other tests.

    **Simulator checks:** iPhone 17, iOS 27 Debug: all 30 combinations of ASV/ESV, Cream/Clay/Night,
    and light/shepherd/John 3:16/ps 23/shepherdd were exercised. John 3:99 and John 30 behaved as
    specified. FirstTips appeared once and stayed dismissed after relaunch; the journey bubble
    was checked separately, with their exclusion also covered by tests. Live ESV paging reached
    the 100-result footer and esv.org link. Idle captures did not fetch another page; scrolling
    added one 20-result page. DEBUG-injected offline fallback, Retry and Keep ASV
    were checked in all three themes. Actual network loss, Release and physical devices were
    not checked. No reading completion was performed.
    Differences from the mockups: real counts/order and unread growth dots replace showcase data;
    the full existing translation notice is longer than the abbreviated mock; native status-bar
    geometry and font wrapping differ; Clay retains the recorded contrast-adjusted secondary
    colour. The prescribed marker strokes narrow some inter-word whitespace without hiding glyphs.

    **Online filter decision resolved:** Rome requested independent testament searches, with the
    cap applying to displayed verses and up to ten ESV calls per filter tap. No "first 100 results"
    empty-state copy is used. An unfinished empty list invites scrolling; filtered counts never
    reuse ESV's whole-Bible total. Synthetic paged fixtures cover late New Testament hits beyond
    100 fetched verses, a true empty testament, the display cap and the call cutoff. Valid dictionary
    words do not receive spelling suggestions. Live Cream ESV "light" verified exactly one All
    request plus ten New requests via the counter delta; the cutoff hint appeared beneath retained
    New Testament hits. Further scrolling and idle captures did not advance the result list.
    A narrower "light world" New search returned nine matching verses. After the final fix, replacing
    that query rapidly with "shepherdd" showed genuine NoResults without stale cards in Night.

## Round: Bigger Library book names (11 Dec 2026)

165. **Library shelf names have room to read.** On iPhone, book spines are 48 pt wide with
    9 pt gaps, 14 pt serif semibold names and 11 pt bold chapter counts. Heights still follow
    chapter count, but also reserve the measured name width plus space for the band and count.
    Dynamic Type scales the names up to 1.3×, then grows the spine taller. Shelf rows use an
    HStack so a taller book arriving from off screen cannot be clipped by a lazy row's initial
    height. Volumes and journal spines, colours, progress fill, finished bands, tucked notes and
    accessibility labels are unchanged. No persistence or reading rules changed.

    Xcode builds passed. The full suite returned 487 passed, the known citation-corpus failure
    (8,994 parsed / 518 fallback versus 9,416 / 96 expected), and six search tests reported as
    not run. A focused Library test rerun did not return a result after an extended wait;
    its waiting tool call was stopped and that attempt is inconclusive.
    Simulator visual checks used iPhone 17, iOS 27.2, Debug, compared with LibBooks.png.
    All 66 names were fully visible in Cream, Clay and Night at default and largest text sizes,
    including both Thessalonians, Song of Songs, Deuteronomy, Lamentations and both Chronicles.
    Release and a physical iPhone were not checked. Existing issues noticed but not fixed:
    section headings wrap awkwardly beside chapter totals at the largest text size, and Night's
    existing dark spine lettering appears low contrast. The requested colour preservation keeps
    those colours unchanged.

    **Round 2:** Go to now sits at the end of the filter row, outside its horizontal
    ScrollView, so its 44 pt circle stays fully visible while only the chips scroll.
    The header retains the streak, catalog and journals. Unread spines now use an opaque
    50% mix of the section colour and white in every theme; read fill keeps the full section
    colour. Section headings stack their name and chapter total at accessibility text sizes.
    Added a contrast test covering all seven section colours, both unread and read, in
    Cream, Clay and Night: dark name ink meets 4.5:1 and backgrounds are opaque.

    Xcode build passed. Full suite: 518 results, 517 passed, only the known citation-corpus
    failure (8,994 parsed / 518 fallback versus 9,416 / 96 expected), zero skipped or not run.
    The six Round 1 “No result” entries were parameterized parents in BibleSearchTests:
    references(input:book:chapter:verse:), excessiveVerse(translation:),
    bundled(translation:count:), apiRequest(translation:), fallback(status:) and marker(theme:).
    Their individual cases all returned Passed in Round 2. No persistence, reading rules,
    signing, scheme or design files were changed by Round 2.

    Round 2 Simulator checks: iPhone 17, iOS 27.2, Debug, all three themes at default
    and largest text sizes (Library header, filters and Law shelf); Night largest also
    checked every section and the long names. Go to opens the book-list sheet. On the
    narrower iPhone 17e (390 pt), the chips moved sideways while Go to retained its
    full 44 × 44 pt frame. Round 1's exhaustive 66-name check was not repeated in every
    theme/size combination; name sizing is unchanged. Release and physical devices
    remain untested. NOTICED BUT NOT FIXED: Night's status bar uses dark text.

  Round 3 (11 Dec): a theme button (half-filled circle, 44 pt) sits at the far right of the
  Library header icons. Each tap runs Cream → Clay → Night → Cream by writing the same
  `reader.theme` setting as Aa, with a light haptic and the label "Theme: Cream. Switch to
  Clay". The status bar now follows the stored theme everywhere: `ReaderAppearanceScheme`
  (applied at the app root and on the stacks) reads `reader.theme` directly, so Night and
  Clay get light icons and Cream gets dark icons. The old `ReaderAppearance` singleton, which
  only switched while the reader was open, is gone. This fixes the dark-on-Night status bar
  noted in Round 2. Test: `Stage28Tests/themeCycle`. Full suite: 518 of 519 pass; the known
  citation-corpus test is the one failure. Not checked by eye in the Simulator or on a device.

## Round: Reader back always lands on the Library (11 Dec 2026)

- Branch `fix-reader-back`. The reader's back button (VoiceOver: "Back to Library") now returns
  to the Library in one tap, whatever opened the reader. `LibraryHubView` takes an optional
  `startAt` chapter and starts with only that chapter pushed (`initialPath(startAt:)`), so the
  Library is the stack's root under the reader. The island chapter sheet (`.chapter`, used by
  Next/Continue, Places, `-openChapter`) and the Place interior's reading cover now open
  `LibraryHubView(startAt:)` instead of the old `LibraryView(startAt:)`. Inside the Library,
  `readerExit` pops the path to its root (it used to close to the island). The Library's own
  back still goes to the island.
- Insight Card and journey-map sheets have their own stacks with no Library under them. `HomeView`
  gives those sheets a `readerExit` that switches to the Library (`activeSheet = .read`).
- The reader hides the navigation bar, which switches off the system edge swipe, so the swipe never
  worked there. The reader now has its own 22 pt left-edge drag (right, 60 pt) that calls the same
  `goBack()` as the button.
- Back changes no reading state: the saved place, session and gate are untouched; leaving
  mid-chapter marks nothing read.
- `LibraryView(startAt:)` is now unused apart from its preview; left in place.
- Tests: `ReaderBackTests` (the Library is the root; each entry opens exactly one screen over it).
  They check the starting path only; the tap and swipe themselves were not driven in the
  Simulator. Full suite: 521 of 522 pass; the known citation-corpus test is the one failure.

## Round: iPad, checkpoint 1 — foundation and reader (stage 34, 11 Dec 2026)

- Branch `stage-34-ipad`. Not committed. Checkpoint 1 of 3 (cards and big screens, then everything
  else, keyboard and release, still to do).
- **iPad is on.** `project.pbxproj` changes, nothing else: `TARGETED_DEVICE_FAMILY = "1,2"` (app target,
  Debug and Release; the tests target already had it), and
  `INFOPLIST_KEY_UISupportedInterfaceOrientations~ipad` with all four orientations (app target, Debug
  and Release). iPhone stays portrait. No `UIRequiresFullScreen`, Mac Catalyst still off, no signing,
  entitlement or key change.
- **One width rule** (`WindowLayout.swift`): a window 700 pt wide or more is "wide" (iPad layout);
  anything narrower uses the iPhone layout exactly, even on an iPad. `ContentView` measures the window
  once (ignoring bad or tiny changes) and sets `\.windowSize` on the outermost view, so sheets,
  covers and popovers see it too. Previews and tests, with no size set, count as iPhone.
- **Reader numbers** (`ReaderMetrics`): side margin 28 → 40 (iPad portrait) / 56 (landscape); the top
  bar uses the same edges on iPad (iPhone 16); top-bar buttons 44 → 50; counter 66 → 54 tall, at most
  560 pt wide, centred; finish panel at most 620 pt, centred; welcome pill 8 pt lower.
- **Text size per orientation.** iPhone and narrow windows keep `reader.textSize` (default 19). Wide
  windows use `reader.textSize.ipadPortrait` (default 22) and `reader.textSize.ipadLandscape`
  (default 26). Aa changes the one for the orientation you are in. Nothing existing is renamed or moved.
- **Real passage margins.** The two `scrollWidth - 56` hit-test widths (press-and-hold, note marks)
  are now `scrollWidth - 2 × side margin`, so touches still land on the right word at 40 and 56 pt.
- **Position kept on resize.** Rotating, resizing or (on iPad) changing text size puts the verse you
  were on back at the top, once straight away and once after the lazy rows settle; a swipe in
  between wins. The remembered verse is only updated while the layout is the one it was measured in
  (the lines re-flow before the change is seen, so the first version remembered the wrong verse).
  While it settles the saved reading place is not written.
- **Popovers (wide windows only; iPhone keeps the inline panel and sheets):** Aa (`ReaderAaPopover`:
  size slider, theme, Serif/Sans, Translation, Text layout), the translation picker (from Aa it swaps
  inside the same popover; from the ASV chip it is its own popover), the chapter picker under the
  chapter title (8 tiles per row), and the verse menu pointing at the held verse (colours, ···, Copy,
  Share, Note). ··· turns the same popover into the highlight colour sheet; Done returns. `HighlightColoursSheet`
  and `TranslationPickerView` gained an optional `onDone` for this. The verse popover is anchored with
  a clear marker at the verse rect; it did not appear when the marker had hit-testing turned off.
- **Differences from the mockups (please check):** (1) The Aa popover also has Serif/Sans, which the
  board does not show, so the font choice is not lost on iPad. (2) "Text layout" opens the existing
  text layout sheet (a normal sheet) rather than a popover. (3) The finish panel is the existing
  end-of-chapter card in the page, capped at 620 pt and centred; at the end of the chapter the counter
  hides on iPad so it never overlaps. It is not a separate pinned panel. (4) "All books" in the chapter
  popover opens Go to as the existing sheet for now; it becomes the centred card in checkpoint 2.
  The search field in the popover hands a word search to the reader, which opens the existing search cover.
- **Not yet done (checkpoints 2 and 3):** centred cards, the island, Library, book pages and every other
  screen at readable width, keyboard and hover, release archive. The first-time tips and other sheets
  still look like iPhone sheets on iPad.
- Tests: `WindowLayoutTests` (widths 375 / 507 / 694 / 700 / 744 / 1024 / 1366, bad widths, narrow
  windows keep iPhone numbers, per-orientation keys and defaults). Full suite: 536 of 537 pass; the
  known citation-corpus test is the failure.

## Round: iPad handoff — Library clarification (stage 34, 11 Dec 2026)

- Branch: `stage-34-ipad`; checkpoint 1 was committed before this handoff. The working tree was clean.
- Checkpoint 2 is paused for an owner decision: §5b requires Library growth art, stage name,
  note count and the next-stage progress line in Volumes; §11 says to preserve iPhone content,
  but the iPad Library boards show only volume counts and small spines in the slim 84 pt landscape
  row. Asked whether to retain the growth information accessibly or use the reduced board content.
  No layout was chosen and no app code was changed.
- Checkpoint 1 verification was requested again. Xcode reported a successful build, but its
  full-suite test action had not returned results after roughly eight minutes; that is not a
  confirmed test pass. The earlier 536/537 result above is from checkpoint 1, not this handoff.
- Simulator: iPad Pro 13-inch (M5), iOS 27.2, Aa opened as an anchored popover and changing to
  Clay updated the reader and popover immediately. Observed differences from the Aa board: no
  FONT heading, a filled Serif/Sans segmented control instead of outlined tiles, and an extra
  Serif value on the Text layout row. Done on colours, chapter All books/search, mini and iPhone
  regressions remain unverified. No full-Bible FPS or memory measurement was made.

## Round: iPad, checkpoint 2 — cards, books, Library and camera (stage 34, 11–12 Dec 2026)

- **Status: incomplete; implementation stopped at a mockup mismatch.** After resizing, the native
  verse presenter now points at the held verse and opens Share correctly, but its menu is a square
  panel without the required rounded corners/arrow. Making the hosting view transparent did not
  resolve it. This is a regression from the checkpoint 1 popover chrome and must be fixed before
  checkpoint 2 is approved. See `VersePopoverPresenter.swift`; no substitute design was approved.
- Branch: `stage-34-ipad`. Rome resolved the Library question above: the 84 pt landscape
  Volumes card keeps its stage art, name, volumes, notes, next-stage progress and chapter total;
  only the small chapter-spine row is omitted. Portrait keeps the full card. No commit was made.
- Aa now has FONT and two outlined Serif/Sans choices with an accent outline on the selection;
  Text layout has no value beside it. The chapter and colour popovers are capped at the boards'
  470 pt height, so Done stays visible on mini in landscape. Extra custom highlight colours
  scroll while the menu's ··· button stays visible.
- Centred sheets use explicit presentation sizing: Go to 580 × 700, results 620 × 740,
  share 620 × 720 with a 420 pt square preview, note 680, tips 560. Search replaces the book
  list inside Go to's card and retains that result view across width changes. The iPad Share
  button presents a UIKit activity popover anchored to the button; iPhone keeps ShareLink.
- Questions use the full-window scene with a right-hand 620 pt card in landscape, centred in
  portrait; written reflection uses 680 pt. Chapter, reread and book celebrations are 520 pt
  cards over the saved island; a character joins in a 560 pt card with confetti outside it.
  Question-container changes wait for dismissal before opening the replacement, without treating
  a resize as Back/Skip. The finish session retains the answer, reflection, notebook and scroll state.
  These are transient view/session fields, not SwiftData model or schema changes.
- Wide book pages put the illustration in the left 40% in landscape, with field, crown, characters
  and reading buttons on the right before the overview. Portrait keeps the top illustration and
  puts Written by / Written to side by side. In the tall landscape illustration, fallback foliage
  uses the trunk as a common anchor so the tree stays connected. The original short header's
  positions are unchanged. Library spines are 60 pt, names 19 pt and counts 13 pt.
- A wide island resize cancels the current drag, pinch or glide, reconciles the camera around
  the same grid point, and clamps to the new limits. An untouched overview refits the whole island.
  Wide double-tap resets; narrow-to-narrow resizing and iPhone double-tap behaviour keep the
  existing path. Two camera tests cover focus, limits, overview and invalid geometry.
- Builds observed successful, including after the final landscape-art adjustment. Full suite:
  **539 results: 538 passed, 1 failed, 0 skipped, 0 unrun**. The only failure is the known
  `QuestionCitationTests.entireCorpus` mismatch (8,994 parsed versus 9,416; 518 fallbacks versus 96).
  Final result bundle: `Test-Promised Land-2026.12.12_12-59-24--0800.xcresult` in the Xcode action artifacts.
  An intermediate full run had 537 passes and two failures: the citation test and
  `QuestionDataTests.fillInWordBank`, which samples random selections ten times. The latter passed
  its targeted rerun and the final full run. Its production/test source was not changed here.
  Existing Swift 6 isolation warnings remain in `BibleSearch.swift` and checkpoint 1's
  `WindowLayout.swift`; this project still uses Swift 5 mode. They were not changed here.
- Simulator checks already observed: mini Aa in all three themes and both orientations;
  translation swaps inside Aa and Done returns; 8-column chapter popup; All books and chapter
  word search open/close their cards; colour Done returns to the verse menu in place; Share
  opens its activity popover with the styles fully visible; note card fits with a hardware
  keyboard; Library 84 pt growth row and 60 pt spines; book portrait and landscape structure.
  Final themed matrix and resize/regression results are recorded below when verification completes.
- Performance evidence is in `/tmp/stage34-verification/`: isolated full-Bible Stage 30 `Island`
  review case, one Canvas, Debug iOS 27.2. An initial Home + full-Bible-preview run had two
  automated canvases and was discarded. There is no island-turn control in current code;
  rotation measurements mean portrait/landscape device rotation. Physical footprint is sampled
  with `task_vm_info` once per logged second; `sampledPeak` is the maximum sampled since launch.
  Simulator timings do not establish an improvement or a real-device frame-rate target.

| Pro 13-inch, Debug 27.2 | Before mean fps | After mean fps | Slowest second before / after | Worst gap ms before / after | Sampled peak MiB before / after |
|---|---:|---:|---:|---:|---:|
| Full-Bible pan | 20.13 | 19.40 | 20 / 14 | 66.7 / 283.4 | 171.3 / 171.0 |
| Full-Bible zoom | 22.80 | 23.67 | 15 / 15 | 100.0 / 116.7 | 148.3 / 176.6 |
| Device rotation | 53.33 | 55.47 | 2 / 22 | 709.7 / 662.0 | 169.6 / 168.6 |
| Window resize | 41.00 | 36.13 | 1 / 7 | 1858.8 / 1042.7 | 169.6 / 168.6 |

  Each row uses 15 unique logged seconds, excluding startup; rotation/resize include short settled
  pauses. Pan/zoom used landscape 1376 × 1032. Resize used full → 516 × 581 → full. The after-pan
  run overlapped an interrupted mini session: retain it as an observed run, not a controlled
  performance comparison. Raw logs and current-footprint readings are in the artifact folder.
  Mini performance and real iPhone 11 / SE performance have not been measured.
- Final iPhone 17 regression: 44 pt controls, 28 pt sides, six-column chapter sheet and lifted
  verse menu match the baseline; chapter word search still opens full screen below 700 pt.
  Pro Go to retained its query, results and scroll through 516 pt and back; wide double-tap
  returned from Find me to a centred whole-island overview after settling.
- Pro's resized verse anchor position and menu-to-Share handoff passed, but the popover chrome
  failed as described above. A selected question answer survived narrowing to 516 pt and widening
  again, with Check still enabled. Reflection draft/notebook cross-width migration remains unverified.
  Colour Done and Note handoff were not retested after replacing the final native presenter.
  Pro book/Library/first-read screenshots still need a final refresh, and the complete capture matrix
  has not had a final visual review; the gallery includes intermediate versions.
- Remaining mockup differences / verification limits: checkpoint 1's finish panel is still
  the in-page end card rather than a separately pinned replacement, and Text layout still opens
  its existing sheet (checkpoint 3). Short landscape windows constrain card heights and scroll
  longer content. Review fixtures use actual seeded progress/questions rather than the boards'
  example numbers and short prompts; existing code/asset illustrations are retained. Some early
  DEBUG captures include the API-usage badge; later captures disable that overlay.
- Mini's main three-theme, two-orientation matrix, search and translation checks completed.
  Latest book and Library refinements were refreshed in all six combinations. Five final reflection
  captures and the new first-read fixture were not refreshed on mini after a shell-based screenshot
  step returned `CreateProcess Rejected("rejected by user")`, without a more specific reason.
  Mini's latest native-verse-anchor handoff, mini performance and the software keyboard remain
  unverified. Completed captures remain in `/tmp/stage34-verification/mini/`.
- No deployment target, language mode, signing, schemes, key handling, stored models, reading gate
  or reading-history rules changed. The reading timer remains disabled. No new reviewable content.
  `AGENTS.md` now records the already-enabled iPhone/iPad platform configuration. Checkpoint 3's
  remaining readable-width screens, keyboard/hover work and Release archive/validation remain separate.

## Round: iPad checkpoint 2 follow-up — optimized simulator comparison (12 Dec 2026)

- Branch `stage-34-ipad`; no commit. Rome kept the inline finish panel and existing Text layout
  sheet; Text layout becomes a centred card in checkpoint 3. The renderer is unchanged pending
  Rome's assessment of these numbers and the proposed fix below.
- **Optimized Debug, not a shipped Release build.** Built the same simulator binary with Debug
  and command-line overrides `SWIFT_OPTIMIZATION_LEVEL=-O`, `SWIFT_COMPILATION_MODE=wholemodule`,
  `GCC_OPTIMIZATION_LEVEL=s`, `ENABLE_TESTABILITY=NO`. Build succeeded; compiler invocation confirms
  `-O -whole-module-optimization`. No project, scheme, compile flag, signing or deployment change.
  The first sandboxed attempt failed to load Apple's Swift macro plugin; the successful build ran
  outside the sandbox, in `/tmp/stage34-opt-debug-native`.
- iOS 27.2 on both simulators, iPad first, then iPhone; other running Promised Land simulator
  processes stopped. Same Stage 30 `Island` in-memory full-Bible fixture (66 Places, one island
  Canvas, 488 reported nodes), same `-autoPan`, `-autoZoom` and `-perfLog` harness. Pan/zoom use
  PERF records 6–20 (15 unique seconds after five startup records). iPad window 1340 × 1032 landscape;
  iPhone 402 × 874 portrait. Fixed pan amplitude means different visible workload on each viewport.

| Optimized Debug simulator | iPad Pro 13-inch mean fps | iPhone 17 mean fps | Slowest second iPad / iPhone | Worst gap ms iPad / iPhone | Sampled peak MiB iPad / iPhone |
|---|---:|---:|---:|---:|---:|
| Pan | 38.07 | 52.73 | 31 / 37 | 66.7 / 84.7 | 218.0 / 103.0 |
| Zoom | 31.20 | 47.13 | 18 / 31 | 83.4 / 50.2 | 213.2 / 139.6 |
| Device orientation attempts | 57.07 | 59.93* | 42 / 59* | 249.5 / 33.3* | 210.8 / 103.0 |
| Window resize | 49.47 | N/A | 23 / N/A | 545.2 / N/A | 252.9 / N/A |

- *iPhone stays portrait by design: its orientation attempts are a control, not a comparable
  layout rotation. No supported iPhone window-resize control was available. There is no island-turn
  control; rotation here means device orientation, as in the previous checkpoint measurements.
  Four orientation commands with two-second pauses: iPad records 23–37; iPhone records 17–31.
- Resize: portrait 1032 × 1376 → 375 × 486 (origin 329, 388) → full, twice, records 93–107.
  Four live-transition gaps: **526.7, 545.2, 343.1, 457.8 ms**. The ~200 ms target is not met.
  Simulator window-control setup and a 23.3 s suspended/background gap were excluded; raw logs
  preserve them. Landscape accessibility window-control coordinates were stale, so the measured
  resize used the working portrait grabber. This differs from the earlier 516 × 581 landscape case.
  FPS includes settled pauses; worst gap measures display-link delivery, not a precisely isolated
  renderer function. Memory is sampled task physical footprint, with a peak sampled since launch.
- Evidence and raw logs: `/tmp/stage34-optimized-results/comparison.md`, `*-final.log`, screenshots,
  `ipad-pan.trace`, `ipad-pan-profile.md`. A separate 10 s iPad pan Time Profiler capture used
  1376 × 1032 after restoring the window maximized it; it is excluded from the benchmark table.
  Instruments warned that one table had no known input source; the Time Profiler tree was readable.
  Sampled process weight 2.07 s, main thread 1.42 s; 137 ms appears under Simulator Metal command
  submission/XPC serialization. These timings do not establish physical-device performance.
- **Why iPad is heavier:** its overview reports `baked=no` and pan averages 77 draws versus 3 on
  iPhone; zoom averages 158.7 versus 5.9. `IslandRenderCache.swift:147,258` uses the fixed art-size
  threshold from `IslandLOD`, while fitted art grows with viewport size. Unbaked pictures render
  at up to 2× (`:64,658`), versus 1× baked ground. Larger separate Places and backing images are
  therefore plausible contributors, supported by the draw/footprint differences; their individual
  costs have not been isolated. Figure caps remain 15/30; no evidence justifies raising them.
- **Resize cause and proposed fix, not implemented:** `IslandRenderCache.swift:151` includes exact
  width and height in every ground key, so intermediate sizes miss cached ground even at the same
  scale. `:565` retains up to 48 older queued jobs. Reuse stable world-space/scale-bucket ground
  pictures while resizing, keep camera anchoring immediate, refresh only visible chunks after
  geometry settles, and drop obsolete resize jobs. Separately assess overview-relative baking/LOD
  at tablet sizes. Do not promise <200 ms until implemented and re-measured. Simulator Metal work
  also appears in the profile; real iPhone 11/SE and physical iPad have not been measured.

## Round: iPad checkpoint 2 — verse popover and island renderer fix (12 Dec 2026)

- Branch `stage-34-ipad`; no commit. Rome approved keeping the previous agent's unfinished verse-popover
  edits and the renderer fix proposed in the round above. The reading timer stays disabled (118).
- **Verse menu is a native popover again** (`VersePopoverPresenter`): rounded corners, an arrow at the
  held point, the card colour, same width and content as before. It sits **above** the verse, or below
  when there is no room. "Room" means room for the tallest page, because ··· grows this same popover
  into the colour sheet in place (so it never has to jump sides): above if there are 470 pt above the
  verse, else below if there are 470 pt below, else whichever side has more. The colour page is capped
  to the room on that side (never under 260 pt) and scrolls. ··· → colour sheet, Done → menu, and Note
  (opens the note card once the popover has left) were checked on the Pro. The two `VERSEANCHOR`
  debug prints from the last round are gone; the anchor is the reader's full bounds with the verse rect
  inside it, so it stays right after a resize.
- **Level of detail scales with the window.** `IslandLayout.lodFactor` is 1 below 700 pt (so every
  iPhone, and any narrow iPad window, is exactly as before) and, in wider windows, how much bigger the
  island's fit is than on a 402 × 780 pt iPhone area. `lodU = u / lodFactor` now drives the bake limit
  (`IslandRenderCache`, three places) and the figure tiers (`IslandView`). An iPad overview now bakes
  and shows no figures, like an iPhone. Figure caps stay 15 / 30. `IslandLOD` numbers are unchanged.
- **Resize reuses pictures.** While a window is being resized the live island keeps laying its ground
  out for the last settled size (`resolveGroundSize`): ground chunks and Place pictures made for that
  size are drawn scaled into place (a bucket now maps to the screen with its own scale and offset,
  `Bucket.k` and `Bucket.t`, instead of assuming the live size), and the camera still follows the live
  size at once. After the size has held still 0.25 s the ground moves to the new size; only chunks on
  screen are made, with the old size's same-zoom pictures standing in meanwhile. Background jobs from
  before that point are dropped (`epoch`). A different island, or an island that has not drawn for
  0.5 s, starts at its own size straight away; `removeAll()` resets it. Only the live island
  (`deferMissing: true`) does this; prewarming and tests use the real size as before.
- **Measured (optimised Debug, simulator, not shipped Release, same harness as the round above;
  iOS 27.2).** Pan and zoom: `-autoPan` / `-autoZoom`, records 6–20. iPad Pro 13″ landscape, window
  1376 × 1032, measured again this session with the old code (HEAD) for a fair comparison. iPhone 17
  portrait 402 × 874, old numbers from the round above.

| | iPad before | iPad after | iPhone 17 before | iPhone 17 after |
|---|---:|---:|---:|---:|
| Pan mean fps | 42.7 | 50.5 | 52.7 | 56.4 |
| Pan worst gap ms | 233 | 50 | 84.7 | 49.5 |
| Pan draws / peak MiB | 77 / 209 | 8 / 257 | 3 / 103 | 2.9 / 95 |
| Zoom mean fps | 33.3 | 37.5 | 47.1 | 47.5 |
| Zoom worst gap ms | 82 | 301* | 50.2 | 50.1 |
| Zoom draws / peak MiB | 158 / 249 | 25 / 235 | 5.9 / 140 | 5.5 / 108 |

  *One cold first-zoom second (record 6); every later second was 50 ms or less (66.7 once), about 40 fps.
  The earlier run in portrait (1032 × 1376) gave pan 55 fps / 50 ms / 74 MiB and zoom 35 fps / 183 ms /
  114 MiB. iPhone draw counts match the old ones (3 and 5.9), so the iPhone path is unchanged.
  Rotation (four portrait/landscape changes, iPad): worst gap 145 ms (was 249.5), mean 58 fps.
  iPhone stays portrait, so there is no iPhone rotation or window-resize number.
- **Resize (iPad Pro, portrait 1032 × 1376 ↔ about 375 × 486, drag the window corner, four changes,
  worst gap per change).** Old code, same chain: 560, 807, 607, 383 ms (mean 590; renderer cost per
  frame up to 27.7 ms). New code, three runs: 203, 215, 187, 168 (mean 193); 371, 436, 396, 322; 279,
  388, 224, 350. Renderer cost per frame is now 1.7 ms or less in every run, so what is left is not the
  renderer (window resize, SwiftUI layout of the whole screen, simulator Metal). **The ~200 ms target
  was met in one run of three; it is not reliably met.** The machine was busy (load about 6–7) for the
  later runs, and runs vary a lot. Resize peak memory 184 → 118–120 MiB. Real iPad not measured.
- **Costs and limits.** iPad overview baking uses more memory in landscape (pan peak 209 → 257 MiB; the
  baked chunks are 1×). iPad zoom is still behind iPhone (37.5 versus 47.5 fps) with a main-thread plan
  cost of 0.3–3.5 ms per frame, so the rest is simulator drawing of the larger area; not diagnosed
  further. Real iPhone 11 / SE and a physical iPad have not been measured.
- **Tests.** New `IslandResizeLODTests` (narrow windows keep the iPhone limits at 375 / 402 / 430 / 507
  / 699; iPad overviews bake in both orientations; same relative zoom gives the same detail; a resize
  queues no new pictures). Full suite on iPhone 17 (27.2): **543 results, 542 passed, 1 failed**, the
  known `QuestionCitationTests.entireCorpus` (8,994 parsed versus 9,416; 518 fallbacks versus 96).
  The first full run also failed `ZoomOutPerformanceTests.zoomOutRendersNothing`: the new ground-size
  state leaked between tests (an earlier test at another size). Fixed in the code (different island,
  or not drawn for 0.5 s, resets it), not by editing that test.
- **Open items from the last round.** Colour sheet (··· and Done) and Note handoff: verified on the Pro.
  Reflection card: captured (it is the written-reflection step of the finish flow, reached with
  `-stage30Case Questions -readerReflection`; `-openReflection` is the older journal sheet and is not
  this card). Its card is centred (about 580 pt wide on the Pro in portrait, wider in landscape), with some empty
  space under Save. Typing into it across a width change, and the mini software keyboard, are not
  verified.
- **Screenshots.** All three themes, portrait and landscape, on iPad Pro 13″ and iPad mini: Book field,
  Library, Go to, Share, Note, Tips, Questions, written reflection, Chapter read, Chapter grows a level,
  Read again today, Book finished, Character joins. 78 per device in
  `/tmp/stage34-verification/final-v3/{pro,mini}/` (`<theme>-<orientation>-<case>.png`); logs in
  `final-v3/perf/`. Popovers (Aa, translations, chapters, verse menu, colours, system share) were not
  re-captured in all themes; only the verse menu and colour sheet were looked at again (Clay, Pro).
  The old matrices in `/tmp/stage34-verification/pro-final` and `mini` are the earlier versions.
- **Differences from the mockups (please check).** (1) Verse menu: the colours are the existing
  swatches (Wheat, Sage, Sky, Rose, Lavender) rather than the board's saturated circles; Copy / Share /
  Note icons differ in size so labels sit at slightly different heights. (2) Verse menu on a verse in
  the top third opens below, not above (no room for the colour sheet above). (3) The arrow is the
  system's small arrow. (4) Reflection card has unused space under Save. (5) The earlier differences
  (inline finish panel, existing Text layout sheet, Serif/Sans in Aa) still stand.
- No deployment target, Swift mode, signing, scheme, entitlement, key, stored-model or reading-gate
  change. No new reviewable content. Nothing new for "Remove before release" (the measuring used
  command-line overrides and launch arguments that already existed).

## Round: iPad checkpoint 3 — every screen, keyboard, release check (stage 34, 12 Dec 2026)

- Branch `stage-34-ipad`; no commit.
- **Small fixes.** Copy / Share / Note in the verse menu now use a fixed 24 × 24 icon frame, so the three
  labels share one baseline. The written-reflection card (iPad) is as tall as its content (measured with
  `onGeometryChange`, ignoring bad or tiny values), so there is no empty space under Save; when the keyboard
  shrinks the window it scrolls as before. Typing was checked on iPad mini (A20 Pro, iOS 27.2): text typed,
  the device rotated landscape → portrait, text and caret stayed, typing carried on. **The on-screen
  software keyboard did not appear** in the simulator (it used the hardware-keyboard route and the small
  shortcut bar), so the mini's full software keyboard is still not verified.
- **Readable widths.** New `readableWidth(_:)` (`WindowLayout.swift`): a max width, centred; windows under
  700 pt are narrower than every cap, so the iPhone layout is unchanged. Applied to onboarding (560),
  the "Characters just got an update" screen (560), the character creator (640), the Throne Room (560)
  and a visited island's title bar (640). Place pages, visited insides already had a 720 cap. **Sheets in
  wide windows are now centred cards**, not half-height sheets: Read / Journeys / Friends / Profile /
  Basket / Insight cards use 700 × up to 900 pt, large only (`HomeView`). Nested sheets (settings, stats,
  crowns, basket, quiz, memorise, journals and their editors, share preview, deep dive, build catalog) keep
  the system's centred sheet on iPad. Text layout, the translation list and verse notes are centred cards
  via `readerCard`. Below 700 pt every one of these is exactly the iPhone sheet.
- **Keyboard** (`KeyboardShortcuts.swift`): invisible real shortcut buttons, so each one appears in the iPad
  ⌘-hold overlay with a plain name. Reader: Space / Shift-Space page, ↑ ↓ scroll (through the reader's
  `UIScrollView`, so no scroll state is added to the view), ← → previous / next chapter (on into the next
  book), ⌘F opens Go to / search, ⌘[ and Esc go back. Questions: 1–4 pick, Return checks then goes on.
  Search results: ↑ ↓ move (marked with an outline), Return opens. Notes and reflection: ⌘Return saves.
  Shortcuts switch off while a card is open above the reader.
- **Hold to finish**: holding Space or Return works like a finger (same fill, same 1.5 s). One finish only
  (`KeyHoldTracker` + the existing `HoldToFinishState`); released key, lost focus or leaving the foreground
  cancels with no finish. The button takes keyboard focus once it can finish. Trackpad click-and-hold already
  works through the same long-press gesture. Hover effects (`.hoverEffect(.highlight)` / `pointerHover`) on
  the shared button styles, chapter tiles, answer rows, search rows, Library spines and cards, book field tiles.
- **Real bug found by the release check.** The iPad orientation build setting was written as
  `INFOPLIST_KEY_UISupportedInterfaceOrientations~ipad`, which Xcode ignores, so the shipped Info.plist
  said portrait only (archive warning "All interface orientations must be supported unless the app requires
  full screen" — the earlier validation failure). Renamed to `INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad`
  (both configurations). The archive's Info.plist now has `UISupportedInterfaceOrientations~ipad` with all four.
- **Release archive and validation.** Release archive for generic iOS succeeded with the orientation warning
  gone. `xcodebuild -exportArchive` (method app-store-connect, destination export, automatic signing, nothing
  uploaded) succeeded: "Exported Promised Land to: /tmp/s34c3/archive/export", "** EXPORT SUCCEEDED **" (build 6,
  cloud-managed Apple Distribution certificate, get-task-allow false). **App Store validation itself did not run:**
  `xcrun altool --validate-app` stopped with "Either JWT (--api-issuer and --api-key) or username and app password
  (--username, --app-password and --provider-public-id) authentication is required. (30)". Organizer's Validate
  App needs a person.
- **Tests.** New `KeyboardShortcutTests` (no clashing keys, plain names, spec keys, scroll clamping,
  chapter stepping across books, search ↑ ↓ limits, key hold finishes once / cancels / shares one finish with a
  touch hold). Width rule tests already existed (`WindowLayoutTests`: 375 … 1366). Full suite on iPhone 17 (27.2):
  455 Swift Testing tests, **1 failed — the known `QuestionCitationTests.entireCorpus`**.
- **Not verified.** Real key presses (no hardware keyboard could be driven; the handlers are unit-tested and
  the shortcuts build, but ⌘-hold overlay, Space/Return hold and ↑ ↓ in search were not seen on screen);
  trackpad hover; Split View ⅓ / ½ / ⅔, Slide Over and Stage Manager (no Simulator app or window-control
  access in this session — only full-screen portrait/landscape was run, plus the earlier resize by corner in
  checkpoint 2). Real iPad, iPhone 11 / SE not measured.
- Nothing new for REVIEW.md. Nothing new for "Remove before release".

## Stage 34 reader scroll persistence and ProMotion (13 Dec 2026, uncommitted)

- Branch `stage-34-ipad`, based on `fd715d6`. Visible verse updates now stay in a plain,
  reader-owned `ReaderPositionSaver`. UserDefaults writes happen when scrolling becomes idle,
  when the scene leaves active (including backgrounding mid-scroll), when the reader disappears,
  before chapter navigation, on a loaded chapter change, and before the finish action. Duplicate
  writes are skipped. The existing verse > 1 / not-jumping eligibility and welcome-back rules remain.
  These callbacks cover ordinary app closing/backgrounding; abrupt process termination without a
  lifecycle callback cannot guarantee saving an in-memory mid-scroll position.
- `ReaderChapterCache` builds word suffix totals once for the loaded chapter; the counter does an
  indexed lookup. Blocks, rows and the drop-cap index are cached too and refreshed for changed text,
  paragraph/verse layout or headings. These caches never touch reading history or SwiftData.
- Root `Info.plist` enables `CADisableMinimumFrameDurationOnPhone`. Timing audit: hold-to-finish
  uses a 1.5-second gesture/task/animation; camera interpolation uses elapsed monotonic time;
  life clocks/fades, reveals, clouds and produce flights use elapsed time. PerfProbe's FrameCounter
  counts callbacks divided by actual elapsed seconds, with measured gaps. No fixed 60 fps animation
  increment or timer was found. Existing 30/12 Hz LOD throttles remain deliberate. LoadingGate's
  12 consecutive smooth-frame readiness check is a frame-count criterion, with independent
  0.9/8-second minimum/maximum; it does not convert frames to elapsed animation time.
- Verification: Xcode Build Project succeeded. Full suite on iPhone 17 / iOS 27.2 Simulator:
  **560 cases, 559 passed, one known `QuestionCitationTests.entireCorpus` failure** (8994 parsed
  versus 9416 expected; 518 fallbacks versus 96 expected). All seven new boundary persistence,
  resume-rule and cached word-count cases passed. These are unit tests of the saver used by the
  callbacks; no physical-device lifecycle flow was exercised. `git diff --check` passed.
- **Device findings still pending.** Rome's paired iPhone is an iPhone 16 Pro / iOS 27.0.1.
  Sandboxed CoreDevice timed out; outside the sandbox it listed the device, then app inspection
  failed once with connection reset by peer. The retry succeeded and listed only the two existing
  Promised Land bundle IDs, with no identifiable separate perf app. No app was installed, replaced
  or uninstalled. The prior iPhone measurement harness was not found among the available project
  or temporary harness files; its path/command was requested. No same-harness fd715d6/fix John 3
  or Psalm 119 measurements, hitch ms/s, worst gaps, fps, 120 Hz confirmation or Time Profiler
  parent-body confirmation is claimed. Keep these as outstanding acceptance checks, including
  uninstalling the disposable perf app after the eventual measurement. Release runtime unverified.
- No REVIEW items, schema changes, new debug tooling or Remove-before-release items. No commit.

## Stage 34 physical iPhone profiling follow-up (13 Dec 2026)

- Rome authorised replacing the old harness comparison with manual scrolling of the current code.
  Command-line `xcodebuild -configuration Release` for the connected iPhone succeeded, with `-O`
  observed in the Swift compiler command. Scheme files were not changed. Products and matching
  dSYM (UUID `45A8896D-A5E1-38C5-87FA-374E929FA13B`) are in
  `/tmp/pl34-device-scroll/Build/Products/Release-iphoneos/`.
- Installed successfully over the existing `com.Rome.PromisedLand` app, signed with the existing
  team and development entitlements; no uninstall, reset, seed or data migration. The app was
  launched normally. Built Info.plist confirms iOS 26 minimum and the ProMotion opt-in enabled.
  This command-line product reports bundle version 5 (previously installed version was 6).
- After USB reconnect, Instruments saw the iPhone online. Direct attachment by name and PID
  still failed; device-wide recording succeeded with Animation Hitches + Time Profiler + Core
  Animation FPS + SwiftUI, filtered to `Promised Land (7919)` for app findings. This adds profiling
  overhead; it is one manual run, not a baseline comparison. The command requested 20 seconds;
  some instruments retained events past that while stopping, so the primary hitch count below
  explicitly uses trace timestamps **0–20 s**. John 3 scroll-start/stop were signalled in chat;
  there is no signpost identifying every finger-down/deceleration interval.
- **John 3: 19 app-attributed hitch events in 0–20 s**, counting each app row once, excluding the
  duplicate SpringBoard/n/a rows for the same swap. Total reported hitch duration 1,133.49 ms;
  largest 666.78 ms at 18.385640 s. This count includes phase boundaries; it is not a pure
  finger-down-only count. For transparency, 5–14 s contains 3 hitches (25.00, 16.67, 29.17 ms).
- **120 fps not confirmed.** Core Animation FPS reported 57–60 during the sustained activity
  around 6–13 s, with lower values in other intervals, maximum 60 for the whole counter log.
  Display VSync rows within 5–20 s include 314 gaps near 16.7 ms, 39 near 8.3 ms and 21 near
  12.5 ms, plus longer gaps. Thus 120 Hz intervals occur, but the recording does not establish
  sustained 120 fps app presentation. FPS is device-wide; VSync gaps are display intervals, not
  a measurement of unique app frames.
- Symbolicated CPU call tree for **3–20 s** contains reader work but **no HomeView or
  LibraryHubView symbols**. SwiftUI events give the stronger qualification: HomeView updates
  at 18.124576 s, LibraryHubView at 18.075301 and 18.157424 s. The first updates' recorded root
  causes include ScrollPhaseProvider / OnScrollPhaseContextChangeModifier; the second Library
  update includes sheet/environment changes. Neither parent has a recorded body update before
  18 s in this trace. This supports removing repeated parent work during the earlier scrolling,
  but does not establish that the parents never run throughout the captured interaction. Idle
  saves intentionally publish UserDefaults changes. No claim that every parent update is proven
  to be an idle save, or that absence from sampled stacks proves absence of execution.
- Artifacts: `/tmp/pl34-john3-device.trace`, matching-symbol version
  `/tmp/pl34-john3-symbolicated.trace`; extracted `/tmp/pl34-john3-cpu-symbolicated.md`,
  `-hitches.md`, `-fps.md`, `-vsyncs.md`, `-home-updates.txt`, `-library-updates.txt` (same prefix).
- **Psalm 119 recorded after Rome's ready signal**, with the same instruments and manual
  scroll-start/stop instructions. Device trace `/tmp/pl34-psalm119-device.trace`; symbolicated
  trace `/tmp/pl34-psalm119-symbolicated.trace`. Same dSYM UUID and running app PID as John 3.
- **Psalm 119: 7 app-attributed hitch events starting in 0–20 s**. Listed durations are 12.50,
  8.33, 8.33 ms, about 1.79 s, 16.67 ms, 12.50 ms, and about 1.60 s. The long events start
  at 15.014374 and 19.948539 s. Sum of the displayed full event durations is about 3.45 s;
  the final event crosses 20 s, so this is not hitch time clipped to the analysis window.
  Hitches are counted by event start, with duplicate SpringBoard/n/a rows excluded. The first
  part of the trace is idle/start latency; these are captured-window counts, not a precisely
  marked finger-down-only benchmark. No baseline or repeatability claim.
- Psalm 119's symbolicated **3–20 s Time Profiler** call tree includes reader work and has
  **zero HomeView / LibraryHubView symbols**, with zero unresolved app frames. SwiftUI confirms
  no recorded parent body updates within **0–20 s**. Its only HomeView update is at 30.070600 s;
  LibraryHubView updates at 30.031229 and 30.087304 s, after the primary window. Root causes again
  include scroll-phase changes (and sheet/environment changes for the second Library update).
  Together with John 3 this supports removing repeated parent work while the reader scrolls,
  while retaining parent updates at boundaries. The John 3 events at ~18 s prevent claiming
  zero parent updates throughout both entire captured windows.
- **120 fps remains unconfirmed for Psalm 119 too.** Core Animation FPS readings include 60 at
  ~11–14 and 19 s, 41 and 35 at ~16–17 s, and zeros/one elsewhere; maximum 60. Display VSync
  gaps in 5–20 s include 240 near 8.3 ms, 105 near 12.5 ms, 9 near 16.7 ms, 56 near 100 ms,
  and other longer gaps. Thus the panel does use 120 Hz intervals, but device-wide FPS and
  display cadence do not prove 120 unique app frames per second. The long stalls remain
  unassigned to a cause; these recordings used multiple instruments with overhead. No further
  app fixes were authorised or made as part of this measurement request.
- Extracted Psalm files: `/tmp/pl34-psalm119-cpu-symbolicated.md`, `-hitches.md`, `-fps.md`,
  `-vsyncs.md`, `-swiftui.txt`, `-home-updates.txt`, `-library-updates.txt`, `-metrics.json`
  (same prefix). John metrics also saved as `/tmp/pl34-john3-metrics.json`.
- Both requested chapter captures are now recorded and inspected. The desired sustained-120-fps
  confirmation was not established; parent body absence is limited as described above. The normal
  app remains installed. No scheme changes, new app code, resets, uninstall or commit in this
  profiling follow-up. `git diff --check` passed. Tests were not rerun for this notes-only follow-up;
  the earlier full-suite result remains 559 passed / one known citation-test failure.

## Stage 35 checkpoint A — reader fixes (14 Dec 2026)

- Branch `stage-35-polish`; started with a clean tree. Checkpoint A only; no commit.
- Marker strokes now take their baseline from a body glyph rather than the raised verse number,
  and join individual glyph bounds instead of accepting a full TextKit fragment rectangle. This
  keeps the first line aligned with subsequent lines and ends each rounded stroke at the words.
  Padding stays 2 pt vertically / 3 pt horizontally; theme colours, drop-cap tile and text layout stay.
- Saved positions and explicit verse jumps use the verse's internal line target at the vertical
  centre. The row is reached first so lazy paragraphs can lay out, then the exact line settles.
  The counter starts at the requested/saved verse and ignores intermediate layout callbacks until
  the reader scrolls. A swipe still wins over a delayed jump. From the start resets to verse 1;
  keyboard scrolling resumes the ordinary counter updates. Resize restoration remains separate.
- Bible text scales the Aa base size with the system body metric, capped at 2× (19 becomes up to
  38 pt; the 30 pt Aa maximum becomes up to 60 pt). iPad keeps its orientation-specific base sizes.
  The same effective size drives TextKit, highlights, hit locations and layout restoration; Aa
  still displays/changes the unscaled base. Bible-text Dynamic Type source audit: PASS. This is
  not an accessibility-label claim for the whole app (checkpoint B).
- Journey Continue, stop-card chapters and Insight Card Read now present a full-screen Library
  stack with the chapter over it, including when reached through the profile's journey sheet.
  Reader Back pops to the Library; its island/back and focus actions forward to the enclosing
  reading/island presentation. This removes the non-reading sheet's island strip above the reader.
- `ReaderResumeStore` uses `UserDefaults(suiteName: "PromisedLand.ReaderPosition")`. On first use,
  only `reader.resume.*` keys are copied from standard defaults; existing suite values win and
  the completion marker lives in the new suite. Legacy keys are retained, never overwritten.
  Scrolling still stays in `ReaderPositionSaver` memory until a lifecycle boundary; saving at that
  boundary writes only the new suite. Source audit found no other standard-defaults writes in the
  scroll/idle callbacks or the reached-end callback. First tips, highlight tips and settings still
  save on their explicit actions; API usage saves on requests, not scrolling. Parent invalidation
  has not been re-profiled here. The existing DEBUG erase-everything action also clears the new
  suite when the owner explicitly uses that action; no erase/reset action was run on real data.
- Quote-label audit: no `WEB` label remains in Swift source. Built-in chapter labels use their
  translation abbreviation; question evidence, wrong-answer quotes and book Look for use the
  actual quoted chapter's translation (ASV fallback is labelled ASV). No quote code change needed.
- Initial full suite: **561 cases, 559 passed, 2 failed**. Known `QuestionCitationTests.entireCorpus`
  mismatch (8,994 parsed / 518 fallbacks); `QuestionDataTests.fillInWordBank` also failed to find
  its randomly sampled fill-in question, the same flake documented in Stage 34. Neither source
  was changed. The new migration test passed (copy once, preserve newer positions, leave standard
  defaults unchanged, don't resurrect a cleared position). Build Project succeeded before this run
  and again after the final navigation/keyboard follow-up.
- Largest-type verification found Psalm 119's three-digit verse numbers wrapping in the fixed
  26 pt gutter. `PassageStyle.numberColumn` now measures room for three digits, shared by drawing
  and touch measurement. At system accessibility XXXL + Aa 30, verse 100 stays on one line;
  the counter and controls remain readable. The new gutter regression test passes.
- Full suite on iPhone 17 / iOS 27.2: **562 cases, 561 passed, one failed**, the known
  citation-corpus expectation above. The random fill-in test passed. A further full run after the
  final stop-card hit-area fix gave the same counts (no skips or unrun cases). Latest result bundle:
  `/var/folders/kv/tx3wjttn72q122xhrpvw0bh00000gn/T/ActionArtifacts/C6A5B5B3-D71F-4874-8830-6685768FFDD8/RunAllTests/Test-Promised Land-2026.12.14_10-58-48--0800.xcresult`.
- Simulator evidence (`/tmp/stage35-A/`): BEFORE John 3:6 at the top with counter 1;
  AFTER the verse centred with verses 3–5 above and counter 6. Small 20/60 pt scrolls retained 6.
  Chapter-picker reference John 3:16 centred; From the start returned to the opening and counter 1.
  Journey stop → Ruth 1 is full screen, Back → Library → island worked. Exodus 1:8 first-line
  height/end bounds checked in Cream, Clay and Night. Ruth 1's drop-cap/mid-line markers and
  Psalm 23:4's wrapped poetry markers also passed in all three themes (Aa 19, system Large).
  Explicit John 3:2 stayed top-clamped with the chapter header and verse 1 above, counter 2.
  Screenshots establish the captured states, not frame-by-frame flash exclusion. Normal and maximum
  type runs used per-launch overrides; no persistent system text-size change. Both device sessions
  were closed. No physical device, Release runtime, performance or 10-minute memory check here;
  these remain checkpoint B. Owner device follow-up: reopen a part-read John 3, try John 3:16,
  maximum system text + Aa 30 / Psalm 119:100, and journey/profile/Insight Read → Back → Library.
- iPad mini / iOS 27.2: journey-map Continue, Insight Read, and Profile → journey → stop → chapter
  all open the full-window reader with no island strip, Back → Library. The profile's stop row
  exposed an empty centre hit area: the label worked, but the row's centre did not. Added a rectangular
  content shape to the whole 44 pt row; the latest build opened the reader on the first centre tap.
  Only FirstTips was dismissed on this simulator; no avatar edit, reading reset or completion.
- Tooling interruption: trying two simulator sessions in parallel replaced Xcode's shared run target,
  closed the iPhone stdout and produced a Crashed state / target-mismatch error. This is not evidence
  of a source crash. Sessions were closed and verification resumed with one active target at a time.
- **NOTICED BUT NOT FIXED:** the existing DEBUG API usage badge becomes oversized at the largest
  system text size and can cover the top controls. Hidden via its existing preference for the
  largest-reader check; no Release badge exists. Leave its UI polish for checkpoint B.
  The existing temporary welcome/jump tint also does not consistently use the theme-specific
  Wheat tokens from §8 (`PassageStyle.highlight` / `highlightInk`); this pass preserves its existing
  colours while fixing stroke geometry. Include it in checkpoint B's theme audit. On the iPad
  early saved-verse capture, the welcome pill also partly covers the chapter heading; include that
  placement in checkpoint B's overlap pass (`ipad-profile-journey-reader.png`).
- No SwiftData/schema, reading history, gate, timing, signing, keys, scheme or reviewable content
  changes. Nothing new for REVIEW.md or Remove before release. Checkpoints B and C remain pending.

## Stage 35 checkpoint B — full pass and performance (partial, 14 Dec 2026)

- Branch `stage-35-polish`; no commit. Checkpoint B is **partly done** (see "Not done"). Screenshots in `/tmp/stage35-B/`.
- A5 confirmed on iPhone 17 simulator (Night): journey map Continue opens the full-screen reader with no island strip,
  Back → Library (also verified on iPad mini in checkpoint A). No new test: the app has no UI-test target and
  presentation can't be unit-tested; this is simulator evidence only.
- The three items noticed in checkpoint A: (1) the DEBUG API badge is now a fixed 10 pt, one line, shrinks to fit, opaque
  cream with theme-safe ink, so it no longer grows with system text (DEBUG only; no Release badge). (2) The temporary
  welcome/jump verse now uses the §8 Wheat for the theme with dark ink (`PassageStyle.highlight` / `highlightInk`);
  covered by `ReaderPolishThemeTests`. (3) The iPad welcome pill over the heading: **not changed** (see below).
- **Removed part of the earlier WIP:** the previous agent's heading-hiding for the welcome pill (`onGeometryChange` +
  `ReaderWelcomeLayout` + its test) was removed because it broke the saved-verse jump. With it, opening John 3 with a
  saved verse 6 stayed at the top while the counter said "Verse 6" and no pill appeared (iPhone 17 and iPhone SE
  simulators); without it, verse 6 is centred with Wheat marking and the pill. Cause is most likely the state write
  during the first layout. The original code is kept at `/tmp/stage35-wip-before-heading-removal.patch`. The pill
  floating over text is how the mockup draws it (`iPadResume`), so the overlap with "Chapter 1"/ASV on a very early
  saved verse is left for Rome (an option: dismiss the pill as soon as the reader scrolls).
- Fix: on Clay and Night the app uses the dark colour scheme, which made system text on always-cream screens white on
  cream (journey map title "Ruth" was nearly invisible, back button faint). `themedScreen()` now sets
  `toolbarColorScheme(.light, for: .navigationBar)`. Verified on the journey map (Night). Other cream screens that use
  `themedScreen()` get the same fix but were not each re-checked; body text using default colours is not audited.
- Profile journey sheet gets a Done button (previous WIP, kept).
- Full suite: **565 cases, 564 passed, 1 failed** — the known `QuestionCitationTests.entireCorpus`.
- Optimised build for a real iPhone: `xcodebuild -configuration Release -destination generic/platform=iOS` (normal
  bundle ID, existing signing, throwaway derived data `/tmp/pl35-release-dd`) → **BUILD SUCCEEDED**. Not installed.
- Correction: an earlier draft of this entry said the island's colour follows time of day. It does not: the island has no
  time-of-day or dusk model; the sea is the fixed `Earthy.sea` (#BFD9DE). The darker sea seen behind sheets was the dim.

### Checkpoint B, continued (14 Dec 2026, after Rome's decisions)

- **Home island status bar** follows the island's sky: `IslandSkyStatusBar` (ReaderTheme.swift) picks dark icons when the
  sky is light, light icons when it is dark. The sky is the fixed sea colour, so today the island always gets dark icons;
  if a dusk/night sky is added later it only needs to supply its hex. `HomeView` sets `IslandSkyState.shared` while the
  island is the visible screen (no sheet, no interior, not covered); `ReaderAppearanceScheme` reads it at the root (a
  nested `preferredColorScheme` can't beat the root one). Elsewhere the theme rule is unchanged. Verified on the iPhone 17
  simulator in Night: dark icons on the island, light again when a sheet opens. Tests: `IslandStatusBarTests`.
- **Welcome pill** never covers the chapter title or translation chip: `ReaderWelcomePlacement.top` puts it just below the
  heading when the heading would overlap the default spot. It fades on the first scroll or after 4 s
  (`ReaderWelcomeTiming`), whichever is first. The heading is never hidden, and saved-verse centring works (re-verified
  John 3 verse 6). Tests: `ReaderWelcomePillTests`. The heading frame is held in an `@Observable` (`ReaderHeadingFrame`)
  so the reader body doesn't re-render.
- **Dynamic Type (largest accessibility size) fixes:** home bottom-bar labels (one line, scale to 0.8, type size capped at
  XXXL); Profile Edit avatar/Share row stacks and the stat grid goes to one column; Journeys rows allow the progress line to
  wrap and keep the figure; Library streak-pill flame no longer overflows. Verified in the simulator.
- **Colour:** `themedScreen()` also sets `.environment(\.colorScheme, .light)`, so default-coloured text and controls (e.g.
  Settings toggle labels, white on cream in Night) stay dark. Checked in Night: Profile, Settings, Friends, Journeys,
  Library (Clay + Night), home. Avatar creator preview bob respects Reduce Motion.
- **New DEBUG tooling:** `-autoScrollReader` and `-autoScrollReaderPasses N` (ContinuousReaderView, `#if DEBUG`) scroll the
  open chapter to 3/5 of the way and back so `-perfLog` can measure reader scrolling. Added to "Remove before release".
- **Device numbers — iPhone 16 Pro, optimised build** (Release-level `-O` with `-DDEBUG` so the launch flags work; the
  Release build itself has no such flags, so these numbers are close but not the shipped binary). Simulator is not the device;
  iPhone 11/SE not measured.
  - John 3 auto-scroll: 60–80 fps (avg 77), worst frame 24 ms; 16 hitches in 80 s, max 16.7 ms.
  - Psalm 119 auto-scroll: ~59 fps (54–60), worst 41 ms, 3 s above 33 ms; 11 hitches, max 33 ms.
  - Frames over 100 ms: only at launch (77–341 ms) and the first open of a chapter from the island (John 3 130 ms, Psalm
    119 181 ms, one frame each, then 60 fps). The ~380 ms around open is first-use type metadata, layout and GPU submit with
    no single hot spot.
  - Island: `-autoPan` 60 fps, worst 17.7 ms, memory steady 237–267 MiB. `-autoZoom` 60 fps, worst 18.4 ms, but memory rose
    ~292 → 586 MiB in 45 s; the 10-minute island run did **not** complete (see below), so whether it plateaus is unknown.
  - Reader memory over ~9 minutes: 150–220 MiB, no growth (first minute mean 184.5, last 170.2); launch peak 310 MiB.
  - **120 Hz not confirmed:** programmatic scroll hit 80 fps, idle 60. Finger scrolling can't be driven from here.
  - Three multi-second display-link stalls appeared in one console log during the reader run. They did not reproduce under
    `xctrace`; they coincide with host activity and are probably the console pipe, which is unproven.
- **Phone problems found:** the 10-minute island run failed twice: first with a CoreData `disk I/O error` (SQLite 4618) and
  later because the phone was locked. Installing the final Release build failed with `No space left on device` (POSIX 28).
  The phone is out of storage; that likely explains the I/O error. Nothing was deleted. The phone still has the earlier
  optimised `-DDEBUG` build. Reader-position preferences changed by the auto-scroll runs were restored from backup.
- **Reduce Motion:** code audit shows it is handled widely; the avatar-creator preview bob was the one gap (fixed).
  **Reduce Transparency:** the app uses no system materials or blur; audit only, not run. **VoiceOver:** accessibility
  hierarchy of ~20 screens showed no unlabelled buttons; reader and hold-to-finish expose labels, hints and actions.
  VoiceOver itself was not run. **Bold Text:** could not be enabled on the simulator; unverified.
- Full suite: **573 cases, 572 passed, 1 failed** — the known `QuestionCitationTests.entireCorpus`.
- Not done: screen × theme × device matrix is partial (iPhone 17, SE, iPad Pro 13 portrait Library in Night, iPad mini John
  3); iPad landscape and iPad on-device. No schema, reading history, gate, signing, keys or scheme changes; nothing for
  REVIEW.md.

## Stage 35 checkpoint C — release clean-up (14 Dec 2026)

- Branch `stage-35-polish`. Rome approved and committed checkpoint B before this work. No commit,
  merge or push in this pass. The welcome pill over the first body lines is accepted; no pill change.
- Installed the requested existing Release app from `/tmp/pl35-release-dd` on Rome's iPhone 16 Pro.
  Then installed the existing optimised `-DDEBUG` build for zoom + pan. No seed/reset flags, reader
  scrolling, reading completion or data deletion was used on the phone.
- **Island memory:** existing 37-node island, `-autoZoom -autoPan -perfLog`. The first console run
  ended at 484 samples when the chat turn was interrupted. A detached run collected **633 active
  samples over 785 s**, including an inactive interval with no new samples. Activating the app
  resumed the same PID (1835), preserving its warmed cache. Sampling was extended rather than
  counting that interval as island use. This is ten active minutes, not ten uninterrupted minutes.
  Ten-second readings: `/tmp/pl35-C-memory-10s.csv`; repeated readings are marked
  `fresh_app_sample=False`. Full log: `/tmp/pl35-C-island-final.log`.
- **Plateau:** active-minute means 557, 586, 550, 571, 574, 571, 615 (reactivation), 578, 574,
  577 MiB; final 33-s mean 576 MiB. Final footprint 584 MiB; sampled peak **684 MiB**, including
  reactivation and the short Instruments capture. Steady state is roughly **580–600 MiB**, with
  no sustained climb. This is total physical footprint, **not** measured image-cache occupancy;
  it is above the cache's 512 MiB budget. `NSCache.totalCostLimit` is advisory, not a hard app limit.
  No full-Bible memory claim: this measured the current 37-node island, not a seeded 66-Place island.
- Missing console samples prompted a 15-s Time Profiler capture
  (`/tmp/pl35-C-console-stall.trace`): 36 ms CPU samples, no Hangs rows; lifecycle was unknown
  because Instruments did not launch the app. The interaction tools could not inspect this physical
  phone. Reactivation restored sampling without changing PID. This supports inactivity, not a
  diagnosed renderer hang. Earlier multi-second frame gaps remain unclassified; no fresh 120 Hz claim.
- **3–4 GB phone estimate, not a measurement:** a similar 600 MiB footprint is about 20% / 15%
  of physical RAM, respectively. Screen size, GPU backing and OS pressure can change that; no
  iPhone SE/11 or full-island safety claim. A follow-up proposal is a 192 MiB / 256 MiB reusable
  image budget (roughly physical RAM / 16, capped at 512 MiB), bounded fallback pictures and
  memory-warning purging of nonvisible pictures and abandoned partial renders. Preserve the
  current frame's held pictures until a safe replacement exists (notes 110/112). Reducing only
  `images.totalCostLimit` cannot bound `lastPlacePictures`, `held`, partial renders or GPU backing.
  No cache/rendering change was made: the measured scene plateaus, and Rome requested a proposal first.
- Removed Stage 30 / Stage 34 review files and app branches; the full-Bible preview folder,
  Settings button, Home presentation and dedicated tests; the reflection, forced-offline and
  first-journey replay fixtures; `PageReaderView` with page-turn/planning/spread tests; the unused
  legacy `LibraryView` and its preview. The continuous reader and live Library hub are retained.
- Ordinary growth, LOD, edit-mode and Library tests shared the preview's deterministic reads.
  These reads now live only in `Promised Land Tests/BibleProgressFixture.swift`, along with the
  existing complete-island assertion. Preview isolation tests and the preview-only Collect All
  test were removed with the feature. No model/schema/migration or reading-gate changes.
- Fixed the four actor-isolation warnings: catalog filtering and stored reader-setting access
  are main-actor operations; the default local search service is resolved inside the model's
  main-actor initializer. No unsafe concurrency annotations or build-setting changes.
- Shared scheme audit: Run **Debug**, Archive **Release**, no launch arguments. It already
  matched checkpoint C, so **no scheme edit** was needed.
- Validation: Build Project passed after cleanup. All **28 search/window-layout cases passed**
  for the isolation changes. The first full-suite build exposed a missing subset method while
  moving the fixture; corrected before the final run. Final full suite: **561 cases, 560 passed,
  1 failed**, the known `QuestionCitationTests.entireCorpus` mismatch (8,994 parsed / 518 fallbacks).
  No skipped or unrun cases. Result:
  `/var/folders/kv/tx3wjttn72q122xhrpvw0bh00000gn/T/ActionArtifacts/889948FC-FF3A-447C-B18C-83E1A4FA3CBF/RunAllTests/Test-Promised Land-2026.12.14_17-46-00--0800.xcresult`.
- **Release archive succeeded** at `/tmp/pl35-C-release.xcarchive`. No orientation, missing-icon,
  privacy-string or actor-isolation warnings. One tooling warning: App Intents metadata extraction
  skipped because there is no AppIntents.framework dependency. No App Intents changes requested.
  Archive log: `/tmp/pl35-C-archive.log`.
- Installed the final clean Release app from the archive on the same phone after profiling.
  Release launch succeeded without DEBUG flags; the installed archive process remained running
  on the subsequent process check. This is a launch smoke check, not visual Release-flow verification.
- Developer UI checked before/after on iPhone 17 / iOS 27.2 Debug: Preview full Bible and Replay
  first-time journey are absent, FPS/API and other retained tools remain, Settings Done returns
  to Profile. Evidence: `/tmp/stage35-C/developer-before.png`, `developer-after.png` and their
  hierarchy files. No new UI issue seen in this narrow check; the interaction session was closed.
- Owner follow-up: on the installed Release build, open Library → a chapter → Back, then pan and
  pinch the island and open/close Settings. No new animation, layout or reading-timer behaviour
  was introduced. iPhone SE/11 and full-Bible on-device memory remain unmeasured.
- No signing, keys, stored models, saved reading history, reading timing or reviewable content
  changes. Nothing new for REVIEW.md. Permanent DEBUG tools are listed below.

## Stage 35 image cache follow-up (14 Dec 2026, uncommitted)

- **Budget:** the island picture cache was 512 MiB on every device. It now follows RAM
  (`IslandRenderCache.imageBudget(forPhysicalMemory:)`): 256 MiB at 6 GB and up, 192 MiB at 4–6 GB,
  128 MiB below that. The iPhone 16 Pro (8 GB) gets 256 MiB.
- **Fallbacks bounded:** `lastPlacePictures` (the stand-in for a Place while a new zoom is made) was
  unbounded. It is now least-recently-used, capped at a fifth of the budget; what is on screen is
  touched every frame so it is never dropped. Half-made chunks (`partial`) are dropped as soon as no
  queued job wants them.
- **Purge:** `purge(keepingOnScreen:)` empties the cache, fallbacks, half-made pictures and the queue.
  A memory warning keeps the pictures on screen (so the next frame looks the same); going to the
  background keeps nothing (coming back makes what the first frame needs, in that frame).
  Nothing is lost for good: pictures are always redrawn from the island. No saved data is touched.
- **Tests:** `purgeRecovers` and `budgetsAreBounded` in `PanGlitchTests.swift`; the existing
  `survivesMemoryWarning` now goes through the real purge. Full suite: 562 of 563 pass. The one
  failure, `QuestionCitationTests/entireCorpus` (parsed 8994 vs 9416, fallback 518 vs 96), is in the
  question corpus, not the renderer. I did not re-run it on a clean tree to confirm it is pre-existing.
- **iPhone 16 Pro, Rome's own island (not the full Bible), Debug, 10 min** with `-autoPan -autoZoom`
  and a simulated memory warning every 120 s: 60 fps average (616 s logged; 2 seconds under 55, min 47);
  slowest second 227 ms (the first seconds after launch), p99 33 ms. Footprint plateaus around
  515–535 MiB on average per two-minute window with peaks of 639, 658, 647, 677, 714 and 722 MiB: the
  peak still creeps up slightly over the run. Each warning drops the footprint by about 200 MiB, it is
  back within about 4 s, and fps stays 58–60 (worst frame up to 44 ms) while it does. No crash or error
  in the log. I did not look at the screen, so "no visual glitches" is not confirmed by eye.
  There is **no before-number** on this device for the old 512 MiB cache.
- **Full Bible not measured on the iPhone.** `-fullBiblePreview` was removed in checkpoint C, and
  `-seedAll` writes reads into the real store, so it was not run on Rome's phone. A full-Bible
  simulator run (Stage35 SE, `-seedAll 1`) was started; at 211 s it averaged about 50 fps with the
  footprint flat at 96–121 MiB. It had not reached 10 minutes when this was written. Simulator numbers
  are not device numbers.
- Added `-memoryWarningEvery N` (DEBUG only): posts the system memory-warning notification every N
  seconds, as Xcode's Simulate Memory Warning does. It is a permanent DEBUG tool, not for removal.

## Stage 37 — Checkpoint A (15 Dec 2026, uncommitted)

- **One shared choice.** `AppThemeChoice` keeps `reader.theme` and adds `system` alongside
  `cream`, `clay` and `night`. `MyApp` initializes a missing key before the first screen:
  onboarded users get Cream, new users get Match iPhone, and an existing choice is retained.
  Each window resolves the choice once and supplies `EnvironmentValues.appTheme`. The reader,
  Library, reading questions, book openings and character welcome now consume that value;
  only controls that write the choice retain their theme storage binding. New screens use
  the theme tokens from the start. The remaining screen conversion is Checkpoint B.
- **The system appearance trap.** On the iPhone 17 Simulator, with the system in Light and
  the app in Clay, both scene and window reported Dark while the screen still reported Light.
  `preferredColorScheme` therefore makes scene traits unsuitable too. The root reads
  `view.window.windowScene.screen.traitCollection`, independently for each window. It refreshes
  on that scene's activation and checks once a second only while Match iPhone is selected in
  an active foreground window, because UIScreen offers no public appearance-change registration.
  Fixed choices and inactive windows do not run that task. Content waits for the initial reading
  of the system appearance. Temporary diagnostic logging was removed.
- **Controls.** Settings opens Appearance, with the four source-defined tiles, the split Aa
  preview and the exact explanatory copy. There is no Haptics row. Both Aa panels offer the
  same four choices; their existing phone and iPad tile heights are preserved. The Library
  button still advances the resolved Cream → Clay → Night cycle, leaving Match iPhone on
  the first tap. The existing Cream/Clay/Night status-bar rule and the island's sky rule remain.
- **Island bars only.** The status chip, toast and MainBar use system glass tinted with the
  theme card at 0.66 / 0.70 / 0.72, source-defined light edges and shadow. Reduce Transparency
  uses a solid card instead. Unselected labels use theme text; the selected item uses theme
  text as fill and onText for its label and icon, as Rome clarified. No renderer, sky, sea,
  ground, Place or sprite drawing code changed, and no palette tokens were added. Final
  screenshot review also removed CompactLabelStyle's old terracotta override, so status
  icons inherit the same theme text colour as their counts.
- **Character presets.** Added `lighterTan` (#DBA67E) between warm and tan, and `black`
  (#2E2420) first among hair colours. All original raw values remain. The 13 presets change
  only skin and hair colour per D11; their other parts stay unchanged. Old JSON avatars retain
  their choices. The older hex-colour migration keeps its original nearest-colour palette,
  excluding the new swatches, so even players without saved AvatarConfig JSON keep their look.
  Tests cover both old-avatar paths, the resolver, defaults and all 13 presets.
- **Build and tests.** Final Xcode Build Project passed on Stage35 SE with no reported errors
  (log `BuildProject-Log-20261215-140723.txt`). The full suite ran 569 tests: 568 passed,
  one failed, none skipped or unrun. The only failure is the expected
  `QuestionCitationTests.entireCorpus` mismatch (8,994 parsed / 518 fallbacks, expected
  9,416 / 96). All five new tests passed. Result:
  `/var/folders/kv/tx3wjttn72q122xhrpvw0bh00000gn/T/ActionArtifacts/1F7C2338-B916-4476-BECB-3DF4A0832C6C/RunAllTests/Test-Promised Land-2026.12.15_14-07-27--0800.xcresult`.
  A separate Release Simulator build was attempted with the same project settings, but the
  shell sandbox blocked CoreSimulator and Swift macro execution (`sandbox_apply: Operation
  not permitted`, followed by malformed macro-plugin responses). That build was interrupted;
  Release compilation and Release UI behaviour remain unverified. Log: `/tmp/stage37-A-release.log`.
- **Simulator checks.** iPhone 17 / iOS 27.2 Debug: Appearance and island captures in
  Cream, Clay, Night and Match iPhone in system Light and Dark. Returning from Simulator
  Settings updated the still-running app both ways, including the open Appearance page and
  the island. All split Aa details are visible in the refreshed captures, and the actual
  accessibility button names are Match iPhone / Cream / Clay / Night. Phone Aa fixed choices
  update live. SE / iOS 27.2 Debug (375 pt): all four Aa choices fit at default and the maximum
  accessibility text size; lighter tan appears between warm and tan, Black is the first hair
  swatch and the player's Brown remains selected. Reduce Transparency was checked on: the
  chip and MainBar use solid card fills. Text size and transparency were restored afterward.
  iPad mini / iOS 27.2 Debug: all four 72.5 × 64 pt Aa tiles fit the existing 360 pt popover;
  Match iPhone resolves Cream in system Light, and the first Library cycle changes it to Clay.
  Reopening Aa confirms fixed Clay selected and Match iPhone off. Screenshots:
  `/tmp/stage37-checkpoint-a/{iphone17,se,ipad}/`.
  The iPhone 17 island matrix was refreshed after the status-icon fix, using the same existing
  DEBUG camera arguments (`-islandZoom 1 -islandPan 0,0`, default turn) for all five captures.
  These final comparison captures used relaunches; the live system-switch checks above did not.
  The sky still has dark
  status-bar icons, including with Match iPhone in system Dark. Native reset confirmations
  were opened and canceled: light in Cream, dark in Clay/Night. No reset was performed.
  All interaction sessions were closed and Xcode's original Stage35 SE destination restored.
- **Image comparison limits.** The world remains animated in the screenshots (waves and
  figures move), so the captures do not establish whole-image pixel equality. No physical
  device, simultaneous iPad windows or scheduled system change while continuously foreground
  has been checked. The once-per-second foreground path is implemented; the observed live
  system checks used Settings and return, without relaunching the app.
  The toast was not triggered (no waiting baskets on the iPhone 17 fixture); its foreground
  and shared glass modifier were checked in code. The selected MainBar item is covered by
  the presented sheet, so its specified text/onText styling was checked in code. Other native
  menus were not exercised; the full inventory pass is deferred to B/C.
- **NOTICED BUT NOT FIXED.** At maximum accessibility text size on SE, the existing avatar
  introduction clips its title/subtitle and Female label; the editor's Female label wraps.
  These screens were not changed in A. The new swatch rows were checked at the default size.
  The known question-corpus test failure remains. The wider screen/theme accessibility pass
  and the existing screen conversion belong to B/C.
- **Scope.** Checkpoints B and C have not started. No SwiftData schema, reading history,
  reading gate, signing, keys or reviewable content changed. No REVIEW.md or removal-list
  additions, and no new DEBUG tools. Nothing has been committed.
- **Files.** `ReaderTheme.swift`, `MyApp.swift`, `SettingsView.swift`, `SettingsExtras.swift`,
  `ReaderPopovers.swift`, `HomeView.swift`, `AvatarParts.swift`; environment consumers in
  `Bible/BibleViews.swift`, `BookOpeningPage.swift`, `ContinuousReaderView.swift`,
  `IslandCharacters.swift`, `LibraryHubView.swift`, `ReadingQuestionView.swift`, `ReadingViews.swift`;
  new `Promised Land Tests/AppThemeChoiceTests.swift`, and this note.

## Permanent DEBUG tools

- `-memoryWarningEvery N` posts a simulated memory warning every N seconds (see the cache follow-up above).
- `-seedAll`, `-seedHighlights` and `-resetProgress` remain development tools. Seeding and reset
  write progress only when explicitly requested; they are not used on the owner's phone for profiling.
- `-perfLog`, the FPS overlay, `-autoPan`, `-autoZoom`, `-autoZoomOut` and `-autoTurn` remain
  performance tools. Footprint and sampled peak are samples, not every allocation between samples.
- `-autoScrollReader` and `-autoScrollReaderPasses N` remain reader performance tools (Rome,
  14 Dec 2026). They scroll the open chapter out and back; both stay inside `#if DEBUG`.
- The API usage badge and its Developer toggle remain DEBUG only.

## Remove before release

- Stage 41: remove the temporary `JournalHomeFixtures` in `JournalHomeView.swift` and its call after journal review, replacing the fixture-dependent UI setup without removing the regression tests. `-journalHomeFixture` (24 entries) and optional `-journalHome500` (500 entries) require `-uiTestStore` and compile only for DEBUG Simulator seeding. Keep the permanent UI-test store/device guards.

- Stage 40: remove `Debug/JournalEditorFixtures.swift` and its two hooks in `MyApp.swift` after editor review. `-journalEditorCase new|old|gap|long|reflection|notes` works only with `-uiTestStore`; it never opens a persistent store. Keep the permanent UI-test isolation and device-reset guards.

Stage 35 checkpoint C removed the temporary review harnesses,
full-Bible preview, reflection/offline/replay fixtures, old paged reader and their dedicated tests.
The shared scheme already has Run = Debug, Archive = Release, and no enabled launch arguments.
The permanent DEBUG tools above remain compiled out of Release.

## Stage 37 — Checkpoint B (15 Dec 2026, uncommitted)

- Branch `stage-37-app-themes`; Checkpoint A approved and committed by Rome. B was started by one agent and
  finished by another; the work is uncommitted. `Design/Journeys/THEME_INVENTORY.md` lists the screens
  (line numbers are the Checkpoint A baseline) and ends with the B result and the fixed-look list.
- **What B did.** Settings, onboarding and avatar creator, Library, journals, journeys, place cards and
  interiors, quizzes and reflections, friends and groups, shared button/card styles (`Theme.swift`
  now falls back to `appTheme`: filled buttons use `theme.text` / `theme.onText`), and the other
  sheets moved to the resolved theme using the brief's mapping. `ThemedScreen` sets page, tint,
  toolbar and colour scheme for sheets. The inventory missed `ReadingViews.swift` (book rows, close
  button, own-Bible page) and a few fallbacks (`HoldToFinishButton`, `ReadingQuestionView`,
  `QuizView`); these were found with the final search and converted.
- **Left on purpose** (listed at the end of the inventory for Rome): the share *images*
  (`ShareCardView`, verse share card styles), the Collect All button/toast on the island, island
  drawing, the full-screen dark celebrations (`BookDoneView`, `RereadEndView`), per-theme brown hex
  pages in `ReaderTheme`, book-spine ink in the Library, the first-journey scrim.
- **Checks.** Build passed. Full suite: 569 tests, 568 passed, 1 failed, the known
  `QuestionCitationTests.entireCorpus`. Simulator (iPhone 17, iOS 27.2, Debug) with `-reader.theme`
  launch arguments: Clay and Night Profile and Night Settings, Cream Library, all themed correctly.
  Only that sample was looked at. The full screen-by-screen pass, SE, iPad, large text and
  Reduce Transparency belong to Checkpoint C.
- **Checkpoint C scope addition (Rome):** fix avatar creator labels that clip or wrap at the largest
  text size. Verify on SE-size iPhone and iPad alongside the theme, contrast and Dynamic Type pass.


## Stage 37 — Checkpoint C (15 Dec 2026, uncommitted)

- **Rome's decisions on B's fixed looks:** keep all as they were, except Collect All. The button and its
  summary toast now wear the same tinted glass as the island bars (`IslandBarGlass` in `HomeView.swift`
  is no longer private; Reduce Transparency gives a solid `theme.card`). Icon and toast text use
  `theme.text`; the toast no longer uses olive text. The flying sprites and the count badge are unchanged.
- **ChapterReadCover** (`theme.page` text on a `theme.accent` flood): kept. It passes 4.5:1 in all three themes
  (`AppThemeContrastTests.chapterReadCover`).
- **Contrast test** (`AppThemeContrastTests.swift`, uses `HighlightPalette.contrast`): text, secondary, detail
  and accent on page, card and chip; text and secondary on fields; onText on text; the cover; rarity badge
  text on its tinted chip. Three findings, fixed where they are used, not in the token values:
  1. **Cream accent on chip was 4.46:1.** New named token `ReaderTheme.chipAccent` (`chipAccentHex`: Cream
     `9E4423`, Clay and Night the normal accent). Used for accent text and icons on a chip in `Theme.swift`
     (secondary button), `ReadingViews`, `AvatarUpdateView`, `DeepDiveData`, `Groups`, `AvatarCreatorView`,
     `Friends`, `InteriorView` and `VisitedIslandView`.
  2. **`faded` is 3.15–4.2:1 in Clay and Night.** It is only used for a chevron, disabled translation rows
     and the reader's italic joined-text line, so the test requires 3:1 (graphics and disabled controls) and
     says so. If `faded` is ever used for readable copy, use `secondary` or `detail`.
  3. Crown icons (`Color.wheat`) are content colours and are not held to a contrast threshold; they have a glow.
- **Avatar creator at the largest text size** (checked on the SE at the maximum accessibility size, Clay and
  Night): the Male/Female switch and the Randomise / Start from a character / Undo row now switch from one row
  to stacked when the labels don't fit (`ViewThatFits`; the row text stays on one line at full size so the
  fit is real, the stacked chips may wrap). The part thumbnails' labels grow with the text size and may use
  two lines instead of being cut to "Por…". The "Characters just got an update" and onboarding "Who's your
  character?" screens scroll, and their two cards stack when "Female" doesn't fit. The onboarding screen was
  checked only by shared layout code, not on screen (it needs a fresh install).
- **Checks.** Build passed. Full suite: 590 tests, 589 passed, 1 failed (the known `entireCorpus`).
  Simulator, iPhone 17 and SE (iOS 27.2, Debug), launch argument `-reader.theme`: Profile, Journeys, Friends,
  Library, Settings and the avatar creator in Clay and Night, Cream Library. This was a sample, **not** the
  full pass in the brief. Not done: iPad, Match iPhone toggled live (checked in A), Reduce Transparency on the
  new Collect All glass, and the Collect All button and toast on screen (no produce is waiting in the
  `-seedAll` fixture), alerts and menus, and the Cream screens other than the Library.

## Stage 37 — Visual pass (15 Dec 2026, uncommitted)

Rome approved `chipAccent` and `faded` at 3:1. The pass below was run on the iPad mini (A20 Pro) and
iPad Pro 13-inch (M5), iOS 27.2, Debug, plus the iPhone 17 and SE earlier.

- **DEBUG recipe for waiting produce.** `-resetProduce` (new, in `DebugSeed.swift`, DEBUG only) empties the
  Collect All and gift history. Use it with `-seed ruth:1-4*3 jonah:1-4*3` to get 6 produce waiting (two
  baskets of 3). Note `-seedAll` needs a number (`-seedAll 2`); a bare `-seedAll` does nothing, so the
  screenshots in the earlier checkpoints that used it were on a small island. Nothing to remove before release.
- **Launch-argument trap.** `-reader.theme clay` (any saved-setting key) overrides the stored value for that
  run, so the Appearance tiles can't change it. To test Match iPhone, launch without the argument.
  On the 13-inch the app's own preference file ended up holding `night` after earlier argument launches
  (the cause is not known; `simctl spawn … defaults write` writes a different file from the app's container),
  so Match iPhone looked stuck on Night until the key was edited in the container's plist. It was not an app bug.
- **Checked.**
  - Match iPhone toggled live (Simulator Light ↔ Dark, app running): iPad mini landscape island, iPad 13-inch
    landscape with the Profile sheet open, and 13-inch portrait. It followed within a few seconds each time.
  - Reduce Transparency (turned on in Settings on the iPad mini, then turned off again): island chip, MainBar and
    Collect All button are solid theme cards in Night.
  - Collect All: button and summary toast in Clay and Night (glass), solid with Reduce Transparency.
  - Themes by size: Clay (mini portrait; 13-inch portrait and landscape); Night (mini portrait and landscape; 13-inch
    landscape and portrait); Cream (mini landscape; 13-inch portrait and landscape). Match iPhone: both sizes.
  - Alerts, menus, sheets: the Age group menu and the Reset all progress alert (Night); the Delete page alert (Cream);
    Settings → Appearance (Night); Profile, Journeys (Cream), Ruth's journey map, journal shelf and page, reflection
    card, Friends and Groups (Cream, Clay), quiz questions and answers, place card, character welcome.
  - Cream inventory screens (iPad mini landscape): Library, Journeys, journey map, journal shelf and page, reflection card,
    place card, quiz, Friends.
- **Fixed in this pass.**
  1. **Quiz answers greyed out** right after answering, because the row buttons were `.disabled` (text at
     system-disabled opacity on the green/red tint). The tap handler already ignores later taps, so `.disabled` is gone.
  2. **Character welcome halo overlapped the line above it** ("YOU FINISH▒D RUTH'S JOURNEY"): the outer ring is
     15 pt past the 220 pt circle and painted over the label. The figure now has 14 pt of padding.
- **Not covered.** iPad mini Clay landscape, 13-inch Cream with a sheet in landscape, the reader and the rest of
  the first-time tips in all themes on iPad, multi-window or Split View (the Match iPhone code path for several
  windows is untouched since A), the SE with Reduce Transparency, a physical device.
- **NOTICED BUT NOT FIXED.** `ModelContext.resetAllProgress()` (Settings → Reset all progress and `-resetProgress`)
  doesn't delete `ProduceCollection`, `ProduceGift` or `PlacedExtra`, so after a reset, Places that fill again
  start from the old "last collected" date and wait longer to show produce. It touches stored data, so it's left
  for Rome's call. The unthemed `ReadingViews` DEBUG-only line using `Color.terracotta` is a content colour and stays.

## Stage 38 — Checkpoint A (16 Dec 2026, uncommitted)

- **One helper.** `Haptics.swift` owns selection, confirm, rising hold ticks, hold success,
  right/missed answers, chapter/book/character/crown celebrations, placing, streak and
  confirmed-delete events. Calls and the SwiftUI modifier share the event-to-feel map and
  `settings.haptics` gate (default on). A missed answer is a soft tap, never an error buzz.
  Haptics confirm what the user did or earned; later stages call `Haptics` and never add
  their own one-off feedback. No scrolling hooks were added.
- **Custom patterns.** Four distinct patterns last less than a second and build to one
  strongest tap. One lazy, haptics-only Core Haptics engine is shared; reset recovery hops
  to the main actor, and the next play restarts a stopped engine with a fresh player.
  Calls accept a start delay for animation timing. Unsupported hardware returns silently.
  Turning the Feel switch off cancels pending calls and stops custom playback. No audio
  session or sound behaviour changed.
- **Feel.** Appearance adds FEEL / Haptics with the source mockup's exact subtitle, theme
  card and text tokens, and the existing green/sand ReaderSwitchStyle. The stored setting
  defaults to true. The accessibility label is Haptics; the existing style exposes a
  standard Toggle for its on/off value. VoiceOver speech has not been exercised.
- **Existing feedback moved.** Hold-to-finish ticks at the start and 25/50/75 percent,
  then succeeds; release, disappearance and backgrounding cancel pending ticks. The
  finish-question card only responds when an answer becomes revealed, not when it resets.
  Reader notes and the current custom verse menu, the Library theme button, journal menu
  opening and Collect All landing now use the helper. CollectAllButton itself had no
  feedback; HomeView still owns the single landing trigger. The current verse menu isn't
  Apple's standard menu yet: Stage 39 must drop its explicit confirm when adopting that.
- **Removed feedback.** PlaceCard's unavailable message no longer taps. The blanket
  success on notices was removed: notices include Library/forest/reward unlocks and also
  advance automatically. Newly discovered crown notices use the crown pattern once at
  enqueue, behind the existing persisted seen markers; other notices stay silent. The
  remaining map moments and celebration animation timing pass belong to Checkpoint B.
- **Build and tests.** Xcode Build Project succeeded with no reported errors, log
  `BuildProject-Log-20261216-101340.txt`. Full suite: 615 tests, 614 passed, one failed,
  none skipped or unrun. All three HapticsTests passed (fake-player preference gating,
  every event's feel and delay, and the four celebration patterns). The only failure was
  the expected `QuestionCitationTests.entireCorpus`: 8,994 parsed / 518 fallbacks rather
  than 9,416 / 96. Result:
  `/var/folders/kv/tx3wjttn72q122xhrpvw0bh00000gn/T/ActionArtifacts/08BCA054-7407-4078-BF1D-8360360C02FD/RunAllTests/Test-Promised Land-2026.12.16_10-13-50--0800.xcresult`.
  The API search finds sensoryFeedback, UIKit generators and CHHapticEngine only in
  Haptics.swift. `git diff --check` passed.
- **Visual checks and limits.** Xcode RenderPreview timed out. A temporary RunCodeSnippet
  hosting controller captured Appearance in Cream, Clay and Night at 390 pt; the Feel
  row matches the source structure and colours. Match iPhone uses those same resolved
  tokens; no new theme resolver was introduced. Maximum accessibility-size captures show
  the wrapping subtitle and visible switch, but the hosted capture clips the bottom of
  the row even after programmatic scrolling, so full largest-size scrolling remains a
  device/Simulator check. Captures: `/tmp/stage38-a/host-*-default.png` and
  `/tmp/stage38-a/large-settled-*.png`. Initial ImageRenderer-only and oversized hosted
  captures were blank and are not validation evidence. No in-app flow, physical haptic,
  VoiceOver or Release run was performed.
- **System Haptics finding.** Apple documentation was checked for sensory feedback,
  engine capability, resets and stoppages. It did not establish whether these custom
  Core Haptics patterns stop with the iPhone's System Haptics switch. This has NOT been
  confirmed on a real iPhone; no workaround or private preference read was added. Rome
  should compare a crown unlock with System Haptics on/off, plus hold and missed-answer
  feedback with the app switch on/off. Also check Feel with the largest text size and
  VoiceOver. No schema, reading history, review content or release-removal item changed.

## Stage 38 — Checkpoint B (16 Dec 2026, uncommitted)

- **Owner clarifications.** Rome approved A and committed it before B. The earned crown
  moment is HomeView's notice, not the CrownViews browser/casting screen. Only new crown
  notices celebrate; other notices stay silent. SwipeStatementCard is preview-only and
  stays untouched. The live true/false and fill-in questions use FinishQuestionCard.
- **Moments map (UI action/appearance locations, after this checkpoint).**

  | Moment | Location | Event and conditions |
  |---|---|---|
  | Reader highlight, phone / iPad | `ContinuousReaderView.swift:583`, `:928` | confirm after a successful toggle returns the chosen colour; removal and failure are silent |
  | Reader verse note | `Bible/VerseNoteSheet.swift:127` | confirm after successful save |
  | Journal reflection answers | `JournalViews.swift:121` | confirm for each newly saved answer; retries skip saved answers |
  | Journal editor save / Done | `JournalViews.swift:762`, `:769` | confirm after successful changed-entry save or new entry; unchanged Done and cancel are silent |
  | Continue a journal page | `JournalViews.swift:854` | confirm after successful save |
  | Hold to finish (A) | `HoldToFinishButton.swift:163`, `:168`, `:203` | rising ticks and holdComplete |
  | Live multiple choice, true/false, fill-in (A) | `FinishQuestionCard.swift:60` | answerRight / answerMissed only when revealed changes to true |
  | Standalone book quiz | `QuizView.swift:69` | answerRight / answerMissed in the guarded answer action |
  | Written chapter reflection | `WrittenReflectionCard.swift:86` | one answerRight after actual save; no extra confirm layered over that success; failed save remains silent and keeps the existing count rule |
  | Chapter / book completion | `ReadingViews.swift:567`, `:578`, `:585`, `:678` | consume a reader-session pending chapter or book event when the corresponding result card appears |
  | Character welcome | `IslandCharacters.swift:188`, `HomeView.swift:619` | reveal callback consumes only the newly welcomed character's pending event |
  | Earned crown notice | `HomeView.swift:431` | celebrate crown on visible, foreground notice appearance, one receipt per crown ID |
  | Place founded / grown, combined and Library growth | `HomeView.swift:257` | one place at the existing reveal callback's landing, not per changing item |
  | Place / extra dropped in edit mode | `HomeView.swift:760`, `:777` | one place for a moved, accepted drop; rejected drops and taps stay silent |
  | Add an extra from the tray | `HomeView.swift:795` | place when the extra appears on open land |
  | Collect All lands (A) | `HomeView.swift:419`, `collectLanded()` | the existing basket bounce triggers one place for the whole flight |
  | Streak kept | `ReadingViews.swift:673` | streakKept on the first transition to a checked reading day, not later reads that day |
  | Journal page delete | `JournalViews.swift:508` | deleteConfirmed after the confirmed deletion saves |
  | Shelf delete / move-and-delete | `JournalViews.swift:396`, `:269` | deleteConfirmed only if the existing operation returns success; no move-only feedback added |
  | Confirmed progress reset / DEBUG data erase | `SettingsView.swift:111`, `SettingsExtras.swift:112` | deleteConfirmed only from the final confirmation action; neither operation was exercised |

- **Timing and repeat protection.** Chapter/book result cards are static: their patterns
  start when the card appears, with no invented animation delay. A consumed reader-session
  event prevents repeated onAppear calls, adaptive sheet recreation or reopening from
  replaying it. Character feedback's strongest tap lands at the existing 0.6 s or 1.6 s
  welcome reveal end. Crown feedback moved from queue insertion to visible appearance,
  including each later queued crown. Its pattern now ends at 0.26 s so its strongest tap
  can align with the existing 0.4 s first / 0.3 s subsequent notice transitions. Other
  notice IDs never play feedback. Existing persisted welcome/unlock markers remain the
  source of truth; no new persisted keys were added.
- **Island landing and Reduce Motion.** HomeView schedules one tap per reveal beat at
  0.15 + 0.9 s (or 0.15 + 0.7 s for growth), matching drawBeat's final landing/spread.
  Combined changes play once, and skipping, ending or leaving cancels the pending tap.
  Reduce Motion plays at the reveal callback without that delay and removes celebration
  start delays. No Canvas, camera, drawing, LOD, sound or animation parameters changed.
  No renderer performance measurements were run because this only uses the existing
  event callbacks, not the renderer or frame loop.
- **Checks on/off and scrolling.** Code review walked each row above: every route goes
  through the shared preference gate (default on), and delayed imperative feedback checks
  it again at playback. Imperative playback also requires an active app; turning the Feel
  switch off still cancels pending custom playback. No feedback is attached to a scroll
  offset, row appearance, Canvas draw, pan/zoom update, reading timer or gesture update.
  Only edit drag completion, not drag movement, plays. Physical playback, scrolling on
  hardware, app background/foreground behavior and Release behavior were not exercised.
- **Verification.** Xcode Build Project passed with no reported errors, log
  `BuildProject-Log-20261216-103835.txt`. The first test build caught a new-test-only Swift
  Testing macro issue (mutating receipt calls inside #expect); storing results before
  asserting fixed it. Final full suite: 618 tests, 617 passed, one failed, none skipped or
  unrun. All six HapticsTests passed, including three new checks for independent crown
  receipts, notice/welcome peak timing with Reduce Motion, and first checked read per day
  across a daylight-saving boundary. The sole failure is the expected
  `QuestionCitationTests.entireCorpus` (8,994 parsed / 518 fallbacks versus 9,416 / 96).
  Result:
  `/var/folders/kv/tx3wjttn72q122xhrpvw0bh00000gn/T/ActionArtifacts/08BCA054-7407-4078-BF1D-8360360C02FD/RunAllTests/Test-Promised Land-2026.12.16_10-39-01--0800.xcresult`.
  `git diff --check` passed. The feedback API search still finds direct UIKit generators,
  sensoryFeedback and CHHapticEngine only in Haptics.swift.
- **Files changed.** Haptics.swift, HomeView.swift, ReadingViews.swift, IslandCharacters.swift,
  ContinuousReaderView.swift, Bible/VerseNoteSheet.swift, WrittenReflectionCard.swift,
  JournalViews.swift, QuizView.swift, SettingsView.swift, SettingsExtras.swift,
  Promised Land Tests/HapticsTests.swift, and this NOTES.md entry. No edits to
  SwipeStatementCard, CrownViews, schema, persistence helpers, design files or reading
  rules. No REVIEW.md or Remove before release changes. No commits.
- **iPhone handoff.** With Feel on, apply a highlight and save a note; check cancel,
  unchanged Done and failed-save paths stay silent. Try right/missed answers and a saved
  reflection; finish a chapter, book and character journey. Check every queued earned
  crown gets its own pattern and revisiting doesn't replay it. Check accepted/rejected
  edit drops, reveal skip, Collect All, first/second read that day and confirmed page
  deletion. Repeat with Feel off and Reduce Motion on. Scroll the reader, Library and
  island without other actions: silence. The Core Haptics / System Haptics finding is
  unchanged from A: NOT confirmed on a real iPhone, no workaround added. Rome will test
  with the iPhone's System Haptics off after B. Use disposable test data for deletes;
  no reset/erase or other destructive flow was run by the agent.
- **Rule for later stages.** Haptics confirm what the user did or earned. Later stages
  call Haptics and never add their own one-off feedback. Verse selection, pin, swipe and
  move remain deferred to Stages 39–41. Nothing remains for a product decision in B;
  tactile timing and System Haptics behavior need Rome's phone check.


- **Hold-to-finish ticks strengthened (Rome, 16 Dec):** 8 ticks (every 1/8 of the ring) instead of 4, medium weight, intensity 0.55 → 1.0. The light version was barely noticeable on device.

## Stage 39 — Checkpoint A (16 Dec 2026, uncommitted)

Tap to select verses, the action bar, and what it does. Branch `stage-39-tap-select`.

- **Selection** (`Bible/VerseSelection.swift`): sorted verse numbers for the open chapter, with `toggle`, `clear`,
  `runs` and the reference ("Genesis 1:3", "1:3–5", "1:3, 5", "1:3–5, 8"; "Psalm" for the Psalms). It clears on
  Done, on a new chapter, book or translation, when the reader closes, and on Escape (Escape clears first, then
  goes back). Scrolling and hiding the bars keep it. It is `@State` in the reader, so no data is touched.
- **Tap rule.** A tap on text selects or deselects the verse under the finger (`ReaderVerseLocation.tappedVerse`,
  built on `measure`/`hit`, so mid-row verses, poetry lines and continuing lines work). A note mark still opens the
  notes. A tap anywhere else (margin, between paragraphs, headings, below the text) toggles the bars and never
  selects. The scroll view's tap is now an ordinary `.onTapGesture` (it was a simultaneous one that always showed
  the bars), so a row's own tap wins. A tap after a hold is ignored (`press.isHoldTouch`). `onDeepDive` is no longer
  called from a tap; the parameter stays until Checkpoint B uses it for the menu row.
- **Selected look.** Accent tint (Cream 14%, Clay 20%, Night 18% of the accent) drawn with the existing marker-stroke
  code, plus an accent underline on the words. A selected verse draws no highlight colour (it replaces it, as in the
  mockup), including the drop capital tile and the poetry number gutter. `Haptics.play(.selection)` on every toggle.
- **Action bar** (`Bible/VerseActionBar.swift`): replaces the progress pill, in the same place. It is drawn outside
  `controls`, so it stays when focus mode hides the top bar (decision: otherwise a live selection would be
  unreachable; flag for Rome). Reference and count, Done, the colour swatches (scrolls sideways) + ⋯, then Copy,
  Share, Note. Text uses fixed UI sizes; the reference shrinks and truncates first, buttons never. On iPad it is
  560 pt wide, centred.
- **Colour** (`HighlightStore.apply`): if every selected verse already shows the colour it is removed from all,
  otherwise all get it. Then `.confirm` and the selection clears.
- **Copy**: verses in order, neighbours joined by a space, gaps " … ", then " — <reference> <translation>"; toast
  "Copied <reference>" above the pill's place for 2 s; selection clears.
- **Share**: today's sheet with the combined text and reference; the selection clears when the sheet closes. Long
  text is handled by shrinking the card's font (22 → 17 pt over 260 characters → 14 pt over 520), and the card
  grows taller; no truncation.
- **Note**: `VerseNoteSheet` quotes all selected verses (Copy format) and saves one journal page for the book and
  chapter. `verseStart` is the first selected verse and `verseEnd` the last (the existing fields; the note mark
  sits after the last one). The selection clears after Save, not Cancel (`onSaved`). No schema change.
- **VoiceOver**: each verse gets "Select verse N" / "Deselect verse N" actions next to today's note and "Verse
  actions" actions; a row with selected verses reports "Selected".
- The press and hold menu is unchanged in this checkpoint (still the custom overlay on one verse).
- **DEBUG only:** launch argument `-selectVerses 3,5` starts the reader with those verses selected (for
  screenshots). Inside `#if DEBUG`; nothing for "Remove before release".
- **Tests:** `VerseSelectionTests` (11): references, copy (one, range, gaps), notes (one verse, several, cancel/empty),
  colour on a mixed selection and its removal. Test lesson: keep the `ModelContainer` alive for the whole test
  (`withExtendedLifetime`); a context outliving its container crashes the test runner and takes other suites down.
- Full suite: 636 of 637 pass; the one failure is the known `QuestionCitationTests.entireCorpus`.

## Stage 39 — Checkpoint B (16 Dec 2026, uncommitted)

- **Checkpoint A follow-ups.** The action bar stays visible in focus mode (Rome approved). A UI test now checks
  tap-to-select with real touches (below). Found while removing the iPad popover: the bar's ⋯ opened nothing on iPad,
  because the colours sheet only presented on iPhone widths (on iPad it had lived inside the old popover). The
  colours sheet now presents at every width.
- **Press and hold is Apple's context menu.** Each row's text view (`DropCapTextView`) has a `UIContextMenuInteraction`
  in place of the `UILongPressGestureRecognizer`. It works with scrolling, touch and a trackpad secondary click the way
  system menus do. The lifted preview is the verse's own lines on a card in the theme's colour
  (`UIPreviewParameters(textLineRects:)`, `ReaderVerseLocation.lineRects`). The menu follows the app's window scheme
  from Stage 37, so it is light on Cream and dark on Clay and Night with no extra code.
- **Items** (`Bible/VerseHoldMenu.swift`): Copy, Share…, Note, then Deep Dive in its own group. A hold on a **selected**
  verse acts on the whole selection (and clears it afterwards, like the bar); a hold on an unselected verse acts on that
  verse alone and leaves the selection as it was. Copy from the menu now also shows the "Copied …" toast.
- **Not in the menu: highlight colours.** The written prompt says leave them out (the action bar does colours), but the
  `HoldMenu` mockup does show a row of five colour circles above Copy. Left out as written; flagged for Rome. (UIKit can
  draw such a row with a palette menu if Rome wants it.)
- **No explicit haptic** when the menu opens (the system menu has its own). That removes the Stage 38 `confirm` there.
- **Deep Dive row.** `VerseDeepDiveRule.entry(...)` is the one function that decides. A visible entry (DEBUG only today)
  enables the row and opens the same Deep Dive sheet the tap used to open; otherwise the row is greyed with "Coming
  soon" (every verse in Release). Only for a single verse; a held selection of several verses has the row greyed.
  Tapping a verse no longer opens Deep Dive anywhere (`onDeepDive` stays only as the menu's callback).
- **The tip** (`Bible/TapSelectTip.swift`, TipKit, configured once in `MyApp.init`): "Tap a verse to select it" with the
  mockup's text, a sun in a round tile and a close button, dressed in the reader theme (`ReaderTipStyle`). It shows
  once (`MaxDisplayCount(1)`), and never again after it is closed or after the first selection. It sits over the first
  lines, as in the mockup, with no arrow. It covers text until closed. DEBUG launch argument **`-resetTips`** resets
  TipKit's store so the tip shows again.
- **VoiceOver.** "Select verse N" / "Deselect verse N" and the note actions are unchanged. "Verse actions" can't open a
  system menu from code, so it opens a confirmation dialog with the same items (Copy, Share…, Note, Deep Dive). A selected
  verse is announced as selected; the bar's buttons are labelled.
- **Removed (nothing else used them):** `VerseActionOverlay` and the menu colours/tip colours in
  `Bible/VerseActionMenu.swift` (the file keeps `VerseActionTarget`); `VersePopover` and `VersePopoverPage` in
  `ReaderPopovers.swift`; `VersePopoverPresenter.swift` (deleted); the old hold tip and its `highlights.tipSeen`
  setting; `UILongPressGestureRecognizer`, its drag tracking and `onHold`/`onHoldDragged` in the press tracker;
  `readerOrigin`, `versePage`, `pendingVerseShare/Note`, `menuShowsTip`, `openVerseMenu`, `completeVerseTask`.
  Kept: `HighlightColoursSheet` and a slimmer `ReaderPressTracker` (it still stops the lift of a finger after a hold from
  counting as a tap). `VerseActionTarget.rect` is now always nil (left in place to avoid touching tests).
- **UI tests: new target `Promised Land UITests`** (XCTest, because UI automation needs it). Same team and bundle id
  pattern as the unit tests (`$(PL_BUNDLE_ID).uitests`, `$(PL_TEAM)`), iOS 26.0, iPhone and iPad, added to the shared
  scheme. Run on a Simulator, not a phone: `xcodebuild test -scheme "Promised Land" -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:"Promised Land UITests"`.
  - `testTappingVersesSelectsThemAndTheBarShowsTheReference`: real taps on Genesis 1:1, 3, 12 and 31 (scrolling between),
    the bar's reference reads "Genesis 1:1" → "1, 3" → "1, 3, 12" → "1, 3, 12, 31", and tapping 12 again gives "1, 3, 31".
    Checked that it fails when a verse's tap is broken.
  - `testHoldMenuActsOnTheVerseOrOnTheSelection`: a hold opens the menu (Copy, Share…, Note, a greyed Deep Dive); on an
    unselected verse it copies that verse and selects nothing; on a selected verse it copies the whole selection.
  - To know where to tap, the app has a **DEBUG-only** launch argument `-exposeVerseTargets` that puts an invisible,
    touch-transparent marker over the first words of each verse (`verse-N`). The test taps those points on screen with
    a real touch. The bar's reference has the identifier `action-bar-reference`. Inside `#if DEBUG`; nothing to remove.
- Full unit suite: 521 of 522 pass; the one failure is the known `QuestionCitationTests` corpus count. Both UI tests pass.
- Not yet checked by eye: the lifted preview and the system menu in all three themes (the Simulator screenshots taken
  show the bar and the tip), the SE width at the largest text size, Reduce Motion, a trackpad click, and the reader opened
  from a journey. See the device steps in the report.

### Checkpoint B — whole-verse hold follow-up (16 Dec 2026, uncommitted)

- Rome reported NLT Psalm 6:1 copied only its first poetry line. Live NLT Psalm 6 has the verse marker in
  `q1`, then an unnumbered `q2` paragraph (`vid = PSA 6:1`) for the second line. The current online parser
  already joins both lines; the mock-transport regression confirms a fresh response is complete.
- A seeded cache with first-line-only flat verse text but complete saved layout reproduced the omission:
  the cache previously accepted it because all verse numbers were present. Cache reads now rebuild flat
  verse text from the saved layout when it covers exactly the same verse numbers. Download dates and
  expiry rules stay unchanged; this touches cached Bible text only, never reading history or SwiftData.
  Rome's actual phone cache has not been inspected, so the original phone cause is not confirmed.
- Hold targets now use `VerseSelection.holdTarget`, sharing the action bar's chapter-text builder. Row
  text is used only to identify the pressed verse. Tests cover both poetry lines, a continued paragraph,
  and the middle verse of a prose row; all must match the bar's full Copy text.
- The lifted preview renders complete verse text on a separate themed card, keeping source line breaks
  when they match the target words. It caps the text area at 220 pt with a bottom fade. Copy, Share and
  Note retain the full target. Apple's menu now has a native colour palette above Copy, with the same
  swatches, remove-on-repeat rule and Manage colours action as the bar.
- Live comparison: NLT/NIV/CSB Psalm 6 have 11 unnumbered poetry continuation rows each; Proverbs 3 has
  36/37/36. Bundled ASV and BSB have 11 in Psalm 6 and 37 in Proverbs 3. Bundled KJV uses prose blocks
  for both. NIV's live catalogue abbreviation is `NIV11`. No translation catalogue changes in this fix.
- UI automation now holds the second ASV Psalm 6:1 row and checks the actual pasteboard string against
  the full verse, then compares action-bar Copy. The DEBUG `-exposeVerseTargets` markers distinguish
  continuation rows and expose the copied pasteboard string for assertions. No Release UI is added.
- NOTICED BUT NOT FIXED: `TranslationCatalog.apiIDs` still hard-codes API.Bible identifiers, contrary to
  the current agent briefing. Existing Stage 31 tests explicitly require those fixed identifiers; changing
  translation discovery is outside this fix.
- Verification: Xcode Build Project (including test targets) passed. Final full run: 646/647 passed,
  with no skips or missing results: all 3 UI tests passed; unit tests 643/644 passed. The sole failure
  remains `QuestionCitationTests.entireCorpus` (8,994 parsed / 518 fallbacks, expected 9,416 / 96).
  The fresh NLT transport case passed before the fix; its seeded stale-cache assertion failed before
  the repair and passed after it. No real iPhone or Release run has been performed for this follow-up.
- Simulator visual check (iPhone, Night): holding the second Psalm 6:1 poetry row shows both lines
  in the lifted preview, with the colour palette above Copy. Copy contains the whole verse. Wheat
  highlights both rows; reopening shows Remove Wheat, and pressing it removes the highlight.
  Manage opens the Highlight colours sheet. Cream/Clay and the long-verse fade have not been visually exercised.


## Stage 40 — Checkpoint A (16 Dec 2026, uncommitted)

Branch `stage-40-journal-editing`. Saved data and store API only; Checkpoint B's editor is pending.

- **SchemaV7** freezes JournalShelf, JournalNotebook and JournalEntry together, retaining all V5 fields
  and nullifying relationships. V6 → V7 is lightweight. New fields are `title`, `edited`, `verseRuns`,
  `quote` (optional, nil) and `pinned` (false). Pin is included now for the editor and Stage 41 so no
  additional migration is needed then. Historical schema definitions are unchanged.
- **Existing entries stay untouched.** Old verse notes keep their quote inside `text`; never parse or
  rewrite them during migration. New notes put the exact Copy-format quote in `quote` and only the
  reader's words in `text`. Selection targets carry ASCII runs such as `3-5,8`; first/last verse fields
  still drive the reader's note marks.
- **JournalStore** accepts title, quote and runs when saving, permits title-only new pages, and rejects
  a page with neither title nor text. Titles trim to nil when blank. `update` compares trimmed title/text,
  sets both edit timestamps and confirms only a real successful edit, and restores prior values on
  failure. Pin saves separately without changing edit timestamps and restores its value on failure.
- **Tests** add frozen V6 → V7 migration/reopening with shelves, notebook colour, all page fields,
  a continuation, photo bytes/link, a highlight and reading history; existing full-chain migration tests
  remain intact. Store tests cover unchanged content, title-only edits, whitespace titles, failed-save
  restoration, title-only creation and pinning. Verse tests now assert separate quote/text and exact gaps.
- **Checkpoint boundary:** the existing page/editor UI does not yet render the new separate quote;
  Checkpoint B adds that and automatic saving on dismissal. No save-on-dismiss behaviour has changed yet.
- No REVIEW.md or Remove before release items. No signing, key handling, reading rules or island changes.
- **Test fixture correction:** the existing V5 migration test used current journal typealiases inside
  its frozen V5 store. Moving the aliases to V7 exposed that mismatch as a runner crash, also marking
  unrelated concurrent tests failed. The fixture now explicitly inserts SchemaV5 journal models;
  no assertions or tests were removed. Timestamp assertions read `updated` through a fresh context:
  the live-instance epoch quirk in note 114 also occurs with an on-disk store; the persisted value is correct.
- **Verification mistake:** the first test attempt used Xcode's preselected `Rome Iphone` destination.
  It was cancelled and all subsequent verification uses iPhone 17 (iOS 27.2) Simulator. The cancelled
  result records the first UI test launching the app; that existing test passes `-resetProgress`.
  Phone progress may therefore have been cleared. Its actual store has not been inspected or restored.
- **Final checks:** Xcode Build Project including tests passed on iPhone 17 (iOS 27.2) Simulator.
  Full run: **650 total** (previous Stage 39 total 647, plus 3 new tests), **648 passed / 2 failed**,
  no skips or missing results. Unit tests: 646/647 passed; only the known QuestionCitationTests.entireCorpus
  mismatch (8,994 parsed / 518 fallbacks, expected 9,416 / 96). All new store and migration tests and the
  full historical chain passed; no runner crashes after freezing the V5 fixture correctly.
  UI tests: 2/3 passed in the final full run; the hold-menu selection Copy assertion failed once and
  passed immediately on its isolated rerun (it also passed in both preceding full runs). This remains
  a flaky UI check, not an unqualified green full run. Full summary: ActionArtifacts session
  `1D906DC1-C263-49D8-82EC-74F5EA8C08C6/RunAllTests/DBF9A674-6CE9-4933-BA4C-7E411129EEA1.txt`.
  `git diff --check` passed. No Release verification or Checkpoint B screenshots were performed.
- **NOTICED BUT NOT FIXED:** existing hold-menu UI selection Copy test is intermittent (above).
  The existing API.Bible identifier issue recorded in Stage 39 is untouched.
- Stopped after Checkpoint A; no commit. The editor, quote display, automatic save on dismissal and
  visual/device acceptance checks remain for Checkpoint B.

## Stage 40 — UI test data safety (16 Dec 2026, uncommitted)

- Tests and reset arguments never run against a real device's data. Every UI test skips via XCTSkip outside the Simulator and uses `-uiTestStore`, never `-resetProgress`.
- DEBUG `-uiTestStore` selects an in-memory SwiftData container before any backfill or seed runs, plus a fresh UserDefaults suite shared by direct preferences access, reader resume and SwiftUI AppStorage. Failure never falls back to the real store. Release ignores the argument.
- DEBUG `-resetProgress` is compiled to perform resets only on Simulator; devices log a warning and leave progress untouched. No phone recovery requested (Rome confirmed it held test data only).
- Existing Checkpoint A changes preserved on `stage-40-journal-editing`; verification pending.
- First safety verification: Xcode build including tests passed on iPhone 17 (iOS 27.2) Simulator; full suite 650 total, 646 passed / 4 failed, no skips or missing results. Unit failure is the known QuestionCitationTests.entireCorpus mismatch. All three UI checks were blocked by the fresh-store “How reading works” tutorial, which exposes only Start reading to accessibility. Simulator inspection confirmed tapping Start reading exposes the verse targets; tests now handle it before Close tip. UI tests also skip non-DEBUG configurations, where isolated storage is unavailable. A completed avatar fixture is created only in the throwaway store when skipping onboarding. Rerun pending.
- Final safety verification: Xcode build including tests passed; full suite on iPhone 17 (iOS 27.2) Simulator **650 total, 649 passed / 1 failed**, no skips or missing results. All 3 UI tests passed with isolated storage. Only the known QuestionCitationTests.entireCorpus count mismatch remains. Full summary: ActionArtifacts session `AB6BE8F6-38BA-4005-BD3C-35DF5C0BB1B9/RunAllTests/4AACB1A2-A467-4E1E-82C9-8135DEAA19FB.txt`. No physical-device tests were run. Safety fix reported before continuing with Checkpoint B.

## Stage 40 — Checkpoint B (16 Dec 2026, uncommitted)

Branch `stage-40-journal-editing`. Safety fix above completed and reported first.

- Replaced the old popup editor with the mockup's title, creation date, optional Edited line, separate verse quote, native TextEditor and journal/pin/share bar. Journal pages also show titles and the separate quote. Old notes keep their entire quote inside editable `text`; they are never parsed or rewritten.
- Done, leaving the app and sheet dismissal save automatically through JournalStore. A shared draft retains the inserted page so successive saves cannot duplicate it. Empty new pages are not saved; title-only pages are allowed. Chapter, journal and pin changes alone do not mark the words edited. Open saves before presenting the existing chapter/verse reader.
- Continue on a new page and confirmed deletion remain on the journal page. The editor also has confirmed deletion; shared text contains title, the exact stored quote and the reader's words. Reflection prompts stay above the editor.
- Five new Swift Testing cases cover repeated saves/identity, blank/title-only drafts, metadata changes and legacy text, deletion/dismissal, and quote/share presentation. One new Simulator-only UI test creates a note from Genesis 1:3 and 1:5, edits/reopens it and checks Edited, background save and swipe-dismiss save. Total expected expanded results: 656 (650 before B).
- Temporary isolated screenshot cases use the bundled ASV text and are listed under Remove before release. No new REVIEW.md items. No signing, key handling, reading rules or island rendering changes; preferences access in existing files now goes through the safety routing above.
- Xcode Debug build including tests passed on iPhone 17 (iOS 27.2) Simulator. All five new draft tests passed. The new reader-to-journal UI test passed after handling the reader's hidden-bars edge swipe and distinguishing the editor quote reference from the page behind its sheet. The final full run also explicitly waits for swipe dismissal before reopening; full results below.
- All 15 screenshots (new/old/gap/long/reflection × Cream/Clay/Night) are in `/tmp/stage40-B/`; `comparison.html` places each beside its theme mockup. No overlap or clipped controls at 402 pt. Long quotes scroll while bottom controls stay fixed. `se-largest-text.png` is an Xcode preview at 320 × 568 with accessibility5; title/date/quote content is scrollable and the footer switches to two rows.
- Simulator spot checks: Pin becomes Unpin/Pinned without Edited, Share opens the system sheet, Open reaches Genesis 1 verse 3 and Back returns to the editor, and the journal control opens the existing destination picker. Open saves first and overrides inherited Library exit actions for its independent reader.
- Limits: no actual VoiceOver traversal, Match iPhone or Reduce Motion setting toggles, or physical-device run. New views use theme tokens and native controls and introduce no custom motion. Command-line Release verification exited 70 before compilation because the sandboxed process could not connect to CoreSimulator or discover the requested Simulator; no build settings were changed to work around it.
- The reset-argument rule also covers the other existing resets: DEBUG `-resetProduce` and `-resetTips` now ignore requests on real devices and log warnings. Simulator behaviour is retained; isolated test TipKit storage starts fresh without resetting the normal tip datastore.
- Isolated UI launches also select LocalBibleService, so automation uses bundled text only and never calls an API or opens the normal API chapter cache. Normal launches keep the existing service routing and key handling.
- **Final Checkpoint B verification:** Xcode Debug build including tests passed on iPhone 17 (iOS 27.2) Simulator. Full suite **656 total, 655 passed / 1 failed**, with no skips or missing results. Unit tests 651/652 passed; all 4 UI tests passed, including the new create/edit/reopen, background-save and confirmed swipe-dismiss-save flow. The sole failure is the known QuestionCitationTests.entireCorpus mismatch (8,994 parsed / 518 fallbacks versus 9,416 / 96). Test count increased by six; no tests were removed or disabled. Full summary: ActionArtifacts session `AB6BE8F6-38BA-4005-BD3C-35DF5C0BB1B9/RunAllTests/8A167A50-982F-4FED-A6C1-AB9A0101778A.txt`.
- `git diff --check` and `git diff --cached --check` passed. Checkpoint A edits remain intact. No commit, push, merge, signing or deployment-target changes. No reading history or stored models/properties were removed or renamed by B or the safety fix.
- **NOTICED BUT NOT FIXED:** known question-corpus count mismatch and the API.Bible identifier issue recorded in Stage 39. The older hold-menu Copy test passed in this final full run; its prior intermittent failure remains recorded above.
- **Owner follow-up:** on a device, edit a page then dismiss/reopen it, Open its quoted verse and return, and check Match iPhone, VoiceOver and Reduce Motion. Do not run automation or reset launch arguments on the device. No recovery is needed, as Rome confirmed the phone held only test data.
- Suggested commit message (not committed): `Journal: edit pages, add titles, and quote every selected verse`.

### Stage 40 — reader note-mark follow-up (16 Dec 2026, uncommitted)

- Rome found the old reader notes sheet showing the tapped end verse and text only for a multi-verse NLT Psalm 23 note. The sheet now formats each note's exact `verseRuns`, falling back to `verseStart`–`verseEnd`. Psalm notes use the singular Psalm name; gaps remain gaps. Multiple references are retained in the header without duplicate citations.
- Each note displays its optional title, the shared journal quote card when `quote` is present, and its text. Tapping the note opens the same JournalEditor, so Done, backgrounding and swipe dismissal use the already-tested automatic-saving draft. The reader's theme is passed through to the sheet and editor. Old notes keep their whole text, with no attempt to split an old inline quote.
- The reader's existing end-of-note grouping is now shared/testable and takes the final exact run (legacy end/start as fallback). Each entry contributes one mark only, after its last verse; existing row/attachment logic keeps it on that verse's final poetry line. No stored records or schema definitions are changed.
- Added two unit tests: exact/range/gapped Psalm header text and final-verse/final-poetry-line grouping. Added one Simulator-only UI test that creates a Genesis 1:3, 5 note, checks there is one mark, taps the real attachment via a non-interactive DEBUG geometry marker, checks the full header and quote, edits it, then reopens the saved title/text and Edited label. The marker extends the existing `-exposeVerseTargets` mechanism, stays inside DEBUG, and handles no touches itself.
- Targeted tests passed: both new unit cases and the new mark-to-editor UI flow. Xcode Debug build including tests passed on iPhone 17 (iOS 27.2) Simulator. The destination was explicitly switched away from Rome Iphone before any build or test. Final results are below.
- No new REVIEW.md or Remove before release items; no commit. The temporary Stage 40 screenshot fixtures remain listed above.
- **Final follow-up verification (16 Dec 2026):** destination was already iPhone 17 (iOS 27.2) Simulator, not Rome Iphone; no reset arguments were used on a device. Full suite **659 total, 658 passed / 1 failed**, no skips or missing results (656 + 2 unit + 1 UI, as expected). The sole failure is the known QuestionCitationTests.entireCorpus mismatch (8,994 parsed / 518 fallbacks versus 9,416 / 96). All 4 existing UI tests and the new mark-to-editor flow passed.
- **Theme check:** new temporary DEBUG fixture `-journalEditorCase notes` (isolated store only) seeds Psalm 23:1–2 with a titled note with its quote and an old note with no quote, and shows the real `VerseNotesSheet`. In Cream, Clay and Night the header reads "NOTES · PSALM 23:1–2", the title, date, quote card and words are legible, and tapping each note opens the editor in the same theme (titled: quote card with Open; old: empty Title placeholder, whole text kept, no quote card). No clipping or contrast problems seen. Screenshots: `/tmp/stage40-notes/{cream,clay,night}-sheet.png`, `*-editor-titled.png`, `*-editor-old.png`. The fixture hook is in `MyApp.swift` and `Debug/JournalEditorFixtures.swift`; remove with the other Stage 40 fixtures.
- Not done: VoiceOver, Reduce Motion and Match iPhone were not exercised; no physical device. No commit.
- **Design update (16 Dec 2026, uncommitted):** (1) The reader notes sheet now has an "Edit" chip (pencil, theme chip fill and chip accent) beside each note's date, a separate button with VoiceOver label "Edit note"; the title/date row and the card body also open the editor. Older notes without a title show "date · reference" (e.g. "Dec 16, 2026 · Psalm 23:1–2"). Footer: "Tap a note to edit it. Changes save on their own." (2) The editor's ••• menu now lists "Continue on a new page" above "Delete page"; it saves the page first, then opens the existing continuation editor (`ContinuedJournalEditor`, now internal) and closes the editor once the new page is saved. It is disabled while the page has no title or words. `.menuOrder(.fixed)` keeps the order as designed, because the menu opens upward and the system otherwise reverses it. Checked in Cream and Night on the iPhone 17 Simulator (`/tmp/stage40-notes/*-sheet-v2.png`, `*-editor-menu.png`); Clay not re-checked. Full suite on iPhone 17 (iOS 27.2): 659 total, 658 passed / 1 failed (the known QuestionCitationTests.entireCorpus). No new automated tests for these two changes.
- **Verification mistake:** before this update's first build, Xcode's active destination had gone back to "Rome Iphone", so that one build compiled for the device (build only: nothing was installed or run on it). It was switched back to iPhone 17 and rebuilt; every run and test after that used the Simulator.


## Stage 41 — Checkpoint A (17 Dec 2026, uncommitted)

Branch `stage-41-journal-organise`. Checkpoint B (search, Spotlight, lock and privacy) has not started.

- Journal opens as a list, with Pinned, Today, Previous 7 days, Previous 30 days and then months. Date buckets use calendar days (including daylight-saving changes) and the chosen edited/created date. A title falls back to the first nonempty text line; the preview omits that line for untitled entries. Rows show the notebook colour/name, exact stored verse runs with legacy range fallback, and pin state, and open the existing automatically saving JournalEditor.
- All, Recently edited (latest 20, always newest first), Pinned and Books filters use SwiftData fetch predicates. Query results and date groups are prepared on load, a control/data change, returning from another journal screen or returning to the foreground, rather than filtering everything on each redraw. Created dates are fetch-sorted; computed edited-date/title fallbacks are sorted once after the constrained fetch without adding persisted fields.
- Choices are `journal.viewAs` (`list` default / `shelves`), `journal.sortBy` (`edited` default / `created` / `title`) and `journal.groupByDate` (true default), through AppStorage and the existing isolated preferences routing. Grouping off gives a flat list. The menu also offers Select entries and New journal.
- Shelves puts the automatic By book shelf first. Its counts come from entry book IDs independently of their real journal; colours use the Library book-section colour and its unread tint. User journals remain on their shelves with a + spine. Spines are 48 pt, 14 pt Literata names, 11 pt counts, a thin top line, 9 pt gaps and an 8 pt #C79B72 plank. Height uses entry count and enough room for the name; dark colours get light ink. Spines open filtered lists; notebook menus retain Read as pages and the existing JournalBookView.
- Journals lists All entries, Recently edited and Pinned counts; automatic By book counts; then shelves with indented notebooks. Edit reuses the existing rename, colour, move and shelf-delete sheets. Journal deletion explicitly confirms deleting its entries. New journal and New shelf remain available at the bottom.
- Swiping left exposes Pin/Unpin, Move and Delete. Single and multi-select deletes require confirmation; moves use the existing destination picker and preserve all words, references and timestamps. The swipe reveal threshold and pin call Haptics.confirm; successful confirmed deletes call deleteConfirmed. Reading history, saved models, migration, signing, entitlements, deployment target and keys are unchanged. `preferredNotebook` is byte-for-byte unchanged, per Rome's clarification: book-named journal, most recently used, then My notes.
- The island journal entry point now opens at the large sheet detent so the list fits. The journal root hides its otherwise empty navigation bar. The reader-to-journal UI regression test now opens the row instead of the old notebook/page Edit path, retaining its exact quotation, edit, background-save and swipe-dismiss/reopen assertions.
- Added eight unit tests (date edges, month/DST, first-line titles/previews, sort/recent cap, filters/book counts, remembered view, move/confirmed delete preserving reading history, and 500-entry timings) and two Simulator-only UI tests (row/edit, pin, selection/delete-cancel and book shelf; 500-entry home/filter interaction). Baseline is 659 expanded tests; expected new total is 669. No tests removed or disabled.
- Temporary 24/500-entry visual fixtures are listed under Remove before release. No REVIEW.md additions. Search is a placeholder until Checkpoint B; no new privacy setting or Spotlight work is included in A.
- Final observed results, screenshots and limits are recorded below. No commit, push or merge.

- **Files:** new `Promised Land/JournalHomeView.swift`, `Promised Land Tests/JournalHomeTests.swift` and `Promised Land UITests/JournalHomeUITests.swift`; edited `Promised Land/JournalViews.swift`, `Promised Land/JournalStore.swift`, `Promised Land/LibraryHubView.swift`, `Promised Land/HomeView.swift`, `Promised Land UITests/VerseTapSelectUITests.swift` and `NOTES.md`.
- **Checks while building A:** the eight new unit tests passed. The first three targeted UI tests had two passes (500-entry interaction and the existing exact-gapped-note edit/background/dismissal flow) and one failure: a SwiftUI DragGesture added for threshold feedback blocked native swipe actions. Replaced it with a passive touch recognizer that never recognizes or prevents other gestures; real Simulator swipes now expose all three actions. The observer measures in window coordinates, so moving the row cannot hide the threshold. The final full-suite result below supersedes that initial failure. The UI test swipes the full cell and handles iOS 27's tap-outside confirmation cancellation.
- **Visual fixes from inspection:** the old journal shortcut's half-height detent and empty root bar were removed for this screen. The native Journals large title was invisible, so it now has the mockup's explicit Back/Edit header, 34 pt Bricolage title, 47 pt filter/book rows and bottom capsules. Date-section gaps are tightened to match the source. Actual native menus and swipe actions use the OS's appearance.

- **500-entry checks:** targeted in-memory Simulator test, including constrained fetch, computed fallback sort, date groups and full shelf/book counts: All 19.44 ms; Recently edited 18.61 ms; Pinned 10.77 ms; John 14.72 ms (250 John entries, 50 pinned). Budget was 250 ms per preparation. The actual 500-entry home/filter UI test also passed; its 9.19 s launch-to-assertions and 1.57–1.66 s tap/verification wall times include XCTest startup, polling and automation, so they are not app frame timings. A manual Simulator launch with 500 entries showed All 500, Recently edited 20 and Pinned 2 (that separate visual fixture has two pins), with immediate filter changes and no observed visible hitch. No device FPS or frame benchmark was measured.
- **Final visual/navigation follow-up:** value-based links in the pushed Journals screen did not reach the root destination registration. Journal links now specify their destination directly. Each notebook also has its own List row for the specified row height/separators; the UI flow opens My notes from Journals and verifies its ten entries. The journal menus still reach the existing paged reader. The menu now uses mutually exclusive native Toggle actions inside named sections: the inline Picker had suppressed the required View as / Sort by section titles. No custom menu chrome was introduced.

- **First full run:** final Debug build including tests passed on iPhone 17 (iOS 27.2) Simulator. Full suite had 669 total, 667 passed / 2 failed, no skips or missing results: the known QuestionCitationTests.entireCorpus mismatch and a new UI selector matching both the automatic Genesis spine and a real Genesis notebook. The test now selects the first shelf's matching spine explicitly; its full pin/selection/cancel/By book/own-notebook flow passed on an isolated rerun. No production change was needed for that selector. Final full rerun pending below.

- **Final verification:** Xcode Debug Build Project including tests passed on the checked iPhone 17 (iOS 27.2) Simulator destination, with no reported build errors (`BuildProject-Log-20261217-103619.txt`, 1.224 s incremental). Final full run: **669 total, 668 passed / 1 failed**, no skips or missing results. Unit tests: 661/662 passed; UI tests: all 7 passed, including both new journal UI tests and the existing exact-gapped-note/background/dismissal-save regression. The sole failure is the expected `QuestionCitationTests.entireCorpus` mismatch (8,994 parsed / 518 fallbacks against 9,416 / 96). Baseline 659 + eight unit + two UI = 669; no tests removed or disabled. Full summary: `/var/folders/kv/tx3wjttn72q122xhrpvw0bh00000gn/T/ActionArtifacts/212FA888-95E2-4B2A-8B7E-634F2F2F62E5/RunAllTests/88CF99C7-89FB-428C-8EBD-CE8B8712FEA3.txt`.
- **Screenshots and flows:** all 15 required Home/Shelves/Journals/Sort/Swipe × Cream/Clay/Night captures are in `/tmp/stage41-A/`, with each app image next to its supplied mockup in `comparison.html`; all 30 image references resolve. Extra `500-home.png` records the large fixture. Source fixture counts/order differ from the illustrative mockups; books use Bible catalog order. Direct own-journal, By book row and automatic book-spine navigation all reach the matching list. Row-to-editor, native swipes, Move to My notes, delete confirmation/cancel, Edit menus and Read as pages were exercised. Device-interaction sessions were closed.
- **Limits:** Debug Simulator only, not Release, VoiceOver traversal, physical haptic feel or a physical-device run. Native large-sheet/status area, glass menus and circular swipe controls differ from the mockups' illustrative shapes; theme text and controls were legible. No frame benchmark or device FPS was claimed. No REVIEW.md additions. Temporary fixtures are listed under Remove before release. The question-corpus mismatch remains **NOTICED BUT NOT FIXED**.
- Final diff checks passed. Existing edits were preserved (tree was clean before A), no secrets were read or printed, and no stored schema, reading history, signing, entitlements, keys, deployment target or preferredNotebook logic changed. Xcode automatically staged its initial file writes; later edits also remain in the working tree. No commit was made.
- **Owner check:** on the Simulator, open Journal, switch List/Shelves, open a book spine and a real journal, then pin, move and cancel/confirm deletion of disposable entries. Check the 15 comparisons. Physical haptic feel and Release acceptance remain unverified.
- **Checkpoint boundary:** A is complete and work stops here. B has not started. Suggested commit message (not committed): `Journal: organise entries with lists, shelves and swipe actions`.

- Final full-run 500-entry preparations: All **18.43 ms**, Recently edited **17.91 ms**, Pinned **10.26 ms**, John **13.83 ms**. These measure fetch/sort/group/summary work, not frame rendering or XCTest interaction overhead.


## Stage 41 — Checkpoint B (17 Dec 2026, uncommitted)

Branch `stage-41-journal-organise`. Search, Spotlight, the Face ID lock and Journal privacy. No schema change, no commit.

- **Home structure:** the journal home (`JournalHomeContent`) is unchanged from A except that the search field is now a button. Tapping it swaps the home for `JournalSearchScreen` (field, Cancel, scope control, results); Cancel returns. Keys are unchanged: `journal.viewAs`, `journal.sortBy`, `journal.groupByDate`. New keys: `journal.lockEnabled` (default off) and `journal.showInSearch` (default on).
- **Search rules** (`JournalSearch.swift`): one field; every typed word must appear in the same place. Places, in the order results are grouped: TITLES (the shown title, or the first line), VERSES (the reference text, or a typed reference), NOTES (text), IN QUOTED VERSES (quote). An entry is listed once, under the first place it matched. Case and accents are ignored. A typed reference ("John 3", "jn 3:16") goes through `BibleReferenceParser.parse`; it finds entries with the same book and chapter, and with a verse, entries whose verse runs (or old start/end range) include it, plus whole-chapter notes. Scope is "All journals" or the current journal; the control only shows inside a journal or book. The entries are fetched once when search opens (and after an edit), turned into folded strings, and each search (debounced 150 ms) only compares those. Deleted entries are dropped even from an older snapshot. Highlighting is a theme tint plus an accent underline. Needs no network.
- **Spotlight** (`JournalSpotlight.swift`): indexes only the title (or first line, cut at 120 characters) and the verse reference. The attribute set sets only `title` and `contentDescription`; never the text, quote or keywords. Re-indexes about 0.6 s after any `ModelContext.didSave` (save, edit, move, delete, pin), when the app becomes active, and when either setting changes; after the first sync of a launch it sends only the difference and removes deleted entries. The whole index is removed when "Show in iPhone search" is off or the lock setting is on. The throwaway UI-test store uses a do-nothing indexer. Tapping a result opens the entry in `JournalEditor` from a sheet at the app root (`MyApp` → `.journalSpotlight()`); the editor is behind the lock, so it unlocks first.
- **Lock** (`JournalLock.swift`): `JournalLockState` (one shared instance) with LocalAuthentication `.deviceOwnerAuthentication` behind a protocol so tests use a mock. Off by default. Turning it on or off asks for Face ID/passcode first; the switch only moves if that works. Without a passcode it can't be turned on (switch disabled, one-line explanation). It re-locks whenever the app goes to the background. `JournalLockGate` covers the journal home (and everything pushed from it), the paged reader (`JournalBookView`), `JournalEditor` and the reader's notes sheet. The content stays alive underneath, hidden and untouchable, so an open draft isn't lost. Note marks and highlights in the reader stay visible; reading, quizzes and the island never look at the lock. The lock screen asks once on appearing and again on returning to the app. "Use passcode" runs the same system prompt, which offers the passcode when Face ID fails or is cancelled. `Info.plist` gained `NSFaceIDUsageDescription` only.
- **Settings:** Settings › "Reflection & journal" now has a "Journal privacy" row opening `JournalPrivacyView` (PRIVACY: Lock journal with Face ID, Show in iPhone search). The footer is copied exactly from the mockup, and there is no destination row. **For Rome to decide:** that footer says verse notes go to "My notes, or the journal you choose", but `preferredNotebook` (unchanged, per the 17 Dec clarification) picks the book-named journal first, then the most recent. The wording is slightly off from the behaviour.
- **Tests:** 13 new unit tests (`JournalSearchLockTests.swift`: search words/accents/references/scope/deleted/highlight/500 entries; Spotlight attributes and sync/clear; lock state machine) and 1 UI test (`JournalSearchUITests`). The UI test uses the seeded fixture entries rather than creating two: it searches "John 11", checks one result, cancels, swipes to Pin, checks the Pinned filter, switches to Shelves and opens the John By book spine. A test-writing mistake (a `ModelContext` outliving its `ModelContainer`) crashed the runner at first; the tests now retain their containers.
- **Results (iPhone 17, iOS 27.2 Simulator; the destination had switched back to "Rome Iphone" and was switched back before building):** Debug build including tests passed. Full suite **683 total, 682 passed / 1 failed** (669 + 13 + 1; none removed). The only failure is the known `QuestionCitationTests.entireCorpus` (8,994 parsed / 518 fallbacks against 9,416 / 96). The new UI test passed.
- **500 entries (Simulator, unit test):** building the search snapshot **17.9 ms**; two searches (words and a reference) **3.3 ms**. These are not frame timings and not a device.
- **Not done / limits:** no screenshots in Cream, Clay and Night next to the mockups for Search, Lock and Privacy; Face ID flow (Features › Face ID) and Spotlight from the Simulator's Home Screen were not exercised; only code and unit tests cover them. Debug Simulator only; no Release, VoiceOver or physical device. A Spotlight tap can't present the editor if another sheet is already open at the app root. The journal is not covered by the system app-switcher snapshot (it locks on background, as specified).

### Checkpoint B — Rome's decisions and Simulator verification (17 Dec 2026, uncommitted)
- **Footer:** now "Notes you write from verses go to the journal shown when you save them, and always show under their book. Your journal stays on this iPhone." (matches the updated mockup; seen in all three themes).
- **Spotlight with a sheet open:** the root view dismisses whatever is presented (editors save as they disappear) and then opens the entry. Observed on the Simulator: Journal home open, app backgrounded, Spotlight result tapped → the sheet closed and the entry's editor opened.
- **Lock cover on `.inactive`:** `JournalLockGate` covers journal content whenever the lock is on and the app isn't active (app switcher, Control Centre, system sheets), with no fade. Face ID is still only required after `.background`. Observed: the app-switcher card shows the lock cover, no entries. Control Centre and the notification shade were not tested directly.
- **Fixes after the Simulator run:** (1) the "Couldn't confirm it was you" line now clears on the next attempt (it stayed after a later success). (2) Cancelling the system Face ID sheet re-prompted at once, because the scene went inactive then active; the lock screen now asks again only after a real `.background`. (3) The highlight underline now uses SwiftUI's `Text.LineStyle` with the accent colour (before, the underline came out thin and in the text colour); these two fixes were rebuilt and the suite re-run but **not re-checked by eye**.
- **UI test** `testTwoNotesSearchReferencePinThenShelvesByBook` now makes its own two Genesis 1 verse notes in the reader (verses 1 and 2), then searches "gen 1:2" (1 result), swipe-pins it, checks Pinned, switches to Shelves and opens the Genesis By book spine (2 entries). It replaces the fixture version and passes.
- **Face ID flow (Simulator, using `xcrun simctl spawn … notifyutil`: enroll `com.apple.BiometricKit.enrollmentChanged`, match `com.apple.BiometricKit_Sim.pearl.match`, no match `…pearl.nomatch`):** turning the lock on/off asks first; a non-matching face leaves the switch as it was; a matching face changes it; cold launch shows the lock screen and prompts; a non-match stays locked, a match opens; leaving and returning re-asks; the reader notes sheet shows the lock screen while the note marks stay visible, and shows the note after a match. Not tested: "Use passcode" (no passcode on the Simulator), real-device Face ID.
- **Spotlight (Simulator):** with search on and the lock off, the result showed only the title, and tapping it opened the editor. Turning "Show in iPhone search" off, or the lock on, removed it. **Unreliable:** after turning search back on, entries did not reliably reappear within several minutes (some only after a relaunch). A unit test covers off → on re-indexing, so this is probably the Simulator's Spotlight latency, but it is **not confirmed**; please check on a real iPhone. A verse reference under the title was not seen (the test entries had none).
- **Screenshots:** `/tmp/stage41-B/{search,lock,privacy}-{cream,clay,night}.png` beside the mockups in `/tmp/stage41-B/comparison.html`. Caveats: lock-cream and lock-clay have the system Face ID sheet over them; search-clay/night used the real Simulator store; privacy-night was taken with the lock off. Differences noted: the Privacy header is centred with an outlined back button (native bar) against the mockup's left-aligned title and filled circle; the switch green is the app's muted olive; the search mockup shows an "All journals | Genesis" scope control, which only appears inside a journal (the screenshots were from the journals root).
- **Open question:** a "Zebra crossing" entry the checker made did not appear in the journal (3 entries after Done). Not investigated; it may be a title-only Stage 40 editor behaviour.
- Final full suite on iPhone 17 (iOS 27.2): **683 total, 682 passed / 1 failed** (known `QuestionCitationTests.entireCorpus`). Destination was checked before each build.

### Checkpoint B — Rome's four follow-ups (17 Dec 2026, uncommitted)
1. **"Zebra crossing" (entry never appeared): could not reproduce, no code change needed.** The draft save (`JournalEditorDraft.save`) and `JournalStore.save` accept title-only, text-only and both. New UI tests (`JournalCreationUITests`, in-memory test store) keep the entry for: home New entry (title only / text only / both), New entry inside a journal (all three), Continue on a new page, and the reader's Note. A Simulator check on the real persistent store did the same six paths, confirming the typed text was in the field before Done each time, and nothing was dropped (including after a cold relaunch). The likeliest cause of the original miss is a checker typing before the field had focus, so Done saved an empty draft (an empty draft is correctly not saved). Not seen happening. Not covered: the chapter-finish reflection save (`WrittenReflectionCard`) and a plain background/foreground resume right after Done.
2. **Search closing itself: could not reproduce.** A UI test types a search, waits 30 seconds and finds it still open (`testSearchStaysOpenUntilCancel`); nothing in the code sets `searching` to false except Cancel. The most likely cause was a mis-tap: Cancel sat where the home's ••• sits. Cancel is now an outlined capsule with the word "Cancel" in the accent colour (82 × 44 pt), clearly unlike the filled round •••. (The mockup shows plain text; this is Rome's requested change.)
3. **Privacy header:** `JournalPrivacyView` hides the navigation bar and draws its own header: a filled round 44 pt back button (theme chip colour) with a left-aligned bold "Journal" (22 pt) beside it. Also matched to the mockup after a Simulator comparison: switch green `#6B9A4B`, full-width row divider, slightly smaller detail/footer text. **Not re-checked by eye after those last size/colour tweaks**; an earlier screenshot comparison found only those differences. Back button taps work; the edge swipe could not be confirmed (the synthetic swipe didn't trigger it on other screens either), so check it by hand.
4. **Search highlight:** looked at in Cream, Clay and Night on the Simulator against `JournalSearch*.png`. Each match has a tinted pill and a thick accent underline (terracotta, cream/peach, salmon), in the title, preview and quote. The match is drawn with `Text.LineStyle` (accent) after the first version drew it in the text colour. Screenshots: `/tmp/stage41-C/search-{cream,clay,night}.png`, with `/tmp/stage41-C/comparison.html`. Differences from the mockups: the Cancel capsule (above) and the scope control, which only shows inside a journal.
- **Tests:** full suite on iPhone 17 (iOS 27.2) Simulator **688 total, 687 passed / 1 failed** (known `QuestionCitationTests.entireCorpus`). 683 → 688: five new UI tests. The reader-note flow tests needed a retry loop on "Back to Library" (the sheet is still closing for a moment; this was a flaky test step, not lost data).


## Stage 41 — Spotlight words and reader-note titles (17 Dec 2026, uncommitted)

Branch `stage-41-journal-organise`. The Settings move remains a separate stage. Existing uncommitted Stage 41 code and design edits were preserved.

- **Spotlight:** `JournalSpotlightItem` now includes the complete entry text and optional quote in `textContent`. The visible attributes stay the title (or first line, with the existing 120-character cap) and verse reference; words and quotes are not copied into the subtitle or other display fields. Text/quote edits now participate in the existing equality-based incremental sync. The existing first-sync rebuild replaces previously indexed entries with this payload on the next eligible launch, once before incremental syncs; no stored migration flag or model change is needed. Search off or lock enabled still removes the entire journal domain. The switch description now matches Rome's requested wording exactly.
- **Reader notes:** `VerseNoteSheet` has the optional title above the note box, matching `ReaderNoteNew` styling and the placeholder “Title (optional)”. It passes the title to the existing `JournalStore.save` title field. The shared eligibility rule accepts a nonblank trimmed title, at least two trimmed note characters, or both; rejection happens before creating a destination journal. Existing quotes, verse selections and destination choice are kept.
- **Tests:** added an existing-entry rebuild/body-edit/quote-edit regression and two reader title/eligibility tests. Updated the Spotlight attribute test to require full searchable content and display fields without the body/quote; updated the existing reader UI test to reject a single character without a title, then save that character with a title and reopen both fields. No tests removed or disabled.
- **Verification:** iPhone 17 (iOS 27.2) Simulator only. Xcode app build and test build passed. Full suite **691 total: 690 passed / 1 failed**, no skips or missing results (unit: 677 passed / 1 failed; UI: all 13 passed). The only failure is the previously recorded `QuestionCitationTests.entireCorpus`: 8,994 parsed / 518 fallbacks against 9,416 / 96. All new tests and the updated reader title UI test passed. After the suite, the final title font/spacing alignment also built successfully. Full summary: ActionArtifacts session `140C1AFD-0823-46E0-A52F-0975BFEEC299/RunAllTests/C45A3341-E2D8-47F1-BC47-0387EA70CE1D.txt`.
- No schema, reading history, migration, signing, entitlements, API-key or deployment-target changes. No new REVIEW.md items or temporary source tooling. No commit.
- **Simulator visual checks:** actual reader selection Genesis 1:3, 5 → Note: blank Save disabled, title-only Save enabled, then save → reader note mark → editor preserved the title with empty body and intact quote/reference. Clay title-plus-words save/reopen also preserved both fields and quote. Filled sheets checked in Cream, Clay and Night; all controls fit without clipping or overlap. Privacy shows the entire exact requested description. Screenshots and mockup comparison: `/tmp/stage41-followups/comparison.html`; evidence includes `reader-filled-{cream,clay,night}.png`, `reader-title-only-cream.png`, `reader-title-only-reopened-cream.png`, `reader-both-reopened-clay.png` and `privacy-description-cream.png`.
- **NOTICED BUT NOT FIXED / limits:** the app retains the complete quoted verses, while the mockup abbreviates the quote; this places controls lower, but all fit on iPhone 17. The known citation-corpus failure remains untouched. These checks were Debug Simulator only, using isolated UI-test storage; real Home Screen Spotlight matching/display was not re-exercised because that store deliberately discards Spotlight writes. Searchable payload, display attributes, existing-entry rebuild, incremental updates and clearing were checked with unit tests. No Release or physical-device checks were run.
- **Owner check:** from the reader select a verse and Note; try title only, two note characters only, and both, then save and reopen through its note mark. On an iPhone, launch once with search on/lock off, search from Home Screen for a word found only inside an entry or its quote, and confirm the result shows the title/reference; turn search off or enable the lock and confirm removal. Spotlight appearance latency was already an unresolved Simulator limitation in Checkpoint B.
- Suggested commit message when approved: `Journal: search entry words and title reader notes`.
- Device-interaction session closed after screenshots. Hardware keyboard was enabled for visual checks, so software-keyboard layout was not visually checked. Native sheet starts higher than the illustrative mockup.

## Stage 41b — Checkpoint A: Settings (17 Dec 2026, uncommitted)

- **Row style.** `SettingsRows.swift` holds the shared row: 32 pt rounded icon tile, label, one-line explanation, and on the right a value + chevron, a switch (`ReaderSwitchStyle`, `ReaderTheme.switchOnHex/OffHex`) or a chevron alone. Rows sit in rounded cards under small capital titles, at least 52 pt tall and fully tappable, theme tokens only. VoiceOver combines label, explanation and value or state. At accessibility text sizes the value drops under the explanation. At AX5 on an SE-width screen a single long word such as "Appearance" can still wrap by a letter (the label scales down to 70% first); nothing is cut off. `SettingsCatalog` holds every label and explanation, so the screen and its tests read the same text. Reset's red is `ReaderTheme.destructive` (Cream `C0392B`; Clay and Night `FF8A7A`, from the mockups).
- **New Settings order.** LOOK AND FEEL (Appearance, Haptics) · READING (Bible translation, Always answer chapter questions) · JOURNAL (Lock journal with Face ID, Show in iPhone search) · YOU (Edit your character, Age group, Reading unlocks apps) · HELP (Show the welcome again, About Promised Land) · START OVER (Reset reading progress), then the version line. DEBUG `DebugToolsSection` stays last.
- **Removed.** `JournalPrivacyView` and the "Journal privacy" row; the Face ID and search switches moved into the JOURNAL card with the same lock rules (Face ID to change it, disabled with no passcode, with the same note). The old inline segmented translation picker (`BibleTextSettingsSection`) is no longer shown: the translation row opens `TranslationPickerView`, which has the built-in/online groups and notes. `BibleTextSettingsSection` is now unused and left in place; delete it if you agree.
- **Strict mode renamed** "Always answer chapter questions": same key `reading.strictMode`. **Prompt mismatch:** the prompt asked to keep the Kids rules (on by default for Under 13, grown-up check to turn off). NOTES 8xx and `DESIGN_SPEC` §8 record that those rules were removed, and there is no grown-up sum in the code. Rome chose to keep today's behaviour: a plain switch, off for everyone.
- **Haptics** row and the Appearance screen's Feel switch both bind `settings.haptics`, so they stay in sync. Age group is a menu on the same key (`profile.ageGroup`). The About page (`AboutView`) holds the old About card word for word, plus the version. It still says "Reset all progress" (old label) because the card was copied exactly; consider updating the wording.
- **Reset** shows today's dialog and wording and runs `resetAllProgress()` unchanged; the journal is kept (test added). The old "Your journey" name line is gone from Settings (the Profile shows the name).
- **Tests:** `SettingsScreenTests` (8). Full suite 705: 704 passed, 1 failed (the known `QuestionCitationTests.entireCorpus`).

## Stage 41b — Checkpoint B: Profile (17 Dec 2026, uncommitted)

- Branch `stage-41b-profile-settings`; began with a clean tree after Rome approved and committed A. No commit, merge or push.
- **Profile.** `ProfileView.swift` composes focused views in `ProfileSections.swift`: your character, Edit avatar / Share, four icon tiles (day streak, chapters this year, % of the Bible, places on your island), Your journeys with its completion count, Crowns, then explained rows for Reading history, Your basket and Edit island. Completed journeys keep their colour; unfinished ones are faded and still open. Rereads and most-read books remain in the existing Reading history screen. Throne room keeps its existing whole-Bible completion gate. Reading since uses the earliest checked read, and is omitted before the first checked read; no new stored date. Buttons stack and tiles become one column at accessibility text sizes (not exercised in this pass).
- **A follow-ups.** Confirmed `BibleTextSettingsSection` had no references and deleted it from `Bible/BibleViews.swift`. About now says "Reset reading progress". Settings' removed name line stays removed. Reset logic and dialog wording are unchanged.
- **Build and tests.** Xcode Debug build passed with no reported errors. Targeted `SettingsScreenTests` (8), `CharacterJourneyTests` (6), and `CrownTests` (2): **16 passed, 0 failed, 0 skipped, 0 not run**. Full suite not rerun. Summary: ActionArtifacts `1F43D3E6-85AD-4E44-A5D7-068D773BB8BC/RunSomeTests/442CDAB8-0683-44C5-8AD5-40D1AB60D30F.txt`. Both staged and unstaged whitespace checks passed.
- **Both checkpoints, Simulator.** iPhone 17 only, iOS 27.2, Debug, isolated `-uiTestStore`, `-skipOnboarding`, nonzero reading fixture. Captured Profile and Settings top/bottom in Cream, Clay and Night, with hierarchies and mockup comparisons under `/tmp/stage41b-B/`. Initial capture found the toolbar hiding Settings text despite Label styling; replaced that label with explicit icon and text, rebuilt, and verified the visible word. No clipping or overlapping text found at the normal text size in the final captures.
- **Settings interactions.** All 12 product rows tapped (DEBUG tools excluded): Appearance and back; Haptics off in Settings appears off in Appearance, then on in Appearance appears on in Settings; ASV to KJV updates the translation row; chapter questions and iPhone search switched both directions; lock opens Face ID; character editor opens and closes; Age group opens its menu and selection updates; Reading unlocks apps toggles its existing placeholder preference without limiting apps; welcome reopens; About opens and returns with updated wording; Reset opens and is safely dismissed without confirming. Screenshots and hierarchies include the Haptics states, translation picker, Face ID prompt, Reset dialog and welcome replay.
- **NOTICED BUT NOT FIXED.** On this iOS 27 Simulator, the existing native Reset confirmation is a popover with no visible Cancel button; tapping outside dismissed it. A literal Cancel tap could not be performed. Face ID authentication was not completed; only opening and canceling its prompt was verified. Extra Profile destination taps were not exercised. No Release or physical-device pass, accessibility-size pass, physical haptics or performance measurements. Two early device-interaction sessions disappeared; the replacement session completed and was closed, with no observed app crash.
- **Safety and owner checks.** No schema, saved-data rules, signing, entitlements, API key handling or reading gate changes; no real store was reset. No new REVIEW.md or Remove before release items. On device, check Profile Edit avatar / Share / journey / Crowns / Reading history / basket / Edit island, Face ID success and cancellation, and physical Haptics on/off in both Settings locations. Suggested commit: `Profile: simplify reading stats and journey cards`.
- **Comparison index:** `/tmp/stage41b-B/index.html` links all 12 side-by-side PNGs (mockup left, Simulator right). Retained differences: native sheet/toolbar chrome, actual avatar and fixture statistics, some tiles still above journeys at maximum scroll, gated Throne room, and DEBUG Developer tools. The shared sand off-switch colour (`ReaderTheme.switchOffHex`, `D9C7A6`) is lighter than the Clay/Night mockups; this existing shared token was not changed. Clay's Reading unlocks apps switch is on from its interaction check.


### Checkpoint B — Reset Cancel and full-suite follow-up (17 Dec 2026, uncommitted)

- **Reset Cancel.** `SettingsView.swift` now uses a native alert with an explicit `Button("Cancel", role: .cancel) {}`. Apple documents that confirmation dialogs can omit their dismiss action in regular-width popovers, so adding a cancel role to the former confirmation dialog alone would not guarantee visible Cancel on iPad. The alert keeps the exact title, message, "Reset everything" button and destructive closure; `resetProgress()` is untouched.
- **Full suite, iPhone 17.** Explicitly selected iPhone 17 (iOS 27.2) Simulator in Xcode. Build including test targets passed, then Run All Tests returned **705 total: 704 passed, 1 failed, 0 skipped, 0 not run**. The sole failure is the known `QuestionCitationTests.entireCorpus`: 8,994 parsed / 518 fallbacks versus 9,416 / 96 expected. No tests were removed or disabled. Summary: ActionArtifacts `1F43D3E6-85AD-4E44-A5D7-068D773BB8BC/RunAllTests/07779083-1B20-4504-825F-DCAF4C5D0E84.txt`.
- **Mockups resolved.** Rome updated the mockups to the existing sand off-switch colour. The earlier colour difference is resolved; no app colour tokens were changed. All owner design/source/image edits were preserved.
- **Cancel verification.** Debug Simulator runs with isolated `-uiTestStore`: iPhone 17 and iPad mini (A20 Pro), both iOS 27.2; iPad app window 756 pt wide. Cancel was visibly present and tapped on both; the alert dismissed, Settings remained, and seeded reading figures remained. No reset was confirmed. Alert and dismissal screenshots/hierarchies: `/tmp/stage41b-reset-cancel/`. The iPad interaction session disappeared after the successful check; closing it confirmed it was already gone. No physical-device or Release check. Staged and unstaged whitespace checks passed. No commit.


## Stage 42 — Checkpoint A: Continue on the island and chapter links (19–21 Dec 2026, uncommitted)

- **Branch:** `stage-42-continue-reading`; started with a clean tree. Checkpoint A only; widgets and Shortcuts remain for B and C. No commit.
- **Continue:** `ContinueReadingButton.swift` uses the existing `ReadingSuggestion.make` rule and the same `LibraryHubView(startAt:)` reader entry as the Library. The 52 pt glass capsule has the 38 pt themed book circle, Continue/Start copy, singular Psalm display name and one-chapter wording. Minutes use only `cachedChapter`, rounded up at `ReadingGate.wordsPerMinute`, minimum 1; no text request. The button is absent during editing, the first-journey Library lock, clouds, growth reveals (their caption uses the same row), or when there is no suggestion. Navigation has no new haptic. Action and chapter stay intact at large text sizes; only the book name truncates. Typography grows from 16/12 pt to a maximum of 20/14 pt within the fixed-height control.
- **Basket row:** `HomeView.swift` keeps the basket at the 16 pt inset, Continue 12 pt beside it, and the summary toast above the row. Without a basket, equal spacers centre Continue. A trailing spacer reserves room for the existing Find me control: the first largest-text capture found a 10 pt overlap, fixed within the new row without changing the control or renderer. Final review also found that the existing growth caption occupies the row; Continue waits for the reveal to finish so the caption stays clear. The basket still writes its measured global frame to `collectTarget`, rejecting invalid sizes and insignificant changes. Normal row changes animate; Reduce Motion uses a fade and no position animation.
- **Links:** `AppLinks.swift`, installed at the app root in `MyApp.swift`, builds/parses `promisedland://read/<bookID>/<chapter>`, `promisedland://continue` and `promisedland://journal/new`. Malformed/unknown/out-of-range links are ignored, as are routes before onboarding finishes. Continue resolves from current progress. The island button uses the read route too. Dismissal uses the receiving window, following the Spotlight path; the new root journal sheet clears its SwiftUI binding and waits for `onDismiss` before opening another route. New entries use the existing editor, preferred notebook and journal lock. The root route sits inside the theme environment. `Info.plist` registers the URL scheme.
- **Tests:** 10 Swift Testing cases in `ContinueReadingTests.swift` cover copy, cached/uncached text, singular books/Psalms, minutes, every catalog chapter's link round-trip, bad links, repeated requests and the existing suggestion rule. Four `ContinueReadingUITests` cover the button, a cold read link, a live link closing an editor while preserving its title, and hiding Continue until a growth caption clears. All four paths passed targeted runs. The first full run was **726 total, 722 passed / 4 failed**: known corpus failure plus the three new tests looking for a Button while an unnecessary accessibility wrapper exposed an Other. Removed that wrapper; the identifier, label and hint now belong to the actual Button. The draft check then exposed a test setup mistake: `XCUIApplication.open` starts a clean app instance (confirmed by changed process IDs), clearing the in-memory UI-test store. The required cold-link test keeps that API; the live-link test uses `XCUIDevice.shared.system.open` and passes. First-reader tips are dismissed before asserting the reader header. Temporary process diagnostics were removed.
- **Final verification (21 Dec):** Xcode Debug build including test targets passed on iPhone 17, iOS 27.2 Simulator, with no reported errors. Destination checked immediately before each build and test run. The complete command-line suite returned **727 expanded results: 725 passed / 2 failed, 0 skipped**; no tests were removed or disabled. Xcode's summary lists 607 named methods, including 40 parameterized parents with 160 argument runs (607 − 40 + 160 = 727, comparable with earlier reports). All 10 new unit tests and 4 new UI tests passed. Failures: the known corpus mismatch, and `JournalCreationUITests.testReaderNoteAppearsInTheJournal` at line 126, returning to the Library after saving a note. That existing UI case passed an isolated rerun (22.434 s); no reader or journal code was changed to address it. Full result: `/tmp/stage42-A/final-suite-1797896844552.xcresult`; structured summary and test tree are alongside it. Isolated retry: `/tmp/stage42-A/reader-note-retry-1797897731659.xcresult`. Plist lint and staged/unstaged whitespace checks passed.
- **Test-run recovery (21 Dec):** the IDE test action stayed pending for over 30 minutes. Its debugged app's main thread was waiting in `RenderBox` → `RB::SurfacePool::wait_image_queue`; the build had succeeded. Stopped that process and used the documented `xcodebuild test` flow with a fresh app process, the same iPhone 17 Simulator, and parallel Simulator testing disabled. The command uses `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` for that invocation because the machine's command-line selection pointed to Command Line Tools; the system selection was not changed. The fresh run completed normally. No renderer or other app code was changed to recover the test runner.
- **Simulator and screenshots:** isolated `-uiTestStore`, Cream/Clay/Night with and without a basket; comparison gallery and hierarchies at `/tmp/stage42-A/index.html`. Normal basket frame is x16, width54; Continue begins x82, width244, height52, sharing centre y721. Without basket it centres at x79. Collection completes and shows `+3 bread` above the row; edit mode hides Continue. Night journal/new follows Night. Largest text was applied with UIKit's `-UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL`: after the spacing fix, the capsule remains 52 pt tall, clears Find me by about 20 pt, and stays above the main bar. A long title shows `Continue · 2 Th… 2`, retaining the action and chapter. Night captures were refreshed after the spacing fix; normal geometry is unchanged.
- **Files:** new `Promised Land/AppLinks.swift`, `Promised Land/ContinueReadingButton.swift`, `Promised Land Tests/ContinueReadingTests.swift`, `Promised Land UITests/ContinueReadingUITests.swift`; edited `Promised Land/HomeView.swift`, `Promised Land/MyApp.swift`, root `Info.plist`, and this file. No reader, Library or journal screen code changed.
- **NOTICED BUT NOT FIXED / limits:** the known `QuestionCitationTests.entireCorpus` mismatch (8,994 parsed / 518 fallbacks versus 9,416 / 96). The existing reader-note UI test's return-to-Library failure did not reproduce on its isolated retry; its intermittent navigation behavior remains unresolved. The existing status pill and Collect All badge grow substantially at the largest text setting; unchanged. Actual flying-produce endpoint, Reduce Motion animation, spoken VoiceOver, journal-lock authentication, first-journey UI, Release, iPad and physical devices were not exercised. The measured target is retained; before/after captures alone do not prove the flight endpoint. On iPhone, check Continue and Back to Library, collection landing and re-centring, Reduce Motion, VoiceOver, largest text, and journal/new with the lock on.
- **Safety:** no schema, saved-data rules, reading gate, renderer, signing, entitlements, deployment target or API-key handling changes. No real store reset, no secrets exposed, and no new REVIEW.md or Remove before release items. Suggested commit: `Reading: open the next chapter from the island`.
### Sprite batch 4 (22 Dec 2026)

- Amos, Obadiah, Jonah, Micah and Nahum use code sprite names directly in their scene files. The island and chapter cards use those names without landmark mappings.
- Harbour water and the river channel draw first, preserving depth order within each group. Neither contributes to the front layer or its bounds, so water cannot repaint a person's feet.

### Sprite batch 5 — Habakkuk, Zephaniah, Haggai, Zechariah and Malachi scenes
- Zephaniah’s town square draws as a ground piece, below the singers and walking figures.

- Tests now use Revelation as the example book without a scene.
- Of 9,512 questions, 8,994 cite a verse and 518 use the chapter fallback.

### Sprite batch 6 — Matthew, Mark, Luke, John and Acts scenes
- Lake, lake side, meadow and road draw as ground pieces below standing pieces and walking figures.

### Sprite batch 7 — Romans, 1 Corinthians, 2 Corinthians, Galatians and Ephesians scenes
- The side road and garden beds draw as ground pieces below standing pieces and walking figures.

### Sprite batch 8 — Philippians, Colossians, 1 Thessalonians, 2 Thessalonians and 1 Timothy scenes
- The river bend and lamp street draw as ground pieces below standing pieces and walking figures.

### Sprite batch 9 — 2 Timothy, Titus, Philemon, Hebrews and James scenes
- The tiled floor, Crete bay, welcome path, mosaic court and garden channels draw below standing pieces and walking figures.

### Sprite batch 10 — 1 Peter, 2 Peter, 1 John, 2 John and 3 John scenes
- The stone yard, night path, glow ground, flower lawn and guest road draw below standing pieces and walking figures.

### Sprite batch 11 — New Garden of Eden scene for Genesis, plus Jude and Revelation scenes
- The Eden lawn, stream, four rivers, wild waves, Patmos sea, gold street and river of life draw below standing pieces and walking figures.
### Sprite batch 12 — Exodus, Leviticus, Ruth, Job and Joel scenes
- The desert trail, manna ground, court floor, farm lane, dry stream, small stream and full stream draw below standing pieces and walking figures.
### Sprite batch 13 — Psalms, Isaiah and Ezekiel scenes with eleven new ground pieces
- Psalms now uses the shared draw order, so beds draw before flowers and small harps.
### Sprite batch 14 — Numbers, Deuteronomy, Joshua, Judges and 1 Samuel use five new scenes with eight ground pieces.
- These books no longer use the landmark swap. Judges also uses the scene without extra decorations.

### Stage 26 — Remove generated bays
- Supersedes notes 65–66 for bay reservations and flanks. All books use the same core and skirt. Scene water stays.
- Island.make chooses independent quarter turns for fishermen and sailors by checking cells along each boat leg, including the loop back. A blocked route uses townsfolk.
- IslandBackfill waits for layout version 2 and saved book positions. It moves decorations off water, all plots (including Library and forest) and the throne in saved ID order to distinct nearest open land cells. Only a successful save sets island.decorationsRepaired. Existing PlacedItem rows stay intact.
- iPhone 17 Simulator, full Bible, Debug. Mean fps / slowest second fps / worst frame ms before → after.
- Pan 48.9 / 30 / 159.1 → 49.2 / 33 / 66.6. Zoom 25.8 / 14 / 183.3 → 27.9 / 13 / 150.0.
- Zoom-out 43.2 / 21 / 206.5 → 41.6 / 19 / 250.0, repeat 43.6 / 21 / 266.7. Longer worst frames, cause unproven. No device measurement.

## Stage 42 — Checkpoint B (23 Dec 2026, uncommitted)

- Branch `stage-42-continue-reading`. Rome approved the iOS 26 widget extension, shared App Group, and explicit SwiftData `groupContainer: .none` on the default store. See L15. The schema and migration plan are unchanged. A Simulator upgrade over main kept both chapter reads and the journal entry.
- Only versioned WidgetSnapshot.json is shared. Its fields are the last 400 local reading days, the Library suggestion, the theme and seven dated verses. Unit tests and -uiTestStore use temporary files and skip widget reloads.
- The app debounces writes and flushes when backgrounded. Reset cancels pending work and deletes the file. The snapshot stays absent until a read after reset. App and widget use the same streak maths.
- The two widgets render four families. Timelines advance at local midnight. Links use Stage 42 A's app-root routes. Lock Screen content uses system colours. Palette uses ReaderTheme's display-adjusted Clay secondary.
- Rome moved the 366-reference list and tests from C1 to B. Text comes from the selected local or cached chapter, falling back to BSB (changed from ASV in the 42b fix, 23 Dec) with the actual translation label. REVIEW.md tracks content and permissions. No API keys, Bible files or network requests in the extension.
- Checkpoint C remains Siri and Shortcuts only. No device run, commit or merge.

## Stage 42 — Checkpoint C (23 Dec 2026, uncommitted)

- Siri and Shortcuts only. `AppIntents.swift` adds `ContinueReadingIntent`, `NewJournalEntryIntent` (both `supportedModes = .foreground`) and `PromisedLandShortcuts` (two phrases each, `book.fill` and `square.and.pencil`). No new UI, no Info.plist, entitlement or project setting changes.
- Intents only leave a route in `AppLinkInbox.shared`. The app root (`AppLinksModifier`) takes it on appear and on change and calls the same `router.open` as links and widgets, so open sheets close first, onboarding and the journal lock apply, and Continue resolves from current progress. The inbox is needed because Siri can run the intent before any window exists.
- Intents never read or speak journal or verse text. Before onboarding, a Siri route is dropped, like a link.
- Tests: `AppIntentsTests` (5). Full suite 756 passed, 0 failed (Stage 42 B: 751 cases).
- Not exercised: real Siri phrases, Action button, Shortcuts app, physical device.

## Stage 27 — Remove the shared forest
- Books and the Library keep their saved rows. The obsolete forest key is ignored until edit mode cleans up leftovers. The Library can use its earned size and the throne follows the remaining land.
- IslandBackfill uses island.decorationsRepaired.forestRemoved to check decorations once more. No migration, schema, cache version or placement rule changed.
- If every open cell is taken, the decoration stays saved where it is and the repair tries again at the next launch.

## Stage 28 — Growing Library
- The Library stands behind an open yard. Its footprint includes paving, so using the whole footprint for occlusion hid people on the path.
- Only isBehind uses the Library wall for the y edge, sharing the art’s front and reveal shift. The x edge and sorting depth stay unchanged.
- The ring test compares identical redraws with and without the highlight. Redrawing over baked ground alone changed pixels under the building.
- iPhone 17 Simulator Debug, isolated full Bible, PERF 3–8. Five alternating pairs per motion, HEAD → Stage 28 medians (mean fps / slowest fps / worst ms).
- Zoom out from 8× 38.3/16/210.8 → 35.8/18/212.3, cycle 30.7/11/216.7 → 31.7/12/183.3, pan 59.2/56/66.7 → 59.5/57/50.0.
- All passed the 3 fps and 20% limits. Library drawing unchanged. First-journey circle and bubble share half the diagonal plus 28 pt. Pre-glide zoom with final pan darkened the roof. Reporting settled zoom centred the light and limited dimming to 2.32%.
- Reset preserves placements. A saved hut at (−1, 2) touches the plaza, so no larger plot covering it can leave the required gap.
- Clean layout showed all six stages. The room appeared through opening clouds before reverting to the hut and growing again.
- Edit Cancel restored the original plot. Yard and behind-building checks remain incomplete.

### Sprite batch 15 — 2 Samuel, 1 Kings, 2 Kings, 1 Chronicles and 2 Chronicles use new scenes with gateRoad, kingsRoad1, kingsRoad2, kingsRoad3 and gatherSquare as ground pieces.
These five books no longer use the landmark swap. Ezra, Nehemiah and Esther still do.

### Sprite batch 16 — Ezra, Nehemiah, Esther, Proverbs and Ecclesiastes use new scenes with homeRoad1/2, royalGarden1-3, brightPath1-3 and seaStreams1/2 as ground pieces (Nehemiah reuses gatherSquare).
The first landmark swap table is gone. Only songofsongs, jeremiah, lamentations, daniel and hosea are left on the old swap (batchThree).

### Sprite batch 17 — Song of Songs, Jeremiah, Lamentations, Daniel and Hosea use new scenes.
The batchThree landmark swap is no longer used by any book. SceneLayout.events(at:) now breaks depth ties by slot (u + v, then chapter, then slot), so tied pieces keep one order between calls; before, Dictionary order could swap them and fail the generic layout test at random. No other piece moves.
iPhone 17 Simulator, full Bible, Debug: pan steady 60 fps (worst frame 16.8 ms); zoom 22–51 fps per second, worst frame 166.6 ms, in line with Stage 26. No device measurement.

## Stage 34 — Pinch moves the island; steadier reader-card UI tests
- The pinch is now UIKit's `UIPinchGestureRecognizer` (`IslandPinchGesture.swift`), because `MagnifyGesture` only gives where the pinch started. It runs alongside the SwiftUI drag and never takes its touches. It carries on with one finger left down and ends only when the last finger lifts or the system cancels it.
- The maths is `PinchPan` in `IslandCamera.swift`: `panKeeping` about where the fingers started, plus how far the point between them has moved. When the number of fingers changes, it restarts from the camera, the point and the recogniser's scale as they are then, so nothing jumps. One finger pans at a fixed zoom. The fingers' zoom before the rubber band carries over too, so a restart past a limit doesn't spring back. On release it eases back about the latest point. `-autoZoom` and `-autoZoomOut` go through the same `pinchChanged`.
- The drag still stands aside while `pinch` is set, so only one thing writes the camera. `pinched` clears when the pinch ends if no drag is under way: when the drag's finger lifted first, nothing else would clear it, and the next drag wouldn't pan. SwiftUI skips a cancelled drag's `onEnded`, so a new drag start while `touchDown` is still set now clears what it left behind.
- The reader-card UI tests use `passReaderCards()` (`ReaderCards.swift`). It waits until a card is hittable and its frame has stopped changing, taps it, then checks it's gone. The tip's × is 32 pt in from the card's top-right corner when XCTest reports the whole card as the button.
- Measured on the iPhone 17 Simulator, Debug, full Bible, PERF 6–20, before → after (mean fps / slowest second / worst ms): zoom 28.7/12/183.4 → 30.1/12/183.4 (3 runs each), pan 59.8/56/33.4 → 59.4/52/33.4 (2 runs each). No device measurement.
- A synthesized double-tap (`d`) on the Simulator doesn't zoom in the old build or the new one; the second tap never reaches the drag. Not changed here; check double-tap zoom on a phone.
## Stage 43 B — Journeys moved into JSON
- The 13 journeys now load from `Content/Journeys/<id>.json`, with byte-identical copies in the app as `Promised Land/Journeys/journey_<id>.json` (a plain `<id>.json` would clash with `Questions/ruth.json` in the flat bundle).
- `JourneyStore` (in CharacterJourneys.swift) decodes them once and uses `assertionFailure` if a file is missing, as `BookOverviewStore` does. `CharacterJourney`, `JourneyStopData`, `CharacterJourneys.all` and `journey(id:)` keep their names and shape.
- Sort rule stays in code (fewest chapters, then the file's `order`). Files were generated from `JourneysBaseline.json`, not retyped.
- New optional fields (biography, sources, stop date/context/scholarsDiffer/letter/sourceIDs) are empty and not shown yet.
- Tests: permanent `JourneyBaselineTests` (IDs, characterId, rarity, required set, celebrated safety); Stage 43 only `JourneyMoveStage43Tests` (stop IDs/order, ordered required list, exact text; Stages 45–46 may update these on purpose); `JourneyFileTests` (validation, byte-identical copies, gating).

## Stage 35 — No water band round the island
- `IslandPainter.drawTiles` no longer strokes the sea-level outline with a 30u pale `Earthy.shallow` band and a 9u `Earthy.foam` line. The foam was the cream half-circle beside the left (and right) corner, where it stuck out past the brown sides. `Earthy.shallow` is gone; `foam` stays for waves and sprites.
- Every island picture goes through `drawTiles` (home, edit, visited, share picture). Ground pictures are memory-only (`NSCache`), so no cache key change was needed. The tile-culling `reach` still allows for the old 30u; left alone as the brief asked.
- Guard: `ShoreTests` reads plain sea just below the front brown side and beside the left corner.

## Stage 36 — Tile builder roads
- `Island.build` plans roads with `PathPlanner` (the tile builder's `computePaths`): Library, starting square (`IslandPlacer.start`), then books by id; the throne gets none and roads go round it. Drawn as `pathPieces` (#DCD8CC, a third of a cell wide, one fill). The old `IslandRoads`, cream roads and cream patches are gone.
- Two steps not on the page: a join (a cut-off tile's road to the nearest cell beside a road) and a link (a boxed-in tile whose neighbours own all its entries gets a one-cell road, or shares a road end). Without them some growing islands left tiles roadless.
- Readers walk only Library roads with a tile at both ends; nobody walks a link. Roads are not saved yet (`storedPaths` unused).
- Full-Bible build ~83 ms vs ~70 ms before (Debug, Simulator); plan ~17 ms. Guards: `TileRoadTests`, `RoadDrawingTests`.
- Road ends: each cell's 3u stroke let a later lighter neighbour cover ~1.5u of a tile's edge, so a light strip showed between road and tile. `drawTiles` now refills the grass and sand cores (one unstroked fill per colour) before the roads. Guard: `RoadDrawingTests.roadEndsTouchTheTile`.

## Stage 37 — Psalm 1 starter tile
- The starter tile is movable; it stays 2×2 until Psalm 1 is checked, then becomes 3×3.
- New books always leave the starter's 3×3 area free; existing Psalms tiles stay where they are.
- Starter art and the approved sizes are unchanged.

## Stage 38 — Smooth zoom (fix round 2, 28 Dec 2026)
- Scene borrowing checks the borrowed picture's on-screen stretch directly, allows shrinking, caps enlargement at 2.5×, tries every available neighbour before direct fallback, and uses one plot rect covering every scene item, including rewards.
- Scene pictures are queued only when the target is not baked. Bounds are kept once per book, stage and span at `u = 1` and scaled for other units. Normal draw order remains cached by book and stage.
- Front scene redraw translates the person's view-space rect into item coordinates once and grows it by 1 point per side before filtering pieces. No art, placement, growth, zoom limits or saved data changed.
- Speed after this change has not been measured. No physical-device measurement.

### Stage 39 finish, round 2 — 29 Dec 2026
- Updated the scene canvas check for trimmed sprites and reduced drawing-test work while keeping its pixel limits.
- On iPhone 17 Simulator, all eight requested suites passed; the deliberate scene-anchor change made the drawing test fail and was restored.
- For 907 scene sprites, measured full bitmap storage was 356,646,912 bytes and trimmed storage was 139,027,956 bytes.
# Stage 40 — unused object images (29 Dec 2026)
- Removed 174 unused object image sets; kept obj_house and obj_tree. A test checks every scene event uses a code sprite.


### Stage 41 — unused code
- Removed unused screens, helpers and 23 early sprites; no saved-data or scene changes.
- All 910 remaining sprite pixel hashes matched the repeated baseline on iPhone 17 Simulator.
### Stage 42 sprite animations
- Pending growth stays held under launch clouds; editing skips a reveal.
- Scene and starter pieces use their own clocks. Combined beats animate the focus; Reduce Motion fades changed pieces in place. The Library keeps its original reveal.
- The full-precision answer sheet matched all 195 frames, 2,853 checks and 951 endpoints.
- DEBUG Play growth replays an existing tile without recording a read or marking growth seen.
- Sprite pictures and motion plans are prepared before the beat and yielded between sprites during the camera glide.
- Delayed iPhone 17 Simulator controls held 60 fps at rest. The growth hold and glide reproduced the stall without a beat. The hold disables baking, and Time Profiler sampled display work and cache rasterization. No renderer fix in this stage.
- Reviewed four contact sheets. All 17 UI tests passed. One unit test crashed in the full suite and passed alone.

### Stage 44 villagers
- Island villagers, travellers, carts and boats use the approved bundled sheets and their ground anchors.
- Route direction supplies the facing. A cache load refreshes still figures, and backgrounding clears both picture sizes.
- iPhone 17 Simulator close pan went from 26 fps / 66.7 ms to 24 fps / 83.3 ms at the extremes. Zoom went from 17 fps / 133.4 ms to 18 fps / 116.7 ms.
- The pan profile sampled more time redrawing foreground scenery than drawing figures. The isolated worst frame's cause is unconfirmed.
- Fix round 1 uses the displayed frame's bounds across both sheet sizes for foreground redraw, with medium interpolation for villagers.
- On the iPhone 17 Simulator in Debug, close-pan median was 59 → 48 → 59 fps. Foreground redraw measured 1.00 → 1.04 ms per frame after tightening the bounds, so the expected time saving was unconfirmed.
- Final close pan reached 25 fps at its slowest with a 50.1 ms worst frame. Zoom posted 49 fps median, 16 fps at its slowest and a 116.8 ms worst frame.
- Fix round 2 shows selected figures immediately with Reduce Motion, keeping their clocks still. Failed villager sheets use the other size until the cache is purged.

### Stage 45 characters, part 1
- Player and Journey pictures use the approved block-people script. The editor and Profile share its grass stand.
- The editor's facing is temporary. Preset previews show the player look, without Journey-only props.
- Island positioning and movement are deferred to part 2.

### Stage 45 characters, part 2
- Island player and Journey poses use the approved block size and ground point.
- The picture worker owns its JavaScript context. The Canvas only draws ready pictures.
- The picture size changes after zoom settles. The renderer drops pictures in the background.
- The player name tag follows the same panned ground point as the player.

### Stage 46 walking spaces, part 1
- Villagers on finished tiles play back the architect's loops (`TileWalks.swift`, `TileWalks/tile_walks.json`); villager i of a book walks loop i. Nothing searches for a path while the app runs.
- The file is read once. Each loop's lengths and pauses are added up once per book, loop and role, in tile fractions, and shared; a pose is a binary search. Villagers compare by which walk they use, not its points.
- Constant speed on loops (children 0.6 cells/s, others 0.36). Job holders alternate work and rest at stops; the harvester and baker carry after work until the next rest ends.
- A fisherman on open sea walks the shore walk for his turn, then rows the old boat legs (old pace and easing). He carries from the shore point until his first rest on land.
- Height lifts only the picture and its figureRect (height × 22/25.6 × u). The ground point used for depth stays unlifted, so who is in front of what doesn't change.
- Every routine's points are kept: the no-loops fallback (decision 6), `boatTurns` and the sailor still read them.
- Fix 1: the leg from the last boat point back to the shore point is rowed (boat picture, pace, easing); he steps out at the shore point. Before, he got out about 1.25 cells from land and walked home over the water. Guard: `VillagerWalkTests.rowsHome`.
