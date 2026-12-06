# DONE corr43: the analysis of the fade of the true colour path

The wave corr43: the fade of the true colour path is measured against the
8 bit path and against the corpus of the wave W9.  This note is the
analysis of the difference; the fix that follows is the second commit of
the wave.

The layers: the engine of the game (lolcore/game/**), the tools of the
report (tools/**) and this note.

## Step

The measurement of the true colour path at the frame limit 7596 against the
8 bit path and against the corpus of the wave W9 (`old/q7596.bmp`):

* the number of the publications of the palette of the two paths;
* the pixels of the screen of the true colour path against the corpus;
* the colours that are only in the screen of the true colour path and the
  colours that are only in the screen of the corpus;
* the causes in the code of the true colour path.

## Done

The number of the publications of the palette at the limit 7596:

    the path            the publications
    the 8 bit path             226
    the true colour path       224

The screen of the true colour path against the corpus of the wave W9
(`old/q7596.bmp`), pixel by pixel:

    the differing pixels of the screen: 14402 of 64000

The colours that are only in the screen of the true colour path, and the
colours that are only in the screen of the corpus:

    only in the new port                the pixels
    (170,133,32)                             241
    (170,105,89)                             228
    (170,170,170)                           185
    (32,40,170)                              147

    only in the corpus                    the pixels
    (12,0,0)                                1826
    (72,36,8)                                1032
    (0,0,20)                                  946
    (0,0,4)                                   856
    (48,0,0)                                  855

The colour (72,36,8) is an entry of the palette of the corpus at the
publication 221 and it is not an entry of the palette of the true colour
path at any publication.

The causes, all of them in `lolcore/game/graphics/screen.cpp`:

1. The background of the frame is dimmed twice.  The page of the indices is
   expanded with the palette of the screen (`_screenPalette8`), and that
   palette is ALREADY the ramped one: the ramp of the fade is made by
   `fadePalStep` (screen.cpp:1489), which publishes the palette of every
   step of the fade.  The expansion of the index is followed by a second
   application of the ramp of the frame (screen.cpp:869-877), so the
   background of the fade is darker than the background of the 8 bit path.
2. The ramp of the figures of the pack is not the ramp of the palette of the
   8 bit path.  `rampFigure` (screen.cpp:820-831) takes the offset of the
   fade as the target of the channel (`v6 = min(v6, offset6)`), while the
   palette of the 8 bit path moves every entry towards ITS OWN target and
   stops there; and the branch of `dir < 0` subtracts the offset, so it
   darkens where the palette of the 8 bit path brightens.
3. The publications of the palette are missing in the true colour path: the
   branch of the loop of the fade (screen.cpp:1500-1507) presents the frame
   and clears the flags of the update, and the palette is not published at
   every step of the fade.  Two publications are missing at the limit 7596
   (224 against 226).

## Gate

The criterion of the wave is red: the publications are 224 against 226, and
the screen of the true colour path differs from the corpus of the wave W9 in
14402 pixels.

## Not done

* The fix of the three causes is not in this commit: it is the second commit
  of the wave.
* The reason of the colours that are only in the corpus ((12,0,0), (72,36,8),
  (0,0,20), (0,0,4), (48,0,0) - all of them much darker than the colours of
  the new port) is not measured separately: the cause 1 (the background is
  dimmed twice) is the one that makes the background darker than the
  background of the corpus, and the cause 3 (the publications are missing)
  is the one that moves the frame of the two paths in the time.

## Next

* The background of the frame is expanded with the palette of the screen
  only: the second application of the ramp of the frame is removed.
* The colour of a figure of the pack is the entry of the RAMPED palette:
  the index of the figure is found by its RGB in the base palette of the
  scene, and the entry of the ramped palette of that index is the colour of
  the figure.
* The palette is published at every step of the fade in the true colour
  path, as the 8 bit path does.
