# BUILD — Stage 26: Bible text with real formatting (ASV, KJV, BSB)

**Branch:** `stage-26-bible-text-formatting` (Rome creates it from a clean `main` before you start.
If it isn't checked out, or the working tree has uncommitted changes, stop and tell Rome.
Exception: `Promised Land.xcodeproj/project.pbxproj` and the `Promised Land` scheme may show Rome's own
signing settings for running on his iPhone, left uncommitted on purpose. Leave those lines alone and
never commit them; if your work must change `project.pbxproj`, tell Rome first.)

## 0. Read first
1. `AGENTS.md` (all of it), and `NOTES.md` entries about the built-in ASV.
2. `Design/BibleReader/README.md`, `DESIGN_SPEC.md` (§4 Passage formatting and §10 Translations),
   `BUILD_PLAN.md`.
3. The formatting mockups: open every image in `Design/BibleReader/screens/4-passage-formatting/`
   and their `source/Fmt*.dc.html` files. They show what the stored data must make possible.
4. `Tools/BibleImport/import_bible.py`, `Promised Land/Bible/LocalBibleService.swift`,
   `BibleService.swift`, and `TranslationCatalog` (wherever it lives).

This stage is **data only**. No visible change to the reader yet — the current reader must keep
working exactly as it does now. The new reader screens come in stage 27.

## 1. Goal
Today the importer throws away paragraphs, poetry lines and other structure. Keep that structure
so the new reader can show real paragraphs, poetry, Psalm titles, Selah, Psalm 119 letter headings,
the Psalms Book I–V dividers and italic supplied words. Then add **KJV** and **BSB** as built-in,
offline translations next to the ASV.

## 2. Sources
- ASV: `Tools/BibleSources/eng-asv_usfm.zip` (already there).
- KJV: eBible.org `eng-kjv2006_usfm.zip`. BSB: eBible.org `engbsb_usfm.zip`.
- If you can't download them, **stop and tell Rome** the exact file names and that they go in
  `Tools/BibleSources/` (gitignored). Never substitute another source, and never type or generate
  Bible text yourself.
- Only the 66 Protestant books. Drop the Apocrypha if a source includes it.

## 3. New stored format (importer)
Update `import_bible.py` (keep it reusable, deterministic, no third-party packages). Per chapter,
store **blocks** in reading order instead of a flat verse list:

```json
{"chapters":{"23":{"title":"A Psalm of David.","blocks":[
  {"k":"q1","r":[{"v":1},{"t":"Jehovah is my shepherd; I shall not want."}]},
  {"k":"q2","r":[{"v":2},{"t":"He maketh me to lie down in green pastures;"}]},
  {"k":"q2","r":[{"t":"He leadeth me beside still waters."}]}
]}}}
```

- `k` = block kind: `p` (paragraph; also `m`, `pi`, `nb` — keep the original code), `q1`, `q2`, `q3`,
  `d` (Psalm title if it can't be the chapter `title`), `qs` (Selah), `qc` (Psalm 119 letter heading,
  e.g. "ALEPH."), `ms` (Psalms "BOOK I"…), `s` (section heading — only where the source has one;
  the ASV has none, the BSB has many), `b` (stanza break, no runs).
- `r` = runs: `{"v":N}` marks where verse N starts; `{"t":"…"}` plain text; `{"i":"…"}` italic supplied
  words (`\add`); `{"j":"…"}` words of Jesus (`\wj`, stored for later, shown as plain text for now).
  A verse can continue into the next block (no new `v` marker there).
- **Selah:** store just `Selah` (the ASV source has a stray `[` — strip it). Record in `NOTES.md`.
- Drop footnotes, cross references, Strong's numbers, `\r` parallel-passage lines and all markup,
  as today. Keep verse numbers exactly as the source; never renumber or invent verses.
- Keep the chapter `title` for Psalm titles (`\d`) as now.
- Output stays `Promised Land/Bible/Texts/<TR>/<TR>_<USFM>.json`. Re-run for ASV, KJV, BSB.
- Report the total size added. If all three together exceed ~20 MB, compress each book file with
  Apple's `Compression` (LZFSE), decompress on load, and say so.

## 4. Loading (app)
- `LocalBibleService` decodes the new format and **derives the existing `verses` list from the
  blocks** (joining a verse's runs with single spaces, italics and Jesus' words as plain text), so
  every existing feature — reading timer word counts, questions, the gate, search, copy — keeps
  working unchanged.
- Expose the blocks to the app too (e.g. `ChapterText.layout: [PassageBlock]?`, `nil` for API
  translations), ready for stage 27. Keep the models small and `nonisolated` where needed, per
  `AGENTS.md`. No SwiftData changes.
- Add **KJV** and **BSB** to the built-in translations, labelled "Built in · works offline", with
  their end-of-chapter notices:
  - KJV: "King James Version. Public domain."
  - BSB: "The Holy Bible, Berean Standard Bible, BSB is produced in cooperation with Bible Hub,
    Discovery Bible, OpenBible.com, and the Berean Bible Translation Committee."
- Don't change the default translation or anyone's saved choice. The saved-choice storage key
  stays the same; just add the new values.

## 5. Tests (Swift Testing, no network)
- Each translation: 66 books, 1,189 chapters, every chapter has at least one verse.
- **ASV parity:** for every ASV verse, the text derived from blocks equals the current shipped text,
  except Selah lines (list any other differences in your report and stop if there are many).
- Spot checks in all three: Genesis 1:1, Psalm 23:1, John 3:16.
- Structure: Genesis 1 has more than one paragraph block; Psalm 23 has `q1`/`q2` lines; Psalm 3 has a
  title and a `qs` block reading exactly "Selah"; Psalm 119 has 22 `qc` headings; Psalms 1, 42, 73,
  90, 107 each start with an `ms` block; the ASV has no `s` blocks; the BSB has some; ASV Genesis has
  at least one italic run.
- No markup left anywhere (`\`, `|`, `strong=`, `[Selah`).
- Each built-in translation loads a chapter with networking unavailable.
- Existing tests still pass; separate any pre-existing failures.

## 6. Docs
- `NOTES.md`: new round "Formatted built-in Bibles": format, sources, sizes, Selah fix, any
  verse-numbering quirks.
- `README.md`: six translations, three built in (ASV, KJV, BSB).
- `AGENTS.md`: add to §3 a line: **"Bible reader work: read `Design/BibleReader/` first (README,
  DESIGN_SPEC, BUILD_PLAN, and the stage's screens). The mockups are the source of truth for the
  reader's look and behaviour; never edit that folder."**

## 7. Report back (AGENTS.md §9)
Branch name; what changed; files; app size added; tests run and results; ASV parity result; the
mockup screens you checked the data against; Simulator steps for Rome (switch to KJV and BSB in
airplane mode, open Genesis 1, Psalm 23, Psalm 119, John 3 — the current reader should look the
same as before); suggested commit message, e.g. `Bible text: keep paragraphs and poetry, add KJV and BSB`.
