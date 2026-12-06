# W9-INTRO — the pack of the intro (B1)

The report of the operator (02.12.2026): at the start of the game the logo
of Virgin, the logo of Westwood, the voice of the narrator and the whole
animated intro of the game are wanted back.  The floppy version is not
wanted (it is the CD version without the sound and the speech).  The logic
of the operator: when there is a savegame, the logo and the intro are
skipped and the game starts in the menu; the intro is needed for the tests
(an item of the menu).

This note is the state of the intro in the port: what was already there,
what was missing, what was broken in it, and the measure of the result.

The layers: the pack of the graphics (`tools/graphics/**`), the manifest of
the pack (`game/graphics/png/manifest.tsv`), this note.

## What was already there

The code of the prologue is the code of the upstream ScummVM 2026.4.0

    lolcore/game/sequence/sequences_lol.cpp   processPrologue() (:60)
                                             setupPrologueData() (:168)
                                             showIntro() (:251)
    lolcore/game/engine/lol.cpp                go() calls processPrologue()

The logic of the savegame is the logic of the upstream: the prologue is
played when there is no savegame (`processPrologue`,
sequences_lol.cpp:60-67, the same lines in the upstream), and the item
`Show intro` of the menu plays it again (lol.cpp:800-830).  Nothing of the
logic of the intro had to be written: the port already had it.

The data of the intro is in the layer of the language (`DATA/ENG`):

    INTRO1.PAK    VIRGIN.CPS, WESTWOOD.WSA, WESTWOOD.CPS
    INTRO2.PAK    SUNRISE.WSA, SUNRISE.CPS, BWPAL.PAL, COLPAL.PAL
    INTRO3.PAK    BRIDGE.WSA, ...
    INTRO9.PAK    CHARGEN.WSA, CHAR.CPS, BACKGRND.CPS, FACE*.SHP, ITEMICN.SHP
    INTROVOC.PAK  110 members, the voice of the narrator (LOGO2A/B/C)

What was missing: the figures of the animations.  The port draws the
graphics of the game from the pack of the PNGs (the true colour), and the
members of the intro were not in the pack: the pack is built from the
census of the drawings, and the intro had never been played before.  The
voice was played, the music was played, the backgrounds of the CPS were
drawn, but the WSA animations of the intro were not on the screen.

## The defect of the extractor of the WSA

The oracle of the format of a WSA is the upstream
`engines/kyra/graphics/wsamovie.cpp` (`WSAMovie_v2::open`, the game of LoL
uses this class, `engines/kyra/engine/lol.cpp`):

    _numFrames  = READ_LE_UINT16(wsaData); wsaData += 2;
    _xAdd       = READ_LE_UINT16(wsaData); wsaData += 2;
    _yAdd       = READ_LE_UINT16(wsaData); wsaData += 2;
    _width      = READ_LE_UINT16(wsaData); wsaData += 2;
    _height     = READ_LE_UINT16(wsaData); wsaData += 2;
    _deltaBufferSize = READ_LE_UINT16(wsaData); wsaData += 2;
    flags       = READ_LE_UINT16(wsaData); wsaData += 2;
    ...
    uint32 frameDataOffs = READ_LE_UINT32(wsaData); wsaData += 4;
    if (frameDataOffs == 0) {
        firstFrame = false;
        frameDataOffs = READ_LE_UINT32(wsaData);      // the pointer does not move
        _flags |= WF_NO_FIRST_FRAME;
    }
    for (int i = 1; i < _numFrames + 2; ++i) {
        _frameOffsTable[i] = READ_LE_UINT32(wsaData);  // the table starts here
        if (_frameOffsTable[i]) _frameOffsTable[i] -= frameDataOffs;
        wsaData += 4;
    }

Two things follow from it, and the extractor of the port had both of them
wrong:

  * when the frameDataOffs of the header is zero (the first frame is
    missing - the case of every WSA of the intro), the word that holds the
    real frameDataOffs **is** the first entry of the table, and the pointer
    does not step over it.  The extractor stepped over it: the table was
    shifted by four bytes, the palette of the member was read from the
    wrong place and the frames were decoded four bytes late;
  * the end of a frame is the end of the block of the data, not the offset
    of the next frame: the upstream decodes the frame from its offset until
    the picture is full (`Screen::decodeFrame4`).

The measure of the header of `WESTWOOD.WSA` (the member of `INTRO1.PAK`):

    the bytes   12 00 48 00 30 00 be 00 33 00 7b 00 01 00 00 00 00 00
    the fields  num=18 x=72 y=48 w=190 h=51 delta=123 flags=1
    the frameDataOffs of the header = 0, the word at the 18th byte = 94
    the palette of the member is at the 94th byte (the upstream:
      `wsaData + 8 + numFrames * 4`), the block of the data at the 862nd
    the table of the frames (relative): 0, 8, 32, 67, 137, 207, 259, 310,
      387, 464, 517, 570, 648, 726, 762, 787, 795, 803, 0

The frames of the members of the intro were empty before the repair (the
pack held 0 to 4 opaque pixels per frame), and they are the pictures of
the game after it: `SUNRISE.WSA` is the title of the game ("LANDS of LORE -
THE THRONE of CHAOS") with the sun that rises under it, and `WESTWOOD.WSA`
is the sparkle of the scene of the Westwood (four rays of a star).

The limit of the decode of the delta does not matter here: the delta buffer
of the upstream has the size that is in the header of the member, and the
measure of all the 337 WSA members of the corpus says that no frame of
them is bigger than the header says (0 frames), so the limit of the
extractor and the limit of the upstream give the same bytes.

## The rebuild of the pack

The census of the intro (a run of the port with `--dump-palette` and the
census of the drawings): 14 members drawn (13 WSA and `ITEMICN.SHP`), 836
of the 9513 frames.

The pack of the intro was built again with the repaired extractor:

    14 members, 11202 PNGs, 44 942 630 bytes, 11202 rows, 0 errors

The whole pack after the rebuild: 22640 rows, 8860 members and frames, 180
palettes.

The rows of `ITEMICN.SHP` of the main game (the icons of the inventory, the
layer of the wave W9) were baked again with the seven palettes of the game
and are byte for byte the rows that were in the manifest before the rebuild
(the same digests of the pictures and of the palettes): the bake of the
pack is deterministic.

## The measure of the result

The independent check of the pack (`docs/port/acceptance/check_w9_pack.py`,
its own reader of the PNG, no PIL):

    pictures checked: 22640 of 22640
      ok   every picture of the manifest is there
      ok   the digest of every picture is the digest of the manifest
      ok   the size of every picture is the size of the manifest
      ok   the alpha of every picture is 0 or 255
      ok   the number of the opaque pixels is the number of the manifest
      ok   every picture is of the colour type 6 (RGBA)
      ok   the pack carries no palette of its own (no PLTE)
    PROBLEMS: 0    ALL PASSED (0 failures)

The negative control of the instrument (a picture with a changed byte) is
caught.

The run of the port (the user `vaskes`, `DISPLAY=:0`, `--virtual-clock`):

  * the start of the game without a savegame: the logo of Virgin
    (`PAGE: page 3 member VIRGIN.CPS`), the voice of the narrator
    (`VOICE: the name logo2a -> the path voice/eng/introvoc.pak/LOGO2A.wav`),
    the logo of Westwood (`PAGE: page 3 member WESTWOOD.CPS`) and its
    animation (`DRAW: member WESTWOOD.WSA frame 0 ... frame 17`);
  * the item `Introduction` of the menu: the same.

The screens of the run (`--screenshot`): the title of the game over the
landscape of Gladstone at the 400th iteration, the logo of Virgin at the
600th, the logo of Westwood at the 800th, the title screen with the
copyright at the 1000th.

## What is left

The intro is the attract of the CD version: the floppy version has no
intro and no voice, and the operator has decided that it is not wanted.
The item of the menu is kept, the tests need it.

Co-Authored-By: Mavis <mavis-agent@llmhost2.local>
