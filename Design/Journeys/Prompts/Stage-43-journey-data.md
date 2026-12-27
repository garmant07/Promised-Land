TYPE: BUILD
BRANCH: stage-43-journey-data (from `main` after Stage 42). If it isn't checked out, or the tree has uncommitted
changes other than files in `Reports/`, this prompt and `LESSONS.md`, stop and ask Rome.
TASK: Move the 13 character journeys out of `CharacterJourneys.swift` into JSON content files, with room for the
new history fields, without changing anything a player sees or has earned.

READ FIRST:
- `AGENTS.md` (all, especially §5 Content review and §10), `LESSONS.md` (all).
- `Design/Journeys/BUILD_PLAN.md`: the Stage 43–46 rows, "Content standard" and the Paul pilot table.
- `Promised Land/CharacterJourneys.swift`, `CharacterJourneyViews.swift`, `CharacterUnlocks.swift`,
  `ContentGate.swift`, and `BookOverviewData.swift` (the pattern to copy).
- `HomeView.swift`: `welcomeCharacters()` and the `characters.celebrated` key.

LESSONS THAT APPLY: L1, L2 (check every rule below against the code first), L3, L4, L5, L16.

ALREADY EXISTS (reuse it):
- `BookOverviewStore`: a bundled JSON file decoded once at launch, with `Content/BookOverviews.json` kept identical
  to the app's copy.
- `ReviewableContent` and `ContentGate`: Release builds hide unreviewed text.
- `JourneyProgress.make`: progress is worked out from chapters read. **Nothing about journeys is saved**, except
  `characters.celebrated` (journey IDs already celebrated). `journeyStopsSeen` and `journeysCompleted` are old keys
  that are only ever cleared.

WHY THIS IS SAFE, AND WHAT COULD STILL GO WRONG (prove both):
- Moving or reordering stops can't lose progress, because nothing per stop is saved.
- **A journey ID changing** would celebrate that character again. IDs must not change.
- **A journey's set of required chapters changing** would re-lock a character someone already earned (their avatar
  preset and island character would vanish). The required set of every journey must stay exactly the same.

---

## Checkpoint A — Freeze what exists, design the file (no app changes)

1. Confirm the "why this is safe" section against the code (L2): search for every place a journey or stop ID,
   `CharacterJourney`, `JourneyStopData` or `ChapterSpan` is stored, shared (Friends, Groups, visited islands) or
   used as a key. List each with `file:line`. If anything else saves a journey or stop ID, **stop and report**.
2. Write a test fixture of today's data, generated from the current Swift: for each journey, its ID, `characterId`,
   rarity, the exact ordered list of required chapters, the order of `CharacterJourneys.all`, and each stop's ID
   and chapter list. Save it as `Promised Land Tests/Fixtures/JourneysBaseline.json`. It's a fixed record: later
   steps never regenerate it.
3. Propose the file format in the report (below is the starting point), with one full example (Ruth) converted.
4. Stop and report. Don't change app code yet.

**File format (starting point; propose changes if the code needs them):** one file per journey,
`Content/Journeys/<id>.json`, with an identical copy bundled in the app (as with `BookOverviews.json`).

```json
{
  "schemaVersion": 1,
  "id": "ruth", "characterId": "ruth",
  "title": "Ruth's journey", "subtitle": "From Moab to Bethlehem", "rarity": "common",
  "required": [{ "book": "ruth", "from": 1, "to": 4 }],
  "unlockLine": "…", "unlockReference": "Ruth 1:16",
  "reference": "Ruth 1–4", "source": "Ruth (ASV)", "note": "", "reviewed": false,
  "biography": [],
  "sources": [],
  "stops": [
    {
      "id": "ruth-moab", "title": "Moab", "place": "Moab", "placeType": "A neighbouring country",
      "spans": [{ "book": "ruth", "from": 1, "to": 1 }],
      "happened": "…", "lookedLike": "", "whyItMatters": "",
      "reference": "Ruth 1:1–18", "source": "ASV", "reviewed": false,
      "date": null, "context": [], "scholarsDiffer": null, "letter": null, "sourceIDs": []
    }
  ]
}
```

- A span with no `from`/`to` means the whole book. Book IDs are the app's existing IDs.
- New fields, all empty or `null` for now:
  - `biography`: up to 3 cards `{ "title", "text", "sourceIDs" }` (the Meet screen, Stage 44);
  - `sources`: `{ "id": "S1", "author", "degree", "title", "publisher", "year", "pages" }`;
  - on each stop:
    - `date`: `{ "label": "c. AD 50", "approx": true }`;
    - `context`: `{ "kind": "political" | "cultural" | "spiritual", "text", "sourceIDs" }`;
    - `scholarsDiffer`: `{ "text", "sourceIDs" }`;
    - `letter` (letter stops only): `{ "books": [...], "title", "story", "encouragement" }`, where
      `encouragement` is `{ "title", "text", "question", "prayer", "references": [...] }`;
    - `sourceIDs`.
- The sort rule (fewest required chapters first; ties keep a fixed order) stays in code. Each file carries its
  tie-break position (`order`) so the order can't change by accident.

---

## Checkpoint B — Move the journeys into the files

1. Generate the 13 JSON files from the current Swift data (a one-off test or script you then remove), so the text is
   copied by the computer, never retyped.
2. Replace the literals in `CharacterJourneys.swift` with a loader like `BookOverviewStore`. Keep the public types
   and names (`CharacterJourney`, `JourneyStopData`, `CharacterJourneys.all`, `journey(id:)`) so the views don't
   change. Add the new optional fields to the types; no view shows them yet.
3. A missing or unreadable file is a programmer error (`assertionFailure`, as `BookOverviewStore` does), with tests
   so it never ships.
4. Keep `ContentGate` working: Release hides unreviewed stop text exactly as today.

**Out of scope:** any visible change, new content (Paul's new stops are Stage 46), the Meet screen, timeline,
letter stops, the SwiftData schema, `characters.celebrated` logic, and the old `journeyStopsSeen` and
`journeysCompleted` keys (leave them).

DECISIONS ALREADY MADE:
- Journey IDs and the required chapter set of every journey never change. Stop IDs stay the same in this stage.
- Content files keep `reviewed: false` until Rome or Tyler checks them.
- No text is rewritten in this stage.

MUST STILL WORK (check each on the Simulator, screenshots in the report):
1. The Journeys list shows the same 13 journeys in the same order, with the same progress.
2. A journey map shows the same stops, done and next markers.
3. Finishing the last chapter of a short journey still celebrates once, and not again after relaunch.
4. Characters already unlocked stay unlocked: on the island, in Profile's Your journeys, and in the avatar creator's
   "Start from a character".
5. Release-style gating: unreviewed text hidden when `ContentGate.showsDrafts` is false.

PROOF (tests that would fail if this broke):
- Every journey matches `JourneysBaseline.json`: IDs, characterId, rarity, the required chapter list, the order of
  `all`, and stop IDs with their chapters.
- Every text field equals the pre-move value (compare against a one-time export saved with the baseline).
- The `Content/` and app copies of each file are byte-identical.
- Validation across all files: unique IDs; every book ID and chapter exists; every `sourceIDs` entry names a source
  in that file; `encouragement` only inside a `letter`; `letter` books exist; `schemaVersion` is 1.
- An upgrade check on the Simulator only:
  - install `main` and complete Ruth or Jonah with test data (no `-uiTestStore`, no reset);
  - read part of another journey;
  - install this build over it;
  - check the same progress, the character still unlocked, and **no second celebration**.

  Screenshots before and after. Remove any worktree afterwards (L16).

ACCEPTANCE (Rome on his iPhone, after review):
- Journeys look exactly as before.
- Your unlocked characters are still there.
- No celebration appears again.

CHECKPOINTS: A (stop and report), then B (stop and report). Full suite on the iPhone 17 Simulator with 0 failures;
the total must not drop below 756. Check the Xcode destination before every build and test (L1). Never commit.
A second-agent REVIEW is required before merging (§10: touches unlock rules).
