# C017 — the report

Status: delivered
Branch: card/C017, commit ded292c8 (the tool and the note); the report commit follows
Date: 2026-12-17

## What was done

The operator's report of 17.12: the buttons of PARCH.CPS are the right ones
now, but they sit a couple of pixels too high ("кривенько наложились").
The two AUTOBUT.SHP overlays of the map page (the card C007, the correction
of 17.12) were measured on the factor 1 art and lowered by the measured
delta.

- The measurement on the factor 1 art
  (`game/graphics/png/CPS/PARCH.CPS/frame_000.png`, 320x200): the baked
  arrow glyph of each tile is the dark core (lum <= 52) of the arrow art —
  78 px per arrow, the rows 180..190, the centroid at the row 185.00 of
  both arrows (the left glyph x 235..246, the right one x 256..267).  The
  overlay sprite masks (the AUTOBUT frames 0, 1 at the C007 positions
  (232, 177) and (254, 176)) have their centroids at the rows 184.95 and
  183.95: the left overlay sat 1 row and the right one 2 rows above the
  baked glyph — and above the centre (the row 185.5) of the 20x20 tiles of
  the map page (the rows 176..195).  The measured delta: the left arrow
  +1 row, the right arrow +2 rows.
- `tools/graphics/edit_ui_cps.py`: `AUTOBUT_OVERLAYS` moved by the measured
  delta — (232, 177) -> (232, 178) for the left arrow (the frame 0) and
  (254, 176) -> (254, 178) for the right one (the frame 1); the x stays;
  the docstring and the comment of the table name the C017 correction with
  the old positions.  The cause of the misalignment was the position
  table itself (`AUTOBUT_OVERLAYS`, `tools/graphics/edit_ui_cps.py:85..88`
  before the edit); the call site of the table is `edit_all()` of the same
  file and the hook `apply_ui_cps_edits(root, log)` of
  `AssetsImprovementPipelines/SeedVR2/x4_pipeline.py:560`, which re-applies
  the edit after the CPS block of a re-bake — the hook needed no change, it
  reads the moved table.
- The x4 PARCH.CPS was rebuilt in `/tmp/pl/C017` (the kit packs were not
  edited in place: the tool ran on a copy of the root tree,
  `/tmp/pl/C017/root`, with the neural before picture
  `/tmp/pl/C007/PARCH.before.png`, sha256 379822ba..., as the target of the
  edit): re-running the tool on the EDITED picture would have left the old
  overlay rows above the new boxes as ghosts (the tool pastes with
  transparency and does not restore the region of a previous position), so
  the rebuild starts from the neural before picture — the same picture the
  C007 correction started from (verified: the C007 state differs from the
  neural before by exactly the 5088 px of the two old overlay boxes, 0 px
  outside).  The kit tree got the result (the backup of the C007 state in
  `/tmp/pl/C017/PARCH.x4.c007state.png`).
- The note: `docs/port/notes/W42.79-THE-NEURAL-BACKGROUND-AND-THE-NEAREST-
  CONTROLS.md` — the paragraph of the correction of 17.12 with the new
  coordinates and the measurement.

## The numbers

| what | expected | measured |
|------|----------|----------|
| the measured delta, the left arrow | a couple of rows | +1 row (the glyph centroid row 185.00, the overlay centroid row 184.95, the tile centre 185.5) |
| the measured delta, the right arrow | a couple of rows | +2 rows (the glyph centroid row 185.00, the overlay centroid row 183.95) |
| the new overlay coordinates | — | (232, 178) the frame 0, (254, 178) the frame 1 (the factor 1; the factor 4 boxes (928, 712) 64x64 and (1016, 712) 68x64) |
| the x4 PARCH.CPS/frame_000.png sha256 | — | before (the C007 state) `454d5fd3a693a999fcde30eef608c00f28f7330608297ea6cbe061f176dac426`, after `100fdb53b9c7a7fde412ca530ffd4d959ddb743ff9ff8b0fd08a151839bce535` |
| the run 1 on the copy | the 2 overlays written at the new boxes | 5088 px written (2544 + 2544), the 10 rects of PLAYFLD already the nearest x4 (0 written, sha256 `1d70a9c4...` unchanged), rc=0 |
| the changed px against the neural before | inside the 2 new boxes | 5088 px, 0 outside (bbox x 928..1079, y 712..775); the rest of PARCH identical |
| the changed px against the C007 state | inside the union of the old and the new boxes | 3600 px, 0 outside the union (the old overlay rows restored to the neural, the new rows written) |
| the second run of the tool | 0 rects, byte-identical | 0 px written, `cmp` BYTE-IDENTICAL (sha256 `100fdb53...` -> `100fdb53...`) |
| check_pack_manifest.py (the factor 1 pack) | 0 changed | the reference 18197 pictures, the pack 18197: 0 missing, 0 extra, 0 changed (the factor 1 pack and the manifest rows untouched: the manifest_x4.tsv rows carry no x4 sha) |
| the game, the map page (Xvfb :78, the verified prefix of lol.101, `--content-scale=4`, `LOL_PACK_MANIFEST=manifest_x4.tsv`) | the arrows sit in the tiles | the screenshot `/tmp/pl/C017/shot_map_c017.bmp` (3 072 054 B, 1280x800): the arrow region (924, 704)-(1088, 784) equals the NEW x4 PARCH picture 13120 of 13120 px (the left union box 4352 of 4352, the right 4896 of 4896); against the OLD C007-state picture only 9520 of 13120 — the shot holds the moved arrows |
| the census of the run | the same as the C007 runs | PACKGEOM 18707, drawn out of the pack 22710, TIMCENSUS 1 / 0 |

The measurement of the glyph (the kit, `/tmp/pl/C017/probe5_c017.py`):
the dark core lum <= 52 of the two tiles, the windows x 233..250 and
x 255..274, the rows 176..194 (the borders x 231, x 252/253, y 195 and
the dark plate x >= 276 excluded); the glyph of each arrow: 78 px, the bbox
x 235..246 / x 256..267, the rows 180..190, the centroid (241.18, 185.00)
/ (260.82, 185.00).  The sprite masks at the C007 positions: the centroids
(240.59, 184.95) / (260.41, 183.95), the rows 177..192 / 176..191.

## The commands that reproduce

    ssh llmhost1
    # the kit tree already holds the result (the sha256 100fdb53...);
    # the working copies are in /tmp/pl/C017 (PARCH.x4.before.png = the
    # C007 state, PARCH.x4.c007state.png = the backup of the kit file,
    # PARCH.x4.c017.png = the result, root/ = the tree the tool ran on)
    cd /tmp/pl/C017
    python3 probe5_c017.py            # the measurement of the glyph and of the masks
    python3 check_before.py           # the C007 state = the neural before + 5088 px
    python3 gates_c017.py             # the 0 px outside the boxes of the result
    python3 edit_ui_cps.C017.py --root /tmp/pl/C017/root   # the run 1, then the run 2
    python3 cmp_shot_c017.py          # the screenshot vs the new and the old picture
    # the game run (the screenshot above):
    cd /home/vaskes/loltest/LOL
    nohup env DISPLAY=:78 LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=/tmp/pl/C017/sv_map \
      --input=/tmp/pl/C017/in_map.txt --quit-iterations=50000 \
      --screenshot-iteration=48000 --screenshot=/tmp/pl/C017/shot_map_c017.bmp \
      > /tmp/pl/C017/run_map_c017.log 2>&1 &
    # the manifest gate:
    python3 tools/graphics/check_pack_manifest.py \
      --manifest docs/port/acceptance/pack/manifest.tsv --pack game/graphics/png

## The files changed

- `tools/graphics/edit_ui_cps.py` (the table `AUTOBUT_OVERLAYS`: (232, 178)
  and (254, 178); the docstring and the comment of the table)
- `docs/port/notes/W42.79-THE-NEURAL-BACKGROUND-AND-THE-NEAREST-CONTROLS.md`
  (the paragraph of the C017 correction with the new coordinates)
- `docs/port/board/reports/C017-REPORT.md` (this report)

Nothing else: no BOARD.md, no game data, no `docs/port/scripts/`, no
`port/data/`, the kit tree's `lolcore/`, `host/`, `build-x4/`, `port/`,
`src/` untouched (the tool ran on the copy in `/tmp/pl/C017/root`), the
saves read only (the copy of the verified prefix in
`/tmp/pl/C017/sv_map`), no game images, screenshots or saves in the
repository (the numbers only; the screenshot stays on the kit in
`/tmp/pl/C017/`).

## The verdict / the finding

Delivered: the two overlays of the map page lowered by the measured delta
(the left +1 row, the right +2 rows; the new coordinates (232, 178) and
(254, 178)), the x4 PARCH.CPS rebuilt from the neural before picture with
the tool at the new positions (5088 px inside the new boxes, 0 outside;
the second run 0 px, byte-identical), the map page of the game equals the
new composite 13120 of 13120 px, the manifest gate 0 changed.  The finding:
re-running the tool on the already edited picture would have left the old
overlay rows above the new boxes as ghosts (the tool does not restore the
region of a previous position); the rebuild from the neural before picture
(the C007 backup, verified to differ from the C007 state by exactly the
5088 px of the old boxes) avoids it.  If a future card moves an overlay
again, the same rebuild path is the safe one.

## The push

The GitHub push is refused in the sandbox (`could not read Username for
'https://github.com'`), so the branch `card/C017` is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` (the card names this way out);
the remote holds the branch head (ls-remote verified after the push).

## Open questions and next steps

- The review of the branch: the card R017 (the other Qwen worker).
- The x stays as in C007 (the card names the rows only): the left overlay
  diamond sits 1 px left of the centre of its tile (the centroid x 239.5
  against the tile centre 240.5); if the operator reports a horizontal
  offset too, it is a separate card.