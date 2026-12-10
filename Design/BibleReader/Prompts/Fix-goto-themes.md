# FIX — Go to sheet follows Clay and Night themes

**Branch:** `fix-goto-themes` (from an up-to-date `main` after stage 32). If it isn't checked out, or the tree has
uncommitted changes, stop and tell Rome. Never commit signing, scheme or `project.pbxproj` changes, or keys.

## Read first
`AGENTS.md`; `Design/BibleReader/README.md`; `DESIGN_SPEC.md` §1 (themes) and §9; open
`screens/3-find-share-help/Jump.png`, `Jump-Clay.png`, `Jump-Night.png` and their `source/*.dc.html`.

## The bug
In Clay and Night the Go to sheet ignores the theme — most visible when opened from the Library header shortcut:
- the sheet background stays system light grey;
- "Go to" is black;
- the header is a square-cornered brown block inside the grey sheet;
- the book rows sit on grey with brown dividers;
- chapter counts are nearly invisible;
- the section headings ("THE LAW", "HISTORY", "GOSPELS" with "x of y chapters") don't show.
Cream looks right.

## Fix
- The whole sheet uses theme tokens: presentation background = theme page colour; no system grey anywhere.
- Title, rows, counts, headings and dividers use the theme's text, muted and line colours, exactly as in
  `Jump-Clay` / `Jump-Night`. The expanded book card stays a rounded card; Seed to Harvest tiles unchanged.
- Check every way Go to opens: Library shortcut, the reader's chapter title, Go to from the book page; all three
  themes; switching theme while the sheet is open.
- Add a contrast test for the sheet's text in all three themes.

## Finish
Build, run all tests (the citation-corpus failure is known). Compare Simulator screenshots side by side with the
three mockups and list any difference. Add a NOTES entry. Don't commit; report back.
