# BUILD — Stage 31: ESV, NIV, NLT and CSB (online translations)

**Branch:** `stage-31-online-translations` (from an up-to-date `main` after stage 30 is merged). If it isn't
checked out, or the tree has uncommitted changes other than the shared scheme, stop and tell Rome. Never commit
signing or scheme changes, `Secrets.xcconfig`, or any API key. Never print a key in logs, tests or reports.

## 0. Read first
1. `AGENTS.md`; `NOTES.md` on the Bible services, caching and stage 26 block format.
2. `Design/BibleReader/README.md`, **`DESIGN_SPEC.md` §10 Translations** (rewritten for this stage), §1, §9.
3. **Open every image** for this stage in all three themes, and its `source/*.dc.html`:
   - `screens/3-find-share-help/`: `Translations` (new), `Offline`
   - `screens/4-passage-formatting/`: `FmtSettings` (its Translation row opens the picker)
4. Code in this app: `Promised Land/Bible/BibleService.swift` (catalog, `niv`/`nlt`/`csb` entries,
   API.Bible client, 30-day cache), the stage 26 block JSON model and renderer, the reader's translation chip,
   Go to, the reading gate's word count, and every place a verse is quoted (book page "Look for", share card,
   wrong-answer box).
5. **Working reference (Rome's other app, read only, don't edit):**
   `PromisedLand-BibleReader/Prayerfully/Services/ScriptureService.swift`
   - ESV: lines ~329–443 (`https://api.esv.org/v3/passage/text/`, header `Authorization: Token <key>`).
   - API.Bible: lines ~535+ (`https://rest.api.bible/v1/`, header `api-key: <key>`).
   Reuse its request building, error handling and parsing ideas. Don't copy Prayerfully types wholesale; adapt
   them to Promised Land's `BibleService` protocol.

## 1. Investigate first, then report before building
Answer briefly, with file/line references:
- How `BibleService` and the catalog choose a source today, and what happens now when NIV/NLT/CSB is picked
  with no key.
- How the API.Bible cache stores chapters (where, key, expiry) and whether it can hold stage 26 blocks.
- What API.Bible returns for a chapter in `content-type=json` (or html) — can you get paragraphs, poetry
  indents and headings from it? Same question for the ESV API (`include-headings`, `include-verse-numbers`,
  html endpoint `/v3/passage/html/` vs text).
- How the reading gate counts words, and whether it works the same on fetched text.
- How keys reach the app today (Info.plist from an xcconfig?). If there's no mechanism, propose one: a gitignored
  `Secrets.xcconfig` (+ committed `Secrets.example.xcconfig` with empty values) feeding Info.plist keys
  `ESV_API_KEY` and `API_BIBLE_KEY`.
If the answers change the plan below, stop and report. Otherwise continue.

## 2. Keys and licences (free, non-commercial — Rome, 5 Dec 2026)
- Keys: `ESV_API_KEY`, `API_BIBLE_KEY` from `Secrets.xcconfig` (gitignored; check `.gitignore`). With no key,
  that translation shows in the picker as unavailable ("Coming soon" in muted text, not tappable) and the app
  works normally on ASV/KJV/BSB. Tests must pass with no keys.
- API.Bible Bible IDs for NIV, NLT, CSB: look them up from the `/v1/bibles` list once with Rome's key and put
  them in the catalog as constants. Don't call `/bibles` at runtime.
- Add a **"Before monetizing"** section to `NOTES.md`: these translations are used under free non-commercial
  terms; before ads, subscriptions, in-app purchases or a price, Rome must get a Crossway licence (ESV), a Biblica
  licence (NIV) and API.Bible Pro (NLT, CSB). Keep the limits below in that section.

## 3. Services
1. **`ESVService`** conforming to `BibleService`: fetch one chapter per request. Map to stage 26 blocks
   (paragraphs, poetry lines, section headings, verse runs). If the API can't give a structure, use plain verse
   paragraphs.
2. **API.Bible:** make the existing client produce stage 26 blocks for NIV/NLT/CSB the same way.
3. **Saved copies (licence rules — must be exact):**
   - API.Bible: cache chapters; refresh anything older than 30 days on next open; never keep beyond that
     without refreshing. One shared limit of 5,000 calls a month for all users, so never refetch a chapter
     that's cached and fresh, and never prefetch whole books.
   - ESV: keep **at most 500 verses** on the phone in total; when adding a chapter would go over, remove the
     oldest-opened chapters first (LRU). Add a test for the 500-verse cap.
   - Don't prefetch the next chapter for online translations.
4. **Offline / errors:** an online translation with no saved copy falls back to the built-in ASV and shows the
   `Offline` banner, generalised to the chosen translation ("The ESV needs the internet…", "Try ESV again").
   Reading still counts. Same for a server error or rate limit (no technical message to the user).

## 4. Screens (all three themes, theme tokens only)
1. **Translation picker** exactly as `Translations`: two groups, "Built in · works offline" (ASV, KJV, BSB) and
   "Online · recent chapters work offline" (ESV, NIV, NLT, CSB with the Wi-Fi mark and publisher), tick on the
   selected row, Done. Opened from the reader's translation chip, Text layout's Translation row and Go to.
   Rows are radio buttons for VoiceOver ("English Standard Version, ESV, selected").
2. **Copyright line at the end of every chapter,** under the last verse, small muted text, per translation
   (exact wording from each publisher's terms; put the strings in one place). ESV's includes "ESV" and a
   tappable link to esv.org. Public-domain translations: "ASV · Public domain" etc.
3. **Settings → About:** a "Bible translations" list with the full ESV, NIV, NLT and CSB copyright notices.
4. **Quoted verses** (book page Look for, share card, wrong-answer box, anywhere else) show the translation
   abbreviation next to the quote and use the reader's selected translation when it has the text saved;
   otherwise ASV, labelled ASV. This also fixes quotes labelled WEB.

## 5. Must not change
Reading counts, the gate's rules, rereads, crowns, richness, the island, journal data. Switching translation
mid-chapter keeps the same chapter and position. No schema change unless investigation shows one is needed —
then stop and tell Rome first.

## 6. Tests and finish
- Tests: block mapping for a prose chapter and a Psalm from saved sample responses (fixtures, no network); ESV
  500-verse cap; 30-day refresh; fallback to ASV with no network and no key; quote labels.
- Build and run all tests. Check in the Simulator with keys: John 3 and Psalm 23 in ESV, NIV, NLT, CSB in all
  three themes; turn the network off and confirm the fallback and that recently opened chapters still open.
- Update `NOTES.md` (services, cache rules, "Before monetizing"). Commit on the branch with a clear message and
  report: what you built, test results, anything that differs from the mockups, and the API.Bible IDs used.
