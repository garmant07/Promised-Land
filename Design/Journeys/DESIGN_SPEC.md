# Themes, Verse Taps, Journal & Journeys — Design Spec

Plain-language rules behind the mockups. The screen images and `source/` files are the reference for exact
layout; this file explains the system and the behaviour. Theme tokens (page, card, chip, text, secondary,
faded, accent, line) and fonts are the reader's: `../BibleReader/DESIGN_SPEC.md` §1–2.

## 1. Themes everywhere (Stage 37, `screens/8-app-themes/`)

• Island: only the status chip (top) and the main bar (bottom) take the theme, as a tint on iOS glass, not a solid fill. The island, sea and sprites are identical in every theme: compare the three rows.
• Settings › Appearance: Match iPhone, Cream, Clay, Night. One setting for the whole app; also in the reader's Aa panel. Match iPhone is the default for new users; existing users keep their choice.
• Match iPhone = Cream when the iPhone is light, Night when it's dark, switching live.
• Every other screen (Settings, Library, journals, journeys, quizzes, celebrations, friends, share) uses the reader's colours.
• Haptics switch (Stage 38) under Feel, on by default. The iPhone's own System Haptics setting always wins.

- **Glass bars:** status chip and main bar use the system glass material tinted with the theme's card colour
  (Cream ≈ 66 %, Clay ≈ 70 %, Night ≈ 72 % opacity in the mockup), a 1 pt light edge and a soft shadow.
  Icons and labels use the theme's main text colour. See `IslandNav*` source for exact values.
- **Contrast:** body text and controls 4.5:1 against their background, large titles 3:1, in every theme.

## 2. Haptics (Stage 38)

See the Haptics map in `BUILD_PLAN.md`. One helper, one Settings switch (Appearance › Feel, `ThemePicker`).

## 3. Verse taps (Stage 39, `screens/9-verse-taps/`)

• Tap a verse to select it. Tap more to add them, even far apart. Tap a selected verse to deselect it.
• Tap the margin or empty space to show or hide the bars. That never selects.
• Selected = soft accent tint + accent underline, so it never looks like a highlight.
• While verses are selected, the action bar replaces the progress pill: reference (Genesis 1:3, 5), count, Done, highlight colours, Copy, Share, Note. Picking a colour highlights every selected verse and clears the selection.
• Copy keeps today's format (verses in order, … between gaps, reference and translation at the end) and shows "Copied Genesis 1:3, 5".
• Press and hold opens Apple's standard menu: light on Cream, dark on Clay and Night (same rule as the status bar). Deep Dive is greyed out with "Coming soon" and switches on later.
• The tip shows once, the first time the reader opens after this update.
• Must keep: Copy and Note from the bar and from the menu, for one verse or many.

## 4. Journal (Stages 40–41, `screens/10-journal/`)

• Home is All entries, grouped by date (Pinned, Today, Previous 7 days, Previous 30 days, then months). Filters: All, Recently edited, Pinned, Books. Book journals are automatic filters, not folders to manage.
• View as (••• menu): List or Shelves. Shelves is today's look: each shelf with its journals standing as spines, a + spine to add a journal, and the plank. Spines are exactly the Library's Bible book spines (48 pt wide, 14 pt Literata name, 11 pt count at the bottom, thin line at the top, 9 pt apart, 8 pt #C79B72 plank; height from the entry count, never shorter than the name needs). Name text turns light on dark journal colours. Book journals use that book's Library colour. A 'By book' shelf comes first and fills itself. The choice is remembered. Tapping a spine opens that journal as a list.
• A row shows the title (or the first line when there's no title, like Apple Notes), time and a preview, the journal colour, and the verse reference.
• Journals screen (top left): All entries, Recently edited, Pinned; By book (automatic); My shelves with their journals and counts. New journal, New shelf.
• Editor: optional title, 'Edited' time at the top, the quoted verses at the top of a note made from verses. Verses that skip show '…' between them. 'Open' goes to the reader. The bottom bar moves the entry to another journal, pins, shares. Standard text box, so dictation and Writing Tools work.
• Editor ••• menu (`JournalEditorMenu`): Continue on a new page; Delete page (asks first). Apple's menu: light on Cream, dark on Clay and Night.
• Older notes (`JournalOldNote`), written before titles and quote cards: the quoted verse stays inside the text and all of it is editable. No quote card, and never split automatically. Pages tied to a book show a chapter chip under the date.
• Reader › Note from selected verses (`ReaderNoteNew`): an optional Title field above the note. Save works with a title, words, or both.
• Reader › tap a note mark (`JournalNotesSheet`): a sheet headed with the note's exact verses (NOTES · GENESIS 1:3, 5). One card per note: title, date, quote card, then a preview of the words. Older notes show their date and reference, then their text. Each card has an Edit button, so it's clear the note can be changed; tapping the card or Edit opens the editor, and changes save on their own.
• Search: one field for titles, notes and verse references ("John 3"), matches highlighted, All journals or the current one, offline.
• View and sort menu (•••): View as List or Shelves; Sort by Date edited, Date created, Title; Group by date; Select entries; New journal. Apple's menu: light on Cream, dark on Clay and Night.
• Swipe left: Pin, Move, Delete. Delete always asks first.
• Settings › Reflection & journal (`JournalPrivacy`): the two switches sit on the main Settings page, with no separate privacy screen: Lock journal with Face ID (off by default) and Show in iPhone search (on; hidden while locked). iPhone search finds entries by their title or by words inside them. There is no setting for where verse notes go. The note sheet picks the journal as it does today (a journal named after the book, else the most recently used journal, else My notes), the user can change it there, and every note always shows under its book.
• Nothing here changes reading history, quiz progress or the island.

## 5. Continue reading (Stage 42, `screens/11-continue-reading/`)

• Island: a glass Continue button sits just above the main bar: "Continue · John 4", then "3 of 21 chapters · about 6 min". One tap opens that chapter in the reader. Hidden while editing the island and while the first journey keeps the Library locked.
• It uses the app's existing reading suggestion (`ReadingSuggestion.make`). With no book started it reads "Start · Genesis 1" and "A place to begin". Minutes show only when the chapter's text is on the phone (about 200 words a minute); otherwise the second line is just the chapters.
• Basket (`IslandContinueBasket`): when produce is ready, the basket and Continue share one row: basket on the left, Continue beside it. Without the basket, Continue is centred. At large text sizes the title stays on one line and shrinks a little before the book name is shortened.
• Widgets: small (streak + Continue), medium (verse of the day + streak + Continue), and Lock Screen (streak circle, Continue rectangle). They follow the app's theme; Match iPhone follows light/dark. Lock Screen widgets are always the system's single colour.
• A widget's streak is worked out from the reading days, so it stays right after midnight without the app being opened.
• Tapping a widget opens that chapter. Verse of the day is in the reader's chosen translation when that text is already on the phone, otherwise bundled BSB. The widget never goes online.
• Siri and Shortcuts: "Continue my reading" and "New journal entry" (no screens; they open the same places). They also appear in Spotlight and can be put on the Action button. "New journal entry" respects the journal lock.

## 6. Journeys (Stages 43–45, `screens/12-journeys/`)

• Meet (`JourneyMeet`, `JourneyMeetLast`): up to 3 short swipe cards, '1 of 3 · title' on each. Next and Skip on cards 1–2, Start journey on the last. Reopen any time from the person button on the journey. The person button and Meet appear only when the journey has Meet cards.
• Timeline keeps today's map (numbered stops, dashed path, your avatar at your last stop) and adds: a date and Bible reference under each stop, and the 'Where am I in history?' strip (AD 30–70, gold up to now, the emperor at that time).
• Letter stops are small gold scroll tiles on the path: 'Paul writes 1 & 2 Thessalonians · from Corinth', with Read now or Save for later. Locked letter stops are dashed.
• Letters button (bottom left) opens Letters to read. Saved letters still count toward the journey.
• Stop sheet (`StopContext`, `StopContextScrolled`): stop number and date, title, reference and any letters written there, a fixed-date note when there is one, What happened, 'The world back then' (Political, Cultural, Spiritual tabs, each with its sources), then Scholars differ, then Chapters (each chapter in the stop with its read state, as today). The sheet scrolls; the Read button stays pinned at the bottom and opens the first unread chapter (or the first chapter, once all are read).
• Journeys with no history content yet (`JourneyPlain`) keep today's map exactly: no history strip, no person button, no letters. In Release, an unreviewed journey looks like this.
• Every letter is its own letter stop with its own Encouragement (Rome, 27 Dec): 13 letter stops on Paul's journey. 1 and 2 Thessalonians are two tiles, both from Corinth.
• Sources sheet: scholar, degree, book, page, and what each source supports. Only Christian scholars with an MDiv, ThD, PhD or DPhil.
• Letter stops (`LetterStop`): the letter, where and when Paul wrote it, a short story line, Read now and Save for later, then an **Encouragement** card. Encouragement appears only at letter stops: a short pastoral devotion rooted in that letter, with a title, a few warm sentences in our own words, one verse from that letter, 'Think about it' (one question) and 'Pray' (one line).
• **Bible wording (Rome, 27 Dec):** journey content never stores verse text, only references. A verse shows in the reader's chosen translation when that text is on the phone, otherwise in the BSB, labelled with the translation it shows (the same rule as verse of the day). The story text retells the Bible in our own words.
• 'Draft · not reviewed' shows only in debug builds. Unreviewed content never ships.

- Meet Paul and the Corinth stop show the real draft text from "Paul's journey: content draft" (27 Dec), not yet reviewed; the other boards' text is for layout only.
- Paul's stops, dates and letter placement: `BUILD_PLAN.md`, "Pilot: Paul's journey in historical order".

## 7. Characters (D11)

- Skin: tan `#CF9670` (Abraham, Moses, Samson, David, Jonah, Jesus, Paul) or lighter tan `#DBA67E` (Sarah, Ruth,
  Mary, Solomon, Daniel, John). Hair black `#2E2420`, except David (auburn) and Abraham and Moses (white).
  Eyes one shade darker than before.
- The `char_*` pictures are already updated. Stage 37 adds the matching avatar options and presets.

## 8. Profile & Settings (`screens/13-profile-settings/`)

Simple enough for a high school student to find anything fast.

• Every row says what it is in plain words, with a one-line explanation under it when the label alone isn't enough. A small icon sits on the left. Values (Match iPhone, ASV, 13–17) sit on the right before the chevron; switches replace the chevron. Switches use the same switch colours as the rest of the app (green on, sand off) in every theme.
• **Profile** (`ProfileTop`, `ProfileBottom`):
  - A labelled **Settings** button (gear plus the word "Settings") top left, Done top right.
  - Your character card (Edit avatar, Share).
  - Four tiles: day streak, chapters this year, % of the Bible, places on your island.
  - Scrolled: Your journeys (tap a person to open their journey; finished ones in full colour), Crowns (See your crowns, Throne room), then Reading history, Your basket, Edit island.
  - Rereads and most-read books move into Reading history. Journeys completed shows in the Your journeys card.
• **Settings** (`SettingsTop`, `SettingsBottom`), groups in order:
  1. Look and feel: Appearance (opens the theme screen), Haptics.
  2. Reading: Bible translation (opens the translation list), Always answer chapter questions (today's Strict mode).
  3. Journal: Lock journal with Face ID, Show in iPhone search, footer.
  4. You: Edit your character, Age group, Reading unlocks apps (coming later).
  5. Help: Show the welcome again, About Promised Land (translations, privacy, credits on their own page).
  6. Start over: Reset reading progress, in red; asks first; the journal is kept.
• These Settings screens replace the earlier card layout in `JournalPrivacy` (that mockup still shows the journal section's wording).
• "Always answer chapter questions" is today's Strict mode: a plain switch, off by default for everyone, with no grown-up check (the Kids rules were removed earlier; see NOTES).
• Developer tools stay at the very bottom, in debug builds only.
• Character pictures in these mockups are placeholders for the player's own avatar and each journey character's art.
