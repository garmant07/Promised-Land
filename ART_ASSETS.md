# Art assets

Everything on the island is drawn in code, in the "warm earthy, soft isometric" style from the
Promised Land art direction (the *Promised Land Art Styles* canvas). Any piece can be replaced
with hand-made art: add a PNG to `Assets.xcassets` with the right name and the app draws it
instead. No code changes are needed, and if an image is missing the code-drawn art is used.

## Names

| What | Name | Levels |
|---|---|---|
| A book's Place piece (island) | `place_<bookID>_<piece>_<level>` | `1`–`5` richness. `piece` is a `PieceKind` raw value from `PlaceData.swift` (e.g. `place_ruth_barn_1`, `place_genesis_garden_3`). Growable pieces (fields, gardens, villages) are drawn whole at their current size, so code drawing suits them best |
| A finished Place catalogue picture | `place_finished_<slug>` | One image per book; `slug` is the English book name lowercased with letters and digits only, e.g. `place_finished_1samuel`, `place_finished_songofsongs`, `place_finished_3john` |
| The Library (island) | `bld_library_<stage>` | `0` reading hut (3×3) · `1` reading room (4×4) · `2` wings (5×5) · `3` second floor (6×6) · `4` reading tower (7×7) · `5` grand central library (8×8). Anchor bottom-centre on the middle of its footprint; small touches (benches, lamps, notes) are drawn in code only when there's no image |
| A book's building (quiz and memorise screens) | `bld_<bookID>_<level>` | `0` foundations (book opened, not finished) · `1` built · `2`–`4` built plus 1–3 extra floors from full rereads |
| An avatar layer | `av_<layer>_<option>` | one image per option; layers: `shadow`, `hairBack`, `cloakBack`, `body`, `robe`, `sash`, `cloakFront`, `head`, `beard`, `hairFront`, `covering`, `item` (options are the raw values in `AvatarParts.swift`, e.g. `av_hairFront_shortCurly`, `av_item_staff`) |
| A building's inside page | `int_<bookID>` | one image (the header illustration inside the building) |
| A book illustration | `book_<bookID>` | one 3× JPEG per book (1170 × 900 pixels, 390 × 300 points); the book page and Library Continue card crop it to fit and draw their ground-coloured hill over it. A missing picture shows the ground colour. |
| A Bible character | `char_<id>` | one image (ids in `CharacterUnlocks.swift`: `moses`, `jonah`, `ruth`, `david`, `daniel`, `paul`, `disciples`, `jesus`) |

- `bookID` is the id in `BibleCatalog.swift`, e.g. `genesis`, `1samuel`, `songofsongs`.
- `kind` is an `ArtifactKind` raw value from `BuildingData.swift`: `olive`, `palm`, `cypress`,
  `bush`, `flowers`, `sheep`, `tent`, `well`, `scroll`, `jar`, `stele`, `altar`, `boat`,
  `fishBasket`, `wheat`, `vine`, `oilLamp`, `harp`, `domedHouse`.
- Examples: `bld_ruth_0`, `bld_ruth_1`, `bld_ruth_2`, `art_olive_3`, `char_moses`.

The Psalm 1 Place's first piece is `place_psalms_streamtree_1`, a tree beside a small stream.
It currently uses the code-drawn fallback in `PlaceArt` when the asset is not present.

## Object sprites (`obj_`)

`obj_house` and `obj_tree` are transparent PNG sprites on a **128 × 192 pt canvas**.
They are supplied **2x-only** at **256 × 384 px**. Their shared ground anchor is **(64, 150) pt**
from the canvas's top-left corner (**(128, 300) px** at 2x); the anchor is mapped to the object's
bottom-centre ground point when drawn. The full canvas is scaled using the same scale as the
code-drawn width (`tileWidth / 64`), so the sprite follows the code art's world scale rather than
its device pixel dimensions, then the per-sprite multiplier in `ArtAssets.spriteMultipliers` is
applied. The current multipliers are `obj_house = 0.5` and `obj_tree = 0.5`; the anchor remains
on the same ground point. The code-drawn fallback remains active when either asset is absent.

### Rotations

Once the island can turn (Phase 3), each name can also come in four views: append `_r0`,
`_r1`, `_r2` or `_r3` (0°, 90°, 180°, 270°), e.g. `bld_ruth_1_r1`. The plain name is used for
any rotation that has no image of its own.

## Avatar layers

The avatar is drawn in layers on a shared **100 × 160 pt canvas**, back to front: shadow,
back hair, cloak (back), body (neck, legs, sandals), robe (with sleeves and hands), sash,
cloak (front), head (face, eyes, cheeks), beard, front hair, head covering, held item. The
feet stand at **(50, 152)** on every layer, so layers always line up. Supply each layer image
at the full canvas size (@2x = 200 × 320 px, @3x = 300 × 480 px) with transparent space
around it. Colourable layers should be **greyscale**: the app tints them with the chosen
colour (skin, hair, robe, cloak, cloth). The drawing is front-facing; the same image is
used for all four island rotations.

## Format

- **Projection:** isometric 2:1, so a tile's diamond is twice as wide as it is tall, viewed
  from the front-left corner (the island's left faces are lit, right faces in shade).
- **File:** transparent PNG, sRGB.
- **Scale:** one island tile is **64 pt** wide. Supply @2x (128 px a tile) and @3x (192 px a
  tile). A building stands on one tile; it can be taller and a little wider than its tile.
- **Anchor:** bottom-centre. The middle of the image's bottom edge is placed on the centre of
  the object's ground tile, so leave no empty space under the object's base.
- **Style:** match the art direction: soft shapes with no outlines; sandstone walls
  (`#F4D6AA` left, `#E8C192` right, `#F9E4C0` tops); dark arched windows (`#9C6E4E`);
  terracotta roofs (`#E39A7E` / `#C97A60`); lavender domes (`#BFA9DA`) or golden domes
  (`#F0C88C`) with gold finials (`#E1B067`); olive trees (`#A9B47C`, trunks `#8E6A4C`); soft
  shadows (`#DCC193`) rather than hard ones.

## Included art

The app icon source is `Art/AppIcon-1024.png`. The `AppIcon` asset catalogue icon set uses
this 1024 × 1024 RGB PNG unmodified for its Any appearance image; Dark and Tinted are empty.

The characters drawn for the art direction (the *Character style* board) are in the asset
catalogue as `char_moses`, `char_ruth`, `char_david`, `char_daniel`, `char_paul`,
`char_jesus` and `char_disciples` (John's picture). Their cream backgrounds were cut out
and the stray pebbles removed. `char_jonah` was drawn afterwards in the same style (curly
hair and short beard, a sea-blue mantle, a traveller's satchel, and seaweed about his head
from Jonah 2:5); its editable source is `Art/char_jonah.svg`. Characters are drawn bottom-centre at their feet and scaled to the character's
height, so any size works; keep the figure standing on the bottom edge.

## What's drawn in code today

- **Places** (the island since the growing-Places round): `PlaceArt` in `PlaceArt.swift`, one
  drawing per `PieceKind`; growable kinds draw one small element per step of growth.

- **Buildings:** 66 specs in `BuildingData.swift`, one per book, each with a unique silhouette
  (family × roof × crest × width × storeys × wings), drawn by `BuildingArt` in `IslandArt.swift`.
- **Artifacts:** `ArtifactArt` in `IslandArt.swift`.
- **Rewards:** quiz banners, lanterns and fruit trees: `RewardArt` in `IslandArt.swift`
  (rules in `RewardData.swift`).

## Island villagers and travellers

The 28 approved PNG sheets in `Promised Land/VillagerSheets/` cover 12 people, a
donkey cart and a boat. `villager_sheets.json` gives each frame's pixel crop and
its position relative to the figure's ground point. The app reads these as bundled
files.

### Block people

Player and Journey figures now come from `Promised Land/BlockPeople/block_people.txt`, the approved reference drawing code. The app paints its polygons through `BlockPeople.swift`. The old avatar layers and `char_*` images are retained for part 2 cleanup.
