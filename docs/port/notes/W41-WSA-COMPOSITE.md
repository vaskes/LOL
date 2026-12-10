# W41-WSA-COMPOSITE: the two kinds of the movies and the copy of the background

*Target.*  The report of the operator: the movies of the cinematics are
extracted in two ways.  A movie that is drawn over the background of the
full screen (the picture of the game, a CPS, of the same name) is a full
screen animation: the pack holds the whole frame of the screen for it, the
background with the frame of the movie over it, and the place of the frame
inside the frame of the screen is the place of the instruction of the
cinematic plus the offset of the member.  A movie without such a background
is an animation of its own size, and the pack holds it frame by frame.
Both of them are extracted as PNG of the true colour (RGBA) without the
palettes: the palettes are applied at the step of the extraction, out of
the CPS and out of the WSA.

*Criterion.*  The gate of the corpus of the movies
(`tools/graphics/check_wsa_page.py --pack`) is green: every movie of the
corpus is served by the pack, and the alpha, the colour and the index of
every pixel of every frame are the ones of 1994.  The gate of the
cinematics (`tools/graphics/check_cinematic_members.py`) is green.  The
criterion of the wave W24 (`tools/check_no_original.sh --without-original`)
is green: the runtime opens no file of the original delivery.  The gate of
the finale (`docs/port/acceptance/accept_finale.sh`) is green: the three
movies with the flag of the XOR are drawn out of the pack.  The two paths
of the runtime (the pack of the PNGs and the files of 1994) show the same
picture at the same moment of the game.

## What the wave found

### 1. The two kinds of the movies

The blocks of the cinematics (`port/data/tim.json`, the tool
`tools/graphics/tim_blocks.py`) tell the kind of every movie:

* a movie whose block carries the flag of the background (the flag 0x04 of
  the opcode 0x02, the CPS of the same name) is a full screen animation;
* the background has to be in the delivery of the game: the runtime draws
  the background only when the member is there (`TIM.WSA` asks for
  `TIM.CPS`, and that picture is not in the delivery), so such a movie is
  an animation of its own size.

The measure of the blocks: **81 blocks, 81 members, 14 of them with the
flag of the background**, of which **8** have their background in the
delivery (BRIDGE, DEATH, MESNGR, PIGGY, SUNRISE, TENT, TENT2, WESTWOOD),
and **0** members are drawn in two ways.  **12** movies are drawn into the
page of the indices without a background (BLINK, DAWNFIN, FIRE, GERON,
GIVE, LAMP, RETURN1, RETURN2, RICHARDF, SITEFLAG, SPARKLE, TAPPING): they
stay the deltas of the wave W10.13.

The composite of the first kind is the frame of the screen (320x200, the
size of the CPS): the frame 0 is the background alone, the frames after it
are the background with the frame of the movie over it, and the place of the
movie inside the frame of the screen is the place of the instruction of the
cinematic (a place of -1 is the place 0) plus the offset of the member
(47, 48 for BRIDGE).  The number of the frames of the pack is the number
of the frames of the member plus one: the last frame of the table of the
member is the delta that brings the picture back to the picture of the
frame 0, and the runtime walks it when the movie loops.

### 2. The background of the composite was the wrong copy of the picture

The picture of the game can be in more than one container, and the copies
are not the same: **BRIDGE.CPS** is in `O24A.PAK` and in
`ENG/INTRO3.PAK`, and the two copies have a different picture and a
different palette (the palette of the two copies has not one colour in
common).

The builder of the pack took the first copy of the background (the copy of
the common layer), but the runtime reads the copy of the container that is
open, and the prologue opens the containers of the layer of the language
(the common layer of the levels is opened when the level is loaded).  The
palette of the screen at the draw of BRIDGE is therefore the palette of the
**ENG** copy, and the composite was baked with the palette of the **O24A**
copy.

The measure of it: the dump of the region of the page of the path of 1994
(`LOL_DUMP_REGION=47,48,319,138`) holds the index of every pixel of the
rectangle of the movie and the colour of that index in the palette of the
screen.  The 78 indexes of the rectangle have the colour of the own
palette of the ENG copy of the CPS (78 of 78) and not the colour of the own
palette of the O24A copy (0 of 78).

The picture was wrong in every pixel of the rectangle of the movie: the
comparison of the two paths at the frame 1500 gave **24 480 differing
pixels of 64 000**, and the rectangle of the difference was the rectangle
of the movie (x 47..319, y 48..138).

### 3. The gate of the corpus did not see it

The gate of the corpus compared the pack with the picture of 1994 built
out of the **same** copy of the background as the builder of the pack took,
so the two were consistent with each other and the gate was green.  The
gate has to compare the pack with the picture of the runtime.

## The fix

* `tools/graphics/build_pack_colours.py`: the background of a composite
  is the copy of the background **of the container of the movie** (the
  movie and its background are read from the container that is open); the
  copy of another container is a fallback, and the corpus of the
  cinematics has no movie that needs it.
* `tools/graphics/check_wsa_page.py`: the gate takes the background of
  the same container, so it compares the pack with the picture of the
  runtime and not with the picture of the builder.
* `tools/graphics/wsa_composite.py` (new): the kinds of the movies, the
  place of the movie in the frame of the screen and the building of the
  frames of the composite (the applier of the delta of a frame is the
  applier of the port, `Screen::wrapped_decodeFrameDeltaPage`).
* the runtime (`lolcore/game/graphics/wsamovie.{h,cpp}`,
  `lolcore/game/graphics/screen.{h,cpp}`,
  `lolcore/game/script/script_tim.cpp`): the flag of the composite
  (`WF_COMPOSITE`), the branch of the pack that writes the part of the
  frame of the screen that the rectangle of the movie covers into the page
  (`Screen::applyPackComposite`, `WSAMovie_v1::displayPackComposite`),
  and the flag of the composite in the interpreter of the cinematics
  (`TIMInterpreter::initAnimStruct`).

The palette of a composite is the palette of the background: the picture
of the pack holds the colour of the value of the picture, and the runtime
finds the index of the colour and writes it into the page, so the page
holds the value of 1994.

## The measure

### The gate of the corpus of the movies

```
python3 tools/graphics/check_wsa_page.py --root /opt/lol --pack
```

    the members of the WSA: 296
    the members the pack may serve in the page: 296
    the members the pack may not serve: 0
    the members compared with the pack: 296, the alpha differs in 0, the colour differs in 0, the index differs in 0

The measure of the picture of the pack against the picture of 1994 (the
slots of the palette that the tool of the palette had to move, the
convention of the pack: the PNG holds the colour of the moved slot, the
runtime finds the index of the colour and the page holds the value of
1994):

    the picture of the pack is not the picture of 1994 in 5 members:
      picture BRIDGE.WSA       25187 pixels differ
      picture MESNGR.WSA       262260 pixels differ
      picture PIGGY.WSA        105108 pixels differ
      picture SUNRISE.WSA         82 pixels differ
      picture WESTWOOD.WSA      6574 pixels differ

### The gate of the cinematics

    the movies of the cinematics: 81
    the pictures of the cinematics: 14
    the members that the data of the port does not serve: 0
    the criterion of the cinematics: ok

### The criterion of the wave W24

```
BUILD=build124 bash tools/check_no_original.sh /opt/lol --without-original
```

    === the original delivery of the game is hidden
    === the attempts to open the files of the original delivery:
    0
    === the original delivery of the game is restored
    === the run (rc=0)
    the trace of the wave W24: no file of the original delivery was opened: ok
    the criterion of the wave W24: ok

### The gate of the finale

```
BUILD=build124 bash docs/port/acceptance/accept_finale.sh /root/mavis/w49/finale
```

    the code of the run: 0
    the attempts to open the files of the original delivery: 0
    FINALECENSUS: the data of the finale out of the data of the port: 6, the data of the finale out of the file of 1994: 0
    OK: the finale of the game is played out of the data of the port,
        the runtime opens no file of the original delivery, and the
        three movies with the flag of the XOR are drawn out of the pack
    ALL PASSED

The three movies with the flag of the XOR (DAWNFIN, DEATH, GIVE) are the
tail of the wave W10.14: they are drawn out of the pack now, and the gate
of the finale measures it.

### The picture of the two paths

The run of the port with the pack of the PNGs and the run of it with the
files of 1994, the same moment of the game, the whole screen (64 000
pixels):

| the limit of the frames | the script of the input | the differing pixels |
|---|---|---|
| 1500 | - | **0** of 64 000 |
| 2600 | `docs/port/playthrough/level1.txt` | **0** of 64 000 |
| 6300 | `docs/port/playthrough/level1.txt` | **0** of 64 000 |

Before the fix of the wave the limit of 1500 gave 24 480 differing pixels,
and the rectangle of the difference was the rectangle of the movie.

## Not done

* The limit of 12 000 frames is not reachable: the frames of the host do
  not go past 7664 with the script of the input (the stall of the wave
  corr45, `docs/port/notes/DONE-corr45.md`): the game asks for the input
  of the dialogue and the script of the input is over.  The stall is the
  same in the two paths and it is not a regression of the wave.
* The base picture of the member (the frame 0 of the table of the frames)
  is not a part of the composite: the runtime of 1994 writes it into the
  page of the visible screen, and not into the page of the draw.  The base
  picture of every member of the corpus is empty, so the composite is the
  picture of the draw; a member with a base picture would need the base
  picture over the background.
