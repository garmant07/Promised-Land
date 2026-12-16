# BUILD — Stage 37: Themes on every screen + character presets

**Branch:** `stage-37-app-themes` (already created from `main` after Stage 36). If it isn't checked out, or the tree
has uncommitted changes other than this prompt, stop and tell Rome. Never commit, never change signing, keys,
entitlements or the SwiftData schema.

## 0. Read first
- `AGENTS.md`; `NOTES.md` (the reader theme and status bar notes from Stages 27–35).
- `Design/Journeys/README.md`, `DESIGN_SPEC.md` §1 and §7, and the Stage 37 row of `Design/Journeys/BUILD_PLAN.md`.
- Mockups: `Design/Journeys/screens/8-app-themes/` and `source/IslandNav*.dc.html`, `source/ThemePicker*.dc.html`.
  The `source/` files hold the exact colours, sizes and opacities.
- `Design/BibleReader/DESIGN_SPEC.md` §1–2: the theme tokens. **Never edit anything in `Design/`** except the one
  inventory file named in Checkpoint B.

Work in **three checkpoints**. After each one: build, run the full test suite (the known
`QuestionCitationTests.entireCorpus` failure is expected), take Simulator screenshots in Cream, Clay, Night and Match
iPhone (light and dark), update `NOTES.md`, then **stop and report**. Don't commit.

**Out of scope:** the Haptics row in Appearance (Stage 38), verse taps, journal, journeys data, and any change to the
island renderer, sky, sea, ground, Places, sprites or `Earthy`/`IsoMath` colours.

---

## Checkpoint A — the setting, Match iPhone, island bars, character presets

### A1. One shared theme choice
- Keep the stored key `ReaderSettings.theme` (`"reader.theme"`). It now holds one of `system`, `cream`, `clay`,
  `night`. Add a small `AppThemeChoice` enum (`system`, `cream`, `clay`, `night`) in `ReaderTheme.swift`, with a
  function that turns the choice into a `ReaderTheme`: Match iPhone gives Cream when the iPhone is light and Night when
  it's dark.
- **One resolved theme for the whole app.** Resolve it once at the app root (`MyApp.swift`) and pass it down as a
  SwiftUI environment value (for example `\.appTheme`). Replace every
  `@AppStorage(ReaderSettings.theme) … ReaderTheme(rawValue: themeRaw) ?? .cream` read with that environment value.
  Otherwise `"system"` silently becomes Cream. There are about 14 such reads today:
  `ReadingQuestionView`, `Bible/BibleViews`, `LibraryHubView` (3), `ReadingViews` (2), `BookOpeningPage`,
  `ContinuousReaderView` (4), `ReaderTheme` (`ReaderAppearanceScheme`) and `IslandCharacters`. Search for any others.
  Views that **write** the choice still write the key.
- **Trap: reading the iPhone's appearance.** The root applies `preferredColorScheme`, and on the island it forces the
  sky's scheme (`IslandSkyStatusBar`). So SwiftUI's `colorScheme` inside the app is *not* the iPhone's setting. Read the
  real appearance from the system, not from inside the overridden window (for example the screen's or window scene's
  original trait collection), and update live when the iPhone switches light/dark, including while the app is open and
  on iPad with several windows. Add a test for the resolver (light → Cream, dark → Night, fixed choices ignore the
  iPhone).
- The status bar rule is unchanged: dark icons on Cream, light on Clay and Night, and the sky rule on the island.
  System alerts, confirmation dialogs and menus follow the same scheme (light on Cream, dark on Clay/Night).
- **Default and existing users:** on first launch after this update, if the key has never been set:
  `StorageKeys.hasOnboarded == true` → store `cream` (their look doesn't change); otherwise → store `system`.
  A user who already picked a theme keeps it. Run this once, before the first screen draws. Test both cases.

### A2. Where it's chosen (mockup `ThemePicker`)
- **Settings › Appearance:** a new section at the top of Settings, with title **THEME** and four tiles:
  **Match iPhone** (the split Cream/Night "Aa" tile, with the subtitle "Cream by day, Night when your iPhone is dark"),
  Cream, Clay and Night. The selected tile has the accent ring and a check. Below the tiles is the note "Your theme colours the
  whole app. On the island, only the bars change; the island stays as it is." Copy the text exactly. Leave out the
  FEEL / Haptics row; that's Stage 38. Put it in `SettingsView.swift` / `SettingsExtras.swift`.
- **Reader Aa panel** (`ReaderPopovers.swift`): the THEME row gets the same four choices, with Match iPhone first.
  Use the same small split tile and keep the panel's current sizes. It must still fit on an iPhone SE width and at
  large Dynamic Type sizes.
- **Library theme button** (`LibraryHubView.swift` ~line 120, `theme.next`): it keeps cycling Cream → Clay → Night.
  If Match iPhone is on, the first tap goes to the theme after the one on screen and turns Match iPhone off.
- Every place changes the whole app at once, with no relaunch, and every open sheet updates too.

### A3. Island bars (mockup `IslandNav`, `HomeView.swift` only)
- Only the **status chip** (streak · places, ~line 515), its **toast** capsule and the **`MainBar`** (~line 1085)
  change. Use the system glass (`glassEffect`, iOS 26) tinted with the theme's card colour at the mockup's opacity
  (Cream ≈ 66 %, Clay ≈ 70 %, Night ≈ 72 %), with a 1 pt light edge and a soft shadow as in `IslandNav*` source.
  Icons and labels use `theme.text`. The selected `MainBar` item follows the mockup: fill and label colours come from
  the theme tokens, never `primaryBrown`/`onPrimary`. With **Reduce Transparency** on, use a solid `theme.card` fill.
- Nothing else on the island changes. Compare your screenshots with the three rows in `8-app-themes/`: the island has
  to be pixel-identical between themes except the bars.

### A4. Character presets (D11, `AvatarParts.swift`)
- Add `SkinTone.lighterTan` `#DBA67E` (shown between `warm` and `tan`) and `HairColour.black` `#2E2420` (shown
  first). Only add new cases with new raw values. Don't rename or reorder raw values, so saved avatars still decode.
  Add a test that decodes an old saved avatar.
- In `AvatarPresets.config(for:)`:
  - **Skin:** `tan` for abraham, moses, samson, david, jonah, jesus, paul; `lighterTan` for sarah, ruth, mary,
    solomon, daniel, john.
  - **Hair colour:** `black` for everyone except david (keeps `auburn`) and abraham and moses (keep `white`).
  - Change nothing else (styles, beards, head coverings).
- Players' own avatars stay as they are. The avatar creator just shows the two new swatches. Check that the swatch
  rows still fit on an SE width.

---

## Checkpoint B — inventory, then convert every screen

### B1. Inventory (write it first)
Create `Design/Journeys/THEME_INVENTORY.md`. It's the only file you may create or edit in `Design/`. It lists every
screen, sheet, alert, popover, menu, card and overlay **outside the reader** that uses fixed colours: the app palette
in `Theme.swift` (`Color.cream`, `card`, `sand`, `bodyText`, `secondaryText`, `primaryBrown`, `onPrimary`, …),
`Color.white`/`.black`, system backgrounds (`systemBackground`, default `Form`/`List` backgrounds, toolbar and
navigation bar backgrounds), `.preferredColorScheme(.dark)`, and `Color(hex:)` literals. Group it like the plan:
Settings · onboarding and avatar creator · Library · journals · journeys and world map · place cards and interiors ·
quizzes and reflections · celebrations and reveals · friends and groups · share views · other. For each one give
file:line and what it uses.
Mark two kinds of entry separately: **(a) island drawing**, which never changes, and **(b) intentional fixed looks**
(full-screen dark celebration backdrops such as `BookDoneView` and `RereadEndView`, the share *image* styles in
`VerseShareSheet`). Don't convert (b). List them for Rome to decide.

### B2. Convert
Move every entry that isn't (a) or (b) to the resolved theme's tokens, using this mapping:

| Old | New |
|---|---|
| `Color.cream` as a page/screen background | `theme.page` |
| `Color.card` / cards, rows, sheets | `theme.card` |
| `Color.sand`, chips, segmented backgrounds, fields | `theme.chip` (fields: `theme.field`) |
| `Color.bodyText` | `theme.text` |
| `Color.secondaryText` | `theme.secondary` (supporting copy: `theme.detail`, hints: `theme.faded`) |
| `primaryBrown` as a filled primary button | fill `theme.text`, label `theme.onText` (the reader's Done style) |
| `primaryBrown` as a link, tint or icon colour | `theme.accent` |
| `Color.onPrimary` | `theme.onText` |
| dividers, borders | `theme.line` |

- **Content colours stay:** book colours, journal notebook colours, highlight colours, terracotta/olive/lavender/
  wheat/water used as illustration or tags, crowns, produce. When one of them is used as **text or an icon** on a
  themed background and fails contrast in a theme, keep the colour on a chip or use `theme.text` for the label.
  Don't invent new colours.
- `Form`/`List`: hide the system background and use `theme.page`/`theme.card` rows. Navigation and toolbar
  backgrounds use `theme.page`.
- Use the existing tokens. Only if something genuinely has no token, add a named one to `ReaderTheme` with all three
  values, and list it in the report.
- Remove `Theme.swift` colours only if nothing outside the island uses them anymore. Otherwise leave them.

---

## Checkpoint C — contrast, full pass, notes

1. **Contrast test** (new `Promised Land Tests/AppThemeContrastTests.swift`, using `HighlightPalette.luminance`):
   for every theme, check each text/background pair used on the converted screens: text, secondary, detail, faded and
   accent on page, card and chip; onText on text; and every content colour that ends up used as text. Body text and
   controls need 4.5:1, large titles 3:1. If a pair fails, fix where it's used, not the token values, unless Rome
   agrees.
2. **Full pass** in Cream, Clay, Night and Match iPhone (toggle the Simulator appearance while the app is open), on an
   iPhone 17, an SE-size iPhone and an iPad: every screen in the inventory, plus alerts, menus and sheets. Check for
   wrong colours, unreadable text and white flashes when sheets open. Also check the largest Dynamic Type size and
   Reduce Transparency.
3. Screenshots of each inventory group in each theme.
4. Update `NOTES.md`: the theme choice and default rule, the environment value, the Match iPhone trap, and "new
   screens use the theme tokens from the start". Update `REVIEW.md` only if content changed (it shouldn't).

Then report as `AGENTS.md` §9 describes: what changed in each checkpoint, files touched, test results, screenshots,
the list of (b) items for Rome to decide, anything left, and a suggested commit message
(`Themes: Cream, Clay, Night and Match iPhone on every screen; character presets match the new art`). Don't commit.

---

## Clarifications (15 Dec, Rome)
1. **ThemePicker tiles:** the `source/ThemePicker*.dc.html` files are the reference. Use their tile details
   ("Aa" lettering and sample lines) in every theme. The Clay and Night PNGs are missing them by mistake.
2. **Selected MainBar item:** the IslandNav mockups only show the bar with nothing selected. When a sheet is open
   and its item is selected, use a `theme.text` fill with `theme.onText` icon and label, keeping today's shape
   (18 pt rounded rectangle). Unselected items have no fill and use `theme.text`.
