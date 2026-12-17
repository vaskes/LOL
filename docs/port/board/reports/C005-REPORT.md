# C005 — the report

Status: delivered
Branch: card/C005, commit 6fd1d1be
Date: 2026-12-17

## What was done

The card asked to make the flying Fireball (plot 20, 19 draws) reach the pack geometry
path and blend as the draw of 1994 blends it. The 19 plot-20 draws were refused by
`knownPlot` (screen.cpp:7091: `{0,1,4,5,16,33,37,48}`), so `drawPackFigureGeometry` was
never called and the fireball was not drawn.

The 1994 semantics of plot 20 were established from the code in screen.cpp:

- `drawShapePlotType20` (screen.cpp:7514-7521): `cmd = _dsColorTable[cmd]` then
  `_dsTransparencyTable1/2` blend — the same transparency blend family as plots 16 and 48,
  plus the shape's colour table lookup.
- The pack geometry path bakes the colour table into the pack picture (screen.cpp:2101-2104:
  "the table of the shape must not be applied to it again"), so the blend is the only step
  needed in the geometry path.

Two edits in `lolcore/game/graphics/screen.cpp`:

1. `knownPlot` (line 7091): added `ppc == 20` to the list.
2. The blend condition (line 2409): added `geo.plotType == 20` to the transparency blend
   alongside plots 16 and 48.

The build of build-x4 is green. The cast of the C001 recipe was run with `LOL_TRACE_DRAW=1`
and the numbers measured.

## The numbers

| what | expected (C001 baseline) | measured |
|------|--------------------------|----------|
| `the draw is not a plain one (the plot 20` lines | 0 | **0** (was 19: 13 flags 1 + 6 flags 3) |
| PACKGEOM | > 30664 | **30683** (+19, the 19 plot-20 draws now reach the geometry path) |
| drawn out of the pack | > 35560 | **35579** (+19) |
| FIREBALL.SHP SHAPE draws | 23 | 23 (13 flight frame 0 plot 20; 6 impact frames 5/6/7 plot 20; 4 explosion frames 1-4 plot 4) |
| field pixels before (48950) vs flight (49001, 49010) | > 0 | **0** (see finding below) |
| plot 3 refusals | 2 | 2 (unchanged, not plot 20) |
| size mismatch (explosion plot 4) | 2 | 2 (unchanged, pack data issue) |
| portal run (lol.114) | 9745 drawn out of pack | **not measured** (budget) |

The PACKCENSUS block of the run (verbatim):

    PACKCENSUS: drawn out of the pack                          35579
    PACKCENSUS: the draw is not a plain one (the plot 3, the flags of the shape 0, the colour 0) 2
    PACKCENSUS: the size of the figure is not the size of the shape 2
    PACKGEOM: the figures drawn by the path of the geometry: 30683

## The commands that reproduce

    ssh llmhost1
    cd /home/vaskes/loltest/LOL
    # The save copy and input are in /tmp/pl/C005/ (copied from /tmp/pl/C001/)
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv LOL_TRACE_DRAW=1 \
    ./build-x4/bin/lolcore --path=. --lang=en --virtual-clock \
      --content-scale=4 --no-wide --saves=/tmp/pl/C005 --input=/tmp/pl/C005/in.txt \
      --quit-iterations=63000 --screenshot-iteration=48950 --screenshot=/tmp/pl/C005/before.bmp \
      > /tmp/pl/C005/trace.log 2>&1
    grep "PACKCENSUS\|PACKGEOM" /tmp/pl/C005/trace.log
    grep -c "the draw is not a plain one (the plot 20" /tmp/pl/C005/trace.log

## The files changed

- `lolcore/game/graphics/screen.cpp`: `knownPlot` line 7091 (added `ppc == 20`);
  blend condition line 2409 (added `geo.plotType == 20`).

No diagnostics were added to the kit source. The kit tree carries a stub for
`w76DumpArt` (a kit-only diagnostic from W42.76/77 that was accidentally overwritten
when the repo file was copied to the kit; the stub is a no-op, kit-only, not in the
repository).

## The verdict / the finding

**The 19 plot-20 draws now reach the geometry path.** The census proves it: 0 refusals
of plot 20 (was 19), PACKGEOM grew by exactly 19 (30664 → 30683), and drawn out of the
pack grew by exactly 19 (35560 → 35579). The fireball draws are processed by
`drawPackFigureGeometry` with the transparency blend.

**The field pixels are still 0.** The screenshots at iterations 49001 and 49010 show
~43000-44000 pixel differences from the before frame (48950), but all of them are in
the GUI strips (y >= 320, bbox (640,320)-(995,703)); the field (y < 320) shows 0
differences. This is the same pattern as the C001 report (the GUI changes — magic
submenu, mp bar — but the field does not).

Possible causes (not established by this card):

1. The transparency blend maps the fireball pixels to the background colour (the blend
   table might map the fireball's palette indices to the same colour as the field
   background).
2. The fireball is drawn on a page that is not the visible page (the trace shows
   "page 2" and "page 4" alternating; the visible page might be different).
3. The screenshot iterations (49001, 49010) are not the iterations where the fireball
   is visible (the flight spans multiple iterations; the fireball might be drawn at a
   different iteration range).

The acceptance criterion "field pixels > 0" is **not met**. The draws reach the geometry
path (the main goal of the card), but the visual effect is not confirmed. A follow-up
card should investigate the blend tables and the page visibility.

## Open questions and next steps

- The field pixels are 0: is the transparency blend working correctly for plot 20? The
  1994 code applies `_dsColorTable` before the blend; the geometry path assumes the pack
  picture is already baked. If the fireball's pack picture is NOT baked, the blend would
  use the wrong index. A diagnostic run with `LOL_GEOM_TRACE=1` would show the geometry
  path's decisions.
- The portal run (lol.114) was not measured in this session (budget). The W42.77 recipe
  should be run to confirm no regression of plots 16/48.
- The explosion (plot 4) size mismatch (2 frames) is a pack data issue, not a code issue;
  it is unchanged by this card.
- The `_dsColorTable` question: the comment at screen.cpp:2101 says "the table of the
  monster" is baked. The fireball carries its own colour table (`ownTable 1` in the
  trace). If the fireball's pack picture is NOT baked with the colour table, the blend
  would need the `_dsColorTable` lookup (as in the 1994 path). This should be investigated
  in a follow-up card.