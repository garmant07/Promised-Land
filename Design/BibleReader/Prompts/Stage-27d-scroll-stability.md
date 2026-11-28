# BUILD — Stage 27: smooth, stable scrolling

**Branch:** stay on `stage-27-reader-look` (uncommitted; keep building on it). Same rules as before.
Read `DESIGN_SPEC.md` §3 again — the focus-mode, verse-counter and smoothness rules were just added.

## What Rome saw on his iPhone (screen recording, Deuteronomy 10, BSB, Cream, Sans)
1. **Scrolling is slightly jittery.**
2. **At the bottom of the chapter the app is unstable:** the top bar and verse pill flash in and out
   repeatedly and the text jumps up and down by a few lines, without him touching the screen much.
3. Near the end the pill reads "Verse 14 of 22" / "Verse 16 of 22" while verse 22 and the finish button
   are on screen.

## Most likely causes (confirm before fixing, and say what you found)
- **Feedback loop at the end:** showing/hiding the controls changes the content's insets, padding or
  safe area → the scroll offset shifts → that shift is read as a user scroll → the controls toggle again.
- **Per-frame work while scrolling:** writing `@State` on every scroll offset change (offset, visible
  verse, progress, bar visibility), `GeometryReader`/preference keys on every row, or the TextKit drop-cap
  view re-measuring, causing the whole lazy stack to re-evaluate each frame.
- **Row height estimates:** lazy rows whose height changes after first layout make the list jump.

## Fix
1. **Controls never move the text.** They're an overlay. The scroll content has fixed top and bottom
   insets equal to the controls' full height, whether they are visible or not. Toggling must not change
   any padding, inset, safe area or content size.
2. **Toggle only on real user scrolling.** Use the scroll phase (`onScrollPhaseChange` / interacting) and
   ignore offset changes from layout, content size changes, programmatic scrolls and the bounce. At least
   0.3 s between toggles. When the end of the chapter (finish area) is in view, show the controls and stop
   toggling.
3. **No per-frame state writes.** Read scroll geometry with `onScrollGeometryChange` mapped to coarse
   values, and write state only when the value crosses a threshold or the verse number changes. No
   `GeometryReader` per row. Rows are `Equatable` with stable ids, so unchanged rows don't re-render.
4. **Stable row heights.** Measure the TextKit drop-cap paragraph once per width/size/theme and cache it;
   never resize it during scrolling. Make sure each block's height is final on first layout.
5. **Verse counter:** the verse at the reading line (about one third down the screen); when the end of
   the chapter is visible it shows the last verse ("Verse 22 of 22"). Update only when the number changes.

## Measure (required)
- On the Simulator **and, if you can, Rome's iPhone**, in the Release configuration: use Instruments
  (SwiftUI + Animation Hitches) while flick-scrolling Deuteronomy 10 and Psalm 119 top to bottom.
  Report hitch count/time before and after. Say clearly if no device was measured.
- Add a test that toggling the controls doesn't change the content insets, and a test for the verse
  counter at the end of a chapter.

## Report back
The causes you found, what you changed, before/after measurements, tests. Then Rome re-tests on his
iPhone: flick-scroll a long chapter, stop at the bottom and leave it still for 10 seconds — nothing should
move or flash — then commits.
