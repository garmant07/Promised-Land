# Walking spaces

Where villagers walk on finished tiles. Approved by Tyler on the "Finished island" page.

- walk.json: the approved maps. 25 by 25 small squares for each book, row by row. 0 is closed. A letter is open, and says how high the ground is (a is flat, b is 1 block up, and so on). A capital means a person there is in plain view. psalm1 is 15 by 15 and library is 40 by 40.
- loops.py: turns the maps into Promised Land/TileWalks/tile_walks.json. `python3 loops.py`
- checks.py: makes the test answers, Promised Land Tests/Fixtures/tile_walks_checks.json. `python3 checks.py`
- loops.png: eight tiles from above. Green is open, dots are stops, each colour is one villager.

If a book's finished tile changes, its map is out of date. Ask the architect for a new one. Never edit these files by hand.

## tile_walks.json
- book > loops: four closed loops, one for each villager, in the order they move in.
- book > shore: only for the 20 books with a fisherman. Four walks, for the number of quarter turns the sea has made (0 to 3), from the water's edge, round the tile, and back to the water's edge.
- Each point is [x, y, height, pause]. x and y are parts of the tile, 0 to 1, and can go a little past the edge. height is in art blocks. pause is in seconds, and 0 means walk straight on.

## tile_walks_checks.json
- For each loop: its period, and five checks of [time, x, y, height, 1 if walking], at phase 0, 0.36 cells a second, on a 5 by 5 tile. At time 0 the person leaves the first point.
