# Lands of Lore: The Throne of Chaos — reverse engineering and a port for Linux and Windows

**An independent C++ engine for *Lands of Lore: The Throne of Chaos* (Westwood
Studios, 1994) and a data pipeline that turns your own copy of the CD into
modern assets — PNG, WAV, JSON and Lua — the same source runs them on Linux
and Windows.  The optional neural pipelines of
[AssetsImprovementPipelines](AssetsImprovementPipelines/) go further and
improve the content: the GFX upscale ×4 via SeedVR2, the neural redrawing of
the GFX and of the in-game animations (in progress).**

**A research and preservation project: no game data is in this repository, and
it is not a game distribution — bring your own copy of the game.**

## START HERE

**I want to play.**  The project started as a devkit, and the pipeline of
the assets is [Linux-only by design](docs/guide/WHY-LINUX.md) — Linux is where
ComfyUI and the neural pipelines live anyway, so the step of the asset
regeneration is not skipped; the neural pipelines want a GPU of the RTX 40xx
class or higher.  The port runs the game out of the data tree made from your
own copy of the game:

1. take the release kit — `lol-<ver>-linux-x64.tar.gz` or
   `lol-<ver>-windows-x64.zip` from the
   [releases](https://github.com/vaskes/LOL/releases/latest) — or the
   repository itself;
2. regenerate the assets on Linux: `./build.sh` (what it needs and where it
   goes: [Building](docs/guide/BUILDING.md)); the Windows kit consumes the
   data tree made there;
3. run it: `./run-legacy.sh` or `./run-x4.sh` on Linux, `run-lol.bat` on
   Windows ([Running the port](docs/guide/RUNNING.md)).

If the Linux step is not for you: wait for the stabilization of the 2D build
and for the ready assets that somebody will publish through
[lol-fs](lol-fs/) — on the forums or on Reddit.  The current focus of the
project is not a polished ready-to-play build and assets, but the engine, the
assets and the migration to UE.  To play the 1994 game today on the reference
engine — use [ScummVM](https://www.scummvm.org/).

**I want to develop.**  The repository is the engine, the pipeline of the
assets and the gates:

* what the project is, and how the tree is laid out —
  [Project overview](docs/guide/OVERVIEW.md);
* where the project is — [Status and milestones](docs/guide/STATUS.md), the
  table below;
* the build, the assets and the checks — [Building](docs/guide/BUILDING.md),
  [Asset pipeline](docs/guide/ASSETS.md),
  [Gates and continuous checks](docs/guide/GATES.md);
* the graphics and the upscaling — [Graphics and upscaling](docs/guide/GRAPHICS.md).

**The assets improvement pipelines are shared with [vaskes/LOL2](https://github.com/vaskes/LOL2) and [vaskes/LOL3](https://github.com/vaskes/LOL3).**
[AssetsImprovementPipelines/](AssetsImprovementPipelines/) is the same directory
in all three repositories — a GitHub Actions workflow mirrors a change from any
one of them to the other two.

**Bring your AI agent and a GPU.**  You can do virtually nothing without an
agent, and virtually nothing with the assets without a GPU — all the processes
and the pipelines require both.

## THE MILESTONES

What the project set out to do, what is done, and what is still ahead.

| # | the milestone | status | progress |
|---|---|---|---|
| 1 | **Own game engine** (derived from ScummVM 2026.4.0) | done | 100% |
| 2 | **Assets extraction and decomposition in the original file formats** | done | 100% |
| 3 | **Engine runs on the decomposed assets** (ours) | done | 100% |
| 4 | **Assets conversion to modern file formats** | done | 100% |
| 4.1 | in-game music | done | 100% |
| 4.2 | in-game SFX | done | 100% |
| 4.3 | actors' voice | done | 100% |
| 4.4 | graphics (GFX) | done | 100% |
| 4.5 | in-game animations | done | 100% |
| 5 | **Other game assets** — game logic (pseudo-assembler), static data (levels, …) and savegames (JSON) | done | 100% |
| 6 | **Engine runs on modern file formats** | done | 100% |
| 6.1 | the extra work for the GFX assets — depalettization | done | 100% |
| 7 | **Assets improvement pipelines** | in progress | — |
| 7.1 | improvement of the music, SFX and the original EN voice | optional — deferred | — |
| 7.1.1 | neural voice regeneration for the official translations (FRE, GER, ES, JAP) and the unofficial RUS, from the original voices of the ENG version | not started | — |
| 7.2 | GFX upscale ×4 via SeedVR2 | in progress | 95% — the glyphs and the small assets (the short side of 1..3 pixels) are done by the nearest neighbour |
| 8 | **Engine runs with GFX upscaled ×4** | done | 100% |
| 9 | GFX improvement via neural networks (complete redrawing) | in progress | — |
| 10 | in-game animations improvement via neural networks | in progress | — |
| 11 | **Port to UE5.9 or other game engines** | not started | — |

The status model: **done** — 100%; **in progress** — the percentage where there is
an estimate; **not started**; **optional — deferred** — the work is not needed now
and is not planned.

**Milestones 1–10 are the necessary minimum before the port to another engine (11).**
That is the ordinary engineering order: skip at least one of them and starting 11
makes no sense — it will be a failure by construction.

The detail of every line is in [Status and milestones](docs/guide/STATUS.md).

## THE GOAL

The primary goal of this project is to translate, recreate or regenerate the
original binary content of *Lands of Lore: The Throne of Chaos* into modern
file formats — PNG, WAV, JSON, Lua and so on.  It is a proof of concept that the game is runnable with
**not one original byte** of the binary content of the game:

* all the graphics are PNG now;
* all the sound effects and the music are WAV;
* all the internal logic of the game is translated from the pseudo-assembly
  of 1994 into Lua.

**The secondary goal** is to make this repository ready for reimplementation
on other game engines.  This repository is meant for the researchers and
the developers who want to implement an improved version of the game on a
modern game engine.  The engine is the same source on **two platforms**:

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

The engine loads the converted assets and runs the game logic; stability is
not a goal — this is a research artifact, released as-is.  The maintainer
ships the releases and fixes build and release issues.

## DOCUMENTATION

Every other topic lives in its own guide.  Pick the one you need:

| You want to… | Read |
|---|---|
| understand the project and how the repository is laid out | [Project overview](docs/guide/OVERVIEW.md) |
| see where the project is and where it goes | [Status and milestones](docs/guide/STATUS.md) |
| prepare your machine, unpack your CD and build the port | [Building](docs/guide/BUILDING.md) |
| understand why the asset pipeline is Linux-only | [Why the pipeline is Linux-only](docs/guide/WHY-LINUX.md) |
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
   the code-heavy lifting.
3. **Qwen4-35B-A3B** — assets regeneration and the dirty jobs.
4. **vaskes** — the human behind the project.

Who did what, and who owns what, is in `NOTICE.md`.

## LEGAL NOTICE

No original game file, asset, code or bytecode is in this repository, and it
is not a game distribution: bring your own copy of the game.  "Lands of Lore"
and "The Throne of Chaos" are trademarks of Electronic Arts Inc.; this
project is not affiliated with, endorsed by or sponsored by Westwood Studios,
Virgin Interactive or EA.

The full legal notice is in [Legal notice](docs/guide/LEGAL.md).
