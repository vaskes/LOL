# W9-GATE-REGRESSION — the regression of the gates of the wave after the change of the fade

The order of the arbiter (MAVIS-ORDER-W9-FADE-REGRESS, 21.11.2026): the fade of
the true colour path is a per pixel one (the commit `7ff06660`), the palette of
1994 is ramped and the frame is darkened, so the two paths of the SAME build
must differ at the moments of a fade and must be the same picture everywhere
else. This file holds the numbers of the regression of 21.11.2026.

## What was run

The tree: `7ffc15d3` (`git merge --ff-only gitea/main` from `3818dfd9`).
The build: `make -f lolcore/Makefile -j8`, rc=0.

The gate of the arbiter, as it is in the tree (not touched):

```sh
env -u LOL_PACK_MANIFEST TREE=/workspace/lol CORPUS=/workspace/w7b/run \
    LOL_FADE_DUMP=0 bash docs/port/acceptance/accept_wave.sh \
    work/w9_fade_regress/arb_gate
```

The gate of the executor, the same scenes and the same rules, the numbers of
the executor (`tools/graphics/gate_wave_paths.py`, timeout 3600, 12 runs at the
same time): `work/w9_fade_regress/mine_gate`.

Both gates were run twice: on the binary of the tree (the debug prints of the
mixer, `MENUMARK`/`MUSICREQ`, are uncommitted in `lolcore/game/**`) and on the
clean binary of HEAD. The numbers of the two runs are the same.

## The gate of the arbiter (`check_w9_wave.py`)

| scene | iter | frames | pixels | diff | control (1 px right) | the fade |
|---|---|---|---|---|---|---|
| title | 200 | 77 | 64000 | 0 | 27434 | outside |
| chargen | 15000 | 582 | 64000 | 0 | 31911 | outside |
| heroinfo | 18500 | 1078 | 64000 | 0 | 33144 | outside |
| base25000 | 25100 | 2062 | 64000 | 0 | 32850 | outside |
| fade | 25350 | 2302 | 64000 | **62726** | 62704 | **in the fade 6** |
| keep | 25500 | 2429 | 64000 | 0 | 26280 | outside |
| tail | 25600 | 2431 | 64000 | 0 | 27219 | outside |

`PROBLEMS: 0`, `ALL PASSED`. The executor's tool prints the same numbers.

The corpus of 18.11 (a reference, the new path against the corpus):
chargen 0 (the same bytes), base25000 0 (the same bytes), keep 0 (the same
bytes). The old path against the corpus: chargen 0, base25000 0, keep 0, title
0 (the same bytes).

## The one moment inside a fade

The scene `fade` (the iteration 25350) is the only one inside a fade: the
window of the fade seq 6 is the pictures 2284-2303 (20 steps, `FADEPIX: seq=6
step=0 of 63` ... `step=19 of 63`), and the screenshot is the picture 2302. The
two paths differ by 62726 pixels of 64000: the palette of 1994 is ramped, the
frame of the true colour path is darkened, so the difference is legal here and
nowhere else.

## The six scenes of the order, and the three that are not reachable

The order names the six scenes of the old revision of the script (`4fd9c712`),
three of them by the limits of the frames of the corpus of 18.11:

| scene | the order | measured | control | the fade |
|---|---|---|---|---|
| chargen | 15000 | 0 | 31911 | outside |
| keep | 25500 | 0 | 26280 | outside |
| base25000 | 25000 | 0 | 32850 | outside |
| sw2_30000 | 7600 frames | 0 | 27219 | outside |
| scene3 | 7596 frames | 0 | 27219 | outside |
| scene3b | 7586 frames | 0 | 27219 | outside |

**The three limits of the frames are not reachable in the build of today**: the
level of 1 shows 2431 pictures, and the limits 7586, 7596 and 7600 are above
that. The screen of those three runs is the last picture of the level, and the
tool says so ("the limit of the frames was not reached") instead of passing the
scene as if it were the moment. The corpus of 18.11 against the tail of today:
sw2_30000 0 (the same bytes: the corpus of that moment IS the last picture of
the level), scene3 31275, scene3b 40923 (those two moments are not in the build
of today).

## `--trace-input` must stay on, and the log must be filtered

The order asks for `--trace-input` to be off ("the host prints 3 KB a frame,
the log will be gigabytes"). Two measurements against it:

* The volume is not the reason: the raw trace of a full level is **606747 bytes
  for 2431 pictures** (249 bytes a picture, 0.6 MB a run). Re-measured on the
  binary of the tree of 22.11: **594682 bytes for the same 2431 pictures**
  (244.6 bytes a picture); without `--trace-input` the same run writes 96515
  bytes (39.7 bytes a picture). The filtered log of the gate is 2.7 kB - 92 kB
  a run. The 475 MB logs of the corpus of 18.11 are the debug of the ENGINE of
  the build of 18.11 (195 kB a picture) and they have no `present:` line at
  all.
* The counter of the pictures IS the line `present:`, and the window of a fade
  is the range of the pictures between the first and the last `FADEPIX:` line.
  Measured: with the `present:` lines removed from the logs of the scene
  `fade`, the gate reads the scene as "outside a fade" and is red for the same
  62726 pixels that are legal: `FAIL fade: 62726 different pixels outside a
  fade`.

So the trace stays on and the log is filtered, which is what the script of the
arbiter already does (`grep -aE "^(present:|FADEIN:|FADEPIX:)"`).

## The pack is never inherited by the old path

The old run of the script of the arbiter is a plain `./build/bin/lolcore`, so
it inherits the variable of the shell. The gate was started with
`env -u LOL_PACK_MANIFEST`. The proof that the old path was the old path: the
logs of the old path hold 0 `FADEPIX:` lines (the per pixel dump is the true
colour path only) and the new path holds 160 (chargen), 179 (fade), 253 (keep).
The fades themselves are the same in the two paths (`seq 6 screen 9b3b2096
target f59c39c5 delay 84`, the only difference is the flag `tc 1` / `tc 0`).
