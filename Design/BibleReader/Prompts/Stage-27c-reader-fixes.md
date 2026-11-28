# BUILD — Stage 27 final fixes

**Branch:** stay on `stage-27-reader-look` (still uncommitted; keep building on it). Same rules as before.

## Design changes since your last pass (mockups and DESIGN_SPEC.md already updated — re-read them)
- **Clay accent is now `#FFDDC9`** (was `#FFD0B5`) so small verse numbers pass 4.5:1 on the Clay page.
  Use it for Clay verse numbers, the drop capital and every other Clay accent. Remove the cream
  verse-number workaround. Update the contrast test.
- **Clay search field** (chapter sheet and Go to): page colour `#8C5847` with a 1 px `#A87563` border,
  cream text; placeholder in the secondary text colour. See `PolishChapters-Clay`, `Jump-Clay`.

## Fix these (from your NOTICED list and Rome's review)
1. **Controls come back on a small scroll up.** About 10–12 pt of upward scrolling, or a single tap
   on the text, brings the top bar and pill back. Scrolling down more than ~20 pt hides them.
   Ignore the bounce at the very top and bottom. Reduce Motion: fade.
2. **Chapter sheet bottom sliver:** the sheet must fully cover the screen bottom (no page text
   showing below it) at every height it can take.
3. **End-of-chapter area** (finish button, Next chapter, copyright line): until the stage 29 redesign,
   restyle them with the reader theme tokens so they sit correctly on Clay and Night — no
   cream-theme cards or system colours. Keep behaviour exactly the same. Check against the colours in
   `PolishEnd`, `PolishEnd-Clay`, `PolishEnd-Night` (colours only; layout is stage 29).
4. **Library footer:** it must name the selected translation (e.g. "BSB is built in and works
   offline"), and say nothing about built-in text for API translations.
5. **Check the two unverified items** on the Simulator:
   - Psalm 119 wrapped poetry lines (hanging indent) — matches `FmtPsalm` / `FmtAcrostic`.
   - Back from a reader opened from the **island** returns to the island in one tap after visiting
     several chapters. If `-openChapter` doesn't open the reader, open it from the island by tapping
     through, or fix the launch option (it's DEBUG-only).

## Report back
Per item: what changed. Clay screenshots of the reading screen (verse numbers), chapter sheet, the end
of a chapter, and Psalm 119 with wrapped lines. Tests and results. Then Rome re-tests and commits.
Suggested commit message: `Reader: continuous scroll, themes, formatted passages and fast navigation`.
