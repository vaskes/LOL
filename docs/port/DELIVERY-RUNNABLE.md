# DELIVERY-RUNNABLE — the build the operator can run

Task: a build of the port that the operator can start on his own machine and
that plays the game with the modern assets (the PNGs of the graphics, the WAVs
of the sound).  This document says what is ready, what blocks it, and what is
left to decide.  Every number here was measured, not estimated.

## 0. The state of 03.12.2026 — the blocker of 20.11 is closed

The blocker of §2.1 (the port hangs after ~7700 frames) is gone: the port
runs the playthrough of the level, and the gate of the wave passes.  Every
line below was measured on the tree of the port on 03.12.2026 (the build
`220316bb`), with the instruments of the acceptance.

| what | the instrument | the result |
|---|---|---|
| the pipeline of the assets: the copy of the CD → the data of the game → the packs → the smoke test | `tools/kyra/make_runnable.sh` | **green**: the pack of the graphics is 22641 rows of the manifest, the pack of the sound is 5476 rows of the index, the tree of the data is 300 MB, the tables of the engine are 80 (the build of the CD, `05010001`), the smoke test runs 300 frames and writes the screen |
| the pack of the PNGs, checked from the outside (the digests, the alpha, the sizes) | `docs/port/acceptance/check_w9_pack.py` | **green** |
| the pack of the WAVs: every entry of the manifest against the files on the disk | `docs/port/acceptance/check_wav_manifest.py` | **green**: 6263 entries, 0 failed (adl 320, c55 322, cvf 4883, voc 593, wsa 135, xmi 10) |
| the voices of the talk files (the oracle is the parser of the upstream) | `docs/port/acceptance/check_tlk_members.py` | **green**: 30 containers, 4883 members, C1-C5 all ok |
| the tables of the engine as JSON | `docs/port/acceptance/check_kyra_json.sh` | **green**: 80 tables |
| the window of the game: once in a frame, and not on every rectangle (H1) | `docs/port/acceptance/check_host_window.sh` | **green** |
| the naming of the voices of the dialogue | `docs/port/acceptance/check_voice_naming.sh` | **green** |
| the rate of the mixer (A4) | `docs/port/acceptance/check_mixer_rate.sh` | **green** |
| the law of the volume of the mixer (A2) | `docs/port/acceptance/check_mixer_volume.sh` | **green** |
| the sum of the channels of the mixer: no limit and no wrap (A1, A5) | `docs/port/acceptance/check_mixer_sum.py` | **green**: 0 samples at the limit, 0 jumps over zero; the control is green |
| the fade of the true colour path | `docs/port/acceptance/accept_fade.sh` | **green**: 142 steps checked, 0 problems |
| the mouth of the speaker follows the voice of the line (B3) | `docs/port/acceptance/check_voice_mouth.sh` | **green** |
| the gate of the wave: the new path against the old path | `docs/port/acceptance/accept_wave.sh` | **green**: PROBLEMS: 0 |

Two things are known and are not defects of the port:

1. **The MIDI files of the music are regenerated from the CD and committed
   as ordinary files** (287 files in `game/audio/midi/`, 324 345 bytes in
   all).  Before they were the pointers of git-lfs, and the LFS of the server
   asks for an authorization (`401`), so a clone of the tree had no MIDI at
   all.  The pipeline of the tree makes them byte for byte out of the CD (the
   member `LORESFX.C55` of the CD, 3924 bytes, `sha256 f292eac9…` →
   `xmi2mid` → `LORESFX-1.mid` with the digest `5688525e…` that the manifest
   of the pipeline requires), and the music of the pack is rendered from them
   byte for byte as well (`docs/port/notes/W9-MIDI-REGENERATION.md`).
2. **The sound of the playthrough has three holes** (0.3 s at 51.1 s, 0.1 s at
   55.9 s, 2.9 s at 56.1 s of the run).  The same three holes are in the build
   before the fix of the mixer: they are the silence of the game itself, and
   not the loss of the device.
## 1. What is ready (measured, 20.11.2026)

| part | state | number |
|---|---|---|
| the binary | ready | `build/bin/lolcore`, 18 MB |
| the dependencies | ready | `libz`, `libX11` (+xcb/Xau/Xdmcp), `libstdc++`, `libc`, `libm` — no SDL, no heavy framework |
| the window | ready | X11, `--interactive --window=WxH` (the host layer, `host/linux/lol_x11_linux.cpp`) |
| the graphics in a modern format | ready | the pack of the PNGs: **38 MB, 9873 PNG**, `game/graphics/png/manifest.tsv` (true colour + alpha) |
| the palette of the pictures | ready | `port/data/pack-palettes.json` (269 palettes, 521 members): the runtime turns the colour of a pixel back into the index of the palette of the screen with it |
| the sound in a modern format | ready | the pack of the WAVs: **1.9 GB, 5762 WAV**, `game/audio/wav/index.tsv`; the music is rendered by fluidsynth + FluidR3 |
| the launcher | ready | `tools/kyra/run_port.sh` (the paths of the packs are relative to the root of the tree, nothing is installed) |
| the data of the game | ready in the lab | the tree `decomp/`; the port reads it through the layer of the archives |

The paths of the packs are relative to the root of the tree (`--path=ROOT`):
the graphics through `LOL_PACK_MANIFEST`, the sound through
`<ROOT>/game/audio/wav/index.tsv`.  So a build is the tree plus the packs plus
the binary, and the launcher starts it.

## 2. What blocks the build now

### 2.1 The port hangs after ~7700 frames — THE blocker (closed on 03.12.2026, see §0)

```
timeout 120 ./build/bin/lolcore --path=/workspace/lol --lang=en --virtual-clock \
  --input=docs/port/playthrough/level1.txt --quit-frames=8000
  ⇒ rc=124, no screenshot, palpub=237 (at 7596 it was 226)
  the tail of stdout: TIMInterpreter::cmd_wsaDisplayFrame(...) ⇒ the game
  stands in an animation of the TIM, the counter of the frames does not go on
```
It hangs in **both** paths (with the pack of the PNGs and without) ⇒ it is not
the code of the pack but the common code of the fade and of the lamp.  It is a
regression: on 18.11 the same script reached the frame 25000
(`w7b/run/ab_base.sh`).  The window of the regression is the three commits of
`screen.cpp` after 18.11 15:35: `782d3b33`, `059d748c`, `8f55105d`.

The lamp is removed on the order of the operator (20.11 09:35 MSK): the lamp
was never needed for the goals of the port, and it can always be brought back.
The check after the removal: the run to 8000 frames must return `rc=0` and
write the screenshot.

### 2.2 The data of the game cannot be shipped

The port needs the assets of the original game, and the assets of the original
game are not ours to redistribute.  So the build is assembled on the machine of
the operator from his own copy of the game: the tools of the tree
(`tools/kyra/`, `tools/graphics/`, `tools/audio/`) extract the data and bake the
packs of the PNGs and of the WAVs.  The pipeline is the same one that made the
packs of the lab, so the result is the same by construction.

### 2.3 The size of the sound: WAV is 1.9 GB

The sound of the game in WAV (RIFF PCM) is 1.9 GB.  If the sound has to be in
a compressed modern format, the port needs a decoder: OGG Vorbis (libvorbis,
BSD-3) or FLAC (libFLAC, BSD-3) — both fit the licence of the project
(GPLv3) and both are readable in the host layer without a big framework.  The
size of the pack would fall to about 0.4 GB (OGG, lossy) or 0.9 GB (FLAC,
lossless).  **This is a decision of the operator**: WAV works today, the
compressed formats need a day of work in the host layer.

**The decision of the operator (03.12.2026): the sound stays WAV.**  The
reason: UE decompresses any compression back to WAV by itself at the import
of the asset, so a compressed pack would be unpacked again on the side of the
engine and the work of the host layer would be wasted.  The first open
decision of §5 is closed.

### 2.4 The console was flooded by the message about the sound

The device of the sound is tried again every 64 mixes, and every try printed
the same line: in a container without a sound card the console got tens of
thousands of lines.  Fixed in the host layer (`host/linux/lol_mixer_linux.cpp`):
the message is printed once, the tries go on silently.

## 3. How the operator starts it

On the lab host (everything is assembled there):

```
tools/kyra/run_port.sh
```

On his own machine, after the data of his copy of the game is put in place and
the packs are baked:

```
lolport/
  build/bin/lolcore
  decomp/…
  game/graphics/png/…   (the pack of the PNGs, 38 MB)
  game/audio/wav/…      (the pack of the WAVs, 1.9 GB)
  tools/kyra/run_port.sh
```

```
./tools/kyra/run_port.sh          # the window, 640x400 by default
LOL_WINDOW=1280x800 ./tools/kyra/run_port.sh
```

The window is X11: on a desktop with Wayland only it goes through XWayland.
For a run without a window (the headless acceptance of the port):
`LOL_WINDOW` is ignored and `--virtual-clock` is added.

## 4. The assembly tube (measured on the tree of the lab)

`tools/kyra/make_runnable.sh [ROOT] [DIR_WITH_THE_CD_IMAGE]` — one command
that turns the tree of the code into a build that runs:

```
=== 1. the code and the packs
the pack of the graphics: 11439 rows of the manifest
the pack of the sound: 5475 rows of the index
=== 2. the data of the game
the extraction of the assets
the tree of the data: 300M
=== 3. the smoke test of the port (300 frames, no window)
the port runs: the screen of the 300th frame is /tmp/make_runnable_smoke.bmp
=== 4. the launch
  tools/kyra/run_port.sh
```

The packs of the assets do not have to be rebuilt on the machine of the
player: they are the content of the game in modern formats and they come with
the delivery.  What the player has to bring is his own copy of the game: the
script puts it in `game/_iso/`, builds the manifest of the members
(`tools/build_manifest.py`) and extracts one file per asset
(`tools/extract.py`, 300 MB).  The script never copies the data of the game
anywhere: it reads them and writes the extracted tree next to the code.

**A trap of the smoke test** (found on 20.11): without the script of the
playthrough the game waits for the player, the counter of the frames does not
go on and the run never ends ⇒ the smoke test needs
`--input=docs/port/playthrough/level1.txt`.

## 5. The decisions that are open

1. **The format of the sound**: **closed on 03.12.2026 — the sound stays
   WAV** (1.9 GB, as it is now).  The reason of the operator: UE
   decompresses any compression back to WAV by itself at the import of the
   asset, so the compression would be unpacked again on the side of the
   engine (§2.3).
2. **Where the build is assembled**: on the machine of the operator from his
   own copy of the game (the lawful way), or in the lab with the data of the
   lab (for a test, not for a distribution).
