# Themes, Verse Taps, Journal, Journeys & Haptics — Build Plan

Picks up after the Bible reader build (last stage: 35, `stage-35-polish`, merged to `main`).
Every stage gets its own branch and merge, so you can undo any single stage.
Mockups, screen pictures and rules for every stage are in this folder (`README.md`, `DESIGN_SPEC.md`, `screens/`, `source/`).

## Goals

1. **Themes everywhere.** Cream, Clay, Night and a new **Match iPhone** option (Cream by day, Night when the
   phone is in dark mode) apply to every screen. On the island, only the nav bar follows the theme, as a tint on
   iOS 26's glass bars rather than a solid fill. The island art stays as it is.
2. **Haptics with a plan.** One consistent set of taps and bumps across the app (see the Haptics map).
3. **Quick tap selects verses**, one or several. Press-and-hold opens Apple's standard menu, with a greyed-out
   "Deep Dive — coming soon" row ready for the future feature. **Copy and Note stay one tap away** in both places.
4. **Journal:** edit entries, add titles, search, Apple Notes–style organisation, Face ID lock and Spotlight.
   (iCloud sync is moved to just before launch.)
5. **Faster return to reading:** a "Continue reading" button on the island, Home and Lock Screen widgets,
   and Siri/Shortcuts.
6. **Journeys that follow real history,** with a short "Meet [Character]" intro, context shown at the stops where
   it matters, and Paul's letters placed where he wrote them (each with Read now / Save for later).
7. **Every claim cited** to Christian theological scholars with an MDiv, ThD, PhD or DPhil.
8. **Audio follow-along:** on hold (research kept below).

## How every stage runs (unchanged)

1. **Rome**: start with a clean `main`, then create the stage branch
   (`git checkout main && git pull && git checkout -b stage-NN-name`).
   **Build every new feature on a new branch.**
2. **Rome**: open a **new chat** for each stage and give the agent that stage's prompt from `Prompts/`.
3. **Agent**: reads `AGENTS.md`, this plan and **the stage's mockups in this folder**, then touches
   only the files the prompt names. It reads other files only when it must. It builds **once, at the end**, and
   reports back as `AGENTS.md` §9 describes.
4. **Rome**: tests on the Simulator and on his iPhone. If anything differs from the mockups, it goes back to the
   agent to fix on the same branch.
5. **Rome**: commits, merges to `main` and pushes. The next branch starts only after that.
6. Whenever a design decision changes, Claude updates the mockups (canvas + this folder) **before** handing
   over a prompt.

## Stages

| # | Branch | What it delivers | Mockups |
|---|---|---|---|
| 36 ✓ | `stage-36-design` (design files only) | **Done 15 Dec.** Mockups for everything below in Cream, Clay and Night (canvas pages 8–12, saved here), and the 14 `char_*` pictures redrawn for D11. | All in `screens/` |
| 37 | `stage-37-app-themes` | **Themes on every screen.** It starts with an inventory: a list of every screen, sheet, alert and pop-up outside the reader that still uses system or hard-coded colours. Then each one moves to the reader's theme tokens (page, card, text, muted, line, accent), including Settings, onboarding and the avatar creator, the Library, journals, journeys and the world map, place cards and interiors, quizzes and reflections, celebrations and reveals, friends and groups, and share views. **Island:** only the nav bar follows the theme, as a theme tint on the system glass, not a solid fill. The island, sky, sea and sprites are unchanged. **Setting:** the choice is Cream / Clay / Night / **Match iPhone**, with Match iPhone as the default for new users; existing users keep their choice. It's in Settings and in the reader's Aa panel, it's one shared setting, and it changes the whole app at once. Includes a contrast test for text in every theme on every converted screen. Later screens are built with the tokens from the start. **Character presets (D11):** add a `SkinTone` option "lighter tan" `#DBA67E` and a `HairColour` option "black" `#2E2420` (new cases only, so saved avatars still decode). Set the 13 journey character presets to match their redrawn art: tan for Abraham, Moses, Samson, David, Jonah, Jesus and Paul; lighter tan for Sarah, Ruth, Mary, Solomon, Daniel and John. Black hair for all except David (keeps auburn) and Abraham and Moses (keep white). Players' own avatars are untouched. The `char_*` pictures were already updated on `stage-36-design`. | `IslandNav`, `ThemePicker` |
| 38 | `stage-38-haptics` | **One haptics helper** (`Haptics.swift`) used everywhere, following the Haptics map below. A Settings switch: Haptics On / Off (default On). The iPhone's own "System Haptics" off switch always wins. Haptics are added to existing screens per the map. Later stages call the helper and never add their own one-off haptics. | `ThemePicker` (Feel section) |
| 39 | `stage-39-tap-select` | Tapping a verse selects it, and tapping more verses adds them, even when they aren't next to each other. Tapping a selected verse deselects it. **Tapping the margin or empty space shows or hides the bars**, so there's one clear rule. An action bar shows the highlight colours first, then Copy, Share and Note. Highlights save as one run per block of neighbouring verses (existing `contiguousRuns`). **Press-and-hold** opens Apple's standard pop-up menu (Highlight, Copy, Share, Note) with a greyed-out **"Deep Dive — coming soon"** row at the bottom. Its hook is built so the real Deep Dive switches that row on later without touching selection. Copy and Share keep the verses in order, with "…" between gaps. **Must keep:** Copy and Note work from both the action bar and the press-and-hold menu, for one verse or many. Copied text keeps the reference and translation, using the existing `ScriptureCopyFormatter`. Note opens the journal with the verses quoted at the top. Tests cover copying one verse, a range and verses with gaps, and starting a note from each. The stage isn't done if either path is missing. A one-time **TipKit** hint teaches tap-to-select. Must not clash with scrolling, the chapter pill or focus mode. | `TapSelect`, `HoldMenu`, `TapTip`, `CopyDone` |
| 40 | `stage-40-journal-editing` | **Edit and title entries.** Every entry can be reopened and edited (text and title), with a quiet "Edited" date. Titles are optional: an entry without one shows its first line, the way Apple Notes does. A note started from several verses quotes all of them at the top. The text box is a standard system one, so dictation and Apple Intelligence Writing Tools work for free. **Saved data:** new optional fields on `JournalEntry` (`title`, `edited` date, a list of verse runs for selections that skip verses). All three default to empty, which means a new schema version, a migration test, and existing entries left untouched. Editing never changes reading history or quiz progress. **Follow-up (16 Dec):** the reader's notes sheet (tap a note mark) shows the note's exact verses, its title, quote card and words, with an **Edit** button on each note that opens the editor. The editor's ••• menu holds Continue on a new page and Delete page. Older notes keep their quote inside the text, with a chapter chip for book pages. | `JournalEditor`, `JournalEditorMenu`, `JournalOldNote`, `JournalNotesSheet` |
| 41 | `stage-41-journal-organise` | **Two views.** The ••• menu has **View as: List / Shelves**, and the choice is remembered. Shelves keeps today's look: each shelf with its journals as spines the same size as the Library's Bible books, a + spine and the plank, with an automatic "By book" shelf first. Tapping a spine opens that journal as a list. **Apple Notes–style organisation, kept flat.** The List home screen is **All entries**, with **Recently edited** and **Pinned** views. Book journals are automatic filters, not folders users have to manage. Shelves (folders) and journals remain for anyone who wants them, in a sidebar-style list with counts. Entries are grouped by date (Today, Previous 7 days, Previous 30 days, then by month). Sort by date edited, date created or title. Pin entries. Swipe to pin, move or delete (delete asks first). Move entries between journals. **Search:** one search field across titles, text and verse references ("John 3"), with matches highlighted, across everything or only the current journal. It works offline and stays fast with hundreds of entries. **Spotlight:** entries can be found from the iPhone's Home Screen search by title or by words inside them (opt-out in Settings; hidden while the journal is locked). The two journal switches sit on the main Settings page. Notes started from the reader can have a title. **Verse notes** go to My notes (or the journal chosen) and always show under their book; there is no setting for this. **Face ID lock:** optional "Lock journal with Face ID" in Settings (off by default), falling back to the passcode. Islands, Library growth and badges keep counting exactly as before. | `JournalHome`, `JournalShelves`, `JournalFolders`, `JournalSearch`, `JournalSort`, `JournalSwipe`, `JournalLock`, `JournalPrivacy`, `ReaderNoteNew` |
| 41b | `stage-41b-profile-settings` | **Profile and Settings, simplified** for high school and college readers. Every row says what it is in plain words, with a one-line explanation where needed. **Profile:** a labelled Settings button, your character (Edit avatar, Share), four tiles (day streak, chapters this year, % of the Bible, places on your island), Your journeys, Crowns, then Reading history, Your basket and Edit island. **Settings** in six groups: Look and feel, Reading, Journal (the Face ID and iPhone search switches move here from their own screen), You, Help (About Promised Land gets its own page), Start over. No setting is removed; Strict mode is renamed "Always answer chapter questions". | `ProfileTop`, `ProfileBottom`, `SettingsTop`, `SettingsBottom` |
| 42 ✓ | `stage-42-continue-reading` | **Back to reading in one tap.** A "Continue · John 4" button on the island opens the chapter directly. **Widgets:** a Home Screen widget (streak + Continue), a medium widget with verse of the day, and Lock Screen widgets (streak, Continue). **Siri & Shortcuts:** "Continue my reading" and "New journal entry", which also work from the Action button and Spotlight. The Continue button shares a row with the basket when produce is ready. | `IslandContinue`, `IslandContinueBasket`, `Widgets` |
| 43 ✓ | `stage-43-journey-data` | Journeys move out of `CharacterJourneys.swift` into JSON content files (`Content/Journeys/<id>.json`), the same way `BookOverviews.json` works. New fields: `biography`, `contextAtStop` (each context fact is tied to the stop where it matters), a `date` on each stop (with an `approx` flag), `letterStops`, `sources[]`, `sourceIDs` on every claim, `reviewed`, and an optional `encouragement` on letter stops only (title, text, one question, one-line prayer, Bible references). **Progress safety:** the stage starts with an investigation of how journey progress and unlocks are saved. Stop IDs stay stable, nobody loses progress or unlocks when stops are reordered, and an upgrade test proves it. At this stage the content is still the current text; only the structure changes. | none (data only) |
| 44 | `stage-44-journey-intro` | **A short start.** One swipeable "Meet [Character]" screen (3 short cards at most) with a big **Start journey** button. It can be skipped and reopened from the journey header. Political, cultural and spiritual context shows as a small "The world back then" card **at the stop where it matters**, not in a block before the first stop. Each card has a "Sources" button that opens the citation sheet. Written for teens and college students. The stop sheet keeps its Chapters list. Paul's three Meet cards are the first real content; journeys without Meet cards look exactly as today. | `JourneyMeet`, `JourneyMeetLast`, `StopContext`, `StopContextScrolled`, `SourcesSheet`, `JourneyPlain` |
| 45 | `stage-45-journey-timeline` | The journey path shows dates and eras ("c. AD 50 · Corinth"). Letter stops look different ("Paul writes 1 Thessalonians") with **Read now** or **Save for later**, and an **Encouragement** card: a short pastoral devotion rooted in that letter (letter stops only). Saved letters wait in a "Letters to read" tray on the journey, so the story keeps moving. A small "Where am I in history?" strip runs along the top. Required chapters follow the new order. | `JourneyTimeline`, `LetterTray`, `LetterStop` |
| 46 | `stage-46-journey-content` | Loads the reviewed content files: Paul first as the pilot, then the other 12 as each one passes review. No code beyond small fixes. | none |
| 47 | `stage-47-polish` | Real iPhone and iPad, all themes, Dynamic Type, VoiceOver (selection state announced), Reduce Motion, haptics on and off. Re-checks that Copy and Note work everywhere verses can be selected. **From the Stage 42 review:** tests for `journal/new` with the lock on and for links before onboarding; a widget render test that fails on a blank or clipped widget; links must not skip the first-journey welcome or close the avatar editor mid-edit; the widget updates after a reset when the theme or translation changes. Fixes only. | All |

Content work runs alongside stages 37–45.

## Decisions (Rome, 15 Dec 2026)

- **D1 — Journal:** edit entries, add titles, search, Apple Notes–style organisation (Stages 40–41), plus Face ID
  lock and Spotlight (41).
- **D2 — Press-and-hold:** Apple's standard menu with a greyed-out "Deep Dive — coming soon" row (replaces the
  earlier "coming soon" card).
- **D3 — Paul's letters:** placed where Paul wrote them, between Acts chapters, with Read now / Save for later.
- **D4 — Disputed dates:** show the main view, plus a one-line "Scholars differ" note naming the other view.
  Never present a disputed point as settled.
- **D5 — Themes:** app-wide; island nav bar only, as a glass tint; Match iPhone added and made the default.
- **D6 — Journey intro:** one short Meet screen; context shown at the stops where it matters.
- **D7 — Audio:** on hold. Research is kept below for when it comes back.
- **D8 — iCloud sync:** done once the app is ready to ship, not in this build (see "Before shipping").
- **D9 — Copy and Note:** must keep working, from one verse or many, through every change in this build.
- **D10 — Journal views:** List (Apple Notes style) or Shelves (spines the size of the Library's Bible books), switched in the ••• menu.
- **D11 — Historically accurate characters:** all journey characters have light brown/tan skin (two shades for variety), black hair (David red; Abraham and Moses white), and eyes one shade darker.

## Haptics map

The rule: haptics confirm something the user **did** or something they **earned**. They never fire for things
that happen on their own (none while scrolling).

| Moment | Feel | Notes |
|---|---|---|
| Select / deselect a verse | Selection tick | Lightest possible. |
| Highlight applied, entry saved, journal pinned | Light tap | |
| Press-and-hold menu opens | System default | Comes with Apple's menu. |
| Hold to finish a chapter | Rising ticks as the ring fills, then success | The signature moment of the app. |
| Quiz answer correct / missed | Success / soft tap | Never an "error" buzz for a teen's wrong answer. |
| Chapter complete, book done, character unlocked, crown | Custom celebration pattern (Core Haptics), timed to the animation | Used only for these, so they stay special. |
| Placing or growing something on the island | Soft thud | Matches the building landing. |
| Streak kept | Double light tap | |
| Swipe action passes its threshold | Light tap | Standard iOS behaviour. |
| Delete confirmed | Warning | The one place a firmer haptic fits. |

## Before shipping: iCloud sync (not in this build)

The project's migration tests build stores with iCloud turned off, so journals are probably saved on the phone
only. When the app is nearly ready to ship, one stage handles this. **It starts with an investigation:** what syncs
today, and what would have to change so the saved data can sync through iCloud (CloudKit needs every field
optional or defaulted, no "must be unique" rules, and optional links between items). The agent reports a plan and
waits for Rome's go-ahead before changing any saved data. Then: sync on by default, a status line in Settings, and
a test showing an existing store moves over with nothing lost. Until then, every new field added in this build
should be optional or have a default, so the move is easier later.

## On hold: audio follow-along (research kept for later)

Follow-along needs two things: the **audio** and **verse timings** (when each verse starts). The plan is to make
our own timings with a one-time tool (`Tools/AudioTiming/`) that lines up the text with the recording ("forced
alignment"). The results are stored as small timing files per chapter, so the app never has to work them out
on the phone.

| Translation | Audio | Timings | Licence | Status |
|---|---|---|---|---|
| **BSB** | Public domain recording | Our own tool | Free, public domain | **First choice when audio resumes** |
| **KJV** | Bible Brain (Faith Comes By Hearing) or a public-domain recording | Bible Brain timings where they exist; otherwise our tool | Bible Brain developer licence (check commercial terms) | Check which KJV recordings have timings |
| **ASV** | No good recording found yet | — | — | Text only for now |
| **ESV** | ESV API passage audio (MP3) | Our tool | Crossway's API is free for non-commercial use; storing audio offline and making timings need Crossway's written OK | Email Crossway |
| **NIV, NLT, CSB** | Recordings exist, but through API.Bible they need special audio licensing | Our tool, if allowed | API.Bible format rule: their text may not be turned into audio | Email support@api.bible |

**Rule:** the iPhone's built-in voices may read **only** the public-domain translations (ASV, KJV, BSB) aloud,
never NIV, NLT, CSB or ESV, under API.Bible's and Biblica's terms.

**Licensing emails (when audio resumes):** API.Bible (audio for NIV/NLT/CSB, offline caching, timing files), Crossway
(ESV audio offline + timings), Faith Comes By Hearing (KJV audio + timings, commercial terms for later).

## Content standard (applies to every biography, context card and date)

- **Who counts as a source:** a Christian theological scholar with an MDiv, ThD, PhD or DPhil, writing in a
  published commentary, introduction, Bible dictionary, peer-reviewed journal or seminary publication. The
  scholar's degree is checked and written into the sources list. Popular blogs, Wikipedia and AI summaries never
  count as sources.
- **Starting list (each person's degree to be confirmed when added):** D. A. Carson & Douglas Moo, *An
  Introduction to the New Testament*; Eckhard Schnabel, *Paul the Missionary*; Craig Keener, *Acts* commentary
  and *IVP Bible Background Commentary: NT*; Harold Hoehner, *Chronological Aspects of the Life of Christ*;
  Köstenberger, Kellum & Quarles, *The Cradle, the Cross, and the Crown*; Thomas Schreiner (Galatians, Romans);
  Darrell Bock (Luke, Acts); Eugene Merrill, *Kingdom of Priests* (Old Testament history); Longman & Dillard,
  *An Introduction to the Old Testament*; Walton, Matthews & Chavalas, *IVP Bible Background Commentary: OT*.
  Note: F. F. Bruce is a standard source but held no earned doctorate, so under this rule he isn't used as a
  primary citation.
- **Citation format:** author, credential, title, publisher, year, page. Each source has an ID, and each claim
  points to its source IDs.
- **No long quotations.** Write everything in our own words. A direct quote, if one is ever needed, stays very
  short.
- **No stored Bible wording (Rome, 27 Dec).** Journey content stores verse **references** only (like
  `BookOverviews.json`). The app shows each verse in the reader's chosen translation when that text is on the phone,
  otherwise in the BSB, labelled with the translation shown. Stage 45 adds a `verse` reference to `encouragement`;
  Stage 46 turns each journey's `unlockLine` (today an ASV quotation) into a reference shown the same way.
- **Review gate:** every file ships with `reviewed: false`, and Rome or Tyler checks each page reference against
  the book before it changes to `true`. Claude can draft from sources it can open, but it can't open most of these
  books, so a person has to check the page numbers.

## Pilot: Paul's journey in historical order (DRAFT, not yet reviewed)

Today Paul's journey runs Acts 7–28 and then Romans to Philemon in Bible order, so the letters come apart from the
events. Here is the proposed order, with each letter placed where Paul wrote it. The dates are approximate.
Working source: J. Paul Tanner (ThM, PhD), *A Chronology of the Apostle Paul* (2003), which builds on Harold
Hoehner and on Carson, Moo & Morris, *An Introduction to the New Testament*. Each row still needs checking against
the primary books above.

| # | c. AD | Stop | Read | Letter written here |
|---|---|---|---|---|
| 1 | — | Saul at Stephen's stoning; persecutes the church | Acts 7–8 | |
| 2 | 34/35 | Damascus road conversion | Acts 9 | |
| 3 | c. 37 | First Jerusalem visit | Acts 9:26–30 | |
| 4 | c. 45–47 | Antioch; famine-relief visit | Acts 11–12 | |
| 5 | 48–49 | First missionary journey (Cyprus, south Galatia) | Acts 13–14 | |
| 6 | c. 49 | Back in Antioch | — | **Galatians** (early view; others date it c. 53–55 from Ephesus: "scholars differ") |
| 7 | c. 49 | Jerusalem Council | Acts 15 | |
| 8 | 50–51 | Second journey: Philippi, Thessalonica, Athens | Acts 16–17 | |
| 9 | 51–52 | Corinth, before Gallio (the fixed date, from the Delphi inscription) | Acts 18 | **1 & 2 Thessalonians** |
| 10 | 53–56 | Third journey: Ephesus | Acts 19 | **1 Corinthians** |
| 11 | c. 56 | Macedonia | Acts 20:1–2 | **2 Corinthians** |
| 12 | winter 56/57 | Corinth | Acts 20:3 | **Romans** |
| 13 | c. 57 | Farewell to the Ephesian elders; arrest in Jerusalem | Acts 20–23 | |
| 14 | 57–59 | Prisoner in Caesarea (Felix, Festus, Agrippa) | Acts 24–26 | |
| 15 | 59–60 | Shipwreck and voyage to Rome | Acts 27–28:15 | |
| 16 | 60–62 | House arrest in Rome | Acts 28:16–31 | **Ephesians, Colossians, Philemon, Philippians** (Rome is the traditional view; some argue Ephesus or Caesarea) |
| 17 | c. 62–66 | Released; further travel (from the letters and church tradition, not Acts) | — | **1 Timothy, Titus** |
| 18 | c. 64–67 | Second Roman imprisonment and martyrdom under Nero (tradition; dates vary) | — | **2 Timothy** |

Hebrews stays out, as it does now.

**From the Stage 43 review (for Stages 45–46):**
- A stop is done when **every chapter** in its spans is read, so a stop that covers part of a chapter (Acts 9:26–30,
  Acts 20:1–2, Acts 28:16–31) finishes together with the stop that shares that chapter. Show the verse range in the
  reference, but expect both markers to complete together.
- A stop with no chapters counts as done at once. Letter stops must list their letter's chapters as spans
  (for example stop 6 spans Galatians 1–6).
- Acts 10 isn't in the pilot table but must stay in Paul's required chapters: the set of required chapters may not
  change (permanent test). Put it in a stop (stop 4) or leave it required with no stop.
- A stop holds **one** Encouragement. **Decided (Rome, 27 Dec): every letter is its own letter stop**, so stops 9
  (1 and 2 Thessalonians), 16 (Ephesians, Colossians, Philemon, Philippians) and 17 (1 Timothy, Titus) split into
  one letter stop per letter: 13 letter stops, each with its own Encouragement.
- Also decided 27 Dec: about 60 words per section; Galatians early (stop 6, c. AD 49) with "Scholars differ";
  the prison letters in Rome (stop 16) with a note on Ephesus or Caesarea.

## Content rounds

1. **Paul (pilot):** Meet screen, context-at-stop cards, the 18 stops above, sources. Rome or Tyler reviews it,
   then it loads in Stage 46.
2. **The other 12** (Jesus, Mary, John, Moses, Abraham, Sarah, David, Solomon, Ruth, Samson, Daniel, Jonah), two
   or three per round. Known date debates to flag: the date of the Exodus (early or late), the patriarchs, the
   order of events in the Gospels, and the date of Daniel.
3. The existing "why it matters" and "what it may have looked like" TODOs in `REVIEW.md` get filled in during the
   same rounds, under the same citation rule.

## Later ideas (not scheduled)

- SharePlay: read a chapter together on a call, for group islands.
- Game Center achievements for crowns and journeys.
- Apple Pencil handwriting in the journal on iPad.

## Things Rome provides along the way

- Page-reference checks on every content file (`reviewed: true`).
