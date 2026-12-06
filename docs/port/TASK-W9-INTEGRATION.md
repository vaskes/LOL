# TASK W9-INTEGRATION — the port reads the true colour pack (Mavis + the executor)

17.11.2026. The re-bake of the slice is green (53 frames, 26810 pixels, 0
differences, checked by Mavis with a script of his own). The pack of the whole
pool is the task `docs/port/TASK-W9-PACK-FULL.md` and it is the blocker: the
port reads the pack at runtime, so the pack must be complete and true colour
first.

This document says how the runtime changes, and who changes what. It is the
plan of the wave, not a new wave.

## What the runtime looks like today

```
lolcore/game/graphics/screen.h      the Screen: 8 bit pages
    _pagePtrs[page]                  uint8 * to a page of 320 x 200 bytes
    _palData                         the palette of the screen (256 x RGB)
    Screen::drawShape                screen.cpp:1651, draws a figure into a page
    Screen::copyWsaRect              screen.cpp:668, the frames of an animation
    Screen::setScreenPalette         screen.cpp:985, hands the palette to the host
    Screen::fadePalStep              screen.cpp:915-937, the ramp of the fade
host/linux/lol_host_linux.cpp        LinuxHost::copyRectToScreen (line 178)
host/linux/lol_host_linux.cpp        LinuxHost::setPalette (line 243)
lolcore/host/lol_host.h              the interface of the host (line 764)
```

The host holds the 8 bit surface and the palette of the X11 window; the
engine hands the host indices and a palette. That is the colour model of the
DOS original, and it is exactly what the pack of the operator (16.11.2026,
21:40 UTC) forbids: **the pack carries no palette and no index plane, and the
colours are not reduced to 256**.

## The change

1. The surface of the host becomes 32 bit RGBA. The X11 image becomes a 32
   bit image; the palette of the window is not used any more.
2. The pages of the Screen become RGBA. A figure is composited into the page
   with its alpha: `dst = src.rgb` where the alpha of the source is 255, the
   source is blended where it is not.
3. The figures come from the PNG pack, not from the SHP and the WSA. The
   decoder of the PNG lives in the data layer (below), the engine asks for
   the pixels of the frame and gets them.
4. The fade is a multiply of the frame, not a swap of the palette: every
   pixel of the surface is multiplied by the factor of the step. The ramp of
   the palette (per entry, `screen.cpp:915-937`) becomes a ramp of the frame.
5. The lamp does nothing: `setPaletteBrightness` (`lol.cpp:1809`) does not
   darken the frame any more. The way to restore it later without any
   palette is in `docs/port/notes/LAMP-EFFECT.md` (§8 of
   `docs/port/PALETTE.md`): the effect is a uniform factor per pixel, so the
   true colour port can multiply the frame itself, exactly.
6. The trace of the files that are opened shows no `.SHP` and no `.WSA`.

## Who changes what

```
Mavis
    host/linux/**                  the 32 bit surface of the X11 window,
                                    the copy of the pixels, the palette of
                                    the window is not used any more
    lolcore/host/**                the interface of the host: the contract
                                    of the surface (the format of the pixels
                                    that the engine hands over)
    lolcore/data/**                the reader of the PNG (RGBA8) and the
                                    reader of the pack (the manifest)
    docs/port/**                   this document, the acceptance

the executor
    lolcore/game/graphics/**       the pages of the Screen become RGBA, the
                                    compositing with the alpha, the fade as a
                                    multiply of the frame, the lamp as a
                                    no-op, the figures out of the PNG pack
    port/**                        the build and the runtime of the port
```

The two halves meet on one interface: the host takes the pixels of the
surface and the engine hands them over. The format of the pixels is the
contract of the host, so the host declares it and the engine follows it; a
change of the contract is a change of both halves at once.

## The acceptance of the integration

1. The port reads the graphics out of the PNG pack: the trace of the files
   that are opened shows no `.SHP` and no `.WSA` (a trace of the files that
   are opened, not the intention).
2. The surface is 32 bit: the positive control — a frame that is drawn with
   300 distinct colours shows the 300 distinct colours on the screen, and
   they are not reduced to 256.
3. At least 70 frames out of at least 4 scenes: the screen of the new port is
   equal to the screen of the old port **with the lamp switched off** pixel
   for pixel — 0 differences. The frames where the lamp was on before are
   part of the comparison.
4. The fade is a multiply of the frame: the transition between the scenes
   dims the frame and brings it back, and the pixels of the frame are not
   reduced to 256 colours at any moment of the transition.
5. The lamp is off: the frames of the scenes where the lamp was on before are
   brighter than they were, and they are equal to the frames of the old port
   with the lamp off.
6. The port is not broken: it builds, the regression of the tables of
   `KYRA.DAT` is green, the game starts and shows the same screens.

## The rule

One task at a time, the acceptance is the measure. A point that cannot be
measured is red and says why.

**The pack comes first.** The port cannot be integrated against a pack that
holds 53 of 7972 frames: the frames that are not re-baked yet carry the
palette of the title screen, and the screen of a scene that is not the title
screen does not match them. The order of the tasks is therefore:

```
W9-PACK   the whole pool in true colour        (the executor, in progress)
W9-INTEGRATION   the port reads the pack        (Mavis + the executor)
```

A commit per step, `git commit -F <file>`, the identity
`hermes-bot <mavis-agent@llmhost2.local>`, the push to `gitea/main` fast
forward.
