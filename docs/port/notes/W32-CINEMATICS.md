# W32-CINEMATICS: the cinematics of the prologue come out of the pack

*Target.*  The runtime of the port opens no file of the original delivery of
the game.  The wave W31 left two files: the two movies of the intro
(WESTWOOD.WSA and SUNRISE.WSA).

*Criterion.*  The instrument tools/check_original_reads.py traces a run of
the port (any run) and counts the files of the original delivery that the run
opened.  The criterion is red when the run opened one of them.

## What the wave found

The tool of the pack and the simulator of the port built the picture of a
frame of a movie in three ways that the port does not:

  * the LCW stream of a frame was decoded into a clean buffer, and the back
    references of such a stream read a zero there, while the port decodes a
    frame over the buffer of the deltas and keeps its tail: the bytes of the
    frame before are the ones the references read;
  * the source of a back reference was taken from the position that grows
    while the copy is made, and the port takes the address of the source once
    and moves it byte by byte (dstOffs++);
  * the applier of a delta stopped the program of the delta when the picture
    was full, and the port does not stop it: it writes past the picture and
    the position of the program goes on.

The pictures of the pack were therefore not the pictures of the port.  The
new instrument of the wave (tools/graphics/check_wsa_tool.py) compares the
picture of the tool of the pack with the simulation of the port
(tools/graphics/check_wsa_page.py, the simulator of the wave W31): the five
members of the first run differ in 188 frames of 191, in 3 850 214 pixels.

The decoder of the tool writes into the buffer of the deltas the way the port
does and takes the source of a copy once, and the applier of the delta clips
the writes instead of stopping the program.  The simulator of the port had
the same error in the back reference, and it is fixed as well.

## The measure of the corpus

  * the tool of the pack against the simulation of the port: 296 members,
    6 245 frames, no member, no frame and no pixel differ;
  * the pictures of the pack against the pictures of the port: the mask of
    the picture (the pixels of the index 0) differs in no pixel and the
    colours differ in no pixel (the 76 members of the corpus that carry a
    palette of their own; the measure compares the colours with the
    palette of the pack, in which the slots that share a colour are moved);
  * the digest of every PNG of the pack is the digest of the wave W31: the
    pack of the tree is not changed by the wave, the tool of the pack builds
    the same pictures the right way now.

## The cinematics of the prologue

The runtime (lolcore/game/graphics/wsamovie.cpp, WSAMovie_v2::open) served
the pack only the movies that the engine draws into the buffer of the
offscreen.  The movies that the engine draws into the page of the indices
(the two cinematics of the prologue) were read from the file of the original
game.

The pack serves them now.  The draw of 1994 writes the delta of the frame
into the page of the indices, and the picture of the page is the picture of
the pack XORed with the picture that was under the frame; the pack holds the
picture over nothing.  The member that the draw of 1994 XORs over the page
(the flag 2 of the header, three members of the corpus) is not served out of
the pack at all: the first frame of such a member is the XOR of the picture
of the pack with the picture that was under it.

## The gates

  * the instrument of the wave: the interactive path opens 0 files of the
    original delivery (before the wave: 2);
  * the gate of the wave W24 (tools/check_no_original.sh): ok, both modes;
  * the gate of the pack of the wave W9 (docs/port/acceptance/check_w9_pack.py):
    ALL PASSED (9 873 pictures, 0 failures);
  * the frame of the canonical run (8772) is the frame of the canon
    (md5 47cf613c8a59ed778e763698859b7484) in both paths: the pack and the
    path of 1994 give one picture.

## What the cinematics look like against the path of 1994

The frames of the interactive path were taken in both paths and compared
pixel by pixel:

  * the logo of the intro (the frame 205): 81 pixels of the screen differ by
    more than 32 of 255.  They are the pixels that the draw of 1994 writes
    with the XOR of the picture of the pack and the picture that was under
    the frame, and the pack draws the picture of the pack;
  * the logo during the fade (the frame 225): the colours of the logo
    differ, because the fade of the true colour path mixes the palette of
    the screen with the palette of the figure and the figure carries a
    palette of its own;
  * the cinematics of the sun (the frames 245 to 275): no pixel differs by
    more than 12 of 255; the difference is the palette of the bitmap of the
    background (SUNRISE.CPS), which the pack bakes with the palette of the
    scene where it was measured (the wave W31).

## The instruments

  tools/graphics/check_wsa_tool.py   the gate: the tool of the pack against
                                      the simulation of the port
  tools/graphics/check_wsa_page.py    the simulator of the port (the wave
                                      W31) with the back reference fixed and
                                      the palette of the pack in the
                                      measure of the colours
