# BUILD — Stage 32: Verse actions and highlights

**Branch:** `stage-32-verse-actions` (from an up-to-date `main` after stage 31). If it isn't checked out, or the
tree has uncommitted changes, stop and tell Rome. Never commit signing, scheme or `project.pbxproj` changes
(iPad stays off — see AGENTS.md), `Secrets.xcconfig` or keys.

## 0. Read first
1. `AGENTS.md`; `NOTES.md` on the reader (stages 26–31), journal (`JournalStore`), SwiftData schema history.
   **First add note 159**: the stage 31 ESV launch crash and its fix (no file work in `ESVChapterCache.init`;
   trimming only inside `save`; safe folder listing; test `esvEmptyCacheFolder`).
2. `Design/BibleReader/README.md`, **`DESIGN_SPEC.md` §8** (updated for this stage), §1, §10.
3. **Open every image** for this stage in all three themes, and its `source/*.dc.html` (the colour logic in the
   scripts is the reference):
   - `screens/3-find-share-help/`: `VerseMenu` (Search removed for now), `ShareCard`
   - `screens/6-highlights/`: `HlMarker` (the chosen style), `HlPicker` (new switch "Same highlights in every
     translation"). Ignore `HlUnderline` and `HlWash` (not chosen).
   - `screens/1-reading-flow/ReflectWrite` (where Note goes)
4. Code: `ContinuousReaderView.swift` (verse layout, scrolling, any existing long-press), stage 26 block renderer,
   `AppSchema.swift` (SchemaV1–V5 and the migration plan), `JournalStore.swift`, the share code
   (`ShareViews.swift`), `BibleNotices` / `SavedVerseQuote` from stage 31, theme tokens.

## 1. Investigate first, then report before building
Answer briefly, with file/line references:
- How a verse can be pressed and held in the continuous reader without breaking scrolling, the stage 27d scroll
  stability fixes, or the reading gate. How the verse's on-screen position is found to place the menu.
- How the Marker highlight can be drawn behind words that wrap across lines and poetry indents (stage 26 blocks),
  without slowing long chapters (Psalm 119).
- The new data: a `VerseHighlight` model (book, chapter, verse, base colour hex, translation, created date) and
  custom colours (up to 6, preset show/hide) — in SwiftData (needs **SchemaV6** + migration) or in
  `@AppStorage` for the colour list. Propose which and why. Is CloudKit sync involved anywhere?
- How Note can open `ReflectWrite` in the book's notebook with the verse quoted at the top.
- What `ShareViews.swift` already does that the share card can reuse.
If the answers change the plan below, stop and report. Otherwise continue.

## 2. Build (all three themes, theme tokens only)
1. **Press and hold a verse** → the verse lifts on a card and the menu appears exactly as `VerseMenu`: preset and
   custom colours, the sliders button, then **Copy, Share, Note** (no Search until stage 33). Light haptic.
   Tap outside or scroll to dismiss. VoiceOver: a "Verse actions" custom action on each verse.
2. **Highlights (Marker):** tap a colour to highlight; the chosen colour shows ✕; tapping it again removes it.
   Store the **base** colour; pick the display colour per theme at draw time using the table in §8. Highlighted
   words are always `#2B1A10`. Custom colours: mixed with white (30% Cream, 70% Clay/Night), then lightened until
   dark ink reaches 7:1 — port the `HlPicker.dc.html` script logic exactly, with a test for the 7:1 rule.
3. **Every translation by default:** every highlight is saved with its translation. Setting
   `@AppStorage("highlights.everyTranslation")`, default **true**, switch in the colour sheet as in `HlPicker`.
   On: show a verse's most recent highlight whatever the translation. Off: show only highlights made in the
   current translation. Switching never deletes anything. Tests for both modes.
4. **Colour sheet** exactly as `HlPicker`: preview, show/hide presets, 18-colour grid, add up to 6 custom colours
   (delete with ✕), the three-theme preview strip, the new switch.
5. **Copy:** verse text + reference + translation abbreviation (e.g. "… — John 3:16 ESV"). Licensed
   translations keep their stage 31 rules (no extra notice needed for a single verse; keep the abbreviation).
6. **Share:** the verse card as `ShareCard` (three card styles) with reference and translation abbreviation;
   share sheet; uses the reader's current translation text.
7. **Note:** opens `ReflectWrite` in the book's notebook with the verse and reference quoted at the top; saving
   makes an ordinary journal page. Cancelling saves nothing.
8. Highlights and notes don't appear in the Library yet.

## 3. Must not change
Reading counts, the gate, rereads, crowns, richness, the island, existing journal pages, translation caching and
notices. Pressing and holding must never mark a chapter read or move the verse counter.

## 4. Tests and finish
- Migration test from SchemaV5 data (if you add V6): existing progress and journal pages survive unchanged.
- Tests: highlight add/remove; display colour per theme; 7:1 contrast for every preset and grid colour on all
  three themes; every-translation on/off; copy text format; Note creates a journal page only on save.
- Build and run all tests (the citation-corpus failure is known). Simulator: John 3 and Psalm 23, all three
  themes, highlight across a wrapped line and a poetry line, switch translation with the setting on and off,
  long-press while scrolling, VoiceOver action. Check Psalm 119 still scrolls smoothly.
- Update `NOTES.md`. Report what you built, test results, differences from the mockups. Don't commit.
