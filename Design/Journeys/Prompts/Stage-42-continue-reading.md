# BUILD — Stage 42: Back to reading in one tap

**Branch:** `stage-42-continue-reading` (from `main` after Stage 41b). If it isn't checked out, or the tree has
uncommitted changes other than this prompt and the design files, stop and tell Rome. **Never commit.**

**Safety:** build and test on an **iPhone 17 Simulator only**. Check the Xcode destination before **every** build
and every test run; it has switched to "Rome Iphone" several times. Never use reset launch arguments on a device.
UI tests use `-uiTestStore`. `Secrets.xcconfig` holds API keys: never print it, copy it or mention its values.

**Project and signing changes: authorised for this stage only, exactly as listed in §B1.** A new widget extension
target, one App Group shared by the app and the widget, a URL scheme, and App Intents. Nothing else: don't change
`PL_TEAM`, `PL_BUNDLE_ID`, the signing style, other targets' settings or the SwiftData schema. If something else
seems needed, stop and ask.

## 0. Read first
- `AGENTS.md`; the Stage 37–41b sections of `NOTES.md` (theme tokens and `AppThemeChoice`, `Haptics`, the journal
  lock, `JournalSpotlight` and how `.journalSpotlight()` opens an entry from the app root, `-uiTestStore`).
- `Design/Journeys/DESIGN_SPEC.md` **§5** and the Stage 42 row of `Design/Journeys/BUILD_PLAN.md`.
- Mockups in `Design/Journeys/screens/11-continue-reading/`, each in Cream, Clay and Night, with exact sizes and
  text in `source/*.dc.html`:
  - `IslandContinue`: the Continue button above the main bar;
  - `IslandContinueBasket`: the same button sharing a row with the basket;
  - `Widgets`: small, medium and the two Lock Screen widgets.
  The island art in the mockups is a placeholder; the real island is unchanged.

**What already exists (reuse it, don't rebuild it):**
- `ReadingSuggestion.make(from:)` in `HomeView.swift` decides what to read next (`.continuing` or `.suggested`).
  The Library's Continue card uses it. The island button, widgets and Siri all use **this same rule**.
- `ReadingGate.wordsPerMinute` (200) and `bible.cachedChapter(...)` for the minutes estimate.
- `Streak.days(from:now:calendar:)` for the streak.
- `CollectAllButton` and its `.padding(.bottom, 92)` stack in `HomeView`.
- `JournalStore.preferredNotebook` for where a new entry goes.

**Files you may touch:**
- **Edited:** `HomeView.swift`, `MyApp.swift`, `Streak.swift` (move the pure maths only), `Info.plist`,
  `Config.xcconfig` (one new line, §B1), `Promised Land.xcodeproj`, the reset code in Settings (to clear the widget
  data), the places that save a chapter read or undo one (one call each to refresh widgets).
- **New:** a top-level `Shared/` folder (the project uses synchronized folders: add it as its own synchronized
  folder that belongs to both the app and the widget, not inside `Promised Land/`), a `Promised Land Widgets/`
  folder for the extension,
  `ContinueReadingButton.swift`, `AppLinks.swift` (link building and routing), `AppIntents.swift`,
  `VerseOfTheDay.json`, entitlements files, tests.

Read other files only if you must.

**Out of scope:** the reader, Library and journal screens themselves; journeys; Control Center controls; Live
Activities; interactive widget buttons; iPad-only layouts beyond "nothing breaks".

Work in **three checkpoints**. After each one:
1. Build, then run the **full** test suite on the Simulator. There are no expected failures any more (`LESSONS.md`
   L3). State the total; it must not drop (last total: 742).
2. Take screenshots in Cream, Clay and Night beside the mockups.
3. Update `NOTES.md`.
4. **Stop and report.** Don't commit.

---

## Checkpoint A — Continue button on the island, and links that open a chapter

### A1. The button (`IslandContinue`)
- A glass capsule (`IslandBarGlass`), 52 pt tall, just above the main bar, as in the mockup:
  - a 38 pt dark circle with the book icon (`theme.text` fill, `theme.onText` icon);
  - title **"Continue · John 4"** (16 pt, heavy);
  - second line **"3 of 21 chapters · about 6 min"** (12 pt, semibold, secondary colour).
- Text comes from `ReadingSuggestion`:

  | Case | Title | Second line |
  |---|---|---|
  | `.continuing` | "Continue · <Book> <n>" | "<read> of <total> chapters · about <m> min" |
  | `.suggested` | "Start · <Book> <n>" | "A place to begin" |

  - Use the book's display name the app already uses for a chapter (Psalms shows as "Psalm 23").
  - Minutes = words in that chapter ÷ `ReadingGate.wordsPerMinute`, rounded up, at least 1. Only when the chapter
    is already on the phone in the chosen translation (bundled or cached). **Never fetch online for this.**
    Without text, drop " · about <m> min".
  - "1 of 21 chapters" is fine; use "chapter" for a one-chapter book ("0 of 1 chapter").
- **Tap:** opens that chapter in the reader directly, the same reader the Library's Continue card opens. It does
  not walk through the Library. No haptic (it's navigation).
- VoiceOver: "Continue reading John 4", hint "Opens this chapter"; for `.suggested`, "Start reading Genesis 1".
- **Hidden** while editing the island, while `firstJourneyLibraryLocked` is true, while the clouds are up, and when
  there is no suggestion. It fades in and out with the main bar.
- At the largest text sizes: the title stays on one line, shrinks to 0.8 at most, then truncates the book name
  (never "Contin…"). The second line may drop to one line with truncation. The capsule never covers the main bar.

### A2. Sharing the row with the basket (`IslandContinueBasket`)
- When `CollectAllButton` shows, the basket and the Continue button sit **in one row**: basket on the left (16 pt
  inset), Continue 12 pt to its right, vertically centred together. Without the basket, Continue is centred.
- The collect summary toast still appears above that row. The produce "fly to basket" target
  (`collectTarget`) must still point at the basket after the change; check it.
- The row animates smoothly when the basket appears or disappears (Reduce Motion: no slide, just fade).

### A3. One way to open places from outside (`AppLinks.swift`)
- A tiny link format, custom scheme `promisedland`:
  - `promisedland://read/<bookID>/<chapter>` opens that chapter in the reader;
  - `promisedland://continue` opens whatever `ReadingSuggestion` gives right now;
  - `promisedland://journal/new` opens a new journal entry (`JournalEditor`, new page in
    `JournalStore.preferredNotebook`).
- Register the scheme in `Info.plist` (`CFBundleURLTypes`).
- Route links at the app root, the way `.journalSpotlight()` does: close whatever is presented first (editors save
  as they disappear), then open. Rules:
  - before onboarding is finished, a link just opens the app;
  - an unknown book, a chapter out of range or a malformed link just opens the app, with no error;
  - `journal/new` goes through the journal lock: if the lock is on, unlock first, as the Spotlight path does.
- The island button uses the same in-app route as `read/<bookID>/<chapter>`, so there's one way into the reader.

### A4. Tests
- Labels for `.continuing`, `.suggested`, with and without cached text, and the one-chapter wording.
- Minutes maths (rounding up, minimum 1).
- Link build and parse round-trip; bad links rejected.
- UI test (`-uiTestStore`, seeded so one book is started): the Continue button shows the right title; tapping it
  opens that chapter. A second UI test opens `promisedland://read/john/3` with `XCUIApplication.open(_:)` and
  lands in John 3.

---

## Checkpoint B — Widgets

**Changed 23 Dec:** build the verse-of-the-day list and its tests (§C1) in this checkpoint, before the snapshot
needs it. Before any project change, list the exact target, bundle ID, `Config.xcconfig` line, entitlements files,
`Info.plist` keys and `Shared/` membership, and stop for Rome's OK. Every test must pass (`LESSONS.md` L3).

### B1. Project changes (authorised)
- **Widget extension target** "Promised Land Widgets", iOS 26, same team setting as the app (`$(PL_TEAM)`), bundle
  ID `$(PL_BUNDLE_ID).widgets`, embedded in the app. Automatic signing, like the app.
- **App Group:** add `PL_APP_GROUP = group.$(PL_BUNDLE_ID)` to `Config.xcconfig` (so Tyler's local bundle ID gives
  him his own group). Both the app and the widget get an entitlements file with that one group, written as
  `$(PL_APP_GROUP)`. Add an `Info.plist` key `PLAppGroup = $(PL_APP_GROUP)` to both so code reads it from there;
  never hard-code the ID.
- No network entitlement or API keys in the widget. **The widget never goes online.**

### B2. What the app shares (`Shared/WidgetSnapshot.swift`)
- One small `Codable` snapshot written by the app to the App Group (a JSON file in the group container is
  preferred over defaults). Include a `version` number. Contents:
  - **reading days:** the local calendar days with at least one chapter read, as `yyyy-MM-dd` strings, last 400
    days only;
  - **continue:** book ID, chapter, display title ("John 4"), kind, read, total, minutes (optional);
  - **theme:** the `AppThemeChoice` raw value;
  - **verse of the day** for today and the next 6 days: date key, reference ("Psalm 23:1"), text, translation
    abbreviation.
- **No journal content, names or avatar ever goes in the snapshot.** It shows on the Lock Screen.
- Move the pure streak maths into `Shared/` (e.g. `StreakMath.days(from:now:calendar:)`) so the widget and app use
  the same code; `Streak.days` calls it. `StreakPill` stays where it is.
- The widget needs the theme colours: add a tiny `Shared/WidgetPalette.swift` with the Cream, Clay and Night values
  it uses (card, text, secondary, accent, line), plus a unit test proving they equal the `ReaderTheme` tokens.
- **Writing it:** one `WidgetSnapshotWriter` in the app, debounced (about 1 s), called when:
  - the app launches and becomes active, and when it goes to the background;
  - a chapter is saved as read, or a read is undone;
  - progress is reset (the snapshot is **deleted**, so widgets show their empty state);
  - the theme or translation changes.
  After writing, it calls `WidgetCenter.shared.reloadAllTimelines()`.
- Under `-uiTestStore` (and in unit tests) the writer uses a throwaway location, **never** the real App Group, and
  never reloads real widgets.

### B3. The widgets (`Widgets` mockup)
One `WidgetBundle` with two widgets, `StaticConfiguration`, all copied from the mockup:

| Widget | Families | Shows | Tap |
|---|---|---|---|
| **Continue** | `systemSmall` | flame + streak + "days"; "CONTINUE", "John 4", "about 6 min" | `promisedland://read/<book>/<chapter>` |
| | `accessoryCircular` | flame over the streak number | `promisedland://continue` |
| | `accessoryRectangular` | "Promised Land", "John 4 · 6 min" | `promisedland://read/<book>/<chapter>` |
| **Verse of the day** | `systemMedium` | left: "VERSE OF THE DAY", the verse (Literata if it's bundled in the extension, else the system serif), "Psalm 23:1 · ASV"; divider; right: streak, "CONTINUE", "John 4" | verse half → that verse's chapter; right half → Continue (use `Link`s) |

- **Timeline:** an entry for now and one at each of the next two local midnights, reload policy `.after` the next
  midnight. **The streak is worked out per entry from the reading days** with the shared maths, so it's right after
  midnight even if the app isn't opened (yesterday's read still counts today; it drops to 0 the day after). The
  verse changes at midnight from the 7 stored days.
- **Theme:** Cream, Clay or Night as chosen in the app; Match iPhone follows the system (Cream in light, Night in
  dark). Use `containerBackground` with the card colour. Lock Screen widgets use the system's single colour (no
  theme), with `widgetAccentable` where it fits.
- **Empty states:**
  - no snapshot (new install, or after reset): small/medium show "Promised Land" and "Open the app to start
    reading"; tap opens the app;
  - streak 0: the flame uses the secondary colour, as `StreakPill` does, and the number shows 0;
  - minutes unknown: drop "about … min" / " · 6 min".
- **Text sizes and privacy redaction:** check the largest widget text and the Lock Screen while the phone is
  locked (`.privacySensitive()` isn't needed: nothing private is shown).
- VoiceOver labels from the mockup: "Small widget: 12 day streak, continue John 4", "Streak 12 days",
  "Continue John 4", and for the medium the verse, its reference, then the Continue part.
- Widget gallery names and descriptions:
  - "Continue reading": "Your streak and the next chapter."
  - "Verse of the day": "A verse each day, your streak and the next chapter."

### B4. Tests
- Snapshot encode/decode, version, and that it never contains journal text.
- Streak per timeline entry: read yesterday → today shows the streak, the day after shows 0; read today → counts.
- Reset deletes the snapshot.
- `-uiTestStore` never touches the real App Group.
- Palette equals the `ReaderTheme` tokens.
- Widget views render for each family and theme without clipping (snapshot images through `ImageRenderer`, or
  Xcode previews; attach them to the report next to the mockup).

---

## Checkpoint C — Siri and Shortcuts (C1 moved into Checkpoint B)

### C1. Verse of the day
- `VerseOfTheDay.json`: **366 references**, one verse each (no ranges), as book ID, chapter, verse. Choose
  well-known, encouraging verses that stand on their own without the verses around them, from both testaments, with
  no book repeated more than 40 times. **References only, no verse text** in the file.
- Day N of the year uses entry N (day 366 only in a leap year; otherwise entry 366 is skipped).
- The verse text comes from the reader's chosen translation **only when it's already on the phone** (bundled, or
  cached by the app). Otherwise use the bundled **ASV** and label it "ASV". The label always names the translation
  actually shown.
- The app fills the next 7 days when it writes the snapshot (B2). It never goes online to do this.
- Add to `REVIEW.md`:
  - "Verse of the day list (366): Rome to review the references."
  - "Licensed translations (ESV, NIV, NLT, CSB) can appear in the verse of the day widget when the chapter is
    already cached. Check that Crossway's and API.Bible's terms allow showing a single cached verse in a widget,
    before release."
- Tests: 366 entries, every reference exists in the bundled ASV, no ranges, the per-book cap, the leap-year rule, the
  fallback to ASV, and the label.

### C2. Siri and Shortcuts (`AppIntents.swift`, app target)
- `ContinueReadingIntent`, title "Continue my reading": opens the app (foreground) and follows the
  `promisedland://continue` route.
- `NewJournalEntryIntent`, title "New journal entry": opens the app and follows `promisedland://journal/new`,
  through the journal lock.
- An `AppShortcutsProvider` with phrases that include `\(.applicationName)`, e.g. "Continue my reading in
  \(.applicationName)", "Keep reading in \(.applicationName)", "New journal entry in \(.applicationName)",
  "Write in my \(.applicationName) journal". Short titles and SF Symbols (`book.fill`, `square.and.pencil`).
- These show up automatically in Spotlight, Shortcuts and the Action button list; no extra UI.
- Intents never read or speak journal content or verse text.
- Tests: each intent's `perform()` produces the right route (call the router through a test hook, not the UI), and
  the provider lists both shortcuts.

### C3. Final checks
- Everything from A and B still works.
- Report how Rome can check on his iPhone: adding each widget, the Lock Screen widgets, "Hey Siri, continue my
  reading in Promised Land", the Action button, and a widget after midnight.
- Note anything about the App Group that Rome or Tyler must do in Xcode on their own machines (e.g. signing in
  under Signing & Capabilities so Xcode registers the group), in plain words.

## Report (each checkpoint)
As `AGENTS.md` §9: what changed, files touched, test total, screenshots beside mockups, anything noticed but not
fixed, and anything you were unsure about. **Don't commit.**
