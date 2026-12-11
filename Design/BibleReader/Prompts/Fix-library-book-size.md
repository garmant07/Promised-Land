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
