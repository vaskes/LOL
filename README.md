# Lands of Lore: The Throne of Chaos — disassembly and a Linux port

**A research and development kit: the source of an independent engine for the
systems of *Lands of Lore: The Throne of Chaos* (Westwood Studios, 1994), and
the pipeline that turns the game of your own copy of the CD into the assets
that the engine reads.**

> **No game content is in this repository.**  Not a picture, not a sound, not
> a word of the dialogue, not a byte of the original files.  Everything the
> engine needs is made by the pipeline, from the copy of the game that you
> own.  The code keeps the code names of the game, because the engine is
> the engine of that game.

## THE GOAL

The primary goal of this project is to translate, recreate or regenerate the
original binary content of *Lands of Lore: The Throne of Chaos* into modern
file formats — PNG, WAV, JSON, Lua and so on.  It is a proof of concept that a game stays playable with
**not one original byte** of the binary content of the game:

* all the graphics are PNG now;
* all the sound effects and the music are WAV;
* all the internal logic of the game is translated from the pseudo-assembly
  of 1994 into Lua.

This repository is meant for the researchers and the developers who want to
implement an improved version of the game on a modern game engine.  The
target platform is **Linux** (tested on Ubuntu).

The game itself is playable, but bugs, segfaults and other issues are almost
imminent.  So if you only want to play the game — take the original ScummVM
engine.

## WHAT WE WERE STRIVING FOR

One format of the original game at a time, and the runtime stops reading that
format when the wave is done.  The criterion of every wave is the same, and
it is always measured: the runtime of the new path opens no file of the
original game, the picture is the same picture, the gate of the wave is
green.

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
| `port/` | the same engine under ScummVM 2026.4.0 (the shim of the port is in `port/src/port/`) |
| `tools/` | **the pipeline**: the tools that read the files of the CD and write the assets of the port |
| `docs/` | the diary of the work (the waves) and the instruments of the gates |

Two front ends over the same engine:

* `lolcore` — the headless Linux host.  It is the binary that the gates of
  the work drive, and it is the one to read when you want to know what the
  engine does with the game.
* `lolport` — the port under ScummVM.  This is the one that draws a window
  and plays the game with the mouse and the keyboard.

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

* Linux, Python 3.8 or newer, a C++17 compiler, GNU make;
* the libraries of the build of `lolcore`: `libz` and `libX11`;
* for the port under ScummVM: the libraries of ScummVM (see
  `port/Makefile`);
* for the sound: `fluidsynth` with the bank **FluidR3_GM**,
  `xmi2mid` and `mididump` from libADLMIDI, and **MUNT** (`mt32emu`)
  with the ROM images of the MT-32 — the ROMs are not a part of this
  repository, they are yours to provide (`tools/audio/PROVENANCE.md` says
  which versions the pipeline was checked with);
* the files of your copy of the CD.

### 1. Unpack the CD

The tools read the files of the CD from one place.  Unpack the data of the
image of the disc into

    game/_iso/DATA/

so that the tree looks like the one of the disc: `game/_iso/DATA/ENG` for
the English layer, `game/_iso/DATA/GENERAL.PAK` for the common layer, and
so on.  The tools walk that tree, so nothing else has to be arranged.

### 2. The build

The whole recipe in one script (a fresh clone, the sound, the graphics, the
tables, the binary and the run of the game):

    samples/clean-deploy-and-run.sh

The headless host:

    make -f lolcore/Makefile BUILD=build100

The port under ScummVM:

    make -C port

Both take a while, and both need the libraries of the step 0.

### 3. The census of the draws (once)

The pack of the pictures is baked in true colour, and the picture of a
member is the picture that the game drew with the palette that was in force
at that moment.  The palette itself is not in the port: the **key** of the
palette is the *name* of its source (the file of the palette of the scene,
the member that carries a palette of its own, the black palette of the
start of the game), and the census of the draws gives the pairs of the
member and of the key.

    LOL_CENSUS=1 build100/bin/lolcore --path=. --lang=en \
        --input=docs/port/playthrough/level1_click.txt \
        --dump-progress=census-journal.txt \
        --trace-input > census.log 2>&1

    python3 tools/graphics/census_keys.py census.log \
        docs/port/census/2026-12-07/palette-keys.tsv \
        --scenes tools/graphics/scene_map.tsv

Three things in that recipe are not obvious:

* **`LOL_CENSUS=1`** — without it the log of the run does not talk about
  the palettes (the lines `CENSUS:` are written only when the variable is
  set), and the census has no keys to read.
* **the log is the output of the run** (`> census.log 2>&1`): the lines
  `DRAW:` and `CENSUS:` are written to the error stream of the port.  The
  file of `--dump-progress` is the *journal* of the playthrough.
* **the run uses the pack of the PNGs** (no `--no-pack`): the figures of
  the screen are drawn again with the palette that the game publishes, and
  the census must see that draw.  The pack of the step 4 is the pack of
  the census of the step 3: the census of a run of the 8 bit path has no
  key of the palettes that the game publishes while a figure is on the
  screen.

The census gives two files: the file of the keys of the palettes
(`docs/port/census/2026-12-07/palette-keys.tsv`) and the file of the keys
of the scenes (`docs/port/census/2026-12-07/scene-keys.tsv`).  The second
one holds the keys that the game publishes while a scene is on the screen
(the key of the scene, the key of the clear of the window of the scene and
the keys of the members that take the palette of the screen): every member
of the scene is drawn under them, and the pack must hold a picture of it
for each of them.

The census gives the file of the keys of the palettes
(`docs/port/census/2026-12-07/palette-keys.tsv`).  The kit carries this
file of the census of the wave W34 as the default, so the step 4 of the
recipe can run without the census; a census of your own run writes over
it.

The kit carries the key of the palette of the screen at the end of the
run as well (`docs/port/census/2026-12-07/primitives-key.txt`): the table
of the colours of the primitives is baked from it.  The log of the run of
the census names that key too (the last fade of the run names the key the
screen goes to), and the pipeline takes it with `--census-log`.

### 3b. The map of the scenes (once)

A member that no run has drawn is baked with the palette of the scene it
belongs to, and the map of the scenes says which member is of which scene:

    python3 tools/graphics/scene_map.py --pak-dir game/_iso/DATA \
        --extra-pak-dir game/_iso/DATA/ENG --maps port/data/maps.json \
        --out tools/graphics/scene_map.tsv

### 4. The assets of the port (one command)

    python3 tools/build_port_assets.py --iso-dir game/_iso/DATA

The pack of the sound (the step 6) must be built before this step: the
manifest of the assets lists the tree of the sound, and the pipeline stops
with an error when the tree is not there yet.

Twelve steps: the maps of the levels, the pack of the colours, the index of
the graphics, the fonts, the cinematics, the text, the blocks, the walls,
the transparency, the decorations, the text of the cinematics and the list
of the files of the game.  The map of the levels comes first: the pack of
the colours holds the picture of a member under the palette of the scene
the member belongs to, and the map is where the palette of the scene is.  The result is the pack of the PNGs (`game/graphics/png/`) and the
tables of the game as JSON (`port/data/`).

The census of the step 3 and the map of the step 3b are the inputs of this
step: the keys of the palettes live in `docs/port/census/` and the map of
the scenes in `tools/graphics/scene_map.tsv`, and the defaults of the
pipeline point there.  The key of the palette of the screen at the end of
the run is the third input: the pipeline reads it from
`docs/port/census/2026-12-07/primitives-key.txt`, or from the log of a run
of the census with `--census-log`.  The first step of the pipeline is the pack of the
colours: it bakes a picture of every member for every palette the member
is drawn under, and it writes the table of the colours of the primitives of
the game (`port/data/primitives.json`) — the port has no palette of its
own, and the primitives of the game (the text, the frame of the dialogue,
the grid of the buttons) are drawn with the colours of that table.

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
converted once, offline, into WAV PCM 44100 Hz / 16 bit.

    python3 tools/audio/prepare_audio.py --work /tmp/audio \
        --iso game/_iso/DATA \
        --tools /path/to/libADLMIDI/build \
        --bank /usr/share/sounds/sf2/FluidR3_GM.sf2 \
        --manifest tools/audio/manifest.tsv \
        --repo-assets game/audio

    python3 tools/audio/extract_voice.py \
        --iso game/_iso/DATA \
        --manifest tools/audio/manifest.tsv \
        --wav-root game/audio/wav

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

With the assets of the steps 3 to 6 in place, the game runs.  The pack of
the sound is not optional for the picture of the game: the mixer is the
clock of the sound, and the clock of the game waits for it.  A run
without the pack of the sound is a different run.

    build100/bin/lolcore --path=. --lang=en --virtual-clock \
        --input=docs/port/playthrough/level1.txt

**To play the game** (a window, the mouse, the keyboard and the sound), run it
**without** `--virtual-clock`:

    build100/bin/lolcore --path=. --lang=en --interactive --window=800x600

`--virtual-clock` is the clock of the measurements, not of the game: on it
the waits of the game are given at once (the game runs as fast as the
machine can) and the mixer does not open the audio device at all — a run
with it has no sound and no tempo.  The mixer writes to the sound of the
machine over ALSA (`default`) or PulseAudio; the first sound of the game
opens the device, and the port says in the console which one it got (or why
there is none).

## THE GATES OF THE WORK

The work is checked by itself, and the instruments are in the kit:

| the instrument | what it proves |
|---|---|
| `docs/port/acceptance/check_script_runtime.py` | the two paths of the scripts of the game (the code of 1994 and the Lua of the port) give the same game: the same frames, the same sound, the same journal |
| `docs/port/acceptance/check_mixer_determinism.py` | the sound of a run does not depend on the speed of the machine: two runs of the same scenario are the same sound, byte for byte |
| `docs/port/acceptance/accept_wave.sh` | the new path and the path of 1994 show the same picture, pixel by pixel, outside the fades |
| `tools/check_no_original.sh` | the runtime of the port opens no file of the original delivery |
| `tools/check_port_assets.sh` | every asset of the tree is the one the manifest names |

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

The **content** that the pipeline makes (the pictures, the sound, the text)
is a derivative work of the assets of the game and is meant to be used by
the person who owns the copy of the game it was made from, under the terms
of the licence of the game (**CC BY-NC 4.0**).  It is not published here.

This project is not affiliated with, endorsed by or sponsored by Westwood
Studios, Virgin Interactive or Electronic Arts.

## THE CREDITS

**Mavis**, powered by **minimax m3**, is the developer of the code.  The
human behind the project is **vaskes**.  Who did what, and who owns what, is
in `NOTICE.md`.
