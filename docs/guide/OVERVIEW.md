# Project overview

[Back to README](../../README.md)

This page explains why the project exists, what it is trying to achieve, and
what each directory of the repository contains.

## Why

The port is a research project: the point of it is to know *how* the game is
made — how its files are laid out, how its scripts drive the engine, how its
pictures and its sound are put together — and to have that knowledge in
code that can be read, run and checked.

The kit is published for the people who want to work on it: to fix a bug, to
add a platform, to change the way a screen is drawn, to read the engine of
the game in the open.

**If you only want to play the game, you do not need this repository.**  The
game runs under [ScummVM](https://www.scummvm.org/) today: install it, put
your copy of the CD in the right place, and play.  The work of this project
is not a better way to play the game — it is the understanding of it.

## The kit

**The kit** is this repository, the build artifacts made from it and the
tools that produce them: the engine, the pipeline of the assets, the gates
and the guides.  The kit holds no original game data — the files of the game
are copyrighted and stay on your machine; the pipeline reads your own copy of
the CD and writes the modern assets.  A release kit is the same tree plus the
prebuilt engine binary.

## What we were striving for

One format of the original game at a time, and the runtime stops reading that
format when the wave is done.  The criterion of every wave is the same, and
it is always measured: the runtime of the new path opens no file of the
original game, the gate of the wave is green.

The picture of the port is not necessarily the picture of 1994: from the
release **0.1.1** the identity of the pixels is sacrificed, so that the
graphics of the game can be regenerated and improved by the tools that remake
them — the palettes are gone from the graphics, and the WSA are baked with
their backgrounds.

| the format of 1994 | it becomes | the wave |
|---|---|---|
| the bitmaps of the game | the pack of the PNGs | W11 |
| the fonts | the atlas of the glyphs | W12 |
| the cinematics | the frames of the port | W13 |
| the text of the game | JSON | W14 |
| the scripts (the pseudo-assembly of the engine) | Lua | W15 |
| the properties of the blocks of the levels | JSON | W16 |
| the walls of the levels | JSON | W17 |
| the maps of the levels | JSON | W18 |
| the transparency of the levels | JSON | W19 |
| the decorations of the levels | JSON | W20 |
| the text of the cinematics | JSON | W21 |
| the list of the files of the game | JSON | W22 |
| the whole tree of the assets | one command over the ISO of the game | W23 |
| the music of the game (the XMI) | WAV, rendered by an MT-32 | W9 |
| the voice of the game (the talk files) | WAV | W9 |
| the savegame of the game | JSON | W29 |

The waves that are the gates of the work came after them: no file of the
original game is opened at all (W24), the sound of the mixer is on the clock
of the game (W25), the corpus of the pixels (W26), the fact about the talk
files (W27), the acceptance of the mixer (W28).

## What is here

| the directory | what is in it |
|---|---|
| `lolcore/` | the engine core: the game logic, the resource layer, the runtimes of the scripts, the renderers, the sound |
| `host/linux/` | the Linux host: the framebuffer, the mixer of the sound, the clock of the game, the command line |
| `host/windows/` | the Windows host (Win32): the headless run, the window of `--interactive` (GDI), the files, the saves, the clock, the mixer (winmm waveOut, C011) |
| `port/` | the same engine under ScummVM 2026.4.0 (the shim of the port is in `port/src/port/`) |
| `tools/` | **the pipeline**: the tools that read the files of the CD and write the assets of the port |
| `docs/` | the diary of the work (the waves) and the instruments of the gates |
| `AssetsImprovementPipelines/` | **the neural pipelines**: the pipelines that improve the assets of the port with a neural network (the upscale of SeedVR2), with the workflow, the wrapper and the receipt of every one of them |

## Two front ends over the same engine

* `lolcore` — the standalone player and the instrument of the gates.  It is
  headless by default; `--interactive` opens a window (X11 on Linux, Win32 on
  Windows) and plays the game with the mouse and the keyboard.  The same
  sources build to `build/bin/lolcore` on Linux and to `build-win/bin/lolcore.exe`
  on Windows; the command line and the output of the two hosts are the same.
  This is the binary the gates of the work drive, and the one to read when
  you want to know what the engine does with the game.
* `lolport` — the same engine as a port under ScummVM 2026.4.0 (the shim is
  in `port/src/port/`).  It is the oracle of the frame gate; it builds on
  Linux (`make -C port`) and on Windows x64 (`make -C port PLATFORM=windows
  CROSS=x86_64-w64-mingw32- BUILD=build-win`, the headless oracle runs under
  `wine64` — card C013; the frame parity of the two is an open finding,
  `docs/port/board/reports/C013-REPORT.md`).

## The two platforms

| | Linux | Windows x64 |
|---|---|---|
| status | the test environment, tested on Ubuntu | supported, tested on the kit under `wine64` |
| the player | `lolcore` (`host/linux`: X11 window, ALSA/PulseAudio mixer) | `lolcore.exe` (`host/windows`: Win32/GDI window, winmm waveOut mixer) |
| the build | `make -f lolcore/Makefile BUILD=build100` (or `./build.sh`) | `tools/build_windows.sh` — the MinGW-w64 cross build from Linux; `dist-win/` is the release folder |
| the data pipeline (steps 1–6) | yes — the only place it runs | no: it takes the finished data tree (`game/`, `port/data/`, `docs/port/scripts/`) from Linux |
| the ScummVM oracle `port/` | `make -C port` | `make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win` — the headless oracle `lolport.exe`, runs under `wine64` (card C013; the frame parity of the two is an open finding — `docs/port/board/reports/C013-REPORT.md`) |
| the run | [Running the port → Linux](RUNNING.md#linux) | [Running the port → Windows x64](RUNNING.md#windows-x64) (`run-lol.bat`) |

## Two paths through the docs

* **Linux** — [Building](BUILDING.md), then [Asset pipeline](ASSETS.md),
  then [Running the port](RUNNING.md#linux), then
  [Gates](GATES.md).  This is the full path: build the data tree from your
  CD, build the host, run it, run the gates.
* **Windows** — [Building → Windows x64](BUILDING.md#windows-x64), then
  [Running the port → Windows x64](RUNNING.md#windows-x64): build
  `lolcore.exe`, put the data tree next to it, run `run-lol.bat`.  The
  pipeline of the data is always the Linux path.

---

Next: [Building](BUILDING.md)
