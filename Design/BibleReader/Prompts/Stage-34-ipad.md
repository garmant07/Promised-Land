# BUILD — Stage 34: iPad

**Branch:** `stage-34-ipad` (from an up-to-date `main`). If it isn't checked out, or the tree has uncommitted
changes, stop and tell Rome. This is the **only** stage allowed to turn iPad on (AGENTS.md platform rule; Rome
approved 11 Dec). Never commit signing, scheme or key changes. The `project.pbxproj` change in this stage is
only the device family and iPad orientation settings — list exactly what changed in your report.

## 0. Read first
1. `AGENTS.md` (platform rule — update it in this stage, see §4); `NOTES.md` on the reader (26–33), Library (165),
   island rendering and performance, the reading gate.
2. `Design/BibleReader/README.md`, **`DESIGN_SPEC.md` §11 iPad** (new), plus §3, §5b, §8, §9.
3. **Open every image in `screens/7-ipad/`** (Cream, Clay, Night; portrait and landscape) and its `source/*.dc.html`.
   The yellow sticky notes on each board are part of the spec.

## 1. Investigate first, then report before building
- Every screen and sheet in the app, and how each one would behave in regular width today (list them).
- How layout can switch on **window width** (size classes / geometry) rather than device, so one-third, half,
  Slide Over and Stage Manager windows get the iPhone layout under ~700 pt.
- How the island canvas scales and whether pinch-zoom / pan / double-tap reset fit the existing renderer and its
  performance work; memory at iPad sizes.
- How sheets become popovers (Aa, translation picker, chapter picker, verse menu) and centred cards (Go to,
  search, share, note, tips, celebrations, character) on iPad while staying sheets on iPhone.
- Per-orientation reader text size: where the setting lives and how to store a separate iPad portrait/landscape
  value without changing iPhone.
- Keyboard: where to attach shortcuts (reader, questions, search, note) and how hold-to-finish can accept a
  trackpad click-and-hold and a held Space/Return.
- The exact `project.pbxproj` / Info.plist changes needed for iPad: device family 1,2, all four orientations,
  multitasking (no `UIRequiresFullScreen`), launch screen.
If the answers change the plan, stop and report. Otherwise continue.

## 2. Build (follow the mockups exactly; all three themes; theme tokens only)
1. **Turn iPad on** with every orientation and multitasking size. Mac Catalyst stays off.
2. **Width-based layout**: under ~700 pt window width use the iPhone layout everywhere; wider uses the iPad layout.
   Rotating/resizing keeps the reading position, open sheet state and scroll positions.
3. **Reader** (§11): margins, per-orientation default text size (22 / 26 pt), 50 pt top-bar buttons, slimmer
   counter, finish panel, welcome-back pill — exactly as the boards.
4. **Popovers**: Aa, translation picker, chapter picker, verse menu (+ ⋯ → colour sheet in place).
5. **Centred cards**: Go to + search, share (share sheet as popover from Share), note/reflection, first-time
   tips, celebrations, character joins (confetti full screen).
6. **Questions, book page, Library, island** as their boards (Library spines 60 pt / 19 pt / 13 pt; slim landscape
   row; island keeps its shape with pinch-zoom, pan, double-tap reset).
7. **Every other screen** (profile, journals, catalog, character creator, Place details, settings, offline,
   loading, text layout, Psalms/short book pages): readable width (max ~700 pt) centred, or a centred card. No
   plain stretching.
8. **Keyboard and trackpad** as §11, with the ⌘-hold shortcut overlay, hover effects, and hold-to-finish by
   click-and-hold or held Space/Return.

## 3. Must not change
iPhone layouts and behaviour (compare screenshots before/after on an iPhone simulator), reading counts, the
gate, rereads, highlights, notes, translations, saved data. No schema change.

## 4. Finish
- Update `AGENTS.md` platform line: iPhone and iPad, all orientations and multitasking; Mac Catalyst off.
- Tests: layout choice by width (e.g. 375, 507, 694, 744, 1024, 1366); per-orientation text size storage;
  keyboard shortcut handlers; hold-to-finish with keyboard; popover vs sheet choice by width.
- Build and run all tests (citation-corpus failure is known). Simulators: iPad Pro 13" and iPad mini, portrait
  and landscape, Split View ⅓ / ½ / ⅔, Slide Over, Stage Manager resize; every board in `7-ipad` in all three
  themes; iPhone 17 regression pass. **Archive and validate** a Release build for the App Store (the earlier
  iPad validation failure must not return) — report the result.
- Update `NOTES.md`. List every difference from the mockups; if something can't match, stop and tell me why
  instead of choosing your own version. Don't commit; report.
