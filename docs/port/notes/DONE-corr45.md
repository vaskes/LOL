# DONE corr45: the long runs of the acceptance do not finish

The wave corr45: the four long scenes of the acceptance of the wave
W9-INTEGRATION (chargen, keep, base25000, sw2_30000) do not leave a
screen.  This note is the analysis of the stall.  The fix of the recipe of
the acceptance is the second commit of the wave.

The layers: the engine of the game (lolcore/game/**), the tools of the
report (tools/**) and this note.

## Step

The stall of the long runs, measured:

* the reproduction of the stall on the binary of the wave (the commit
  `9e83cece`, the merge of the fix of the ramp of the lamp);
* the bisect over the window of the regression that the arbiter named
  (`782d3b33`, `059d748c`, `8f55105d`) and over the commit before it;
* the place where the counter of the frames stops, and the state of the
  game in that place;
* the recipe of the screens of the corpus, and the run of the corpus
  itself.

## Done

The reproduction of the stall (the binary of the wave, the path of 8 bits,
no pack), the command of the arbiter:

    timeout 120 ./build/bin/lolcore --path=/workspace/lol --lang=en \
      --virtual-clock --input=docs/port/playthrough/level1.txt \
      --quit-frames=8000

    the exit code: 124 (the timeout)
    the screen: none
    the publications of the palette: 237

The same with the pack of the PNGs (the true colour path): the exit code
124, no screen, 237 publications.  The stall is the same in the two paths.

The bisect over the window of the regression (four worktrees, four
builds, the same command, the limit of the frames 8000):

    the commit                    the run   the screen   the publications
    8e9da40e (the base)             124       none                   237
    782d3b33                       124       none                   237
    059d748c                       124       none                   237
    8f55105d                       124       none                   237

The stall is NOT a regression: the commit BEFORE the window stalls in the
same way, with the same number of publications.  The three commits of the
window of the regression are not the cause of it.

The place where the counter of the frames stops.  The trace of the run
(`--trace-input`, the limit of the frames 8000):

    the last presentations: frames 7658, 7659, 7660, 7661, 7662, 7663
    the last log line: iteration 3306983 frame 7664 cmd_continueLoop
    the last input of the script: iteration 24900 frame 7110 (the key 32)

The counter of the frames stands at 7663/7664 while the counter of the
iterations goes on to 3306983: the game is alive and asks for input every
iteration, but it does not draw anything, so no frame is presented.

The boundary of the stall, measured by the limit of the frames:

    the limit 7664: the exit code 0, the screen is there
    the limit 7665: the exit code 124, no screen

So the counter of the frames of the host never goes past 7664 in this
playthrough.

The corpus of the wave stops in the same place.  The run of the corpus of
the wave W9 (`/workspace/w7b/run/w9/run2.log`, the 16.11, before the
window):

    the last presentation: frames=7663
    the last log line: iteration 10479706 frame 7664 cmd_continueLoop
    the last input of the script: iteration 24900 frame 7110 (the key 32)

The same frame, the same iteration of the last input, the same command at
the end.  The corpus of the wave never reached the frame 25000 either.

The reason of the stall, in the code.  The counter of the frames of the
host moves in ONE place only:

* `host/linux/lol_host_linux.cpp:146` - `++_frames` in `LinuxHost::updateScreen()`.
  The host counts the frames it is given, not the iterations of the game.

The host is given a frame only when the screen of the game is presented:

* `lolcore/game/graphics/screen.cpp:1152` - `needRealUpdate` is
  `_forceFullUpdate || !_dirtyRects.empty() || _paletteChanged`;
* `lolcore/game/graphics/screen.cpp:1171-1172` - `if (needRealUpdate)
  updateBackendScreen(true)`, and that is the call that reaches
  `LinuxHost::updateScreen()`.

So the counter of the frames stands still exactly when the game does not
draw: no dirty rectangle and no change of the palette.

The place of the game where it does not draw is the wait for the player:

* `lolcore/game/engine/lol.cpp:1675` - `initSceneWindowDialogue()`, the
  dialogue of the scene window.  The trace shows it at the iteration
  25447, the frame 7614, and the frames stop there;
* `lolcore/game/engine/kyra_rpg.cpp:295` - `processDialogue()` waits for
  the input of the player: `checkInput(0, false)` at the line 310 reads
  the input and finds none, and the line 360 `screen()->updateScreen()`
  asks for the screen of the game - but the game has drawn nothing new,
  so the dirty rectangles are empty and no frame is presented.

The script of the playthrough has no key for that dialogue.  The last
event of `docs/port/playthrough/level1.txt` is the key 32 of the
iteration 24900 (the space that stops the speech).  The dialogue of the
scene window opens AFTER it (the iteration 25447) and waits for a key
that the script never sends.

The recipe of the screens of the corpus.  The screens of the corpus of the
long scenes are NOT the screens of the frame limit: they are the screens
of the ITERATION limit.

* `w7b/run/ab_base.sh:22-23` - the screen of the base25000 of the corpus
  was made with `--quit-frames=25100 --screenshot-iteration=25000`, and
  the run of the corpus ENDED WITH THE TIMEOUT (`w7b/run/ab_base_status.txt`:
  "the run of the base: 124").  The screen of the corpus was written at
  the iteration 25000, before the timeout.
* the screen of the corpus of the sw2 (`w7b/run/sw2_30000.png`) is the
  screen of the iteration 30000, the same way.

The reproduction of the screens of the corpus with the recipe of the
iteration, the binary of the wave, the true colour path:

    the scene        the recipe                     the screen
    base25000   --screenshot-iteration=25000   4a625cd15cc2b14f88ff
    sw2_30000   --screenshot-iteration=30000   131d915046e82080

and against the corpus, with the independent script of the arbiter
(`docs/port/acceptance/check_w9_integration.py`):

    the scene        the screen of the corpus      the differing pixels
    base25000   4a625cd15cc2b14f88ff                       0
    sw2_30000   cdc6b8fe1da13c889e11                    1364

The base25000 of the true colour path is BYTE FOR BYTE the screen of the
corpus (4a625cd15cc2b14f88ff) - the same digest as the screen of the
corpus and as the screen of the old path of the wave W9
(`w9run/w9int/old/base25000.bmp`).  The scene is not broken: the recipe
of the acceptance was wrong.

The control of the zero of the base25000: the screen moved by one pixel
to the right differs in 32850 pixels, so the zero is not vacuous.  The
distinct colours of the screen: 118.

The sw2 of the old path with the same recipe: the digest of the screen is
cdc6b8fe1da13c889e11, the same as the screen of the corpus, 0 differing
pixels.  So the recipe of the sw2 is the recipe of the corpus, and the
1364 pixels are the difference of the true colour path in that moment.

The difference of the sw2, measured: 1364 pixels, in two rectangles:
x=12..73, y=132..166 and x=12..52, y=180..199.  The letters of the
dialogue are the same on the two sides; the BACKGROUND of the window is
black in the 8 bit path and it holds the colours of the scene in the
true colour path: of the pixels that differ, the new ones are the
entries 214, 224, 225, 226, 227 and 228 of the palette of the scene.

The cause of the difference of the sw2 is the COPY OF A REGION, and it is
in the copy of the mask of the figures of the pack
(Screen::copyTrueColour, lolcore/game/graphics/screen.cpp:828).

The mask is the truth of what the true colour path shows: the
composition prefers the mask over the page of 8 bit indices
(screen.cpp:1011).  The copy of a region takes the mask of the source,
and the mask of the source can be OLDER than the page of the source:
where the source holds a figure of the pack, the page of the source
holds the index of the colour of that figure (the draw of the figure
writes the index into the page as well).  When the page of the source
was written after the figure was drawn, the two do not agree, and the
mask of the source is stale.

The measurement of the staleness (the trace of the copies of the true
colour path of the sw2):

    the copy of the window of the scene, page 6 -> page 0:
      at (39,138) the mask of the source is 1, its index is 214 and the
        page of the source holds 1  -> the mask is stale
      at (40,138) the mask of the source is 1, its index is 214 and the
        page of the source holds 214 -> the mask is good

The 8 bit path has no such thing: it has one source of truth, the page
of the indices, and the copy of the indices is the copy of the whole
picture.  The copy follows that rule now: the mask of the destination is
the mask of the source only where the page of the source and the mask of
the source agree; where they do not, the mask is stale, the page is the
truth, and the mask of the destination is cleared.

The numbers (the sw2, the true colour path, the recipe of the iteration
of the corpus, --quit-frames=7664 --screenshot-iteration=30000):

    the sw2 against the corpus: 0 pixels (before the fix: 1364 pixels)

## Gate

The criterion of the wave is GREEN: the six scenes of the acceptance are
the screen of the corpus, 0 pixels different, the check of the arbiter
(docs/port/acceptance/check_w9_integration.py) says PROBLEMS: 0 and ALL
PASSED.

    the scene        the true colour path   the 8 bit path (the control)
    chargen                          0                     0
    keep                             0                     0
    base25000                        0                     0
    sw2_30000                        0                     0
    scene3                           0                     0
    scene3b                          0                     0

    the arbiter's own check: 6 pairs, 384000 pixels, 0 differences,
    the shift control 172004 differing pixels, PROBLEMS: 0, ALL PASSED

The stall is not a regression of the port: the commit before the window
stalls in the same way, and the corpus of the wave of the 16.11 stops at
the same frame 7663.

The digests of the screens of the six scenes (the true colour path and
the 8 bit path of the same build, the corpus is the same file):

    chargen     5a4ca782056fab7a    scene3     a45cc1f4ed356366
    keep        d49c6cc219cdc40e    scene3b    0ec37155c708cd9a
    base25000   4a625cd15cc2b14f    sw2_30000  cdc6b8fe1da13c88

The four commits of the wave:

    eb76250c  docs(port): the long runs of the acceptance stop at the
              frame 7664  (the analysis of the stall)
    63e58051  fix(port): the long scenes of the acceptance are asked by
              the iteration  (the recipe of the acceptance)
    f074eeda  fix(port): the copy of a region does not carry a stale
              figure of the pack  (the difference of the sw2)
    392b2fe2  docs(port): the wave W9-INTEGRATION is green on the six
              scenes of the corpus  (this note, with the numbers)

## Not done

* Push is not done: it is the business of the arbiter.
* The frame limit of the wave that the four long scenes ask for (25000 and
  30000) is not reachable at all in this playthrough: the counter of the
  frames of the host stops at 7664, in the corpus of the wave as well.  The
  counter of the frames is the parity with the oracle, and the oracle
  stops there too, so the limits of the frames of the wave are the limits
  of a playthrough that walks on (the scripts `level1-walk.txt` and
  `level1-walk-wall.txt`).  The recipe of the acceptance asks the four
  long scenes by their iteration, the way the corpus made them.
* The stale figure of the pack is fixed in the copy of a region.  The
  other writes into a page (the raw writes of the pages of the scene in
  screen_lol.cpp) do not clear the mask of the pack of the page they
  write: a figure of the pack that is covered by one of them stays in the
  mask.  It is not measured whether any other scene of the wave is
  touched by it: the six scenes of the acceptance are 0 pixels, and the
  check of the arbiter is green.

## Next

* The wave W9-INTEGRATION can be accepted: the six scenes are the screen
  of the corpus, the criterion is green.
* The raw writes of the pages of the scene (screen_lol.cpp:
  backupSceneWindow, restoreSceneWindow, clearGuiShapeMemory,
  smoothScrollHorizontalStep and the others) must clear the mask of the
  figures of the pack of the page they write, like fillRect and
  copyBlockToPage do.  The rule of the staleness of the mask is measured
  in this note: the mask of a figure must agree with the page of the
  indices of the figure.
