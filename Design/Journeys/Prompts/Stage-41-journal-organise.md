# BUILD — Stage 41: Journal home, Shelves view, search, Spotlight and Face ID

**Branch:** `stage-41-journal-organise` (from `main` after Stage 40). If it isn't checked out, or the tree has
uncommitted changes other than this prompt, stop and tell Rome. Never commit, never change signing, keys or
entitlements, and **no SwiftData schema change**: V7 already has `title`, `edited`, `verseRuns`, `quote` and
`pinned`.

**Safety:** build and test on an **iPhone 17 Simulator only**. Check the Xcode destination before **every** build. It
has switched back to "Rome Iphone" before. Never use reset launch arguments on a device. UI tests use
`-uiTestStore`.

## 0. Read first
- `AGENTS.md`; the Stage 37–40 sections of `NOTES.md` (theme tokens, `Haptics`, the V7 journal fields,
  `JournalEditor` and its automatic saving, the reader notes sheet).
- `Design/Journeys/DESIGN_SPEC.md` §4 and the Stage 41 row of `Design/Journeys/BUILD_PLAN.md`.
- Mockups in `Design/Journeys/screens/10-journal/`, each in Cream, Clay and Night, with exact sizes in
  `source/*.dc.html`:
  - `JournalHome`, `JournalShelves`, `JournalFolders`, `JournalSearch`
  - `JournalSort`, `JournalSwipe`, `JournalLock`, `JournalPrivacy`

  Copy the text exactly.

**What the code does today** (checked 16 Dec; stop and report if it differs):
- `LibraryShelfView` (`JournalViews.swift` ~157) is the journal's front door. It opens from
  `LibraryHubView.swift` ~83 and `HomeView.swift` ~607, shows shelves with journal spines, and opens a journal as
  pages in `JournalBookView` (~401).
- New and edited pages use `JournalEditor` (Stage 40).
- `JournalStore.swift` holds `save`, `update`, `setPinned`, `sortedPages`, `preferredNotebook` and the shelf helpers.
- Verse notes go to "My notes" through `preferredNotebook`. **Keep that.** There is no setting for where they go
  (decided 16 Dec).

**Files you may touch:**
- **New:** `JournalHomeView.swift` (home list, filters, groups), `JournalSearch.swift` (search logic and screen),
  `JournalSpotlight.swift`, `JournalLock.swift`.
- **Edited:**
  - `JournalViews.swift` (Shelves view, By book shelf, journals screen)
  - `JournalStore.swift` (queries, move, delete helpers)
  - `LibraryHubView.swift` and `HomeView.swift` (entry points only)
  - `SettingsExtras.swift` and `SettingsView.swift` (Journal privacy)
  - `MyApp.swift` (re-lock on background; opening an entry from Spotlight)
  - `Bible/VerseNoteMark.swift` (the lock inside the reader's notes sheet)
  - `Info.plist`: add `NSFaceIDUsageDescription` = "Unlock your journal with Face ID." This is the only plist
    change.
  - Tests.

  Read other files only if you must. Change nothing else.

**Out of scope:** iCloud sync, widgets and Siri (Stage 42), journeys, and any change to reading history, quizzes or
the island.

Work in **two checkpoints**. After each one:
1. Build, then run the full suite on the Simulator. The known `QuestionCitationTests.entireCorpus` failure is
   expected. State the total test count; it must not drop.
2. Take screenshots in Cream, Clay and Night next to the mockups.
3. Update `NOTES.md`.
4. **Stop and report.** Don't commit.

---

## Checkpoint A — the home list, Shelves view, Journals screen, swipe and sort

### A1. Journal home (`JournalHome`)
- The journal now opens to **All entries**, a list grouped by date:
  - Pinned
  - Today
  - Previous 7 days
  - Previous 30 days
  - then one group per month, newest first
- Grouping uses the current sort date: **edited** (`edited ?? created`) or **created**.
- **Rows:**
  - the title, or the first line of the text when there's no title, like Apple Notes;
  - the time or date, then a one-line preview;
  - the journal's colour dot and name;
  - the verse reference from `verseRuns`, or `verseStart`/`verseEnd`, in the accent colour;
  - a pin icon when pinned.
- Tapping a row opens `JournalEditor`.
- **Top of the screen:**
  - the **Journals** button (opens A3) and the **•••** menu (A4);
  - the large title "Journal";
  - the search field, "Search titles, notes, verses" (Checkpoint B);
  - filter chips: **All · Recently edited · Pinned · Books ▾**.

    | Chip | Shows |
    |---|---|
    | Recently edited | the 20 most recently edited or created entries, newest first |
    | Pinned | pinned entries only |
    | Books ▾ | a menu of the books that have entries; picking one filters to that book's entries (by `bookID`) |

- **Bottom:** the entry count ("24 entries") and the round **New entry** button. It opens `JournalEditor` for a new
  page in "My notes", or in the journal being viewed.
- **Empty states:** no entries at all, and a filter with no matches. Both short, in the mockup's voice.

### A2. Shelves view (`JournalShelves`)
- Today's `LibraryShelfView` becomes the **Shelves** view of the same home. The choice comes from the ••• menu's
  **View as: List / Shelves** and is remembered (`@AppStorage("journal.viewAs")`). The default is **List**.
- **First shelf: "By book"**, marked "automatic". It has one spine per book that has entries, in that book's
  **Library colour**. Book spines come from entries' `bookID`, never from real folders.
- **Then the user's shelves**, with their journal spines and the **+** spine.
- Spines and plank are exactly the Library's (48 pt wide, 14 pt Literata name, 11 pt count at the bottom, thin top
  line, 9 pt gap, 8 pt `#C79B72` plank). Spine height comes from the entry count, never shorter than the name needs.
  Spine names turn light on dark journal colours.
- Tapping a spine opens that journal, or that book, as a **list** in A1's style, filtered to it.
  `JournalBookView` (paged reading) stays reachable from a journal's ••• menu, as "Read as pages". Don't delete it.

### A3. Journals screen (`JournalFolders`)
- It opens from the **Journals** button and has three sections:
  1. **All entries**, **Recently edited** and **Pinned**, with counts.
  2. **BY BOOK** ("made from your verse notes"): each book with entries.
  3. **MY SHELVES**: each shelf with its journals indented, colour dots and counts.
- **Edit** lets the user rename, recolour, move or delete journals and shelves, reusing the existing sheets
  (`RenameJournalSheet`, `JournalColorSheet`, `MoveJournalSheet`, `DeleteShelfSheet` and the others).
- **New journal** and **New shelf** buttons sit at the bottom.

### A4. The ••• menu (`JournalSort`), Apple's menu
- **View as:** List / Shelves.
- **Sort by:** Date edited / Date created / Title.
- **Group by date:** on or off. Off gives one flat list.
- **Select entries:** multi-select, with **Move** and **Delete** in a bottom bar. Delete always asks first.
- **New journal.**
- All choices are remembered.

### A5. Swipe and move (`JournalSwipe`)
- Swipe left on a row for three actions:
  - **Pin / Unpin**;
  - **Move**, using the existing destination picker;
  - **Delete**, which always asks first.
- **Haptics:**
  - `Haptics.play(.confirm)` when a swipe passes its threshold, and on pin;
  - `.deleteConfirmed` after a confirmed delete.
- Moving or deleting never touches reading history.

### A6. Tests and checks
- **Tests:**
  - date grouping at the edges (midnight, 7 and 30 days, month change);
  - sort by edited, created and title;
  - "first line" titles;
  - each filter;
  - By book counts;
  - the remembered View as choice;
  - move and confirmed delete.
- **Performance:** a test with **500 entries** must open the home list and switch filters without a visible hitch.
  Use fetch predicates and sorts, not filtering everything in memory on each redraw. Report the timings.

---

## Checkpoint B — search, Spotlight, Face ID lock, privacy settings

### B1. Search (`JournalSearch`)
- **One field** searches titles, text, quotes, and verse references.
  - Typed references go through the existing `BibleReferenceParser`, so "John 3" finds entries in John 3 (and inside
    `verseRuns`), and "jn 3:16" works too.
  - Matching ignores case and accents.
- **Scope:** **All journals** or the current journal, as a segmented control, the same as the mockup.
- **Results** use the same rows, with the matched words highlighted (theme tint plus an accent underline, as in the
  mockup).
- Search works offline. It stays fast with 500 entries; debounce typing about 150 ms.
- Show a short "No matches" state.

### B2. Spotlight
- **What's indexed:** each entry's **title** (or first line) and its **verse reference**, never the full text.
  Spotlight results show those two only.
- **Opening:** tapping a result opens the entry in `JournalEditor`, through `MyApp.swift`. If the journal is locked,
  unlock first.
- **Keeping it current:** re-index on save, edit, move and delete. Remove an entry when it's deleted.
- **When it's removed:** the whole index is removed when "Show in iPhone search" is off, or while the Face ID lock is
  on (as the mockup says, "Hidden while your journal is locked").

### B3. Face ID lock (`JournalLock`)
- "Lock journal with Face ID" is in Settings › Journal and is **off by default**. It uses LocalAuthentication with
  `.deviceOwnerAuthentication`, so the passcode is the fallback.
- **When it's on,** the journal home, the editor and the **reader's notes sheet** all show the `JournalLock` screen
  until unlocked:
  - **Unlock with Face ID**;
  - **Use passcode**;
  - the line "Your reading and your island aren't affected".
- **When it locks again:** whenever the app goes to the background. Turning the setting on or off asks for Face ID
  first.
- **Devices without a passcode:** the switch is disabled, with a one-line explanation.
- **Not affected by the lock:** note marks and highlights in the reader stay visible; only the notes' text is locked.
  Reading, quizzes and the island never need unlocking.

### B4. Settings › Journal (`JournalPrivacy`)
- There is one section, **PRIVACY**, with two switches:
  - **Lock journal with Face ID** (off by default);
  - **Show in iPhone search** (on by default; hidden while locked).
- The footer text is copied exactly from the mockup. There is **no** "Notes from verses go to" row.

### B5. Tests and checks
- **Unit tests:**
  - search: words in the title, text and quote; references like "John 3" and "jn 3:16"; scope; and that results
    never include deleted entries;
  - Spotlight: the indexed attributes never contain the entry text, and the index is cleared when locked or when
    search is off;
  - the lock state machine (locks on background; setting changes need auth). Mock LocalAuthentication; never call
    real biometrics in tests.
- **A UI test:**
  1. Create two entries.
  2. Search "John 3" and find the right one.
  3. Swipe to pin it.
  4. Switch to Shelves.
  5. Open the By book spine and see it.
- **Simulator checks:**
  - the Face ID flow, using Features › Face ID › Enrolled / Matching Face;
  - Spotlight from the Simulator's Home Screen search.

  Report anything you could only check in code.

Update `NOTES.md`:
- the home structure;
- the View as / sort / group keys;
- search rules;
- what Spotlight indexes;
- lock behaviour.

Then report as `AGENTS.md` §9 describes:
- files touched and the total test count;
- screenshots next to the mockups;
- timings with 500 entries;
- anything for Rome to decide;
- a suggested commit message (`Journal: Apple Notes-style home, shelves, search, Spotlight and Face ID lock`).

Don't commit.

---

## Clarification (17 Dec, Rome)
**Keep `JournalStore.preferredNotebook` exactly as it is.** It picks a journal named after the book first, then the
most recently used journal, then "My notes", and the user can still change it on the note sheet. Where this prompt
says verse notes go to "My notes", read it as "the journal `preferredNotebook` chooses". Don't change the
destination logic. There is still no setting for it, and every note still shows under its book (By book).
