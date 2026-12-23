# W9-FADE-PIXEL — acceptance: the true-colour path fade darkens the frame, not the palette

Operator's order (20.11.2026 ~17:00 MSK): «the darkening mechanism (fadeout) is done through the palette.
we need to move away from this, and darken not with palettes but with modern methods».

Spec: `docs/port/TASK-W9-FADE-PIXEL.md`. Implementer's implementation: `7ff06660`
«feat(port): the fade of the true colour path is a per pixel one» (`lolcore/game/graphics/screen.cpp`,
+187/−35; frame dumps of steps `fade_<seq>_<step>.ppm` and the line `FADEPIX: seq=%u step=%d of %d mix=%d/%d`).
My acceptance: `docs/port/acceptance/accept_fade.sh` (pipe), `check_fade_pixel.py` (C1 and C3),
`check_fade_trajectory.py` (C2), `check_fade_ramp.py` (negative control).

## What was done in the mechanism (per the implementer's code)

* The screen palette in the true-colour path is **not ramped**: during the fade only the target
  palette is published, once, on the last step (`setScreenPalette(pal)` at `_tcFadeStep == _tcFadeNum`).
* The frame is composed from **two** palettes (source and target) and blended **per pixel**:
  `out = src + (tgt − src) · mix`, fraction `mix = k/N`.
* The number of steps `N` is the same as in the 8-bit path ⇒ the same fade duration.

## Acceptance results (my runs, 400 frames, level1 scenario)

Runs: true-colour path (with pack) and 8-bit path (without pack), both with `--trace-input`
(the log has a line for each shown frame `present: t=…ms frames=N`).

**C1 — the palette does not change inside a fade** (the palette is no longer the dimming mechanism):

```
fade seq 0: one publication, hash 2de6241f
fade seq 1: one publication, hash f59c39c5
fade seq 2: one publication, hash 9b3b2096
fade seq 3: one publication, hash f59c39c5
```

**C3 — step frame = lerp of the endpoints** (tolerance ±2 per channel):

```
fade seq 0: 20 steps checked, worst deviation 0.95, out of tolerance 0 pixels
fade seq 1: 62 steps checked,  worst deviation 0.98, out of tolerance 0 pixels
fade seq 2: 20 steps checked, worst deviation 0.95, out of tolerance 0 pixels
fade seq 3: skipped — the run broke off inside the fade (1 frame out of 64), this does not count
steps checked in total: 102; PROBLEMS: 0
```

**C2 — the frame counter does not shift** (the number of frames shown between fades in both paths):

```
fade | true colour | 8 bit | difference
  0  |     32       |  32   |  +0
  1  |     67       |  67   |  +0
  2  |    301       | 301   |  +0
  3  |      0       |   0   |  +0
```

## Negative control (the criterion sees its subject)

The 1994 palette ramp deviates from the lerp of the endpoints by **60.5…62.5 per channel**
(`check_fade_ramp.py`, the first four fades of the 8-bit pool): the ramp moves each entry by a
constant amount per step, so entries with a small difference reach their target earlier and stand still.
In the true-colour path the old code's frame was assembled from the ramped palette ⇒ the frame's deviation from
the lerp was the same ⇒ **the old mechanism fails C3 by a margin of thirty times** (tolerance 2).

## Notes on the acceptance harness (mine, fixed)

1. The checker's first run gave a **vacuous green**: a fade cut short by the frame limit gave
   "0 steps checked" and was still counted as green. Now such a fade is marked `SKIP`
   (the run broke off inside the fade), and if not a single step was checked — acceptance **turns red**
   ("the criterion has no subject").
2. `present:` is printed by the host only with `--trace-input` ⇒ without this flag the count of frames shown
   is absent from the log and C2 has nothing to judge by.

## Result

**ACCEPTED.** All three criteria are met in my runs: C1 — the palette is constant inside a fade,
C3 — 102 fade steps equal the lerp of the endpoints within 1 per channel, C2 — the frame trajectory in the two paths
coincides. Consequence for the wave gate: at **fade moments** the true-colour path now legitimately
differs from the 8-bit one (the 1994 palette is ramped, the frame is not); the "0 px" gate remains in force for
moments outside a fade.
