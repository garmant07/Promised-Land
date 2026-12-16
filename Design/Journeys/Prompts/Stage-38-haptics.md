# BUILD — Stage 38: One haptics helper and the Feel switch

**Branch:** `stage-38-haptics` (already created from `main` after Stage 37). If it isn't checked out, or the tree has
uncommitted changes other than this prompt, stop and tell Rome. Never commit, never change signing, keys,
entitlements or the SwiftData schema.

## 0. Read first
- `AGENTS.md` and the Stage 37 section of `NOTES.md` (theme tokens, `@Environment(\.appTheme)`).
- `Design/Journeys/BUILD_PLAN.md`: the Stage 38 row and the **Haptics map**. The map is the spec for this stage.
- `Design/Journeys/DESIGN_SPEC.md` §1 (last bullet) and §2.
- Mockup: `Design/Journeys/screens/8-app-themes/ThemePicker*.png` and `source/ThemePicker*.dc.html` (the FEEL
  section).

Work in **two checkpoints**. After each one: build, run the full test suite (the known
`QuestionCitationTests.entireCorpus` failure is expected), update `NOTES.md`, then **stop and report**. Don't commit.

**The rule (from the map):** haptics confirm something the user **did** or **earned**. Nothing fires on its own, and
nothing fires while scrolling.

**Out of scope:** verse tap-select (Stage 39), journal pin, swipe and move (Stages 40–41), widgets, sounds, and any
visual change other than the Feel row.

---

## Checkpoint A — the helper, the switch, existing haptics moved over

### A1. `Promised Land/Haptics.swift` (new)
- One small `Haptics` type with one named event per row of the map:
  `selection` (verse select/deselect), `confirm` (highlight applied, entry saved, journal pinned, swipe threshold),
  `holdTick(progress:)` and `holdComplete` (hold to finish), `answerRight`, `answerMissed`, `celebrate(_ kind:)`
  (chapter complete, book done, character unlocked, crown), `place` (placing/growing on the island), `streakKept`,
  `deleteConfirmed`.
  Feels as in the map:
  - selection tick;
  - light tap;
  - success;
  - a **soft tap** for a missed answer (never an error buzz);
  - soft thud;
  - double light tap;
  - warning.
- Expose both a call (`Haptics.play(.confirm)`) and a SwiftUI form, so views can use either. The SwiftUI form is a
  view modifier wrapping `.sensoryFeedback`, with the same on/off check.
- **Celebration pattern:** one Core Haptics pattern per `celebrate` kind, short (under 1 s), building to one strong
  tap. Give each call a start delay so the strongest tap lands with the animation's peak. Keep one shared
  `CHHapticEngine`, start it lazily, and restart it after it resets or stops. On hardware without haptics (iPad,
  Simulator) do nothing, with no errors or log noise.
- **The switch:** `@AppStorage("settings.haptics")`, default **true**. When it's off, nothing plays, Core Haptics
  included.
- **The iPhone's System Haptics switch always wins.** UIKit/SwiftUI feedback already respects it. Check whether
  Core Haptics patterns also stop when System Haptics is off on a real device. If you can't confirm it, say so in the
  report. Don't invent a workaround.
- Main-actor, no third-party code. Add `HapticsTests.swift` with a fake player: switch off → nothing plays; each
  event maps to the feel in the map; a missed answer is never `.error`.

### A2. Settings › Appearance › FEEL (mockup `ThemePicker`)
- In `AppAppearanceView` (`SettingsExtras.swift`), below the theme note, add the **FEEL** section exactly as in the
  mockup: a row titled **Haptics** with the subtitle "Small taps when you select, save and finish", and a switch.
- Style it with the Stage 37 theme tokens and the existing switch colours (`ReaderTheme.switchOnHex`/`switchOffHex`).
- It must work in all four themes and at the largest text size. VoiceOver reads "Haptics, on/off".

### A3. Move today's haptics onto the helper (and fix them to match the map)
These are all the current ones; replace each with the helper:

| Where | Today | Map |
|---|---|---|
| `HoldToFinishButton.swift` ~129 | light on start, heavy on complete | `holdTick` as the ring fills (about every 25 %, plus the start), then `holdComplete` |
| `FinishQuestionCard.swift` ~60 | success / **error** | `answerRight` / `answerMissed` (soft tap) |
| `ContinuousReaderView.swift` ~520, ~547 | light impact on opening notes / verse menu | Keep only where the user acted; use `confirm`. The press-and-hold system menu brings its own feel, so don't double it |
| `LibraryHubView.swift` ~121 | light impact on theme button | `confirm` |
| `HomeView.swift` ~403 | light on Collect All bounce | `place` |
| `HomeView.swift` ~423 | success on notices | Check what the notice is. Use `streakKept`/`celebrate` if it's an earned moment, otherwise remove it |
| `PlaceCardView.swift` ~106 | light on "unavailable" | Remove. It isn't something the user did or earned. If Rome should decide, list it instead |
| `JournalViews.swift` ~284 | light on action menu | `confirm` |
| `CollectAllButton.swift` | (check) | `place` |

When you're done, a search for `sensoryFeedback`, `UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`,
`UISelectionFeedbackGenerator` and `CHHapticEngine` should find them only inside `Haptics.swift`.

---

## Checkpoint B — add the map's moments to existing screens

First list each map moment that already exists in the app, with file:line of the place where it **happens** (the
user's action or the reward appearing), not the data store. Put the list in the report. Then add the helper call at
each place:
- **Highlight applied, entry saved:** in the reader's highlight and note sheets, and in the journal's save and done
  actions. Only on a real save, not on cancel.
- **Hold to finish:** done in A3.
- **Quiz answer:** every question type (multiple choice, true/false, fill in the blank, swipe statement, written
  reflection when saved): `answerRight` / `answerMissed`.
- **Celebrations:** chapter complete (`ChapterFinishSession` / reading views), book done (`BookDoneView`),
  character unlocked (the journey welcome), crown earned (`CrownViews` reveal). Use `celebrate(kind)`, timed to the
  animation's peak. Each fires once per event, never again on re-render or when reopening the screen.
- **Placing or growing on the island:** when a Place is founded or grows, when an item lands in edit mode, and when
  Collect All produce lands. One `place` per landing, not one per sprite in flight. If several land together, play
  one.
- **Streak kept:** the moment the streak goes up for the day (once per day).
- **Delete confirmed:** after the user confirms a delete (journal entry or page, and any other confirmed delete), not
  when the alert opens.
- **Not this stage:** verse select/deselect, pin, swipe and move. They come with Stages 39–41, which call the helper.
- With Reduce Motion on, keep haptics but drop the delay that times them to an animation that no longer runs.
- **Check:** on a real iPhone if one is connected, otherwise in code. Walk through every moment with the switch on,
  then off. Confirm nothing fires while scrolling the reader, the Library or the island. Note what you could only
  check in code.

Update `NOTES.md`:
- the helper and its events;
- the "user did or earned" rule;
- "later stages call `Haptics` and never add their own";
- the Core Haptics / System Haptics finding.

Then report as `AGENTS.md` §9 describes:
- the moments list;
- files touched;
- test results;
- anything removed and why;
- anything for Rome to decide;
- a suggested commit message (`Haptics: one helper, a Feel switch and taps that confirm what you did or earned`).

Don't commit.
