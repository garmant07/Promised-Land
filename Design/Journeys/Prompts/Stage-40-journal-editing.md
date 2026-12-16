# BUILD — Stage 40: Edit journal entries, titles, and notes from several verses

**Branch:** `stage-40-journal-editing` (from `main` after Stage 39). If it isn't checked out, or the tree has
uncommitted changes other than this prompt, stop and tell Rome. Never commit, never change signing, keys or
entitlements. **This stage changes the SwiftData schema.** It's authorised as described in A1 and nothing more.

## 0. Read first
- `AGENTS.md` §5 Persistence (never rename/remove stored properties; additive changes only; migration test).
- `NOTES.md`: note 114 and the journal notes after it (shelves, continuation pages, V3–V6), and the Stage 39 notes
  on notes started from selected verses.
- `Design/Journeys/DESIGN_SPEC.md` §4 (Editor bullet) and the Stage 40 row of `Design/Journeys/BUILD_PLAN.md`.
- Mockup: `Design/Journeys/screens/10-journal/JournalEditor.png` (+ `-Clay`, `-Night`) and
  `source/JournalEditor*.dc.html`.

**What the code does today** (checked 16 Dec; stop and report if it differs):
- `JournalEntry` is `SchemaV5.JournalEntry` (`Journal.swift` ~272, `typealias` at line 5). Its fields:
  - `id`, `created`, `updated`;
  - `bookID`, `chapter`, `prompt`, `text`;
  - `notebook`;
  - `verseStart`, `verseEnd`;
  - `pageOrder`, `isContinuation`.

  `SchemaV6` reuses it and only adds `VerseHighlight`. The store is opened through `AppMigrationPlan`
  (`AppSchema.swift`) with lightweight V1→V6 stages.
- Pages can already be edited: `JournalBookView` (`JournalViews.swift` ~401) shows pages in a paged `TabView` with
  an Edit button that opens `JournalEditor` (~605) as a sheet. It edits text and chapter, sets `updated`, and plays
  `Haptics.confirm`.
- A note from verses (`VerseNoteSheet`) writes the quote **into `text`**: “verses” then "— reference translation",
  then the reader's words. It stores only `verseStart`/`verseEnd`, so a selection with gaps (3–5, 8) is saved as 3–8.

**Out of scope:**
- the new journal home, List/Shelves, search, sorting, swipe actions, Spotlight and Face ID (Stage 41);
- iCloud;
- any change to reading history, quizzes or the island.

Work in **two checkpoints**. After each one:
1. Build.
2. Run the full unit suite and the UI tests on an iPhone Simulator. The known `QuestionCitationTests.entireCorpus`
   failure is expected. State the total test count; it should not drop.
3. Update `NOTES.md`.
4. **Stop and report.** Don't commit.

---

## Checkpoint A — saved data (schema V7)

### A1. `SchemaV7` (additive only)
- Add `SchemaV7` with a new `JournalEntry` that has every V5 field unchanged, plus these. Every new field is
  optional or defaulted, so CloudKit can be added later:

  | Field | Meaning |
  |---|---|
  | `title: String? = nil` | Optional title. Empty or whitespace is saved as nil. |
  | `edited: Date? = nil` | Set only when the user changes the title or text after creating the page. nil means never edited. Don't reuse `updated`. Keep setting `updated` as today. |
  | `verseRuns: String? = nil` | The exact verses a note quotes, e.g. `"3-5,8"`. Keep filling `verseStart`/`verseEnd` with the first and last verse, so note marks keep working. |
  | `quote: String? = nil` | The quoted verses as shown at the top: verses in order, "…" between gaps, then "— reference translation". New verse notes store the quote here, and `text` holds only the reader's own words. |
  | `pinned: Bool = false` | Added now so Stage 41 needs no second migration. Used by the editor's pin button (B2). |

- SwiftData needs related models to belong to the same version. Freeze copies of `JournalShelf` and
  `JournalNotebook` into V7 alongside the new `JournalEntry`, as earlier journal stages did (note 114). Point the
  `typealias`es and `AppSchema` at V7, and add a **lightweight V6→V7 stage**.
- If a lightweight stage can't express this, stop and report before writing a custom one.
- **Existing entries are left untouched.** Don't rewrite old notes to split their quote out of `text`. B1 says how
  old notes display.

### A2. Store API (`JournalStore.swift`)
- `save(...)` takes the optional `title`, `quote` and `verseRuns`.
- Add `update(entry, title:, text:)`. It sets `edited` and `updated` only when the title or text really changed (after
  trimming), and plays `Haptics.confirm` only then. If the save fails, it restores the previous values, as
  `JournalEditor.save()` does today.
- `setPinned(entry, _:)`.
- `VerseNoteSheet` (Stage 39) saves new notes with `quote` and the exact `verseRuns` from the selection.

### A3. Migration tests (`MigrationTests.swift`)
- **V6 → V7:** a frozen V6 store with shelves, journals, and entries (a free page, a verse note with its quote inside
  `text`, a continuation page, an entry with a photo link if V6 supports one) opens through the plan. Check that every
  record, relationship and field is kept, and the new fields default to nil/false. Reopening changes nothing.
- The full chain V1 → V7 still passes (extend the existing tests; don't weaken them).
- Unit tests for `update`:
  - no change → no `edited`;
  - a title-only change sets `edited`;
  - a whitespace title is saved as nil;
  - a failed save restores the old values.
- A verse note from 3–5 and 8 stores `verseRuns == "3-5,8"`, `verseStart == 3`, `verseEnd == 8`, and `quote` in the
  Copy format.

---

## Checkpoint B — the editor (`JournalEditor` mockup)

### B1. Layout, top to bottom (copy the mockup's text and spacing exactly)
- **Top bar:** "Edited 9:41 AM" (only when `edited` is set; time for today, date otherwise) and **Done**.
- **Title** field, with the placeholder "Title". Optional. The text box is a standard system field.
- **Date line:** the creation date, in the mockup's format ("Monday, 15 December 2026").
- **Quote block** (only for notes made from verses):
  - the reference line in small caps ("GENESIS 1:3, 5 · ASV") with **Open** on the right;
  - the verses below it in the mockup's quote style, with "…" between gaps.
  - **Open** goes to that chapter and verse in the reader, using the existing reader route, and keeps the editor's
    changes.
- **The reader's words:** a standard `TextEditor`, so dictation and Writing Tools work. It's editable straight away,
  like Apple Notes.
- **Bottom bar:**
  - the journal's name and colour; tapping it moves the page with the existing destination picker;
  - **Pin** (uses `pinned`);
  - **Share** (the system share sheet: title, quote and text).
- **Old notes** whose quote is inside `text` show exactly as before, with no quote block. Their whole text is
  editable. Don't try to parse it.

### B2. Where it opens, and what stays
- Edit in `JournalBookView` and new pages open this editor. It replaces the current `JournalEditor` UI, not the
  data. Keep the chapter picker for pages tied to a book, moved under the date line in the mockup's style.
- **Saving:**
  - Done saves through `JournalStore.update` or `save`.
  - Leaving the app or swiping the sheet down also saves, with no "discard changes?" prompt.
  - A brand-new page with no title and no text is never saved.
- Keep these features working:
  - **Continue on a new page** (`ContinuedJournalEditor`), reachable from the bottom bar's ••• or where it is today;
  - delete with confirmation, with `Haptics.deleteConfirmed` after confirming;
  - the reflection and prompt pages (`prompt` shows above the text, as today);
  - notes from Object Insight and the reader.
- `JournalPageView` (the page you read) shows the title as a heading when there is one, and the quote block when
  `quote` is set.
- **Themes and accessibility:**
  - all three themes plus Match iPhone, using Stage 37 tokens;
  - largest Dynamic Type on an SE width;
  - VoiceOver labels for Open, Pin, Share, the journal button and Done;
  - Reduce Motion.

### B3. Checks
- UI test: create a note from Genesis 1:3 and 1:5 in the reader. Open it from the journal and check the quote block
  shows "GENESIS 1:3, 5". Add a title, edit the text, tap Done, reopen it, and check the title and text are kept and
  "Edited" shows.
- Screenshots in Cream, Clay and Night next to the mockups:
  - a new note;
  - an old note;
  - a verse note with a gap;
  - a long quote;
  - a reflection page.

Update `NOTES.md`:
- the V7 fields and why `pinned` is already there;
- the "old notes keep their quote in text" rule;
- that the save on dismiss is automatic.

Then report as `AGENTS.md` §9 describes:
- files touched and the total test count;
- screenshots;
- anything for Rome to decide;
- a suggested commit message (`Journal: edit pages, add titles, and quote every selected verse`).

Don't commit.
