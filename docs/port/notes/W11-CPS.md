# W11-CPS: the bitmaps of the game come out of the pack of the PNGs

This is the first wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no member of the
   original game of that format (`bash tools/graphics/measure_pack_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`), so the conversion did not
   change what the player sees;
3. **the census**: every figure of the run comes out of the pack
   (`PACKCENSUS` at the end of a run).

## The format

A **CPS** is a picture of the screen: 320 x 200 pixels, the indices of the
palette of the screen.  The head of the file carries the kind of the
compression, the size of the picture, and the palette of the file (the 768
bytes of the palette of the screen at the moment the picture is drawn).

All the 265 members of the tree of the game are of the compression 4 (the
LCW of Westwood), and all of them carry a palette of 256 colours:

| the head | the meaning |
|----------|-------------|
| `file_size`, `comp_type` | the size of the file and the kind of the compression (4) |
| `image_size` | the size of the picture (64000 = 320 x 200) |
| `pal_size` | the size of the palette (768) |
| the palette | the 768 bytes of the palette of the screen |
| the picture | the LCW stream of the indices |

The decoder of the LCW is the one of the reference repository
<https://github.com/KForestland/lands-of-lore-1-re> (MIT), in
`tools/graphics/decode_frame4.py`: it is the algorithm of the port
(`Screen::decodeFrame4`) line by line, and the notice of the copyright of
that work is in `tools/graphics/PROVENANCE.md`.

## What the runtime does now

* **the picture is in the pack of the PNGs** (`tools/graphics/build_pack_indices.py`):
  the baker walks the corpus of the game and the layer of the language, and
  every CPS becomes one member of the pack with one picture, the plane of
  the indices (the R of the pixel is the index, the G and the B are zero,
  the A is 255: a bitmap fills the screen, every pixel of it is written).
* **the palette of the bitmap is the data of the port**
  (`tools/graphics/build_port_data.py`): the `palettes` section of
  `port/data/graphics-index.json` carries the 768 bytes of every bitmap,
  and the runtime loads them into the palette of the screen exactly as it
  did when it read the file of the original game.
* **the runtime serves the bitmap out of the pack**
  (`Screen::loadBitmapFromPack`): the picture of the pack is written into
  the page of the 8 bit indices, and the palette of the data of the port is
  loaded into the palette of the caller.

The path of 1994 (the port with `--no-pack`) still reads the CPS: it is the
oracle of the gate, and the gate is what says that the conversion did not
change the picture of the game.

## The measurement

The build `build29` of the 4.12, with the pack of the bitmaps:

| scene      | iteration | frames | different pixels | the fade |
|------------|-----------|--------|------------------|----------|
| title      | 200       | 77     | 0                | outside  |
| chargen    | 15000     | 582    | 0                | outside  |
| heroinfo   | 18500     | 1078   | 0                | outside  |
| base25000  | 25100     | 2062   | 0                | outside  |
| fade       | 25350     | 2302   | 62726            | inside   |
| keep       | 25500     | 2429   | 0                | outside  |
| tail       | 25600     | 2431   | 0                | outside  |

The numbers are the numbers of the wave before this one: the conversion of
the bitmaps changed nothing in the picture of the game.  The corpus of the
18.11 gives the same bytes for the three scenes of it.

The census of the run of the level 1: **1749 figures drawn out of the
pack**, 0 draws that fell back to the graphics of 1994.  The pack holds
9873 pictures now (9873 - 9738 + 135: the 135 bitmaps of the corpus and of
the layer of the language).

The trace of the system calls of the new path: **no `.CPS` is opened any
more**.  The formats that are left are the ones of the next waves:

| format | the members that are read |
|--------|---------------------------|
| `.FNT` | INTRO, FONT6P, FONT9P, NEW8P |
| `.TIM` | LOLINTRO |
| `.DIP` | LOLINTRO |
| `.ENG` | LANDS |
| `.FDT` | filedata |

## The defect that was found and fixed in this wave

**The path of the bitmap took the shapes of the game as well.**  The pack
holds a picture of every frame of every member, and the frame 0 of a shape
(`ITEMICN.SHP`) is a picture like any other.  The runtime served it as a
bitmap, so the page of the shapes was a picture and not the table of the
shapes: the port died in `makeShapeCopy`, with a pointer out of the page.
The path of the bitmap is now only for the members whose name ends with
`.CPS`, and the shapes are served by the table of the shapes of the port
as they were before.

## The plan of the waves that are left

One format at a time, in the order of what the runtime reads:

| wave | the format | the asset | the criterion |
|------|------------|-----------|--------------|
| W11 | `.CPS` | PNG (the plane of the indices) in the pack | done: no `.CPS` in the trace |
| W12 | `.FNT` | PNG for the raster fonts, as upstream for the others | no `.FNT` in the trace |
| W13 | `.TIM` | JSON (or Lua) | no `.TIM` in the trace |
| W14 | `.ENG`/`.FRE`/`.GER` | JSON | no `.ENG` in the trace |
| W15 | `.INF`/`.INI` | Lua | the scripts of the level are Lua |
| W16 | `.CMZ` | JSON | no `.CMZ` in the trace |
| W17 | `.WLL` | JSON | no `.WLL` in the trace |
| W18 | `.VMP`/`.VCN` | JSON | no `.VMP` in the trace |
| W19 | `.TLC` | PNG | no `.TLC` in the trace |
| W20 | `.DAT` | JSON | no `.DAT` in the trace |
| W21 | `.DIP` | JSON | no `.DIP` in the trace |
| W22 | `.FDT` | JSON | no `.FDT` in the trace |

The formats that the run of the level 1 does not read (`.CMZ`, `.WLL`,
`.VMP`, `.VCN`, `.TLC`, `.DAT`) need a run that reads them: a
criterion that nothing can judge must be red, not green.
