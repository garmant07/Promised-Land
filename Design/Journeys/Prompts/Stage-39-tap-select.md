# BUILD — Stage 39: Tap to select verses, press and hold for the menu

**Branch:** `stage-39-tap-select` (from `main` after Stage 38). If it isn't checked out, or the tree has uncommitted
changes other than this prompt, stop and tell Rome. Never commit, never change signing, keys, entitlements or the
SwiftData schema.

## 0. Read first
- `AGENTS.md`; `NOTES.md` (reader sections from Stages 27–35, Stage 37 themes, Stage 38 haptics, especially "the
  current verse menu isn't Apple's standard menu yet").
- `Design/Journeys/DESIGN_SPEC.md` §3 and the Stage 39 row of `Design/Journeys/BUILD_PLAN.md`.
- Mockups: `Design/Journeys/screens/9-verse-taps/` (`TapSelect`, `HoldMenu`, `TapTip`, `CopyDone`, each in Cream,
  Clay and Night) and their `source/*.dc.html` files. `TapSelect` is interactive: read its script for the exact
  selected look, the bar's layout and the reference text.

**What the code does today** (checked 16 Dec; stop and report if it differs):
- A tap on a passage row (`ContinuousReaderView.swift` ~305) opens notes if it lands on a note mark. Otherwise it calls
  `onDeepDive` for the row's first verse. In `ReadingViews.swift` ~295 that opens a `DeepDiveData` entry. All entries
  are unreviewed, so it only does anything in DEBUG.
- A press and hold (UIKit `UILongPressGestureRecognizer`, ~1520) opens the custom `VerseActionOverlay`
  (`Bible/VerseActionMenu.swift`) on iPhone and `VersePopover` (`ReaderPopovers.swift`) on iPad. Both act on **one**
  verse: colours, ⋯ (manage colours), Copy, Share, Note.
- Highlights are one record per verse (`HighlightStore.toggle`). Copy is `VerseQuote.copyText` (one verse). A note
  is `VerseNoteSheet`, one verse quoted at the top. `JournalEntry` stores book and chapter only.

**Out of scope:** journal editing and titles (Stage 40), any schema change, real Deep Dive content, and the look of
the reader text itself.

Work in **two checkpoints**. After each one:
1. Build, then run the full test suite. The known `QuestionCitationTests.entireCorpus` failure is expected.
2. Take Simulator screenshots in Cream, Clay and Night, on iPhone and iPad.
3. Update `NOTES.md`.
4. **Stop and report.** Don't commit.

---

## Checkpoint A — tap to select, the action bar, and what it does

### A1. One selection
- Add `Bible/VerseSelection.swift`: the selected verse numbers for the open chapter, kept in order. It provides:
  - `toggle(verse)`;
  - `clear()`;
  - the **reference** text: ranges with an en dash, gaps with a comma ("Genesis 1:3", "Genesis 1:3–5",
    "Genesis 1:3, 5", "Genesis 1:3–5, 8");
  - the **runs** (blocks of neighbouring verses).
- The selection clears on Done, on changing chapter, book or translation, and when the reader closes. Scrolling and
  hiding the bars keep it.

### A2. The tap rules (one clear rule, DESIGN_SPEC §3)
- **Tap a verse's text:** it's selected. Tap more verses to add them, even far apart. Tap a selected verse to deselect
  it. Use the existing point-to-verse code (`ReaderVerseLocation`) so the tap picks the verse under the finger, not
  the row's first verse. That covers mid-row verses, poetry lines and continuing lines (`inheritedVerse`).
- **Tap a note mark:** still opens the notes, as today.
- **Tap the margin or empty space** (outside the text column, between paragraphs, the heading area): shows or hides the
  bars. It never selects. Keep the existing hide-on-scroll behaviour.
- A tap never fires after a hold, a scroll or a drag. Taps must not clash with the chapter pill, focus mode, keyboard
  navigation or the end-of-chapter area.
- **Selected look** (from the `TapSelect` source): a soft accent tint plus an accent underline under the verse's words.
  It must never look like a highlight, including on a highlighted verse and on the drop capital.
- `Haptics.play(.selection)` on every select and deselect.

### A3. The action bar (`TapSelect`)
- While anything is selected, the action bar **replaces the progress pill** in the same place. When the selection is
  empty it goes back.
- The bar shows, left to right:
  - the reference ("Genesis 1:3, 5") and the count;
  - **Done**;
  - the highlight colours (the same swatches the menu shows today, plus the existing ⋯ to manage colours);
  - **Copy**, **Share**, **Note**.
- Copy the text exactly as in the mockup. The layout fits an SE width and the largest text size: let the reference
  shorten first, and never squeeze the buttons.
- **Colour:**
  - If every selected verse already has that colour, it is removed from all of them (today's toggle, applied to the
    whole selection).
  - Otherwise every selected verse gets it.
  - Then clear the selection and play `Haptics.play(.confirm)`.
  - Existing per-verse records and the "every translation" setting work as today.
- **Copy:**
  - Copy the verses in order. Neighbouring verses are joined with a space, and gaps get " … ".
  - End with "— <reference> <translation>", today's format extended (`VerseQuote`).
  - Show the `CopyDone` toast: "Copied Genesis 1:3, 5", above the bar, never over the copied verses.
  - Clear the selection.
- **Share:** open today's share sheet with the same combined text and reference. Clear the selection afterwards.
  If a long selection can't fit the share *image* styles, say how you handled it.
- **Note:** open `VerseNoteSheet` with **all** the selected verses quoted at the top, in the Copy format. Saving makes
  one journal page for the book and chapter, exactly as today. No new fields; Stage 40 adds those. Clear the selection
  after saving, not after cancelling.
- **Copy and Note must keep working.** Tests (`VerseSelectionTests.swift`):
  - the reference for one verse, a range, gaps, and a mix;
  - Copy for one verse, a range and verses with gaps;
  - a note started from one verse and from several, saved and cancelled;
  - a colour applied to a mixed selection, and removed when all of it already has the colour.

---

## Checkpoint B — press and hold, Deep Dive, the tip

### B1. Apple's standard menu (`HoldMenu`)
- Replace the custom hold (`UILongPressGestureRecognizer` + `VerseActionOverlay` on iPhone, `VersePopover` on iPad)
  with the system context menu, a `UIContextMenuInteraction` on the passage view. It works alongside scrolling the way
  Apple's menus do.
- **Preview:** the verse lifted as in the mockup.
- **Items:** Copy, Share…, Note, then **Deep Dive** at the bottom, in the mockup's order. It is light on Cream and dark
  on Clay and Night, following the system scheme set in Stage 37.
- **What it acts on:**
  - a hold on a **selected** verse acts on the whole selection;
  - a hold on an unselected verse acts on that verse only, and leaves any selection alone.
- Highlighting from the menu isn't in the mockup. Leave it out; the action bar does colours.
- The system menu brings its own haptic, so remove the explicit `confirm` for opening the menu (Stage 38 note).
- Delete code that's no longer used (`VerseActionOverlay`, the iPad `VersePopover` menu page, the old hold tip and the
  press tracker pieces) **only if nothing else uses it**. Keep `HighlightColoursSheet` (⋯ manage colours). List what
  you removed.

### B2. Deep Dive row (the hook for the future feature)
- If `DeepDiveData.entry(...)` has a **visible** entry for that verse (today that means DEBUG only, because entries are
  unreviewed), the row is enabled and opens today's Deep Dive sheet, the same one the tap used to open.
- Otherwise the row is **greyed out with "Coming soon"**, as in the mockup. In Release that's every verse.
- Put the decision behind one small function, so the real Deep Dive later switches the row on without touching
  selection.
- Tap no longer opens Deep Dive anywhere. Remove `onDeepDive` from the tap path.

### B3. The one-time tip (`TapTip`)
- Use **TipKit**. Configure it once at app launch in `MyApp.swift`.
- The tip text, copied exactly: "Tap a verse to select it" / "Tap more verses to add them, even ones far apart.
  Press and hold a verse for more."
- It shows once, the first time the reader opens after this update. It never shows again after it's dismissed or after
  the first selection. It's themed like the mockup.
- Add a DEBUG launch argument to reset tips (list it in NOTES).

### B4. iPad, VoiceOver, checks
- **iPad:** the action bar fits wide layouts, the menu works with touch and with a trackpad (secondary click), and
  keyboard shortcuts still work.
- **VoiceOver:**
  - Each verse's actions are "Select verse N" / "Deselect verse N", plus "Verse actions" (which opens the same menu
    items) and today's note actions.
  - A selected verse is announced as selected.
  - The action bar's buttons are labelled.
- Check against the mockups, in all three themes:
  - a highlighted verse that is also selected;
  - a selection across the drop capital and poetry;
  - an SE width at the largest text size;
  - Reduce Motion;
  - the reader opened from a journey.

Update `NOTES.md` (tap rule, selection life cycle, menu, Deep Dive hook, tip, removed code). Then report as
`AGENTS.md` §9 describes. Include files touched, test results, screenshots, anything for Rome to decide, and a
suggested commit message (`Reader: tap to select verses, press and hold for Apple's menu`). Don't commit.
