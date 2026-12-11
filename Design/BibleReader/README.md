# Bible Reader Design — read this before building any part of the reader

This folder is the **source of truth** for the new Promised Land Bible reader. Every screen,
colour, size and behaviour the coding agent builds for the reader must match these mockups.

## Rules for the coding agent

1. **Read this folder before every reader task.** Read `README.md`, `DESIGN_SPEC.md`, `BUILD_PLAN.md`
   and the screen images for the stage you are building. Open each image; don't guess from file names.
2. **Images show the look; the source files hold the exact numbers.** Each image in `screens/` has
   a matching file in `source/` with the same name (`PolishRead.png` ↔ `source/PolishRead.dc.html`).
   Open the source file for exact colours (hex), font sizes, corner radii, spacing and copy. The
   `{{...}}` parts and the `class Component` script at the bottom are the mockup's live logic (what
   changes when you tap) — use them to understand behaviour, not as code to port.
3. **Every screen comes in three themes: Cream, Clay and Night.** File names: `Name.png` is Cream,
   `Name-Clay.png` and `Name-Night.png` are the others. Build all three from one set of theme tokens
   (`DESIGN_SPEC.md` §1), never three separate views.
4. **Copy text exactly** as it appears in the mockups unless a prompt says otherwise.
5. **If the mockups and the code disagree, or a mockup is unclear, stop and report.** Don't invent
   a design. List small differences you chose to accept under **NOTICED BUT NOT FIXED**.
6. **`screens/old-drafts-do-not-build/` are rejected drafts.** Never build from them.
7. **Do not edit anything in this folder.** Rome updates it from the design canvas whenever the
   design changes. If a stage needs a design change, say so in your report.
8. **The previous Prayerfully reader** in `PromisedLand-BibleReader/` is the code foundation to
   borrow from (scrolling, verse selection, highlight storage, rendering cache). The **look** comes
   only from this folder.

## What's here

| Path | What it is |
|---|---|
| `DESIGN_SPEC.md` | Theme colours, fonts, highlight colours, Seed to Harvest colours, and the rules behind each screen |
| `BUILD_PLAN.md` | The build split into stages, one branch each |
| `Prompts/` | The exact prompt for each stage, added as each stage starts |
| `screens/` | A picture of every mockup screen, grouped like the design canvas |
| `source/` | The mockup source for every screen (exact numbers), plus `canvas.json` (layout and titles) |
| `../../Content/BookOverviews.json` | The 66 book overviews shown on each book's opening page |

Design canvas (live, Rome's account): https://claude.ai/artifact/J71e7LAL4wWP2tH5ekmGgV
Pictures were rendered from it on 26 November 2026. Fonts in the pictures are Literata (Bible text)
and Bricolage Grotesque (everything else).

## Screen index

### 1 · Reading flow  (`screens/1-reading-flow/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `Library.png` | 1 · Library (tap Read on the island) · Cream |  |
| `Genesis.png` | 2 · Genesis opening page · Cream | yes |
| `PolishRead.png` | 3 · Reading · everything one tap away · Cream |  |
| `PolishFocus.png` | 4 · Focus · controls tucked away · Cream |  |
| `PolishResume.png` | 5 · Welcome back · right where you left · Cream |  |
| `PolishQuick.png` | 6 · Aa quick panel · live preview · Cream | yes |
| `PolishChapters.png` | 7 · Tap the title · switch chapter · Cream |  |
| `PolishEnd.png` | 8 · End of chapter · finish in the same bar · Cream |  |
| `Reflection.png` | 9 · Chapter question · Cream |  |
| `Missed.png` | 10 · Missed answer · Cream |  |
| `Complete.png` | 11 · Chapter read · first time · Cream |  |
| `BookStarted.png` | 12 · Book page · started, shared illustration (Exodus) · Cream |  |
| `BookPsalms.png` | 13 · Book page · full length, five parts (Psalms) · Cream |  |
| `BookStarted-Clay.png`, `BookStarted-Night.png`, `BookPsalms-Clay.png`, `BookPsalms-Night.png` | the same in Clay and Night |  |
| `LibraryFull.png`, `LibraryFull-Clay.png`, `LibraryFull-Night.png` | 14 · Library · full length, everything on it |  |
| `BookShort.png`, `BookShort-Clay.png`, `BookShort-Night.png` | 15 · Book page · short, until its overview is reviewed (Release) |  |
| `ReflectWrite.png`, `ReflectWrite-Clay.png`, `ReflectWrite-Night.png` | 16 · Written reflection, for chapters without questions yet |  |
| `RereadToday.png`, `RereadToday-Clay.png`, `RereadToday-Night.png` | 6 · Reread again the same day (counts once a day) — in `screens/2-milestones-and-rereading/` |  |
| `Library-Clay.png` | 1 · Library (tap Read on the island) · Clay |  |
| `Genesis-Clay.png` | 2 · Genesis opening page · Clay | yes |
| `PolishRead-Clay.png` | 3 · Reading · everything one tap away · Clay |  |
| `PolishFocus-Clay.png` | 4 · Focus · controls tucked away · Clay |  |
| `PolishResume-Clay.png` | 5 · Welcome back · right where you left · Clay |  |
| `PolishQuick-Clay.png` | 6 · Aa quick panel · live preview · Clay | yes |
| `PolishChapters-Clay.png` | 7 · Tap the title · switch chapter · Clay |  |
| `PolishEnd-Clay.png` | 8 · End of chapter · finish in the same bar · Clay |  |
| `Reflection-Clay.png` | 9 · Chapter question · Clay |  |
| `Missed-Clay.png` | 10 · Missed answer · Clay |  |
| `Complete-Clay.png` | 11 · Chapter read · first time · Clay |  |
| `Library-Night.png` | 1 · Library (tap Read on the island) · Night |  |
| `Genesis-Night.png` | 2 · Genesis opening page · Night | yes |
| `PolishRead-Night.png` | 3 · Reading · everything one tap away · Night |  |
| `PolishFocus-Night.png` | 4 · Focus · controls tucked away · Night |  |
| `PolishResume-Night.png` | 5 · Welcome back · right where you left · Night |  |
| `PolishQuick-Night.png` | 6 · Aa quick panel · live preview · Night | yes |
| `PolishChapters-Night.png` | 7 · Tap the title · switch chapter · Night |  |
| `PolishEnd-Night.png` | 8 · End of chapter · finish in the same bar · Night |  |
| `Reflection-Night.png` | 9 · Chapter question · Night |  |
| `Missed-Night.png` | 10 · Missed answer · Night |  |
| `Complete-Night.png` | 11 · Chapter read · first time · Night |  |

### 2 · Milestones and rereading  (`screens/2-milestones-and-rereading/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `CharacterUnlock.png` | 1 · A character joins your island · Cream |  |
| `BookDone.png` | 2 · Book finished · Cream |  |
| `RereadBook.png` | 3 · Genesis page, rereading · Cream |  |
| `RereadReader.png` | 4 · Reader, 3rd time through · Cream |  |
| `RereadEnd.png` | 5 · Chapter grows a level · Cream |  |
| `CharacterUnlock-Clay.png` | 1 · A character joins your island · Clay |  |
| `BookDone-Clay.png` | 2 · Book finished · Clay |  |
| `RereadBook-Clay.png` | 3 · Genesis page, rereading · Clay |  |
| `RereadReader-Clay.png` | 4 · Reader, 3rd time through · Clay |  |
| `RereadEnd-Clay.png` | 5 · Chapter grows a level · Clay |  |
| `CharacterUnlock-Night.png` | 1 · A character joins your island · Night |  |
| `BookDone-Night.png` | 2 · Book finished · Night |  |
| `RereadBook-Night.png` | 3 · Genesis page, rereading · Night |  |
| `RereadReader-Night.png` | 4 · Reader, 3rd time through · Night |  |
| `RereadEnd-Night.png` | 5 · Chapter grows a level · Night |  |

### 3 · Find, share and help  (`screens/3-find-share-help/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `Jump.png` | 1 · Search and jump · Seed to Harvest colours · Cream |  |
| `SearchResults.png` | 2 · Search results · Cream |  |
| `SearchOffline.png` | Search offline · ESV falls back to built-in ASV · Cream |  |
| `SearchESV.png` | Search results in ESV · capped at 100, notice and esv.org link · Cream |  |
| `NoResults.png` | 3 · No search results · Cream |  |
| `VerseMenu.png` | 4 · Press and hold a verse · highlight · Cream | yes |
| `ShareCard.png` | 5 · Share a verse card · Cream | yes |
| `FirstTips.png` | 6 · First time in the reader · Cream |  |
| `Loading.png` | 7 · Chapter loading · Cream |  |
| `Offline.png` | 8 · Offline, using the built-in ASV · Cream |  |
| `Translations.png` | 9 · Choose a translation · built in and online · Cream |  |
| `Jump-Clay.png` | 1 · Search and jump · Seed to Harvest colours · Clay |  |
| `SearchResults-Clay.png` | 2 · Search results · Clay |  |
| `SearchOffline-Clay.png` | Search offline · ESV falls back to built-in ASV · Clay |  |
| `SearchESV-Clay.png` | Search results in ESV · capped at 100, notice and esv.org link · Clay |  |
| `NoResults-Clay.png` | 3 · No search results · Clay |  |
| `VerseMenu-Clay.png` | 4 · Press and hold a verse · highlight · Clay | yes |
| `ShareCard-Clay.png` | 5 · Share a verse card · Clay | yes |
| `FirstTips-Clay.png` | 6 · First time in the reader · Clay |  |
| `Loading-Clay.png` | 7 · Chapter loading · Clay |  |
| `Offline-Clay.png` | 8 · Offline, using the built-in ASV · Clay |  |
| `Translations-Clay.png` | 9 · Choose a translation · built in and online · Clay |  |
| `Jump-Night.png` | 1 · Search and jump · Seed to Harvest colours · Night |  |
| `SearchResults-Night.png` | 2 · Search results · Night |  |
| `SearchOffline-Night.png` | Search offline · ESV falls back to built-in ASV · Night |  |
| `SearchESV-Night.png` | Search results in ESV · capped at 100, notice and esv.org link · Night |  |
| `NoResults-Night.png` | 3 · No search results · Night |  |
| `VerseMenu-Night.png` | 4 · Press and hold a verse · highlight · Night | yes |
| `ShareCard-Night.png` | 5 · Share a verse card · Night | yes |
| `FirstTips-Night.png` | 6 · First time in the reader · Night |  |
| `Loading-Night.png` | 7 · Chapter loading · Night |  |
| `Offline-Night.png` | 8 · Offline, using the built-in ASV · Night |  |
| `Translations-Night.png` | 9 · Choose a translation · built in and online · Night |  |

### 4 · Passage formatting  (`screens/4-passage-formatting/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `FmtProse.png` | 1 · Prose · real paragraphs and book title · Cream |  |
| `FmtPsalm.png` | 2 · Poetry · Psalm 23 line by line · Cream |  |
| `FmtSelah.png` | 3 · Psalm titles and Selah · Cream |  |
| `FmtAcrostic.png` | 4 · Psalm 119 letter headings · Cream |  |
| `FmtBooks.png` | 5 · Psalms Book I divider · Cream |  |
| `FmtSettings.png` | 6 · Formatting choices · live · Cream | yes |
| `FmtProse-Clay.png` | 1 · Prose · real paragraphs and book title · Clay |  |
| `FmtPsalm-Clay.png` | 2 · Poetry · Psalm 23 line by line · Clay |  |
| `FmtSelah-Clay.png` | 3 · Psalm titles and Selah · Clay |  |
| `FmtAcrostic-Clay.png` | 4 · Psalm 119 letter headings · Clay |  |
| `FmtBooks-Clay.png` | 5 · Psalms Book I divider · Clay |  |
| `FmtSettings-Clay.png` | 6 · Formatting choices · live · Clay | yes |
| `FmtProse-Night.png` | 1 · Prose · real paragraphs and book title · Night |  |
| `FmtPsalm-Night.png` | 2 · Poetry · Psalm 23 line by line · Night |  |
| `FmtSelah-Night.png` | 3 · Psalm titles and Selah · Night |  |
| `FmtAcrostic-Night.png` | 4 · Psalm 119 letter headings · Night |  |
| `FmtBooks-Night.png` | 5 · Psalms Book I divider · Night |  |
| `FmtSettings-Night.png` | 6 · Formatting choices · live · Night | yes |

### 5 · Colour system  (`screens/5-seed-to-harvest/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `ColorIdeas.png` | Seed to Harvest (chosen) and two other ideas |  |

### 6 · Highlight colours  (`screens/6-highlights/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `HlWash.png` | A · Soft wash (not chosen) |  |
| `HlMarker.png` | B · Marker (chosen) |  |
| `HlUnderline.png` | C · Underline band (not chosen) |  |
| `HlPolish.png` | Highlights next to each other · marker strokes (chosen), drop capital tile, note mark |  |
| `HlPicker.png` | Highlight colours · make your own · Cream | yes |
| `HlPicker-Clay.png` | Highlight colours · make your own · Clay | yes |
| `HlPicker-Night.png` | Highlight colours · make your own · Night | yes |

### Earlier drafts  (`screens/old-drafts-do-not-build/`)

| Screen image | What it shows | Tappable in the canvas |
|---|---|---|
| `Main.png` | Draft · Reader · Cream |  |
| `Dark.png` | Draft · Reader · Night, scrolling |  |
| `Settings.png` | Draft · Reading settings · Clay |  |
| `ChapterEnd.png` | Draft · End of chapter |  |
| `screens/1-reading-flow/LibBooks.png` | Library book spines · bigger names (iPhone 14 pt; iPad 19 pt); unread part is an opaque light tint |  |

## screens/7-ipad/ · iPad (Stage 34, approved 11 Dec)

See DESIGN_SPEC §11. Each board has Cream, -Clay and -Night versions; the yellow notes on the boards are part of the spec.

| File | Screen |
|---|---|
| `iPadAaPopover-Clay.png` | AaPopover-Clay |
| `iPadAaPopover-Night.png` | AaPopover-Night |
| `iPadAaPopover.png` | AaPopover |
| `iPadBook-Clay.png` | Book-Clay |
| `iPadBook-Night.png` | Book-Night |
| `iPadBook.png` | Book |
| `iPadBookPortrait-Clay.png` | BookPortrait-Clay |
| `iPadBookPortrait-Night.png` | BookPortrait-Night |
| `iPadBookPortrait.png` | BookPortrait |
| `iPadCelebrate-Clay.png` | Celebrate-Clay |
| `iPadCelebrate-Night.png` | Celebrate-Night |
| `iPadCelebrate.png` | Celebrate |
| `iPadCelebratePortrait-Clay.png` | CelebratePortrait-Clay |
| `iPadCelebratePortrait-Night.png` | CelebratePortrait-Night |
| `iPadCelebratePortrait.png` | CelebratePortrait |
| `iPadChapters-Clay.png` | Chapters-Clay |
| `iPadChapters-Night.png` | Chapters-Night |
| `iPadChapters.png` | Chapters |
| `iPadCharacter-Clay.png` | Character-Clay |
| `iPadCharacter-Night.png` | Character-Night |
| `iPadCharacter.png` | Character |
| `iPadColours-Clay.png` | Colours-Clay |
| `iPadColours-Night.png` | Colours-Night |
| `iPadColours.png` | Colours |
| `iPadFinish-Clay.png` | Finish-Clay |
| `iPadFinish-Night.png` | Finish-Night |
| `iPadFinish.png` | Finish |
| `iPadFirstTips-Clay.png` | FirstTips-Clay |
| `iPadFirstTips-Night.png` | FirstTips-Night |
| `iPadFirstTips.png` | FirstTips |
| `iPadGoTo-Clay.png` | GoTo-Clay |
| `iPadGoTo-Night.png` | GoTo-Night |
| `iPadGoTo.png` | GoTo |
| `iPadGoToPortrait-Clay.png` | GoToPortrait-Clay |
| `iPadGoToPortrait-Night.png` | GoToPortrait-Night |
| `iPadGoToPortrait.png` | GoToPortrait |
| `iPadIsland-Clay.png` | Island-Clay |
| `iPadIsland-Night.png` | Island-Night |
| `iPadIsland.png` | Island |
| `iPadIslandPortrait-Clay.png` | IslandPortrait-Clay |
| `iPadIslandPortrait-Night.png` | IslandPortrait-Night |
| `iPadIslandPortrait.png` | IslandPortrait |
| `iPadLibrary-Clay.png` | Library-Clay |
| `iPadLibrary-Night.png` | Library-Night |
| `iPadLibrary.png` | Library |
| `iPadLibraryPortrait-Clay.png` | LibraryPortrait-Clay |
| `iPadLibraryPortrait-Night.png` | LibraryPortrait-Night |
| `iPadLibraryPortrait.png` | LibraryPortrait |
| `iPadNote-Clay.png` | Note-Clay |
| `iPadNote-Night.png` | Note-Night |
| `iPadNote.png` | Note |
| `iPadQuestion-Clay.png` | Question-Clay |
| `iPadQuestion-Night.png` | Question-Night |
| `iPadQuestion.png` | Question |
| `iPadQuestionPortrait-Clay.png` | QuestionPortrait-Clay |
| `iPadQuestionPortrait-Night.png` | QuestionPortrait-Night |
| `iPadQuestionPortrait.png` | QuestionPortrait |
| `iPadReaderLandscape-Clay.png` | ReaderLandscape-Clay |
| `iPadReaderLandscape-Night.png` | ReaderLandscape-Night |
| `iPadReaderLandscape.png` | ReaderLandscape |
| `iPadReaderPortrait-Clay.png` | ReaderPortrait-Clay |
| `iPadReaderPortrait-Night.png` | ReaderPortrait-Night |
| `iPadReaderPortrait.png` | ReaderPortrait |
| `iPadResume-Clay.png` | Resume-Clay |
| `iPadResume-Night.png` | Resume-Night |
| `iPadResume.png` | Resume |
| `iPadSearch-Clay.png` | Search-Clay |
| `iPadSearch-Night.png` | Search-Night |
| `iPadSearch.png` | Search |
| `iPadShare-Clay.png` | Share-Clay |
| `iPadShare-Night.png` | Share-Night |
| `iPadShare.png` | Share |
| `iPadSplit-Clay.png` | Split-Clay |
| `iPadSplit-Night.png` | Split-Night |
| `iPadSplit.png` | Split |
| `iPadSplitPortrait-Clay.png` | SplitPortrait-Clay |
| `iPadSplitPortrait-Night.png` | SplitPortrait-Night |
| `iPadSplitPortrait.png` | SplitPortrait |
| `iPadSplitThird-Clay.png` | SplitThird-Clay |
| `iPadSplitThird-Night.png` | SplitThird-Night |
| `iPadSplitThird.png` | SplitThird |
| `iPadVerseMenu-Clay.png` | VerseMenu-Clay |
| `iPadVerseMenu-Night.png` | VerseMenu-Night |
| `iPadVerseMenu.png` | VerseMenu |
