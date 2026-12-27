TYPE: BUILD
BRANCH: stage-44-journey-intro (from `main` after Stage 43). If it isn't checked out, or the tree has uncommitted
changes other than files in `Reports/`, stop and ask Rome.
TASK: Add the "Meet [Character]" cards, the new stop sheet with "The world back then", and the Sources sheet,
driven by the journey content files, with Paul's three Meet cards as the first real content.

READ FIRST:
- `AGENTS.md` (all), `LESSONS.md` (all).
- `Design/Journeys/DESIGN_SPEC.md` §6 and the Stage 44 row of `Design/Journeys/BUILD_PLAN.md`.
- Mockups in `Design/Journeys/screens/12-journeys/` (Cream, Clay, Night; exact sizes and text in
  `source/*.dc.html`):
  - `JourneyMeet` (card 1 of 3) and `JourneyMeetLast` (card 3, Start journey);
  - `StopContext` and `StopContextScrolled` (the stop sheet, top and bottom);
  - `SourcesSheet`;
  - `JourneyPlain` (a journey with no history content: it must look exactly like today).
- `Promised Land/CharacterJourneys.swift` (the Stage 43 types and `JourneyStore`), `CharacterJourneyViews.swift`
  (`JourneyMapView`, `StopCardView`), `ContentGate.swift`.

LESSONS THAT APPLY: L1, L2, L3, L4, L5, L16, and the Stage 43 rules in `AGENTS.md` §2 (journey IDs and required
chapter sets never change).

ALREADY EXISTS (reuse it):
- `JourneyBiographyCard`, `JourneyContextItem`, `JourneyScholarsNote`, `JourneySource`, `JourneyDate` and the
  `biography`, `sources`, `context`, `scholarsDiffer`, `date`, `sourceIDs` fields, all decoded today and unused.
- `ContentGate.showsDrafts` and `DraftBadge`.
- `StopCardView`'s Chapters list (read state per chapter, tap to read) and `.fullScreenReading`.
- Theme tokens, `IslandBarGlass` style buttons, `Haptics` (no new haptic events in this stage).

FILES YOU MAY TOUCH:
- **Edited:** `CharacterJourneys.swift` (two optional fields, below), `CharacterJourneyViews.swift`,
  `Content/Journeys/paul.json` and its app copy `Promised Land/Journeys/journey_paul.json` (Meet cards only),
  `SettingsView.swift` (reset clears the new key), the Stage 43 test files where they must change on purpose.
- **New:** `JourneyMeetView.swift`, `JourneySourcesSheet.swift`, a test-only fixture journey, tests.

CHECKPOINTS: A (Meet), then B (stop sheet and Sources). After each one:
1. Build, then run the full suite on the iPhone 17 Simulator: 0 failures, and the total must not drop below today's
   (state it).
2. Take screenshots in Cream, Clay and Night beside the mockups.
3. Write the report in `Reports/`.
4. Stop. Don't commit.

OUT OF SCOPE: dates on the map, the "Where am I in history?" strip, letter stops, the Letters tray, Encouragement,
showing verse text, and Paul's new stops (Stages 45–46). Paul keeps his current stops in this stage.

DECISIONS ALREADY MADE:
- **Two new optional JSON fields, both defaulting to empty**, so existing files still load and nothing is
  rewritten:
  - `biography[].references: [String]`: Bible references shown under a Meet card (e.g. "Acts 22:3").
  - `date.note: String?`: the highlighted note at the top of a stop sheet (e.g. "The one fixed date…").
- **Sources are per citation.** A `sources` entry is one work plus one page range, so two cards citing different
  pages of the same book use two entries (e.g. `S6-5`, `S4-2`). No other schema change.
- **Bible wording is never stored or shown in these screens.** Meet cards and context cards are our own words; Bible
  references are shown as references only (no translation label).
- **When things show** (Release builds hide drafts, as today):
  - Meet cards show when the journey has `biography` cards and (`journey.reviewed` or `ContentGate.showsDrafts`).
  - A stop's date note, context cards and Scholars differ show when (`stop.reviewed` or `showsDrafts`).
  - A journey with none of these looks exactly like today (`JourneyPlain`): no person button, no new sections.
- **Meet opens by itself the first time** a journey with visible Meet cards is opened. It's remembered per journey
  in a new UserDefaults key `journeys.meetSeen` (a set of journey IDs). It reopens any time from the person button
  in the journey header. Reset progress clears the key. `-uiTestStore` uses its own isolated defaults, as today.
- **The stop sheet keeps the Chapters list**, below Scholars differ, as the mockup shows. The pinned button reads
  "Read <first unread chapter in this stop>", or the stop's first chapter once all are read.

---

## Checkpoint A — Meet (`JourneyMeet`, `JourneyMeetLast`)

1. Add `references` to `JourneyBiographyCard` and `note` to `JourneyDate`, decoded with defaults. Update the file
   validation tests: every `sourceIDs` entry in a biography card must exist in the file's `sources`.
2. Put Paul's three Meet cards into `paul.json` (both copies, byte-identical). Copy this exactly; it's the reviewed
   wording from the content draft, still `reviewed: false` at journey level until Rome signs it off:

```json
"biography": [
  { "title": "Between two worlds",
    "text": "Paul grows up in Tarsus, a busy port in what is now southern Turkey. He’s a Roman citizen from birth, but also a Jew living far from Jerusalem, in a land Rome rules. He trains as a Pharisee, a strict teacher of God’s law, under the famous Gamaliel. That law shapes how he sees everything. His Hebrew name is Saul; his Roman name, Paul.",
    "references": ["Acts 22:3", "Acts 22:25–28", "Philippians 3:5", "Acts 13:9"],
    "sourceIDs": ["S6-5"] },
  { "title": "The turning point",
    "text": "Picture Saul on the road to Damascus, arrest papers in his bag. He has spent months hunting Jesus’ followers. Then a light from heaven drops him to the ground, and a voice asks why he is persecuting him. It’s Jesus, alive. Around AD 34 or 35, the church’s worst enemy becomes its most famous messenger.",
    "references": ["Acts 9:1–19", "Acts 8:3", "Galatians 1:13"],
    "sourceIDs": ["S4-2", "S6-5"] },
  { "title": "Why his letters matter",
    "text": "Paul never writes his life story, and Acts isn’t a full biography. So his letters are the closest we get to hearing his own voice. They’re real mail to real churches with real problems. On this journey, you’ll read each letter where Paul wrote it: 1 Thessalonians in Corinth, Philippians under house arrest in Rome. Dates are approximate, and where scholars differ, we say so.",
    "references": [],
    "sourceIDs": ["S6-5", "S4-7"] }
],
"sources": [
  { "id": "S6-5", "author": "David B. Capes, Rodney Reeves and E. Randolph Richards", "degree": "PhD, Southwestern Baptist Theological Seminary (all three)", "title": "Rediscovering Paul: An Introduction to His World, Letters, and Theology, 2nd ed.", "publisher": "IVP Academic", "year": "2017", "pages": "5–7" },
  { "id": "S4-2", "author": "J. Paul Tanner", "degree": "ThM, PhD", "title": "A Chronology of the Apostle Paul, 2nd ed. (teaching paper)", "publisher": "", "year": "2003", "pages": "2" },
  { "id": "S4-7", "author": "J. Paul Tanner", "degree": "ThM, PhD", "title": "A Chronology of the Apostle Paul, 2nd ed. (teaching paper)", "publisher": "", "year": "2003", "pages": "6–7" }
]
```

3. **`JourneyMeetView`** (new), as the mockups show:
   - back button, Draft badge (debug only), Skip on cards 1–2;
   - the character's art, small, beside "MEET" and the name and subtitle;
   - a swipeable card pager: "1 OF 3 · BETWEEN TWO WORLDS", the text, references joined with " · ", and an
     "N sources" button that opens the Sources sheet for that card;
   - page dots;
   - **Next** on cards 1–2 and **Start journey** on the last card. Start journey, Skip and back all close Meet and
     show the journey map, and mark Meet as seen.
   - VoiceOver reads "Card 1 of 3, Between two worlds", then the text. Next and Start journey are plain buttons, so
     VoiceOver users never need to swipe. Reduce Motion: no slide between cards, just a change.
   - At the largest text size the card scrolls inside the screen; the bottom button never covers text.
4. **Journey header:** a person button (top right, as on `JourneyTimeline`) opens Meet again. It appears only when
   Meet cards are visible.
5. **First open:** opening a journey with visible Meet cards and not in `journeys.meetSeen` shows Meet first.
6. **Tests:** decoding with and without the new fields; Paul's three cards load with their sources; visibility
   rules (reviewed or drafts); the seen key is set by Start, Skip and back, cleared by reset, and isolated under
   `-uiTestStore`. One UI test: open Paul's journey fresh, Meet appears, tap Next, Next, Start journey, the map
   shows; reopen the journey and Meet does not reappear; the person button brings it back.
7. Ruth (no Meet cards) opens straight to the map with no person button, exactly as today.

Stop and report.

---

## Checkpoint B — Stop sheet and Sources (`StopContext`, `StopContextScrolled`, `SourcesSheet`)

1. **`StopCardView` redesign**, top to bottom, as the mockups show:
   - "STOP n" plus " · " and `date.label` when there is a date; Draft badge (debug only);
   - the stop title, then its `reference`;
   - the `date.note` box, when there is one;
   - "WHAT HAPPENED" and `happened`;
   - **The world back then** card: Political, Cultural and Spiritual tabs, showing only the kinds the stop has (no
     empty tabs; no card at all if none), each with an "N sources" button;
   - **Scholars differ** (dashed box) with its own source count, when present;
   - **Chapters**, the existing list with read state and tap to read, unchanged in behaviour;
   - the pinned **Read** button (see Decisions).
   - `lookedLike` and `whyItMatters` keep showing where they have text, as today, under What happened.
   - A stop with no new content keeps today's content in the new layout. In Release, unreviewed stops still hide
     the narrative as today.
2. **`JourneySourcesSheet`** (new), from any "N sources" button:
   - a title naming what it's for ("Corinth · The world back then", or "Meet Paul · Between two worlds");
   - one row per source: author, degree, title, publisher and year, "p. pages";
   - a row "The Bible" with that card's or stop's references, when there are any (no translation label);
   - the footer line from the mockup: "Every source is by a Christian scholar with an MDiv, ThD, PhD or DPhil."
   - A source ID that can't be found is skipped silently in Release and fails a test.
3. **Test fixture:** a test-only journey file (not in the app bundle) with one stop that has a date and note, all
   three context kinds, Scholars differ and sources, using the Corinth text from `source/StopContext.dc.html`. Use
   it for unit and UI tests and previews. Paul's real stops don't get context in this stage.
4. **Tests:**
   - the sheet shows only the tabs a stop has;
   - Release gating hides date note, context and Scholars differ on unreviewed stops;
   - the Sources sheet lists the right sources and references for a card;
   - the Read button picks the first unread chapter, then the first chapter;
   - the Chapters list still opens the reader.
   - One UI test opens the fixture stop, switches tabs, opens Sources and closes it.

Stop and report.

MUST STILL WORK (check each on the Simulator, screenshots in the report):
1. Journeys list: the same 13 journeys, order and progress.
2. Unlocked characters stay unlocked, with no repeat welcome.
3. A stop's chapter opens the reader, and finishing it updates the map.
4. Ruth, Jonah and every journey without Meet cards look exactly like `JourneyPlain`.
5. The Continue button on the island and the widgets are unaffected.

PROOF: the tests above, plus the Stage 43 permanent tests unchanged and passing. If a Stage 43-only test must
change because Paul's file now has Meet cards, change only that expectation and say so in the report.

ACCEPTANCE (Rome on his iPhone, Debug build):
- Open Paul's journey. Meet appears with three cards; Next, Next, Start journey.
- Reopen it: no Meet. The person button brings it back.
- Open any stop: the new layout and your chapters list.
- Open Ruth: exactly as before.

REVIEW: recommended before merging (new saved setting and reset change). Remove any worktree you create (L16).
