# C024 — The money box shows a piece of the inventory: the red stone of INVENT in the box of the credits

Lane: work (the architect's fix, merged directly into main)
Area: D/C (host/GUI of the engine, the true colour layer of the factor 4)
Status: shipped — the architect's fix (2026-12-17)
Card date: 2026-12-17, base: main 55bd71f

## The report

The operator (17.12.2026, ~16:30 UTC / 19:30 MSK): «When updating the money sum
a crooked UI piece popped out88 after loading the game it disappeared.» The screenshot (630x523,
a crop of the wide field): in the place of the money box is a red stone inside a
black plate with the white digits «5192» — a piece of the character inventory.

## The cause (main 55bd71f)

1. `LoLEngine::gui_displayCharInventory` (`lolcore/game/gui/gui_lol.cpp:194-215`)
   does `loadBitmap("inventN.cps", 3, 3, 0)` and
   `copyRegion(0, 0, 112, 0, 208, 120, 2, 6)`: the art of the inventory
   (INVENT*.CPS, the label 2 of the interface art) is stored on the scratch
   page 6 at x 112..319, y 0..119 — and that rectangle contains the money box
   (292..316 x 97..118).
2. `LoLEngine::giveCredits` / `takeCredits` (`lolcore/game/engine/items_lol.cpp:145`,
   `:190`) call `gui_drawMoneyBox(6)`. `gui_drawMoneyBox`
   (`lolcore/game/gui/gui_lol.cpp:570-620`) fills the box on page 6
   (`fillRect(292, 97, 316, 118, 252, pageNum)`) — at the factor of 4
   `fillRect` passes `keepsGuiArt()` (`screen.cpp:5996`), so the art label 2
   of the scratch page is kept; the coin columns (`drawClippedLine`,
   `screen.cpp:6118`, the same `keepsGuiArt()`) keep it too; only the digits
   (`fprintString`, `screen.cpp:6487`, `keepArt = false`) clear the art of
   their cells — that is why the digits were readable over the stone.
3. The last lines of `gui_drawMoneyBox`: `copyRegion(292, 97, 292, 97, 25, 22,
   6, 0)`. `copyTrueColour` (`screen.cpp:2946-3046`) copies the art label
   and its pixels from the buffer of page 6 to the buffer of page 0; the
   inventory art of the character lands over the panel art of the playfield,
   and `composeTrueColour` (mask 0, art 2, `screen.cpp:3569`) draws it: the
   red stone in the money box.
4. Loading the game redraws the playfield (page 2 copied to page 0) and the
   artifact disappears — exactly as the operator says.

## Reproduction (kit, 19:52 and 19:57 UTC)

A scratch build of the C023 sources with the test hooks in `LoLEngine::update`
(`lolcore/game/engine/lol.cpp`): `LOL_TEST_MONEY=<n>` calls
`giveCredits(25, 1)` on the n-th update, `LOL_TEST_INV=1` opens the character
inventory (`gui_displayCharInventory(0)`) and redraws the playfield
(`gui_drawPlayField()`) right after. The hooks are scratch only, not in the
repository.

Run: `saves/lol.124` copied to `lol.000`, `--content-scale=4 --no-wide`,
the load input `/tmp/pl/C023/hot/in.txt`, screenshot 21200, quit 23000,
`LOL_TEST_MONEY=1000 LOL_TEST_INV=1` on `/tmp/pl/money/build/bin/lolcore`.

- before the fix: the money box holds the red stone and «5192» exactly as the
  operator's picture; the difference from the normal frame is bounded by the
  box itself: (1168, 388)-(1268, 476) at 1280x800 = 292..316 x 97..118 at the
  scale of 4 (25x22 cells);
- without the inventory hook (only `LOL_TEST_MONEY=1000`) the box shows the
  white coin columns and loses the panel art (the scratch page had no art and
  the copy cleared the art of page 0).

## The fix (merged on main)

`lolcore/game/gui/gui_lol.cpp`, `LoLEngine::gui_drawMoneyBox`: at the factor
of 4 the box of the scratch page 6 is drawn on page 0 of the screen itself:

    if (pageNum == 6 && _screen->contentScale() > 1)
        pageNum = 0;

The fill, the columns and the digits go to page 0: the fill keeps the panel
art of the playfield, the digits clear the art of the glyph cells and are
read, the scratch page 6 (the inventory of the character) is not touched and
its art is not copied. At the scale of 1 the scratch page and its copy stay as
they were (byte for byte).

## Acceptance (numbers, kit, 19:57 UTC)

- `LOL_TEST_MONEY=1000 LOL_TEST_INV=1` on the patched build, credits 5167 ->
  5192: the box is the clean panel art with «5192», no stone, no coin columns;
  the difference from the normal load of `saves/lol.130` (the same 5192) in
  the box rectangle is 25 px in a 4x21 strip (bbox (12,4)-(16,25) of the
  100x88 px rectangle) — the frame of the box is the same;
- the gates of 3000 frames: scale 1 md5 `ffc1cfd8c20c5fec824c791052b10793` and
  scale 4 md5 `89aa3d426e201f8a29f529f149022761` — identical to the base build
  C023 (before the fix) byte for byte;
- the kit tree and `build-x4` are untouched (the patched scratch build is
  `/tmp/pl/money/build/bin/lolcore`); the hang watcher keeps running.
