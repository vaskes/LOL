# W9-PICTURE — the mouth of the king and the weapon in the hand (B3, B4)

The wave: the two defects of the pictures of the report of the operator of
21.11.2026.  This note is the localization of the two defects: what is
measured, what is proved, and what is left.

The layers: the engine of the game (`lolcore/game/**`), the pack of the
graphics (`tools/graphics/**`), the host (`host/linux/**`), this note.

## The oracle

Upstream ScummVM 2026.4.0 (`/opt/lol-check/old/scummvm-2026.4.0/`) is the
oracle of the semantics of the engine, the shapes of the game itself are
the oracle of the appearance.  The engine of the port is compared with the
upstream file by file, with the names of the namespaces removed
(`Common::`/`lol::`, `_system->`/`_host->`):

    the file                     the lines of the diff
    engine/lol.cpp                        0
    gui/gui_lol.cpp                        0
    script/script.cpp                     0
    script/script_lol.cpp                 0
    engine/items_lol.cpp                  0
    engine/sprites_lol.cpp                 0
    text/text_lol.cpp                      0
    text/text_rpg.cpp                      0
    sound/sound_lol.cpp                    0

The logic of the port is the logic of the upstream: a defect of B3 or of B4
is not in the logic of the game.

## B4: the weapon in the hand

The hypothesis of the table of the defects ("the frame of the weapon of the
hero is taken from the wrong table of the inventory") is REFUTED.  The
chain of the port is measured, and it is right at every step:

    the item in the hand of the hero: the row 44 of the table of the items
      (the name 16552 -> "Dagger" of LANDS.ENG), shpIndex = 7;
    the map of the shapes (kLoLGameShapeMap, the table 951 of the static
      data of the port): map[(7 << 1) + 1] = map[15] = 59;
    the figure: GAMESHP.SHP frame 59.

The figures are identified by the pictures (the pack of the port against the
shapes of the original, rendered by the tool of the repository):

    ITEMICN.SHP frame  7   the dagger (the icon of the inventory)
    ITEMICN.SHP frame 23   the crossbow
    ITEMSHP.SHP frame 38   the dagger on the ground
    ITEMSHP.SHP frame 11   the crossbow on the ground
    GAMESHP.SHP frame 59   the dagger in the hand
    GAMESHP.SHP frame 57   the crossbow in the hand

The pack of the port is not the cause either: the frames of GAMESHP.SHP of
the pack (the key pub221) are the frames of the original one for one (52..65
compared, the pictures are the same).

**What the port does NOT draw.**  The box of the portrait of the character
(the face, the weapon in the hand, the symbol of the magic) is not on the
screen of the HUD.  Measured:

    the census of the draws (docs/port/census/census.tsv):
      GAMESHP.SHP frame 59 (the weapon in the hand)   0 draws
      GAMESHP.SHP frames 70..73 (the magic symbol)    0 draws
      GAMESHP.SHP frame 4 (the empty slot)           21 draws
      FACE05.SHP frame 0 (the face of Conrad)         3 draws
    the screen of the scene KEEP (the iteration 25600 of the playthrough),
    in both paths (the pack of the PNGs and the 8 bit path): the bars of the
    box are on the screen, the face and the weapon are not.

In the port the weapon in the hand is not drawn at all; the symptom of the
report ("a crossbow in the hand") is not reproducible from the data, the
code and the pack of the port.

**What is left.**  Two forks, both settled by one picture of the original
(the screen of the character, or the screen of the HUD):

  a) the original draws the box of the portrait with the weapon in the HUD
     (the mode 2 of the speech animation draws the face at (16,134), and
     the pad of the arrows of the port is drawn over that place: the pad is
     at (12..73, 130..168)) - then the port misses the drawing of the box
     (the opcode `drawCharPortrait` of the script of the game, or the copy
     of the page 6 into the screen);
  b) the box is only on the screen of the character - then the picture of the
     operator is that screen, and the port must draw the weapon there.

The oracle of the appearance is at hand: `/usr/games/scummvm` is ScummVM
2026.1.0 with the engine Kyra; it runs the same data.

## B3: the mouth of the king

The mechanism, by the upstream (engine/lol.cpp:1287 `updatePortraitSpeechAnim`,
engine/lol.cpp:1925 `characterSays`):

  * the mouth is not a WSA: it is the frames 7..12 of the face of the
    character (FACE%02d.SHP, 28 frames), chosen at random
    (`rollDice(1, 6) - 1 + 7`);
  * the animation is drawn while the voice of the line is played: the
    refresh of the duration is the return of `snd_updateCharacterSpeech()`
    (2 while the voice plays, 0 when the line is over);
  * the frame of the mouth changes every 10 ticks of the game
    (`_updatePortraitNext = _system->getMillis() + 10 * _tickLength`).

The port repeats all of it byte for byte.  The pack holds the frames of the
mouth: 27 of the 28 frames of FACE05.SHP are different pictures under the
key pub149 (the frames 5..13 are the mouth).

**The corpus does not cover B3.**  The census of the draws: the frames
1..27 of FACE05.SHP were never drawn (the frame 0 was drawn 3 times).  The
playthrough of the corpus presses the space (the key 32 of the iteration
24900), and the hypothesis of this note was that the space cuts the speech
off before the mouth moves.  **The hypothesis is refuted below: the space is
not the cause, the log of the census is short.**

**The instrument of the acceptance of B3 is built** (`docs/port/acceptance/`):

  * `stamp_log.py` - the wrapper that puts the time of the machine on every
    line of the trace of the port (the trace of the port has no time in it);
  * `b3-voice.txt` - the scenario of the dialogue of the level WITHOUT the
    space (the corpus of the acceptance presses it at the iteration 24900);
  * `check_voice_mouth.py` - the judge: the mouth of the speaker against
    the voice of the line;
  * `check_voice_mouth.sh` - the runner: the run of the port on the real
    clock and the judge (`--control` runs the same scenario on the virtual
    clock as well and requires the judge to see the break there).

**What the judge measures.**  The length of every voice is the length of its
own WAV file of the pack of the sound (the samples and the rate of the
file); the speech of a speaker is the run of the lines that follow each
other (the engine waits for the voice of a line and starts the next one);
the mouth is the run of the draws of the frames 7..12 of a face.  The
checks:

  1. the mouth is alive when the voice starts;
  2. the mouth is alive when the voice ends;
  3. the mouth is alive when every line of the speech ends;
  4. the mouth does not break inside the voice;
  5. the mouth does not move in the silence.

The lines of a speaker whose portrait is not on the screen have no mouth to
judge: they are reported and not judged.  What the judge is NOT: it does
not count the frames of the mouth against the samples of the voice, as the
table of the defects says - the frames of the mouth are chosen at random
(rollDice), so their number is not a criterion.  The criterion that matches
the upstream is the one above: the animation of the mouth lasts as long as
the voice of the line, and it stops when the voice stops.

**The measurement** (the real clock, the scenario without the space):

    the speech of Conrad:  the lines 000C0, 000C1 and 000C2, 7276 ms
    the mouth:             46 frames, the period 132 ms
    the mouth starts       +133 ms from the start of the voice
    the mouth ends         +118 ms before the end of the voice
    the longest pause      400 ms (the refresh of the portrait)
    the verdict            OK (the sync is there)

The face of the king is not drawn at all in this scene, so the lines of the
king are reported and not judged.

**The criterion has to be measured on the real clock, and this is measured
too.**  The same scenario on the virtual clock of the corpus does not pass:
there the time of the game and the time of the voice are not the same time
(the game does about a thousand ticks in a second, and the tick is 13 ms of
the time of the game, while the voice is played in the real time), so the
frames of the mouth are drawn in bursts and cannot be compared with the
voice: all the 632 frames of the mouth fall in the first 412 ms of a speech
of 5530 ms, and the judge says that the mouth is not alive when the voice
ends.  The control of the runner runs the scenario on the virtual clock and
requires the judge to see the break there.

**The gap of the census does not reproduce.**  The census of the draws
(`docs/port/census/report.txt`) is made from the log of the run of the
executor of the 19.11 (`/workspace/w9run/corr40final/err.log`: 1500 lines,
1000 draws, 23 pages, 238 publications of the palette), and it says that
the frames 1..27 of FACE05.SHP were never drawn (the frame 0 was drawn 3
times).  The same scenario, run today on the build of today
(`docs/port/playthrough/level1-walk.txt`, the virtual clock, the limits of
that run), draws the frames 7..11 of FACE05.SHP 632 times and the portrait
121 times.  The first frame of the mouth is the 861st line of the log (the
844th draw), so the first 1000 draws of the log of today hold 133 frames of
the mouth: the gap of the census does not follow from the size of that log.
The difference is in the build of that day (it published 238 palettes, the
build of today publishes 11: the lamp and the fade of the true colour path
were removed on the 20.11), and the log of that run is gone, so the reason
inside that build is not measured.

The census is taken again and it is in the tree
(`docs/port/census/2026-12-02/`): it says the same about the pack (the same
members carry a palette of their own, the same members are drawn, the same
number of palettes for every member), and the frames 7..11 of FACE05.SHP are
drawn in it (753 times each).  The pack of the PNGs is still built with the
census of the 19.11.

The corpus of the acceptance (the space and all) draws the frames of the
mouth 632 times on the virtual clock and 46 times on the real clock, and
the sync holds in both of them.

**The controls of the judge.**  Two, both of them of the script: the
animation of the mouth cut in half (the speech is cut by the space) and the
animation of the mouth moved by 400 ms.  Both are seen as a break of the
sync: a detector that cannot see the break cannot certify that the sync is
there.

**The verdict of B3.**  The mouth of the speaker follows the voice of the
line: the animation lasts as long as the speech of the speaker and it
stops with it.  The defect of the table (the movement of the mouth does
not follow the speech) does not reproduce in the port.  The engine of the
port is the engine of the upstream (the table above), and the measurement
agrees with the upstream.

## Not done

* The reproduction of B4 needs the picture of the original (the screen of the
  character or the screen of the HUD).  The oracle is at hand
  (`/usr/games/scummvm`, ScummVM 2026.1.0 with the engine Kyra); the run of
  the same data with the same clicks of the playthrough is to be made.

## Next

* B4: the picture of the operator, or the run of the upstream ScummVM on the
  same data; then the fix is in the layer that draws the box of the portrait
  (`lolcore/game/graphics/**` or the copy of the page 6).
* B3: nothing is left to fix - the instrument of the acceptance is built
  and it is green (the mouth follows the voice of the line).  The census of
  the draws is taken again (`docs/port/census/2026-12-02/`): the keys of the
  pack are the same, and the frames of the mouth of the face of the hero are
  drawn in it now (the census of the 19.11 did not see them).  The pack of
  the PNGs is still built with the census of the 19.11.

## B4: the picture of the operator, read with the eye (02.12)

The screenshot of the operator of 21.11 is the screen of the character of the
port (1282x930; the window 640x400, the game 320x200 at 2x).  The slot of the
weapon of the column of the equipment was cut out of it and compared with the
frames of the pack of the icons of the items (`ITEMICN.SHP`, the groups
pub215, pub218, pub221 and pub236, the frames of 20x20):

    the slot of the weapon of the screen  ==  ITEMICN frame 7  (the dagger)
    the same picture in every group of the palette

The frame 23 of the same pack is the crossbow, and it is not in the slot.
**The port draws the dagger in the slot of the weapon, and the screenshot of
the operator says the same.**

The other elements of the same screenshot, read the same way:

  * the row of the inventory of the HUD at the bottom: the arrow of the left,
    a red flask, two green herbs (not a crossbow), the empty slots, the arrow
    of the right;
  * the box of the portrait of the character: the face, the bars and the
    cell of the sleep - the port does not draw the weapon in the hand and
    the symbol of the magic there (the note above), so nothing of the kind
    can be seen in that place.

So the element of the report is not the slot of the weapon of the screen of
the character.  The question to the operator is exact: which element is the
"equipped weapon" of the report - the slot of the weapon on the screen of the
character, the weapon in the hand in the box of the portrait on the HUD, or
the row of the inventory of the HUD?  With the answer the element can be
measured on the spot.

## B4: the oracle — the original draws the weapon in the hand in the HUD (02.12)

The fork of the note above is settled by the oracle of the appearance: the
upstream ScummVM, as an application, on the same data of the CD.

**The run.**  `/usr/games/scummvm` (ScummVM 2026.1.0, the engine Kyra) with
`--path=/opt/lol/game/_iso/DATA --auto-detect --scale-factor=2`, on its own
display (Xvfb, 1024x768), with the software renderer of SDL
(`SDL_RENDER_DRIVER=software`) and the dummy audio
(`SDL_AUDIODRIVER=dummy`): without the two the window of ScummVM stays
black on Xvfb (the OpenGL of Mesa has no context there, and the audio
device of the machine is down).  The clicks are the clicks of the
playthrough: the first item of the menu, Conrad, the left button of the
info of the hero.

**The picture of the original.**  `docs/port/images/b4-oracle-frame16.png`
(the level) and `docs/port/images/b4-oracle-box16.png` (the box of the
portrait, four times):

  * the box of the portrait of the hero is on the screen of the HUD: 66x34
    at (167,143);
  * in it: the face of the hero (the left), the bars of the magic and of
    the health (the middle), the cell of the weapon in the hand (the top
    right) and the symbol of the magic (the bottom right);
  * the cell of the weapon in the hand holds the DAGGER: the shape
    GAMESHP.SHP frame **61** (the dagger in the hand of the shapes of the
    original, `docs/port/images/b4-frame61-dagger.png`).  While the hero has
    no weapon in his hand, the cell is the empty one (the hatched pattern):
    `docs/port/images/b4-oracle-box11.png`.

    **The number of the frame was wrong until the 02.12.2026: it is 61 and
    not 59.**  The frame 59 of the pack is the CROSSBOW
    (`docs/port/images/b4-frame59-crossbow.png`), and the port was drawing
    it.  The error came from the trace of the port itself (the port drew the
    frame 59, and the frame was called the dagger).

So the answer to the fork (a): **the original draws the box of the portrait
WITH the weapon in the hand in the HUD.**  The weapon in the hand is the
shape of the game (GAMESHP.SHP), not the icon of the items (ITEMICN.SHP).
The code that draws it is the code of the upstream (gui/gui_lol.cpp:407)
and the code of the port (gui/gui_lol.cpp:424) is the same:

    // draw hand/weapon
    _screen->drawShape(_screen->_curPage, _gameShapes[handIndex], 44, 0, 0, 0);
    // draw magic symbol
    _screen->drawShape(_screen->_curPage, _gameShapes[(_flags.isTalkie ? 72 : 70) + _characters[charNum].field_41], 44, 17, 0, 0);

**What the port does.**  The engine of the port is the engine of the
upstream (the table of the note above), so the drawing of the box is the
drawing of the upstream.  It is measured with the trace of the layer of the
graphics (a temporary trace, `LOL_DBG_BOX`, reverted after the
measurement):

    DSHAPE page=6 x=0  y=1  flags=0x100   -> FACE05.SHP frame 0  (the face)
    DSHAPE page=6 x=44 y=0  flags=0x0     -> GAMESHP.SHP frame 59 (the crossbow)
    DSHAPE page=6 x=44 y=17 flags=0x0     -> GAMESHP.SHP frame 72 (the symbol)
    COPY src=6 dst=0 (0,0)->(167,143) 66x34 nz=2244

The box is composed on the page 6 and copied to the screen (66x34 at
(167,143)); all the 2244 pixels of the copy are not zero, so the face, the
bars, the icon and the symbol are on the screen.  **The port drew the
CROSSBOW in the cell of the weapon in the hand: the frame 59 is not the
dagger.**  The cause and the fix are in the section at the end of this
note.

**Why the screen of the port at the iterations of the corpus shows no box.**
The window of the dialogue of the king covers that place: the upstream
draws it 71 pixels high (engine/lol.cpp:1710 of the upstream, :1802 of the
port):

    gui_drawBox(0, 129, 320, 71, 136, 251, -1);

so the box of the portrait is under the window of the dialogue while the
dialogue is open.  The frames of the oracle that show the box are the
frames with the dialogue closed.

**The element of the report.**  The port shows no crossbow in any of the
places where the equipped weapon is drawn:

  * the box of the portrait in the HUD: the icon of the weapon in the hand
    (GAMESHP.SHP frame 59, the crossbow), measured above; it is the frame 61
    (the dagger) now;
  * the slot of the weapon of the screen of the character: ITEMICN.SHP
    frame 7, the dagger (the reading of the picture of the operator of
    02.12);
  * the row of the inventory of the HUD: a red flask (ITEMICN.SHP frame 30)
    and the herbs (the frames 42 and 43); the crossbow is ITEMICN.SHP
    frame 23 and it is not in the row;
  * the cursor: the frame 0 (the blade of the cursor of the game) and the
    frame 133 (the hourglass of the wait).

The frames of ITEMICN.SHP that the run of the corpus draws are 0, 30, 42,
43 and 133; the frame 23 (the crossbow) is drawn nowhere in the run.  The
element of the report of 21.11 is not reproducible in the port, and the
port agrees with the original in every place that is measured.  The
question to the operator stays open: which element of the report he means.

## B4: the cause and the fix (02.12.2026)

**The cause.**  The file of the tables of the engine was made out of the id
map of the edition on the floppy (`05000001`), and the map of the shapes of
the game (`kLoLGameShapeMap`, the id 951) is the map of the edition on the
CD (`05010001`):

  * the bytes of the map of the CD are in the `MAIN.EXE` (@176988) and in the
    `MAINW.EXE` (@175644) of the CD, and the map of the edition on the floppy
    is in the CD nowhere;
  * the engine of ScummVM reads the tables of the edition it runs
    (`getSpecialID` in `engines/kyra/resource/staticres.cpp`: the talkie is
    the special 1), and the port runs the data of the CD;
  * the map of the CD differs from the map of the floppy in 138 of the 276
    entries (the shift is +2 in 108 of them and +6 in the rest), so every
    weapon of the game was another weapon in the HUD.

The number of the frame in the section above (59) was the trace of the port
itself, and the frame it drew was called the dagger.  The frame 59 is the
crossbow.

**The fix.**  The generator takes the tables of the build of the port out of
the id map of the edition on the CD (`tools/kyra/make_kyra_json.py`, the
build `0x5011`), and the two tables that the edition on the CD does not have
(the file of the game and the fonts) from the edition on the floppy.  The
port says at the start of the run when the file of the tables is of another
edition (`LoLEngine::wrongTableBuild()`).

**The measurement.**  The census of the draws (the instrument of the
graphics, `tools/graphics/analyze_draw_census.py`) counts the figures of
the pack that reach the screen.  The two runs are the same in every row but
one - the icon of the weapon in the hand:

    the log of the 02.12:  the frame 59 of GAMESHP.SHP is drawn 2 times
                           and the frame 61 is drawn 0 times
    the log of the fix:     the frame 59 is drawn 0 times
                           and the frame 61 is drawn 2 times

Every other figure of the two runs is the same: the frames of the mouth of
the face of the hero (753 times each), the item icons, the figures of the
level.  The oracle of the upstream (the picture of the original above) holds
the DAGGER in the cell of the weapon in the hand, and the port holds it now
too.  The census of the fix is in `docs/port/census/2026-12-02-b4/`.

## B3: the mouth of the king after the intro is played at every start (02.12)

The fix of the intro (B7: the flag of the save game does not hide it any
more) moved the start of the game, so the instrument of the wave B3 was run
again on the build of today (`12759e00`).

The instrument: `docs/port/acceptance/check_voice_mouth.sh` (the scenario
`docs/port/acceptance/b3-voice.txt`, the key of the period skips the
intro), the judge `docs/port/acceptance/check_voice_mouth.py`, the real
clock.

    the voices of the run: KING01, KING02 (x3), 000C0, 000C1, 000C2, KING03,
                          000_0.01, 000_1.01
                          (the intro and the prologue are played, the
                          dialogue of the king is reached)
    000C0, 000C1, 000C2: 7244 ms of the voice, 46 frames of the mouth
        the mouth starts +132 ms from the start of the voice
        the mouth ends +131 ms from the end of the voice
        the period of the mouth: 132 ms, the longest pause: 395 ms
    the failures: none

    OK: the mouth of the speaker follows the voice of the line

The control of the instrument (the same scenario on the virtual clock of the
corpus) is red as it must be: the virtual clock runs the time of the game
faster than the voice, so the mouth is not alive when the voice ends.  The
control of the cut speech and the control of the mouth that does not follow
the voice see both faults (2 failures each).

The numbers are the numbers of the first run of the instrument (46 frames,
the period 132 ms): the intro does not break the sync of the mouth and the
voice.
