For Rome and Tyler

The list of 20 is right. The other 46 books match approved files byte for byte. Keep 16 shared sprites unchanged during batches 14–17.

Branch stage-29-sprite-batch-14

1. All 66 checked. No additions, omissions or differing same-name scenes across reference/sprite-batch-4 through -13. Batch 13 also contains psalm1_scene.json. The app loads the matching psalms_scene.json (GenesisScene.swift:100,133).

2. Every file below depends on CodeSpriteLayouts.swift. All paths are relative to Promised Land/.

Landmark and general sprite substitutions (lines 10–19,89–99,137–161)
numbers_scene.json, deuteronomy_scene.json, joshua_scene.json, judges_scene.json, 1samuel_scene.json, 2samuel_scene.json, 1kings_scene.json, 2kings_scene.json, 1chronicles_scene.json, 2chronicles_scene.json, ezra_scene.json, nehemiah_scene.json, esther_scene.json.

Batch-three substitutions including chapter cards (lines 21–85)
proverbs_scene.json, ecclesiastes_scene.json, songofsongs_scene.json, jeremiah_scene.json, lamentations_scene.json, daniel_scene.json, hosea_scene.json.

Extra decorations apply to Judges, Ecclesiastes, Song of Songs and Lamentations (101–125). Both groups can repeat the landmark at completion (130–133).

3. Shared after substitution, each prefixed code_ (CodeSpriteArt.swift:5–18,40–42)
animal, banner, beehive, bush, campfire, field, flowers, grass, jars, lamp, pebbles, reeds, tent, tree, water, yoke.
Examples include 2john_scene.json:109 and matthew_scene.json:149.

4. Island art without a matching reference

Open sea — Island.swift:298
Coastal waves — Island.swift:277
Sand patches — Island.swift:258
Roads — Island.swift:263
Boats — IslandArt.swift:555
Throne — IslandArt.swift:902
Rewards — IslandArt.swift:874
Flourishes — PlaceArt.swift:714
Decorative paths, fences, benches, trees and lamps — PlaceArt.swift:719–740
Smoke — IslandLife.swift:88
Villagers, travellers and carts — IslandLife.swift:117
Produce baskets — IslandLife.swift:141
Birds — IslandLife.swift:228
Loading clouds — CloudCover.swift:155
Reveal dust and sparkles — IslandView.swift:1499

Excluded the approved Library and referenced ground and edges (reference/island-tile-builder.html:85,227,299 and IslandWalls.swift:31,59).

Risks
Existing substitutions would override replacement JSON. Changing shared sprites would alter approved books.

Open questions
None.

Changes made: None.
