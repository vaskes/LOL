# TASK W9-PACK — the whole GFX pool in true colour (the executor)

17.11.2026. The vertical slice of the re-bake is green and accepted: 53 frames
of the pack were re-baked under the palette of their scene and are equal to
the screen of the old port pixel for pixel (Mavis checked the numbers with a
script of his own, `docs/port/acceptance/check_w9_rebake.py`).

But 53 of 7972 frames are not a pack. The port reads the pack at runtime, so
the pack must carry **every** asset of the game, in true colour, under the
palette that is really in effect where it is drawn. This task finishes the
pack. The order of the operator (16.11.2026, 21:40 UTC) is explicit: the
conversion is of the **whole GFX pool** (7972 assets: 3492 SHP + 4480 WSA),
not only of the sprites.

## The problem that this task has to solve

A PNG of the pack carries the colour of the pixel under **the palette of the
scene where the figure is drawn**. The game changes the palette of the screen
per scene, and the script can load a palette file into the screen as well
(`tlol_loadPalette`, `script_lol.cpp:2382`), and the swamp uses a second slot
(`lol.cpp:2441`, `:2453`, `scene_lol.cpp:388`). So the same figure can be
drawn under different palettes, and one true colour PNG cannot serve both.

Therefore, before the pool can be converted, it has to be measured **which
member is drawn under which palette**. That measurement is the first part of
this task; it also decides the shape of the pack.

## Part 1 — the measurement (which member is drawn under which palette)

Instrument the draw path of the engine (your layer,
`lolcore/game/graphics/**`) so that every figure that reaches the screen is
written down with the palette that was in effect at that moment:

* the member name and the number of the frame (both are known at the call
  sites of `Screen::drawShape` (`screen.cpp:1651`) and
  `Screen::copyWsaRect` (`screen.cpp:668`)),
* the key of the palette: the sha256 of the 768 byte palette of the screen
  (`Screen::getPalette(0)`) at that moment. The host already dumps every
  publication of the palette (`LinuxHost::setPalette`,
  `host/linux/lol_host_linux.cpp:243`) — the key of the dump is enough, do
  not add a second mechanism.

Write it to the log of the port, next to the existing `PAL:` lines, in a form
that can be counted afterwards, for example:

```
DRAW: member FACE01.SHP frame 0 palette pub149
```

Then run the port so that it visits as many scenes as it can, with a **limit
on the run**: the length of the run or the number of the frames, and a cap on
the size of the log. A run of yesterday wrote 661 MB of log; do not repeat
that.

The report of the measurement (the numbers, not the adjectives):

```
the members that were drawn at least once       N of 7972
the members that were drawn under one palette    N
the members that were drawn under more than one  N  (the list of them, with the palettes)
the members that were never drawn                N  (the list of them)
the scenes that were visited                    N  (the list of them)
```

## Part 2 — the pack

The shape of the pack follows from the measurement:

* a member that is drawn under **one** palette keeps one PNG per frame;
* a member that is drawn under **more than one** palette keeps one PNG per
  frame **and per palette key**, in a directory of the key, for example
  `WSA/<MEMBER>/pub149/frame_000.png`. The manifest says which key every
  PNG was baked under;
* every PNG is **color type 6 (RGBA8)**: the RGB is the colour of the entry
  of the palette that the index of the pixel names, the A is the transparency
  mask of the figure (the transparent index → 0, the others → 255);
* no PLTE, no index plane, no palette file in the pack.

The manifest of the pack carries, per row:

```
pak  member  frame  palette_key  png  width  height
sha256_png  sha256_palette  opaque_pixels  tool  tool_commit
```

The tools that already exist and that you wrote are the instruments of this
task: `tools/graphics/rebake_scene_palette.py` (the re-bake),
`tools/graphics/locate_on_shot.py` (the members that are visible on a
screen), `tools/graphics/analyze_palette_timeline.py` (the timeline of the
palettes), `tools/graphics/compare_rebaked_with_port.py` (the comparison).

The rules that the instruments must obey:

* the palette dump of the host is **already the 8 bit form** of the host
  (`PAL: the host got 256 colours`); do not expand it a second time with
  `(v * 0xFF) / 0x3F` — that expansion is what the host itself does when it
  receives the 6 bit palette of the game;
* the base palettes are the ends of the fade-ins, i.e. the local maxima of
  the brightness of the timeline (6 of them in the run of the executor:
  pub 0, 23, 65, 149, 218, 236); the intermediate palettes are the steps of
  the fade, not palettes of their own;
* the title screen is drawn from `TITLE.CPS`, a static picture, and the pack
  holds the SHP and the WSA only ⇒ there is no member of the pack on the
  title screen and nothing to compare there. This is not a defect, it is the
  reason why the title screen has 0 matches.

## Part 3 — the acceptance of the pack

1. The whole pool is in the pack: the number of the members and the number of
   the frames are written down and they cover the census of the reference
   (89 SHP members / 3492 SHP frames, 241 WSA members / 4480 WSA frames),
   plus the variants of the members that are drawn under more than one
   palette.
2. Every PNG of the pack is color type 6, the sha256 of every file matches
   the manifest, and the number of the opaque pixels matches the manifest.
3. **The comparison**: at least 70 frames out of at least 4 scenes — the PNG
   of the pack, put on the same background, is equal to the screen of the old
   port **with the lamp switched off** pixel for pixel: 0 differences. The
   frames where the lamp was on before are part of the comparison (the
   reference has it off, so they have to match too).
4. **The negative control**: the same frames, re-expanded under another base
   palette, differ from the screen (the slice measured 3604 of 9714 pixels
   under pub 218 instead of pub 215). A comparison that cannot tell the
   palettes apart proves nothing.
5. The port is not broken: it builds, the regression of the tables of
   `KYRA.DAT` is green, the game starts and shows the same screens.
6. The measurement of the part 1 and the numbers of the part 3 are written
   down with the numbers, and the marker `docs/port/notes/DONE-corr40.md` is
   in the same commit.

## The rule of the wave

One task at a time, the acceptance is the measure. If a point of the
acceptance cannot be measured, the point is red and says why — a green that
means nothing is worse than a red.

**Commit as you go.** The tree of the executor lives in the volume of the
container: work that is not committed is lost when the container is
recreated. A commit after every part (the instrument, the measurement, the
pack, the comparison) with `git commit -F <file>`, the identity
`hermes-bot <mavis-agent@llmhost2.local>`, and a push to `gitea/main` that is
fast forward.

The scripts that verify the slice are in the tree of the executor as well:
`tools/graphics/compare_rebaked_with_port.py` writes the manifest of the
comparison, and `docs/port/acceptance/check_w9_rebake.py` (Mavis) reads the
manifest and the screens and recounts the differences with a reader of its
own.
