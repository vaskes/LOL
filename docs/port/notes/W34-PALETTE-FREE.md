# W34-PALETTE-FREE — the palettes are gone from the port

The decision of the operator (7 December 2026, 21:37): there is no palette
in the port.  Every PNG of the pack is true colour and holds the colour of
the pixel; the runtime draws those colours; the fade mixes the pixels; the
primitives of the game (the text, the frame of the dialogue) take their
colour from a baked table of the colours of the game; the fade of the text
of the dialogue is dropped and the text simply disappears.

This note holds the state of the wave.  The wave is finished: the assets
are baked with the palette that was in force at the moment of the draw, and
the runtime carries no palette at all.

## The pack

The pack of the PNGs is true colour and holds no palette: 9873 members, the
colour type 6 (RGBA8), no PLTE, no index plane and no palette file (the
note of the wave W9-CONNECT-3).

The pack is baked again with the key of the palette of every picture.  A
member is drawn under several palettes, and the pack holds a picture of it
for every one of them:

    SHP/<MEMBER>/[<KEY>/]frame_000.png
    WSA/<MEMBER>/[<KEY>/]frame_000.png
    CPS/<MEMBER>/[<KEY>/]frame_000.png

The key is the name of the palette of the picture, and it holds none of its
colours.  The key is made of the two sources of the two halves of the
palette of the screen, separated by a `|`:

    <source of the lower half>|<source of the upper half>

The source is `boot` (the palette of the start of the game, which is
empty), `cleared` (the palette of the screen that was cleared),
`own:<MEMBER>` (the palette that the member carries itself: a CPS carries
the palette of the screen in its head, a WSA with the flag of the palette
carries it in its header), `NAME.PAL` or `NAME.COL` (the file of the
palette of the scene) or the name of the scene (the fallback of the scenes
that have no file of their own).  The `|` of a key is written `_` in the
path of a picture.

The index of the pack (manifest.tsv) carries the key of every picture, the
digest of the palette that the picture was baked with and the digest of the
picture itself.  The pack holds 16340 pictures: 9873 members and their
variants under the palettes that the census of the draws has seen.

## The runtime

The runtime carries no palette:

* the figures of the pack are drawn with the colours of the pictures of the
  pack (no index, no palette, no ramp);
* the fade mixes the pixels of the frame of the start of the fade with the
  pixels of the frame of the end of it (the frame is a snapshot and the
  mix is per channel);
* the primitives of the game (the text, the frame of the dialogue, the
  grid of the buttons) take their colour from the table of the colours of
  the game (port/data/primitives.json), which is baked and holds no
  palette of a scene either;
* the key of the palette of the screen is a name, and the name is what the
  pack is asked for: the picture of a member is the picture that was baked
  with the palette that was in force when the member was drawn.

The key of the palette is published at the start of the fade, the way the
game of 1994 publishes the palette of the screen: the figures are drawn
again with the pictures of the new key, the screen is painted again with
them, and the frame is mixed with the frame of the start of the fade.

The counter of the frames of the host must count the same moments in the
two paths, or the same frame limit is not the same moment of the game.  The
publication of the palette is a change of the screen in the 8 bit path, and
the true colour path sets the flag of the change of the screen all the
same, even though it publishes no palette.

## The measure

The counter of the frames of the host counts the moments of the game, and
the two paths must count the same ones: the frame limit of the canonical
run must be the same moment of the game in the path of the pack and in the
path of 1994.  The publication of the palette is a change of the screen
in the 8 bit path, and the flag of the change was not set in the true
colour path: the run of the pack stopped two frames short of the
canonical frame of the wave W33 and the canonical run hung on the frame
limit.  The flag of the change is set now, and the canonical run of the
wave reaches the frame 8772.

The canonical frame of the wave (the frame 8772 of the run of the
playthrough of the level 1) is the frame of the canon of the game:

    md5 47cf613c8a59ed778e763698859b7484

in the path of the pack and in the path of 1994 (--no-pack).  The picture
of the port and the picture of the game of 1994 are one picture.

The gates of the wave:

* the gate of the pack of the wave W9 (check_w9_pack.py): 9873 members,
  217 palettes, 216 scenes, no problem;
* the gate of the wave W24 (the reads of the files of the original
  delivery): the run reads no file of the two formats of the graphics;
* the grep of the runtime: no `setPalette`, no `pack-palettes`, no
  `loadPalettes` in the engine — the only `setPalette` left is the one
  of the host, and `setPaletteBrightness` prints the state of the lamp.

## The limits of the wave

* the census of the draws has walked the level 1 only: the key of the
  upper half of the palette of the members of the other scenes is the
  fallback of the census (the most seen source), and the figures of the
  other scenes are baked under that key;
* the table of the colours of the game is baked from the palette of the
  last key of the run: the primitives of the game are drawn with the
  colours of that palette, and the inaccuracy of the primitives is
  accepted by the operator;
* the special colours 192..195 of the table are the magenta of the pack
  and not the black of the oracle of 1994;
* the fade of the text of the dialogue is dropped: the text of the
  dialogue simply disappears (the decision of the operator of 7 December).

## The tools of the wave

* tools/graphics/build_pack_keys.py — the builder of the pack with the key
  of the palette of every picture, and the baker of the table of the
  colours of the game and of the table of the fades;
* tools/graphics/census_keys.py — the census of the keys of the palette
  that the draws of a run have seen.

## The key colour of 1994 (8 December 2026)

The palettes of the members of 1994 hold the key colour of the tools of
Westwood (255, 0, 255) in the slots that the picture of the member does not
use: the upper half of the palette of PIGGY.WSA (the slots 157..254), of
BRIDGE.WSA (113..254), of TENT.WSA and of TENT2.WSA, the slots 192..195 of
the palette of PLAYFLD.CPS, and the slots 51..63 and 118..127 of the palette
of BACKGRND.CPS (the palette of the fallback of the pack).

A picture of the pack is baked under the palette of its key, and the pixels
whose slot is a slot of the key colour were carried as opaque magenta: 5808
rows of the manifest, 5.9 million pixels. The oracle of 1994 (the 8 bit path
of the port with the palettes of the game, --no-pack) draws no magenta at
all: at the frame 1200 the pack path had 313 magenta pixels and the oracle
none.

drop_key_colour (tools/graphics/build_pack_colours.py) drops them now: the
alpha of the pixel is 0 and its colour is the black of the index 0, so the
plots that skip the transparent pixels (the shapes, the plot 4 and the plot 5
of a WSA) keep the picture that was under the pixel, and the plots that write
every pixel (the plot 0 and the plot 1 of a WSA, a bitmap of the game) write
the black of the index 0. The runtime of the port is not changed.

The canon is the same: the frame 8772 is 47cf613c8a59ed778e763698859b7484
with the pack of the key colour and with the pack before it.

The magenta that the port still draws is not in the pack: the text of the
game is drawn with the table of the colours of the game
(port/data/primitives.json), whose entries 192..195 are the key colour of
the palette of the last key of the run.
