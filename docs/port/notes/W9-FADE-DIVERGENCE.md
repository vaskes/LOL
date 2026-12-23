# W9 — fade step mismatch between paths (arbiter measurements, 19.11.2026)

My measurements for corr43. The implementer's task: the true-colour path's fade must
be at the same step as the 8-bit path's fade, otherwise at the same frame
limit the screen shows different colours.

## 1. What is measured and with what

* Frame limit: 7596 (the fade moment).
* New path (true colour): `w9run/w9int/new/corr43_a.bmp`, log
  `w9run/w9int/log/new_corr43_a.log`.
* Old path (8-bit): reference `w9run/w9int/old/q7596.bmp`, log
  `w9run/w9int/log/old_dump7596.log`.
* Screen analysis — with my code (PIL, BMP reading), palettes — from dumps
  `--dump-palette` (the host's dump is 8-bit, don't expand it a second time).

## 2. Numbers

```
palette publications (PALPUB) at limit 7596:
    true-colour  224        8-bit  226        ⇒ shortfall of 2 publications
distinct palettes in true-colour: 218
local brightness maxima (true-colour): pubs 23, 65, 149, 222

true-colour screen vs reference old/q7596.bmp:
    14402 pixels (whole screen, bbox x=13..315, y=0..199)
    colours on screen: 51 (new) vs 90 (old)
    only in new (BRIGHT): (170,133,32) 241 px, (170,105,89) 228,
                            (170,170,170) 185, (32,40,170) 147, (170,161,52) 73
    only in old (DARK): (12,0,0) 1826, (72,36,8) 1032,
                            (0,0,20) 946, (0,0,4) 856, (48,0,0) 855
    ⇒ at the same limit the two paths are at DIFFERENT fade steps:
      the old one has darkened, the new one hasn't yet.

palette by publications (digest from log):
    (72,36,8):   old pubs 93, 170, 172, 221   new pubs 93, 170, 172
    (109,72,40): old pubs 137, 168, 170, 221   new pubs 137, 168, 170
    ⇒ the 8-bit path has step 221, true-colour doesn't.

determinism: two true-colour runs in a row (corr43_a, corr43_b)
    give ONE screen sha256 (d5dfb0ab0dbdade6) and identical logs
    (71686 bytes, md5 571c6ed4) ⇒ on the current build the mismatch
    does not reproduce; the three historical shas (23844a1fcd238c89,
    be70b8afc20a30aa, d5dfb0ab0dbdade6) were not preserved in the tree
    (out of 2488 .bmp not a single match) ⇒ the mismatch condition on disk
    cannot be restored.
```

## 3. Where in the code (implementer layer, `lolcore/game/graphics/screen.cpp`)

1. **The background is faded twice** — 869-877: page index 0 is expanded via
   `_screenPalette8`, and this is ALREADY a ramped palette (`fadePalStep`, 1489),
   and `rampFigure` is applied on top of the expanded color again.
2. **Figure ramp** — 852-857, function `rampFigure` 820-831: its target is
   the offset itself (`v6 = min(v6, offset6)`), while the 8-bit path palette has
   its own target for each entry; the `dir < 0` branch is inverted (fades instead of
   brightening). Correct: figure color = entry of the ramped palette
   (the index is restored from the figure's RGB via the scene's base palette).
3. **The palette is not published during the fade** — 1500-1507: the branch
   `else if (_trueColour)` calls `presentTrueColour()` and resets the flags,
   there is no publication ⇒ two publications are missing.

## 4. corr43 criterion

```
limit 7596: palette publications 226 = 226, the published palette matches,
screen against old/q7596.bmp = 0 pixels, two true-colour runs = one sha.
```

The criterion is currently RED: 224 versus 226 publications, 14402 pixels.

## 5. My mistake in the specification

`docs/port/TASK-W9-INTEGRATION.md`, item 4 («fade — frame multiplication, the palette
ramp becomes the frame ramp») is wrong for true-colour: the frame ramp and the
palette ramp are different functions, and the fade step diverges between the two paths.
The correct contract: the fade remains the palette ramp of the 8-bit path, and the pack's
figures are colored by the ramped palette. The lamp is a no-op (operator's decision
of 17.11, 22:00 MSK). Fix the spec after the change lands.
