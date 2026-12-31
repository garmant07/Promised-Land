# Lessons

Mistakes already made in Promised Land, and how not to make them again.

- **Agents:** read "Every stage" and the sections your task touches before you start.
- **Adding one:** follow `AGENTS.md` §10. One problem per entry, up to 6 lines, plain words. Keep this file under 200 lines: merge or remove entries that a test now covers.
- **Guard** says what stops it happening again. "Words only" means nothing does yet, so if it repeats, build a guard.

## Every stage

### L1. Xcode switches back to Rome's iPhone by itself
- **What happened:** a test run started on the real phone and may have cleared its progress (it held only test data). The destination was wrong again in two later rounds.
- **Do this:** check the destination immediately before every build and test run.
- **Guard:** partly built. UI tests skip on real devices, and reset arguments are ignored there. Nothing stops the switch itself. **Repeated.**
- **Source:** NOTES, Stage 40 A and B, Stage 41 B, Stage 43 fix report (caught before running)

### L2. The rules file can be out of date
- **What happened:** the Stage 41b prompt asked to keep the Kids "Strict" rules, which had been removed long before. `AGENTS.md` still described them. Fixed Bible ids were also reported as a rule break when Rome had chosen them.
- **Do this:** check a rule against the code before building on it. If they disagree, search NOTES for the latest decision, then stop and ask.
- **Guard:** Compound question 4 (`AGENTS.md` §10).
- **Source:** NOTES 118, 155, Stage 41b A

### L3. There are no known failing tests, so keep it that way
- **What happened:** one question-count test (`QuestionCitationTests.entireCorpus`) failed from about Stage 30 until Tyler updated its numbers on 22 Dec 2026 to match the imported questions. Until then, every report had to explain it away.
- **Do this:** treat any failing test as new. Older NOTES and prompts, including Stage 42, still call that one "expected"; it isn't any more.
- **Guard:** if a test can't be fixed in its stage, list it here with a reason. Otherwise it blocks the stage.
- **Source:** commit 205b523

### L4. Verify the visible result and report flaky runs
- **What happened:** the hold-menu Copy test and the reader-note "Back to Library" test each failed in a full run, then passed when run alone.
- **Do this:** report both results. Wait for a sheet or card to stop moving before the next tap; don't add fixed delays. To tell a branch regression from an old flake, run the test five times on `main` and on the branch (Stage 42: Copy failed 1 of 5 on `main` too, so it was timing, not the branch). The Copy test now waits on real state and checks the clipboard through the `copied-verse-text` marker.
- **Stage 43:** The first check missed Jonah’s welcome. Home saves the ID before presenting the sheet. Observe the welcome, dismiss it, then check it stays gone after relaunch.
- **Guard:** for the reader's opening cards, `passReaderCards()` (`ReaderCards.swift`) waits until each card settles, then checks it closed. A card that never appears is still skipped silently. Copy and Back wait for UI state. The welcome still needs a manual check. Other sheets: words only.
- **Source:** NOTES, Stage 34, Stage 40 A, Stage 41 B, Stage 42 A, Stage 42 fix report, Stage 43 B and fix reports

## Tests

### L5. Keep the ModelContainer alive for the whole test
- **What happened:** a `ModelContext` outlived its `ModelContainer`. That crashed the test runner and took unrelated tests down with it. Written down in Stage 39, repeated in Stage 41.
- **Do this:** hold the container with `withExtendedLifetime` until the test ends.
- **Stage 45:** happened again in `ReadingCheckTests.markLatestChecked`, from a delayed widget refresh.
- **Guard:** words only. A shared test helper that owns the container would fix it for good. **Repeated.**
- **Source:** NOTES, Stage 39 A, Stage 41 B

### L6. Old-version migration tests must use the old models
- **What happened:** a V5 test used today's `JournalEntry` name. When that name moved to V7, the test crashed the runner.
- **Do this:** in a migration test, write the version out: `SchemaV5.JournalEntry`, never `JournalEntry`.
- **Guard:** the V5 test is fixed; new ones rely on this rule.
- **Source:** NOTES, Stage 40 A

### L7. Opening a link in a UI test can restart the app
- **What happened:** `XCUIApplication.open` started a clean copy of the app, which wiped the in-memory test store. It looked like a lost draft.
- **Do this:** use it for cold-start links. For a link into the running app, use `XCUIDevice.shared.system.open`.
- **Guard:** the Stage 42 link tests show both.
- **Source:** NOTES, Stage 42 A

### L18. Set fixed positions when a test needs a free or exact spot
- **What happened:** after forest removal, Ezra occupied the spot that `EditGapTests.snug()` assumed was free on a generated 40-book island.
- **Do this:** place only the books the test needs at fixed coordinates and check their positions.
- **Guard:** `snug()` now fixes Jonah and Ruth side by side and checks both positions and conflicts.
- **Source:** Stage 27 build and 13:29 fix reports

## Screens and gestures

### L8. Saving layout measurements during the first layout breaks scroll jumps
- **What happened:** hiding a heading based on its measured position stopped the reader jumping to the saved verse. The counter said verse 6 while the page sat at the top. The cause is likely, not proven.
- **Do this:** keep measurements out of the reader view's own state, and retest opening a saved verse after any reader layout change.
- **Guard:** words only for the jump itself.
- **Source:** NOTES, Stage 35 B

### L9. A custom drag blocks the system swipe actions
- **What happened:** a SwiftUI `DragGesture`, added only for haptics, stopped Pin / Move / Delete from opening.
- **Do this:** never add a `DragGesture` to a List row. Watch touches with something that can't claim them.
- **Guard:** the journal UI test does a real swipe.
- **Source:** NOTES, Stage 41 A

### L10. System dialogs may leave out Cancel
- **What happened:** the reset confirmation showed no Cancel button, on the one dialog that most needs it.
- **Do this:** for anything destructive, use an `alert` with an explicit Cancel, and check it on iPhone and iPad.
- **Guard:** words only.
- **Source:** NOTES, Stage 41b B

### L11. Opening something from outside must first close what's open
- **What happened:** a Spotlight result couldn't open its entry while another sheet was up.
- **Do this:** send every outside entry point (links, Spotlight, widgets, Siri) through the app-root route in `AppLinks.swift`. It closes the open sheet, waits, then opens. The journal lock still applies.
- **Guard:** a Stage 42 UI test opens a link over the journal editor and checks the draft is kept.
- **Source:** NOTES, Stage 41 B, Stage 42 A

### L20. A cancelled drag never calls onEnded
- **What happened:** when the system cancels a SwiftUI drag (Control Centre, a call), `onEnded` doesn't run. Stage 34 needed three rounds: the next building jumped to the first one's spot (HomeView's `dragBase`), then a tap after a cancelled pan was ignored (`isPanning`).
- **Do this:** anything a touch sets, in this view or its parent, must also be cleared on cancel. In the island, add it to `dragCancelled()`, which a `@GestureState` reset calls straight away.
- **Guard:** words only. The Simulator can't cancel a held touch; check on an iPhone with Control Centre.
- **Source:** Stage 34 review and fix reports

## Speed and the island

### L12. Don't recalculate progress every time a view asks for it
- **What happened:** the Library took 5–10 seconds to open because reading progress was rebuilt on every read.
- **Do this:** use the shared `GameProgressCache`. Never walk all the stored reads from a view.
- **Guard:** progress cache tests.
- **Source:** NOTES 75

### L13. Find the cause of a slow or glitchy island before changing it
- **What happened:** one speed-up made the island vanish while zooming out, which then needed its own fix round.
- **Do this:** reproduce, measure, change one thing, measure again. Simulator numbers are not iPhone numbers.
- **Guard:** the zoom-out, pan and layering tests. Run all of them after any renderer change.
- **Source:** NOTES 93, 104

### L17. Check saved decorations with the same rule used to place them
- **What happened:** review caught decorations hidden under the Library and throne. The repair trusted a conflict list that omitted both, and the original tests missed them too.
- **Do this:** use `isOpenLand` both to decide which decorations must move and to choose their new tiles.
- **Guard:** `ReadPlacementTests.repairLibrary` and `repairThrone` failed before the fix and passed afterward.
- **Source:** Stage 26 bay generation review and fix reports

### L19. Sorting values from a Dictionary needs a full tie-break
- **What happened:** `SceneLayout.events(at:)` sorted Dictionary values by depth and chapter only. Pieces at the same depth came out in a different order between runs, and the generic layout test failed at random. It passed 3 reruns, which hid the cause (L4).
- **Do this:** when sorting Dictionary or Set values, end the sort key with something unique (here, the slot).
- **Guard:** `tiedPiecesKeepSlotOrder`. `drawReveal` still reads a Dictionary; that is planned for the growth animation stage.
- **Source:** Stage 33 build, fix and review reports

### L21. Wait until the island is visible before marking growth seen
- **What happened:** growth started behind the reader when the clouds cleared, so closing the reader showed the finished island.
- **Do this:** check what is covering the island before starting growth. Keep the old stages held and mark growth seen only when it can be shown.
- **Guard:** `GrowthHoldingTests.growthWaitsForUncoveredIsland` checks the decision used before writing seen values.
- **Source:** Stage 42 sprite animations review and fix reports

## Bible text

### L14. Saved chapters can be incomplete even when every verse number is there
- **What happened:** copying a Psalm verse gave only its first line. A saved chapter missing its second poetry lines reproduced it. Rome's own saved copy was never inspected.
- **Do this:** test Copy, Share, Note and highlights on a verse that spans several lines (Psalm 6:1), not only on prose.
- **Guard:** a cache test and a UI test on Psalm 6:1.
- **Source:** NOTES, Stage 39 B

### L15. Adding an App Group moves SwiftData's default store; always set groupContainer: .none.
- **What happened:** Stage 42 caught the default automatic group selection before the widget entitlement shipped.
- **Do this:** keep the app database private. Share only the widget snapshot.
- **Guard:** `WidgetTests.actualStoreIsPrivate` asserts the live store is outside the group and inside Application Support. Also do a Simulator upgrade over a populated pre-widget install (done in Stage 42 C; kept chapters and a journal entry). Tyler's bundle ID gets its own group, so each machine must check Signing.
- **Source:** Stage 42 B, SwiftData ModelConfiguration.GroupContainer

### L16. Remove a comparison worktree when you're done
- **What happened:** Stage 42 made `/tmp/pl-main` to compare tests on `main`. It held `main` open, so Rome's `git checkout main` failed and the merge silently didn't happen.
- **Do this:** after comparing, run `git worktree remove --force /tmp/pl-main` and say so in the report. Never leave a worktree on `main`.
- **Guard:** words only. The Stage 42 review ran `git worktree list` and found it clean, so REVIEW should always run it. A hook would be the real guard.
- **Source:** Stage 42 merge, 23 Dec 2026
