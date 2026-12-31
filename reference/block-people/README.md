# Block people: approved by Tyler, 28 Dec 2026

The three pages are the authority for how people look. Copy the drawing code from them; do not redraw from a description.

- villagers.html: 12 villagers, donkey cart, fishing boat. Drawing code: rd, turn, fig, paint, carry, P, person, donkey, wheel, cart, boat, pic.
- player.html: the player and the character editor screen. Drawing code: OPT, START, hero, heroPic, mk, PRE, parts.
- journey-characters.html: all 13 Journey characters. Use its hero() for the characters only. The player always comes from player.html, which has the approved braid. Looks: CAST.

Facing d: 0 down-left, 1 down-right, 2 up-right, 3 up-left.
Size on the mockups' scale: player and Journey characters .74, villagers .60.
Everything above "skins" in each page is tile art that the app already has. It is only there to draw the Luke tile.

Exports from villagers.html, for tests and comparison:
- villager_boxes.json: every block in draw order for 408 figures. Key: name|pose|carry or empty|facing. Poses: stand, stepA (step 1), stepB (step -1), work. Each block is [u, v, z, a, b, h, palette index, pitch].
- villagers-sheet.png: one row per figure, all carrying. Columns: stand, stepA, stepB, work, each in facings 0 to 3. The last two rows are the cart and the boat (stand, stepA, stepB).

Exports for stage 45, made by running the two pages' own code:
- Promised Land/BlockPeople/block_people.txt: the drawing code the app runs. Never edit it by hand.
- app-characters.png: the 13 characters. Columns: facings 0 to 3, then two walking steps.
- app-player-options.png: every option, male rows first (skin, hair, beard, head, clothes, sash, cloak, item, sandals), then female (hair, head, clothes, sash, cloak, item). Options in the app's order.
- app-editor-preview.png: the editor's preview on its grass tile.
