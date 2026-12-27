# Themes, Verse Taps, Journal & Journeys Design — read this before building Stages 37–47

This folder is the **source of truth** for the build in `BUILD_PLAN.md` (Stages 37–47). Every screen, colour,
size and behaviour the coding agent builds for these stages must match these mockups. The Bible reader's own
design (`../BibleReader/`) still applies to the reader; theme tokens and fonts come from
`../BibleReader/DESIGN_SPEC.md` §1–2.

## Rules for the coding agent

1. **Read this folder before every task in Stages 37–47.** Read `README.md`, `DESIGN_SPEC.md`, `BUILD_PLAN.md`
   and the screen images for the stage you are building. Open each image; don't guess from file names.
2. **Images show the look; the source files hold the exact numbers.** Each image in `screens/` has a matching
   file in `source/` with the same name (`TapSelect.png` ↔ `source/TapSelect.dc.html`). Open the source file for
   exact colours (hex), font sizes, corner radii, spacing and copy. The `{{...}}` parts and the `class Component`
   script at the bottom are the mockup's live logic (what changes when you tap): use them to understand
   behaviour, not as code to port. `/_blob/...` images in the source are the `char_paul` art.
3. **Every screen comes in three themes: Cream, Clay and Night.** `Name.png` is Cream; `Name-Clay.png` and
   `Name-Night.png` are the others. Build all three from one set of theme tokens, never three separate views.
   Match iPhone shows Cream or Night.
4. **Copy text exactly** as it appears in the mockups unless a prompt says otherwise. Journey text in the
   mockups is a **draft**: real content comes from the reviewed JSON files (Stage 46).
5. **If the mockups and the code disagree, or a mockup is unclear, stop and report.** Don't invent a design.
   List small differences you chose to accept under **NOTICED BUT NOT FIXED**.
6. **Do not edit anything in this folder.** Rome updates it from the design canvas whenever the design changes.

## What's here

| Path | What it is |
|---|---|
| `DESIGN_SPEC.md` | The rules behind each screen family |
| `BUILD_PLAN.md` | The build split into stages, one branch each, and the decisions D1–D11 |
| `screens/` | A picture of every mockup screen (iPhone, 390 × 844 pt at 2×), grouped like the canvas |
| `source/` | The mockup source for every screen (exact numbers) |
| `../../Promised Land/Assets.xcassets/char_*.imageset` | Character art, already redrawn for D11 on `stage-36-design` |

Design canvas (live, Rome's account): https://claude.ai/artifact/J71e7LAL4wWP2tH5ekmGgV (pages 8–12).
Pictures were rendered on 15 December 2026 with Bricolage Grotesque and Literata.

## Screen index

### 8 · App themes  (`screens/8-app-themes/`)

| Screen image | What it shows |
|---|---|
| `IslandNav.png` | 1 · Island · themed glass bars, island unchanged · Cream |
| `ThemePicker.png` | 2 · Settings › Appearance · Match iPhone · Cream |
| `IslandNav-Clay.png` | 1 · Island · themed glass bars, island unchanged · Clay |
| `ThemePicker-Clay.png` | 2 · Settings › Appearance · Match iPhone · Clay |
| `IslandNav-Night.png` | 1 · Island · themed glass bars, island unchanged · Night |
| `ThemePicker-Night.png` | 2 · Settings › Appearance · Match iPhone · Night |

### 9 · Verse taps  (`screens/9-verse-taps/`)

| Screen image | What it shows |
|---|---|
| `TapSelect.png` | 1 · Tap verses to select · action bar · Cream |
| `HoldMenu.png` | 2 · Press and hold · Apple menu, Deep Dive coming soon · Cream |
| `TapTip.png` | 3 · First time · tap tip · Cream |
| `CopyDone.png` | 4 · After Copy · Cream |
| `TapSelect-Clay.png` | 1 · Tap verses to select · action bar · Clay |
| `HoldMenu-Clay.png` | 2 · Press and hold · Apple menu, Deep Dive coming soon · Clay |
| `TapTip-Clay.png` | 3 · First time · tap tip · Clay |
| `CopyDone-Clay.png` | 4 · After Copy · Clay |
| `TapSelect-Night.png` | 1 · Tap verses to select · action bar · Night |
| `HoldMenu-Night.png` | 2 · Press and hold · Apple menu, Deep Dive coming soon · Night |
| `TapTip-Night.png` | 3 · First time · tap tip · Night |
| `CopyDone-Night.png` | 4 · After Copy · Night |

### 10 · Journal  (`screens/10-journal/`)

| Screen image | What it shows |
|---|---|
| `JournalHome.png` | 1 · All entries · list view · Cream |
| `JournalShelves.png` | 2 · Shelf view (View as › Shelves) · Cream |
| `JournalEditor.png` | 3 · Edit · title · verses quoted · Cream |
| `JournalFolders.png` | 4 · Journals and shelves · Cream |
| `JournalSearch.png` | 5 · Search · Cream |
| `JournalSort.png` | 6 · View and sort menu · Cream |
| `JournalSwipe.png` | 7 · Swipe to pin, move, delete · Cream |
| `JournalLock.png` | 8 · Locked with Face ID · Cream |
| `JournalPrivacy.png` | 9 · Settings › Reflection & journal · switches on the main page · Cream |
| `JournalEditorMenu.png` | 10 · Editor ••• menu · Continue, Delete · Cream |
| `JournalOldNote.png` | 11 · Older note · quote in the text · chapter chip · Cream |
| `JournalNotesSheet.png` | 12 · Reader › tap a note mark · notes sheet · Cream |
| `ReaderNoteNew.png` | 13 · Reader › Note from verses · optional title · Cream |
| `JournalHome-Clay.png` | 1 · All entries · list view · Clay |
| `JournalShelves-Clay.png` | 2 · Shelf view (View as › Shelves) · Clay |
| `JournalEditor-Clay.png` | 3 · Edit · title · verses quoted · Clay |
| `JournalFolders-Clay.png` | 4 · Journals and shelves · Clay |
| `JournalSearch-Clay.png` | 5 · Search · Clay |
| `JournalSort-Clay.png` | 6 · View and sort menu · Clay |
| `JournalSwipe-Clay.png` | 7 · Swipe to pin, move, delete · Clay |
| `JournalLock-Clay.png` | 8 · Locked with Face ID · Clay |
| `JournalPrivacy-Clay.png` | 9 · Settings › Reflection & journal · switches on the main page · Clay |
| `JournalEditorMenu-Clay.png` | 10 · Editor ••• menu · Continue, Delete · Clay |
| `JournalOldNote-Clay.png` | 11 · Older note · quote in the text · chapter chip · Clay |
| `JournalNotesSheet-Clay.png` | 12 · Reader › tap a note mark · notes sheet · Clay |
| `ReaderNoteNew-Clay.png` | 13 · Reader › Note from verses · optional title · Clay |
| `JournalHome-Night.png` | 1 · All entries · list view · Night |
| `JournalShelves-Night.png` | 2 · Shelf view (View as › Shelves) · Night |
| `JournalEditor-Night.png` | 3 · Edit · title · verses quoted · Night |
| `JournalFolders-Night.png` | 4 · Journals and shelves · Night |
| `JournalSearch-Night.png` | 5 · Search · Night |
| `JournalSort-Night.png` | 6 · View and sort menu · Night |
| `JournalSwipe-Night.png` | 7 · Swipe to pin, move, delete · Night |
| `JournalLock-Night.png` | 8 · Locked with Face ID · Night |
| `JournalPrivacy-Night.png` | 9 · Settings › Reflection & journal · switches on the main page · Night |
| `JournalEditorMenu-Night.png` | 10 · Editor ••• menu · Continue, Delete · Night |
| `JournalOldNote-Night.png` | 11 · Older note · quote in the text · chapter chip · Night |
| `JournalNotesSheet-Night.png` | 12 · Reader › tap a note mark · notes sheet · Night |
| `ReaderNoteNew-Night.png` | 13 · Reader › Note from verses · optional title · Night |

### 11 · Continue reading  (`screens/11-continue-reading/`)

| Screen image | What it shows |
|---|---|
| `IslandContinue.png` | 1 · Island · Continue button · Cream |
| `Widgets.png` | 2 · Home and Lock Screen widgets · Cream |
| `IslandContinueBasket.png` | 3 · Island · Continue beside the basket · Cream |
| `IslandContinue-Clay.png` | 1 · Island · Continue button · Clay |
| `Widgets-Clay.png` | 2 · Home and Lock Screen widgets · Clay |
| `IslandContinueBasket-Clay.png` | 3 · Island · Continue beside the basket · Clay |
| `IslandContinue-Night.png` | 1 · Island · Continue button · Night |
| `Widgets-Night.png` | 2 · Home and Lock Screen widgets · Night |
| `IslandContinueBasket-Night.png` | 3 · Island · Continue beside the basket · Night |

### 12 · Journeys  (`screens/12-journeys/`)

| Screen image | What it shows |
|---|---|
| `JourneyMeet.png` | 1 · Meet Paul · card 1 of 3 · Cream |
| `JourneyTimeline.png` | 2 · Timeline with dates and letter stops · Cream |
| `StopContext.png` | 3 · Stop sheet · Corinth (real draft text) · Cream |
| `LetterTray.png` | 4 · Letters to read · Cream |
| `SourcesSheet.png` | 5 · Sources · Cream |
| `LetterStop.png` | 6 · Letter stop · Read now, Save for later · Encouragement · Cream |
| `JourneyMeetLast.png` | 7 · Meet Paul · last card, Start journey · Cream |
| `StopContextScrolled.png` | 8 · Stop sheet · scrolled to the end · Cream |
| `JourneyPlain.png` | 9 · A journey with no history yet (Ruth) · Cream |
| `JourneyMeet-Clay.png` | 1 · Meet Paul · card 1 of 3 · Clay |
| `JourneyTimeline-Clay.png` | 2 · Timeline with dates and letter stops · Clay |
| `StopContext-Clay.png` | 3 · Stop sheet · Corinth (real draft text) · Clay |
| `LetterTray-Clay.png` | 4 · Letters to read · Clay |
| `SourcesSheet-Clay.png` | 5 · Sources · Clay |
| `LetterStop-Clay.png` | 6 · Letter stop · Read now, Save for later · Encouragement · Clay |
| `JourneyMeetLast-Clay.png` | 7 · Meet Paul · last card, Start journey · Clay |
| `StopContextScrolled-Clay.png` | 8 · Stop sheet · scrolled to the end · Clay |
| `JourneyPlain-Clay.png` | 9 · A journey with no history yet (Ruth) · Clay |
| `JourneyMeet-Night.png` | 1 · Meet Paul · card 1 of 3 · Night |
| `JourneyTimeline-Night.png` | 2 · Timeline with dates and letter stops · Night |
| `StopContext-Night.png` | 3 · Stop sheet · Corinth (real draft text) · Night |
| `LetterTray-Night.png` | 4 · Letters to read · Night |
| `SourcesSheet-Night.png` | 5 · Sources · Night |
| `LetterStop-Night.png` | 6 · Letter stop · Read now, Save for later · Encouragement · Night |
| `JourneyMeetLast-Night.png` | 7 · Meet Paul · last card, Start journey · Night |
| `StopContextScrolled-Night.png` | 8 · Stop sheet · scrolled to the end · Night |
| `JourneyPlain-Night.png` | 9 · A journey with no history yet (Ruth) · Night |

### 13 · Profile & Settings  (`screens/13-profile-settings/`)

| File | Screen |
|---|---|
| `ProfileTop.png` | 1 · Profile · your character and reading at a glance · Cream |
| `ProfileBottom.png` | 2 · Profile · scrolled: journeys, crowns, more · Cream |
| `SettingsTop.png` | 3 · Settings · look and feel, reading, journal · Cream |
| `SettingsBottom.png` | 4 · Settings · scrolled: you, help, start over · Cream |
| `ProfileTop-Clay.png` | 1 · Profile · your character and reading at a glance · Clay |
| `ProfileBottom-Clay.png` | 2 · Profile · scrolled: journeys, crowns, more · Clay |
| `SettingsTop-Clay.png` | 3 · Settings · look and feel, reading, journal · Clay |
| `SettingsBottom-Clay.png` | 4 · Settings · scrolled: you, help, start over · Clay |
| `ProfileTop-Night.png` | 1 · Profile · your character and reading at a glance · Night |
| `ProfileBottom-Night.png` | 2 · Profile · scrolled: journeys, crowns, more · Night |
| `SettingsTop-Night.png` | 3 · Settings · look and feel, reading, journal · Night |
| `SettingsBottom-Night.png` | 4 · Settings · scrolled: you, help, start over · Night |
