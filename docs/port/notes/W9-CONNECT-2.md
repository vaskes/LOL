# W9-CONNECT, phase 2: the SHP and the WSA are read out of the pack of the PNGs

The phase 1 of the wave (see `docs/port/notes/W9-CONNECT.md`) built the pack
of the PNGs and made the runtime read the pictures of the pack instead of
the members of the original game.  The phase 2 finishes the work of the two
formats of the graphics that the pack holds: every sprite of the SHP and
every frame of the WSA is a picture of the pack, and the runtime never opens
a `.SHP` or a `.WSA` of the original game.

## The pack holds the indices of the pixels, not their colours

The pack of the phase 1 held one picture per frame of a member **and per
palette**: the colours of a picture were the colours of the palette of the
scene in which the member was drawn, and the runtime found the picture of a
figure by the digest of the palette of the screen.  That architecture cannot
be right, and the gate of the wave said so:

* the figure of 1994 is a plane of indices, and the colour of a pixel of it
  is the entry of the palette of the screen at that index;
* the palette of the screen changes between the moment a figure is drawn and
  the moment it is shown (the fade publishes a palette of its own at every
  step), and the palette of the scene follows the palette of the screen only
  when the fade is over;
* a picture of colours cannot tell the index of a pixel any more, and the
  ambiguity of the colours of a palette of 1994 (the same colour in several
  entries) is the size of the error.

The pack of the phase 2 holds **the plane of the indices** instead:

* the picture of a frame is a PNG of the colour type 6 (RGBA8): the R is the
  index of the pixel in the palette of the screen, the G and the B are zero;
* the A is zero at the pixels of the index 0 of a shape: the run of the index
  0 is skipped by the draw of 1994 (`drawShapeProcessLineNoScaleUpwind`),
  and the shape writes those pixels never;
* the index of the shape is mapped through the table of the colours of the
  shape when the picture is baked, the way the plot functions of 1994 do it
  (`cmd = _dsColorTable[cmd]`), so the index of the picture is the index of
  the screen and not the index of the shape;
* the colour of a pixel is the entry of the palette of the screen at its
  index, and the palette is applied when the frame is **shown** and not when
  it is baked.

A figure of the pack is therefore the same under every palette of the game,
and the pack needs no variant of a figure per palette.  The pack of the
phase 2 is seven times smaller than the pack of the phase 1:

| pack            | members | PNGs  | size   | manifest |
|-----------------|---------|-------|--------|----------|
| the colours     | 344     | 22640 | 140 MB | 22640   |
| the indices     | 386     | 9738  | 35 MB  | 9738    |

The tool that bakes the pack is `tools/graphics/build_pack_indices.py`.  It
reads the corpus of the game (`game/_iso/DATA`) and the layer of the
language (`extracted/data/eng`), and it writes one PNG per frame of every
member of the corpus and of the layer.  The layer matters: the fourteen
members of the intros and of the finales (`CHARGEN.WSA`, `WESTWOOD.WSA`,
`LAMP.WSA`, ...) are not in the corpus, and the figures of them were
missing from the pack of the phase 1 as well.

## What the runtime does now

* **The figure is found by its member and its frame**
  (`Screen::findPackFigure`): the pack holds one picture per frame, and the
  key of the palette is not needed to find it.
* **The pixels of the figure are the indices of the screen**
  (`Screen::drawPackFigure`): the R of the pixel is the index, the A tells
  the pixels the shape does not write, and the index 0 is written only when
  the plot of the draw writes every pixel (the plot 0 and the plot 4 of a
  shape, the plot 0 of a frame of an animation).
* **The geometry of the draw of 1994 is modelled by the runtime**
  (`Screen::drawPackFigureGeometry`): the screen cuts the shape, the shape
  is turned over and it is scaled, and the table of the overlay (the lamp of
  the level) is applied to the index of the pixel, the way the plot
  functions of 1994 do it.
* **The shape is the data of the port** (`lolcore/data/lol_graphics_index`)
  and the pixels of it are in the pack: the geometry of every shape comes
  from `port/data/graphics-index.json`, which the tool
  `tools/graphics/build_port_data.py` builds.
* **The animation is the data of the port** as well: the number of the
  frames, the size of the frame, the offset of the origin and the palette of
  the member come from the same index.

The journal of the layer of the figures and the search of the picture by the
key of the palette are gone with the palette variants: the figures of the
pack are drawn once, and the palette of the screen colours them when the
frame is composed.

## The dead code of the variants of the palette is gone

The pack of the phase 1 had one picture per frame **and per palette**, and
the code that served it is gone with it:

| what is gone | why |
|--------------|-----|
| `Pack::find(member, frame, paletteKey)` and `Pack::entriesFor` | the pack holds one picture per frame |
| `PackEntry::paletteKey` and `PackEntry::sha256Palette` | the pack carries no palette |
| `Screen::packKeysForPalette` and `Screen::packPaletteIsFlat` | the runtime does not look for a palette in the pack |
| `Screen::tcRgbIndexOf` and `Screen::buildSceneIndex` | the index of a pixel is the index of the picture, not a colour to look up |
| the journal `Screen::TcOp` and `Screen::redrawPackFigures` | a figure of the pack is drawn once, and the palette colours it when the frame is composed |
| the key of the palette in `Screen::setPackFrameRequest` | the picture of a frame does not depend on the palette of the screen |

The gate of the wave is the same before and after the clean up: the seven
scenes, the same number of frames, 0 different pixels outside the fade.

## The measurement (the gate of the wave)

The gate of the wave (`docs/port/acceptance/accept_wave.sh`,
`check_w9_wave.py`) runs the new path and the path of 1994 (the oracle) of
the same build over the seven scenes of the level 1 and compares the screens
pixel by pixel.  Outside a fade the two paths must be the same picture.

The build `build29` of the 4.12, with the pack of the indices:

| scene      | iteration | frames | different pixels | the fade |
|------------|-----------|--------|------------------|----------|
| title      | 200       | 77     | 0                | outside  |
| chargen    | 15000     | 582    | 0                | outside  |
| heroinfo   | 18500     | 1078   | 0                | outside  |
| base25000  | 25100     | 2062   | 0                | outside  |
| fade       | 25350     | 2302   | 62726            | inside   |
| keep       | 25500     | 2429   | 0                | outside  |
| tail       | 25600     | 2431   | 0                | outside  |

**The gate passes.**  The differences inside the fade are the ones the
operator has ordered: the fade of the true colour path is a dissolve of the
pixels, the fade of 1994 is a ramp of the palette.  The corpus of the 18.11
gives the same bytes for the three scenes of it (`chargen`, `base25000`,
`keep`).

The round before this one left 1461 pixels in `keep` and 236 in `tail`; the
round before that left 2081 and 856.

## The census of the draws

The runtime counts the draws of the game and the reason why a figure is not
drawn out of the pack (`PACKCENSUS` at the end of a run).  The run of the
level 1 of the 4.12:

```
PACK: 9738 pictures of the pack
PACKCENSUS: drawn out of the pack                          1749
```

**Every figure of the run comes out of the pack**: not one draw of the game
fell back to the graphics of 1994.

## The original game is not read any more (the SHP and the WSA)

The measure of the criterion is the system call trace of a run of the level
1 (`bash tools/graphics/measure_pack_reads.sh`): the files that the runtime
opens are counted by their kind.

* the pictures of the pack: `game/graphics/png/**` (the manifest and the
  pictures of the figures);
* the data of the port: `port/data/graphics-index.json` and
  `port/data/static-data-v2.json`;
* **no `.SHP` and no `.WSA`**: the runtime does not open a member of the
  original game of those two formats.

The formats that the runtime still reads of the original game are the rest of
the work (the wave of the extensions):

| format | the members that are read          |
|--------|------------------------------------|
| `.CPS` | TITLE, VIRGIN, CHAR, BACKGRND      |
| `.FNT` | INTRO, FONT6P, FONT9P, NEW8P        |
| `.TIM` | LOLINTRO                           |
| `.DIP` | LOLINTRO                           |
| `.ENG` | LANDS                              |
| `.FDT` | filedata                           |

## The defects that were found and fixed in this phase

1. **The pack held the colours of the figures and not their indices.**  The
   figure of the hero was drawn with the palette of the moment it was
   baked, the palette of the screen had moved on, and the picture of the
   pack was the picture of another palette (985 pixels of the mugshot).  A
   picture of colours cannot tell the index of a pixel any more: the pack
   holds the plane of the indices now.
2. **The index of a shape was not the index of the screen.**  The plot
   functions of 1994 map the index of the shape through the table of the
   colours of the shape (`cmd = _dsColorTable[cmd]`), and the pack baked the
   index of the shape.  The baker maps it now, and the picture of the pack
   is the plane of the indices of the screen.
3. **The pixels of the index 0 of a shape were written.**  The run of the
   index 0 is skipped by the draw of 1994, and the shape writes those
   pixels never.  The mask of the picture of the pack says so (the A of the
   pixel is zero), and the runtime writes the pixels of the index 0 only
   when the plot of the draw writes every pixel.
4. **The pack had no picture of the members of the language.**  The fourteen
   members of the intros and of the finales are not in the corpus of the
   game, and the figures of them were not in the pack: the frames of the
   animation of the choice of the hero were drawn by the path of 1994, and
   the two paths counted their frames differently (the gate of the wave
   failed on the number of the frames, not only on the pixels).
5. **The compose of the frame lost the alpha and the branch.**  The clean up
   of the diagnostics of the round before took the `out[3] = 255` and the
   `continue` of the two branches of `Screen::composeTrueColour` with it:
   the colour of a figure of the pack was overwritten by the colour of the
   page of the indices, and the gate of the wave showed 4836 pixels in
   `keep` against the 1461 of the round before.