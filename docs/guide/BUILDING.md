# Building

[Back to README](../../README.md)

This guide covers everything needed to go from a fresh clone and your own
copy of the CD to a runnable tree.  The **asset pipeline runs on Linux only**
(steps 1–6); the Windows x64 build is the player binary and consumes the data
tree made on Linux.  Why it is so — [Why the asset pipeline is
Linux-only](WHY-LINUX.md).

## What you need

### The asset pipeline (Linux)

* Linux, Python 3.8 or newer, bash, a C++17 compiler, GNU make;
* the libraries of the build of `lolcore` on Linux: `libz` (`zlib1g-dev`);
  the X11 window is optional — `libX11` with `pkg-config` (`libx11-dev`,
  `pkg-config`), and without it the host stays headless and `--interactive`
  says why;
* for the port under ScummVM: the libraries of ScummVM (see `port/Makefile`);
* for the sound: `fluidsynth` with the bank **FluidR3_GM**, `xmi2mid` and
  `mididump` from libADLMIDI, and **MUNT** (`mt32emu`) with the ROM images
  of the MT-32 — the ROMs are not a part of this repository, they are yours
  to provide (`tools/audio/PROVENANCE.md` says which versions the pipeline
  was checked with);
* the files of your copy of the CD.

### The player (Windows x64)

* the MinGW-w64 cross compiler and zlib for Windows — on Debian/Ubuntu the
  packages `g++-mingw-w64-x86-64` (it brings `gcc-mingw-w64-x86-64`) and
  `libz-mingw-w64-dev`; the build is `tools/build_windows.sh`;
* `wine64` is optional: it only runs the smoke test of the cross-built exe
  on a Linux machine;
* a native build under MSYS2/MinGW with the same `lolcore/Makefile` is
  intended but is not verified by the tests: the tested Windows path is the
  cross build from Linux;
* the data tree built by the Linux pipeline — the repository carries no game
  data.

## 1. Unpack the CD

The tools read the files of the CD from one place.  Unpack the data of the
image of the disc into

    game/_iso/DATA/

so that the tree looks like the one of the disc: `game/_iso/DATA/ENG` for the
English layer, `game/_iso/DATA/GENERAL.PAK` for the common layer, and so on.
The tools walk that tree, so nothing else has to be arranged.

## 2. Build everything with one command

The whole build of a runnable tree out of your copy of the CD is one command:

    ./build.sh

The script is portable: it looks up everything it needs on the machine — the
copy of the game, the source of ScummVM 2026.4.0, the tools of libADLMIDI,
the bank of the General MIDI, the ROM images of the MT-32 and the renderer
of them — and when one of them is not there, it says what is missing and
which variable of the environment gives it.  The folders of the tools are
searched, not written down, so the script works on any machine.

    ./build.sh --deps        what was found on the machine (and what was not)
    ./build.sh --fresh       a fresh clone of the repository, built from scratch
    ./build.sh --in-place    the tree that is there (no clone at all)
    ./build.sh --no-run      build the tree and print the command of the run
    ./build.sh --tree DIR    the tree of the port to build

The build itself is the script of the kit, `tools/build_from_iso.sh`: it
does the pipeline steps in one go — the tree of the source of the game (the
names of the files of the disc are in upper case, the layer of the language
is read out of the path of a file, so the tree of the source is in lower
case), the manifest of the members and the extraction of them, the
translation of the scripts of the game into Lua, the tables of the engine,
the headless host, the census of the draws with the keys of the palettes, the
pack of the PNGs, the sound of the game and the manifest of the assets.  It
can be called on its own:

    tools/build_from_iso.sh . /path/to/the/files/of/the/CD

The paths of the things that are not a part of the kit can be written down
in one file, so that they are not scattered over the machine: `build.env` in
the tree of the port (or beside the script) or `~/.lol-build.env`.  The lines
of the file are `NAME=VALUE`, and the names are the names of the variables of
the environment (`build.env.sample` is an example).  The value of the
environment wins over the value of the file.

Three things are not a part of the kit, and the player gives them (the
variables of the environment below are optional: `build.sh` looks the things
up by itself):

* the copy of the game: the folder of the disc (the one that holds `DATA/`)
  or the folder `DATA/` itself (the argument of the script), or the tree
  `game/_iso/DATA` of the tree;
* the source of ScummVM 2026.4.0: the tables of the decoder of the text of
  the game are read out of the engine of it (`tools/decode_text.py`).  Put
  the source in the tree, or give the path in the variable `SCUMMVM_SRC`;
* the renderers of the sound: `xmi2mid` and `mididump` of libADLMIDI (the
  folder of them in `AUDIO_TOOLS`), the bank of the General MIDI (in
  `SF2_BANK`), the ROM images of the MT-32 (in `MT32_ROMS`) and the
  renderer of them, `mt32emu-smf2wav` of MUNT (in `MT32_TOOL`).

The build of a fresh clone is the same build: the clone holds the code and
the tools, and everything else (the copy of the game, the census of the
draws, the pack of the PNGs, the sound) is made out of it:

    git clone https://github.com/vaskes/LOL
    cd LOL
    ./build.sh

Nothing of an old tree is kept: the clone is new, the census is measured
again and the sound is rendered again.  The tree that is there goes away only
when the new one is built (`--fresh` builds the new one aside and swaps it
in), and the copy of the game and the source of ScummVM that are in the old
tree are carried over to the new one.

### Where the parts of the build are on a machine

The script looks the parts of the build up in these places (in this order),
so a machine is prepared by putting them there:

| what | where |
|---|---|
| the copy of the game | `game/_iso/DATA` of the tree, `/opt/lol/game/_iso/DATA` |
| the source of ScummVM 2026.4.0 | `scummvm-2026.4.0` of the tree, `/opt/lol/scummvm-2026.4.0` |
| the tools of libADLMIDI | `~/lol-tools`, `artifact/audio-tools` |
| the bank of the General MIDI | `/usr/share/sounds/sf2/FluidR3_GM.sf2` |
| the ROM images of the MT-32 | `artifact/mt32-roms/versioned` |
| the renderer of the MT-32 | `artifact/audio-tools/mt32emu-smf2wav` |

The renderer of the General MIDI is `fluidsynth` and the bank of it is the
package `fluid-soundfont-gm` of Ubuntu.

The steps of the pipeline are also available one by one: see
[Asset pipeline](ASSETS.md).

### Linux

The host of the game (the independence gate runs as part of `all`):

    make -f lolcore/Makefile BUILD=build100

The port under ScummVM:

    make -C port

Both take a while, and both need the libraries listed in
[What you need](#what-you-need).

### Windows x64

The data pipeline (steps 1–6) is Linux.  The Windows build is the player
binary `lolcore.exe`; it is built in the tree of the port and consumes the
data tree the pipeline made.  One command:

    tools/build_windows.sh

The script checks the MinGW-w64 cross toolchain (without it it says what is
missing and exits 1), runs

    make -f lolcore/Makefile PLATFORM=windows CROSS=x86_64-w64-mingw32- \
        BUILD=build-win -jN all

and writes two things:

* `build-win/bin/lolcore.exe` — a PE32+ x86-64 executable with the static
  runtime: it imports only Windows system DLLs (GDI32, KERNEL32, msvcrt,
  USER32, WINMM), no compiler or runtime DLL has to be shipped with it;
* `dist-win/` — the release folder: `lolcore.exe`, `run-lol.bat` (the
  launcher: it sets `LOL_PACK_MANIFEST` and opens the 1280x800 window) and
  `README-WINDOWS.txt`.  No game data is in it by default.

The options of the script:

    tools/build_windows.sh --help
    tools/build_windows.sh --jobs 8                # the parallel make jobs
    tools/build_windows.sh --no-dist               # build only, no dist-win
    tools/build_windows.sh --tree /path/to/LOL     # smoke the exe under wine64
    tools/build_windows.sh --tree /path/to/LOL --with-data
                                                   # copy the data tree into dist-win

`--tree DIR` is the tree of the data (`game/`, `port/data/`,
`docs/port/scripts/`); when it is given and `wine64` is on the machine, the
script runs the headless smoke of the exe (600 iterations, `--virtual-clock`)
against that tree.  `--with-data` copies the three data folders into
`dist-win/` — the folder then holds game data and is never committed.  The
build folders `build*/` and `dist-win/` are in `.gitignore`.

The tested path is the cross build from Linux (it was checked on the kit under
`wine64`: the screenshots, the palette dumps and the sound dumps of
`lolcore.exe` are byte-identical to the Linux build of the same sources; see
`docs/port/notes/W42.80-THE-WINDOWS-BUILD.md`).  On a Windows machine the
same build can be made natively under MSYS2/MinGW with the same Makefile rule
(`PLATFORM=windows`); that path is not verified by the tests yet.

Next: [Asset pipeline](ASSETS.md) · [Running the port](RUNNING.md)
