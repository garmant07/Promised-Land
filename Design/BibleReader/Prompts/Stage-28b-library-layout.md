# BUILD — Stage 28 change: Library layout (Rome, 27 Nov)

**Branch:** stay on `stage-28-library-book-pages`; keep your current Stage 28 work and change only the Library.
Same rules as before. The design was updated — re-read `DESIGN_SPEC.md` §5b and open `Library` and
`LibraryFull` (all three themes) and their `source/` files before changing anything.

## Change
1. **Header:** back on the left; on the right the streak pill and three icon buttons, left to right: What can I
   build?, Your journals, and **Go to at the far right**:
   - **Go to** — uses the **same icon as Read in the bottom bar** (`book.fill`, see `HomeView.swift` tab list) so
     readers recognise it. Opens the stage 27 Go to sheet showing the book list, so readers can skip the shelves.
   - **What can I build?** — the existing catalog, same destination as before.
   - **Your journals** — the existing journals shelf, same destination as before.
   Each 44 pt, themed, with an accessibility label. The search button is replaced by Go to (Go to has the search field).
2. **Remove the reading room section** and the bottom "What can I build?" card — both now live in the header.
3. **Order:** title "The Library" (drop the subtitle) → **Continue reading** card → **Volumes** card → filter
   chips → shelves → footer.
4. **Continue reading** when nothing is started: "Start here · Genesis 1" (same card).
5. **Volumes card:** the volumes shelf with "N of 1,189", and the Library growth folded in underneath (stage art,
   "Reading room · N volumes · N notes", progress bar, "<next stage> in N more"). The separate "Your Library"
   card is removed. Tapping the growth row keeps whatever the old growth card did (if nothing, leave it inert).
6. **Shelves:** each Bible section is **one horizontally scrolling row** — no wrapping onto extra shelves. The next
   spine peeks at the right edge. Use a lazy horizontal stack; keep scrolling smooth and make sure sideways
   swipes on a shelf don't fight the page's vertical scroll. "N of M chapters" sits right of the section name
   without overlapping long names.

## Tests
Update the Library tests for the new order and the header destinations; full suite passes.

## Report back
Clay screenshots of the Library top and a shelf scrolled sideways; tests; then finish the rest of Stage 28 as
planned and report everything together.
