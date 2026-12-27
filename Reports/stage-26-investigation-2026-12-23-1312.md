For the owners

Bay generation adds the two land fingers. Removing them is straightforward, but deleting all bay logic alone cannot guarantee unchanged layouts or usable decorations.

0. Clean stage-26-bay-generation, HEAD = main = 598ceb0, Stage 25 sprite batch 13 (NOTES.md:3070).

1. IslandPlacer.swift:333–346,451–468 reserves 5×2 water beyond the skirt, flanked by two 1×2 land strips unless already water/land. The dominant plot-centre offset from (1,1) points outward, ties favour y. Gap, notch, bridge and enclosed-hole fills also extend land (349–398,469–529).

2. PlaceData.swift:26,159–162,292–310,554,600–625,639–640 assigns harbour, fishingVillage or coastTown to Jonah, Matthew, Mark, Luke, John, Romans, 1–2 Corinthians, Galatians, Ephesians, Philippians, Colossians, 1–2 Thessalonians, 1–2 Timothy, Titus, Philemon and 1–2 Peter.

3. Remove bay conflicts and water exclusions from reservations, skirts, fill and repair (IslandPlacer.swift:60–109,384–394,455–526). Tidy-up and visits regenerate differently (HomeView.swift:816–822, VisitedIslandView.swift:60). Checked colours, walls, paths and tapping for direct dependencies.

4. Fishermen and sailors still travel +x, potentially over land, including distant boats (VillagerData.swift:51–53,115–182, IslandView.swift:264). Scene boats stay intact, fallback docks with moored boats default inside at (0.78,0.78), facing +x (IslandModel.swift:434–468, PlaceData.swift:113, PlaceArt.swift:647–665).

5. No bay data persists. MyApp.swift:28 backfills missing books only (“saved[bookID] == nil”, IslandEdit.swift:85–112), then ContentView.swift:59 runs migration below v2, deleting automatic and conflicting moved rows (IslandEdit.swift:202–225). HomeView.swift:215–249 rebuilds saved coordinates, but changed Library avoidance or nudging can shift displayed automatic plots and later save them (IslandPlacer.swift:55–83,261–296, HomeView.swift:829).

6. Existing water blocks and anchors candidates, new bays aren’t prechecked (IslandEdit.swift:43–59). Removing water preserves findSpot’s 1–3 gap and three-cell edge test, legacy placement loses bay clearance and water anchoring (IslandPlacer.swift:127–179,277–317,410–418).

7. Isolated Swift using IslandPlacer.swift:440–530, empty bays, plaza inside first core, three-cell gaps, yielded solid 7×7, 15×7 and 87×47 (66 books). Enclosed holes fill, irregular notches or disconnection remain possible given bounded passes and repair limits (353,384,480–507).

8. Memory-only NSCache needs no version bump. Remove bay hashes (IslandRenderCache.swift:16,191,249,983, Island.swift:541).

9. Rewrite waterside, bayFlanks, noGaps and neverOverlaps (PlaceGrowthTests.swift:212, EditModeTests.swift:86–95,121,151, LibraryTests.swift:89–99). Rename fisherman’s water claim, which checks only plot exit (LifeTests.swift:66–77).

10. Test saved layouts first, then remove flanks, reservations and both placement branches’ bay logic. Delete dead bay helpers, near, landOnly, isWaterside, preview water, model fields and hashes above (IslandModel.swift:105–151,286–304,395–468).

RISKS
Stranded extras block saving (IslandModel.swift:388–393, HomeView.swift:840).

OPEN QUESTIONS
Where should stranded extras go?
May upgrades preserve displayed positions separately?

NOTICED BUT NOT FIXED
Boat routes already ignore bay direction.

CHANGES MADE: None
