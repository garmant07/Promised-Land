# BUILD — Stage 41b: Profile and Settings, simplified

**Branch:** `stage-41b-profile-settings` (from `main` after Stage 41). If it isn't checked out, or the tree has
uncommitted changes other than this prompt and the design files, stop and tell Rome. Never commit, never change
signing, keys, entitlements or the SwiftData schema.

**Safety:** build and test on an **iPhone 17 Simulator only**. Check the Xcode destination before **every** build.
It has switched to "Rome Iphone" several times. Never use reset launch arguments on a device. UI tests use
`-uiTestStore`.

## 0. Read first
- `AGENTS.md`; the Stage 37–41 sections of `NOTES.md`: theme tokens, `Haptics`, the journal lock and Spotlight
  switches, and the reading-strictness and Kids rules.
- `Design/Journeys/DESIGN_SPEC.md` **§8** and the Stage 41b row of `Design/Journeys/BUILD_PLAN.md`.
- Mockups: `Design/Journeys/screens/13-profile-settings/`:
  - `ProfileTop` and `ProfileBottom`;
  - `SettingsTop` and `SettingsBottom`.

  Each is in Cream, Clay and Night, with exact sizes and text in `source/*.dc.html`. **Copy every label and
  explanation exactly.** Character pictures in the mockups are placeholders: use the player's real avatar and each
  journey character's real art.

**Goal:** a high school student can find any setting fast. **No setting or feature is removed.** Things are
regrouped, relabelled and given one-line explanations.

**Files you may touch:**
- **Edited:**
  - `ProfileView.swift`
  - `SettingsView.swift`
  - `SettingsExtras.swift`: `SettingsPreferencesSection`, `ReadingStrictnessSection`, `JournalPrivacyView`,
    `AppAppearanceView`; keep `DebugToolsSection` as it is.
  - `Bible/BibleViews.swift`: `BibleTextSettingsSection`, only to reuse its picker from a row.
  - `StatsView.swift`, only if something moved there is missing.
- **New, if useful:** `SettingsRows.swift`, the shared row (icon, label, explanation, value or switch, chevron), and
  `AboutView.swift`.
- **Tests.**

Read other files only if you must.

**Out of scope:** the theme screen's design (`ThemePicker`, unchanged), the journal itself, journeys, and anything
on the island.

Work in **two checkpoints**. After each one:
1. Build, then run the full suite on the Simulator. The known `QuestionCitationTests.entireCorpus` failure is
   expected. State the total; it must not drop.
2. Take screenshots in Cream, Clay and Night beside the mockups.
3. Update `NOTES.md`.
4. **Stop and report.** Don't commit.

---

## Checkpoint A — Settings (`SettingsTop`, `SettingsBottom`)

### A1. One row style
- Each row has a 32 pt rounded icon tile on the left, then the label, with a short explanation under it in the
  secondary colour.
- On the right, a row has one of:
  - a value, then a chevron;
  - a switch;
  - a chevron alone.
- Rows sit in rounded cards under small capital group titles, as in the mockup. They use theme tokens only, and
  the switches use the existing `ReaderTheme.switchOnHex`/`switchOffHex`.
- Every row is at least 52 pt tall and fully tappable. VoiceOver reads the label, the explanation and the value or
  state. At the largest text size, rows grow and nothing is cut off.

### A2. Groups, in order, with today's features behind each row

| Group | Row | What it does |
|---|---|---|
| **LOOK AND FEEL** | Appearance | Value: the current theme (Match iPhone, Cream, Clay or Night). Opens today's `AppAppearanceView` unchanged. |
| | Haptics | Switch. The same setting as the Feel switch inside Appearance; both stay in sync. |
| **READING** | Bible translation | Value: the current translation, e.g. ASV. Opens today's translation list (`TranslationPickerView` or the existing picker), with the same online and offline notes. |
| | Always answer chapter questions | Switch: today's **Strict mode** (same key). **Keep the Kids rules exactly**: on an Under 13 profile it defaults on, and turning it off needs the existing grown-up check. |
| **JOURNAL** | Lock journal with Face ID | Switch, with all current rules: Face ID to change it, and disabled without a passcode, with that explanation. |
| | Show in iPhone search | Switch. Explanation: "Find entries by title or by words inside them. Hidden while locked." |
| | *(footer)* | Under the card, from the mockup. **Remove** the "Journal privacy" row and its separate screen (`JournalPrivacyView`); nothing else uses it. |
| **YOU** | Edit your character | Opens today's avatar editing flow. |
| | Age group | Value: "Under 13", "13–17", "18 and over" or "Not set". Opens a picker with the same options and key. Any rule tied to Under 13 keeps working. |
| | Reading unlocks apps | Switch, same key. Explanation: "Coming later. Nothing is limited yet." |
| **HELP** | Show the welcome again | Same action as today. |
| | About Promised Land | Opens a new simple **About** page: today's "About" card content, word for word. That's the translation notices (`BibleTranslationNoticesView`), the privacy text, and the typeface licence line, plus the app version. Use the theme tokens. |
| **START OVER** | Reset reading progress | Red label. Explanation: "Clears chapters read, quizzes and memorised verses. Your journal is kept." It shows today's confirmation dialog, with today's wording and `Haptics.deleteConfirmed`, and runs today's reset. **Don't change what reset clears.** |

- Under the last card goes the line "Promised Land 1.0 · Your reading, island and journal stay on this iPhone." Use
  the real version number.
- `DebugToolsSection` stays at the very bottom, in DEBUG only, unchanged.
- The top bar is "Settings" with **Done**, as today.

### A3. Tests
- Every row exists, in order, with its label and explanation.
- The Haptics row and the Appearance screen's switch share one value.
- "Always answer chapter questions" writes the same key as before, and still needs the grown-up check on Under 13.
- Reset still asks first and still keeps the journal.
- The About page shows the translation notices.
- The removed privacy screen leaves no dead links.

---

## Checkpoint B — Profile (`ProfileTop`, `ProfileBottom`)

### B1. Top bar
- On the left, a **labelled Settings button**: a capsule with a gear and the word "Settings". It opens Settings, as
  the gear does today.
- **Done** on the right.

### B2. Character card
- The avatar on its sand plot (tapping it edits the character, as today), then the name.
- Under the name: "Reading since <Month Year>", from the earliest saved chapter read. Hide it when nothing has been
  read.
- **Edit avatar** and **Share**, the same actions as today. They stack at the largest text sizes, as today.

### B3. Four tiles, 2 × 2

| Tile | Shows |
|---|---|
| day streak | the current streak |
| chapters this year | chapters read this year |
| of the Bible | the % read |
| places on your island | today's "places begun" |

- Each tile has a small accent icon, a big number and a label.
- At accessibility text sizes the tiles become one column.

### B4. Scrolled part
- **Your journeys:**
  - "2 of 13 done";
  - the explanation "Follow a person through the Bible. Tap one to open their journey.";
  - a horizontally scrolling row of the 13 characters, with their real `char_*` art in circles and names under
    them. Completed journeys are in full colour; the rest are faded.
  - Tapping a character opens their journey, as the Characters shelf does today.
- **Crowns:** the gold crown tile, "N earned · read a whole book again to earn one", and **See your crowns** and
  **Throne room**. Keep today's rules for when the throne room shows.
- **Then three rows** in the Settings row style, each with its mockup explanation:
  - **Reading history**: today's `StatsView`;
  - **Your basket**;
  - **Edit island** (only where it shows today).
- **Moved:** the "Most-read books" card and the rereads and journeys tiles leave the Profile. Check that
  `StatsView` already shows rereads and most-read books (it does today). Add nothing to it unless something is
  missing.

### B5. Tests and checks
- **Tests:**
  - "Reading since" uses the earliest read, and is hidden with no reads;
  - the four tile values;
  - the journeys count;
  - each row opens the right screen;
  - the Settings button opens Settings.
- **Checks:**
  - screenshots beside the mockups in all three themes;
  - the largest text size on an SE width;
  - VoiceOver labels for the Settings button, the tiles and the journey circles.

Update `NOTES.md`:
- the row style;
- the new Settings order;
- that the privacy screen was removed;
- the Strict-mode rename (same key);
- what moved off the Profile.

Then report as `AGENTS.md` §9 describes:
- files touched and the total test count;
- screenshots;
- anything for Rome to decide;
- a suggested commit message (`Profile and Settings: simpler layout with clear labels`).

Don't commit.

---

## Clarification (17 Dec, Rome)
**Keep today's behaviour for "Always answer chapter questions".** It's a plain switch on the same key, off by
default for every profile, Kids included, with **no** grown-up check. The Kids rules were removed earlier (NOTES
~line 875). Ignore this prompt's mentions of a Kids default or grown-up check, and record the correction in NOTES.
