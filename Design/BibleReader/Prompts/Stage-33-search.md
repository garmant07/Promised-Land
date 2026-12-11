# BUILD — Stage 33: Search

**Branch:** `stage-33-search` (from an up-to-date `main`). If it isn't checked out, or the tree has uncommitted
changes, stop and tell Rome. Never commit signing, scheme or `project.pbxproj` changes (iPad stays off), or keys.

## 0. Read first
1. `AGENTS.md`; `NOTES.md` on Go to (27, 163), the Bible services and stage 31 licence rules (155–158).
2. `Design/BibleReader/README.md`, **`DESIGN_SPEC.md` §9** (rewritten for this stage), §8 (Marker rule), §10.
3. **Open every image** in all three themes and its `source/*.dc.html`:
   `screens/3-find-share-help/`: `Jump`, `SearchResults`, `SearchOffline` (new), `SearchESV` (new), `NoResults`;
   `screens/1-reading-flow/` or wherever `FirstTips` lives (tip 1 text changed).
4. Code: `GoToView` and the reader navigator, `ESVService`, `APIBibleService`, `LocalBibleService`, the reference
   parser if one exists, the first-time tips view, `PerfProbe`.

## 1. Investigate first, then report before building
- How references are parsed today ("John 3:16", "ps 23", "1 cor 13", "song of songs 2", "jn 3") and gaps.
- How to search ASV/KJV/BSB on the phone fast (index or scan; time for "light" across the whole Bible; memory).
- ESV search: `https://api.esv.org/v3/passage/search/` (Prayerfully uses it — `ScriptureService.swift`).
  API.Bible: `/v1/bibles/{id}/search`. Paging, result shape, how matched words can be marked, and limits.
- How one search affects the API.Bible 5,000-calls-a-month shared budget and ESV's 5,000 queries a day.
If the answers change the plan, stop and report. Otherwise continue.

## 2. Build (all three themes, theme tokens only, exactly as the mockups)
1. **References** jump straight to the chapter/verse with no network call.
2. **Word search in the reader's current translation:** ASV/KJV/BSB on the phone; ESV via Crossway's search;
   NIV/NLT/CSB via API.Bible search. Online search runs **only when the reader submits**, shows a loading
   state, loads more pages only when the reader scrolls to the end, and keeps results **in memory only**
   (never written to disk). Count each call in the existing DEBUG usage counter.
3. **Results** exactly as `SearchResults`: reference, verse with matched words in Wheat (Marker rule, rounded
   strokes, dark ink), the chapter's growth dot, count label ("235 verses · tap to open"), filters All / Old
   Testament / New, chip showing the searched translation. Tap opens the chapter at that verse.
3b. **Licensed translations** (Crossway's display rule; Rome approved 10 Dec), exactly as `SearchESV`: an
   online search shows at most **100 verses**, and never more than half the verses of any one book. Count
   label "235 verses · showing the first 100"; no paging past the cap. Under the last result, the
   translation's notice from `BibleNotices` in small muted text; ESV's has a tappable esv.org link. Same cap
   and footer for NIV, NLT and CSB. Test the cap and the half-a-book rule.
4. **Offline or any search error/limit** → run the same search on the built-in ASV and show the banner exactly
   as `SearchOffline` (Try ESV again / Keep ASV results; use the actual translation name). No technical errors.
5. **No results** exactly as `NoResults`, with spelling suggestions and reference chips.
6. **First-time tips:** tip 1 text as in `FirstTips`. Shown once, as now.
7. The verse menu keeps Copy, Share, Note — no Search button.

## 3. Must not change
Reading counts, the gate, rereads, highlights, notes, translation caching and notices. Searching or opening a
result never marks anything read.

## 4. Tests and finish
- Tests: reference parsing (incl. abbreviations and numbered books); local search correctness; online request
  building from saved fixtures (no network in tests); results never persisted; offline/error fallback to ASV;
  filters; no-results state.
- Build, run all tests (citation-corpus failure is known). Simulator: "light", "shepherd", "John 3:16", "ps 23",
  a misspelling, in ASV and ESV, all three themes, network off. Measure local search time for "light".
- Update `NOTES.md`. Compare screenshots side by side with the mockups and list every difference. If something
  can't match, stop and tell me why instead of choosing your own version. Don't commit; report back.
