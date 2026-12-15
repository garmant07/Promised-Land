# Bible Reader — Design Spec

Plain-language rules behind the mockups. The screen images and `source/` files remain the
reference for exact layout; this file explains the system and the behaviour.

## 1. Themes (one token set, three values)

The reader has three themes, picked in the **Aa** panel: **Cream** (default), **Clay**, **Night**.
They apply to every reader screen, sheet and menu. Build one `ReaderTheme` token set.

| Token | Cream | Clay | Night |
|---|---|---|---|
| Page background | `#F7EEDD` | `#8C5847` | `#211710` |
| Card / sheet | `#FFF9EE` | `#7E4D3E` | `#2E2118` |
| Chip / button fill | `#EFE2C9` | `#7A4A3B` | `#3A2A1F` |
| Main text | `#3B2417` | `#FBEFE2` | `#F1E3CC` |
| Secondary text | `#7A5A45` | `#EAD3C2` | `#BFA88E` |
| Faded text (not the focus) | `#A8957E` | `#D9B8A6` | `#8C7864` |
| Accent (verse numbers, links) | `#A84A28` | `#FFDDC9` | `#EBA07D` |
| Go to / chapter-sheet search field | see `Jump`, `PolishChapters` | `#8C5847` + 1 px `#A87563` border | see `Jump`, `PolishChapters` |
| Verse menu background / text | `#3B2417` / `#FBEFE2` | `#3B2417` / `#FBEFE2` | `#F1E3CC` / `#2B1A10` |

- The book opening page uses a deep brown page with darker cards, one pair per theme:
  Cream `#5A3524` / cards `#43271A`, Clay `#6E3F31` / `#5E3628`, Night `#2A1D15` / `#3A2A1F`.
  Its back and save buttons are always light circles with dark `#3B2417` icons (they sit on the art).
- Clay's accent was lightened from `#FFD0B5` to `#FFDDC9` (27 Nov) so small verse numbers pass 4.5:1
  on the Clay page. Field placeholders use the theme's secondary text colour.
- Contrast: body text and controls must meet 4.5:1 against their background; large titles 3:1.
  Every mockup value already passes. If you derive a new colour, check it.
- Respect Dynamic Type for UI text where the layout allows, and Reduce Motion (fades instead of moves).

- **Status bar** follows the theme: dark icons on Cream, light icons on Clay and Night, on every screen.

## 2. Fonts

- **Bible text:** Literata (serif), 19 pt default, line height 1.7. The Aa panel offers Serif
  (Literata) or Sans (Bricolage Grotesque) and sizes 15–30.
- **Everything else:** Bricolage Grotesque (400, 600, 800).
- Both are free (SIL Open Font License). Bundle the `.ttf` files in the app and include the licence
  text in Settings → About/Acknowledgements. Rome downloads them from fonts.google.com.
- Chapter openings use a large **accent-coloured drop capital** (see `PolishRead.png`). It takes the
  first 2–3 lines only; those lines wrap beside it and the rest of the paragraph uses the full width.
  Verse number 1 is hidden when the drop capital shows, and the first word continues straight after
  the letter ("I" + "n the beginning").
- **Line height is 1.7 × the font size** (19 pt → about 32 pt per line), measured from baseline to
  baseline. Verse numbers have a normal space before them and hug the verse they start.

## 3. Reading layout

- **Continuous scroll** for the whole chapter. There is no page-turning and no Next button
  mid-chapter. Next chapter is offered only at the end, after finishing (gate below).
- **Top bar:** back, chapter title pill (tap → chapter sheet, `PolishChapters`), **Aa** quick panel.
- **Getting around (one reader, content swaps in place):** choosing another chapter or book replaces
  the text in the same reader — never a new reader pushed or presented on top. **Back always returns to the
  Library in one tap** (Rome, 11 Dec; replaces "where it was opened from"), wherever the reader was opened
  from: the island, the Library, a book page, Go to, search or a note. The Library's own back then goes to
  the island. The edge swipe does the same as the back button.
  - **Chapter sheet** (`PolishChapters`): book name and progress, every chapter as a big tile (6 per
    row, current one ringed), a "Go to John 3:16" field, and **All books**.
  - **Go to** (`Jump`, from All books): Old / New Testament, books grouped by section, tap a book to
    expand its chapters inline (current book open on arrival), tap a chapter to go.
  - Typing a reference ("jn 3:16", "ps 23", "1 cor 13") jumps straight there and briefly
    highlights the verse. Word search arrives in stage 32.
- **Edges:** the theme colour fills the whole screen including safe areas; light status bar text
  on Clay and Night; a short page-colour fade sits behind the status bar when the controls hide.
  Translation chip (e.g. `ASV ⌄`) above the chapter title.
- **Bottom pill:** reading progress ring, "Verse 4 of 31 · about 3 min left", search button.
- **Focus mode** (`PolishFocus`): controls fade away while scrolling down (more than ~20 pt) and return
  on a small scroll up (~11 pt) or a tap. Showing or hiding the controls **never moves the text**: they
  float over it, and the text keeps the same top and bottom space either way. Near the end of the
  chapter (the finish area in view) the controls stay shown and stop toggling.
- **Verse counter** in the pill: the verse at the reading line (about a third down the screen); when
  the end of the chapter is in view it reads the last verse ("Verse 22 of 22"). It changes only when
  the verse number changes.
- Scrolling must stay smooth on a real iPhone (no hitches): the screen does work only when a value
  actually changes, never on every scroll frame.
- **Welcome back** (`PolishResume`): reopening a chapter returns to the last verse, briefly
  highlighted, with a small "pick up here" note.
- **Loading / Offline** (`Loading`, `Offline`): built-in translations never need the network.

## 4. Passage formatting (`screens/4-passage-formatting/`)

Bible text keeps its real structure from the source files:

- **Paragraphs** (`\p`, `\m`, `\pi`, `\nb`): new paragraphs start a new block; verses inside flow together.
- **Poetry** (`\q1`, `\q2`, `\q3`): one line per line, with deeper indents for q2/q3 (`FmtPsalm`).
- **Psalm titles** (`\d`): small italic line above verse 1 (`FmtSelah`).
- **Selah** (`\qs`): on its own line, right-aligned, italic, muted colour — never as "[Selah". (`FmtSelah`)
- **Psalm 119 letter headings** (`\qc`): the Hebrew letter and its name (א ALEPH.) as section headers (`FmtAcrostic`).
- **Psalms Book I–V** (`\ms1`): a divider before Psalms 1, 42, 73, 90, 107 (`FmtBooks`).
- **Supplied words** (`\add`, italic in the ASV/KJV): shown in italics. Can be turned off.
- **Section headings:** the ASV has none — never invent them. Show them only when the translation's
  source has them (the BSB does).
- In Psalms the chapter title reads "Psalm 23", not "Chapter 23".
- **Text layout** (`FmtSettings`): live preview, paragraphs vs verse by verse, verse numbers,
  supplied words in italics, section headings (where the translation has them), and a Translation
  row. Every control uses theme colours — never system white cards or segmented controls.
- API translations (NIV/NLT/CSB) without structure fall back to plain verse paragraphs.

## 5. Book opening page (`Genesis*.png`)

- One per book, before chapter 1 and from the Library. It scrolls; "Start reading · Chapter N"
  stays pinned at the bottom (or "Continue · Chapter N" once started).
- Top: the book's illustration. Genesis has its own; every other book uses the **shared illustration**
  (`BookStarted`) until its own art exists — the app picks a book's art if present, else the shared one.
  Then the title and "Book 2 of 66 · The Law · 40 chapters" (Psalms: "150 psalms").
- **Not started:** no read count; button "Start reading · Chapter 1" (Psalms: "Psalm 1").
  **Started** (`BookStarted`): a progress bar with "3 of 40 read" under the title line, and the button
  "Continue · Chapter N" (the next unread chapter after the last one read).
- Four large stacked cards: **Written by**, **Written to**, **Covers**, **Look for**. Look for shows the
  book's key verse **in the reader's selected translation**, with the reference and translation
  abbreviation underneath. Then the book's parts ("TWO PARTS", "THREE PARTS"… as a list; Psalms'
  five books as a two-column grid, `BookPsalms`), then "Grows <the book's Place name> on your island"
  using the Place name from `PlaceData`.
- **Short page** (`BookShort`): in Release, a book whose overview is still `reviewed: false` shows only the
  illustration, title, meta line, progress, "Grows …" line and the button — no overview sentence, cards or
  parts. DEBUG shows the full page with the Draft badge.
- Content comes from `Content/BookOverviews.json` (66 books, `reviewed: false` → list in `REVIEW.md`,
  show as drafts per `ContentGate`). The JSON stores only a verse **reference**, never Bible text.

## 5b. Library (`Library*.png`, full length in `LibraryFull*.png`) and Welcome back (`PolishResume*.png`)

The Library is the existing `LibraryHubView` (opened by Read on the island) in the new look. Order, top to bottom
(Rome, 27 Nov):

1. **Header:** back to the island on the left. On the right: streak pill, then three icon buttons, left to right:
   **What can I build?** (opens the existing catalog), **Your journals** (opens the existing journals shelf) and,
   at the far right, **Theme** (Rome, 11 Dec): a half-filled circle icon; each tap switches Cream → Clay →
   Night → Cream, the same setting as the theme choice in Aa, applied instantly across the whole app. Label
   "Theme: Cream. Switch to Clay" (names follow the current theme). Each button has an accessibility label. Then the title "The Library" (no subtitle). **Go to has moved** (Rome, 11 Dec)
   — see item 4.
2. **Continue reading** card — the first thing under the title. Last chapter in progress, book progress, tap → the
   reader at the saved place. When nothing has been started it reads "Start here · Genesis 1".
3. **Volumes** card: a shelf of small spines (one per chapter read) with "15 of 1,189", and under it the Library's
   growth: stage art and name ("Reading room · 15 volumes · 2 notes"), a progress bar and "Library with wings in
   31 more" (from `LibraryStage`; at the last stage, the grand-library line). Tap → the Library on the island.
4. Filter chips: **All books**, **In progress**, **Read again**, then the **Go to** button (the bottom bar's
   **Read** icon, SF Symbol `book.fill`, 44 pt circle; opens the stage 27 Go to sheet straight to the book list),
   **pinned at the end of the row so it is always fully visible**. If the chips don't fit, only the chips scroll
   sideways; Go to never scrolls away or gets cut off. Empty filters show one friendly line.
5. **Shelves by Bible section**, one shelf each, **one row that scrolls sideways** (no stacked rows). The next
   spine peeks at the right edge to show there's more. "N of M chapters" on the right of the section name.
   Spines: height from chapter count (tall enough for the name), section colour, green fill for chapters read,
   chapter count at the foot. Tap → the book's opening page.
   **Spine sizes (`LibBooks`, Rome 11 Dec):** iPhone: 48 pt wide, book name 14 pt serif semibold, chapter
   count 11 pt bold, 9 pt between spines. iPad (regular width): 60 pt wide, name 19 pt, count 13 pt, 11 pt
   between spines. Height from chapter count as before, but never shorter than the name needs plus room for
   the top band and the count, so no name is ever cut off or shrunk. Names scale with Dynamic Type up to
   about 1.3×, then the spine grows taller rather than the text getting cut.
   The unread part of every spine is an **opaque light tint** of the section colour (mixed 50% with white) in
   all three themes, so the dark ink name reads clearly in Clay and Night (at least 4.5:1); the read part stays
   the full section colour. At the largest text sizes the section name and "N of M chapters" stack on two lines
   instead of wrapping awkwardly.
6. Footer: "<translation> is built in and works offline." (built-in translations only).

The reading room section is removed; its two items live in the header.

- **Welcome back:** reopening a chapter you left part-way returns to that verse, briefly marked in Wheat,
  with a pill "Welcome back · verse 14" and a **From the start** button. The pill fades after a few
  seconds or on scroll. Not shown when opening at the top or jumping to a verse.

## 6. Finishing a chapter (reading gate)

The rules in `ReadingGate.swift` and `NOTES.md` stay in charge (timer, Strict mode, Kids default to Strict,
"I read this in my own Bible"). The look and flow:

- **End card** (`PolishEnd`): at the end of the chapter, a card replaces the plain buttons: the next growth
  step's picture and line ("Finish to grow your garden · The tree of life sprouts", from the book's scene /
  Place data), **Hold to finish** (1.5 s hold, existing `HoldToFinishButton` behaviour), and a small row with
  "Skip to Genesis 2 ›" (moves on without counting this chapter). "I read this in my own Bible" appears there
  only when the chapter's text can't be shown (internet translations offline); built-in ASV, KJV and BSB never
  need it (existing rule).
  On the last chapter of a book the skip link is hidden.
- **Questions** (`Reflection`): a sheet over the brown island colour with a small island picture, progress
  dots for the 3 questions, ✕ (back to reading) and **Skip** (only when Strict is off). Card with
  "QUESTION 1 OF 3 · GENESIS 1", the question, answer rows, and **Check answer**. True/false and
  fill-in-the-blank questions use the same card, rows and buttons.
- **Wrong answer** (`Missed`): the right answer is marked "Answer", the pick "Your pick", and a box shows
  "Not quite. Here's where it is:" with the verse (in the reader's translation). Buttons: **Read it again**
  (back to that verse in the reader; the question set resumes where it was) and **Next question**.
  After the 3rd question the chapter counts.
  The verse comes from the citation in the question's text (e.g. "Genesis 1:3"; a range shows every verse in
  it). If a question cites no verse, the box reads "Not quite. It's in Genesis 1." with no verse text, and
  Read it again opens the top of that chapter.
- **No questions yet** (`ReflectWrite`): the same sheet with one reflection prompt, a text box, "Saved
  privately in your journal.", the journal row (change journal) and **Save and count it** (at least 2
  characters). Saving a note failing never stops the chapter counting (existing rule).
- **Chapter read** (`Complete`): check mark, "3 questions answered", "Genesis 1 is read", a card with what
  this chapter built (picture, "Built in your garden", line, "Genesis · 1 of 50"), chips (+1 volume on a first
  read, Chapter sown, streak), then **Next: Genesis 2 →** and **See it built on my island**, with "Keep
  reading? It plays when you're back on your island." The island's reveal already saves up changes, so
  reading on loses nothing. On a book's last chapter, Next becomes the book-finished moment (stage 30)
  or the island.
- Every screen in all three themes; the sheet's top area uses the book page brown for the theme (§1).

## 7. Rereading and Seed to Harvest (`screens/2-…`, `screens/5-…`)

- A reread uses the same gate (hold, then 3 questions; Skip when Strict is off).
- **A chapter's read count = the number of different days it was read** (checked reads, the reader's
  local calendar day). Reading it again the same day is welcome but doesn't add to the count. Every read
  is still saved as today; only the counting changes.
- **Rome's decisions (5 Dec):** the once-a-day rule applies only to reads made after the exact moment this
  version first runs; earlier reads count exactly as before. Each feature keeps today's choice of which reads it
  counts (crowns and journeys include old unchecked reads; richness and volumes count checked reads only) —
  Stage 30 doesn't change that, so nobody's existing progress moves.
- Rereads earn **richness and crown progress**, never extra volumes (volumes already count first reads only).
- Chapter tiles everywhere (chapter sheet, Go to, book page field) take their colour from that count. Each
  tile also shows dots for its read count (a star at Harvest):

| Times read | Level | Tile colour | On brown screens |
|---|---|---|---|
| 0 | Unread soil | `#F3E8D4` | `#6B4433` |
| 1 | Sown | `#DCE4BF` | — |
| 2 | Sprouted | `#A9BE7E` | — |
| 3 | Growing | `#5F8A4A` | — |
| 4 | Golden grain | `#C9932E` | — |
| 5+ | Harvest | `#8A3B1E` | `#E9764A` |

Text on tiles is dark ink, except Harvest (`#FFF3E6`) and unread tiles on brown screens (`#FBEFE2`).
Growing uses `#1A1008` (white failed contrast; changed in stage 30).

- **Book page, rereading** (`RereadBook`): once any chapter of the book has been read on 2+ days, the
  book page's progress bar is replaced by **Your field** (every chapter as a tile, tap to read it, legend),
  the crown line ("Crown: read every chapter twice · 6/50", from `minimumReads`/`crownsEarned`) and **Who
  belongs here** (characters whose journeys use this book; tap → their journey). Buttons: **Continue ·
  Chapter N** and **Read a chapter again** (opens the chapter sheet). The rest of the page is unchanged.
- **Reader, rereading** (`RereadReader`): a chip above the chapter title, "3rd time reading · Sprouted", and a
  short "Fresh eyes" tip on the 2nd+ read. The pill shows the tile it will grow to.
- **Chapter grows a level** (`RereadEnd`): replaces Chapter read for a reread that counts: old tile → new tile,
  "Third time through", "Genesis 1 is growing", the level strip, "Your garden grows richer" and the crown
  progress, then **Next** and **See my Genesis field** (the book page).
- **Read again the same day** (`RereadToday`): for a reread that doesn't count, the tile stays, "Read again
  today", "Rereads grow a chapter once a day. Come back tomorrow…", "Already counted today…", then Next and
  See my field. No volume, richness or crown change.
- **Book finished** (`BookDone`) shows in the reader, in place of Chapter read, when the final chapter of a book
  counts. It **replaces** the island's old "Place complete" banner (one celebration); See the garden plays the
  island reveal. **A character joins** (`CharacterUnlock`) restyles the existing character-journey unlock (rarity shows the character's real rarity: Common, Rare,
  Legendary). Celebration screens are dark in every theme (§1 book-page browns).

## 8. Verse actions and highlights (`VerseMenu*`, `HlMarker`, `HlPicker*`)

- **Press and hold a verse** → the verse lifts on a card and a menu appears: highlight colours on
  top (with a sliders button at the end), then Copy, Share, Note.
  A long verse's lifted card scrolls inside a card capped at 36% of the screen height; when a reader has
  more colours than fit, the colour row scrolls sideways.
- Tap a colour to highlight; the chosen colour shows ✕ and tapping it again removes the highlight.
- **Highlight style: Marker** (option B). Solid colour behind the words; highlighted words are
  always dark ink **`#2B1A10`**, in every theme.
- **Marker strokes** (`HlPolish`, chosen 5 Dec): every line of a highlight is its own rounded stroke
  (5 pt corners, 2 pt above/below and 3 pt left/right padding), shorter than the line so there is air
  between lines, and a small gap where one verse's highlight ends and the next begins. Never full-line
  square blocks, never touching. The verse number sits **inside** its verse's highlight, in dark ink.
  The text never moves when highlighted: the stroke reaches 3 pt past the words on each side (agreed
  5 Dec; the mockup's CSS padding nudges the text, the app doesn't). The colour sheet preview and the
  lifted verse in the menu use the same strokes.
- **Big first letter:** when verse 1 is highlighted, the drop capital gets a matching rounded tile
  (10 pt corners) behind it and turns dark ink. Tile proportions as in `HlPolish`: 46 × 58 pt at 19 pt body
  text, scaling with text size.
- **Note mark:** a verse with a journal note shows a small note icon right after its last word, in the
  theme accent colour. Tapping it opens that note; with several notes on the verse, a short list (date +
  first line) to pick from. VoiceOver: "Your note".

| Colour | Stored base | Cream shows | Clay and Night show |
|---|---|---|---|
| Wheat | `#E9B949` | `#F7D96B` | `#FBEBCB` |
| Sage | `#9DB36A` | `#BFD88C` | `#DCE6C2` |
| Sky | `#6FB2C2` | `#A9D4DE` | `#D2E5EA` |
| Rose | `#E08A74` | `#F2B3A6` | `#F6D2C6` |
| Lavender | `#A98BD1` | `#D2BEEB` | `#E3D8F2` |

- Store the **base** colour; the display colour is chosen per theme at draw time.
- **Custom colours** (sliders button → `HlPicker`): up to 6 of the reader's own colours from an
  18-colour grid, plus show/hide for the 5 presets. A custom colour is shown mixed with white —
  30% on Cream, 70% on Clay and Night — then lightened further until dark ink reaches 7:1.
  The picker previews the colour in all three themes. Same logic as `HlPicker.dc.html` script.
- **Highlights belong to the verse** and show in every translation by default. A switch in the colour
  sheet, **"Same highlights in every translation"** (`HlPicker`), turns this off so each translation
  keeps its own. Every highlight is saved with the translation it was made in, so the switch can go
  either way without losing anything; when it's on and a verse has highlights from several
  translations, the most recent one shows.
- **Note** opens the journal (`ReflectWrite`) in that book's notebook with the verse and reference quoted
  at the top; saving makes an ordinary journal page that remembers its verse (for the note mark). Highlights and notes don't appear in the Library yet.
- Deep dive (tap a verse) is left as it is for now; how it opens is decided later.
- Search-word highlights in results and the "Welcome back" verse use Wheat with the same rule.
- **Share** opens a verse card (`ShareCard`, three card styles). **Copy** copies with the reference
  and translation.

## 9. Find and help (`screens/3-find-share-help/`)

- **Search and jump** (`Jump`): type a reference ("John 3:16", "ps 23") or words. Book grid with
  Seed to Harvest chapter tiles. Results (`SearchResults`) and an empty state (`NoResults`).
- **References never use the internet:** "John 3:16", "ps 23", "1 cor 13" jump straight there.
- **Word search uses the reader's current translation** (Rome, 10 Dec). ASV, KJV and BSB are searched on
  the phone. ESV is searched with Crossway's search endpoint; NIV, NLT and CSB with API.Bible's search.
  Online search runs only when the reader submits (not on every keystroke), shows a loading state, and
  loads more only up to the cap, and keeps results in memory only (never saved — ESV's 500-verse limit and API.Bible's terms). The chip shows
  which translation was searched; filters All / Old Testament / New.
- **Licensed translations** (`SearchESV`; Crossway's display rule; Rome approved 10 Dec): an online search
  shows **at most 100 verses**, and never more than half the verses of any one book (e.g. at most 12 from
  Jude). The count label says so ("235 verses · showing the first 100"); no paging past the cap. Under the
  last result, the translation's notice from `BibleNotices` in small muted text; ESV's has a tappable
  esv.org link. Same cap and footer for NIV, NLT and CSB with their own notices.
- **Filters with online search:** Old Testament / New run their own search for that part of the Bible
  (API.Bible's range option; for ESV, keep fetching pages and keep only that testament) until 100 matching
  verses or the end. The 100 cap is on what is shown, not on what is fetched. The count describes the
  filtered results ("18 verses in the New Testament"). The no-results screen only appears when that part
  of the Bible truly has no match.
  While a filtered online search is still fetching with nothing found yet, the list shows "Scroll to keep
  searching" (muted, centred) instead of the no-results screen. If the 10-call limit is reached, the results
  found so far stay, with "Type more words to narrow the search" under the list.
- **Offline or a search error** (`SearchOffline`): the same search runs on the built-in ASV with the
  offline banner ("Searching the ESV needs the internet, so these results are from the built-in ASV",
  Try ESV again / Keep ASV results).
- Results show the reference, the verse with the matched words in Wheat (Marker rule), a growth dot for
  that chapter, and a count ("235 verses · tap to open"). Tapping opens the chapter at that verse in
  the current translation.
- The verse menu stays Copy, Share, Note (no Search button).
- **First time in the reader** (`FirstTips`; new screen, Rome approved 10 Dec): shown once, the very first
  time any chapter opens, before reading. The Psalm 1 journey bubble stays, but waits until the tips are
  dismissed, so the two never show together; the verse-menu tip still shows on the first long press.
  Three short tips, shown once. Tip 1 now also says
  "Press and hold a verse to highlight it or write a note."

## 10. Translations

- **Built in and offline:** ASV, KJV, BSB (public domain).
- **Online:** ESV (Crossway's ESV API) and NIV, NLT, CSB (API.Bible). Used under the publishers' free
  **non-commercial** terms while Promised Land is free (Rome, 5 Dec 2026). Before any ads, subscriptions, in-app
  purchases or a price, the licences must be upgraded (Crossway for ESV, Biblica for NIV, API.Bible Pro for NLT
  and CSB) — this is in NOTES "Before monetizing".
- **Picker** (`Translations`): two groups, "Built in · works offline" and "Online · recent chapters work
  offline", each row with abbreviation, name and publisher; the selected one ticked. Opened from the translation
  chip, Text layout's Translation row and Go to.
- **Offline** (`Offline`): an online translation without a saved copy falls back to the built-in ASV with the
  banner; reading still counts.
- **Saved copies:** API.Bible chapters are cached and refreshed at least every 30 days (existing rule). ESV keeps
  **at most 500 verses** on the phone (oldest removed first), per Crossway's terms.
- **Notices:** every chapter ends with the translation's copyright line. For ESV it includes "ESV" and a tappable
  link to esv.org; the full ESV, NIV, NLT and CSB notices are listed in Settings → About. Any quoted verse elsewhere
  (book page Look for, share card, wrong-answer box) shows the translation abbreviation next to it.
- Verses quoted anywhere in the reader use the selected translation. Formatting (paragraphs, poetry, headings)
  comes from each service where it provides it; otherwise plain verse paragraphs.

## 11. iPad (`screens/7-ipad/`, approved by Rome 11 Dec)

Same app, same themes and tokens, same content and order as iPhone. iPad only changes size and placement.

**Which layout:** decided by the **window width**, never the device. Under about 700 pt (one-third or half Split
View, Slide Over, small Stage Manager windows) use the **existing iPhone layout exactly** (`iPadSplitThird`,
`iPadSplit*`): 44 pt buttons, 19 pt default text, 28 pt sides, iPhone sheets. None of the iPad sizes (50 pt
buttons, 22/26 pt text, popovers, centred cards) apply there (corrected 11 Dec).
Wider uses the iPad layout. Rotating or resizing switches smoothly and never loses the reading position.
Every orientation and multitasking size must work (App Store requirement for iPad).

**Reader** (`iPadReaderPortrait`, `iPadReaderLandscape`): one column, never two. Text runs nearly edge to edge:
40 pt side margins in portrait, 56 pt in landscape; the top bar lines up with the same edges. Default body
text 22 pt in portrait and 26 pt in landscape so lines stay a comfortable length; Aa still changes it, and iPad
keeps a separate size per orientation. Top-bar buttons 50 pt (iPhone 44). Verse counter slimmer: 54 pt tall,
max 560 pt wide, centred. End of chapter (`iPadFinish`): the finish panel replaces the counter, centred, max
620 pt. Welcome back (`iPadResume`): pill centred under the top bar.

**Popovers for small controls** (pointing at what opened them; tap outside to close):
- Aa (`iPadAaPopover`): text size, theme, **Serif/Sans**, translation, text layout. Translation swaps in inside
  the same popover; Text layout opens as a centred card (checkpoint 3). The translation chip opens the same
  translation popover.
- Chapter picker (`iPadChapters`): under the chapter title, 8 tiles per row; All books opens Go to.
- Verse menu (`iPadVerseMenu`): press and hold a verse → popover pointing at the verse (above it, or below when
  there's no room) with colours, ⋯, Copy, Share, Note. ⋯ turns the same popover into the colour sheet
  (`iPadColours`); Done returns. Never a popover on top of a popover.

**Centred cards for bigger tasks** (reader or island dimmed behind; Done / ✕ / tap outside closes):
Go to and search results (`iPadGoTo*`, `iPadSearch`, ~580–620 × 700–740 pt), share a verse (`iPadShare`, 620),
note and written reflection (`iPadNote`, 680, above the keyboard), first-time tips (`iPadFirstTips`, 560),
celebrations — chapter read, grows a level, book finished (`iPadCelebrate*`, 520) and a character joins
(`iPadCharacter`, 560; confetti across the whole screen). The share sheet opens as a popover from Share.

**Questions** (`iPadQuestion`, `iPadQuestionPortrait`): island scene fills the screen; the question card sits on
the right (max 620 pt) in landscape, centred in portrait. Missed answer as iPhone, inside the card.

**Book page** (`iPadBook`, `iPadBookPortrait`): landscape — illustration fills the left 40%, title, field (10
tiles per row), crown, Who belongs here and buttons on the right; overview cards scroll below. Portrait —
illustration across the top, then the iPhone column made wider, Written by / Written to side by side.

**Library** (`iPadLibrary*`): same order as iPhone. Portrait: Continue reading above Volumes + tabs, full width.
Landscape: Continue reading and Volumes shrink to one slim 84 pt row with the tabs and Go to under it, so about
three shelves show. The slim Volumes card keeps all of §5b's growth content in one line: stage art (52 pt),
"Reading room · 15 volumes · 2 notes", the progress bar, "Library with wings in 31 more" and "15 of 1,189";
only the small row of chapter spines is left out (Rome, 11 Dec). Tap → the Library on the island, as before. Spines 60 pt wide, names 19 pt, counts 13 pt (§5b). Header icons and the pinned Go to and
theme buttons as iPhone.

**Island** (`iPadIsland*`): keeps its shape (never stretched), sized to fill the screen; pinch to zoom in on a
Place, drag to look around, double-tap to reset. Buttons and cards stay where they are on iPhone; cards max
520 pt wide.

**Everything else** without its own iPad mockup (offline, loading, text layout settings, Psalms and short book
pages, profile, journals, What can I build?, character creator, Place details, settings): lists, forms and text
stay at a readable width (max about 700 pt) and centred, or open as a centred card. Nothing is simply stretched.

**Keyboard and trackpad:**
- Space / Shift-Space and ↑ ↓ scroll the reader; ← → previous / next chapter; ⌘F search; ⌘[ or Esc back;
  ⌘Return saves a note; number keys 1–4 pick an answer, Return checks; in search ↑ ↓ move, Return opens.
  All shortcuts listed in the ⌘ (hold) overlay with plain names.
- Hold to finish works with a trackpad click-and-hold and by holding Space or Return.
- Buttons, chips, tiles and spines show the standard pointer hover effect.
- Apple Pencil handwriting works in the search and note fields (system default; nothing to build).


## 12. Polish rules added 14 Dec (Stage 35)

- **Welcome back** (`PolishResume`): the saved verse opens **in the middle of the screen**, with the verses before
  it visible above, not pinned to the top. Very first verses of a chapter can't centre; they sit as high as the
  chapter allows. Same for any jump to a verse (search result, note mark, Go to John 3:16).
- **Marker strokes, first line:** every line of a highlight, including the first line of a paragraph, has the same
  height and vertical position around its text (`HlPolish`): 2 pt above and below the words, rounded corners,
  never stretching up into the paragraph spacing or out to the right margin past the words.
- **Journeys open the full reader:** reading a chapter from a journey (journey map, stop card, Insight Card) opens
  the same full-screen reader as everywhere else, on iPhone and iPad — never a smaller sheet or pop-up version.
  Back follows the §3 rule (to the Library).
