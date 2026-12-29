Read AGENTS.md and LESSONS.md, then do exactly what this prompt says.

TYPE: BUILD
BRANCH: stage-42-sprite-animations (created from main by the owner and already checked out. Do not create, switch, stash, commit, merge or push.)

TASK: When a chapter makes a tile grow, each piece arrives with its own approved move instead of the fade, and the growth moment stops blanking the tile.

READ FIRST:
- reference/sprite-animations/README.md, engine.js, moves.js, and the functions go, changes and draw in index.html. These files are the design. Copy their numbers and formulas exactly. If this prompt and those files disagree about motion, the files win. Say so in the report.
- reference/sprite-animations/ is new and untracked. That is expected. Do not change it.
- GenesisScene.swift (drawReveal), IslandView.swift (startReveal to drawDust), RevealPlan.swift, HomeView.swift (revealStepHandler, showNewGrowth, RevealCaption), IslandRenderCache.swift, IslandLayers.swift, CodeSpriteArt.swift (draw and box).
LESSONS THAT APPLY: L1, L3, L4, L13, L19

WHAT THE ARCHITECT FOUND (confirm at checkpoint 0):
- Every CodeSprite is painted only through box() in CodeSpriteArt.swift, so its blocks can be recorded without touching any art file.
- Scene tiles with an entry in `overrides` are skipped by IslandRenderCache (about lines 578-583 and 666). So a growing tile's sprites vanish from the start of startReveal until its beat starts, and again between beats.
- At launch the new growth shows through the opening clouds, because showNewGrowth only runs once they clear.
- drawReveal draws unchanged pieces first and changed ones on top, from a Dictionary (L19).
- No scene piece is mirrored today. Keep mirroring working anyway.

DECISIONS:
1. Blocks: let CodeSprite give its list of blocks (u, v, z, a, b, h, three colours, pitch) by running its existing drawing with a recording box. image() must give the same pixels as now. Do not retype, move or edit any sprite drawing.
2. Motion: one pure function takes a sprite, the sprite it replaces (or none) and t from 0 to 1. It returns the shapes in paint order: points, colour, opacity, plus the radial light for "glow". It contains everything in plan, moving and extras in engine.js. Drawing to the screen is a separate, thin step.
3. Which move: copy the table from moves.js, including ONE. Key it by app sprite name. Every sprite used by a scene file or the starter tile must have a move.
4. What counts as changed: compare sprite, u, v, width and mirror only. Ignore chapter and caption.
5. Order and timing: pieces start in the tile's normal drawing order (SceneSystem.drawOrder over the slot-sorted events, ground pieces first). Use index.html's rules: first start at 60 ms, gap = min(230, 1700 / number of changed pieces) ms, length from MOVES.
6. Drawing order: every piece keeps its normal place in the drawing order for the whole moment. Before its start, a new piece is not drawn, and a replaced piece still shows its old sprite. Once finished, a piece is drawn as its normal stored picture.
7. A replaced piece also glides from the old position and size to the new one, as in draw().
8. The beat stays up for the longer of today's time and (last piece finished + 0.6 s). The one landing haptic plays when the last piece finishes.
9. Several chapters at once: 2 or 3 play one after another as today. For the combined beat, only the focus tile uses the moves. Other tiles crossfade in place, in normal drawing order.
10. Starter tile: its three pieces use the same moves in StarterTileArt's order, with the same gap rule.
11. Library, throne and anything else that is not a scene tile or the starter tile: no change.
12. Scene tiles and the starter tile no longer draw the round dust puffs from drawDust, because the moves have their own dust. The gold stars stay as they are.
13. Reduce Motion: changed pieces crossfade in place over the current time, in normal drawing order. No movement, scaling, dust or stars.
14. Held tiles: a scene tile with an override is drawn at that older stage instead of being skipped, before its beat, between beats and until the moment ends. An override of 0 draws no sprites. Picture cache keys must use the stage actually drawn.
15. Launch: while the clouds are up and growth is waiting, the tile already shows its old stage. When the clouds clear, the growth plays once. The saved "seen" values are written at the same point as today, never earlier.
16. Edit mode: starting to edit ends the growth moment exactly as a skip does. The caption never shows while editing.
17. Tap to skip, the caption text, the camera glide, the character walking over and the order of welcome banners stay as they are.
18. DEBUG only, inside #if DEBUG: in Settings > Developer, next to the existing scene preview, add "Play growth" with a book and a chapter. It closes Settings and plays that chapter's growth on a tile already on the island. It writes no reading data, and afterwards the tile shows its true stage. Add a launch argument that does the same.

FILES YOU MAY TOUCH: the files under READ FIRST (except reference/), StarterTileArt.swift, the Developer settings file, DebugSeed.swift, ArtAssets.swift (only to empty the block list on a memory warning), NOTES.md, tests and test Fixtures, plus up to three new files for the moves, the motion and the drawing. Put new logic in the new files. IslandView and HomeView should grow as little as possible. For any other file: STOP and report.

CHECKPOINTS (build after each one that changes code):
0 - Check, read-only. Confirm the branch, that HEAD equals main, that only reference/sprite-animations is untracked, and the findings above. If any is wrong, STOP and report.
1 - Growth moment fixes (decisions 4, 6, 14, 15, 16) with today's fade still in place. Write failing tests first:
  - A tile held at stage n draws the same pieces as that stage, before a beat and between two beats.
  - Drawing order during a reveal equals the normal drawing order, for all 66 books at every stage, 20 runs each.
  - A piece whose only difference is chapter or caption is not counted as changed.
2 - Blocks and motion, not yet on the island (decisions 1 to 3).
  - Copy sprite_animations.json into the test Fixtures folder.
  - Test `moves` and `ms`: exact match for all 909 sprites.
  - Test `frames`: every shape in order, points within 0.02, opacity within 0.002, colour exact.
  - Test `checks`: all 951 pairs at the three times. Shape count exact. Each other value within 0.01 x the number of points.
  - Test that at t = 1 the shapes paint the same picture as image(), for every sprite, within 2 out of 255 per channel.
  - Watch for JavaScript differences: Math.round rounds halves up, so use (x + 0.5).rounded(.down). toFixed(1) rounds exact ties away from zero. Array sort is stable.
  - If anything does not match, fix the Swift. Never loosen a tolerance, skip a sprite or edit the fixture. If you cannot make it match, STOP and list the sprites.
3 - On the island (decisions 5, 7 to 13, 17, 18).
  - Test the start times and total length for Genesis 1, Joel 2 and Lamentations 3, a replaced piece, the combined beat and the starter tile.
4 - Speed, in the iPhone 17 Simulator with -uiTestStore -skipOnboarding -quiet -seedAll 1 -perfLog. Play Joel 2 (957 moving blocks, the busiest), Lamentations 3 (the longest) and Genesis 10.
  - For each: average and worst time to draw the growth layer, lowest one-second fps and worst frame.
  - If the average for Joel 2 is over 8 ms, find the cause first (L13). Allowed fixes: work out plans before the beat starts, draw an unbroken run of unmoving blocks as one stored picture, join neighbouring shapes that share a colour and are fully opaque. Never drop blocks, shorten moves or simplify motion.
  - If the Simulator tools fail, say so and leave the numbers empty. Never estimate.
5 - Look at it. Take screenshots about 0.5 s apart of Genesis 1, Joshua 5 to 6, Exodus 14, Jonah 2, Daniel 5 and Psalm 1 on the starter tile. Compare them with index.html where you can open it.

TESTS TO RUN: the new tests, RevealTests, GenesisSceneTests, SpriteArtTests, StarterTileTests, IslandGrowthTests, PlaceGrowthTests, ChapterFinishTests, PanGlitchTests and HitTestingTests, one suite at a time. Then the whole unit test target once. If one hangs for 3 minutes, stop it, name the last test that started, and carry on.
You may replace the revealKind checks in RevealTests and ChapterFinishTests if that function goes away. List them. Do not weaken any other test.

MUST STILL WORK: reading progress and saved placements, tapping a tile after it grows, panning and zooming right after a growth, the first-time journey's Psalm 1 moment, the Library growing.

HARD RULES:
- No change to saved data, scene JSON, sprite drawings, placement, zoom limits, figure caps, detail levels or the picture budget.
- Never write state every frame. The motion depends only on the time since the beat started.
- Keep no blocks or plans in memory once the growth moment has ended.
- Do not suppress warnings. Quote every compiler warning word for word, or write "no warnings".

OUT OF SCOPE: Library animations, villagers, player, Journey characters, looping or idle motion, sounds, the chapter finish screen, book page art, old book-tile code. List anything else you notice, one line each.

ACCEPTANCE (owner, Simulator for now. A real iPhone in a Release build is still needed before TestFlight):
1. Finish a chapter: the tile stays visible the whole time, and only the new or changed pieces move.
2. Play growth for Joshua 5 to 6, Exodus 14, Jonah 2 and Daniel 5: they match the mockup.
3. Nothing jumps in front of or behind its neighbours when the moment ends.
4. Finish a chapter, close the app right away and reopen it: the new piece is not visible through the clouds, then arrives once.
5. Tap during a growth: it ends cleanly. Start editing during one: no caption over the edit controls.
6. With Reduce Motion on, pieces only fade.

REPORT: save to Reports/stage-42-build-<YYYY-MM-DD-HHmm>.md, 300 words or fewer, not counting the speed table:
- For Rome and Tyler: two plain sentences
- STATUS: Complete, Partial or Stopped
- Fixture results: moves, frames, checks and t = 1, each as matched out of total
- Speed table
- Other tests: failures by name
- Files changed, warnings, anything different from this prompt, noticed but not fixed
Add a NOTES.md entry of 8 lines or fewer. In chat, give only the summary and the file name.
