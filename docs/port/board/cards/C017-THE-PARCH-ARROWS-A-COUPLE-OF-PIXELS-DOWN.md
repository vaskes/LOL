# C017 — PARCH.CPS: the arrows are a couple of pixels too high

Lane: work (code: `tools/graphics/edit_ui_cps.py`, the x4 pack; branch `card/C017`)
Area: C (the UI of the map page)
Status: backlog (the operator's report of 17.12)
Card date: 2026-12-17, base: main 7a11585

## The report

The operator (17.12.2026): "in PARCH.CPS the buttons are now correct, but they need
lowering by a couple of pixels, they overlapped crookedly" + the screenshot of the
two arrows on the parchment tiles (the pages of the map). C007
(`docs/port/notes/W42.79-THE-NEURAL-BACKGROUND-AND-THE-NEAREST-CONTROLS.md`)
overlaid the two AUTOBUT.SHP frames over the PARCH.CPS picture:
`AUTOBUT_OVERLAYS = (("PARCH.CPS", 0, 232, 177), ("PARCH.CPS", 1, 254, 176))`
(`tools/graphics/edit_ui_cps.py:76..79`; frame 0 = the left arrow 16x16,
frame 1 = the right arrow 17x16; the factor 4 rect is `(4x, 4y, 4w, 4h)`).

## What to do

1. Measure the right offset on the factor-1 art: the baked arrow art of
   `game/graphics/png/CPS/PARCH.CPS/frame_000.png` (the sprite mask of
   AUTOBUT 0/1) against the AUTOBUT frames — how many rows the baked glyph
   sits below the overlay (the operator says a couple of pixels: measure
   the delta of the two arrows separately; the two may differ).
2. Move the overlay of both arrows by the measured delta in
   `AUTOBUT_OVERLAYS`, re-run `edit_ui_cps.py` on the x4 PARCH.CPS (the
   factor 4 rects), keep the boxes and the transparency rule, the second
   run must write 0 rects (idempotent); the hook `apply_ui_cps_edits` of
   `x4_pipeline.py` keeps the edit on a re-bake.
3. Verify in the game on the kit: the map page (the test of C007, the
   atlas page screenshot) — the arrows sit in the tiles, the box outside
   the overlay unchanged (0 px outside), the rest of PARCH identical.

## Acceptance (numbers)

- the measured delta (rows) of the left and the right arrow, the new
  overlay coordinates; the x4 `PARCH.CPS/frame_000.png` sha256 before/after;
  the pixels changed inside the boxes and 0 outside; the tool second run
  0 rects written, the file byte-identical;
- the screenshot of the map page on the kit: the arrows are aligned with
  the tiles; the `check_pack_manifest.py` 0 changed (or the row updated);
- the note/doc line of the overlays updated with the new coordinates.

## What not to touch

`docs/port/board/BOARD.md`; `lolcore/`, `host/`; the other members of the
pack; saves read-only; no game images/screenshots in the repository
(numbers only); never push main, never merge.
