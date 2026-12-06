# W9-CONNECT — the port reads the pack of the PNGs by itself

**The order of the operator (03.12.2026):** the port still uses the WSA and
the palettes although they were unpacked into PNG RGBA and the palette
effects (the fade) were replaced with modern ones, and the lamp was thrown
away altogether — that functionality is not connected yet.

**What this wave does:** the true colour path that was prepared and
accepted in November becomes the path of the port.  The port finds the pack
of the PNGs in the tree of the assets itself; it does not need the
environment of the launcher any more.  The pack is the default, and the
path of 1994 is the one that has to be asked for.

## 1. The change

The manifest of the pack is looked for in the tree of the assets:

    <path>/game/graphics/png/manifest.tsv

The tree without the pack runs the graphics of 1994 (the 8 bit path), and
the run says so:

    PACK: no pack of the PNGs (the manifest ... could not be opened): the graphics of 1994

Three ways to point at the pack:

| the way | the meaning |
|---|---|
| (nothing) | the pack of the tree of the assets: the default of the port |
| `LOL_PACK_MANIFEST=<path>` | the manifest of the pack, where it is |
| `LOL_PACK=off` (or `--no-pack`) | the pack is not read: the graphics of 1994 |

The code:

* `lolcore/game/engine/lol.cpp` — `LoLEngine::showPackFrame` finds the
  manifest of the tree, asks the run before it, and falls back to the
  graphics of 1994 when the tree has no pack;
* `host/linux/lol_main.cpp` — the switch `--no-pack` (the setting
  `pack=off`);
* `lolcore/game/graphics/screen.cpp` — the census of the pack (below).

## 2. The measurements

### 2.1 The pack is read, and the two paths are the same game

The scenario of the operator (`docs/port/playthrough/level1_click.txt`,
30 000 iterations), the same binary:

| | the default (the pack) | `--no-pack` (the path of 1994) |
|---|---|---|
| the pack | 22 640 members, 176 keys of a palette | not read |
| the pictures presented | **2431** | **2431** |
| the key of the palette of the scene | 11 publications | — |
| the figures drawn out of the pack | 38 | 0 |

The counter of the frames is the same: the moment of the game did not
move.

### 2.2 The lamp is off (the decision of the operator of 17.11)

The lamp is now written down in the log, so that the criterion can be
measured and not assumed:

    LAMP: brightness 0 modifier 0

One call in the whole scenario of the level 1, and it dims nothing:
`generateBrightnessPalette` with the brightness 0 multiplies the palette
by 256 and the modifier 0 changes nothing.  The frame of the port is not
darker than the frame of 1994 with the lamp off, and the gate of the wave
compares the port against exactly that (0 different pixels, §3).

### 2.3 The census of the pack: what the port draws out of the PNGs and what it does not

The census is written down at the end of every run (`PACKCENSUS`), one
line per reason.  The scenario of the operator:

| the reason | the draws |
|---|---|
| drawn out of the pack | 24 |
| the draw is not a plain one (the plot 0 of Kyra 1) | 753 |
| the draw of the frame is not a plain one (the WSA) | 956 |
| the screen cuts the shape | 4 |
| the shape fades | 6 |
| the shape is scaled or turned | 5 |

The figures of the game are drawn out of the pack when the draw of 1994 is
a plain one.  Two things keep the pack out of the way:

* **the plot type 0** (the plot of Kyra 1, 753 draws): the pack holds the
  shape with the index 0 transparent, and the plot type 0 writes the index
  0 (`drawShapePlotType0`).  The pack of a shape therefore serves the
  plot types that keep the index 0 transparent (1 and 5), and not the plot
  type 0, unless the re-bake bakes the alpha of the plot of the shape;
* **the animations of the WSA** (956 draws): the plot of the frame of the
  animation must be 4 or 5, and the member must be in the pack.

### 2.4 What the port still reads of the original game

The trace of the files that are opened (`strace -e trace=openat`, the
same scenario): **19** members of the graphics of the game.

| the member | in the pack |
|---|---|
| FACE05.SHP, FIREBALL.SHP, GAMESHP.SHP, GUARD.SHP, GUARD.WSA, HEAL.SHP, HEALI.SHP, ICE.SHP, ITEMICN.SHP, ITEMSHP.SHP, KEEP.SHP, KEEPDOOR.SHP, THROWN.SHP | yes |
| BACKGRND.CPS, CHAR.CPS, CHARGEN.WSA, PLAYFLD.CPS, TITLE.CPS, VIRGIN.CPS | **no** |

The pack holds the members of the kind `.SHP` and `.WSA` only (6 790 +
15 850 rows): **not one member of the kind `.CPS`** (the backgrounds and
the pages of the screen), and the animation of the choice of the hero
(`CHARGEN.WSA`) is not in it either: the pack has the animations of the
intro (`WESTWOOD.WSA`, `SUNRISE.WSA`, `BRIDGE.WSA`, `MESNGR.WSA`,
`RICH1.WSA`, `RICH3.WSA`, `PIGGY.WSA`, `SITEFLAG.WSA`, `LAMP.WSA`,
`SCOWL.WSA`, `TENT.WSA`, `TENT2.WSA`, `CLOSEUP.WSA`) but not the one of
the character selection.

## 3. The acceptance

### 3.1 The gate of the wave (the new path against the path of 1994 of the same build)

`docs/port/acceptance/accept_wave.sh` (the gate is the arbiter's:
`check_w9_wave.py`), the build of this wave, 7 scenes:

    scene       iter     frames pixels diff      control   the fade
    title       200      77     64000  0         27327     outside
    chargen     15000    582    64000  0         31911     outside
    heroinfo    18500    1078   64000  0         33144     outside
    base25000   25100    2062   64000  0         32850     outside
    fade        25350    2302   64000  62726     62704     in the fade 6
    keep        25500    2429   64000  0         26280     outside
    tail        25600    2431   64000  0         27219     outside
    === the corpus of 18.11
      chargen     the corpus chargen.bmp: 0 different pixels (the same bytes)
      base25000   the corpus shot_base_25000.png: 0 different pixels (the same bytes)
      keep        the corpus keep.bmp: 0 different pixels (the same bytes)
    PROBLEMS: 0
    ALL PASSED

Six scenes outside the fades: 0 different pixels.  The scene inside the
fade: 62 726 different pixels — the difference of the two mechanisms of
the fade (the dissolve of the pixels against the ramp of the palette),
which the operator has ordered.  The three moments of the corpus of
18.11 are the same bytes.

### 3.2 The gate of the fade (the fade is a multiply of the frame)

`docs/port/acceptance/accept_fade.sh`: PROBLEMS: 0.  142 steps of the
fades checked, the worst deviation 0.95 (the tolerance is 2), 0 pixels
outside the tolerance; the trajectory of the two paths: 7 fades, 0
differences.

### 3.3 The gates of the scripts of the game

| the gate | the result |
|---|---|
| `check_script_lua.py` | ok (the scripts: 60, the translated: 60) |
| `check_script_trace.py` | ok (the runs: 3232, the calls of the engine: 3 809 884) |
| `check_script_runtime.py` | ok (the runs: 600 frames) |
| `check_script_scenario.py` | ok (the game reached: location: KEEP) |

The gate of the runtime drops the line of the sound device of the host
(`lolcore: ... ALSA`): the device opens on the wall clock, so its line is
not in the same place from one run to another.  The gate of the scenario
dropped it already.

## 4. What is left (the next wave)

The port is now in the true colour path, but it still reads the original
game for the geometry of the figures and for the palettes.  The work that
is left, with the numbers of §2:

1. **the pack must hold the members of the kind `.CPS`** (the pages of
   the screen: `TITLE.CPS`, `PLAYFLD.CPS`, `CHAR.CPS`, `BACKGRND.CPS`,
   `VIRGIN.CPS`...) and `CHARGEN.WSA`: 6 of the 19 members that the
   port reads at the runtime are not in the pack.  The extraction of the
   pool covers the `.SHP` and the `.WSA` only;
2. **the port data must hold the geometry of the figures** (the tables of
   the shapes and the tables of the frames of the animations) and the
   **palettes of the members**: the pack carries no palette (the decision
   of the operator of 17.11), and the runtime needs the palette of the
   scene to pick the variant of the pack and to compose the frame;
3. **the re-bake must bake the alpha of the plot of the shape**, or the
   pack must carry the plane of the indices: 753 of the 788 draws of the
   shapes of the scenario are the plot type 0 of Kyra 1, and the pack of a
   shape is drawn only when the plot keeps the index 0 transparent.

Until then the trace of the files that are opened shows the members of the
original game, and the licence of the published port is not free of them.
