# W9-CONNECT-3 — the pack of the PNGs holds the colours

The report of the operator (04.12.2026): the work of the phase 2 is not
accepted.

> 1. at the start of the game the logo of Westwood holds a black square,
>    an artefact of the animation;
> 2. the whole intro holds the artefacts of the picture, nothing is seen;
> 3. by the log the game goes on reading the WSA and the SHP with the
>    palettes;
> 4. all the PNGs must be 24 bit, the animation must be split into the PNG
>    frames.

The decision of the phase 2 ("the pack holds the plane of the indices") is
withdrawn: the pack holds the **colours** again, and it holds no palette.

## The black square

The square was the animation of the Westwood logo (`WESTWOOD.WSA`, 18
frames of 190x51).  The pack of the phase 2 held the plane of the indices
of the frames, and the mask of the frame was full: every pixel of the frame
was written.  The indices of the frame are 0 (the sparkle of the logo is
five to thirty three pixels of the frame), so the runtime wrote a rectangle
of the colour of the index 0 over the logo: a black square of 190x51.

The mask of the frame is not full in the pack of the colours: the index 0
is the run that the plot of 1994 skips, so the pixel of the index 0 is
transparent and the figure writes it never.

## The pack of the colours

The pack holds one PNG per frame of every member of the corpus (the SHP,
the WSA and the CPS):

    521 members, 9873 PNGs, 38 340 670 bytes, 9873 rows of the manifest,
    0 errors

Every PNG is of the colour type 6 (RGBA8): the RGB is the colour of the
pixel, and the A is the mask of the transparency of the figure (the index 0
of a shape is transparent, every other index is opaque; every pixel of a
bitmap of the game (a CPS) is opaque).  There is no PLTE, no index plane
and no palette file in the pack.

The manifest of the pack carries one row per PNG and **no key of a
palette**:

    pak  member  frame  png  width  height  sha256_png  x_add  y_add
    tool  tool_commit

The colour of a pixel is the colour of the entry of the palette that the
figure was drawn under:

  * a member that carries a palette of its own (a WSA member with the flag
    of the palette, a CPS) is baked with it: the picture of such a member
    is the same under every palette of the game (21 members of the WSA and
    the 135 bitmaps of the game);
  * the other members are baked with the palette of the scene in which the
    run drew them.  The key of the palette of every member is the file
    `docs/port/census/palette-keys.tsv` (the census of the draws, the
    measurement of the run of the level 1, and the manifest of the pack of
    the colours of the phase 1 for the members of the intro).

The tool of the pack is `tools/graphics/build_pack_colours.py`.  The
member that carries no palette of its own and that the run of the census
has never seen is baked with the palette of the scene of the level 1
(`--default-key`), and the tool says so.

## The palette of the picture: the data of the port

A picture of the pack holds the **colour** of a pixel and not the index of
the palette of the screen.  The runtime needs the index anyway: the ramp
of the fade is a ramp of the indices, and the table of the overlay of the
lamp is a table of indices.  The index of a pixel of a figure of 1994 is
the same under every palette of the game (the figure names the slot of the
palette of the scene), so the index is found by the colour of the pixel in
the palette the picture was baked with.

That palette is the data of the port and not the data of the pack:

    port/data/pack-palettes.json
    269 palettes, 521 members, 301 556 bytes

The file holds the palettes (256 colours each) and the palette of every
member of the pack.  The pack holds no palette and no variant of a figure
per palette, and the runtime does not open a palette of the original game.

**The palette of the scene cannot be used for that.**  The census of the
draws says that the figures are drawn under several palettes: the icons of
the inventory (`ITEMICN.SHP`) under five, the faces (`FACE05.SHP`) under
eight.  The figure is the same figure under all of them, the palette of the
scene is not.  The palette of the picture is the one the picture was baked
with, and it turns the colour of the pixel back into the index of the
figure whatever the palette of the scene is.

**The colours that tell nothing apart.**  The index of a colour is the
first entry of the palette that has it, so a slot whose colour is also the
colour of an earlier slot would be found under the wrong index.  The tool
moves the slots that are not used (the picture of the member does not
change) and, when two used slots share their colour, the higher of the two
(by one unit of a channel).  420 members of the 521 had a slot moved.

## The runtime

The runtime draws the colours of the pack and does not look for a palette
in it:

  * the picture of a figure is found by the member of the pack and by its
    frame (`Screen::findPackFigure`), and there is no variant of a
    figure per palette any more;
  * the index of the colour of a pixel is found in the palette the picture
    was baked with (`Screen::tcRgbIndexOf` and `Pack::paletteIndex`), and
    the colour of the frame is the colour of the entry of the palette of
    the screen: the frame of 1994 and the frame of the pack are the same
    picture;
  * the figures of the pack are **not** drawn again when the palette of the
    scene changes: the index of a figure does not depend on the palette of
    the scene, and the colour of the figure is the colour of the entry of
    the palette of the screen, so the change of the palette changes the
    colour of the figures by itself (`Screen::redrawPackFigures` is gone);
  * a bitmap of the game (a CPS) is a picture of the screen: the index of
    the colour of every pixel is found in the palette of the bitmap, and
    the page of 1994 holds the index.

## The extractor of the WSA

The extractor of the WSA is now a copy of the port
(`tools/graphics/wsa_port.py`): the header, the table of the frames, the
palette and the deltas are read the way `WSAMovie_v2::open` and
`WSAMovie_v1::processFrame` read them.  The copy that was in the pack
before had two defects that made the pictures of the animations wrong:

  * the delta buffer of the port is the size that the header names
    (`deltaBufferSize`), and the extractor decoded the frame into a buffer
    of the size of the picture;
  * the frames of the table are counted from 1: the first frame of the
    table is the base picture of the member, and it is decoded once when
    the member is opened.  The extractor applied the delta of the frame 1
    twice (the delta is an XOR, so the second application undid the first
    one), and the picture of every frame after it was the picture of one
    delta and not the accumulation of the deltas.

The measure of the difference between the pack of the colours of the phase 1
and the pack of the colours of this wave: 8227 pictures are the same bytes,
652 are not, and every one of the 652 is a frame of a WSA member (the
pictures of the SHP are the same bytes, picture by picture).  The frames 0
and 1 of the members that carry no base picture are the pictures of each
other in the two packs, and the frames after them are the accumulation of
the deltas here and one delta there.

## The gate of the wave

The gate of the wave runs the seven scenes of the walk of the level 1 in
the two paths (the pack of the PNGs and the graphics of 1994) and compares
the frames:

    scene       iter     frames pixels diff      the fade
    title       200      77     64000  0         outside
    chargen     15000    582    64000  0         outside
    heroinfo    18500    1078   64000  0         outside
    base25000   25100    2062   64000  0         outside
    fade        25350    2302   64000  62726     in the fade
    keep        25500    2429   64000  0         outside
    tail        25600    2431   64000  0         outside

    the corpus of 18.11: chargen, base25000, keep: 0 different pixels
    (the same bytes)

    PROBLEMS: 0
    ALL PASSED

The difference of the fade is the difference of the ramp of the fade (the
same one the pack of the indices had): it is inside the fade and it is
accepted by the gate.

## The intro

The intro is compared with the graphics of 1994 (`--no-pack`) frame by
frame:

    iteration 215: 0 differing bytes
    iteration 250: 27815 differing bytes (the dissolve of the logo is in
                   the fade)
    iteration 300: 103 differing bytes (the zone of the sparks)
    iteration 340: 296 differing bytes (the zone of the sparks)

The black square is gone: the log of the draws says that no pixel of the
figures of the pack has a colour that is not one of the palette of the
picture:

    PACKFIG: 15 figures out of the pack, 14 pictures of the pack,
    0 pixels of the figures with a colour of their own

## The trace

The trace of a run of the level 1 (`tools/graphics/measure_pack_reads.sh`)
counts the files that the runtime opens.  It opens no `.SHP` and no
`.WSA` of the original game.  What it opens of the original game is the
work of the night plan (the night plan of the extensions):
the fonts (`NEW8P.FNT`, `FONT6P.FNT`), the animation of the intro
(`LOLINTRO.TIM`), the dialogue of the intro (`LOLINTRO.DIP`) and the
voice of the language (`LANDS.ENG`).

## The log

The log of the draws does not talk about the palettes of the members any
more:

    DRAW: member WESTWOOD.WSA frame 1 out of the pack of the PNGs

The palette of the scene is the measurement of the census of the draws, and
it is written on a line of its own, and only when the census is asked for
(`LOL_CENSUS=1` in the environment of the run):

    CENSUS: member WESTWOOD.WSA frame 1 palette pub5

## The rules of the plot of 1994 (the path of the geometry)

A shape that the screen cuts, that is turned over or that is scaled is
drawn with the geometry of the draw of 1994
(`Screen::drawPackFigureGeometry`).  The rules of the plot of 1994 are not
the same for every plot:

| the plot of 1994 | the index that is written | the table of the fading | the pixel of the index 0 |
|---|---|---|---|
| 0 | the command of the shape | no | written |
| 1 | the command of the shape | yes | not written |
| 4 | the command through the table of the colours of the shape | no | written |
| 5 | the command through the table of the colours of the shape | yes | not written |
| 37 | the command through the table of the colours of the shape | yes, unless the index is 255 | not written |

The plot 37 gives the pixel whose index is 255 the colour of the pixel
under it, faded by the table of the fading of the background.

The path of the geometry applied the table of the fading to every plot,
and only when the level of the fading was not zero; it did not write the
pixel of the index 0 only when the level of the fading was not zero.  The
rules are now the rules of the plot of 1994.  The path of the geometry is
the path of the zoom of the level (the shape of the door and of the wall
is scaled), so the artefacts of the blitting of the approach are made
here.

## The sweep of the level 1

The gate of the wave compares seven moments.  The artefacts of the
operator are transient (the trails of the animations), so the sweep
(`docs/port/acceptance/sweep_paths.sh` and
`docs/port/acceptance/check_w9_sweep.py`) compares the two paths at every
100 iterations of the same scenario:

    the iterations   : 256
    the same screens : 256
    inside a fade    : 0
    the artefacts    : 0
    PROBLEMS: 0
