# C019 — The lag in the game field (Linux build-x4 on the kit, the regression of 17.12)

Lane: work (code: `lolcore/`; branch `card/C019`)
Area: A/D (the field frame; performance)
Status: backlog (the operator's report of 17.12 — the regression)
Card date: 2026-12-17, base: main 7a11585

## The report

The operator (17.12.2026): "There is a regression — the game has become unrealistically slow,
very laggy in responding to controls and mouse clicks, it wasn't like that yesterday".
Asked where: **the Linux build on the kit (build-x4)**, and **only in the game**
(the field, the map, the inventory) — the intro, the prologue and the menu are
not laggy.

## The window of the regression (main, 16.12 evening .. 17.12)

The commits that touched the runtime of the Linux build since 16.12 20:00
(`git log -- lolcore/game host/linux lolcore/Makefile`):

- `ee5cca0` 16.12 19:35 W42.70 the text slots 192..195 kept out of the palette search of
  the frame and of the overlay (`Screen::updateFrameIndices()`, `screen.cpp` +18);
- `0a588cc` 16.12 20:15 W42.71 the unfolded panel of the backpack is below the scene;
- `ee9cea6` 16.12 21:38 W42.72 the pressed button, the grid, the nearest art of the maps
  (`screen.cpp` +61: `drawPackFigureGeometry` per-pixel overlay blend,
  `screen_lol.cpp` +20, `lol.cpp` +6);
- `1bc132e` 16.12 23:32 W42.74 the two pits, the backpack button leaves the panel;
- `1f3729d` 16.12 23:59 W42.75 the frame of the cinematic (`screen.cpp` +130,
  `lol.cpp` +25, `script_tim.cpp`, `host/linux/lol_x11_linux.cpp` +7);
- `955b19f` 17.12 09:34 W42.76/W42.77 the scroll, the portrait, the plot 48 of the
  teleporter, the ice blue of the freeze (`screen.cpp` +73: the plot 16/48 blend of the
  pack geometry, the freeze tint in `presentTrueColour()`; `wsamovie.cpp`, `lol.cpp`,
  `scene_lol.cpp`, `script_tim.cpp`, `gui_lol.cpp`);
- the pack (17.12 11:52..12:05): C006 the nearest x4 of AUTOBUT.SHP/GAMESHP.SHP (333
  pictures), C007 the 12 UI rects of PLAYFLD.CPS/PARCH.CPS.

"Yesterday" the operator played W42.70..72; today the build has W42.74..79.

## The leads (the per-frame work of the field frame)

The field frame differs from the cinematic frame (the operator says the
cinematic is fine): the frame of the field has the stone picture
(`composeFrame`, `FRAME.CPS`) and the panel of the atlas (the frame overlay)
— `LoLEngine::updatePanelOverlay()` (`lol.cpp:~5836..6315`: the hash of the
1024 blocks / the flags / the party / the inventory, the RGBA canvas of
`96 x 234 x scale^2`, the map picture `mapPic`, the legend entries, the
``_screen->setFrameOverlay(canvas.data(), cw, ch)``);
`Screen::setFrameOverlay`/`clearFrameOverlay` make the frame dirty
(`_frameDirty = true`, see the message of `ee5cca0`), and
`Screen::updateFrameIndices()` then does the palette nearest search over the
frame and the overlay (`kSpecialFirst = 192` skips the 4 slots only).
So if the overlay is rebuilt every frame (the hash differs / the overlay is
not ready) the frame indices are searched again every frame: check the counter
of the `updateFrameIndices()` / `updatePanelOverlay()` rebuilds per frame.
The other per-frame paths: `Screen::presentTrueColour()` /
`composeTrueColour()` / `composeOverlay()` / `blitFrameOverlayField()`
(`screen.cpp:~3048..3990`), `updateDirtyRects()`, `drawPackFrame()`;
`drawBlockEffects` — the plot 48/16 pack geometry blend of `955b19f`
(`drawPackFigureGeometry`: when `transparencyBlend` the x4 direct copy is
skipped and the pixels go the long way) and the freeze tint loop of
`presentTrueColour()` (only the level 11 with the flag 0x04);
the `drawPackFigureGeometry` overlay blend of `ee9cea6` (the
`_dsOverlayBlendT > 0` branch per pixel).

## What to do

1. Measure first (the kit hosts the model server of the workers: use the
   **CPU time** (user+sys), `/usr/bin/time -v`, not the wall time, and repeat
   each run 3 times): a fixed scripted run of the game in the field frame on
   the kit's data with the kit's x4 pack (the gates `level1-walk`,
   `item-pickup` and a field scenario of `10-KIT-RECIPES.md`, the virtual
   clock, the same iteration count), main vs the commit before `ee5cca0` /
   before `ee9cea6` / before `1f3729d` / before `955b19f` (build each in
   `/tmp/pl/C019/build-<sha>`, never touch the kit's `build-x4`, `lolcore`,
   `host/`). The lag must show as a factor of the CPU time and of the
   iterations per second; bisect to the commit.
2. On the offending commit find the per-frame cost: the counters of
   `updatePanelOverlay` (how many rebuilds per 100 frames; the hash stable?),
   `updateFrameIndices` (how many calls per frame), `composeOverlay`, the
   per-pixel branches; the census/time of each (the temporary prints in the
   kit copy only). Compare the factor 1 (`--content-scale=1` / `--no-wide`)
   and the factor 4: if only the factor 4 is slow, it is the x4 path.
3. Fix the cause (the minimal change in `lolcore/`); the frames must not
   move: the gate shas of `level1-walk` / `item-pickup` and the screenshots
   of the field/map/inventory equal to main before the fix (the pixel census).

## Acceptance (numbers)

- the measured CPU time / iterations per second: the offending commit vs
  main (the factor), the three runs each; after the fix main equals the
  baseline commit (the same number within a few percent);
- the cause named with the call site (file:line) and the per-frame cost
  explained; the frames unchanged (the gate shas, the screenshots);
- the report `docs/port/board/reports/C019-REPORT.md`: the cause, the
  numbers, the files changed.

## What not to touch

`docs/port/board/BOARD.md`; `host/`, `tools/`, `port/`; the game data;
the kit's `lolcore/`, `host/`, `build-x4/`, `port/src`; saves read-only; no
game images/screenshots in the repository (numbers only); never push main,
never merge.

## The operator's clarification (17.12, 18:19)

- the machine is free: Firefox works and typing in it is fine at the same
  moment, so it is NOT the load of the kit — it is the game's own response;
- the latency is 0.5–1 s per mouse click or key press; sometimes a control
  does not work at all (rare).

So the cost is paid per interaction in the game (not in the intro/menu),
not per frame alone: the work triggered by an input event in the field
frame. The measurement must therefore be taken around the input handling
of the engine and around the steps of the field frame that it triggers:
`LoLEngine::updatePanelOverlay()` (the rebuild of the canvas
`96 x 234 x scale^2` — 1664x936 = 1.56 M cells at scale 4 — and the copy to
`setFrameOverlay()`), `Screen::updateFrameIndices()` (the nearest search of
the palette over the frame and the overlay, 416x234 = 97 344 cells at the
factor 1, 254 entries), `Screen::setFrameOverlay()` (the copy of the RGBA
layer), `Screen::presentTrueColour()` / `composeOverlay()` (the loop over
1.56 M cells per frame), `blitFrameIndices()` / `blitFrameOverlayField()`
(the copies to the host), and the input path of the engine
(`checkInput`, the click handlers — `clickedScene`, `clickedSceneDropItem`,
`backpackClickSlot`, `updatePanelOverlay` callers). The temporary timing
prints in the kit copy only (`clock_gettime(CLOCK_MONOTONIC)`, the sum per
name over 100 frames and the max per call), then bisect what the marker
names.


## The operator's build on the kit (measured 17.12 15:20 UTC)

The kit's working tree `/home/vaskes/loltest/LOL` (the source of `build-x4/bin/lolcore`, built 14:10 UTC) holds
main's runtime plus two things: the plot-20 blend of `card/C005` (now merged into main, b19fbb6 — the operator's
run: the fireballs fly as they should) and the diagnostic trace stubs (`LOL_TRACE_*`/`LOL_FB_DIR`/`LOL_ANIM_DIR`
under `getenv`, inactive at the operator's run). All the other 187 files of `lolcore/` and `host/linux/` are
byte-identical to main. So the regression is in main's runtime; the plot-20 blend is not the cause.
