# C005 — The flying Fireball: the plot 20 in knownPlot and the blend

Lane: work (code: `lolcore/game/graphics/screen.cpp`; the branch carries the fix commits)
Area: C true-colour renderer / A engine (spells)
Status: backlog
Card date: 2026-12-17, base commit: the head of W42.78 (the merge of card/C001 and card/C002; origin/main of 2026-12-17 after the push)

## Goal

The cast of the Fireball (spell id **3**) draws 23 shapes of `FIREBALL.SHP` at the
iteration 49000: 19 with the **plot 20** (13 with the flags of the shape 1, 6 with the
flags of the shape 3 — the flight and the impact) and 4 with the plot 4 (the
explosion). The 19 plot-20 draws are refused by `knownPlot` (`screen.cpp:7091`:
`{0,1,4,5,16,33,37,48}`), so `drawPackFigureGeometry` is never called and the flying
fireball is not drawn. Make the flight/impact of the fireball (plot 20) drawn out of
the RGBA pack and blended as the draw of 1994 blends it; check the explosion (plot 4,
the size mismatch) as well.

## Read first (only this)

- docs/port/board/README.md
- docs/port/board/reports/C001-REPORT.md (the measurement: the numbers and the code points)
- docs/port/context/10-KIT-RECIPES.md
- docs/port/context/20-PITFALLS.md (the semantics of the plots and the spell ids)
- docs/port/notes/W42.77-THE-RGBA-OF-THE-PACK-THE-PLOT-48-AND-THE-ICE-BLUE.md (the plot 48 fix — the same file and the same function)

## Facts (measured on 2026-12-17, card C001)

- The save copy: `/tmp/pl/C001/lol.000` = a copy of `saves/lol.101` with
  `characters[0].mp = 60`, `state.spells_available = [0,1,2,6,3,-1,-1]`,
  `state.selected_spell = 4` (the cast uses `_availableSpells[4]` = 3 = castFireball).
- The input: `/tmp/pl/C001/in.txt`; the magic button at the iteration 47000, the cast
  at **49000** (measured with `--trace-input`).
- `FIREBALL.SHP`: 23 SHAPE draws — 13 flight frame 0 plot 20 x=0→172; 6 impact
  frames 5/6/7 plot 20 at 152,13; 4 explosion frames 1-4 plot 4 at 177,37.
- The census of the run: `the draw is not a plain one (the plot 20, the flags of the
  shape 1, the colour 0) 13`; `(the plot 20, the flags of the shape 3, the colour 0) 6`;
  `(the plot 3, ..., the colour 0) 2`; `the size of the figure is not the size of the
  shape 2`; `drawn out of the pack 35560`; `PACKGEOM 30664`.
- The field pixels before vs during the flight: **0**; 16 `LOL_FB_DIR` frames
  byte-identical (the diagnostic in `processMagicFireball`, `lol.cpp:3670`, does not
  capture the flight).
- Code points (repo main): `knownPlot` `screen.cpp:7091`; `drawPackFigureGeometry`
  `screen.cpp:1989`; the blend of the plots 16/48 in `drawPackFigureGeometry`
  `screen.cpp:2402` (`_dsTransparencyTable1/2`). The kit tree is the working copy and
  its line numbers may differ (the C001 report cites `screen.cpp:7237` on the kit).
- The pack holds `FIREBALL.SHP` frames 0-7 (`manifest_x4.tsv`, 16 entries).

## What to establish before editing

- The 1994 semantics of the **plot 20**: read the index draw path of `screen.cpp`
  (`drawShape` and the plot cases; the 1994 code is ported in the same file) and the
  notes. What does the plot 20 do? (The plots 16 and 48 are the transparency blend
  through `_dsTransparencyTable1/2`; the plot 20 may be the same family or another —
  give the evidence, file:line.) Also the meaning of the shape flags 1 and 3 on the
  fireball draws, and that the geometry path gets them (`PackGeometry` build).
- If the evidence says the transparency blend: add `ppc == 20` to `knownPlot`
  (`screen.cpp:7091`) and to the blend condition (`screen.cpp:2402`). If the evidence
  says another rule: implement that rule; do not guess — put the evidence in the report.
- The 2 lines `the size of the figure is not the size of the shape` (the explosion
  plot 4 frames): say which frames they are and why; fix only if the reason is in the
  pack path and the fix is small; otherwise record it as a finding.

## Recipe (checked by the architect on 2026-12-17 via the C001 report)

The save copy and the input on the kit: `/tmp/pl/C001/lol.000` and `/tmp/pl/C001/in.txt`
(if gone, recreate: `cp saves/lol.101 /tmp/pl/C005/lol.000`; in the JSON set
`characters[0].mp = 60`, `spells_available[4] = 3`, `selected_spell = 4`, keep the
rest byte-identical, check that it parses; `in.txt`: `key 46; mouse move 170 31 / down
/ up; wait 12000; mouse move 150 175 / down / up; wait 5000; mouse move 160 75 / down /
up; wait 30000; mouse move 172 168 / down / up; wait 2000; mouse move 172 147 / down /
up; wait 13000`).

The trace run (the numbers of C001 came from this form):

    cd /home/vaskes/loltest/LOL
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv LOL_TRACE_DRAW=1 ./build-x4/bin/lolcore \
      --path=. --lang=en --virtual-clock --content-scale=4 --no-wide \
      --saves=/tmp/pl/C005 --input=/tmp/pl/C005/in.txt \
      --quit-iterations=63000 --screenshot-iteration=48950 --screenshot=/tmp/pl/C005/before.bmp \
      > /tmp/pl/C005/trace.log 2>&1

Screenshots during the flight and at the explosion: separate deterministic runs with
`--screenshot-iteration` around 49000+ (find the iterations of the frames in the
trace). The build: `make -f lolcore/Makefile BUILD=build-x4 -j16` (rebuild after the
edit). Your scratch is `/tmp/pl/C005`.

## Acceptance (numbers)

- the build of build-x4 is green;
- the run: **0** lines `the draw is not a plain one (the plot 20`; the 19 plot-20
  draws reach the geometry path — `PACKGEOM` grows above 30664 (give the number);
  `drawn out of the pack` grows above 35560 (give the number);
- the field pixels of the before frame (48950) vs the flight frame: > 0, the band
  around the fireball — give the number and the bbox; the same for the explosion frame;
- no regression of the other plots: the portal run of `saves/lol.114` (the verified
  recipe of W42.77) gives the same `drawn out of the pack 9745` and the same PACKGEOM
  (or the exact new numbers);
- the report: the evidence for the rule of the plot 20 (file:line of the 1994 path),
  the diff of the change, the census block of the run, the numbers above;
- the report is reviewed by the other Qwen worker in card R005 (the other host): the
  branch is pushed so the reviewer can read the diff.

## Do not touch

- `saves/lol.100..119` — read only; copies under `/tmp/pl/C005`;
- the 8-bit path (`--no-pack`), the pack data, the scripts, `tools/`;
- the plot 16/48 blend — unless the plot 20 rule requires a shared change; then the
  portal run must be re-measured and reported;
- the board (`BOARD.md` is the architect's);
- no game images, saves or extracted files in the repository (numbers only);
- no diagnostics committed: remove them from the kit source before the end and say so
  in the report.

## Deliverable

- branch `card/C005` pushed to origin (if the GitHub push is blocked in the sandbox,
  push the branch to the gitea `http://192.168.10.6:3000/vaskes/LOL.git` and say so in
  the report);
- `docs/port/board/reports/C005-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
