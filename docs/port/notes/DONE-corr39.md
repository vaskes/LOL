# DONE corr39 — the frames of the pack are re-baked under the palette of the scene

The task of the executor is closed with the numbers that were measured.

* the task: corr39 (the wave W9, the pack of the PNGs is re-baked under the
  palette of the scene), the executor
* the commit of the work: `a88e1478486c091bb9aaa9c01fdca59238afe7cc`
  («tools(graphics): the frames of the pack are re-baked under the palette of
  the scene»), it is in `gitea/main`
* the report: `docs/port/notes/W9-PACK-REBAKE.md` (in the same commit)
* the artifacts: `docs/port/rebake/` (the PNG of the color type 6 of every
  frame that was re-baked, the manifest of the run), the manifest:
  `docs/port/rebake/manifest.tsv`
* the tools: `tools/graphics/locate_on_shot.py` (the members of the pack that
  are visible on a screen), `tools/graphics/compare_rebaked_with_port.py`
  (the re-bake and the comparison with the screen of the old port),
  `tools/graphics/analyze_palette_timeline.py` (the timeline of the palette
  and the base palettes of the game)

## The numbers

```
the publications of the palette of the run                237
the distinct palettes                                      231
the base palettes (the ends of the fade-ins)                 6
  pub 0, 23, 65, 149, 218, 236
the local maxima of the brightness              23, 65, 149, 218

the screens that were measured                                 4
  the title screen   116 distinct colours, covered by pub 65 only
  the chargen screen 105 distinct colours, covered by pub 149 only
  the keep screen    113 distinct colours, covered by pub 235 and pub 236
the frames that were re-baked                               53
  chargen       (pub 149)                                    7
  keep          (pub 235)                                   17
  the third     (pub 215)                                   21
  sw2_30000     (pub 236)                                    8
the pixels that were compared                          26810
  chargen                                                      6188
  keep                                                         6896
  the third                                                    9714
  sw2_30000                                                    4012
the differing pixels                                       0
  the maximum over the 53 frames                              0
  the sum over the 53 frames                                  0
the frames that are identical to the pixels of the old port  53 of 53
the PNG that are RGBA8 (the colour type 6)                 53 of 53
the sha256 of the PNG that match the manifest              53 of 53
the sha256 of the palette that match the manifest           53 of 53
the members of the pack on the screen of the title           0
```

The palette that the re-bake uses has to be the palette that is really in
effect on that frame: the same 21 frames of the third scene, baked under
the base `pub 218` instead of the `pub 215` that the screen carried, differ
from the screen of the old port in 3604 of their 9714 pixels (the maximum
over the 21 frames is 317; 20 of the 21 frames differ).

## The title screen

The title screen gives 0 matches and that is not a difference: the title
screen is drawn from `TITLE.CPS`, a static picture of 320x200, and the
pack holds the SHP and the WSA only (3492 and 4480 frames).  There is no
member of the pack on that screen, so there is nothing to compare there.

## The third scene

The third scene was measured: the level KEEP under `pub 215` (the screen of
a run of the port that was captured with its own fresh dumps of the
palette, 21 frames) and the screenshot of the iteration 30000 under
`pub 236` (8 frames).  Both with 0 differences.

## What is not proved

That every one of the 7972 frames of the pack is visible on some screen of
a run: the pack is the content of the whole game and the run of the
executor is one path through it.
