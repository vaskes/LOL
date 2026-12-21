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
[THE CONTINUOUS CHECKS](#the-continuous-checks-github-actions).

The engine can load converted assets and run game logic, but stability is not
a goal — this is a frozen research artifact.  So if you only want to play the
game — take the original ScummVM engine.

## THE TWO PLATFORMS

| | Linux | Windows x64 |
|---|---|---|
| status | the test environment, tested on Ubuntu | supported, tested on the kit under `wine64` |
| the player | `lolcore` (`host/linux`: X11 window, ALSA/PulseAudio mixer) | `lolcore.exe` (`host/windows`: Win32/GDI window, winmm waveOut mixer) |
| the build | `make -f lolcore/Makefile BUILD=build100` (or `./build.sh`) | `tools/build_windows.sh` — the MinGW-w64 cross build from Linux; `dist-win/` is the release folder |
| the data pipeline (steps 1–6) | yes — the only place it runs | no: it takes the finished data tree (`game/`, `port/data/`, `docs/port/scripts/`) from Linux |
| the ScummVM oracle `port/` | `make -C port` | `make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win` — the headless oracle `lolport.exe`, runs under `wine64` (card C013; the frame parity of the two is an open finding — `docs/port/board/reports/C013-REPORT.md`) |
| the run | section 7, "Linux" | section 7, "Windows x64" (`run-lol.bat`) |

Two paths through this file:

* **Linux** — steps 0–7: build the data tree from your CD, build the host, run
  it, run the gates.
* **Windows** — step 0 (the Windows toolchain), section 2 "The build for
  Windows x64", section 7 "Windows x64": build `lolcore.exe`, put the data tree
  next to it, run `run-lol.bat`.  The pipeline of the data is the Linux path.

## WHAT WE WERE STRIVING FOR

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

## WHAT IS HERE

| the directory | what is in it |
|---|---|
| `lolcore/` | the engine core: the game logic, the resource layer, the runtimes of the scripts, the renderers, the sound |
| `host/linux/` | the Linux host: the framebuffer, the mixer of the sound, the clock of the game, the command line |
| `host/windows/` | the Windows host (Win32): the headless run, the window of `--interactive` (GDI), the files, the saves, the clock, the mixer (winmm waveOut, C011) |
| `port/` | the same engine under ScummVM 2026.4.0 (the shim of the port is in `port/src/port/`) |
| `tools/` | **the pipeline**: the tools that read the files of the CD and write the assets of the port |
| `docs/` | the diary of the work (the waves) and the instruments of the gates |
| `AssetsImprovementPipelines/` | **the neural pipelines**: the pipelines that improve the assets of the port with a neural network (the upscale of SeedVR2), with the workflow, the wrapper and the receipt of every one of them |

Two front ends over the same engine:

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

## WHY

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

## HOW TO MAKE THE ASSETS FROM YOUR OWN COPY OF THE GAME

Everything below needs **your own copy of the CD**.  The kit has no game
content, and the pipeline reads the files of the CD only.

### 0. What you need

The pipeline that makes the assets out of the CD runs on **Linux** (steps 1–6):

* Linux, Python 3.8 or newer, bash, a C++17 compiler, GNU make;
* the libraries of the build of `lolcore` on Linux: `libz` (`zlib1g-dev`);
  the X11 window is optional — `libX11` with `pkg-config` (`libx11-dev`,
  `pkg-config`), and without it the host stays headless and `--interactive`
  says why;
* for the port under ScummVM: the libraries of ScummVM (see
  `port/Makefile`);
* for the sound: `fluidsynth` with the bank **FluidR3_GM**,
  `xmi2mid` and `mididump` from libADLMIDI, and **MUNT** (`mt32emu`)
  with the ROM images of the MT-32 — the ROMs are not a part of this
  repository, they are yours to provide (`tools/audio/PROVENANCE.md` says
  which versions the pipeline was checked with);
* the files of your copy of the CD.

For the player on **Windows x64**:

* the MinGW-w64 cross compiler and zlib for Windows — on Debian/Ubuntu the
  packages `g++-mingw-w64-x86-64` (it brings `gcc-mingw-w64-x86-64`) and
  `libz-mingw-w64-dev`; the build is `tools/build_windows.sh`;
* `wine64` is optional: it only runs the smoke test of the cross-built exe on
  a Linux machine;
* a native build under MSYS2/MinGW with the same `lolcore/Makefile` is
  intended but is not verified by the tests: the tested Windows path is the
  cross build from Linux;
* the data tree built by the Linux pipeline — the repository carries no game
  data.

### 1. Unpack the CD

The tools read the files of the CD from one place.  Unpack the data of the
image of the disc into

    game/_iso/DATA/

so that the tree looks like the one of the disc: `game/_iso/DATA/ENG` for
the English layer, `game/_iso/DATA/GENERAL.PAK` for the common layer, and
so on.  The tools walk that tree, so nothing else has to be arranged.

### 2. The build

The whole build of a runnable tree out of your copy of the CD is one
command:

    ./build.sh

The script is portable: it looks up everything it needs on the machine — the
copy of the game, the source of ScummVM 2026.4.0, the tools of libADLMIDI,
the bank of the General MIDI, the ROM images of the MT-32 and the renderer of
them — and when one of them is not there, it says what is missing and which
variable of the environment gives it.  The folders of the tools are searched,
not written down, so the script works on any machine.

    ./build.sh --deps        what was found on the machine (and what was not)
    ./build.sh --fresh       a fresh clone of the repository, built from scratch
    ./build.sh --in-place    the tree that is there (no clone at all)
    ./build.sh --no-run      build the tree and print the command of the run
    ./build.sh --tree DIR    the tree of the port to build

The build itself is the script of the kit, `tools/build_from_iso.sh`: it
does the steps 3 to 7 of this file in one go — the tree of the source of the
game (the names of the files of the disc are in upper case, the layer of the
language is read out of the path of a file, so the tree of the source is in
lower case), the manifest of the members and the extraction of them, the
translation of the scripts of the game into Lua, the tables of the engine,
the headless host, the census of the draws with the keys of the palettes,
the pack of the PNGs, the sound of the game (the step 6 below) and the
manifest of the assets.  It can be called on its own:

    tools/build_from_iso.sh . /path/to/the/files/of/the/CD

The paths of the things that are not a part of the kit can be written
down in one file, so that they are not scattered over the machine: `build.env`
in the tree of the port (or beside the script) or `~/.lol-build.env`.  The
lines of the file are `NAME=VALUE`, and the names are the names of the
variables of the environment (`build.env.sample` is an example).  The value
of the environment wins over the value of the file.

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

#### Where the parts of the build are on a machine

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

The steps below are the same steps, one by one.

#### The build on Linux

The host of the game (the independence gate runs as part of `all`):

    make -f lolcore/Makefile BUILD=build100

The port under ScummVM:

    make -C port

Both take a while, and both need the libraries of the step 0.

#### The build for Windows x64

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

### 3. The census of the draws (once)

The pack of the pictures is baked in true colour, and a figure that does not
carry a palette of its own is baked with the palette of the scene in which
the game drew it.  Which palette that is, is measured by running the game:
the run of the path of 1994 (the path that reads the original files and
draws with the palette of the game) writes the log and the palettes, and
the census reads them.

    mkdir -p docs/port/census/palettes

    LOL_CENSUS=1 build100/bin/lolcore --path=. --lang=en --no-pack \
        --input=docs/port/playthrough/census.txt \
        --dump-palette=docs/port/census/palettes/pal \
        --dump-progress=census-journal.txt \
        --trace-input > census.log 2>&1

    python3 tools/graphics/analyze_draw_census.py \
        --log census.log --palette-dir docs/port/census/palettes \
        --pak-dir game/_iso/DATA --extra-pak-dir game/_iso/DATA/ENG \
        --journal census-journal.txt \
        --out docs/port/census

    python3 tools/graphics/pack_keys.py \
        --census docs/port/census --scenes tools/graphics/pack_scenes.tsv \
        --out docs/port/census/pack

    python3 tools/graphics/palette_keys.py \
        --census docs/port/census/pack --out docs/port/census/palette-keys.tsv

Three things in that recipe are not obvious:

* **`LOL_CENSUS=1`** — without it the log of the run does not talk about
  the palettes (the lines `CENSUS:` are written only when the variable is
  set), and the census has no palette keys to read.
* **the log is the output of the run** (`> census.log 2>&1`): the lines
  `DRAW:`, `CENSUS:`, `PALPUB:` and `PAL:` are written to the error
  stream of the port.  The file of `--dump-progress` is the *journal* of the
  playthrough, and it goes to `--journal`.
* **the prefix of the palette dumps is `census-palettes/pal`**: the host
  writes every publication of the palette as `<prefix>.NNN`, and the census
  looks for the dumps named `pal.NNN` in the directory of `--palette-dir`.

The census gives the file of the keys (`docs/port/census/palette-keys.tsv`)
and the palettes of the host: the first tool writes the census of the draws,
the second one adds the keys of the screens of the acceptance to it, and the
third one writes the file of the keys (one key per member).

The census is only as complete as the playthrough that made it: a member
that was never drawn is never measured.  The scenarios of
`docs/port/playthrough/` (`level1.txt`, `level1-walk.txt`,
`level1_click.txt`, `title-screen.txt`) are the ones the work has used; run
them one by one and keep the census of the run that covers the most.

### 4. The assets of the port (one command)

    python3 tools/build_port_assets.py --iso-dir game/_iso/DATA

Twelve steps: the pack of the colours, the index of the graphics, the fonts,
the cinematics, the text, the blocks, the walls, the maps, the transparency,
the decorations, the text of the cinematics and the list of the files of the
game.  The result is the pack of the PNGs (`game/graphics/png/`) and the
tables of the game as JSON (`port/data/`).

The census of the step 3 is the input of this step: the keys of the palettes
and the palettes of the members live in `docs/port/census/`, and the
defaults of the pipeline point there.

The manifest of the assets (`port/data/assets.json`) carries the digest of
every file it built and the tool that built it.  The pipeline can check the
tree against the manifest (`--check`) and can rebuild everything into a
clean tree and compare it with the tree of the port (`--verify --work DIR`).

### 5. The scripts of the game

The scripts of the game (the members `.INF` of the packs of the CD) hold
the logic of the game in the pseudo assembly of Westwood.  The port runs
them in Lua: the tool translates them, function by function, keeping the
state of the pseudo assembly (the stack, the frame, the registers).

    python3 tools/script_lua.py --repo . --out docs/port/scripts

### 6. The sound of the game

The runtime of the port decodes nothing of 1994: every sound of the game is
converted once, offline, into WAV PCM 44100 Hz / 16 bit.  The whole step is
one command (it is the step 9 of `tools/build_from_iso.sh`):

    tools/build_audio.sh

    python3 tools/audio/prepare_audio.py --work /tmp/audio \
        --tools /path/to/libADLMIDI/build \
        --bank /usr/share/sounds/sf2/FluidR3_GM.sf2 \
        --manifest tools/audio/manifest.tsv \
        --repo-assets game/audio

    python3 tools/audio/make_wav_index.py \
        --manifest tools/audio/manifest.tsv \
        --wav-root game/audio/wav --out game/audio/wav/index.tsv

The voices are decoded out of the talk files of the CD, the music is
converted from the MIDI of the CD and rendered by `fluidsynth`.  The
manifest carries the provenance of every file (the member of the CD it came
from, the tool that made it and the digest of the result).  The index of the
names is the bridge between the name the game knows (`CROWCAW`) and the
file of the pack (`sfx/voc.pak/CROWCAW.wav`).

**MUNT is needed for the ten tracks that the GM branch of the CD does not
have** (the theme of the title screen and nine sound effects): they are
rendered from the MIDI of the MT-32 branch by the software Roland MT-32.

    python3 tools/audio/prepare_audio.py ... \
        --mt32-roms /path/to/the/roms --mt32-tool /path/to/mt32emu-smf2wav

Without the renderer of that branch the conversion stops with an error, on
purpose: a delivery that quietly misses ten tracks is worse than one that
says where they are.

### 7. The run

#### Linux

With the assets of the steps 3 to 6 in place, the game runs:

    build100/bin/lolcore --path=. --lang=en --virtual-clock \
        --input=docs/port/playthrough/level1.txt

The interactive window on a desktop:

    build100/bin/lolcore --path=. --lang=en --interactive

The launcher of the kit does the same, and it says what it found before it
runs anything:

    bash tools/kyra/run_port.sh info      # what the tree holds
    bash tools/kyra/run_port.sh game      # the game (the window of the desktop)
    bash tools/kyra/run_port.sh census    # the census of the draws
    bash tools/kyra/run_port.sh scenes    # the table of the scenes of the game
    bash tools/kyra/run_port.sh composites # the proof of the composites in a run
    bash tools/kyra/run_port.sh pack      # the pack of the PNGs
    bash tools/kyra/run_port.sh gates     # the gates of the tree
    bash tools/kyra/run_port.sh shot      # a screenshot of the screen
    bash tools/kyra/run_port.sh clean     # the artefacts of the build

The build makes one binary, `build100/bin/lolcore`, that runs both modes of the
screen: the 8-bit legacy path of 1994 at 320x200 cells, and the true-colour
path of the factor 4. It writes the art of the maps (`game/graphics/maps_x4`,
the factor 1, and `game/graphics/maps_x4_x4`, the factor 4 by the nearest
pixel), the manifest of the factor 4 (`game/graphics/png/manifest_x4.tsv`) and
installs two launchers at the root of the tree:

    ./run-legacy.sh   # the legacy path: --content-scale=1 (pack of the factor 1, wide field)
    ./run-x4.sh       # the factor 4: manifest_x4.tsv, --content-scale=4 (wide field)

`LOL_LANG`, `LOL_WINDOW` and extra options after the launcher name override the
defaults (`en`, `600x450` for the legacy path and `1280x800` for the factor 4).
The wide field holds the panel of the atlas and its minimap; `--no-wide` is not
passed by the launchers.

#### Windows x64

The exe and the data tree live in one folder: `dist-win/lolcore.exe` and
`dist-win/run-lol.bat` next to `game/`, `port/data/` and
`docs/port/scripts/` (the data tree of the Linux pipeline; copy it there or
build with `tools/build_windows.sh --with-data --tree DIR`).  Double-click
`run-lol.bat` or run it from a console; it does, from its own folder:

    set LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    lolcore.exe --path=. --lang=en --interactive --window=1280x800 --content-scale=4 --no-wide

The command line of the Windows host is the same as the Linux one.  A
headless deterministic run (for a check or a comparison with Linux):

    lolcore.exe --path=. --lang=en --virtual-clock --content-scale=4 --no-wide ^
        --saves=C:\lol\saves --input=docs\port\playthrough\level1.txt ^
        --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=C:\lol\A.bmp

On a Linux machine the same exe runs under `wine64` (use a separate
`WINEPREFIX` per interactive run, so that two runs do not share the desktop
of the prefix):

    WINEPREFIX=/tmp/wine-lol WINEDEBUG=-all wine64 dist-win/lolcore.exe \
        --path=. --lang=en --virtual-clock --no-wide --content-scale=4 \
        --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=A.bmp

The settings of the Windows host are kept in
`%APPDATA%\lolcore\lolcore.cfg`; the saves go to `--saves=DIR` or to the
folder of the game.  Without `--path` the exe says
`lolcore: --path is required (the asset root)` and exits 2.

### 8. The scenes and the composites of the animations

The pack holds three kinds of pictures of a movie, and the rule is the
rule of the wave W42.6:

* a movie the scripts of the game play **over a background**: the pack
  holds the composite of the scene (see below);
* a movie the scripts play **without a background**: the pack holds the
  frames of the movie in the size of the movie;
* a movie that is drawn into the page of the indices (the flag 0x10 of
  the script): the pack holds the **deltas** of the frames, the way the
  game of 1994 draws them (the runtime XORs them over the page).

A picture of the game (a CPS) is in the pack in its **real size**, not in
the size of the page of the screen.

The composite of a scene is the picture of the background of the scene
with the frames of the movie over it, the way of 1994.  The composite is
in the pack of the PNGs: `game/graphics/png/WSA/<MEMBER>@<BACKGROUND>@<x>x<y>`.
The frame of the composite is the real size of the picture of the
background, and the runtime draws the part of it that the movie covers.

The table of the scenes is made from the listings of the scripts of the
game: it tells, for every movie that is played, the background of the
scene it is played over and the place of it on the screen.

    bash tools/kyra/run_port.sh scenes

The video of a movie is baked from the frames, with the delay of the game
and the sound of the movie:

    bash tools/kyra/bake_animation.sh ACCEPT.WSA

### 9. The upscale of the graphics (optional)

The graphics of the port can be made bigger with a neural network (the
upscale of SeedVR2 in ComfyUI), so that the port is played in a higher
resolution.  The tool talks to the server of ComfyUI over its API and makes
every picture of a folder bigger:

    python3 AssetsImprovementPipelines/SeedVR2/upscale_gfx.py --path=game/graphics/png \
        --upscale_factor=4 --output=AssetsImproved

We upscale by the factor 4 in one pass, not by the factor 2.  The production
output lives in the Gitea directory `AssetsImproved` at the root of the port
(through Git LFS), not in the local build tree `game/graphics/png_x4`.  The
factor 2 of SeedVR2 is unstable and gives a bad blurry or unusable result; the
factor 4 is
the production pass of the port (see the status in
`AssetsImprovementPipelines/README.md`).  The exact production models are the
DiT `seedvr2_7b_fp16.safetensors` and the VAE `ema_vae_fp16.safetensors`
(fp16; workflow `seedvr2_upscale.json`).

The rule of the size: the picture grows by the factor in every direction, so
a picture upscaled with the factor 4 grows four times: 320 -> 1280.  The
node of the upscaler does not take the width: the
field `resolution` is the **short side** of the result (the node keeps the
proportion of the picture) and the field `max_resolution` is the limit of
every side (if a side is bigger than the limit, both sides are scaled down
proportionally), so the wrapper asks for the short side times the factor and
sets the limit to the long side times the factor.  A picture that is taller
than it is wide (a monster of 56x96) grows to 112x192 and is not cut by the
limit.  The mode `--resolution_mode=x` is the other rule (the width times
the factor is the resolution and the limit): it fits the picture into a box
of that width, so the monsters are squeezed by the limit (the node renders
112x192 and scales it down to 64x112, and the detail is thrown away).

The alpha of the picture is kept: the workflow joins the picture with its
alpha before the upscaler, and the tool puts the alpha of the original
(scaled up) back into the result, because the alpha of the model is not
the alpha of the picture (the model makes transparent pixels of its own).

The neural pipelines of the port live in a folder of their own,
`AssetsImprovementPipelines/`, one folder per pipeline (the upscale of
SeedVR2 is in `AssetsImprovementPipelines/SeedVR2/`).  The README of the
folder holds the whole receipt of the pipeline: what the technology is,
which models and which nodes the configuration of the server needs, which
licences they have, what the hardware is and what was measured on it.  The
workflow of the upscale is in the tree:
`AssetsImprovementPipelines/SeedVR2/seedvr2_upscale.json`.  The server is
ComfyUI (the default is `http://127.0.0.1:8188`).

## THE GATES OF THE WORK

The work is checked by itself, and the instruments are in the kit:

| the instrument | what it proves |
|---|---|
| `docs/port/acceptance/check_script_runtime.py` | the two paths of the scripts of the game (the code of 1994 and the Lua of the port) give the same game: the same frames, the same sound, the same journal |
| `docs/port/acceptance/check_mixer_determinism.py` | the sound of a run does not depend on the speed of the machine: two runs of the same scenario are the same sound, byte for byte |
| `docs/port/acceptance/accept_wave.sh` | the new path and the path of 1994 show the same picture, pixel by pixel, outside the fades |
| `tools/check_no_original.sh` | the runtime of the port opens no file of the original delivery |
| `tools/check_port_assets.sh` | every asset of the tree is the one the manifest names |

## THE CONTINUOUS CHECKS (GITHUB ACTIONS)

`.github/workflows/ci.yml` runs on every push, on every pull request and on
demand.  The runner has no game content — the CD is copyrighted and never in
the repository — so CI checks only what is data-free:

| the job | what it runs |
|---|---|
| `linux` | `make -f lolcore/Makefile BUILD=build-ci all` on Ubuntu (the build of the host and the independence gate — no framework include and no framework symbol), the data-free instrument checks `json-reader-check` (the reader of the tables against `port/data/kyra.dat`), `progress-check`, `surface-rgba-check PNG=`, and a smoke of the binary: `lolcore` without arguments exits 2 with `--path is required` |
| `windows` | `tools/build_windows.sh` on Ubuntu with the MinGW-w64 cross toolchain: the build, `PE32+ x86-64`, the DLL imports restricted to GDI32/KERNEL32/msvcrt/USER32/WINMM, `dist-win/` holding the three files, and — when `wine64` is available on the runner — the smoke of `lolcore.exe`: it exits 2 with `lolcore: --path is required (the asset root)` |

The workflow is the guard against silent regressions of the code that builds
without the game: a broken Linux build, a broken cross build, an
`lolcore.exe` that pulls a runtime DLL, a table reader or a surface check that
fails, or a change of the command line of the host turn it red.

What CI does **not** check is everything that needs the assets of the CD:
the frame parity with the oracle (`make -f lolcore/Makefile frame-gate`, the
oracle `lolport`), the pack and level gates (`check_level_data.py`,
`check_script_lua.py`, `pack-reader-check`), the sound dumps and the
interactive runs with the assets.  Those stay on the kit — see
`docs/port/acceptance/GATES-ON-THE-KIT.md` and
`docs/port/context/10-KIT-RECIPES.md`.

## THE LEGAL NOTICE

**This project contains no original file, asset, code or bytecode of the
original game.**  The game was developed by **Westwood Studios** and
published by **Virgin Interactive** in 1994; the rights to it are held by
**Electronic Arts** today.  Everything in this repository is our own code:
it was written from the observation of the behaviour of the game, and it is
distributed under the GNU General Public License version 3 (see `COPYING`).

The project is nevertheless a derivative work of the original game in the
sense of the copyright law: it implements the systems of that game.  The
rights to the game, to its ideas, to its assets, to its story and to its
characters remain with their owners.  Nothing here claims any right over
the original work, and no content of the original game is redistributed by
this repository.

This project is not affiliated with, endorsed by or sponsored by Westwood
Studios, Virgin Interactive or Electronic Arts.

## THE CREDITS

1. **MiniMax M3**, in the agent framework **Mavis** — the developer of the
   code: the engine core, the host, the pipeline of the assets, the
   instruments of the gates and the diary of the work.
2. **Qwen4-35B-A3B** — did all the dirty job with the WSA compositing.
3. **DeepSeek-Flash-1214**, in the agent framework **Mavis** — the features of
   the 15th and 16th of December: the debug of the intro and the prologue,
   the 16:9 aspect ratio feature (the wide field of 428x200 and the frame of
   416x234), the automap feature (the live panel of the atlas and of the
   backpack).
4. **vaskes** — the human behind the project.

Who did what, and who owns what, is in `NOTICE.md`.
