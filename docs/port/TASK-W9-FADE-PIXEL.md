# TASK-W9-FADE-PIXEL — fade darkening without a palette (true-colour path)

Order of the operator (20.11.2026, ~17:00 MSK): "the fadeout mechanism is done through the palette.
we need to get away from that, and darken not with palettes but with modern methods. this technique is naturally
40 years old — why do we need this artifact?"

Executor layer: `lolcore/game/graphics/screen.cpp`. Mavis layer: `host/linux/**`, `lolcore/data/**`,
`docs/port/**`. Push is Mavis's business.

## What is there now (verified in the code and in the logs, 20.11)

Fades in the game are **palette → palette**, not "to black":

```
FADEIN: seq 1 screen f59c39c5 target 6f4c8191 delay 30 tc 0
```
(`work/lamp/long/log/old_base25000.log:9`)

Mechanism: `Screen::fadePalette` (`lolcore/game/graphics/screen.cpp:1602`) in a loop calls
`fadePalStep` (`:1714`), which moves **each palette entry** toward its target by `diff`
per step. The frame of the true-colour path is assembled with a **ramped** palette:
`composeTrueColour` (`:974`), `framePal = _screenPalette8` (`:979`) — the figures of the pack (`:995-1020`)
and the background (`:1022-1035`). That is, the darkening is done by the palette. This is the artifact of 1994.

## What is required (one requirement — the mechanism)

In the **true-colour path** the fade darkening is **per-pixel**:

* the frame at step `k` = a per-pixel transition between the frame assembled with the **source** palette of the fade,
  and the frame assembled with the **target** palette, with the fraction `s(k) = k/N`;
  for a fade to black the target frame = black ⇒ this is multiplying the frame by one coefficient
  (R, G, B — by the same one);
* the palette in the true-colour path is **not ramped**: the publication of the palette during the fade is constant
  (the palette of the scene), only the frame is darkened;
* the number of steps `N` and the timing — as in the 8-bit path (the frame counter does not shift: the same moment
  of the game = the same frame number).

We don't touch the 8-bit path (1994 corpus): there the palette ramp stays.

## Acceptance criteria (Mavis verifies independently)

* **C1 — mechanism.** In the true-colour path all palette publications (`PALPUB`) within one
  fade have **the same** hash (currently — a new one on every step). In the 8-bit path the palette
  is ramped (the artifact remains there).
* **C2 — trajectory.** The number of fade frames and their timing in the true-colour path = as in the 8-bit
  one (the frame counter does not shift).
* **C3 — result.** The frame at step `k` = `lerp(frame with source palette, frame with target palette, s(k))`,
  tolerance **±2 per channel**. Positive control: the current code (palette ramp) **does not pass** this check — the deviation from the ideal lerp reaches tens per channel — measured on the corpus: **60.5…62.5 per channel**
  (`docs/port/acceptance/check_fade_ramp.py`, the first four fades of the 8-bit path: the ramp
  moves each entry by a constant amount per step, so entries with a small difference
  reach their target earlier and stand still ⇒ the intermediate palette is far from the lerp of the endpoints).
  The criterion's margin is thirtyfold ⇒ C3 distinguishes the mechanisms on its own, C1 remains
  a check of the mechanism itself.

## Recipe (line numbers — as of 20.11, check yours)

1. `screen.cpp:1602` `fadePalette`, branch `_trueColour` (currently `:1626-1642`): **do not** ramp
   the palette. Take two 8-bit-view buffers: `srcPal8` = `_screenPalette8` at the moment the fade starts,
   `tgtPal8` = the expanded target palette `pal` (as in `setScreenPalette`, `:1783-1790`:
   `(v * 0xFF) / 0x3F`). `N` = number of steps of the 8-bit path (maxDiff from `getFadeParams`, `:1692-1712`),
   `s(k) = k/N`.
2. `screen.cpp:974` `composeTrueColour`: compose the frame with `srcPal8` and `tgtPal8` and blend
   **per-pixel**: `out = src + (tgt - src) * s` (rounding — like the neighbours, without overflow).
3. `screen.cpp:1714` `fadePalStep`: in the true-colour path do not apply the palette ramp (palette
   publication does not change), but leave the number of steps and delays as in the 8-bit path.
4. Figures "with their own palette" (mask ≠ 1, branch `:1013-1022`, counter `_tcFiguresNoEntry`):
   keep the current numeric ramp `rampFigure` (`:1008-1012`) and **report their number**.
5. Dump for acceptance (in the executor's layer): for each true-colour fade write PPM frames
   `fade_<seq>_<step>.ppm`: step `0` (source frame, `s=0`), steps `1..N`, step `N` (target frame,
   `s=1`), and a line to stderr
   `FADEPIX: seq=%u step=%d of %d mix=%d/%d` (the fraction `s` as a ratio).
   PPM — without dependencies (`P6`, 320×200, RGB).

## Executor's report (in Russian, brief, by the numbers)

* your own commit (`git commit -F`, identity `hermes-bot <mavis-agent@llmhost2.local>`), do not push;
* the number of figures "with their own palette" (`_tcFiguresNoEntry`);
* for the first fade of the run: `N`, number of steps, maximum |Δ| per channel between the step frame and
  the ideal lerp (before and after the fix);
* the path to the directory with the PPM dumps.
docs(port): the criterion of the fade is measured on the corpus

The ramp of the palette of 1994 deviates from the lerp of the two ends by 60.5 to 62.5 on
a channel (measured on the first four fades of the 8 bit path with
docs/port/acceptance/check_fade_ramp.py): the ramp moves every entry by a constant per
step, so the entries with a small difference reach their target early and stop, and the
palette of a step is far from the lerp of the ends.  The margin of the criterion C3 is
thirty times the tolerance, hence C3 tells the two mechanisms apart by itself, and C1
remains the check of the mechanism itself.
