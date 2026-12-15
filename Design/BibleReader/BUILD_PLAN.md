# Bible Reader — Build Plan

Ten stages. Each stage is one branch and one merge, so any stage can be undone on its own.
Stage numbers continue from the app's earlier stages (last was 25).

## How every stage runs

1. **Rome** makes sure `main` is clean, then creates the stage branch from `main`
   (`git checkout main && git pull && git checkout -b stage-NN-name`).
2. **Rome** gives the agent the stage prompt from `Prompts/`.
3. **Agent** reads `AGENTS.md`, this folder (`README.md`, `DESIGN_SPEC.md`, this plan, the stage's
   screens and their `source/` files), then builds. Builds after each part. Reports back per
   `AGENTS.md` §9, including which mockup screens it matched and any differences.
4. **Rome** tests on the Simulator and his iPhone, asks for fixes on the same branch if needed.
5. **Rome** commits, merges into `main`, pushes. Only then does the next stage branch start.
6. If the design changes during a stage, Rome updates this folder (Claude exports the canvas)
   and commits it on the stage branch with the code.

## Stages

| # | Branch | What it delivers | Mockups |
|---|---|---|---|
| 26 | `stage-26-bible-text-formatting` | Importer keeps paragraphs, poetry, Psalm titles, Selah, Psalm 119 letters, Psalms Book I–V, supplied-word italics. ASV re-imported; **KJV and BSB** added built in. Loader and models read the new format. Existing reader keeps working. | `4-passage-formatting` (data only) |
| 27 | `stage-27-reader-look` | Theme tokens (Cream/Clay/Night), bundled fonts, the new reading screen: continuous scroll, top bar, chapter sheet, **Go to** (switch book and chapter in place, type a reference), Aa quick panel, translation chip, progress pill, focus mode, formatted passages, formatting choices, loading and offline states. | `PolishRead`, `PolishFocus`, `PolishQuick`, `PolishChapters`, `Jump`, all `Fmt*`, `Loading`, `Offline` |
| 28 | `stage-28-library-book-pages` | Library in the new look; a book opening page for all 66 books from `BookOverviews.json` (key verse in the selected translation); Genesis illustration with a placeholder for the rest; Welcome back. | `Library`, `Genesis`, `PolishResume` |
| 29 | `stage-29-finish-chapter` | New end of chapter: Hold to finish in the pill, 3 questions, missed answer, first-read celebration, hand-off to the island reveal, Next chapter. Gate rules unchanged. | `PolishEnd`, `Reflection`, `Missed`, `Complete` |
| 30 | `stage-30-rereads` | Reread counting (once per chapter per day), richness and crown progress (no volumes), Seed to Harvest tile colours everywhere, reread screens, book finished, character unlock hand-off. Starts with an investigation of how reads are stored today. | `ColorIdeas` (Seed to Harvest), `RereadBook`, `RereadReader`, `RereadEnd`, `BookDone`, `CharacterUnlock` |
| 31 | `stage-31-online-translations` | **ESV, NIV, NLT and CSB**, online, under free non-commercial terms: ESV through Crossway's ESV API, the other three through the existing API.Bible service. Formatted text in the new reader, the translation picker, offline fallback to ASV, saved-copy rules (API.Bible 30-day refresh; ESV at most 500 verses), copyright notices and the esv.org link. Reuses Prayerfully's working services. | `Translations`, `Offline`, `FmtSettings` |
| 32 | `stage-32-verse-actions` | Press-and-hold verse menu, Marker highlights with the theme rule, highlight picker with custom colours, copy, note, share card. New stored data (highlights) needs a new schema version and a migration test. | `VerseMenu`, `HlMarker`, `HlPicker`, `ShareCard` |
| 33 | `stage-33-search` | Reference jump and word search in Go to, in the reader's current translation (online search for ESV/NIV/NLT/CSB, ASV fallback offline), results, no results, first-time tips. | `Jump`, `SearchResults`, `SearchOffline`, `NoResults`, `FirstTips` |
| 34 | `stage-34-ipad` | **iPad support.** Turn iPad back on (`TARGETED_DEVICE_FAMILY = "1,2"`) with every orientation and Split View / Slide Over working, as App Store validation requires. iPad layouts for the island, reader, Library and book pages, sheets and celebrations, following the iPad mockups (drawn and approved by Rome before this stage). Check an App Store archive validates. Only with Rome's go-ahead (see AGENTS.md platform rule). | `screens/7-ipad/` (84 boards), DESIGN_SPEC §11 |
| 35 | `stage-35-polish` | **Done — 14 Dec 2026.** Checkpoints A–C implemented; Rome approved checkpoint B. Release archive passed; final suite 560/561 (known citation-corpus failure). Remaining device/audit limitations and island memory measurements are recorded in NOTES.md. Full pass on a real iPhone and iPad: all three themes on every screen, Dynamic Type, VoiceOver, Reduce Motion, speed on long chapters (Psalm 119), memory. Also: the island strip above reading pushed inside other sheets (journey map, Insight Card, profile journey); quiz quotes labelled WEB while reading ASV; bundle the prophet art once Tyler confirms. Reader: the counter settling to verse 1 when opening at a saved verse (e.g. John 3:6, also on main); reader text not following the phone's text size setting (Dynamic Type). Performance follow-ups (13 Dec): explain the large hitches in the Stage 34 traces (chapter open vs scroll stop vs profiling); move the reading position to its own UserDefaults suite so saves never wake the Library/Home @AppStorage views; confirm 120 Hz on a ProMotion iPhone and iPad; measure on a real iPad and iPhone 11/SE. Rome's 14 Dec list (DESIGN_SPEC §12): first line of a highlight sits higher than the rest (match `HlPolish`); Welcome back puts the saved verse in the middle of the screen (`PolishResume`), not the top; journeys open the reader as a pop-up instead of the full-screen reader, on iPad and iPhone. Fixes only. | All |

## Things Rome provides along the way

- Before stage 26: the KJV and BSB USFM zips from eBible.org in `Tools/BibleSources/` (the agent
  will say exactly which files if it can't download them).
- Before stage 27: Literata and Bricolage Grotesque `.ttf` files from fonts.google.com.
- Before stage 28: book illustrations as they're drawn (placeholder until then).
- Before stage 31: Promised Land's own API keys — a free ESV API key (api.esv.org) and a free API.Bible Starter app key with ESV not included and NIV, NLT, CSB selected — in `Secrets.xcconfig` (never committed).
- Before stage 34: approve the iPad mockups (portrait, landscape, Split View).
- Before monetizing: upgrade the translation licences (Crossway, Biblica, API.Bible Pro).

## Follow-ups after Stage 35 (14 Dec)

- Full-Bible island memory on a real iPhone: 10 min pan/zoom with `-memoryWarningEvery 120`, using the separate
  `com.Rome.PromisedLand.perf` app and `-seedAll` there only (never on the normal app). Check peaks level off.
- Test on an older/smaller iPhone (SE/11) and a real iPad.
- Quiz: ask Tyler about the 518 questions without verse references (QuestionCitationTests.entireCorpus).
- Prophet art: bundle once Tyler confirms.
- TestFlight: first upload; add Tyler as an internal tester.
- Before charging or ads: upgrade translation licences (Crossway, Biblica, API.Bible Pro).
