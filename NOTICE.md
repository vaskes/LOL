# NOTICE — what is derived from what, and under which licence

## WHO WORKED ON IT

| who | what |
|---|---|
| **MiniMax M3**, in the agent framework **Mavis** | the developer of the code: the engine core (`lolcore/`), the host (`host/linux/`), the pipeline of the assets (`tools/`), the instruments of the gates and the diary of the work (`docs/`) |
| **DeepSeek-Flash-1214**, in the agent framework **Mavis** | did the rest of the code-heavy lifting |
| **Qwen4-35B-A3B** (the agent of the port, `lands-of-lore-port`) | assets regeneration and the dirty jobs |
| **vaskes** | the human behind the project: the owner of the plan and of the waves, the decisions of the gates, the archive of the original delivery and the publication of the kit |

**vaskes** wrote the plan of the waves — *one format of the original game at
a time, and the runtime stops reading that format when the wave is done* —
and the criterion that every wave is measured by: the runtime of the new
path opens no file of the original game, the picture is the same picture, the
gate is green.  The decisions are his: the true-colour path in place of the
8-bit path of 1994, the mixer of the sound on the clock of the game (W25),
the corpus of the pixels (W26), the savegame of the port as a JSON document
(W29).  The archive of the original delivery — the ISO of the game and the
rights to it — is his, and it is not in this repository; he keeps the
accounts of the publication, and he is the one who opens the repository.
The copy is the GOG release of the game (the installer of GOG.com): the
licence of that store permits the personal use of the copy, and the files
of the copy stay on the kit — not a byte of them is published here.

This project will never happen without ScummVM.

## The code (GNU General Public License version 3, see `COPYING`)

* **The engine core** (`lolcore/game/**`, `lolcore/data/**`,
  `lolcore/host/**`, `lolcore/platform/**`) and **the port**
  (`port/src/**`) are derived from **ScummVM 2026.4.0**
  (https://www.scummvm.org/), which is GNU GPL v3.  The release, the commit
  and the files that were changed are named in the notes of the work
  (`docs/port/notes/`).
* **The host** (`host/linux/**`) is ours: the framebuffer, the mixer of the
  sound, the clock of the game and the command line.
* **The tools** (`tools/**`) are ours: the pipeline of the assets, the
  census of the draws, the validators of the tree.
* **The documents** (`docs/**`) are ours.

## The improvement pipelines (MIT with attribution)

`AssetsImprovementPipelines/**` is our own work too — nothing in it is
derived from ScummVM — so it is not under the GPL-3.0 above: it is under the
MIT licence with attribution (see `AssetsImprovementPipelines/LICENSE`), the
same as in vaskes/LOL2.  The third-party models and node packs it drives keep
their own licences, written in the README of each pipeline.

## The parts of other people inside the kit

| what | who | the licence |
|---|---|---|
| the Lua runtime (`lolcore/extern/lua/`) | the Lua project | MIT (the notice is in the tree of the runtime) |
| the decoder of the compression 4 of the Westwood archives | **KForestland** | MIT (see `tools/graphics/PROVENANCE.md`) |
| the sound of the game is rendered with `fluidsynth` | the FluidSynth project | LGPL v2.1 (see `tools/audio/`) |
| the MIDI of the game is converted with `xmi2mid` | the libADLMIDI project | LGPL v2.1 |

## The game (not in this repository)

* **Lands of Lore: The Throne of Chaos** (1994) — Westwood Studios,
  published by Virgin Interactive; the rights are with Electronic Arts.
* The names of the members of the files of the game (the names of the
  assets, the names of the levels, the names of the characters) are kept in
  the manifest of the assets and in the code: the content has to stay
  debuggable and moddable.

The project is not affiliated with, endorsed by or sponsored by Westwood
Studios, Virgin Interactive or Electronic Arts.

## Research Purpose

This project exists solely for:
- Studying 1990s DOS game engine architecture
- Preserving knowledge of Westwood Studios' technical innovations
- Providing reference material for future game engine development

This is NOT a product, NOT a game, and NOT intended for entertainment use.
The project is maintained: the maintainer publishes the releases and fixes
build and release issues; gameplay support is not provided.

## The ideas taken from others

* **The live automap sidebar and the expandable inventory** — the idea was
  taken from the fork **Blind77a/LandsOfLore-ThroneOfChaos-ScummVM**
  (https://github.com/Blind77a/LandsOfLore-ThroneOfChaos-ScummVM), which adds
  a live automap sidebar and an expandable inventory to the game.  Only the
  idea was taken: no code of that fork was copied, the automap panel and the
  backpack of this port were written from scratch.  The donor's version is
  made carelessly: its live automap sidebar does not keep the aspect ratio of
  the picture, whereas ours scales and centres the map respecting it.
