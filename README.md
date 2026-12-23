# Lands of Lore: The Throne of Chaos — disassembly and a port for Linux and Windows

> **LEGAL STATUS**: This repository contains NO copyrighted game content.
> It is a reverse-engineering research project for educational purposes.
> The engine reinterprets game mechanics observed from publicly documented
> DOS executable behaviour. No original game assets, code, or media are
> distributed or required to build this project.
>
> **TRADEMARK NOTICE**: "Lands of Lore" and "The Throne of Chaos" are
> trademarks of Electronic Arts Inc. This project is not affiliated with,
> endorsed by, or sponsored by EA or Westwood Studios.

**A reverse-engineering research toolkit: an independent C++ engine that
reimplements the game mechanics of a 1994 DOS RPG for educational and
preservation purposes. This is NOT a game — it is a devkit/proof-of-concept.**

> **No game content is in this repository.**  Not a picture, not a sound, not
> a word of the dialogue, not a byte of the original files.  Everything the
> engine needs is made by the pipeline, from the copy of the game that you
> own.  The code keeps the code names of the game, because the engine is
> the engine of that game.

## THE GOAL

The primary goal of this project is to translate, recreate or regenerate the
original binary content of *Lands of Lore: The Throne of Chaos* into modern
file formats — PNG, WAV, JSON, Lua and so on.  It is a proof of concept that a game stays loadable with
**not one original byte** of the binary content of the game:

* all the graphics are PNG now;
* all the sound effects and the music are WAV;
* all the internal logic of the game is translated from the pseudo-assembly
  of 1994 into Lua.

This repository is meant for the researchers and the developers who want to
implement an improved version of the game on a modern game engine.  The
engine is the same source on **two platforms**:

* **Linux** — the test environment (tested on Ubuntu) and the only home of
  the data pipeline (`build.sh`, `tools/build_from_iso.sh`, the Python tools):
  the pack is made there once;
* **Windows x64** — the player `lolcore.exe`, built by the MinGW-w64 cross
  compiler from Linux (`tools/build_windows.sh`) or by the same
  `lolcore/Makefile` with `PLATFORM=windows`; `host/windows` is the Win32 host
  of it.  It consumes the finished data tree the Linux pipeline made.

Both platforms are checked by GitHub Actions on every push
(`.github/workflows/ci.yml`); what needs the game data stays on the kit, see
[Gates and continuous checks](docs/guide/GATES.md).

The engine can load converted assets and run game logic, but stability is not
a goal — this is a frozen research artifact.  So if you only want to play the
game — take the original ScummVM engine.

## DOCUMENTATION

Every other topic lives in its own guide.  Pick the one you need:

| You want to… | Read |
|---|---|
| understand the project and how the repository is laid out | [Project overview](docs/guide/OVERVIEW.md) |
| prepare your machine, unpack your CD and build the port | [Building](docs/guide/BUILDING.md) |
| turn your CD into PNG, JSON, Lua and WAV assets | [Asset pipeline](docs/guide/ASSETS.md) |
| run the port on Linux or Windows | [Running the port](docs/guide/RUNNING.md) |
| work on animations or upscale the graphics ×4 | [Graphics and upscaling](docs/guide/GRAPHICS.md) |
| check a build, or understand the gates and CI | [Gates and continuous checks](docs/guide/GATES.md) |
| read the full legal notice | [Legal notice](docs/guide/LEGAL.md) |

## THE CREDITS

1. **MiniMax M3**, in the agent framework **Mavis** — the developer of the
   code: the engine core, the host, the pipeline of the assets, the
   instruments of the gates and the diary of the work.
2. **DeepSeek-Flash-1214**, in the agent framework **Mavis** — did the rest of
   the code-heavy lifting: the debug of the intro and the prologue, the 16:9
   aspect ratio feature (the wide field of 428x200 and the frame of 416x234),
   the automap feature (the live panel of the atlas and of the backpack).
3. **Qwen4-35B-A3B** — assets regeneration and the dirty jobs: the WSA
   compositing.
4. **vaskes** — the human behind the project.

Who did what, and who owns what, is in `NOTICE.md`.
