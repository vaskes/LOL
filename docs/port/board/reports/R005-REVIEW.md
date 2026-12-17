# R005 — the review of C005: the flying Fireball (plot 20)

Reviewer: the worker of the port, fresh session (Hermes profile lands-of-lore-port).
Date: 2026-12-17. Lane: read (review only — no edits of the reviewed branch).

Branch reviewed: `card/C005` (origin, GitHub). Merge-base with origin/main:
**3a2d2c8d** — `docs(changelog): rebuild for W42.78 (Mavis, 2026-12-17)`, the head of
W42.78 that the card names as its base. Commits on the branch: `6fd1d1be` (the fix,
`lolcore/game/graphics/screen.cpp`) and `89b11e56` (the report). The diff touches two
files: `screen.cpp` (the `knownPlot` line, the blend condition, the comment rewrite)
and `docs/port/board/reports/C005-REPORT.md` (+118). No data/scripts, no BOARD.md, no
engine changes beyond the two lines and the comment. TEMPLATE-REVIEW.md does not
exist, so this report uses the fallback shape of the card.

## Verdict

**passed false** — the acceptance of the card is not met: the field pixels of the
flight frame and of the explosion frame are **0** (the acceptance requires > 0). The
fix changes **only the census** (PACKGEOM +19, drawn out of the pack +19, the 19
plot-20 refusals gone) and does **not** change the drawn field picture at any
iteration measured (49001, 49010, 49020 — the explosion window included, which the
author did not capture). The author disclosed this in the C005 report; this review
reproduced it independently on a controlled deterministic baseline and extended it to
the explosion frame. What is verified: the 1994 rule of the plot 20 is real, the code
change is faithful to it, the 19 draws reach the geometry path, plots 16/48 are not
regressed (the portal run: 9745, unchanged). The delivery is honest; the visual goal
needs a follow-up (the architect decides: a fix in the same branch or a new card).

## Findings (evidence; line numbers of origin/card/C005)

### F1 — the 1994 rule of the plot 20 is real (checked by reading)

- The plot table: `screen.cpp:6755` — `&Screen::drawShapePlotType20, // used by LoL
  (heal spell effect)`.
- `screen.cpp:7517-7525` `drawShapePlotType20`: `cmd = _dsColorTable[cmd];` then the
  blend `_dsTransparencyTable1[cmd]` / `_dsTransparencyTable2[(tOffs << 8) | *dst]` —
  the same transparency-blend family as plot 16 (`screen.cpp:7510-7515`, identical
  except for the `_dsColorTable` step).
- The change does what the rule says in two steps: (1) the **blend step** — added to
  the geometry path (`screen.cpp:2409`, plot 20 alongside 16 and 48); (2) the
  **`_dsColorTable` step** — delegated to the pack bake (`screen.cpp:2101-2104`: "the
  picture of the pack is baked with the table of the colours of the shape … must not be
  applied to it again"; the claim at `screen.cpp:6960-6967`: "the pack holds the shape
  under the table of colours of the shape itself"). The author did **not** verify that
  the FIREBALL.SHP pack pictures are actually baked with the shape's own colour table
  (the SHAPE trace shows `ownTable 1` for all 23 draws) — this is the open question of
  the C005 report, and it is consistent with the field-0 result (F4).

### F2 — the census numbers reproduce (checked by running, my fresh runs)

Kit `/home/vaskes/loltest/LOL`, my dirs `/tmp/pl/R005/cast` (save copy of
`/tmp/pl/C005/lol.000`, md5 88d278fc…, verified: mp 60, spells_available
[0,1,2,6,3,-1,-1], selected_spell 4) and `/tmp/pl/R005/portal` (copy of
`saves/lol.114`, md5 60a521bb… — the original not touched).

| what | baseline (C001/W42.78) | measured (R005) |
|------|------------------------|-----------------|
| `the draw is not a plain one (the plot 20` lines | 19 (13 flags 1 + 6 flags 3) | **0** |
| PACKGEOM | 30664 | **30683** (+19) |
| drawn out of the pack | 35560 | **35579** (+19) |
| plot-3 refusals / size mismatch | 2 / 2 | **2 / 2** (unchanged) |
| FIREBALL.SHP SHAPE draws | 23 | **23** (13 flight frame 0 plot 20 x 0→172; 6 impact frames 5/6/7 plot 20 at 152,13; 4 explosion frames 1-4 plot 4 at 177,37) |

Equal to C005-REPORT.md in every field. The build is green: `make -f lolcore/Makefile
BUILD=build-x4 -j16` rc=0, the independence gate 213 files / 0 violations, the binary
up to date with the source.

### F3 — plots 16 and 48 still accepted; the portal run has no regression (reading + running)

- `knownPlot` (`screen.cpp:7094`): {0,1,4,5,16,**20**,33,37,48} — 16 and 48 remain;
  the blend condition (`screen.cpp:2409`): `16 || 20 || 48` — unchanged for 16/48.
- The portal run of `saves/lol.114` (the W42.77 recipe, my copy): **drawn out of the
  pack 9745** — equal to the W42.77 baseline; **0** plot-20 lines; PACKGEOM **5825**
  (a new number — W42.77 did not record PACKGEOM for the portal run; since the run
  carries no plot-20 draw and the C005 change touches only the plot-20 paths, the
  fix cannot change it). No regression of plots 16/48. The portal run is the
  measurement the author left open ("not measured (budget)").

### F4 — the material finding: the fix changes only the census, not the drawn picture (checked by running)

My baseline: `before.bmp` at iteration 48950; a same-config rerun is pixel-identical
(diff 0 — the kit determinism holds inside a session). Field = y < 320 (the GUI
strips are y ≥ 320), PIL on the kit, the screenshots stay in /tmp/pl/R005.

| pair | total diff | field (y<320) | bbox of all diff |
|------|-----------|---------------|------------------|
| before (48950) vs fb_49001 (flight) | 43746 | **0** | (640,320)-(995,703) — GUI |
| before (48950) vs fb_49010 (flight) | 44370 | **0** | (600,320)-(995,703) — GUI |
| before (48950) vs fb_49020 (explosion window) | 51650 | **0** | (600,320)-(995,703) — GUI |

So the acceptance "the field pixels … > 0, the band around the fireball" is **not
met**: the 19 draws reach `drawPackFigureGeometry` with the blend (the census proves
the path is taken), yet no field pixel changes at the flight, the impact or the
explosion iterations measured. The visual effect of the fireball is not confirmed —
the author's conclusion, reproduced independently and extended to the explosion frame
(49020), which the author did not capture.

### F5 — the author's measurements reproduce internally; a cross-session offset is noted (running)

- The author's before vs the author's fb_49001: 43746 / field 0 / bbox
  (640,320)-(995,703) — the same statistics as my pair: their measurement is
  internally consistent and matches mine on the flight delta.
- Noted, not diagnosed: every frame of the author's session (before 14:00, fb_*
  14:03-14:13) differs from my fresh frames by a static ~152403 px (field component
  27192 at (1160,12)-(1279,319) + GUI ~125211), while the before→flight delta is
  identical across sessions (43746, same bbox). The cause was not established in this
  review: binary mtime (14:10:41), the save (md5 equal) and the input are the same,
  and the runs are deterministic inside a session; candidates are the kit source state
  at the author's 13:5x-14:09 builds (the author discloses a 14:10 screen.cpp edit and
  the w76DumpArt stub incident) or the `--saves` dir. The verdict does not depend on
  it: F4 uses one controlled session (baseline + rerun-identical).

### F6 — the shape flags 1 and 3 (checked by reading)

- The census prints the raw `shapeFlags` word (`screen.cpp:6810`, printed at
  `screen.cpp:7096`): flight = 1, impact = 3. Bit 0 = the shape's own colour table
  (`screen.cpp:6843`, `6968`; `ownTable 1` in the SHAPE trace).
- `knownPlot` requires only `!(flags & kDRAWSHP_COLOR)` (the fireball draws carry
  colour 0), so the 19 draws pass with flags 1 and 3 — they reach the geometry path.
- The 1994 plot function takes only `(dst, cmd)`: the shape flags do not enter the
  plot-20 plot step of 1994. The DrawShapeFlags of the draws: 5124 flight/impact
  (TRANSPARENT|COMPACT|SCALE), 1028 explosion (COMPACT|SCALE) — the SCALE flag is why
  these draws are not "plain", and why the explosion hits the size mismatch (dest
  45x46 vs src 78x79, 2 of 4 frames; unchanged by this card, a pack-data matter).

### F7 — minor: the report's line citations are off by 3 in two places

The C005 report cites `knownPlot` at 7091 (branch: 7094), `drawShapePlotType20` at
7514-7521 (branch: 7517-7525) and the in-code comment cites screen.cpp:7515 for the
`_dsColorTable` mapping (branch: 7518); the blend citation 2409 is correct. Almost
certainly cited against the pre-comment-rewrite file or the kit tree (the card warns
the kit line numbers differ). The code content is as described — not a blocker.

### F8 — the kit state (running)

The kit `screen.cpp` equals the branch semantics: the only diffs are the indentation
of the blend block (2410-2415) and the kit-only no-op `w76DumpArt` stub at EOF (both
disclosed by the author). The branch carries no diagnostics.

## What was checked by reading vs by running

- **By reading**: the whole branch diff (merge-base 3a2d2c8d, every changed line);
  the 1994 plot-20 path and the plot table; the geometry-path bake comments; the flag
  definitions (`screen.h:522-535`); `knownPlot` and the blend condition; the C005 and
  C001 reports, the C005 and R005 cards, the board README (review policy),
  10-KIT-RECIPES.md, the W42.77/W42.78 notes.
- **By running**: the kit rebuild (make, green); the cast trace run (census 0 / 30683
  / 35579 / 2 / 2, 23 SHAPE draws); the determinism rerun (diff 0); the screenshot
  runs at 49001/49010/49020 and the PIL field diffs; the portal run of lol.114 (9745,
  PACKGEOM 5825, 0 plot-20 lines); the kit source vs branch diff; the cross-session
  frame diffs (F5).

## The commands that reproduce

    ssh llmhost1
    cd /home/vaskes/loltest/LOL
    make -f lolcore/Makefile BUILD=build-x4 -j16          # green, rc=0
    export LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    # the cast (numbers of F2; before.bmp at 48950):
    LOL_TRACE_DRAW=1 ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=/tmp/pl/R005/cast --input=/tmp/pl/R005/cast/in.txt \
      --quit-iterations=63000 --screenshot-iteration=48950 --screenshot=/tmp/pl/R005/cast/before.bmp \
      > /tmp/pl/R005/cast/trace.log 2>&1
    grep "PACKCENSUS\|PACKGEOM" /tmp/pl/R005/cast/trace.log
    grep -c "the draw is not a plain one (the plot 20" /tmp/pl/R005/cast/trace.log
    # the flight/explosion frames (F4; one run per screenshot iteration):
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock --content-scale=4 --no-wide \
      --saves=/tmp/pl/R005/cast --input=/tmp/pl/R005/cast/in.txt \
      --quit-iterations=63000 --screenshot-iteration=49001 --screenshot=/tmp/pl/R005/cast/fb_49001.bmp > /dev/null 2>&1
    # (the same for 49010 and 49020; the field diff with PIL: y < 320)
    # the portal (F3):
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock --content-scale=4 --no-wide \
      --saves=/tmp/pl/R005/portal --input=/tmp/pl/R005/portal/in.txt \
      --quit-iterations=54000 --screenshot-iteration=53000 --screenshot=/tmp/pl/R005/portal/shot.bmp \
      > /tmp/pl/R005/portal/run.log 2>&1
    grep "PACKCENSUS\|PACKGEOM" /tmp/pl/R005/portal/run.log

The save/input setup of /tmp/pl/R005: the cast save and in.txt copied from
/tmp/pl/C005 (the architect-checked recipe); the portal save = a copy of
`saves/lol.114` (read-only original), the portal input = the W42.77 load-menu script
(10-KIT-RECIPES.md §3).

## The files changed by this review

`docs/port/board/reports/R005-REVIEW.md` (this report) only. No edits to the reviewed
branch, no BOARD.md, no engine or docs changes; `saves/lol.100..119` read-only (copies
in /tmp/pl/R005); no game images, saves or extracted files in the repository (the
screenshots stay in /tmp/pl/R005 on the kit, numbers only here).

## Delivery

The GitHub push of `card/R005` is blocked from the worker sandbox (no github.com
credential — the same as C001 reported), so the branch was pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` (new branch `card/R005`, read back with
`git ls-remote`). To land it on GitHub, push from the stand or mirror the gitea
branch — a logistics step, not part of the review.

## Recommendation

**passed false.** The census part of the delivery is verified and honest (F1-F3, F6);
the visual acceptance is not met (F4: field 0 at the flight and at the explosion —
the fix changes only the census). The follow-up should chase the author's own open
question: whether the FIREBALL.SHP pack pictures are baked with the shape's own colour
table (`ownTable 1`) — if they are not, the blend reads the wrong index and the draw
vanishes into the background; second, the page 2/4 alternation of the flight draws
versus the visible page. The architect decides: a fix in card/C005 or a new card.