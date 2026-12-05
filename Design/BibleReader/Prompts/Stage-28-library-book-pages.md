# BUILD — Stage 28: The Library, book opening pages, and Welcome back

**Branch:** `stage-28-library-book-pages` (already created from `main` after stage 27). If it isn't checked
out, or the tree has uncommitted changes, stop and tell Rome. Never commit signing changes; if your work
must change `project.pbxproj`, tell Rome first.

## 0. Read first
1. `AGENTS.md`; `NOTES.md` entries for stages 26–27.
2. `Design/BibleReader/README.md`, `DESIGN_SPEC.md` **§1, §5 and §5b** (just updated), `BUILD_PLAN.md`.
3. **Open every image** for this stage in all three themes, and its `source/*.dc.html`:
   - `screens/1-reading-flow/`: `Library`, `LibraryFull` (new, whole page), `Genesis`, `BookStarted` (new), `BookPsalms` (new, full-length
     page), `BookShort` (new), `PolishResume`.
4. `Content/BookOverviews.json` (66 books; verse is a **reference only**).
5. Code: `LibraryHubView.swift` (the Library to restyle; `BookSection`, `BookSpine`, `LibraryStageCard`),
   `LibraryData.swift` (`LibraryStage`), `ReadingViews.swift` (`LibraryView`, `BookView`), `ContinuousReaderView.swift` and `ReaderTheme.swift` (stage 27),
   `PlaceData.swift` (Place names), `ContentGate` / `ReviewableContent`.

## 1. Library (`Library`, full length `LibraryFull`) — the existing `LibraryHubView`, in the new look
- This restyles **`LibraryHubView`** (opened by Read on the island). **Keep every part it has today**, in the
  order of `DESIGN_SPEC.md` §5b: header with streak and search (search opens the stage 27 **Go to**), the
  **Your Library** growth card (`LibraryStageCard` data), **On the reading desk** (Continue reading),
  **The reading room** (What can I build? and Your journals — same destinations as now), the **Volumes**
  shelf, the new filter chips (All books, In progress, Read again), the section shelves and the footer.
- Uses the reader theme tokens in all three themes. Replace `LibraryBackdrop`'s fixed cream look with the theme.
- **Reuse** `BookSection`, `BookSpine`, the growth and summary caches; restyle, don't rebuild the data.
  Spines: 7 per row, wrapping; tall enough for the book name; chapter count at the foot (see `LibraryFull`).
- Tap a spine → the book's opening page. Continue reading → straight into the reader at the saved place.
- The old `LibraryView` "Read" list: find where it is still used (e.g. `HomeView`). If it's reachable, route it to
  the same new Library rather than keeping two designs; if that changes how something opens, ask Rome first.
- The catalog ("What can I build?") and journals screens keep their current look this stage.
- Back from a reader opened from the island must still return to the island in one tap. Keep every DEBUG helper.

## 2. Book opening page (`Genesis`, `BookStarted`, `BookPsalms`) — replaces `BookView`
- One view for all 66 books, driven by `BookOverviews.json` (bundle it as a resource; decode once).
- Layout exactly as the mockups: illustration on top, title, meta line, short overview, four large cards
  (Written by, Written to, Covers, Look for + verse), parts, "Grows <Place name> on your island", pinned button.
- **Look for verse:** load the referenced verse **in the reader's selected translation** through the
  `BibleService` (cached / built-in text; works offline for ASV, KJV, BSB). Show the reference and
  translation abbreviation. If an API translation's text isn't available offline, fall back to the built-in
  ASV and label it "ASV". Never store Bible text in the overview data.
- **Not started:** no read count; "Start reading · Chapter 1" (Psalms "Psalm 1"). **Started:** progress bar
  + "N of M read", "Continue · Chapter N" (next unread chapter after the last one read). Button opens the
  stage 27 reader in place.
- **Parts:** list for books with up to 4 parts; two-column grid for 5+ (Psalms). Label "TWO PARTS",
  "THREE PARTS"… ("FIVE BOOKS" for Psalms, as in the mockup).
- **Illustration:** Genesis uses its art; every other book uses the **shared illustration** (`BookStarted`).
  Build the art in SwiftUI (paths/shapes, like the mockup SVG) or as an asset — your choice, say which. Look
  up art per book id so a book's own art can be dropped in later (add the naming to `ART_ASSETS.md`).
- Page colours per theme and the always-dark-icon back/save buttons: `DESIGN_SPEC.md` §1. The save button
  can stay a no-op this stage if bookmarks don't exist — say so; don't invent a feature.
- **Content review (Rome decided):** follow `ContentGate` per book. DEBUG: full page with the "Draft" badge.
  Release: reviewed books show the full page; unreviewed books show the **short page** (`BookShort`): no
  overview sentence, cards or parts. Rome is reviewing the 66 overviews now and will set `reviewed: true`
  himself in `BookOverviews.json` — never set it yourself. List the overviews in `REVIEW.md` as one item.
- Opening a book from the Library shows this page first; the chapter sheet and Go to (stage 27) still jump
  straight into the reader.

## 3. Welcome back (`PolishResume`)
- Reopening a chapter you left part-way: return to that verse, mark it briefly in Wheat (the Marker colour,
  dark ink), and show the "Welcome back · verse N" pill with **From the start** (scrolls to the top).
  The pill fades after ~4 s or on scroll. Not shown when opening at the top or via a verse jump.
- Respect the stage 27 rule: nothing here may move the text or trigger the controls' show/hide.

## 4. Tests (Swift Testing)
- Every one of the 66 overviews decodes; each has 4 cards, ≥2 parts, and a verse reference that exists in
  the ASV, KJV and BSB (the verse loads offline in all three).
- Continue-chapter rule (none read, some read, last chapter read, gaps).
- Library filters return the right books for a sample progress state; the growth card shows the right stage
  and "N more" for sample volume/note counts.
- Welcome back appears only for a part-way chapter.
- Contrast pairs for the Library and book page in all three themes.
- Full suite passes; separate pre-existing failures.

## 5. Report back (AGENTS.md §9)
What changed; files; which mockups you matched in each theme and any differences; tests and totals;
Simulator screenshots in **Clay**: Library, Genesis page, a started book (e.g. Exodus), Psalms scrolled to
the parts, Welcome back. Device steps for Rome:
1. Island → Read: Library in each theme; growth card, What can I build?, Your journals and the Volumes shelf
   all there; try each filter; tap Continue reading.
2. Open Genesis, Exodus and Psalms pages; switch translation (ASV → KJV → BSB) and check the Look for
   verse changes with it.
3. Read part of a chapter, leave, come back: Welcome back appears; From the start works.
4. From the island, open a chapter, switch chapters twice, tap Back once → the island.

Suggested commit message: `Reader: new Library, book opening pages and Welcome back`.
