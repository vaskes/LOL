# W42 - the palette carrier of the pack, and the census of the scenes

## 0. The question of the operator

The operator looked at the files of the pack on the disk and reported that
many of the movies of the pack are "not RGBA but palettised", that the
colours of the pictures are broken (like an inverted negative), and that the
picture of a movie of a scene is a crop (ACCEPT.WSA is 176x96 while the
scene of the game is the full screen).

The wave answers the three claims with the data of the game and fixes the
one thing that was really broken: the criterion of the palettes of the pack
did not know the three kinds of the pictures of the pack and could not be
used as a gate.

## 1. The format of the pictures of the pack

Every picture of the pack is a PNG of the colour type 6 (RGBA8) and none of
them has a PLTE chunk.  The measurement covers the whole pack: 542 members,
10 550 pictures, the histogram of the colour types is (6, no PLTE) for every
member.  The pack of the tree of the operator is the same pack: the twelve
pictures of ACCEPT.WSA have the same md5 as the pictures of the stand.

The palettes are applied at the extraction, and the palette of a picture is
not a palette of the file: the file of a PNG of the pack holds no palette at
all, and the colours of the pictures are true colour.

## 2. The colour of a picture of the pack is a carrier of an index

The colour of a pixel of a picture of the pack is not the colour the player
sees.  The runtime turns the colour back into the index of the palette the
picture was baked with (Screen::applyPackDelta, lolcore/game/graphics/
screen.cpp:2798; tcRgbIndexOf), writes the index into the page of 1994 and
the screen is composed with the palette of the screen (Screen::
composeTrueColour, screen.cpp:1551).  The picture of the pack is therefore
a carrier: the palette of the carrier is the palette of the screen at the
moment of the draw, and the carrier has to tell the slots of the palette
apart (the criterion of check_pack_palettes.py).

A picture of the pack that was baked with a palette that is not the palette
of the scene looks wrong on the disk and is right on the screen.

## 3. Why the pictures of the gameplay scenes look wrong on the disk

The census of the draws (docs/port/census/members.tsv) was taken on the
run of the intro (the 19.11).  It saw 21 members drawn out of 386; the 365
members that it never saw keep the fallback key of the census (pub568),
except for the 62 that carry a palette of their own.  The movies that the
census never saw are 281.

ACCEPT.WSA is one of them: the table of the census says

    ACCEPT.WSA   WSA   12   pub568   0   never

so the carrier of its pictures is the fallback of the census, a palette of
the fade of the intro.  That is why its pictures look like an inverted
negative on the disk: the carrier is not the palette of the scene of the
game.  The 281 movies of the gameplay scenes are in the same state.

The rule of the pack is written in the tool that joins the two
measurements (tools/graphics/pack_keys.py): a member that is visible on a
screen has to be in the pack under the key of the palette of that screen.
The table of the scenes (tools/graphics/pack_scenes.tsv) carries the keys of
the scenes that the census did not see; it holds the scenes of the intro
and of the first level only.

## 4. The crop of ACCEPT.WSA is the crop of the game

The header of the member of the game says 176x96 (the graphics index:
port/data/graphics-index.json).  The picture of the scene of the game is
PEDESTAL.CPS (the scene of the level 8), and the movie is drawn over it.

The script of the level says where and how:

    LEVEL8.INF: olol_initAnimStruct(19 "ACCEPT", 2, 112, 24, 10, ?)

The flags of the call are 10 (0x0A: the fade of 0x02 and the offscreen of
0x08).  The bit 0x04 - the bit that asks for the background of the CPS of
the same name - is not set, and there is no ACCEPT.CPS in the CD at all
(the member is in O08A.PAK, and the name occurs in no other container).
ACCEPT.WSA is therefore a movie of the second kind: the pack holds it frame
by frame, and the background of the scene is drawn by the runtime.

## 5. The kind of every movie of the game, measured from the scripts

The kind of a movie is the kind of the draw of the script that opens it:

  * the cinematics (the TIM members): the opcode 0x02 with the flags of the
    opcode, the flag 0x04 asks for the background of the CPS of the same
    name.  14 calls carry the flag; 9 of them have the background in the
    delivery, and 8 of them are in the pack (the composite movies:
    BRIDGE, DEATH, MESNGR, PIGGY, SUNRISE, TENT, TENT2, WESTWOOD; the
    ninth, VIRGIN, has the background but no movie);

  * the levels (the EMC scripts): the opcode 0x19 (olol_initAnimStruct),
    the flags are the sixth operand of the call.  The listings of all the
    60 scripts of the game were disassembled (tools/script_disasm.py) and
    walked: 174 calls, 146 movies.  38 of the movies carry the flag 0x04,
    and only two of them have a CPS of the same name in the delivery
    (DROEK in LEVEL10.INF and VICBUSH1 in LEVEL2.INF).

The runtime of the gameplay path (TIMInterpreter_LoL::initAnimStruct,
lolcore/game/script/script_tim.cpp:1105) does not load the background of
the CPS of the same name - the upstream does not do it either - so the pack
holds these movies frame by frame, the way of 1994.  The kind of a movie
and the pack agree.

## 6. The criterion of the palettes of the pack did not know the kinds

The criterion (tools/graphics/check_pack_palettes.py) compared every
picture of the pack with the picture of the member of the game, decoded the
way the builder decodes the pictures of the members that are drawn
off-screen.  It did not know the two other kinds, and it reported 970
problems over the whole pack:

  * 895 of them are the size of the pictures of the 8 composite movies:
    the pack holds the whole frame of the screen (320x200) for them, and
    the criterion expected the size of the movie;
  * 75 of them are the movies that are drawn into the page of the indices:
    the pack holds the delta of every frame of such a movie, and the
    criterion compared it with the picture of the frame.

The pack was right in both cases: the pictures of TIM.WSA and of FIRE.WSA
match the deltas of the member of the game exactly (38 of 38, 10 of 10, 14
of 14 and 536 of 536, 608 of 608, 589 of 589 pixels) and not the pictures
of the frames (0).

The criterion now knows the three kinds of the pictures of the pack (the
picture of a member of its own size, the delta of a member that is drawn
into the page, and the whole frame of the screen of a movie that is drawn
over the background of the full screen) and takes the kind of the movie
from the same place the builder takes it from (the data of the cinematics,
port/data/tim.json).

    checked 10550 pictures of the pack, 0 problems

The criterion is a gate now, and it still catches a break: a picture of
ACCEPT.WSA with one spoiled pixel is reported as

    PROBLEM ACCEPT.WSA frame 3: 0 transparent, 1 colour, 0 first

## 7. The census of the scenes of the game is the open part of the wave

The carrier of the pictures of the pack is the palette of the screen at the
moment of the draw, and the palette of the screen is measured by a run of
the port (LOL_CENSUS=1, the dump of the palette of every publication).  The
table of the scenes (tools/graphics/pack_scenes.tsv) carries the keys of
the scenes that the run did not see.

The run of the census of the 19.11 walked the intro; the run of the 2.12
walked the first level (docs/port/playthrough/level1-walk.txt) and saw 7
members drawn.  The scenes of the other 28 levels are not in the table, and
the corpora that would visit them are not written yet.  Two ways out:

  * a corpus per level: the run of the census measures the palette of the
    screen in every scene that the walk visits.  This is the way the project
    measures the palette everywhere else, and it is the way the table of the
    scenes is filled;

  * a static derivation: the palette of the screen of a scene is the palette
    of the level (the level loads its graphics with its palette file,
    loadLevelGraphics), and the palette of the scene of a dialogue is the
    palette of the level too (the CPS of the scene is loaded into the
    palette 3, and the movies of the scene are painted with the palette 0
    of the screen).  The table of the scenes would then be built from the
    listings of the levels (the tools of this wave) and from the palette
    files of the levels.

The second way covers every level at once and does not depend on a walk
that reaches the scene; the first way measures the palette as the player
sees it, fades included.  The choice is the operator's.

## 8. What was changed

  * tools/graphics/check_pack_palettes.py: the criterion knows the three
    kinds of the pictures of the pack and the kinds of the movies of the
    data of the cinematics.

Nothing else was changed: the pack, the runtime and the data of the game
are untouched, and the game is the same as before the wave (the carrier of
a picture is a carrier: the change of the carrier does not change a single
pixel of the screen).
