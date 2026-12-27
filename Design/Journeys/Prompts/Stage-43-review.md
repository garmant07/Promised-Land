TYPE: REVIEW
BRANCH: stage-43-journey-data (uncommitted Checkpoint B work; make no changes)
TASK: Review Stage 43 (journeys moved from Swift into JSON files) before it merges, as `AGENTS.md` §10 requires.

READ FIRST:
- `AGENTS.md` §10 (Review) and `LESSONS.md` (all).
- The prompt: `Design/Journeys/Prompts/Stage-43-journey-data.md`, plus the two changes Rome gave for Checkpoint B
  (permanent vs Stage-43-only tests; human-friendly key order), recorded in the B report.
- The reports: `Reports/stage-43-build-2026-12-23-1334.md` (A) and `Reports/stage-43-build-2026-12-27-1355.md` (B).
- What changed: `git diff main` plus the new untracked files (`Content/Journeys/`, `Promised Land/Journeys/`, the
  four new test files, `Promised Land Tests/Fixtures/JourneysBaseline.json`).

LESSONS THAT APPLY: L1, L2, L3, L4, L5, L16.

DO NOT: edit code, commit, run reset arguments, or use a real device. Don't rerun the full suite unless a result
looks doubtful; if you do, Simulator only, and remove any worktree you create (L16).

CHECK, in this order:
1. **Unlocks and celebrations:** can any player lose an unlocked character, see a character celebrated again, or
   have a journey's progress change? Check journey IDs, `characterId`, the required chapter *sets*, the order of
   `CharacterJourneys.all`, and `characters.celebrated` handling against `JourneysBaseline.json`.
2. **Nothing visible changed:** every text field, stop, span and review flag matches the baseline. Release gating
   still hides unreviewed text exactly as before.
3. **Loading:** what happens if a file is missing, misnamed or malformed in a Release build (where
   `assertionFailure` does nothing)? Would a player see an empty journey list, a crash, or lose unlocks? Say which,
   with `file:line`.
4. **Bundle naming:** the app copies are `journey_<id>.json` to avoid clashing with `Questions/<id>.json`. Is the
   mapping between `Content/Journeys/<id>.json` and the app copy tested, so a future content edit can't update one
   and miss the other?
5. **The prompt:** everything there, nothing extra. Note the NOTES.md entry was added outside the file list.
6. **Proof:** would the permanent tests fail if a journey ID changed, a required chapter was added or removed, or a
   file stopped loading? Does each report claim match its evidence?
7. **Ready for Stages 44–46:** can Paul's new stops, dates, context cards, letters and encouragements be added by
   editing JSON only, without code changes? Note anything in the format that would block that.

REPORT: `Reports/stage-43-review-<date-time>.md`, findings as P1 / P2 / P3 with `file:line` and what a person using
the app would see. "No P1 or P2 findings" is a fine result.
