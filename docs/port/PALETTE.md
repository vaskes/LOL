# PALETTE — the path from .PAL to the window, and where the error was in it

Wave W5. The game showed magenta and green dithering across the whole
picture. It turned out: the palette comes from the file correctly, converts
it correctly — and the host converts it **a second time**.

## 1. Palette path, with numbers

```
script:  LoLEngine::tlol_loadPalette        lolcore/game/script/script_lol.cpp:2379
         → Screen::loadPalette(palFile, …)  lolcore/game/graphics/screen.cpp:3421
search:   SearchManager → DecomposedArchive  lolcore/data/lol_decomposed_archive.cpp:109
read:     .PAL, 768 bytes = 256 colors × 3 channels of 6 bits
convert:  Palette::loadVGAPalette            lolcore/game/graphics/screen.cpp:3994
          file bytes & 0x3F, stored as-is (6 bits)
screen:   Screen::setScreenPalette           lolcore/game/graphics/screen.cpp:980
          screenPal[3*i+c] = (pal[3*i+c] * 0xFF) / 0x3F   ← 6→8 bits, as in ScummVM
publish:  Host::setPalette(colors, 0, n) lolcore/host/lol_host.h:803
host:     Palette::setRange → rgb[]          host/linux/lol_host_linux.cpp:115
window:   X11Window::present                 host/linux/lol_x11_linux.cpp
```

Trace (in code, enabled automatically):

```
PAL: found 'BWPAL.PAL' in the tree at /workspace/lol/extracted/data/eng/intro2.pak/BWPAL.PAL
PAL: loaded 'BWPAL.PAL': 768 bytes, 256 colours, red of the first eight:  00 22 20 1E 1C 1B 19 17
PAL: the host got 256 colours at 0: 00 00 00 00 00 00
PAL: the window shows 00 00 00 00 00 00
```

`--dump-palette=PATH` writes the host palette on every publish
(`PATH.000`, `PATH.001`, …) and at the end of the run — this is what the
gate measures.

## 2. Comparison with ScummVM

| | ScummVM 2026.4.0 | lolcore |
|---|---|---|
| loading | `engines/kyra/graphics/screen.cpp:3511` `pal.loadVGAPalette(*stream, 0, MIN(maxCols, numCols))` | same |
| conversion to screen palette | `engines/kyra/graphics/screen.cpp:990` `screenPal[3*i+0] = (pal[i*3+0] * 0xFF) / 0x3F;` | same (`lolcore/game/graphics/screen.cpp:983`) |
| channels | R, G, B | R, G, B |

The `scummvm-2026.4.0/` file in the repository is read-only; the palette
gate compares the formulas of both sources on every run.

## 3. Cause proven without a reference

`lolcore/tools/check_palette.py` takes the `.PAL` bytes from the tree, expands
them using the ScummVM formula, and compares them with the palette the host received.

```
FORMULA lolcore: 6->8 bits, channels R,G,B
FORMULA scummvm: 6->8 bits, channels R,G,B
FILE extracted/data/eng/intro8.pak/TENTPAL.PAL: 768 bytes (256 colors x 3)
BY SCUMMVM FORMULA: first 12 bytes: 00 00 00 D2 A5 71 C6 99 65 BA 8D 5D
HOST PALETTE: 768 bytes differing from the ScummVM formula: 0
  matches the ScummVM formula byte for byte
IF THE COLOR WERE CONVERTED A SECOND TIME: differing bytes: 662 of 768
  byte 3: second conversion gave 52, correct is D2
  byte 4: second conversion gave 9B, correct is A5
```

**The game palette reaches the host correctly.** Correctness is spoiled by
frame writing: both `writeBmp` and `X11Window::present` applied the same
6→8 formula (`(v * 0xFF) / 0x3F`) to colors that were already 8-bit, so
color 28 became 113 → 201, white 63 → 255 → 233.

## 4. What was changed

* `host/linux/lol_host_linux.cpp` — the frame dump writes colors as-is;
* `host/linux/lol_x11_linux.cpp` — the window displays colors as-is;
* `port/src/port/screen.cpp` — the reference harness does the same (otherwise the reference
  would stop being a frame reference).

Game logic (`lolcore/game/script`, `lolcore/game/engine`) and the ScummVM
engine (`port/src/engines`) are untouched; only tracing was added to
`lolcore/game/graphics`.

## 5. Colors after the fix

| frame | was | became |
|---|---|---|
| gray 28 | 201 | 113 |
| white 63 | 233 | 255 |
| green dots in the title frame | 78 | 0 |

Screenshots: `docs/port/images/w5-title-menu.png` (title screen with menu) and
`docs/port/images/w5-title-scene.png` (after clicking the first item).

## 6. Gates

| gate | result |
|---|---|
| .PAL palette equals the ScummVM formula byte for byte | 0 differences out of 768 (`lolcore/tools/check_palette.py`) |
| frame from the window equals the dump | 0 differing pixels (`lolcore/tools/window_frame_check.sh`) |
| clicking the menu starts the game | first click (170,31): 878814b826cec5fc → 14e4be163e983727 |
| frame regression | port and reference match at N=600/1200/2000/3000 |

## 7. ScummVM reference (not closed)

The reference is built: `/workspace/build/ref-scummvm/scummvm`. Building the tree
failed on `SDL.h: No such file or directory` — the `libsdl2-dev` package was
installed in the sandbox, but `pkg-config sdl2` did not see it; after
`apt-get install -y libsdl2-dev` (`pkg-config sdl2` →
`-I/usr/include/SDL2 -D_REENTRANT -lSDL2`) the tree rebuilds:
`make -j4` → **EXIT=0, 0 errors**, the binary is relinked (68 416 640 B,
14:52).

The ScummVM detector does not recognize this CD: in
`scummvm-2026.4.0/engines/kyra/detection_tables.h:1397` for GENERAL.PAK
it expects md5 `05a4f588fb81dc9c0ef1f2ec20d89e24`. Actual hashes of the tree:

| file | md5 |
|---|---|
| `game/_iso/DATA/GENERAL.PAK` (the one the detector reads) | `a7dbbf23c4438967f89dc221bc659e88` |
| `game/_iso/DATA/ENG/GENERAL.PAL` (language pack) | `93b3aac5c94b075dc41d2d69e279af00` |
| `game/_iso/DATA/L01.PAK` | `759a0ac26808d77ea968bd392355ba1d` (matches the table ✔) |

That is, `93b3aac5…` is the hash of the language pack, while the detector looks at
the root GENERAL.PAK, which has a different hash.

In the reference tree (`/workspace/build/ref-scummvm/engines/kyra/detection_tables.h`)
two detector entries were added — with hashes `a7dbbf23…` and `93b3aac5…`
(both with the same `L01.PAK`), and the tree was rebuilt (EXIT=0).

Launch: `--game=lol --path=/workspace/lol/game/_iso/DATA
--extrapath=/workspace/lol/port/data` under Xvfb. **The game does not start:**
the screen remains the launcher screen (721 light pixels out of 19200),
`--screenshotpath` remains empty (0 B), and the log contains not a single engine
line (only ALSA and the theme). The binary patched in place
(`scummvm-lolcd`, replacing the md5 string in the finished file) behaves the same way.
The cause has not been established.

The main argument of the wave does not depend on this: the conversion is proven
byte-for-byte against the ScummVM formula (`lolcore/tools/check_palette.py`),
and the frames of the port and the reference stand match byte-for-byte on
N=600/1200/2000/3000.

## 8. The lamp was sacrificed for the rejection of the palette

17.11.2026. The operator decided that the port is moving to truecolor and there are no palettes in the pack.
The lamp effect (scene dimming) in the original version is implemented via
the palette — it is a uniform multiplier of all 384 bytes of the screen palette
(`LoLEngine::generateBrightnessPalette`,
`lolcore/game/engine/lol.cpp:1815`), so when the palette is rejected it is not
carried over by itself.

The lamp is temporarily disabled (`setPaletteBrightness`, `lol.cpp:1809` — no-op):
the frame and assets are the brightest available under the palette. The formula is preserved in
the code, and the way to restore the effect without a palette — multiplying each channel
of the frame by the same multiplier — is recorded in `docs/port/notes/LAMP-EFFECT.md`.

A side benefit: with the lamp disabled, the screen palette is not overwritten
(`fadePalette` ramps it to a darkened copy), so the palette in the frame
is always the base one, and pack extraction gets colors without corrections.
