## For Rome and Tyler
Branch `stage-27-remove-forest` can lose the forest without changing reading history or schema. A moved forest can constrain Library growth, and the throne follows the outermost region. Removing the forest alone cannot guarantee unchanged positions.

## Test on your iPhone
None yet.

## For the Architect
### 1. Inventory (.swift)
- IslandEdit:32,82,210,214 delete forestKey, plot mapping and obsolete wording. IslandPlacer:16,101,238 delete forestSize, lookup and wording.
- IslandModel:8,32–33,59–60,67,82,113 delete forest comments, Kind.tree, Source.forest, book mapping arm and Feature.forest. No other production Kind.tree producer (487).
- IslandModel:127–128,149,158–170 remove forest from storage, equality and allPlots. Keep placements enumeration for books/Library.
- IslandModel:254,256–260,291,293–297,318–320,380,391 delete forestChapters consumption, key insertion, forestPlot placement, items, road input and constructor argument. Keep book order and routing.
- IslandModel:475–493,519–520,530,543–545 delete forestItems, ForestData capacity/count, source creation, tally and deduplication. Keep chapter key (535–537) for unchecked reads.
- PlaceData:668–714 delete ForestChapter and ForestData, exclusively forest content.
- Island:182,346–347 and PlaceArt:719–731 delete hit bounds, drawing and forestTree. Debug/SpriteBaseExporter:57,100–106,140–142,254 retire forest exports and up-check sample together.
- ObjectInsight:36–41,77 delete forest subject and label. ObjectInsightCard:267 replace preview. Friends:120 remove explanation. HomeView:1063,1070 remove debug tap option. UnlockNotices:66–69 delete banner and fallback.
- Keep independent book sprites CodeSpriteLayouts:48,149, extras PlaceArt:745–758, rewards RewardData:33,44 and highlight colour VerseHighlights:30.
- Tests: HitTestingTests:16,21,27,46–54 replace forest source/tree with tall extra and preserve occlusion checks. LibrarySummaryTests:58–59 drop tally comparison. LibraryTests:95 iterate books only. PlaceGrowthTests:87–98 replace forest assertions, :228 keep road count, correct comment.

### 2. Persistence
HomeView:853–856 saves every plot, including unmoved forest (IslandModel:159–170). Unknown keys become inert (IslandPlacer:49–50,100–103). No migration needed. IslandEdit:65–77 deletes leftovers on subsequent edit saves. Exempt the legacy row for strict retention. Never rerun migration (:286–305).

### 3. Connectivity
IslandEdit:48–55 reserves only books alongside start/Library for first reads. Layout/backfill does count forest as occupied and neighbour (IslandPlacer:90–92,241–280,344–357). Losing a five-wide intervening core allows gaps exceeding five (ReadPlacementTests:88). Saved plots remain unless nudged. Skirts and joinPieces reconnect land (:368–385,422–425), but search is capped (:327). Roads can fail silently or lack Library links (:494–514,552–565). Verify each book.

### 4. Decorations
Core excluded, disappearing fringe eligible (IslandEdit:83–91). Reuse backfill with fresh versioned repairKey because existing users may already be flagged (:112,152–193). Reserve nearest distinct open cells before moving. Only successful save sets flag. Failure retries.

### 5. Dependencies
None required. FirstJourney:14 “.feature(.library)”, HomeView:286 “psalms”, ContinueReadingUITests:31 “launchIsland()” (no UI forest references), ProfileView:95 “IslandPicture(island: island)”, InteriorView:247 “.single”, VisitedIslandView:60 “Island.build”, PromisedLandWidgets:48 “DailyVerse”, AppIntents:23,36 “ContinueReadingIntent”, “NewJournalEntryIntent”. Remove Friends:120 “Grown by reading” branch.

### 6. Cache
No mandatory invalidation across launches (IslandRenderCache:11–17, memory only). Defensive LandColourRules:14 version 7→8 covers model, scenes, Places, ground and chunks (IslandModel:209, IslandRenderCache:54–56,187,248–249,463,907,983). Update LandColourRulesTests:68 if bumped.

### 7. Proof
See 1. Red today: Genesis 2/Psalm 1 versus ordinary reads yield identical footprints/roads, no forest key, hits or notice. With old flag set, stranded extra relocates once across two launches. Assert unchanged reads, valid trees, saved coordinates and Library routes.

## RISKS
Library expansion can nudge automatic books (IslandPlacer:49–67). Throne is computed, unsaved (:201–207, IslandModel:159–170).

## OPEN QUESTIONS
Must the computed throne and expanded Library footprint stay fixed too?

## CHANGES MADE: None
Report only. Static investigation, no builds or tests.
