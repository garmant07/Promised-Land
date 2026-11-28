# BUILD — Stage 27 fixes: drop cap, spacing, theme contrast, and fast navigation

**Branch:** stay on `stage-27-reader-look`. Your Stage 27 work is not committed yet; keep building on it.
Same rules as the Stage 27 prompt (signing lines in `project.pbxproj` / scheme untouched).

## 0. Read first
- `Design/BibleReader/README.md`, `DESIGN_SPEC.md`.
- Re-open these mockups **and their `source/` files**, all three themes:
  `PolishRead`, `PolishFocus`, `PolishQuick` (Clay and Night were just updated — re-read them),
  `PolishChapters`, `FmtSettings`, and `screens/3-find-share-help/Jump` (the "Go to" screen).
- Rome tested on the Simulator. What he saw is described below; fix each item and say how.

## 1. Drop capital (wrong now)
- Now: the big first letter sits in its own column and the **whole paragraph** is indented beside it.
- Wanted (`PolishRead`): the letter takes about **2–3 lines** at the top-left; only those lines wrap
  around it. After that, text returns to the **full width**. The letter's baseline lines up with the
  2nd or 3rd text line.
- Hide verse number 1 when the drop capital is shown (the mockup shows "In the beginning", not
  "P ¹aul"). The rest of the first word follows the letter with no gap ("P" + "aul").
- Drop capital colour = theme **accent** in all three themes (it is cream in Clay right now).
- If true wrap-around isn't possible with SwiftUI `Text`, use TextKit (`UITextView`/`NSTextContainer`
  exclusion path) for the first paragraph only. Tell Rome which approach you used.

## 2. Text spacing
- Line spacing is far too big (the 1.7 line height looks like ~2.4). Body line height must equal
  **1.7 × font size** (19 pt → about 32 pt per line). Literata has tall built-in line metrics, so
  compute `lineSpacing = 1.7 × size − font.lineHeight`, never add 1.7× on top.
- Poetry: each wrapped line of the same poetry line uses the same 1.7 spacing; gaps between poetry
  lines are small (`FmtPsalm`), and only `b` blocks add a stanza gap.
- Verse numbers: a normal space **before** the number, no space after it, number hugging its verse
  ("earth. ²And the earth…"). There are double spaces and numbers glued to the previous verse right now
  ("Galatia:³  Grace").

## 3. Theme contrast and edges
- **Bottom edge:** in Clay and Night a cream strip shows under the content near the home indicator.
  The theme background must fill the **whole screen including safe areas**, in every reader screen and sheet.
- **Status bar:** light status bar text in Clay and Night, dark in Cream.
- **Top when controls are hidden:** text currently scrolls under the clock. Add a short page-colour
  fade behind the status bar so text never collides with it.
- **Aa panel** (`PolishQuick`): each theme button shows its own colours (Cream button = cream with
  dark text, Clay = clay with light text, Night = night with light text). Selected one has the ring.
  Serif/Sans: build your own segmented control from theme tokens (`PolishQuick-Clay/Night` source
  shows the colours); never the system white one. Every label must pass 4.5:1 in every theme.
- **Text layout sheet** (`FmtSettings`): build it from the theme tokens: page colour background,
  themed cards and rows, theme text colours, themed Done button, themed switches, and the **live
  preview** at the top as in the mockup. Labels are invisible in Clay and Night right now.
  Keep your extra Section headings switch. Replace the lone "ASV" pill with a proper
  "Translation  ASV ›" row.
- Add a test that renders each reader sheet's colour pairs through the contrast check, not just the page.

## 4. Fast navigation (the big one)
Rome: moving between chapters and books must be quick and never require going back to the Library.

- **One reader, content swaps in place.** Choosing another chapter or book replaces the text in the
  same reader screen (scroll to top, new reading session the normal way). **Never push or present a
  new reader on top of the old one** — today a new reader slides up as a sheet over the old one.
- **Back always returns to where the reader was opened from** (island or Library), in one tap, no
  matter how many chapters were visited.
- **Chapter sheet** (`PolishChapters`): opens from the title pill at a large height. Shows the book
  name, "N of M read · reading chapter X", a full grid of **all** chapters (6 per row, big tap targets,
  current one ringed), an **All books** button, and a "Go to John 3:16" field at the top.
  Tile colour: unread `#F3E8D4` / read `#DCE4BF` for now (stage 30 adds the rest).
- **All books** opens **Go to** (`Jump`): Old / New Testament switch, book list grouped by section
  (The Law, History, …) with chapter counts; tapping a book expands its chapter grid **inline**; the
  current book is expanded and scrolled into view when it opens; tap a chapter → the reader swaps to it
  and the sheet closes. Translation chip as in the mockup.
- **Go to field:** typing a reference jumps straight there: "John 3", "jn 3:16", "ps 23", "1 cor 13",
  "Song 2" (book names, common abbreviations, with or without verse). With a verse, scroll to that verse
  and briefly highlight it. Word search is still stage 32 — for non-references show "Word search is coming soon".
- Use `BibleCatalog` for names and chapter counts; add an abbreviation table and tests for the examples above.
- The old book page still says "Connect to the internet to load chapters of Galatians" while a built-in
  translation (KJV) is selected. Built-in translations never need the internet; don't show that line for them.

## 5. Report back
For each item above: what you changed, and a screenshot from the Simulator in **Clay** (or Night) for:
the drop capital paragraph (Galatians 1), Psalm 119 top, the Aa panel, Text layout, the chapter
sheet, and Go to with a book expanded. Tests run and results. Then Rome re-tests and commits.
