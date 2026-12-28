For Rome and Tyler
Inventory passed: `stage-37-starter-tile` is checked out at the Stage 36 `Updated roads` commit; no tracked project file is modified. The tile is feasible, but legacy occupancy, people, and reveal routing need explicit handling.

FINDINGS
1. `IslandPlacer.start` is (0,0,2), used by reservation, land, throne, roads and crowd hit testing (IslandPlacer.swift:13,46,56,200,366-383; IslandModel.swift:357-359,383,541-545; IslandView.swift:974-980). The player starts at the first land cell, not centre (IslandView.swift:1365-1369). The direct old-size assertion is TileRoadTests.swift:101; a 3x3 road test already exists at 81-90. Camera sizing is generic.
2. Auto Places have a one-cell gap, so new ones cannot occupy x=2/y=2. Moved Places there become conflicts, not nudges; extras there become conflicts (IslandModel.swift:384-390). Saved Places beside it are allowed; Library growth avoids moved Places by one cell (LibraryData.swift:139-160). Reserve 3x3 for new placement, never rewrite saved coordinates, and define a legacy-overlap policy.
3. Reserving 3x3 leaves room when Psalm 1 is last and should not change current placements unless a candidate used those cells. Add a generated/saved-layout regression test.
4. Crowd waypoints are normalized to the old 2x2 and scale with `size` (VillagerData.swift:154-157,247-249), so they enter the pool; the player wanders any land tile (IslandView.swift:1382-1387). Keep both on grass and retain the plaza hit rect so produce sharing remains tappable.
5. `SceneLayout` requires a book, chapter count and JSON events (GenesisScene.swift:3-16,135-174). A starter has none. Use a dedicated feature item/painter/reveal branch, like the Library, not a fake Place.
6. A Place currently exists from `ReadTally.booksInOrder`/`PlaceGrowth.isFounded` (IslandModel.swift:267-311; PlaceData.swift:171-182), feeding roads, cards, rewards, villagers, insight/sharing and widgets. Psalm 1 currently creates Psalms. Preserve existing readers by recognizing `PlacedItem(key: "psalms")`; later Psalms reads must still build the Place.
7. Normal reveals are book-growth steps (RevealPlan.swift:64-100); first journey adds only the Library step (HomeView.swift:1001-1007). Add a starter step/focus and route both flows to it. The known cloud ordering bug remains relevant because the item is newly introduced.
8. Starter taps have no route: current hit handling targets items/plots (IslandView.swift:1071-1085). Reuse a feature-style detail or Psalm 1 route. Edit mode drags only `allPlots`, so start remains fixed (IslandView.swift:1074).
9. Old assertions: TileRoadTests.swift:74,101. Sprite replacement affects GenesisSceneTests.swift:565-571. PlaceGrowthTests.swift:123-129 covers Psalms art, not starter behavior; add ownership, occupancy, people, tap and reveal tests.

RISKS
1. Legacy moved items/extras may overlap the art.
2. Psalm 1 may create/reveal a duplicate 66th Place.
3. Cloud/reveal timing may show then remove the tile.

RECOMMENDED BUILD ORDER
1. History-derived ownership and 3x3 reservation, preserving saved positions.
2. Feature art, tap route, and grass-safe people positions.
3. Normal/first-journey reveals, then regression tests.

OPEN QUESTIONS
What visual policy handles a legacy item inside 3x3? Should tapping open Psalm 1 or a starter detail card?

CHANGES MADE: None
