# BUILD — Stage 30: Rereading and Seed to Harvest

**Branch:** `stage-30-rereads` (from `main` after stage 29). If it isn't checked out, or the tree has uncommitted
changes other than the shared scheme, stop and tell Rome. Never commit signing or scheme changes; if your work
must change `project.pbxproj`, tell Rome first.

## 0. Read first
1. `AGENTS.md`; `NOTES.md` on reading counts, richness, crowns, character journeys and stages 27–29.
2. `Design/BibleReader/README.md`, **`DESIGN_SPEC.md` §7** (rewritten for this stage), §1, §5, §6.
3. **Open every image** for this stage in all three themes, and its `source/*.dc.html`:
   - `screens/5-seed-to-harvest/ColorIdeas` (only the chosen Seed to Harvest column)
   - `screens/2-milestones-and-rereading/`: `RereadBook` (redrawn on the new book page), `RereadReader`,
     `RereadEnd`, `RereadToday` (new), `BookDone`, `CharacterUnlock`
4. Code: `Persistence.swift` (`recordRead`, `undoLastRead`), `GameProgress` (`readCount`, `isRead`,
   `chaptersRead`), `Crowns.swift` (`minimumReads`, `crownsEarned`, `crownsCast`), `PlaceData.swift`
   (`PlaceGrowth.richness`), `IslandModel.swift` (read tallies `distinct` / `total`), `LibrarySummaries.swift`,
   the stage 27 chapter-tile colour function, the stage 28 book page, the stage 29 Chapter read screen, and the
   existing book-complete and character-unlock celebrations (`CharacterUnlocks.swift`, `CharacterJourneys.swift`).

## 1. Investigate first, then report before building
Answer briefly, with file/line references:
- Every place that counts reads (tile colour, richness, crowns, journeys, streaks, Library volumes, the reveal,
  questions' "read before"). Which use distinct chapters and which use every `ChapterRead`?
- How the existing book-complete and character-unlock celebrations are shown, and whether restyling them to
  `BookDone` / `CharacterUnlock` can keep their logic (rarity scaling, ordering after the reveal) unchanged.
- **Would the once-a-day rule lower anything for existing data?** (e.g. a chapter read 3 times on one day now
  counts 1, so a tile, richness level or crown could drop; crowns already cast could exceed crowns earned.)
If the answers change the plan below, stop and report. Otherwise continue.

## 2. The rule: rereads count once per chapter per day
- A chapter's read count = **number of different local calendar days** with a checked read of it.
- Keep saving every read as today (`recordRead` unchanged, no schema change). Only the counting changes.
- **Never lower anyone's progress:** apply the rule to reads from the day this version first runs. Store that
  date once (`@AppStorage`, set on first launch of this version). Reads before it keep counting as they do now.
  Add a test that existing data gives the same counts, richness and crowns before and after the update.
- Volumes still count first reads only. Richness and crowns use the new count. Put the counting in **one**
  function every feature uses.

## 3. Screens (all three themes, theme tokens only)
1. **Seed to Harvest tiles:** the one tile function from stage 27 now returns all six levels with dots / star
   (`DESIGN_SPEC.md` §7 table), used by the chapter sheet, Go to and the book page field.
2. **Book page, rereading** (`RereadBook`): once any chapter has 2+ counted reads, swap the progress bar for
   Your field, the crown line and Who belongs here; buttons Continue · Chapter N and Read a chapter again
   (opens the chapter sheet). Field tiles open that chapter.
3. **Reader, rereading** (`RereadReader`): the "3rd time reading · Sprouted" chip, the Fresh eyes tip (2nd+
   read), and the pill's next-tile hint. Must not move text or affect the controls' show/hide.
4. **Chapter grows a level** (`RereadEnd`) and **Read again today** (`RereadToday`): shown instead of Chapter
   read for rereads that count / don't count. No +1 volume on rereads.
5. **Book finished** (`BookDone`) and **A character joins** (`CharacterUnlock`): restyle the existing
   celebrations to these designs, keeping their logic and order (after the reveal, per stage 29's gate). Show the
   character's real rarity.

## 4. Tests (Swift Testing)
- Count: 3 reads on one day = 1; reads on 3 days = 3; reads before the stored first-run date count as before.
- Existing data: counts, richness and crowns unchanged by the update; crowns available never negative.
- Tile level for counts 0–6; dots and star.
- Reread screens: counts → RereadEnd, same day → RereadToday; no volume change on either.
- Book page shows the field only after a 2nd counted read.
- Contrast pairs for the new screens in all three themes. Full suite via `xcodebuild test` (report the count).

## 5. Report back (AGENTS.md §9)
The investigation answers; what changed; files; mockups matched per theme and any differences; tests and count;
Clay screenshots of the book field, a reread chip, Chapter grows a level, Read again today, Book finished and a
character joining. Device steps for Rome:
1. Reread a chapter you read on an earlier day: Chapter grows a level; the tile colour changes everywhere.
2. Read it again straight away: Read again today; nothing else changes.
3. Open that book's page: Your field shows; Read a chapter again opens the chapter sheet.
4. Check your existing tiles, Places and crowns look the same as before the update.

Suggested commit message: `Reader: rereads count once a day, Seed to Harvest tiles and reread screens`.
