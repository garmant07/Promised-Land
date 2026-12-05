# BUILD — Stage 27: The new reading screen and themes

**Branch:** `stage-27-reader-look` (Rome creates it from `main` after merging stage 26. If it isn't
checked out, or the tree has uncommitted changes other than Rome's signing settings in
`project.pbxproj` and the `Promised Land` scheme, stop and tell Rome. Never commit those signing lines;
if your work must change `project.pbxproj`, tell Rome first.)

## 0. Read first
1. `AGENTS.md`, and `NOTES.md` entries on the reading gate, reading timer and stage 26.
2. `Design/BibleReader/README.md`, `DESIGN_SPEC.md` (§1–4, §10), `BUILD_PLAN.md`.
3. **Open every image** for this stage, in all three themes, and its `source/*.dc.html` for exact
   sizes, colours, spacing and copy:
   - `screens/1-reading-flow/`: `PolishRead`, `PolishFocus`, `PolishQuick`, `PolishChapters`
   - `screens/4-passage-formatting/`: `FmtProse`, `FmtPsalm`, `FmtSelah`, `FmtAcrostic`, `FmtBooks`, `FmtSettings`
   - `screens/3-find-share-help/`: `Loading`, `Offline`
4. Current reader code: `ReadingViews.swift` (`ChapterReaderView`), `PageReaderView.swift`,
   `ReadingGate.swift`, `Theme.swift`, `Bible/BibleViews.swift` (`TranslationMenu`), and the stage 26
   layout blocks in `Bible/BibleService.swift` / `LocalBibleService.swift`.
5. For borrowing ideas only: `PromisedLand-BibleReader/` (Prayerfully's `ScriptureFlowingText`,
   `BibleReaderScrollTracker`, `BibleReaderRenderingCache`). The look comes only from the mockups.

## 1. Goal
Replace the page-turning reader with the mockups' **continuous-scroll** reading screen, in the
**Cream, Clay and Night** themes, with real paragraphs and poetry. The reading rules don't change.

## 2. Keep exactly as they are (this stage)
- `ChapterReaderView`'s reading gate: `ReadingSession` timing (only while the text is on screen, app
  open, nothing covering it), strictness, `recordBookStarted`, the question sheet, "I read this in my
  own Bible", deep dives, the hold-to-finish button and `ChapterReadCover`.
- "Reached the end" now means: **the end of the chapter text has been scrolled into view** (replaces
  "reached the last page"). Call `session.markReachedEnd()` once, as today.
- The current end-of-chapter actions and the copyright notice stay at the bottom of the scroll, as
  they are now. Their restyle is stage 29. The Library and book list are stage 28.
- No SwiftData changes. No changes to island code.

## 3. Build

### 3a. Theme and fonts
- One `ReaderTheme` (Cream, Clay, Night) with the tokens in `DESIGN_SPEC.md` §1. Saved choice
  (`@AppStorage`, new key, default Cream). Applies to reader screens only; the rest of the app is unchanged.
- Fonts: Literata (Bible text) and Bricolage Grotesque (reader UI). Rome will give you the `.ttf`
  files; tell him exactly which weights and where to put them. Register them in `Info.plist`
  (`UIAppFonts`). Fall back to the system serif/sans if a font is missing. Add the SIL Open Font
  Licence note in Settings' acknowledgements (or the nearest existing place — say where).
- Add a unit test that every text/background pair in the three themes meets 4.5:1 (3:1 for titles).

### 3b. Reading screen (`PolishRead`, `PolishFocus`)
- Continuous vertical scroll of the whole chapter. No page turning, no mid-chapter Next.
- Top bar: back, chapter pill ("Genesis 1 ⌄" → chapter switcher), **Aa** button. Translation chip
  ("ASV ⌄") above the big chapter title opens the existing translation choice. Drop capital on the
  first letter. Psalms read "Psalm 23", not "Chapter 23".
- Bottom pill: progress ring, "Verse 4 of 31", "about N min left" (remaining words after the top
  visible verse at the app's existing reading pace — use the gate's pace constant, don't invent one).
  Leave out the search button until stage 32.
- **Focus:** top bar and pill fade out while scrolling down, back on scroll up or a tap. Reduce
  Motion → simple fade. Neither may cover the text when visible (content insets).
- Keep the reader's place per chapter (same verse when you return), as today if it already does;
  the "Welcome back" design is stage 28.

### 3c. Passages (`Fmt*`)
Render the stage 26 blocks:
- `p`/`m`/`pi`/`nb`: paragraphs; verses flow inline with small accent verse numbers.
- `q1`/`q2`/`q3`: one line each, indented per `FmtPsalm`. `b`: extra space only.
- Chapter `title` (Psalm titles): small italic line above the text (`FmtSelah`).
- `qs`: "Selah" right-aligned, italic, muted (`FmtSelah`). `qc`: Hebrew letter + name heading
  (`FmtAcrostic`). `ms`: the "BOOK I" divider (`FmtBooks`). `s`: section heading (BSB) when headings are on.
- `colophon` (KJV): small, faded italic note after the last verse.
- Italic runs (`i`) in italics when that setting is on. `j` runs: plain text for now.
- Join runs exactly as stage 26 derives verse text, so spacing and punctuation match.
- API translations (no blocks): plain paragraphs of verses.
- Long chapters (Psalm 119, 176 verses) must scroll smoothly: lazy layout by block, nothing heavy in
  `body`. Measure in the Simulator and say the iPhone hasn't been measured unless it was.

### 3d. Aa quick panel (`PolishQuick`) and formatting choices (`FmtSettings`)
- Panel: A− / size / A+ (15–30, default 19), Cream / Clay / Night, Serif / Sans, and a "More" row.
  Changes apply live behind the panel.
- "More" opens the formatting choices from `FmtSettings`: paragraphs vs one verse per line, verse
  numbers on/off, section headings on/off, italics for supplied words on/off, translation.
- Save every choice in `@AppStorage` (new keys, sensible defaults matching the mockups).

### 3e. Chapter switcher (`PolishChapters`)
- Sheet from the chapter pill: the book's chapters as tiles; the current one marked; tap to open.
- For now show two states: unread (`#F3E8D4`) and read at least once (`#DCE4BF`). The full Seed
  to Harvest colours come in stage 30 — build the tile so its colour comes from one function.
- Switching chapters must create the next chapter's reading session the normal way (no shortcut
  around the gate).

### 3f. Loading and offline (`Loading`, `Offline`)
- Replace the current spinner and offline text with these designs. Keep all existing messages'
  meaning and the "Use my Bible"/retry behaviour.

## 4. Tests (Swift Testing)
- Theme contrast test (3a).
- Block-to-display model: Psalm 23 gives one line per `q` with the right indents; Psalm 3 has its title
  and two Selah lines; Psalm 119 has 22 letter headings; Psalm 1 starts with "BOOK I"; Genesis 1 (ASV)
  has more than one paragraph; italics on/off changes only styling, never the text.
- "Reached the end" fires once when the last block becomes visible, and not before.
- Existing tests still pass; separate any pre-existing failures.

## 5. Docs
- `NOTES.md`: new round "New reading screen": what replaced `PageReaderView`, how "reached the end" works
  now, measurements, any mockup differences you accepted.
- If `PageReaderView` is no longer used, leave it in place and list it under "Remove before release"
  rather than deleting it this stage.

## 6. Report back (AGENTS.md §9)
Branch; what changed; files; which mockup screens you matched in each theme, with any differences;
tests and results; Simulator measurements for Psalm 119; and device steps for Rome:
1. Open Genesis 1, Psalm 23, Psalm 119, John 3 in ASV, KJV and BSB.
2. Try every Aa setting and all three themes; check text stays readable.
3. Scroll down (controls hide) and up (they return); switch chapters from the title.
4. Finish a chapter as usual: the timer, hold to finish and question still work.

Suggested commit message: `Reader: continuous scroll, themes and formatted passages`.
