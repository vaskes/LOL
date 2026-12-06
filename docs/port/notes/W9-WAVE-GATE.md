# W9: the gate of the wave on the iterations

**Mavis, 20.11.2026.** The gate of the wave is rewritten: the scenes are
iterations of the engine, not frame limits, and the gate checks its own
subject.

## Why the frame limits had to go

The game does not draw while it waits for the player: the counter of the
frames stands still and the counter of the iterations goes on
(`host/linux/lol_host_linux.cpp`: `++_iterations` in the branch "the engine
asked for input and there was nothing").  A frame limit is therefore a
number of pictures and not a moment of the game, and it moves with every
change of the timing of the engine.

The commit of the voice (`b314bcf3`) changed the timing: the level 1 shows
**2382** pictures now, the corpus of 18.11 was taken from a build that
showed **7663**.  The three scenes of the corpus that were frame limits
(7586, 7596, 7600) became unreachable, so the gate of the wave could not
run at all.  The iteration is the moment of the game: the same script gives
the same picture at the same iteration, in every build.

**The pictures did not change — the counter did.**  The executor found it
with his bisect and I have measured it: the moments of the corpus that are
given by an iteration are **the same bytes** in the build of today (the
table of the hashes below).  So the corpus is still an oracle for those
moments; only the moments that were given by a frame limit are lost, and
they have to be taken again by their iteration.

| the moment of the corpus | the iteration | the hash of the screen of 18.11 | the screen of today |
| --- | --- | --- | --- |
| chargen | 15000 | `5a4ca782056fab7a` | `5a4ca782056fab7a` |
| base25000 | 25100 | `4a625cd15cc2b14f` | `4a625cd15cc2b14f` |
| keep | 25500 | `d49c6cc219cdc40e` | `d49c6cc219cdc40e` |

## The measurement (the build of 20.11, 4cc4550e, the true colour path)

Every run: `--trace-input --quit-iterations=N --screenshot-iteration=N`,
the number of the pictures is the number of the lines `present:` of the
trace.

```
iteration  200 -> frame   28    the title screen
iteration 12100 -> frame   99    inside the fade seq 2
iteration 15000 -> frame  533    the choice of the hero    (a moment of the corpus)
iteration 18500 -> frame 1029    the info of the hero
iteration 25100 -> frame 2013    the dialogue of the level  (a moment of the corpus)
iteration 25350 -> frame 2253    inside the fade seq 3
iteration 25500 -> frame 2380    the dialogue of the level  (a moment of the corpus)
iteration 25600 -> frame 2382    the last picture of the level
```

The trace of the input gives the moments of the script exactly:

```
iteration     0 -> frame    3    the click on the title
iteration 12000 -> frame   27    the click on the menu
iteration 18000 -> frame  961    the click on the hero
iteration 24000 -> frame 1714    the click on the accept
iteration 24900 -> frame 1829    the space (the speech stops)
```

The pictures stop at 2382: after the space the game waits for the player
and draws nothing more, and the script of the level 1 has nothing left to
give it.

The windows of the fades (the range of the pictures between the first step
and the last one of the fade):

```
seq 0: frames    3..25     seq 1: frames   35..99     seq 2: frames  102..124
seq 3: frames 2235..2299   seq 4: frames 2304..2310   seq 5: frames 2313..2323
seq 6: frames 2324..2334
```

**A correction of the method of the bisect.**  The frame of an iteration
cannot be taken from the last journal line before it: the journal is rare,
and the frame of the iteration is not the frame of that line.  Measured:
the iteration 15000 is the frame **533** (not 26) and the iteration 25000
is the frame **1913** (not 26).  The bisect itself (the regression is in
`b314bcf3`, not in the fade `7ff06660`) does not depend on that.

## The gate

`docs/port/acceptance/accept_wave.sh` runs the seven scenes in the two
paths of the SAME build (the new path with the pack of the PNGs, the old
path without it) and `docs/port/acceptance/check_w9_wave.py` checks them:

1. **FRESHNESS** — the screen of every scene is removed before the run.
2. **THE SUBJECT** — the seven screens must be different from each other;
   the two paths must show the same number of pictures at the same iteration
   and must ask for the same fades.  A criterion that has no subject is red,
   not green.
3. **THE ZERO** — outside a fade the two paths must be the same picture,
   pixel by pixel.
4. **THE FADE** — inside a fade the two paths MUST differ: the fade of the
   true colour path is a dissolve of the pixels, the fade of 1994 is a ramp
   of the palette, and the operator has ordered the first one.
5. **THE CONTROL** — the screen moved by one pixel to the right must differ
   from the screen itself.
6. **THE CORPUS** — where the corpus of 18.11 has a moment, the new path
   must be the same picture as that moment.

## The result (the build 4cc4550e, 20.11 19:20 UTC)

```
scene       iter     frames pixels diff      control   the fade
title       200      28     64000  0         27327     outside
chargen     15000    533    64000  0         31911     outside
heroinfo    18500    1029   64000  0         33144     outside
base25000   25100    2013   64000  0         32850     outside
fade        25350    2253   64000  62726     62704     in the fade 3
keep        25500    2380   64000  0         26280     outside
tail        25600    2382   64000  0         27219     outside

=== the corpus of 18.11
  chargen     the corpus chargen.bmp: 0 different pixels (the same bytes)
  base25000   the corpus shot_base_25000.png: 0 different pixels (the same bytes)
  keep        the corpus keep.bmp: 0 different pixels (the same bytes)

the scenes      : 7
the pixels      : 448000
the differences : 62726
the control     : 241435 differing pixels
the corpus      : 3 checked, 0 without an oracle
PROBLEMS: 0 — ALL PASSED
```

Six scenes outside the fades: **0 different pixels**, and the three moments
of the corpus are the same bytes.  The scene inside the fade: 62726
different pixels — that is the designed difference of the two mechanisms of
the fade, and the control of the shift (62704) says that the comparison
sees it.  The fade itself is checked in detail by `check_fade_pixel.py` (the
dissolve is a lerp of the ends, the worst deviation 0.95 at the tolerance 2)
and its negative control by `check_fade_ramp.py` (the ramp of 1994 is 60.5
away from the lerp).

The runs of the gate are cheap: 14 runs, 0..1 s each.

## The counter of the frames is not a clock

Measured on 20.11, the same source shows a different number of pictures in
different environments:

```
the host (the sound device is there)          2382 pictures
the container of the executor (no sound card)  2431 pictures
```

The same binary (the executor's, 18498456 bytes) shows the same 2382 in my
tree ⇒ the difference is the environment, not the build.  The container has
no `/dev/snd` and no `/dev/dsp`: the voice of the intro takes another way
there, the game fades three times more in the beginning and the pictures
come 49 later.

The pictures themselves do not depend on the environment: the seven scenes
of the gate have the same hashes in both environments, and the three moments
of the corpus are the same bytes in both.  **The iteration is the clock of
the game, the counter of the frames is not**: the number of the frames
depends on how long the voice lasts, and the voice depends on the sound
card.

The gate, run in the environment of the executor, is green as well:

```
scene       iter     frames pixels diff      control   the fade
title       200      77     64000  0         27434     outside
chargen     15000    582    64000  0         31911     outside
heroinfo    18500    1078   64000  0         33144     outside
base25000   25100    2062   64000  0         32850     outside
fade        25350    2302   64000  62726     62704     in the fade 6
keep        25500    2429   64000  0         26280     outside
tail        25600    2431   64000  0         27219     outside

the corpus      : 3 checked, 0 without an oracle
PROBLEMS: 0 — ALL PASSED
```

The counter of the frames of the scenes of the gate is therefore given for
the host only; in another environment it is 49 higher and the fades are
numbered one more (the fade of the scene `fade` is the seq 6 there and the
seq 3 here).

## The regression of the voice (the numbers of the bisect)

The bisect of the executor, in the container (the number of the pictures of
the level 1):

```
a  8f55105d  7663 pictures   the scene3b fix
b  9f16d3ff  7663 pictures   the lamp removed
c  b314bcf3  2431 pictures   the voice
d  7ff06660  2431 pictures   the fade of the true colour path
e  560f874c  7663 pictures   the music of the pack
```

⇒ the regression of the −5232 pictures is in the commit of the voice
(`b314bcf3`), not in the lamp and not in the fade.  The pictures of the
moments of the corpus did not change (the table of the hashes above), so
what the commit of the voice changed is the timing of the game, not its
pictures.


## What is left of the wave

The three moments of the corpus that were frame limits (sw2_30000, scene3,
scene3b) have no moment in the build of today: the pictures that were there
must be taken again by their iteration.  The new gate has six moments of its
own instead of three of the corpus, and they cover the whole level 1: the
title, the choice of the hero, the info of the hero, the dialogue of the
level and the last picture.
