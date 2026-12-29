# Sprite entrance animations

The approved mockup, as published ("Animated tile builder", 28 Dec 2026).

- engine.js: the timing and motion. Copy its numbers exactly.
- moves.js: which move each sprite gets, and how long each move takes.
- index.html: how the pieces of one chapter follow each other (functions `go`, `changes` and `draw`).
- art.js, scenes.json: the mockup's own copy of the art. Do not use them in the app.
- sprite_animations.json: the answer sheet, made by running engine.js.
- fix.js, load.js: made the answer sheet. `node fix.js .` writes out/sprite_animations.json. If app_blocks.json is in this folder, it uses the app's own blocks. The mockup's copy of the art has a few rounded sizes, such as the bush and the pebbles.
- app_blocks.json (made by the app): {"code_name": [[u, v, z, a, b, h, ["#RRGGBB", "#RRGGBB", "#RRGGBB"], pitch], ...]}, with capital letters in the colours.

## sprite_animations.json
- `moves`: the move for each app sprite name. `ms`: milliseconds for each move.
- Every position is in sprite canvas pixels. The ground point is 0,0 and y points down.
- `frames`: 39 examples at t = 0.1, 0.3, 0.5, 0.7 and 0.9. Each shape, in paint order, is [colour, opacity, x1, y1, x2, y2, ...]. A shape with colour "glow" is the radial light: [glow, opacity, centre x, centre y, edge x, edge y].
- `checks`: all 951 sprite and previous-sprite pairs, as [sprite, previous or null, A, B, C] at t = 0.15, 0.5 and 0.85. For n shapes, each of A, B and C is:
  1. n
  2. sum of every point's x
  3. sum of every point's y
  4. sum of the opacities
  5. sum over shapes of (i+1)/n * opacity * (sum of its points' x + y), with i counted from 0 in paint order
  6. sum over shapes of (i+1)/n * (red + green + blue) / 3, with colours from 0 to 1. A glow counts as 0.
  A glow has two points: its centre and its right-hand edge.
