# W12-FNT: the fonts of the game come out of the data of the port

This is the second wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no member of the
   original game of that format (`bash tools/graphics/check_font_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`), so the conversion did not
   change what the player sees;
3. **the census**: every glyph of the run comes out of the atlas of the port
   (`FONTCENSUS` at the end of a run).

## The format

A **FNT** is a font of DOS: the format of the system of DOS, the signature
`0x0500` at the offset 2.  The plan of the operator allowed two ways for
the wave: a PNG for the fonts that are raster pictures (the font of the
intro) and the way of the upstream for the fonts that are ordinary FNT.

**The measurement of the tree says that there is no raster font in the
game at all.**  All the seven fonts of the English edition are ordinary
FNT of DOS, the font of the intro included: `INTRO.FNT` is a DOS FNT of
174 glyphs and a cell of 17 x 19 pixels, and not a picture of a text.  The
hypothesis of the plan is therefore refuted by the files themselves, and
the wave converts the ordinary FNT as well.

The head of the file:

| the head | the meaning |
|----------|-------------|
| `offset 2` | the signature, `0x0500` |
| `offset 4` | the offset of the descriptor |
| `offset 6` | the offset of the table of the offsets of the bitmaps |
| `offset 8` | the offset of the table of the widths |
| `offset 12` | the offset of the table of the heights |

and the descriptor:

| the descriptor | the meaning |
|---------------|-------------|
| `descriptor + 3` | the number of the glyphs, less one |
| `descriptor + 4` | the height of the cell of a glyph |
| `descriptor + 5` | the width of the cell of a glyph |

The bitmap of a glyph is a picture of **four bits per pixel**: the lower
nibble of a byte is the left pixel of the pair, the higher one is the right
pixel of it.  The rows of the bitmap are the rows of the table of the
heights: the first of the two entries of a glyph is the number of the rows
of the cell **above** the bitmap, the second one is the number of the rows
of the bitmap itself, and the rows **below** the bitmap are the rest of the
cell.  The rows above and below are filled with the colour of the index 0
of the colour map of the text.

The index of a pixel is the index of the colour map of the text (0..15),
not a colour: the text of the game is drawn in the colours of the moment,
and the runtime gives the colour of the index with the colour map of the
screen (`Screen::setTextColor`).

## What the runtime does now

* **the metrics of the fonts are the data of the port**
  (`tools/graphics/build_port_fonts.py` writes `port/data/fonts.json`):
  the width and the height of the cell of the font, and six numbers for
  every glyph: the width of the glyph, the rows of the cell above the
  bitmap, the rows of the bitmap, the place of the glyph in the atlas (the
  x and the y) and the flag that the file of 1994 had a bitmap for this
  glyph.  The flag is not the width: a glyph of the width of 5 and no
  bitmap is not drawn at all, and the layout of the text keeps its width.
* **the glyphs are the atlas of the PNGs** (`port/data/fonts/*.png`): the
  red channel of a pixel is the index of the colour map of the pixel, the
  green and the blue are zero and the alpha is 255.  The atlas holds the
  indices and not the colours, exactly like the pack of the PNGs of the
  figures holds the indices of the palette and not the colours.
* **the runtime serves the font out of the data of the port**
  (`Screen::loadFont` and `PackFont`, `lolcore/game/graphics/screen.cpp`):
  the draw is the draw of the DOS font of 1994, pixel by pixel, including
  the arithmetic of the byte of the rows below the bitmap (a font whose
  rows do not fit in the cell wraps around, and the port wraps around as
  well).

The path of 1994 (the port with `--no-pack`) still reads the FNT of the
original game: it is the oracle of the gate, and the gate is what says
that the conversion did not change the picture of the game.

## The fonts of the English edition

| the member | the glyphs | with a bitmap | the cell | the atlas |
|------------|------------|---------------|---------|----------|
| `FONT6P.FNT`  | 226 | 172 | 6 x 6  | 255 x 23 |
| `FONT6PN.FNT` | 226 | 172 | 6 x 6  | 252 x 23 |
| `FONT9P.FNT`  | 226 | 172 | 8 x 9  | 256 x 39 |
| `FONT9PN.FNT` | 226 | 172 | 8 x 9  | 256 x 31 |
| `INTRO.FNT`   | 174 | 170 | 17 x 19 | 255 x 90 |
| `NEW6P.FNT`   | 226 | 172 | 8 x 8  | 253 x 38 |
| `NEW8P.FNT`   | 226 | 172 | 10 x 11 | 256 x 48 |

The copy of a member that the runtime reads is the copy of the common layer
for `FONT9P.FNT` and `FONT6P.FNT` (the containers of the common layer
are opened before the containers of the layer of the language), and the
copy of the layer of the language for the rest.  The trace of the run of
the level 1 says the same: it opened `extracted/data/startup.pak/FONT9P.FNT`,
`extracted/data/startup.pak/FONT6P.FNT`, `extracted/data/eng/startup.pak/NEW8P.FNT`
and `extracted/data/eng/startup.pak/INTRO.FNT`.

## The measurement

The criterion of the wave (`build87`, the pack of the PNGs and the fonts of
the port):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W12: no FNT of the original game was opened: ok
=== the census of the fonts
FONTCENSUS: the glyphs out of the atlas of the port: 1599, the glyphs out of the font of 1994: 0
the criterion of the wave W12: ok
```

The gate (the new path against the path of 1994, the same build):

| scene      | iteration | frames | different pixels | the fade |
|------------|-----------|--------|------------------|----------|
| title      | 200       | 77     | 0                | outside  |
| chargen    | 15000     | 582    | 0                | outside  |
| heroinfo   | 18500     | 1078   | 0                | outside  |
| base25000  | 25100     | 2062   | 0                | outside  |
| fade       | 25350     | 2302   | 62726            | inside   |
| keep       | 25500     | 2429   | 0                | outside  |
| tail       | 25600     | 2433   | 0                | outside  |

The numbers of the pixels are the numbers of the wave before this one: the
conversion of the fonts changed nothing in the picture of the game.  The
screenshots of the seven scenes are the **same bytes** in the build of this
wave and in the build before it (`build/bin/lolcore`), scene by scene.

## The check of the corpus of 18.11 that is red, and that is not from this wave

The gate checks the new path against the corpus of the screens of 18.11 as
well, and two of the three moments of the corpus do not match:

```
  chargen     the corpus chargen.bmp: 1170 different pixels
  FAIL chargen: the new path is not the picture of the corpus
  base25000   the corpus shot_base_25000.png: 559 different pixels
  FAIL base25000: the new path is not the picture of the corpus
  keep        the corpus keep.bmp: 0 different pixels (the same bytes)
```

**This red is older than this wave.**  The same gate with the build before
the wave (`build/bin/lolcore`, the canonical build of 06.12 22:32) gives
the very same numbers: 1170 and 559 different pixels, and the same
screenshots (the hashes of the files are the same).  The picture of the
port has moved away from the corpus of 18.11 somewhere between the wave
W11 (04.12 16:20, `0a4a0710`, where the note of the wave says that the
corpus gives the same bytes) and the wave W10.11 (06.12 22:32) - the
commits of that time that touch the picture of the game are the dialogue
that waits for the player (`bfee0fc6`), the script of the level that is
not run while the level is loaded (`e9a59f25`), the colours of the figures
of the pack (`0bca25c0`), the spot of blood (`685cf52b`), the button of
the mouse (`b799ad88`), the item of the autosave in the menu (`7202b639`)
and the stop of the script (`729f5632`).

The bisect that names the commit is not done: it wants a tree of its own
(the tree of the game holds the pack of the PNGs, which is not in the index
of the code), and the tree of the operator is not to be touched for it.
The red is to be taken as it is: the gate of the wave is green (the new
path and the path of 1994 are the same picture, scene by scene), and the
oracle of 18.11 has moved away from the port in the commits of 05.12-06.12.

## The credit

The parser of the FNT of this wave is the port's own: it is the parser of
`DOSFont::load` (`lolcore/game/graphics/screen.cpp`) written in Python,
and the reader of the reference repository
<https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no tool for
the fonts at all.  The approach of the wave (the data of the port in the
JSON and the pixels in the PNG) is the way the reference writes the data of
the game down, and the notice of the copyright of the reference is in
`tools/graphics/PROVENANCE.md` and `docs/port/notes/REFERENCES.md`.

## The plan of the waves that are left

One format at a time, in the order of what the runtime reads:

| wave | the format | the asset | the criterion |
|------|------------|-----------|--------------|
| W11 | `.CPS` | PNG (the plane of the indices) in the pack | done: no `.CPS` in the trace |
| W12 | `.FNT` | PNG of the atlas and JSON of the metrics | done: no `.FNT` in the trace |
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
