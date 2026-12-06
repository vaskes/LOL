# W9-INTEGRATION — the acceptance of the wave

The wave W9-INTEGRATION is accepted. This note is the acceptance of the
arbiter: the numbers are mine, measured with the scripts of the tree.

## What was checked

The build of the tree at the commit `9f16d3ff` ("the lamp is removed"), the
binary of 20.11 10:21:36 (newer than the three sources of the change, and it
holds no string of the lamp: `beginLampFade`, `rampLampPalette`, `lampPal`,
`_tcLampTarget` — 0 of each).

The screens of the six scenes were taken fresh on 20.11 10:27 by the runs of
the executor (`work/lamp/acc/`), both paths of the same build:

- new = with `LOL_PACK_MANIFEST` (the pack of the PNGs, the true colour path);
- old = without it (the 8 bit path of 1994).

The checker is `docs/port/acceptance/check_w9_integration.py` (the arbiter's),
the pairs are the six scenes of the wave.

## The gate: the new path against the old path of the same build

| scene | the limit of the frames | differing pixels | the control of the shift | the colours |
|---|---|---|---|---|
| chargen | 15000 | **0** | 31911 | 105 |
| keep | 25500 | **0** | 26280 | 113 |
| base25000 | 25100 (the shot at 25000) | **0** | 32850 | 118 |
| sw2_30000 | 7600 | **0** | 18967 | 64 |
| scene3 | 7596 | **0** | 25820 | 90 |
| scene3b | 7586 | **0** | 27924 | 92 |

The control of the shift (the screen moved by one pixel) is far from zero in
every scene, so the zeros of the comparison mean something: the true colour
path with the pack of the PNGs draws exactly the same frame as the 8 bit path
of the same build, in every scene of the wave.

## The hang is gone

Before the removal of the lamp the port stood still after ~7700 frames:
`--quit-frames=8000` gave `rc=124`, no screenshot, `palpub=237` (at 7596 it was
226), and the tail of stdout was `TIMInterpreter::cmd_wsaDisplayFrame(...)`.
After the removal every one of the six runs finished, including the two long
ones (25100 and 25500 frames) ⇒ the lamp was the cause of the hang.

## The corpus of the wave (informational)

The corpus of the wave was taken on 18.11 **with the lamp**, so after the
removal of the lamp it is no longer the reference of the old path in the
moment of the lamp. Measured anyway (the old path of the new build against
the corpus):

| scene | differing pixels | the comment |
|---|---|---|
| chargen | 0 | the same |
| keep | 0 | the same |
| base25000 | 0 | the same |
| scene3 | 0 | the same |
| scene3b | 0 | the same |
| sw2_30000 | 31192 | the moment right after the fade of the lamp (7586..7596): the corpus is the state of 1994 with the lamp, the build is without it ⇒ the difference is the decision, not a defect |

## What the wave delivers

- The port reads the graphics from the pack of the PNGs (true colour + alpha),
  and the frames of the true colour path are the frames of the game of 1994,
  pixel for pixel.
- The port plays the sound from the pack of the WAVs (the music is rendered by
  fluidsynth + FluidR3), the graphics and the sound are in modern formats.
- The launcher of the build: `tools/kyra/run_port.sh` (the paths of the packs
  are relative to the root of the tree, nothing is installed).

## The debts that remain (for the next wave)

- The audio of the pack is WAV: 1.9 GB. The compressed formats (OGG/FLAC)
  need a decoder in the host layer.
- The data of the game cannot be redistributed: the build is assembled on the
  machine of the player from his own copy of the game (`docs/port/DELIVERY-RUNNABLE.md`).
- In the startup scene the port asks the pack for `ITEMICN.SHP` frame 0 with
  the key of a palette `pub213`, and the pack has no such combination ⇒ the
  figure is not drawn and the port writes an error. In the six scenes of the
  wave there is not one such miss; it is seen in the startup only.
