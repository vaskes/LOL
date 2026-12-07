# W31-NO-ORIGINAL: the run of the game opens no file of the original delivery

*Target.*  The runtime of the port opens no file of the original delivery of
the game: the assets of the game come out of the data of the port (the pack of
the PNGs, the tables of the port), and the files of 1994 are not read at all.

*Criterion.*  The instrument `tools/check_original_reads.py` traces a run of
the port (any run) and counts the files of the original delivery that the run
opened.  The criterion is red when the run opened one of them.

The instrument is the gate of this wave, and it knows the two paths of the
game: the scenario of the operator (the level 1 with the clicks, the virtual
clock) and the interactive path (the window of the game, the intro of the game
and the menu).  The gate of the wave W24 (`tools/check_no_original.sh`) knows
the scenario only, and the strong mode of it (the flag `--without-original`)
hides the original delivery before the run.

## What the instrument found

The scenario of the operator: no file of the original delivery, the criterion
is green (the gate of the wave W24, both modes: `ok`).

The interactive path: **four** files of the original delivery, the criterion
is red:

    data/eng :: WESTWOOD.WSA
    data/eng :: SUNRISE.WSA
    data/eng :: BWPAL.PAL
    data/eng :: COLPAL.PAL

The two palettes are the palettes of the cinematics of the intro of the game
(the script of the intro, `LOLINTRO.TIM`, names them), and the two movies are
the cinematics of the intro themselves (the logo of Westwood and the sun that
rises).

## The palettes: out of the data of the port

The palette of a member of the game (a `.PAL`, a `.COL` or a `.NOL` file)
is a table of 256 colours of three bytes.  The tool
`tools/graphics/build_port_data.py` writes them into the index of the
graphics (`port/data/graphics-index.json`, the section `palettes`), and the
runtime loads them from there (`Screen::loadPalette`, the wave W31): the file
of the original game is not read.

The index grows by sixteen members (the palettes of the game):

    ALTPAL1.PAL ALTPAL2.PAL ALTPAL3.PAL BLUEPAL.PAL BWPAL.PAL
    CAV_PLT2.PAL CAV_PLT3.PAL CAV_PLT4.PAL COLPAL.PAL DRACPAL.PAL
    FXPAL.COL LITEPAL1.COL LITEPAL2.COL LITEPAL3.COL SWAMPICE.COL TENTPAL.PAL

The shapes and the animations of the index do not change (the tool writes the
same numbers), and the palettes that were in the index do not change either.

After the wave the interactive path opens **two** files of the original
delivery: the two movies of the intro.

## The movies of the intro: the measurement of the wave

The pack of the PNGs holds the frames of every movie of the game
(`game/graphics/png/WSA/<MEMBER>/frame_NNN.png`), and the index holds the
geometry of the movies.  The runtime serves a movie out of the pack when the
engine decodes the frames into the buffer of the offscreen; a movie that the
engine draws into the page of the indices (the deltas of the movie are laid
over the picture that is already on the page) is drawn the way of 1994, and
the file of the member of 1994 is read (the commit `e6d743e7`).

The cinematics of the intro are drawn into the page, so they are read from the
original delivery.

The tool `tools/graphics/check_wsa_page.py` measures whether the pack may
serve such a movie.  It simulates the port exactly (the decoders of
`lolcore/game/graphics/screen.cpp`: `decodeFrame4`,
`wrapped_decodeFrameDeltaPage` and `wrapped_decodeFrameDelta`) and compares
the page of 1994 with the picture of the movie.

The measure over the whole corpus (296 members of the WSA):

    the members of the WSA: 296
    the members the pack may serve in the page: 296
    the members that need the colour of the index 0: 294
    the members with a frame whose delta program is short: 296
    the members the pack may not serve: 0

So the page of 1994 and the picture of the movie are the same picture: the
pack may serve every movie of the corpus in the page.  The only difference is
the colour of the index 0: 1994 paints it black, the pack leaves the
background (the pack has to paint it).

The instrument `tools/graphics/check_wsa_trace.py` proves the simulation
against the port itself: the port writes the first pixels of every frame it
draws (the variable `LOL_TRACE_DRAW`), and the trace of a run of the
scenario agrees with the simulation in every frame (20 frames of two members,
0 differences).

### The defect of the pack: the buffer of the deltas

The last line of the measure is the blocker: every member of the corpus has a
frame whose delta program is shorter than the buffer of the deltas.

The port decodes the frame of a movie into the buffer of the deltas of the
movie, and the buffer keeps the bytes of the frame before when the decoder
stops early (`Screen::decodeFrame4` writes into the buffer and stops when the
buffer is full or when the stream ends).  The applier of the delta reads the
whole buffer, so the bytes of the frame before are part of the delta.

The tool of the pack (`tools/graphics/wsa_port.py`) builds the picture of a
movie with a fresh buffer for every frame, so the pictures of the pack are not
the pictures of the port: the alpha of the frames differs (14209 pixels of
`CHARGEN.WSA`, 21318 of `GUARD.WSA`, 1435 of `WESTWOOD.WSA`, 3131738 of
`SUNRISE.WSA`).

This is not a defect of the drawings of the pack: the pictures of the pack of
the movies that the engine draws into the page are never drawn (the pack does
not serve them).  It is the blocker of the next wave: the pack may serve the
movies of the page only when its pictures are the pictures of the port.

## The next wave (W32): the cinematics out of the pack

1. The tool of the pack (`tools/graphics/wsa_port.py`) keeps the buffer of
   the deltas from one frame to the next, the way the port does, and the pack
   of the WSA is built again (the pictures of the WSA change, the pictures of
   the shapes do not).
2. The runtime serves a movie that is drawn into the page out of the pack
   (`WSAMovie_v2::open`): the pack paints the colour of the index 0 where
   1994 paints it.
3. The instrument of the wave is green on the interactive path: no file of the
   original delivery at all.
4. The gate of the wave W9 (the two paths of the same build must be the same
   picture) is run again: the pack and the path of 1994 must be the same
   picture everywhere.
