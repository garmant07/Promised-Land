# FIX — Bigger book names on the Library shelves

**Branch:** `fix-library-book-size` (from an up-to-date `main`). If it isn't checked out, or the tree has
uncommitted changes other than design files, stop and tell Rome. Never commit signing, scheme or
`project.pbxproj` changes, or keys.

## Read first
`AGENTS.md`; `Design/BibleReader/DESIGN_SPEC.md` §5b (new "Spine sizes" rule); open
`screens/1-reading-flow/LibBooks.png` and `source/LibBooks.dc.html` (right panel is the chosen size).

## Change (iPhone; iPad sizes come with stage 34)
In `BookSpine` (`LibraryHubView.swift`) and anywhere else the Library shelf spines are drawn:
- Spine 48 pt wide (was 40); 9 pt between spines (was 7).
- Book name 14 pt serif semibold (was caption ≈ 12 pt); chapter count 11 pt bold (was 9).
- Height from chapter count as now, but never shorter than the name's width plus room for the top band and the
  count, so no name is ever cut off, truncated or shrunk ("1 Thessalonians", "Song of Songs", "Deuteronomy",
  "Lamentations", "2 Chronicles").
- Names scale with Dynamic Type up to about 1.3×; beyond that the spine grows taller.
- Keep colours, green read fill, gold finished band, tucked notes, shadow, accessibility label, and the
  sideways-scrolling single row with the next spine peeking at the edge.
- Library page only. Volumes card spines and journal spines are unchanged.

## Finish
Build, run tests (the citation-corpus failure is known). Simulator: all 66 books' names fully visible in all three
themes, at default and largest text size; compare with `LibBooks.png`. Add a NOTES entry. Don't commit; report.

## Round 2 (Rome, 11 Dec) — also on this branch
Re-read `DESIGN_SPEC.md` §5b (items 1, 4 and "Spine sizes") and open `screens/1-reading-flow/Library*.png`,
`LibraryFull*.png` and `LibBooks.png`.
1. **Move Go to** out of the header to the end of the filter chip row (All books · In progress · Read again ·
   Go to). Go to is **pinned**: always fully visible; if the chips don't fit, only the chips scroll sideways.
   Header keeps streak, What can I build?, Your journals. Same icon, label and action as before.
2. **Night/Clay contrast on spines:** the unread part of each spine is an opaque light tint of the section colour
   (section colour mixed 50% with white) in all themes; the read part stays the full colour. Dark ink names must
   reach 4.5:1 in Cream, Clay and Night — add a contrast test.
3. **Section heading at large text:** section name and "N of M chapters" stack on two lines at the largest sizes.
4. Rerun the full test suite until every test has a result (report the six "not run" ones by name).
Check all three themes at default and largest text size. Update the NOTES entry. Don't commit; report.

## Round 3 (Rome, 11 Dec) — also on this branch
Re-read `DESIGN_SPEC.md` §1 (status bar) and §5b item 1; open `screens/1-reading-flow/Library*.png` and
`LibraryFull*.png` (new theme button at the far right of the header icons).
1. **Theme button** at the far right of the Library header icons, after Your journals: half-filled circle icon
   in the same 44 pt circle style. Each tap switches Cream → Clay → Night → Cream using the **same stored theme
   setting** as Aa, so the whole app changes instantly (Library, island, reader, sheets). VoiceOver label
   "Theme: <current>. Switch to <next>". Light haptic on tap. Add a test for the cycle order.
2. **Status bar:** dark icons on Cream, light icons on Clay and Night, on every screen (you noticed dark icons in
   Night). Check the island, Library, book page, reader, Go to and journals.
Build, run the full suite, check all three themes. Update NOTES. Don't commit; report.

## Round 4 (Rome, 11 Dec) — also on this branch
Re-read `DESIGN_SPEC.md` §3 ("Back always returns to the Library").
1. The reader's back button (`ContinuousReaderView.goBack`, currently `readerExit` → island when opened
   straight from the island, otherwise `dismiss()` → previous screen) must **always land on the Library**
   (`LibraryHubView`), in one tap, whatever opened the reader: island Next/Continue card, a Place on the island,
   Library Continue reading, a book page, Go to, search results, a note mark, a share/journal link.
   If the reading stack was opened straight into a chapter, make the Library the stack's root/visible screen
   under the reader so back reveals it (no flash of the island). The Library's back still goes to the island.
2. The edge swipe from the reader does the same as the back button. If that can't be done cleanly with the
   navigation stack, stop and tell me why before choosing something else.
3. Keep the reader's saved place, reading session and gate exactly as now; going back mid-chapter must not mark
   anything read. Update the button's VoiceOver label to "Back to Library".
4. Tests for each entry point landing on the Library. Simulator check each path in one theme.
Build, run the full suite. Update NOTES. Don't commit; report.
