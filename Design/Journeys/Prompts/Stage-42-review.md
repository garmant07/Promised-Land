TYPE: REVIEW
BRANCH: stage-43-journey-data (the same code as `main` right now; make no changes)
TASK: Review Stage 42 (Continue button, links, widgets, App Group, Siri) after the fact, as `AGENTS.md` §10 requires.

READ FIRST:
- `AGENTS.md` §10 (Review) and `LESSONS.md` (all of it).
- The prompt: `Design/Journeys/Prompts/Stage-42-continue-reading.md`.
- The reports: `Reports/stage-42-*.md` and `Reports/stage-42b-*.md`, `Reports/stage-42c-*.md`.
- What changed: `git diff 598ceb0 5a6a4df` (the Stage 42 merge into `main`), including new files.

LESSONS THAT APPLY: L1 (Simulator only), L3, L4, L11 (opening from outside closes what's open), L15 (App Group and the store), L16.

DO NOT: edit code, commit, run reset arguments, or use a real device. Don't rerun the full suite unless a result
looks doubtful; if you do, Simulator only, and remove any worktree you create (L16).

CHECK, in this order:
1. **Saved data:** can anything in Stage 42 lose, reset or hide reading history, journal entries, highlights or
   settings? Pay special attention to `AppSchema.swift` (`groupContainer: .none`), the reset paths, and
   `WidgetSnapshotWriter` (`-uiTestStore` must never touch the real App Group).
2. **Private content:** can any journal text, title, name or avatar reach the widget snapshot, Spotlight, Siri or
   the Lock Screen?
3. **The prompt:** everything there, nothing extra.
4. **Links and Siri:** malformed links, a link before onboarding finishes, a link while a sheet or the journal
   editor is open, a cold launch from Siri (`AppLinkInbox`), and the journal lock on `journal/new`.
5. **Widgets:** streak after midnight, empty state after reset, BSB fallback label, theme following, no network.
6. **Proof:** would each new test fail if its feature broke?
7. **Simpler:** anything duplicated that the app already had.

REPORT: `Reports/stage-42-review-<date-time>.md`, findings as P1 / P2 / P3 with `file:line` and what a person using
the app would see. "No P1 or P2 findings" is a fine result.
