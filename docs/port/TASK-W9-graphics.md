# TASK W9 — the graphics of the port are read from the PNGs (the executor)

16.11.2026. The wave W8 (the extraction of the graphics into PNG) is green
and accepted, so the integration into the port may start.

## The change of the format (the operator, 17.11.2026, 21:40 UTC)

The pack of the PNGs is not palette-indexed any more.  The reason: the
palettes belong to the 256-colour space of 320×200, and the pack of the PNGs
is the content of the published port — it must not carry the colour model of
the DOS original.

The format of every asset of the pack:

* one PNG per frame, PNG **color type 6 (RGBA8)**;
* **RGB** — the true colour of the pixel, resolved through the colour table
  of the figure and the palette that is in effect on that frame;
* **A** — the transparency mask of the figure (the transparent index → 0,
  every other index → 255);
* no PLTE, no index sidecar, no palette file in the pack.

The port draws the RGBA without quantisation: the internal surface becomes
32-bit.  The fade is not a swap of the palette any more, it is a multiply of
the frame.

## The decision about the lamp (the operator, 17.11.2026, 22:00 MSK)

The effect of the lamp is ignored.  The frame and the assets are as bright as
the available palette allows; nothing is dimmed.

Practically: `setPaletteBrightness` (`lol.cpp:1809`) does nothing any more —
the calls of the script (`script_lol.cpp:611`, `:878`, `:893`, `:1459`) and of
the engine (`lol.cpp:1707`, `scene_lol.cpp:109`, `script_tim.cpp:956`) do not
darken the frame.  The RGB of a PNG is the colour under the **base** palette
(the palette as it is loaded from the source), without the factor of the
brightness.

The extraction runs on a build with the lamp switched off, so the palette of
the frame is always the base one: `fadePalette` ramps the palette of the
screen towards the dimmed copy, therefore the original palette does not
survive in the screen after the lamp.

The fade between the scenes stays: it is a transition, not a light, and it is
a multiply of the frame.

The reason of the decision and the way to restore the lamp later without any
palette are written in `docs/port/notes/LAMP-EFFECT.md`.

## The state that is measured, not assumed

The extraction lives in the tree of the executor:

```
game/graphics/png/manifest.tsv        7972 rows (one row per PNG)
game/graphics/png/SHP/<MEMBER>/frame_NNN.png     3492 frames, 89 members
game/graphics/png/WSA/<MEMBER>/frame_NNN.png     4480 frames, 241 members
```

The manifest carries the game names (`pak`, `member`), the number of the
frame, the path of the PNG, the size of the frame, `sha256_png`,
`sha256_palette`, `palette_source`, `member_offset`, `member_size`, `flags`,
the tool and the commit of the tool.

The acceptance of W8 was checked by Mavis from the outside of the tree of the
executor and is green:

```
rows of the manifest                     7972
SHP members / frames                89 / 3492   (the census of the reference)
WSA members / frames               241 / 4480   (the census of the reference)
PNG that are RGBA8                      60 / 60  (a random sample, checked again)
the sizes of the frames match the manifest  60 / 60
sha256 of the PNG match the manifest   60 / 60
the frames compared with the port          20 / 20 identical pixels
the hardcoded paths in tools/graphics/     none
```

The provenance of the code is in `tools/graphics/PROVENANCE.md`: the reference
is `KForestland/lands-of-lore-1-re`, commit `3a7b95c`, licence MIT.

## What the measurement of the palettes says

* 0 of the 237 palettes that were dumped from the play run of the executor
  are equal to the palette of the pack (`STARTUP.PAK/TITLE.CPS`), and 231 of
  the 237 are different ⇒ the colour of a PNG cannot be resolved offline with
  one palette of the pack; the extraction has to run where the palette that
  is in effect is known.
* The WSA carries **one** palette per file, not one per frame
  (`wsamovie.cpp:78` and `:403`, `loadPalette(..., 0x300)`) ⇒ the animation
  of a sprite is not played by changing the palette.
* The fades of the game change the palette: `Screen::fadeToBlack` →
  `fadePalette` (`screen.cpp:843-937`), called by the script opcode
  `olol_fadeToBlack` (`script_lol.cpp:602`) and by the engine
  (`lol.cpp:3698`, `:4159`, `:4205`) ⇒ the ramp scales every entry of the
  palette by one factor ⇒ in true colour it is a multiply of the frame.
* The brightness of the lamp is the same kind of effect:
  `setPaletteBrightness` (`lol.cpp:1809`) scales every entry of the palette
  by one factor ⇒ by the decision of the operator the lamp is ignored, the
  frame is not dimmed (see the section above).
* The script can load a palette file into the palette of the screen
  (`tlol_loadPalette`, `script_lol.cpp:2382`) and the swamp uses a second
  slot (`lol.cpp:2441`, `:2453`, `scene_lol.cpp:388`) ⇒ the same figure can be
  drawn under different palettes.  This is the one case that a single true
  colour PNG cannot serve; it is measured in W9-2.

## The goal of the wave

The port must read the graphics from the PNG pack and not from the original
formats.  The reason is the licence: the published port carries no byte of
the original game, and the PNG pack is the content of the port.

The port of today decodes the SHP and the WSA at runtime (the way the
upstream ScummVM engine does it) and keeps the screen in 8-bit indexed
pages with a palette (`_pagePtrs`, `_palData`, `drawShape` at
`screen.cpp:1651`).  This wave replaces that source with the RGBA pack of
the PNGs.  The rendering must not change: the same frames, the same pixels.

## The decomposition

### W9-1 — the GFX pool is converted to true colour and the port reads it

(A) The pack:

1. Every asset of the GFX pool (the SHP and the WSA and the rest of the
   graphics) is a separate PNG of the color type 6; the RGB is the colour
   under the base palette (the lamp is switched off, the palette is not
   dimmed), the A is the transparency mask of the figure.
2. The pack carries no palette, no PLTE and no plane of the indices; the
   manifest says the member, the frame and the key of the palette under
   which the colour was baked.
3. The PNG that is rebuilt out of the member of the PAK by the manifest is
   equal to the file of the pack byte for byte.

(B) The port:

4. The runtime reads the PNG of the pack and does not decode the SHP and the
   WSA (a trace of the files that are opened shows no `.SHP` and no `.WSA`).
5. The surface of the port is 32-bit RGBA and the PNG is blitted with its
   alpha; the colours are not reduced to 256.  The positive control: a frame
   that is drawn with 300 distinct colours shows the 300 distinct colours on
   the screen.
6. The fade is a multiply of the frame, not a swap of the palette.
7. The lamp is not applied any more: `setPaletteBrightness` does nothing,
   the frame is not dimmed.
8. At least 70 frames (the 20 of the acceptance of W8 and 50 more that are
   chosen at random): the screen of the new port is equal to the screen of
   the old port **with the lamp switched off** pixel for pixel — 0
   differences (and the frames where the lamp was on are part of the
   comparison: the reference has it off, therefore they must match too).
9. The port is not broken: it builds, the regression of the tables of
   `KYRA.DAT` is green, the game starts and shows the same screens.

(C) The decision is written down:

10. `docs/port/notes/DONE-corr39.md` in the same commit, with the numbers.

### W9-2 — the figures that are drawn under more than one palette

The script loads palette files and the swamp uses a second slot ⇒ the same
figure can be drawn under different palettes.  Measure which members are
drawn under more than one palette; the answer decides whether the pack needs
a variant per palette key (the manifest grows the key) or the port keeps the
plane of the indices.

Criterion: the measurement is written down with the numbers, and the frames
that it concerns are part of the comparison of W9-1.

## What is not in this wave

- The licence of the content pack is the business of the operator.
- The music, the dialogue and the text are not touched by this wave.
- The files of the pack are not in the tree of git (the pack is a content
  tree of its own), the tree of the port carries the code and the manifest.

## The rule of the wave

One task at a time, the task is given by the executor, the acceptance is the
measure.  If a point of the acceptance cannot be measured, the point is red
and says why — a green that means nothing is worse than a red.
