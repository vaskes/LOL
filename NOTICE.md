# NOTICE — what is derived from what, and under which licence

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
* The content that the pipeline makes from a copy of the CD is a derivative
  work of the assets of the game: **CC BY-NC 4.0**, and it belongs to the
  person who owns the copy of the CD it was made from.
* The names of the members of the files of the game (the names of the
  assets, the names of the levels, the names of the characters) are kept in
  the manifest of the assets and in the code: the content has to stay
  debuggable and moddable.

The project is not affiliated with, endorsed by or sponsored by Westwood
Studios, Virgin Interactive or Electronic Arts.
