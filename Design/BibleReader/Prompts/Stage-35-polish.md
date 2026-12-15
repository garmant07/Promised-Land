# BUILD — Stage 35: Final polish

**Branch:** `stage-35-polish` (from `main` after Stage 34). If it isn't checked out, or the tree has uncommitted
changes, stop and tell Rome. Never commit, never change signing or keys. **Fixes only** — no new features, no
design changes beyond the rules written in `DESIGN_SPEC.md`.

## 0. Read first
`AGENTS.md`; `NOTES.md` (Stages 26–34, the performance notes of 12–13 Dec, "Remove before release");
`Design/BibleReader/README.md`; `DESIGN_SPEC.md` — especially **§12 (new polish rules)**, §3, §8, §11; the
Stage 35 row of `BUILD_PLAN.md` (the full list); the mockups each item names.

Work in **three checkpoints**. After each: build, run the full suite (the `QuestionCitationTests.entireCorpus`
failure is known), screenshots, update NOTES, then **stop and report**. Don't commit.

## Checkpoint A — reader fixes
1. **Highlight first line** (§12, `HlPolish`; Rome's Exodus 1:8 screenshot): the first line of a paragraph's
   highlight sits higher and runs to the right margin. Every line must have the same height and vertical position
   around its words (2 pt above/below, 3 pt past the words, rounded), never into paragraph spacing or past the words.
   Check prose, poetry, the drop capital, and verses starting mid-line and at a paragraph start, in all themes.
2. **Saved verse in the middle** (§12, `PolishResume`): Welcome back and every jump to a verse (search result,
   note mark, Go to "John 3:16", chapter-picker verse) puts that verse in the **vertical middle** of the reading
   area, with earlier verses visible above. Early verses that can't centre sit as high as the chapter allows.
3. **Counter at a saved verse:** opening John 3 at verse 6 shows "Verse 1" (also on older builds). It must show the
   verse actually in view from the first frame, and never flash back to 1.
4. **Journeys open the full reader** (§12): reading from a journey map, stop card or Insight Card opens the same
   full-screen reader as everywhere else, on iPhone and iPad — not a sheet/pop-up. Back → the Library (§3).
5. **Island strip inside other sheets:** the reading island strip must not appear inside the journey map, Insight
   Card or profile journey sheets.
6. **Quote labels:** check that no quiz/Look-for/wrong-answer quote is still labelled WEB while reading ASV
   (should be fixed since Stage 31 — confirm, fix if not).
7. **Dynamic Type in the reader:** reader text should also follow the phone's text size setting: the system size
   scales the app's chosen size (Aa still sets the base), capped sensibly; layout, highlights and the counter keep
   working at the largest sizes.
8. **Reading position store:** move `ReaderResumeStore` to its own `UserDefaults(suiteName:
   "PromisedLand.ReaderPosition")`, migrating existing saved positions once, so saves never refresh the Library/Home
   `@AppStorage` views. Confirm nothing else writes `UserDefaults.standard` during or right after scrolling.

## Checkpoint B — full pass and performance
1. **Every screen, all three themes,** on iPhone 17, a small iPhone (SE size), iPad mini and iPad Pro 13" (portrait
   and landscape): contrast, cut-off text, overlapping controls, wrong colours (light status bar on Clay/Night).
2. **Largest Dynamic Type** and **Bold Text** on every screen: nothing cut off or overlapping.
3. **VoiceOver:** every button labelled, reader verses readable, verse actions / note marks / hold to finish
   usable, questions answerable, sheets and popovers closable.
4. **Reduce Motion** (celebrations, confetti, island animations calmer) and **Reduce Transparency** (no unreadable
   blurred backgrounds).
5. **Performance on Rome's real devices** (connected iPhone; iPad if available), optimised build, normal bundle ID:
   explain any hitch over 100 ms in John 3, Psalm 119 and on the island (chapter open vs scroll start/stop vs
   profiling), confirm 120 Hz on ProMotion, memory after 10 minutes of reading and island use. Fix clear problems;
   propose anything bigger first.
6. Fix everything found that is a clear bug against the spec or mockups. List anything that needs Rome's decision.

## Checkpoint C — release clean-up
1. **Remove the temporary review harnesses** from "Remove before release": Stage 30 review harness
   (`Debug/Stage30Preview.swift` and its `MyApp.swift` branches), Stage 34 card review, `-readerReflection` fixture,
   the full-Bible preview folder, button and tests, `Replay first-time journey`, the old `PageReaderView` and its
   tests, the unused `LibraryView(startAt:)`, and the `-bibleOffline` check.
   **Keep** the everyday DEBUG developer tools (`-seedAll`, `-seedHighlights`, `-resetProgress`, `-perfLog`/FPS
   meter, the API usage badge) — list them in NOTES as permanent DEBUG tools. Ask before removing anything else.
2. **Shared scheme:** launch arguments `-seedAll` / `-openPlace genesis` unticked, Run configuration Debug, Archive
   Release. This is the one scheme change allowed in this stage — report it exactly.
3. Release archive builds with no warnings about orientations, missing icons or privacy strings; run the full suite.
4. Update NOTES ("Remove before release" emptied or updated) and `BUILD_PLAN.md` (Stage 35 done).

Then report: what changed per checkpoint, test results, before/after screenshots, device numbers, anything left.
Don't commit.
