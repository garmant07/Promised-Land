# Design export (for Claude, not the app)

Tools Claude uses to turn the design canvas into `Design/BibleReader/` pictures.
Not part of the app build. Don't edit or run them as part of a coding stage.

- `shoot.py <canvas source folder> <png output folder> [board files…]` renders each mockup in headless Chrome.
- `support.js` is a small stand-in for the canvas runtime (first state only). Set FONTS_DIR to a folder
  with Literata and Bricolage Grotesque woff2 files.
- `theme.py` makes the Clay and Night versions of a Cream board; `hl_boards.py` builds the verse menu
  and highlight picker boards.
