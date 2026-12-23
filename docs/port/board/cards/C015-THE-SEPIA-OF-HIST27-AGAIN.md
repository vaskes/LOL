# C015 — HIST27.CPS: the sepia is broken again

Lane: work (code: `tools/graphics/`, the x4 pipeline, the pack bake; branch `card/C015`)
Area: C data/pack / E
Status: backlog (the operator's report of 17.12)
Card date: 2026-12-17, base: main 7a11585

## The report

The operator (17.12.2026): "HIST27.CPS — the palette is broken again — your
fix was not saved". W42.66 (16.12) made the page the sepia of the
history (`docs/port/notes/W42.66-THE-SEPIA-OF-HIST27.md`); the page the
operator runs shows the broken palette again (the wrapped sepia / cyan
`(0,222,190)` of the W42.66 analysis, or another wrong palette — look at
the picture first and say which).

## The facts of W42.66

- `tools/graphics/build_pack_colours.py`: `palette_is_grey` (line 507),
  `sepia_palette` (line 526), the branch of the `HIST##.CPS` member
  (line ~1467..1475); the bake then changed 1 picture of 18198:
  `CPS/HIST27.CPS/frame_000.png` 320x128 18840 -> 19139 B, sha256
  `c0c6159d…` -> `c6c12220…`; the palette table
  `port/data/pack-palettes.json` c5d6c9fd -> 37ff1a60; 2 members of 979
  changed (HIST27.CPS and HIST27.CPS@ENG/HISTORY.PAK); the gates:
  `check_pack_manifest.py` 18198 pictures 0 changed, `check_pack_palettes.py`
  6350 pictures 0 problems.
- the runtime reads the palettes of the pack from
  `port/data/pack-palettes.json`; the x4 pack is `game/graphics/png_x4`
  (`AssetsImprovementPipelines/SeedVR2/x4_pipeline.py`, `upscale_gfx.py`,
  the manifest `manifest_x4.tsv`); the base pack is `game/graphics/png`
  (`build_pack.py`, `build_pack_indices.py`, `build_pack_colours.py`).

## What to do

1. On the kit look at the state of BOTH packs and the palette table:
   `game/graphics/png/CPS/HIST27.CPS/frame_000.png` (sha),
   `game/graphics/png_x4/CPS/HIST27.CPS/frame_000.png` (the x4 picture
   the game shows: 1280x512), and the HIST27 entry of
   `port/data/pack-palettes.json`. Which of them is old (the pre-W42.66
   `c0c6159d…` picture, the old palette)? The x4 CPS is the neural upscale
   of the base picture: if the base was re-baked by W42.66 but the x4 CPS
   was not remade (its state row stale "up to date"), the operator's x4
   pack still carries the old colours — check the x4 state rows and the
   dry run of `x4_pipeline.py --kind CPS`.
2. Find where the fix can be lost on a re-bake: the order of the tools in
   `docs/port/context/10-KIT-RECIPES.md`; a bake path that writes the pack
   or the palette table without `sepia_palette`; the x4 CPS row; any
   step that regenerates `port/data/pack-palettes.json`.
3. Fix the pipeline so that the documented bake keeps the sepia in both
   packs and in the palette table (a re-bake must be idempotent).
4. Re-bake on the kit what is stale (the 1 picture + the table) and run
   the gates.

## Acceptance (numbers)

- the kit: base `CPS/HIST27.CPS/frame_000.png` sha256 `c6c12220…` (19139 B)
  and the x4 picture of the page is the sepia too (no cyan `(0,222,190)`
  pixel; the palette entry 37ff1a60…); a second bake writes nothing;
- `check_pack_palettes.py`: 0 problems; `check_pack_manifest.py`: 0 changed
  (or the manifest rows updated for the members that really changed);
- a run of the history scene (the page 29 / HIST27) shows the sepia: the
  screenshot of the kit and the census of the palette of the screen;
- the cause is named (which tool/step/state row lost the rule) and fixed
  in the repository; the note updated with the numbers.

## What not to touch

`docs/port/board/BOARD.md`; `lolcore/`, `host/`; the game data's other
members; saves read-only; no game images/screenshots in the repository
(numbers only); never push main, never merge.
