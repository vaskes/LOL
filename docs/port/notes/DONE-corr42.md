# DONE corr42: the integration of the pack of the true colour into the port

The wave W9-INTEGRATION: the port reads the pack of the PNGs and draws the
frames of the game on a 32 bit surface.  This note is the report of the wave
and the marker of its end.

## Step

The integration of the pack of the true colour into the port of the game:

* the path of the true colour is opened with the environment variable
  LOL_PACK_MANIFEST (the manifest of the pack).  Without it the port is the
  same as it was - the path of 8 bits;
* the figures of the pack are put on the frame of 32 bit of the port, and the
  page of 8 bit indices is expanded with the palette of the screen;
* the lamp of the true colour path does not darken the frame, and the fade of
  the frame is an additive ramp (the commit aa1a80b8).

The layers: the engine of the game (lolcore/game/**), the tools of the
report (tools/**) and this note.  The reader of the pack
(lolcore/data/lol_pack), the surface of the host (lolcore/host/**,
host/linux/**) and the scripts of the acceptance (docs/port/**) are the
layers of the arbiter and were not touched.

## Done

The engine of the true colour path:

* `Screen::openTrueColourPack` (screen.cpp) reads the manifest of the pack
  and asks the host for a 32 bit surface;
* the figures of the pack are found by the key of the palette of the scene
  (the key of the pack is the digest of the palette of the scene; the
  figures that carry their own palette have the key "own") and are decoded
  once and kept (the animation that is drawn again and again must not
  decode its picture again);
* the figure of the pack is drawn on the frame of 32 bit and the mask of the
  pixels that it covers is kept aside; the page of 8 bit indices is expanded
  with the palette of the screen - the expansion of the port, (v * 255) / 63
  - and the figures of the pack are put over it;
* the draws that the pack is not good for are drawn as they were: the figure
  of the pack is the shape under the table of colours of the shape itself,
  and the transparent pixels of the pack are the pixels of the index 0 of
  that table.  So the plot types of the shapes that match that rule are the
  only ones that are taken out of the pack (the type 4 and the type 5 with
  the table of colours of the shape itself, the type 1 for a shape that
  carries no table of colours), and the frames of the animations whose table
  of the transparency does not touch them (the plot function 4, and the plot
  function 5);
* the lamp of the true colour path does not darken the frame: the effect of
  the lamp is a uniform multiplier of the palette of the screen, and the
  model of the true colour is the palette of the scene.  The fade of the
  lamp keeps its rhythm all the same (the counter of the frames of the host
  must count the same moments in the two paths, or the same frame limit is
  not the same moment of the game);
* the fade of the frame is an additive ramp: every step of the fade moves
  every channel of the figure of the pack towards the end of the ramp by the
  step of the fade, and the ramp of the frame is not a multiplication of the
  frame.

The tools of the report (tools/graphics/):

* `compare_port_screens.py` - the frames of the pack that the report of the
  locator names, one by one, and the whole screen, with the control of the
  frames moved by one pixel to the right;
* `check_screen_palette.py` - every colour of the screen is an entry of the
  palette of the scene.

The pack of the PNGs (game/graphics/png/): the manifest names the offset of
the frame (the commit 09a8c44f), and the changes that survived the restart
of the station were committed before the work went on.

## Gate

The screen of the new port against the screen of the old port of the corpus
of the wave W9, pixel by pixel, the whole screen (the script of the arbiter
`docs/port/acceptance/check_w9_integration.py`, the pairs are given as
three arguments):

    the screen         the differing pixels    of
    chargen                   0                 64000
    keep                    579                 64000
    base25000                  0                 64000
    sw2_30000                  0                 64000
    scene3               14402                 64000
    scene3b              59402                 64000

    the differences: 74383 of 384000, the control of the screen moved by
    one pixel: 209525 differing pixels (not zero for any of the screens, so
    the zeros are not vacuous).

    The screens base25000 and sw2_30000 of the new port are the same file,
    byte for byte, as the screens of the corpus (the digests
    4a625cd15cc2b14f88ff and cdc6b8fe1da13c889e11).

The frames of the pack that the report of the locator names, one by one
(`tools/graphics/compare_port_screens.py`):

    the screen         the frames    the same    the differing pixels
    chargen                   7           7                         0
    keep                     18          15                       419
    base25000                 3           3                         0
    sw2_30000                9           9                         0
    scene3                   53          19                     26208
    scene3b                  21           0                      9547

    the frames: 111, the same: 53, the differing pixels of the frames:
    36174, the scenes: 6.  The control (the whole screen moved by one
    pixel): 31911, 26406, 32850, 27219, 31837 and 59202 differing pixels -
    not zero for any of the screens.

The corpus holds 111 located frames in 6 screens.

The control of the acceptance: the same run with the key of the pack forced
to a key that is not the key of the scene (`LOL_PACK_KEY`), so that the
figures of the pack are the figures of another scene.

    the screen   the key    the differing pixels against the normal run
    scene3      pub044                        620

(The chargen with the key pub065 gives 0 differing pixels: the members of
the chargen are not in the pack under that key, so the run falls back to the
8 bit path - the control says nothing there.)

The regression of the static tables:

    sh docs/port/acceptance/check_kyra_json.sh port/data/static-data-v2.json \
        port/data/static-data-v2.json.sha256 port/data/kyra.dat
    OK: the static tables of the engine are JSON, they are readable and they match the archive
    REGRESSION_RC=0

The build of the engine: `make -f lolcore/Makefile all` - `violations: 0`.

The build with the sanitizer of the address, run on the true colour path at
the limits 7586 and 7596: no error of the sanitizer of the address (0
reports).  The sanitizer of the leaks reports 2029 bytes in 26 allocations,
and none of them is in the true colour path (0 mentions of screen.cpp in the
report of the leaks; the allocation of the input script of the host,
host/linux/lol_host_linux.cpp:203, is one of them).

The old port at the same frame limit gives the same screen twice (0
differing pixels), so the old path is not a race: the difference of the two
paths is systematic.

## Not done

* The screens of the moments of a change of the scene do not match: the
  difference is the moment of the game, not the picture.  The sequences of
  the publications of the palette and of the draws of the two paths are the
  same (the census of the draws and the digest of every palette published
  are the same, 1228 lines each in the scene3), and the counter of the
  frames of the host is the same (7587 at the limit 7586 in the two paths),
  but the screen of the new port is the one of the old port a few frames
  later or earlier: at the limit 7586 the new port shows the picture of the
  old port of the limit 7584, and at the limit 7596 the picture of the limit
  7600 - the shift grows with the game.
  The cause of the shift is measured (the census of the fades and the
  trace of the presentations): the fade of the lamp of the true colour path
  does not move the palette of the screen (the lamp is a no-op), so every
  lamp event runs the whole ramp of the fade again, while the fade of the 8
  bit path moves the palette of the screen to the darkened one and the next
  lamp event is then a single step.  The new path therefore presents more
  frames than the old one for the same work of the game, and the same frame
  limit is a later moment.
  The trace of the two paths (the frame of the host at every publication of
  the palette) gives the numbers: the publications are 237 in the old path
  and 232 in the new one (the fade of the lamp does not publish), and the
  first publication whose frame differs is the 214 - the change of the level -
  where the old path is at the frame 7583 and the new one at the frame 7585.
  The new path has done two frames more of the game before the change of the
  level, so at the same frame limit it is two frames behind in the game.
  The second divergence is in the change of the level itself: between the
  publications 218 and 219 the old path presents five frames and the new
  path one.
  The variant that keeps the rhythm (the fade of the lamp moves the palette
  and the frame is composed with the palette of the scene) was measured
  too: the screen of the scene3 then differs in 53152 pixels instead of
  14402, because the ramp of the figures of the pack is not the ramp of the
  palette of the 8 bit path.  The variant that writes less is the one that
  is committed; the ramp of the figures of the pack is the thing to make
  equal to the ramp of the palette of the 8 bit path first.
* The frames of the pack are not used for every draw: the pack is the shape
  under the table of colours of the shape itself, and the port draws the
  shapes with the plot type 4 (the table of colours, and every pixel of the
  shape is written) - the transparent pixels of the pack and the pixels of
  the index 0 of the port are not the same pixels, so the shapes of the
  plot type 4 are drawn as they were.  The census of the draws of the run:
  13 draws out of the pack in the scene3, 2 in the keep, 2 in the chargen.
* The ramp of the fade of the figures of the pack is the ramp of the
  contract (an additive one): every channel moves towards the end of the
  ramp by the step of the fade.  The ramp of the palette of the 8 bit path
  stops at the target of every entry, and the difference of the two ramps is
  not measured.
* The screens of the moments of a fade are not the same in every run of the
  true colour path, and the old path is stable: three runs of the old path
  at the limit 7596 give the same file (a45cc1f4ed356366, the screen of the
  corpus), and three runs of the true colour path give three different files
  (23844a1fcd238c89, be70b8afc20a30aa, d5dfb0ab0dbdade6).  At the limit 7586
  the true colour path is stable (295b821d897c3c0e in three runs).  The
  numbers of the three screens of the report are the numbers of one run, and
  they are the numbers of the moment of that run.
  The numbers of the report are the same in the runs all the same: the
  screens of the three moments differ from the corpus in 579, 14402 and
  59402 pixels in the runs that were measured, although the bytes of the
  files of the screens are not the same (the run of the report and the run
  that left the screens in /workspace/w9run/w9int/new/ give the same counts
  on different files; the screen of the scene3 was measured on four files -
  d5dfb0ab0dbdade6, 23844a1fcd238c89, be70b8afc20a30aa and 699a286c2d0ea14b
  - and the count is 14402 on every one of them).
  The variance is not in the timing: the trace of the two paths (the frame
  of the host at every publication) is the same in two runs, the frame of
  every publication is the same.  The variance is in the colours: two runs
  of the true colour path at the limit 7596 differ in 2115 pixels, and the
  pairs of the colours are the same pixels with one or two channels moved
  (the red by 24 and 16, the blue by 32) - the ramp of the fade of the
  figures of the pack is not the same in the two runs.  The cause of that
  is not isolated.
* The title screen of the new port and of the old port (the limit of 200
  frames) differ in 1402 pixels: the title screen has an animation of its
  own, so the same frame limit is not the same moment of the game here
  either.  The port is not broken: both paths end with the code 0 and the
  title screen is on the surface (105 distinct colours).
* The pack of the PNGs has the figures of 7 screens of the corpus; the
  figures of the other screens are not in the pack and are drawn as they
  were.
* The speed of the true colour path against the speed of the 8 bit path is
  not measured: the machine was busy with six runs of the acceptance at the
  time, and the runs of the two paths were not comparable.  The slowness of
  the run itself is not from the true colour path: the 8 bit path is slow in
  the same place (the frames 7590 to 7700 do not finish in 300 seconds in
  the 8 bit path either, and in the true colour path the frames up to 7590
  take a second).
* The 8 bit path of the port dies at the frame limit 7580 (a segmentation
  fault, in two runs of two) - and it dies there in the code of the wave W9
  as well: the code of the commit 5f2e8721 (the code before the true colour
  path) was built and run at the limit 7580 and it dies in the same way, in
  two runs of two.  The crash is therefore not from the true colour path.
  The true colour path does not die there.

## Next

* The ramp of the figures of the pack is to be made the ramp of the palette
  of the 8 bit path (every entry stops at its own target), so that the
  figures of the pack are the same in a fade.
* Then the fade of the lamp is to move the palette of the screen (the
  rhythm of the 8 bit path) while the frame keeps the palette of the scene:
  the shift of the moment goes away, and the same frame limit is the same
  moment of the game again.
* The variance of the screens of the moments of a fade in the true colour
  path is to be found: the old path is stable in three runs and the true
  colour path is not, so the source is in the true colour path and not in
  the clock of the game (the virtual clock is the same in the two paths).
