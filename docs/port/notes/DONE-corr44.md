# DONE-corr44: the lamp of the scene and the six screens of the corpus

The note of corr44 is the one of the frames of the fade of the lamp. The arbiter asked for
two things: which moment of each of the six scenes falls into the fade of the lamp (by the
FADEIN of the true colour path, the flag `lamp 1`), and whether the 59402 pixels of the frame
7586 are the price of the decision of the operator of the 17.11 22:00 ("the lamp is a no-op
for the frame") or a defect.

## The numbers of the six scenes (the build of the wave, both paths of the same build)

The true colour path (the pack of the PNGs) against the corpus, and the 8 bit path of the same
build against the corpus:

| the scene | the moment of the shot | the true colour path | the 8 bit path (the control) | the digest (both) |
|---|---|---|---|---|
| chargen | the iteration 15000 | 0 px | 0 px | `5a4ca782056fab7a` |
| keep | the iteration 25500 | 0 px | 0 px | `d49c6cc219cdc40e` |
| base25000 | the iteration 25000 | 0 px | 0 px | `4a625cd15cc2b14f` |
| sw2_30000 | the iteration 30000 | 0 px | 0 px | `cdc6b8fe1da13c88` |
| scene3 | the frame 7596 | 0 px | 0 px | `a45cc1f4ed356366` |
| scene3b | the frame 7586 | 0 px | 0 px | `0ec37155c708cd9a` |

The arbiter's own check (`docs/port/acceptance/check_w9_integration.py`): 6 pairs, 384000
pixels, 0 differences, the shift control 172004 differing pixels, `PROBLEMS: 0`, `ALL PASSED`.

The 59402 pixels are NOT in these numbers: they are the state BEFORE the fix of the ramp
(the commit `8f55105d`, merged by the arbiter as `9e83cece`). The number of the arbiter (the
14 colours against the 92 of the corpus) is that old state. The numbers measured now, from the
screens of the sweep of corr44 (the true colour path before the fix) and of the run of the wave
now, at the frame 7586:

| the frame 7586 | the pixels that differ from the corpus | the colours |
|---|---|---|
| the true colour path BEFORE the fix (`8f55105d`) | 59402 | 14 |
| the true colour path AFTER the fix | 0 | 92 |
| the corpus (the 8 bit path) | 0 | 92 |

Of the 59402 pixels of the old frame, 53469 were the colour (3,3,3).

## The moments that fall into the fade of the lamp

The fade of the lamp is the same moment of the game in all the six scenes: the FADEIN of the
true colour path with the flag `lamp 1` is the **seq 7**, the screen `f59c39c5` and the target
`3c958c74`, the delay 5. It starts at the frame 7582 and its publications (215..218, and 219 in
the runs that go on) are at the frames **7583..7587**, at the iteration 25424.

The 8 bit path has no flag of its own (`lamp 0`): the fade itself is the same - the same screen,
the same target, the same delay, the same publications (the digests of the published palettes
of the two paths are equal one by one).

Which moment of each scene falls into that window:

| the scene | the moment of the shot | inside the fade of the lamp (7583..7587) |
|---|---|---|
| chargen | the iteration 15000, the frame 76 at the latest | no |
| keep | the iteration 25500, the frame 7614 at the earliest | no |
| base25000 | the iteration 25000, the frame 7110 at the latest | no |
| sw2_30000 | the iteration 30000, the frame 7663 | no |
| scene3 | the frame 7596 | no (the fade is over at 7587) |
| scene3b | the frame 7586 | **yes** |

So one scene of the six - the scene3b - has its screen inside the fade of the lamp, and it is
0 pixels against the corpus, with the 92 colours of the corpus.

The paths agree at every frame of the fade, and not only at the frame of the shot (the true
colour path and the 8 bit path of the same build, the frame limit is the frame of the column):

| the frame | the true colour path | the 8 bit path | the pixels that differ |
|---|---|---|---|
| 7583 | `295b821d897c3c0e` | `295b821d897c3c0e` | 0 |
| 7584 | `295b821d897c3c0e` | `295b821d897c3c0e` | 0 |
| 7585 | `b1d2ef4a7b5cdff0` | `b1d2ef4a7b5cdff0` | 0 |
| 7586 | `0ec37155c708cd9a` | `0ec37155c708cd9a` | 0 |
| 7587 | `6101058a7dc5d76c` | `6101058a7dc5d76c` | 0 |

The fade of the lamp is a fade to black and back: at the frames 7583 and 7584 the frame of the
two paths is the black screen (1 colour, the mean 0.0), at 7585 the mean is 43.2 with 50
colours, at 7586 the mean is 60.8 with 90 colours, at 7587 the mean is 64.6 with 104 colours.
The two paths are the same screen at every one of those frames.

## The 59402 pixels were a defect, and they are not the price of the decision

The decision of the operator of the 17.11 22:00 is in the port and it is not in dispute: the
lamp keeps its rhythm (the fade of the palette happens, the publications are the ones of the
corpus, 226 = 226 at the limit 7596) and the frame is not darkened by the multiplier of the
lamp (the frame is composed with the palette of the scene, not with the dimmed copy of it -
`LoLEngine::setPaletteBrightness`, lolcore/game/engine/lol.cpp:1859, and
`Screen::composeTrueColour`, lolcore/game/graphics/screen.cpp:1021).

The 59402 pixels were a defect of the ramp, and the proof is that every pixel of that frame
follows the wrong formula: all the 64000 pixels of the true colour frame at 7586 were the
truncation to 8 bits of the expansion of the corpus to 6 bits (`trunc8(to6(corpus))`), and not
one pixel was different from it. The ramp of the lamp (`Screen::rampLampPalette`,
lolcore/game/graphics/screen.cpp:1806) narrowed the value to 8 bits BEFORE the
division (`(uint8)(v * 0xFF) / 0x3F` instead of `(uint8)((v * 0xFF) / 0x3F)`), so the value 63
became 193 / 63 = 3 and the whole frame was (3,3,3). The fix is the commit `8f55105d`
(`fix(port): the ramp of the lamp is not narrowed before the division`), and after it the frame
at 7586 is the screen of the corpus byte for byte.

So the lamp costs nothing against the corpus, and the criterion of the wave stays "0 pixels
against the corpus" for every scene, the moments of the lamp included. There is no need for a
separate reference of the 8 bit path with the lamp switched off: the corpus IS the 8 bit path
of the build, with the lamp as it is, and it is the frame of the game at those moments.

## Is there a flag to switch the lamp off in the 8 bit path?

No. The whole list of the options of `lolcore` (host/linux/lol_main.cpp:8) is: `--path`,
`--lang`, `--quit-frames`, `--quit-iterations`, `--key`, `--screenshot`,
`--screenshot-iteration`, `--dump-palette`, `--input`, `--dump-progress`, `--virtual-clock`,
`--interactive`, `--dump-audio`, `--trace-input`, `--window`. There is nothing about the lamp.

The lamp comes from the game itself: `_lampEffect` and `_lampOilStatus`
(lolcore/game/engine/lol.cpp:169) are set by the script of the lamp oil of the game, and the
level reaches the palette through `generateBrightnessPalette(srcPal, dst, brightness,
modifier)` (lolcore/game/engine/lol.cpp:1892), where the modifier is the effect of the lamp.

The minimal way to get a reference of the 8 bit path with the lamp as a no-op, if it were ever
needed: the level of the lamp is forced to 0 (`modifier = 0` in
`LoLEngine::setPaletteBrightness`, one line of the engine, and the option in the host). But
that reference would not be the corpus and would break the criterion of corr43 (the trajectory
of the publications must be the one of the corpus, 226 = 226): the publications of the 8 bit
path would no longer be the ones of the game. The reference of the wave stays the corpus.

## Gate

The six scenes of the acceptance are the screen of the corpus: 0 pixels on the six of them, in
the true colour path and in the 8 bit path of the same build, and the check of the arbiter says
`PROBLEMS: 0` and `ALL PASSED`. The frame of the lamp (the seq 7, the frames 7583..7587) is
inside the screen of the scene3b, and the two paths are the same screen at every one of its
frames.

## Not done

* `DONE-corr44.md` was not written before: the wave of the hang (corr45) came first, and the
  numbers of the six scenes were not known then. The numbers of this note are the ones of the
  wave of the hang, with the recipe of the iteration and the fix of the copy of a region.
* The raw writes of the pages of the scene (lolcore/game/graphics/screen_lol.cpp) do not clear
  the mask of the figures of the pack of the page they write. It is not measured whether any
  other scene of the wave is touched by it: the six scenes of the acceptance are 0 pixels.

## Next

* The wave W9-INTEGRATION can be accepted.
