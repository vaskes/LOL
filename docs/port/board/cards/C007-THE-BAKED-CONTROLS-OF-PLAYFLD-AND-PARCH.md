# C007 — The UI integrity: the baked controls of PLAYFLD.CPS and PARCH.CPS redrawn from the nearest GAMESHP frames

Lane: work (code: a new tool `tools/graphics/edit_ui_cps.py` + the hook in `x4_pipeline.py` + the run on the kit)
Area: C the pack of the factor 4 / D the interface art
Status: backlog (depends on C006: the GAMESHP frames must be nearest first)
Card date: 2026-12-17, base commit: d7b46c71a37b9162e3172179755fe0d53693c2ec (the merge of card/C006)

## Goal

The operator's ruling of the 17th of December 2026: `PLAYFLD.CPS` and `PARCH.CPS`
carry the UI controls baked in the picture, and at the factor 4 those controls are the
upscale of the model (soft, a little different from the buttons drawn from the pack).
Take the factor 4 pictures of the two CPS and draw INTO them the controls from the
nearest x4 sprites of `GAMESHP.SHP` (frames 74..77, 79..84 in PLAYFLD; 74 and 75 in
PARCH): **the background of the pictures stays the neural upscale** (the operator's
clarification of 17.12) — only the rectangles of the controls are replaced, so the GUI
controls come to one standard of the upscale. No `AUTOBUT.SHP` frame is baked in either
CPS (the map marks are drawn by the engine from the pack; the exact search found none).

## Read first (only this)

- docs/port/board/README.md
- docs/port/context/10-KIT-RECIPES.md
- docs/port/board/reports/C006-REPORT.md (the nearest x4 of GAMESHP.SHP; the states)
- docs/port/notes/W42.53-THE-TILES-THE-BUTTONS-AND-THE-DIALOGUE.md (the baked buttons of PLAYFLD.CPS, the button table)

## Facts (measured by the architect on the kit, 2026-12-17)

- `PLAYFLD.CPS` (320x200) holds **exact copies** (byte-identical over the opaque
  pixels; every one of these frames is fully opaque, alpha 255 in all its pixels) of
  **10 frames of `GAMESHP.SHP`**: the rect `(frame, x, y, w, h)`:
  `(74, 86, 180, 20, 20)`, `(75, 296, 180, 20, 20)`, `(76, 12, 180, 20, 20)`,
  `(77, 33, 180, 20, 20)`, `(79, 12, 132, 20, 17)`, `(80, 33, 132, 20, 17)`,
  `(81, 54, 132, 20, 17)`, `(82, 12, 150, 20, 17)`, `(83, 33, 150, 20, 17)`,
  `(84, 54, 150, 20, 17)`. These are the 10 entries `idx = frame - 74` of the table
  `buttonX`/`buttonY` (`gui_lol.cpp:702-703`), the 11th entry `(290, 32)` is the frame
  **78** (30x19) which is **NOT** baked: the engine draws it over the stone (leave it).
- `PARCH.CPS` (320x200) holds **two baked arrow buttons**, 20x20 each at
  `(231, 176)` and `(252, 176)` (the dark plate rectangles measured at x 231..250 and
  252..271, y 176..195). Their art is the same shape as `GAMESHP.SHP` frame **74** (left
  arrow) and **75** (right arrow), but NOT the same pixels (312 / 302 of 400 pixels
  differ by more than 10; the plate of PARCH is lighter/yellower — a palette variant).
  Redraw both rects with the nearest x4 of GAMESHP 74 and 75 so the arrows of the map
  page match the buttons of the playfield.
  The dark plate `(276..313, 177..195)` of PARCH is not a button — leave it.
- No `AUTOBUT.SHP` frame is baked in either CPS (the exact search found none; AUTOBUT
  is drawn on the map page dynamically as `_automapShapes`, `lol.cpp:5099`); no other
  `GAMESHP.SHP` frame is baked.
- The factor 4 pictures: `game/graphics/png_x4/CPS/PLAYFLD.CPS/frame_000.png` and
  `game/graphics/png_x4/CPS/PARCH.CPS/frame_000.png` (1280x800, method seedvr2). A
  rect `(x, y, w, h)` of the factor 1 is the rect `(4x, 4y, 4w, 4h)` of the factor 4.
- The factor 1 sprites: `game/graphics/png/SHP/GAMESHP.SHP/frame_074.png` ..
  `frame_084.png`; the frames 74..77, 79..84 are 20x20 / 20x17, fully opaque.
- The x4 pictures are served via `game/graphics/png/manifest_x4.tsv` (rows
  `GENERAL.PAK PLAYFLD.CPS 0 ... ../png_x4/CPS/PLAYFLD.CPS/frame_000.png 1280 800` and
  the ENG row; the PARCH rows likewise; the edit does not change the paths or the
  sizes).
- The runtime: `loadBitmap("PLAYFLD.CPS"/"playfld.cps")` and
  `loadBitmap("parch.cps", 2, 2, ...)` (`lol.cpp:1436, 4174, 5094, 5278`) go through
  the pack of the factor 4 (`screen.cpp:8824` marks both as the art of the interface).
- Pixels of the edit: PLAYFLD 4x(80x80) + 6x(80x68) = 58240 px; PARCH 2x(80x80) =
  12800 px; total **71040 px** of the factor 4.

## What to do

- A new tool `tools/graphics/edit_ui_cps.py` (the repo, stdlib + Pillow):
  * `--root` (default `/home/vaskes/loltest/LOL`), a typed table of the 12 rects
    above (member, frame, x, y, w, h), the nearest x4 of the factor 1 sprite
    (`Image.NEAREST`), the overwrite of the rect in the x4 CPS;
  * atomic write (tmp + rename), one line per rect (member, frame, x, y, pixels,
    sha256 of the x4 before and after), a summary; idempotent: the second run leaves
    the files byte-identical;
  * the source of the sprites is the factor 1 (`game/graphics/png/SHP/GAMESHP.SHP`),
    the target is the factor 4 tree only.
- The hook in `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`: after the CPS block
  of the run (not in the dry run) the edits are applied (the function of the tool is
  imported or the tool is called as a subprocess with `--root`); so a re-bake of
  PLAYFLD/PARCH by the model cannot undo the edit. The README of SeedVR2: one
  paragraph of the rule (the two CPS are post-edited: the baked controls are redrawn
  from the nearest GAMESHP sprites; the argument of the operator of 17.12: the neural
  upscale blurs the buttons, the UI must be alike).
- Copy `tools/graphics/edit_ui_cps.py` and the changed `x4_pipeline.py` to the kit
  (keep backups in `/tmp/pl/C007`) and run the tool there; then the verification.

## Recipe (checked by the architect for the facts)

    ssh llmhost1
    mkdir -p /tmp/pl/C007
    cd /home/vaskes/loltest/LOL
    cp game/graphics/png_x4/CPS/PLAYFLD.CPS/frame_000.png /tmp/pl/C007/PLAYFLD.before.png
    cp game/graphics/png_x4/CPS/PARCH.CPS/frame_000.png /tmp/pl/C007/PARCH.before.png
    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL
    # the hook: run the pipeline for the CPS block (up to date, nothing to the model)
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py --root /home/vaskes/loltest/LOL --kind CPS

## Acceptance (numbers)

- after the run: for each of the 12 rects the x4 rect equals the nearest x4 of the
  factor 1 sprite exactly (12 of 12, 0 bad; 71040 px);
- the diff against the before pictures: PLAYFLD and PARCH differ ONLY inside the 12
  rects (0 changed pixels outside); the changed pixels inside: give the count for each
  CPS (it must be > 0: the model art there is not the nearest blocks);
- the second run of the tool and the pipeline run for `--kind CPS`: the files are
  byte-identical before/after (sha256 unchanged: the edit is idempotent and the
  pipeline does not un-edit; report 0 to the model, 136 up to date);
- `manifest_x4.tsv` after: 23261 rows, 0 empty `png_x4`; the rows of PLAYFLD/PARCH
  (4 rows: GENERAL and ENG) unchanged in paths/sizes (1280x800);
- the game: the verified prefix of `lol.101` (`10-KIT-RECIPES` 3-4), screenshot at the
  iteration 48000 (the playfield) before and after the edit: the frame differs only in
  the 10 button rects (the screen pixels at x4: give the changed count and the bbox);
  the automap screen (the MAP action, `lol.cpp:1035`, the default key `kKeyM = 77`,
  `lol_host.h:99`, the input line `key 77`; or the book button 78 at (290, 32)): a
  screenshot of the map page with the two arrows redrawn; if the map page cannot be
  reached in the budget, say what was tried; the numbers of the runs and the census
  tail into the report (images stay on the kit);
- the report: the diff of the tool and the hook, the rect table, the numbers above.

## Do not touch

- `game/graphics/png` (the factor 1) and the factor 1 CPS: the edit is of the factor 4
  tree only; the 8-bit path and the runtime source are not touched;
- the background of the two CPS outside the 12 rects (the neural upscale of the model):
  it stays as it is — only the 12 rects change;
- the other members of the pack, the other CPS, the WSA;
- the plate `(276..313, 177..195)` of PARCH; the frame 78 of GAMESHP is not baked in
  PLAYFLD (nothing to draw there);
- `saves/lol.100..119` — read only, copies to `/tmp/pl/C007`;
- the board (`BOARD.md` is the architect's); no game images, saves or extracted files
  in the repository (numbers only);
- the branch is reviewed by the other Qwen worker in card R007 (the other host).

## Deliverable

- branch `card/C007` pushed to origin (if the GitHub push is blocked in the sandbox,
  push to the gitea `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the
  report);
- `docs/port/board/reports/C007-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
