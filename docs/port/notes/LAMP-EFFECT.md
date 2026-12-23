# LAMP — sacrificed functionality and how to bring it back

17.11.2026. Operator's decision: the lamp effect for the port's end goals is not
important, but it is sacrificed **not forever** — it can be brought back later, without
a palette. This file is a record of the sacrifice and of the restoration trick.

## 1. What was sacrificed

The lamp effect — darkening of the scene (caves, swamp, places without light) — in
the W9 wave is disabled. In these scenes the picture in the port is brighter than the original.

## 2. Why exactly this had to be given up

The palette is part of the 256-color model at 320×200. The operator decided that the port
is moving to truecolor, and there is no palette in the pack (decisions of 17.11.2026,
21:40 and 22:00 MSK, recorded in `docs/port/TASK-W9-graphics.md`).

The lamp effect in its original form is made **through the palette**: it is a uniform
multiplier of all 384 bytes of the screen palette. Dropping the palette ⇒ the effect is not
carried over by itself. They did not keep the whole palette model for the sake of one effect:
the effect is temporarily disabled, and its formula is preserved in the code
and in this file.

## 3. Where in the code (to bring it back)

```
scene state:   LoLEngine::_lampEffect (int8), _brightness (int)
                   lolcore/game/engine/lol.h:953-954
application:        LoLEngine::setPaletteBrightness      lolcore/game/engine/lol.cpp:1809
                   LoLEngine::generateBrightnessPalette  lolcore/game/engine/lol.cpp:1815
formula:           brightness = (8 - brightness) << 5            lol.cpp:1833
                   correction for modifier                           lol.cpp:1835
                   dst[i] = (dst[i] * brightness) >> 8            lol.cpp:1841-1842   (all 384 bytes)
calls from script: script_lol.cpp:611, :878, :893, :1454
calls from engine:  lol.cpp:1707, scene_lol.cpp:109, script_tim.cpp:956
separate palettes: lol.cpp:2468, :2469, :2472, :2561, :3953  (swamp palette and others)
```

## 4. What was gained in return

* The base palette is not overwritten: `fadePalette` ramps the screen palette to a
  darkened copy, so after the lamp the original palette is not preserved in the screen.
  With the lamp disabled, the palette in the frame is always the base one ⇒
  package extraction gets colors without corrections.
* Assets and frame — the brightest possible with the available palette (operator's
  requirement).

## 5. How to bring it back — a trick that does not require a palette

The lamp effect is **uniform multiplication of each channel by a single
number**. Multiplying the palette by `k` and multiplying each frame pixel by
`k` are the same operation, so to reproduce the lamp the palette is not
needed:

* the truecolor port stores the same two numbers in the scene state (`_brightness`,
  `_lampEffect`), and darkens the frame itself: `out = (in * brightness) >> 8` per
  channel. This is exactly the same operation that `generateBrightnessPalette`
  currently does, ⇒ the result matches the DOS original, rather than being
  approximate.
* If the lamp becomes non-uniform (light from the hero), the trick is the same: the multiplier
  becomes a function of the pixel (screen-space), the palette is still not
  needed.
* Calls that refer to named palettes (swamp palette,
  `lol.cpp:2468-2472, 2561, 3953`), under truecolor will become a multiplier of the swamp layer at output time or a per-asset multiplier — to be decided during
  restoration.
* Restoration condition: the port's 32-bit surface (wave W9). Before that
  there is nothing to restore: an 8-bit screen without a palette does not draw
  truecolor.

## 6. Where else this is recorded

* `docs/port/TASK-W9-graphics.md` — the criterion «lamp is not applied» and
  the reference for comparing screens (the old port with the lamp disabled).
* `docs/port/PALETTE.md` — section 8.
* Commits: `4ef1e566` (truecolor format), `a0b2bdd7` (lamp disabled).
* Wave acceptance: `docs/port/notes/DONE-corr39.md`.

## 7. How to verify that the lamp is disabled

* `setPaletteBrightness` does nothing (or its calls are removed) — this is
  visible in the code.
* Screen acceptance: frames where the lamp was enabled match the reference
  (the old port with the lamp disabled) — 0 differences.
