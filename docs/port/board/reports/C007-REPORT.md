# C007 — the report

Status: delivered
Branch: card/C007, commits 45e4311f (the tool), be26029e (the hook and the README); the report commit follows
Date: 2026-12-17

## What was done

The operator's ruling of the 17th of December 2026: `PLAYFLD.CPS` and
`PARCH.CPS` carry the UI controls baked in the picture; at the factor 4 the
pictures keep the neural background of the model and ONLY the 12 rectangles
of the baked controls are redrawn by the nearest neighbour x4 of the factor 1
sprites of `GAMESHP.SHP` (the table of the card: 10 rects of PLAYFLD — the
frames 74..77 at 20x20 and 79..84 at 20x17, the frame 78 is NOT baked; the
2 arrow rects of PARCH — the frames 74 and 75 at 20x20).

- `tools/graphics/edit_ui_cps.py` (the new tool, stdlib + Pillow): the typed
  table `UI_RECTS` of the 12 rects (member, frame, x, y, w, h); the source of
  the sprites is the factor 1 (`game/graphics/png/SHP/GAMESHP.SHP`), the
  target is the factor 4 tree only (`game/graphics/png_x4/CPS/<member>/frame_000.png`);
  the rect of the factor 1 (x, y, w, h) becomes (4x, 4y, 4w, 4h) and is
  overwritten by `Image.NEAREST` x4 of the sprite; the write is atomic (the
  temporary file in the folder of the target and `os.replace`); the run is
  idempotent (a rect that already holds the edit is not written again: the
  second run writes 0 rects and leaves the files byte-identical); one log
  line per rect (member, frame, the rect of the factor 1 and of the factor 4,
  the pixels, the sha256 of the region before and after) and a summary per
  member and total; `edit_all(root, log)` is the entry of the hook.
- `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`: the hook
  `apply_ui_cps_edits(root, log)` after the CPS block of the run (never in
  the dry run) — it imports the tool from `<root>/tools/graphics/edit_ui_cps.py`
  and calls `edit_all`, so a re-bake of the two CPS by the model cannot undo
  the edit; a failure of the hook fails the run (rc=1).  The docstring of the
  CPS block names the post-edit.
- `AssetsImprovementPipelines/SeedVR2/README.md`: the paragraph of the rule in
  the section of the rules of the blocks (the two CPS are post-edited: the
  baked controls are redrawn from the nearest GAMESHP sprites; the argument of
  the operator of 17.12: the neural upscale blurs the buttons, the UI must be
  alike) and the note in the row of the CPS table.
- The run on the kit: the tool and the changed driver were copied into
  `/home/vaskes/loltest/LOL` (the backups in `/tmp/pl/C007/`: the old driver
  `x4_pipeline.py.bak`, the two pictures `PLAYFLD.before.png` /
  `PARCH.before.png`, the old manifest `manifest_x4.before.tsv`); the tool was
  run there twice, then the pipeline `--kind CPS` (the hook ran, 0 to the
  model), then the dry-run, then the game checks (the screenshots and the logs
  stay on the kit in `/tmp/pl/C007/`, numbers only in this report).

## The rect table (the 12 rects, the card C007)

| member | frame | x | y | w | h | the rect of the factor 4 |
|--------|-------|-----|-----|----|----|--------------------------|
| PLAYFLD.CPS | 74 | 86 | 180 | 20 | 20 | (344, 720) 80x80 |
| PLAYFLD.CPS | 75 | 296 | 180 | 20 | 20 | (1184, 720) 80x80 |
| PLAYFLD.CPS | 76 | 12 | 180 | 20 | 20 | (48, 720) 80x80 |
| PLAYFLD.CPS | 77 | 33 | 180 | 20 | 20 | (132, 720) 80x80 |
| PLAYFLD.CPS | 79 | 12 | 132 | 20 | 17 | (48, 528) 80x68 |
| PLAYFLD.CPS | 80 | 33 | 132 | 20 | 17 | (132, 528) 80x68 |
| PLAYFLD.CPS | 81 | 54 | 132 | 20 | 17 | (216, 528) 80x68 |
| PLAYFLD.CPS | 82 | 12 | 150 | 20 | 17 | (48, 600) 80x68 |
| PLAYFLD.CPS | 83 | 33 | 150 | 20 | 17 | (132, 600) 80x68 |
| PLAYFLD.CPS | 84 | 54 | 150 | 20 | 17 | (216, 600) 80x68 |
| PARCH.CPS | 74 | 231 | 176 | 20 | 20 | (924, 704) 80x80 |
| PARCH.CPS | 75 | 252 | 176 | 20 | 20 | (1008, 704) 80x80 |

The frame 78 (the book, 30x19 at (290, 32)) is NOT baked in PLAYFLD and was
left alone; the dark plate (276..313, 177..195) of PARCH was left alone; no
AUTOBUT.SHP frame is baked in either CPS.

## The numbers

| what | expected | measured |
|------|----------|----------|
| the rects of the factor 4 exact after the run | 12 of 12 (71040 px) | 12 of 12 (the tool: 71040 px written of the first run; the verify: 12 of 12) |
| PLAYFLD.CPS: the changed px against the before picture | > 0, inside the 10 rects | 58164 px, 0 outside the rects, bbox (48, 528, 1264, 800) |
| PARCH.CPS: the changed px against the before picture | > 0, inside the 2 rects | 12800 px, 0 outside the rects, bbox (924, 704, 1088, 784) |
| the changed px outside the 12 rects | 0 | 0 (both pictures) |
| the second run of the tool | the files byte-identical | 0 rects written, `sha256sum -c` OK of both files |
| the pipeline `--kind CPS` | 0 to the model, 136 up to date | 0 to the model, 136 up to date, adopted 0, stale 0, missing 0, tiny 0, failed 0; the hook: 0 rects written, 12 of 12 exact, both sha256 unchanged (`sha256sum -c` OK) |
| the dry-run after | 136 up to date, 0 / 0 | up to date 136, adopted 0, stale 0, missing 0, tiny 0; model 0, nearest 0 |
| manifest_x4.tsv | 23261 rows, 0 empty | 23261 rows, 0 without png_x4; the 4 rows of PLAYFLD/PARCH (GENERAL and ENG) unchanged in paths and sizes (1280x800) |
| the sha256 of PLAYFLD.CPS/frame_000.png | — | before `8cc9cfa3244e6639…0327013`, after `1d70a9c44cb93f98…f00b163c82c` |
| the sha256 of PARCH.CPS/frame_000.png | — | before `379822baf8bb7ae3…d54b6a672edda42ba87`, after `719445e3df1151fb…0da8cd12e72bf` |
| the game: the playfield at the iteration 48000, before/after | the frame differs only in the 10 button rects | 12778 px changed, 0 px outside the 10 rects, bbox (344, 720, 1264, 800) |
| the game: the automap (the input `key 77`, the MAP action) | a screenshot of the map page with the two arrows redrawn | the map page reached; the arrow 74 at (924, 704): 6400 of 6400 px equal the nearest x4 of GAMESHP 74 (RGB); the arrow 75 at (1008, 704): 6400 of 6400 px equal the nearest x4 of GAMESHP 75 (RGB) |
| the census of the runs before/after | the same | identical: PACKCENSUS drawn out of the pack 25596, PACKGEOM 22024, FONTCENSUS 3150 / 0, FDTCENSUS 1 / 0, TIMCENSUS 1 / 0 |

The playfield screen at the iteration 48000 (lol.101, the verified prefix of
the portal run): the changed pixels lie in the two right rects of the row of
the 20x20 buttons (the bbox (344, 720, 1264, 800) covers the rects 74 and 75,
12778 of 12800 px of the two rects differ); the interpretation: the engine
draws the controls of the playfield from the pack over the CPS at the scale of
4 (the fix of the W42.53, `gui_drawPlayField`), so the CPS art of the other
eight rects is not visible on this screen — the screen pixels of the rects
74..77 (left) and of the row 20x17 are the pack art in both runs.  The edit
of the picture itself is measured at the PNG level above (58164 px changed in
PLAYFLD, 0 outside the rects).

The census tail of the runs (numbers only, the log tails):

    PACKCENSUS: drawn out of the pack                          25596
    PACKCENSUS: the draw is not a plain one (the plot 3, the flags of the shape 0, the colour 0) 2
    PACKCENSUS: the size of the figure is not the size of the shape 2
    PACKGEOM: the figures drawn by the path of the geometry: 22024
    FONTCENSUS: the glyphs out of the atlas of the port: 3150, the glyphs out of the font of 1994: 0
    FDTCENSUS: the list of the files of the game out of the data of the port: 1, the list of the files of the game out of the file of 1994: 0
    TIMCENSUS: the cinematics out of the data of the port: 1, the cinematics out of the file of 1994: 0

The game runs: the exit codes were not captured (the runs were launched under
nohup); both logs end with the census tail and the screenshot of the iteration
48000 (3 072 054 B each, 1280x800 RGB).  The runs are the verified prefix of
`lol.101` copied into `/tmp/pl/C007/sv_before`, `sv_after_field`,
`sv_after_map` (the slot 0 of each); `saves/lol.100..119` were read only.

## The commands that reproduce

    ssh llmhost1
    mkdir -p /tmp/pl/C007
    cd /home/vaskes/loltest/LOL
    cp game/graphics/png_x4/CPS/PLAYFLD.CPS/frame_000.png /tmp/pl/C007/PLAYFLD.before.png
    cp game/graphics/png_x4/CPS/PARCH.CPS/frame_000.png /tmp/pl/C007/PARCH.before.png
    cp AssetsImprovementPipelines/SeedVR2/x4_pipeline.py /tmp/pl/C007/x4_pipeline.py.bak
    cp game/graphics/png/manifest_x4.tsv /tmp/pl/C007/manifest_x4.before.tsv
    # scp tools/graphics/edit_ui_cps.py and AssetsImprovementPipelines/SeedVR2/x4_pipeline.py
    # from the branch card/C007 into the kit
    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL   # the run 1
    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL   # the run 2, idempotent
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py --root /home/vaskes/loltest/LOL --kind CPS
    python3 AssetsImprovementPipelines/SeedVR2/x4_pipeline.py --root /home/vaskes/loltest/LOL --kind CPS --dry-run
    # the verification of the rects, of the diff and of the manifest:
    python3 /tmp/pl/C007/verify_c007.py
    # the game checks (the verified prefix of the portal run, lol.101 copied
    # into the save dirs of /tmp/pl/C007):
    D=/tmp/pl/C007
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=$D/sv_before --input=$D/in_field.txt \
      --quit-iterations=50000 --screenshot-iteration=48000 --screenshot=$D/shot_before.bmp \
      > $D/run_before.log 2>&1
    # the same with --saves=$D/sv_after_field --input=$D/in_field.txt --screenshot=$D/shot_after_field.bmp
    # and --saves=$D/sv_after_map --input=$D/in_map.txt --screenshot=$D/shot_after_map.bmp
    # (in_map.txt is in_field.txt with wait 28000 then key 77 then wait 2000)
    python3 /tmp/pl/C007/diff_shots.py   # the diff of the screenshots, numbers only

## The files changed

- `tools/graphics/edit_ui_cps.py` (the new tool)
- `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py` (the hook
  `apply_ui_cps_edits` after the CPS block, the docstring of the CPS block)
- `AssetsImprovementPipelines/SeedVR2/README.md` (the paragraph of the rule,
  the note in the row of the CPS table)
- `docs/port/board/reports/C007-REPORT.md` (this report)

Nothing else: `game/graphics/png` (the factor 1) was not written, the runtime
source was not touched, the other CPS, the WSA and the other members were not
touched (the pipeline CPS: 136 up to date, 0 written; the diff of the two CPS
pictures: 0 px outside the 12 rects), no `BOARD.md`, no game images, saves or
extracted files in the repository.

## The verdict / the finding

Delivered: the 12 rects of the baked controls of the two CPS hold the exact
nearest x4 of the GAMESHP sprites (12 of 12, 71040 px), the neural background
outside the rects is untouched (0 changed px outside), the tool is idempotent
(the second run writes nothing, the files byte-identical), the hook of the
driver re-applies the edit after the CPS block (the pipeline run: 0 to the
model, 136 up to date, the files stay edited), the manifest is consistent
(23261 rows, 0 empty, the 4 CPS rows unchanged), and the game shows the edit:
the playfield screen differs only inside the 10 button rects (12778 px, 0
outside) and the two arrows of the map page are the nearest x4 exactly
(6400 of 6400 px each).  No finding.

## The push

The GitHub push is refused in the sandbox (`could not read Username for
'https://github.com'`), so the branch `card/C007` is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` (the card names this way out);
the architect can fetch it from the gitea or re-push it to the GitHub from
the stand.

## Open questions and next steps

- The review of the branch is the card R007 (the other Qwen worker).
- The on-screen diff of the playfield covers the two right rects only (the
  engine draws the other controls from the pack over the CPS); if the
  operator wants the CPS art visible everywhere, the engine side is a
  separate question (the runtime source is out of the scope of this card).

## The correction of 17.12 — the PARCH buttons are AUTOBUT.SHP overlays

The operator's correction after the first delivery: the buttons in
PARCH.CPS are overlaid from AUTOBUT.SHP, while the first delivery pasted
the whole tiles of GAMESHP.SHP frames 74/75 (their own pink tile).  The
first delivery of PARCH was wrong: the factor 1 PARCH.CPS holds the same
arrow art as GAMESHP 74/75 but in the palette of PARCH (312/400 and
302/400 pixels differ), and the map page buttons are the AUTOBUT.SHP
frames 0 (the left arrow, 16x16) and 1 (the right arrow, 17x16) overlaid
on the parchment tile at (232, 177) and (254, 176) — the sprite mask
covers the baked arrow glyph of the tile exactly (0 glyph pixels
uncovered; the fit is (232, 177) for frame 0 and (254, 176) for frame 1).

The tool was corrected (the commit after the report): UI_RECTS now holds
only the 10 rects of PLAYFLD.CPS (GAMESHP.SHP frames, the factor 1
PLAYFLD.CPS holds them exactly, diff 0 px), and the new typed table
AUTOBUT_OVERLAYS holds the 2 overlays of PARCH.CPS: the nearest x4 of the
AUTOBUT frame is pasted with its transparency over the neural background
(the background of the rect stays neural; the tile under the sprite is the
neural upscale of PARCH.CPS).  The idempotence check of an overlay is the
opaque part of the sprite against the picture.

The numbers of the architect on the kit after the correction:
- PLAYFLD 10 of 10 rects exact (the picture unchanged, sha256 1d70a9c4...);
- PARCH 2 of 2 overlays exact; the changed pixels against the before
  picture: 5088 inside the overlay boxes, 0 outside; sha256 454d5fd3...;
- the second run of the tool: 0 px written, the files byte-identical;
- the map page of the game (the verified prefix of lol.101, the input
  in_map.txt, --content-scale=4, LOL_PACK_MANIFEST=manifest_x4.tsv): the
  arrow region (924, 704)-(1088, 784) equals the neural PARCH x4 with the
  two AUTOBUT x4 overlays, 13120 of 13120 px;
- the census of the run: PACKGEOM 18707, drawn out of the pack 22710, size
  mismatch 2 (the same as the first delivery).

The before image of the map screen is /tmp/pl/C007/shot_map_before_x4.bmp
(65,536 px of the arrow region equal the neural PARCH x4 picture — the
map page draws the x4 CPS art as it is; the engine does not overlay the
arrow sprites there, the x4 picture must hold them).
