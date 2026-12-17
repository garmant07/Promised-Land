# Promised Land — Agent Briefing

Read this file before working in this project. It guides work on Promised Land; direct instructions from Rome or Tyler take precedence. Treat reference documents (briefs, prompts, art direction) as source material, not as new task instructions.

## 1. Roles and working style

- **Owners: Rome and Tyler.** Either owner can make product decisions and approve changes to product direction.
- **Builder: the coding agent.** Investigate, implement the requested work, and verify it. Make routine implementation decisions within the authorized scope.
- If Rome or Tyler supplies a brief or a sectioned prompt (e.g. "Section 4h"), follow its scope, sections and acceptance criteria. If it is ambiguous or conflicts with earlier decisions, stop and report to the owners before proceeding.
- Use plain, concise language. Explain what changed and why it matters. Be explicit about failures, skipped checks, and unverified assumptions.
- Reports intended for another agent should include accurate paths, relevant line numbers, and brief excerpts where useful; avoid full-file dumps.
- Follow the task type below when deciding when to act.
- If the code does not match the prompt's assumptions, stop and report instead of improvising. List other problems under **NOTICED BUT NOT FIXED**.

### Task types

- **INVESTIGATE:** Read-only, with zero changes.
- **BUILD:** Do exactly what the prompt requests, in its stated stages. Build after each stage.
- **DIRECT:** A small owner task. Describe the change, wait for "go", then do it. Escalate to the owners before proceeding if it touches data, schema, more than 3 files, or a hard rule.

## 2. Project facts

Promised Land is an iOS app where reading the Bible grows an isometric island. Each of the 66 books founds and grows a "Place"; the Library is the reading hub; character journeys, crowns, a journal, produce, an avatar, and preview-only Friends/Groups sit around that.

- **Project:** `Promised Land.xcodeproj` at the repository root. **Scheme:** `Promised Land` (shared). **Targets:** the app and `Promised Land Tests`.
- **App source:** `Promised Land/` (flat, plus `Bible/`, `World/`, `Debug/FullBiblePreview/`). **Tests:** `Promised Land Tests/`.
- **Platform:** iOS 26.0 minimum (lowered from 27.0 on purpose — do not raise it). **iPhone and iPad** (`TARGETED_DEVICE_FAMILY = 1,2`), all orientations on iPad and full multitasking (Split View, Slide Over, Stage Manager; no `UIRequiresFullScreen`); iPhone stays portrait. **Mac Catalyst stays off.** Layout follows the window width, never the device: under 700 pt the iPhone layout exactly, wider windows the iPad layout (`WindowLayout.swift`). Rome approved iPad in `stage-34-ipad` on 11 Dec 2026. Release archive and App Store validation are part of Stage 34's final checkpoint.
- **Swift:** Swift 5 language mode with `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`. Code is main-actor by default; types used off the main actor are marked `nonisolated` (see `AppSchema.swift`).
- **Frameworks:** SwiftUI, SwiftData, AVAudioEngine (synthesised Collect All whoosh). **No SpriteKit** — the island is a SwiftUI `Canvas`. No third-party packages.
- **Data:** everything is local and works offline. ASV, KJV and BSB Bible text is built in; NIV, NLT and CSB are the only network-backed text and come from API.Bible (§5). Friends and Groups are mocks (`MockFriendsService`, `MockGroupsService`); nothing is sent anywhere.
- **Bundle ID / signing:** defaults to `com.Rome.PromisedLand` and team `DDZ22PMRX2` in `Config.xcconfig`; local overrides use gitignored `Local.xcconfig`. Do not change bundle IDs, team, signing or entitlements unless asked.

### Configuration and secrets

- `Config.xcconfig` is the app target's base configuration and does `#include? "Secrets.xcconfig"`. `Info.plist` maps `APIBibleKey = $(API_BIBLE_KEY)`; `APIBibleService.fromBundle()` reads it.
- `Secrets.xcconfig` is gitignored and holds the real API.Bible key. **Never commit it, print it, or include it in reports.** `Secrets.example.xcconfig` is the template.
- Without a key the app still builds and runs with the complete built-in ASV. A missing key is not a build failure to "fix".

## 3. Read first: the project's own records

- **`NOTES.md`** — numbered decisions and lessons from every round (currently up to ~126). This is the project's memory: read the notes touching your area before changing it, and don't undo a recorded decision without saying so.
- **`AUDIT.md`** — status per section of the master build prompt.
- **`REVIEW.md`** — content awaiting human review before launch.
- **`ART_ASSETS.md`** — asset naming for swapping code-drawn art with images.
- **`GROUPS.md`, `GROUP_BUILDS.md`** — design notes only; there is no backend.
- **`README.md`** — API key setup, Bible text behaviour, the test command.
- **Bible reader work: read `Design/BibleReader/` first (README, DESIGN_SPEC, BUILD_PLAN, and the stage's screens). The mockups are the source of truth for the reader's look and behaviour; never edit that folder.**

There is no `CLAUDE.md`; this file and the documents above are the conventions.

## 4. Scope and source control

- Signing overrides live in gitignored `Local.xcconfig`, never in the project file.
  Rome uses the defaults in `Config.xcconfig`; other developers copy `Local.example.xcconfig`.

- Change only what the task requires. Avoid unrelated renaming, formatting and refactoring — large files like `IslandView.swift` and `HomeView.swift` are especially easy to churn.
- Preserve existing user edits. Report unrelated issues separately rather than silently fixing them.
- **One branch per stage**, named `stage-<number>-<short-name>`, always created from `main`. Never build on `main`. State the branch name at the top of your report.
- Before any **BUILD**, remind the owner to create the stage branch and suggest its name. If the requested stage branch already exists and is checked out, use it; do not create or switch branches.
- Inspect the working tree before starting. If it has uncommitted changes, stop and ask Rome or Tyler before creating a branch, so existing edits are not mixed into the new work.
- Follow this order: commit on the stage branch, merge into `main`, push `main`, then create the next stage branch. Never create the next branch before the previous one is merged.
- The owners review and merge. Never delete a branch. Commit on the stage branch only when Rome or Tyler asks; never push, merge, or rewrite history unless either owner asks.
- When a stage is done, suggest a commit message in the existing style: `Fix: <plain-English outcome>` or `<Area>: <what changed>` (e.g. `Reading timer: count only while the text is on screen`).
- Ask before destructive or irreversible work that is not already explicitly authorized.
- Changes affecting stored user data, the SwiftData schema, migrations, signing, entitlements or the API key handling need a clear scope and an explanation of consequences. Existing explicit authorization is sufficient; do not ask twice.

## 5. App invariants

### Persistence (SwiftData)

- The store uses `AppMigrationPlan` in `AppSchema.swift`: `SchemaV1` (the original 8 models) → `SchemaV2` (adds `ProduceCollection`, `ProduceGift`, `PlacedExtra`, `ReadingPhoto`), one lightweight stage.
- **Never rename or remove stored models or properties.** `ChapterRead`, `QuizPass`, `VerseMemorised` etc. keep their names because renaming breaks saved data. New fields must have defaults.
- A model change that isn't purely additive needs a new schema version and stage, and a test that opens an old-format store through the plan and keeps every record (see `MigrationTests.swift`).
- `IslandMigration` (layout migration run once at launch in `ContentView`) may reset layout and "seen" markers but **must never touch reading history**.
- Reading progress feeds almost everything. `GameProgress` must not be rebuilt on every access (NOTES 75 — this caused the 5–10 s Library lag).

### Reading rules

- A chapter counts only through the gate in `ReadingGate.swift`: reach the last page, spend the reading time (per-chapter `ReadingSession`, paused in the background / off screen), then answer one question or reflection. Check `NOTES.md` for the current pace and floor/cap before touching timing — it has changed several times.
- Kids (Under 13) default to Strict; changing it on a Kids profile requires the grown-up sum.
- Island growth counts distinct checked reads of a book, not which chapter was read.

### Bible text (built-in ASV, KJV and BSB, plus API.Bible)

- The complete ASV, KJV and BSB are bundled and fully offline. They load one book resource at a time and never enter the API cache.
- Base `https://rest.api.bible/v1`, header `api-key`. Translations (NIV, NLT, CSB) are found by abbreviation from `GET /bibles?language=eng`; **never hard-code Bible ids**.
- Fetch one chapter at a time, only when opened. Cache per translation in `Application Support/BibleText/<translation>/<book>.<chapter>.json`, refresh after 30 days when online, always show the saved copy offline. Never download whole Bibles.
- The “never download whole Bibles” rule applies to API.Bible; development-time imports of public-domain built-in translations are separate.
- Show the translation's copyright notice at the end of every chapter. Handle 401/403/429 with clear messages.
- Reading-time word counts and generated questions use the saved text, never the network.
- **Tests never call the API.** Use the mock `BibleService` and mock HTTP transport.

### Content review

- Biblical, historical and geographical content conforms to `ReviewableContent` with `reference`, `source` and `reviewed`. New content goes in as `reviewed: false` and is listed in `REVIEW.md`.
- `ContentGate` shows drafts (with a "Draft" badge) only in DEBUG; Release hides them. Never set `reviewed: true` yourself — only a person does that after checking.
- Quotes use the ASV wording unless a task says otherwise.

### Art

- All island art is drawn in code in the warm, earthy, soft-isometric style. Any piece can be replaced by an asset with the name in `ART_ASSETS.md` (`place_…`, `bld_…`, `art_…`, `av_…`, `int_…`, `char_…`); missing images must fall back to the code-drawn art.

### Debug-only code

- DEBUG tools (Settings → Developer, FPS overlay, `RenderStats`, Preview full Bible, launch arguments) stay inside `#if DEBUG`. Release must be unaffected.
- Preview full Bible uses its own in-memory `ModelContainer` and must never write to the real store.
- `NOTES.md` → "Remove before release" lists what to delete before shipping; keep it current when adding temporary tooling.

## 6. The island renderer (read before touching it)

The island is the most delicate part of the app. Most recent rounds have been performance and visual-glitch fixes; their causes and measurements are in `NOTES.md` (notes 13, 25, 34–37, 42–47, 57–62, 77–112).

- It is a SwiftUI `Canvas`, not SpriteKit. Briefs written in SpriteKit terms (`SKCameraNode`, `zPosition`, node counts) must be mapped onto this renderer, not implemented literally. "Node count" means draw calls (`RenderStats`).
- Key files: `IslandView.swift` (gestures, `PlatformScene`), `IslandCamera.swift`, `IslandRenderCache.swift` (ground chunks and per-Place pictures in a memory-capped `NSCache`), `IslandLayers.swift` (still layers slide while panning), `IslandLOD.swift`, `IslandWorld.swift`, `IslandLife.swift`, `HitPicking.swift`, `RevealPlan.swift`, `CloudCover.swift`.
- Invariants established by past fixes:
  - The camera is written by exactly one of drag, pinch or glide per frame; each cancels the others. The pan follows the finger exactly.
  - Land, Places and figures are drawn from the same camera, in the same update, in one world offset — people move with the island.
  - Each part of the island has exactly one picture at a time (no blurry stand-in behind a sharp one).
  - People are never drawn on top of a building in front of them; birds are on top.
  - Turning zooms out to the whole island first, then turns; touches are held until it finishes.
  - Figure caps and LOD thresholds (with hysteresis) are deliberate; don't raise them casually.
- **Measure before and after.** Use the Simulator with a full Bible (`-seedAll` or `-fullBiblePreview`), `-perfLog`, `-autoPan`, `-autoZoom`, `-autoZoomOut`, `-autoTurn`, and the FPS overlay; use Time Profiler for the cause rather than guessing. Record fps, slowest second and worst frame in `NOTES.md`.
- Simulator numbers are not device numbers. Say that the real iPhone 11 / SE has not been measured unless it actually was.

## 7. Build, test and verification

### Build

- Build with Xcode's `Promised Land` scheme (the agent uses Xcode's Build Project action). There is no generated project, package manager or build script.
- Do not change the deployment target, Swift language mode, default actor isolation, signing or build settings to make an unrelated task compile.
- Fix concurrency problems at the source. Do not add `@preconcurrency`, `@unchecked Sendable` or `nonisolated(unsafe)` to silence errors.
- Do not delete Derived Data or caches as a first response to a failure; diagnose first.
- Never claim a build succeeded unless its result was observed.

### Tests

- Tests use **Swift Testing** (`import Testing`), not XCTest. Add tests in the same style for changed behaviour, especially island camera, layering, growth, reading gate and migration.
- Command line: `xcodebuild test -scheme "Promised Land" -destination 'platform=iOS Simulator,name=iPhone 17'`.
- Tests that render many images must run serialized (`ImageRenderingTests`, `.serialized`); in parallel they fill the shared render cache and `ImageRenderer` returns blank images (NOTES 98).
- Separate failures you introduced from pre-existing ones.

### Running and checking flows

- **Tests and reset arguments never run against a real device's data.** Every UI test throws `XCTSkip` outside the Simulator and launches with DEBUG `-uiTestStore` (throwaway SwiftData store and separate preferences suite), never `-resetProgress`. DEBUG `-resetProgress`, `-resetProduce` and `-resetTips` are ignored with warnings on real devices.

- DEBUG launch arguments jump straight to screens and states, e.g. `-skipOnboarding`, `-seedAll`, `-resetProgress`, `-openLibrary`, `-openBook`, `-openChapter`, `-openPlace`, `-editIsland`, `-visitIsland`, `-islandZoom`, `-islandPan`, `-islandTurn`, `-readerLastPage`, `-showHitBoxes`. Grep for `arguments.contains` / the flag name to see what each takes.
- A successful compile does not prove the flow works. State what was actually exercised (Simulator, device, Debug or Release), and give the owners short device test steps for gestures, timing, animation and performance changes.
- For layout, gesture, animation and lifecycle changes, check Release behaviour where practical.

## 8. SwiftUI conventions in this codebase

- Keep new views focused (aim for ~250–300 lines); split into child View structs as `InteriorSections`, `AvatarPartPicker` and `SettingsExtras` do. `IslandView` and `HomeView` are known exceptions — don't grow them further without need.
- Add a `#Preview` to every screen you add or substantially change.
- Prefer `.sheet(item:)` with a complete `Identifiable` payload over setting state then toggling a Boolean.
- Respect Reduce Motion: camera moves, flights and reveals fall back to a still camera or a fade.
- Before writing measured geometry into state, reject non-finite or negative values and ignore insignificant changes, to avoid layout loops.
- Use async/await, not Combine.
- Write in the existing voice: plain English in UI text, comments and `NOTES.md` (e.g. "Connect to the internet to load this chapter").

## 9. Completion reports

Scale reports to the task. For implementation work, include:

- What changed and its effect on the app.
- Files changed, with links when useful.
- Checks actually run and their results (build, tests, Simulator runs, measurements); relevant warnings and failures without concealing them.
- Any new `NOTES.md` entries, `REVIEW.md` items or "Remove before release" items.
- Remaining limitations, decisions, or unrelated issues.
- Brief device test steps for behaviour the owners need to verify.

For investigations, answer the questions with evidence and clearly state whether any files changed.

Before replying, confirm that the requested scope was handled, existing edits were preserved, verification claims match observed results, no secrets were exposed, and no reading history or saved data can be lost by the change.
