# PROVENANCE — the tools of `tools/audio/`

The audio converter in this directory uses **three external projects**, and only
as **offline converters**.  Nothing of them is linked into the port: the runtime
plays the prepared WAV files, it contains no synthesizer, no OPL chip, no
SoundFont and no MIDI player.

* **fluidsynth** renders the music with the soundbank **FluidR3 GM** — this is
  what the port plays (the decision of the operator, 16.11.2026: the General
  MIDI branch of the data of the game is the winner);
* **libADLMIDI** converts the Westwood MIDI containers (`.XMI`, `.C55`) into the
  standard SMF files that the renderer reads;
* **MUNT** (the software Roland MT-32) renders the ten tracks that the General
  MIDI branch does not carry.

## The index of the names (`wav/index.tsv`)

| field | value |
|---|---|
| made by | `tools/audio/make_wav_index.py` of this repository |
| from | the manifest `tools/audio/manifest.tsv` and the prepared WAV files of the pack |
| licence | the same as the pack it belongs to |
| shape | one line per sound: the name of the sound, a tab, the path of its WAV file in the pack |

The index is the bridge between the game and the pack: the game asks for a
sound by its own name (`CROWCAW`, `GALUPRD1`), the index says which file of
the pack carries that name.  The names stay as they were, because they are the
provenance of the sounds.  The index holds **every** candidate of a name: four
names live in two containers of the game with different bytes, and the
container of the game decides between them when the game names it.

## fluidsynth + FluidR3 GM — the renderer of the music of the port

| field | value |
|---|---|
| project | fluidsynth, the SoundFont synthesizer |
| URL | https://www.fluidsynth.org/ |
| version | 2.4.8 (the program of the host) |
| license | LGPL-2.1-or-later |
| taken part | the command line program `fluidsynth` (SMF to WAV, offline) |
| soundbank | FluidR3 GM (`/usr/share/sounds/sf2/FluidR3_GM.sf2`, the Debian package `fluid-soundfont-gm`) |
| author of the soundbank | Frank Wen, 2000-2002 and 2008 |
| license of the soundbank | **MIT** ("I hereby release Fluid under the MIT license, as described in COPYING.") |
| why taken | the music of the port is the General MIDI branch of the data of the game (`.C55`), rendered with the general MIDI bank of FluidR3.  The decision of the operator (16.11.2026): the modern bank wins over the bank of the original synthesizer.  The other soundbank that was tried (`FatBoy-v0.786.sf2`) is **not** used: its license is not known. |

The soundbank is not in the repository (148 MB, and the content of the game
carries its own license question): the render takes its path as an argument.
The MIT license of the soundbank asks for the attribution, and the attribution
is in the credits of the port (`README.md`).

The command:

```
fluidsynth -ni -F <out.wav> -r 44100 -g 0.6 <FluidR3_GM.sf2> <file.mid>
```

`-ni` is the batch mode (no interactive shell), `-F` writes the render into the
WAV file, `-r 44100` is the rate of the samples, `-g 0.6` is the gain: at the
gain 1.0 the loudest track of the set (`LOREFINL-4`) clips (7 samples at the
ceiling), at 0.6 its peak is 21 039 and nothing clips.

The WAV of the render is **stereo**: the bank of FluidR3 is a stereo one and
the reverb of the synthesizer is spread over the two channels (the correlation
of the channels of the render of the MT-32 branch is 0.92).  The mixer of the
port is a mono one, so the reader of the WAV folds a file of two channels into
their mean (`lolcore/data/lol_audio.cpp`).

### The full regeneration

The set of the music must be regenerable at any time, and with any other
renderer or bank: the operator wants to be able to run the music through a
neural renderer later (and to keep the license question clean).  Therefore:

* the **sources are the data of the game** (the `.C55` containers) and the MIDI
  files that were converted from them — both are kept, and every renderer can
  be run over the same MIDI files;
* the **path of the bank and the choice of the renderer are parameters** of
  the pipeline: changing them does not touch the code of the pipeline;
* the render of the **FatBoy** bank is kept on the host
  (`/opt/refs/gm-render/fatboy`, 277 tracks) as an experiment and as a second
  sample of the regeneration.  Its license is not known, so it is **not** a part
  of the delivery; the delivery is the render of FluidR3.

## libADLMIDI

| field | value |
|---|---|
| project | libADLMIDI (Wohlstand) |
| URL | https://github.com/Wohlstand/libADLMIDI |
| commit | `7e6e045d4e3f2614963a545e4bdfc95677e32673` |
| version | `v1.6.2.1-41-g7e6e045` (41 commits after the tag `v1.6.2.1`) |
| license (whole library, per parts) | LGPL 2.1+, LGPL 2+, GPL 2+, GPL 3+, MIT, BSD-3-Clause, BSL-1.0 |
| taken part | the XMI converter `src/midiseq/impl/cvt_xmi2mid.hpp` and the XMI reader `src/midiseq/impl/read_xmi_impl.hpp` |
| license of the taken part | **LGPL v2+** (the XMIDI/XMI converter); the XMI reader is MIT |
| license of the renderer | **GPL v3** (`LICENSE.txt`) plus LGPL 2.1+ parts (`LICENSE.LGPL-2.1.txt`) |
| why taken | §2.8 of the task: the XMI→MIDI conversion is done by the ready-made program `xmi2mid`; writing an own ADL/XMI/MIDI parser is forbidden.  The **renderer of the WAV is `fluidsynth`** (see below); `adlmidiplay` of the same project is not used for the music anymore — it emulates the OPL2 (AdLib), it truncates the tracks and the patches of the MT-32 land on the instruments of another synthesizer |

The upstream statement of the licenses is in `README.md` of the upstream
repository ("The library is licensed under in it's parts LGPL 2.1+, LGPL v2+,
GPL v2+, GPL v3+, MIT, BSD 3-Clause, and the Boost Software License 1.0 … the
XMIDI converter which is LGPL v2+").

Compatibility with the license of the port (GPLv3): the XMI converter is
LGPL v2+, the renderer is GPL v3 — both are compatible with GPLv3.  The tools
are used as separate offline programs, so no linking happens at all.

## The exact commands of the pipeline

```
# Westwood MIDI container -> MIDI, one file per track
xmi2mid <source.C55> --all <out-dir>

# MIDI -> WAV, 44100 Hz / 16 bit / stereo: the music of the port
fluidsynth -ni -F <out.wav> -r 44100 -g 0.6 <FluidR3_GM.sf2> <file.mid>

# MIDI -> WAV: the ten tracks that the GM branch does not carry
mt32emu-smf2wav -m <dir with the ROMs> -i mt32 -p 44100 -o <out.wav> <file.mid>
```

The name of the file comes first, the options after it.

The **General MIDI branch** of the data of the game is the source of the music
now: the `.C55` files are the same music as the `.XMI` files of the MT-32
branch, written for the General MIDI (the oracle of the branch is
`scummvm-2026.4.0/engines/kyra/sound/sound_pc_midi.cpp:441-446`: the type MT-32
takes `.XMI`, the type GM takes `.C55`).  The tracks are the same music: the
envelopes of the energy of the renders of the two branches agree (the measured
correlation of the envelopes is 0.43…0.99 on the tracks that were compared).

Two traps of the renderers, both measured:

* **The files are SMF of the type 2** (one sequence in the file) and **neither
  reader supports it**: libsmf answers "SMF file uses format #2, no support for
  that yet." and fluidsynth plays nothing.  The header of the file is rewritten
  from the type 2 to the type 1 before the render; the track itself stays as it
  is.  `tools/audio/render_mt32.sh` does it for the MUNT branch.
* **Neither renderer overwrites an existing WAV**: "Destination file exists" and
  the old file stays.  The output file must be removed (or given a fresh name)
  before every render.

The build options that were used for libADLMIDI:

```
cmake -DWITH_XMI_SUPPORT=ON -DWITH_XMI2MID=ON -DWITH_OLD_UTILS=ON \
      -DWITH_MIDIPLAY=ON -DMIDIPLAY_WAVE_ONLY=ON
```

## The license texts

Both texts of the upstream project are next to this file:

* `LICENSE.txt` — GNU General Public License, version 3 (the library part
  that carries the GPL v3 terms, including the renderer `adlmidiplay`).
* `LICENSE.LGPL-2.1.txt` — GNU Lesser General Public License, version 2.1
  (the library parts that carry the LGPL 2.1+ terms, and the terms of the
  LGPL v2+ XMI converter).

The files are verbatim copies of the upstream texts of the pinned commit.

## The known limits of the render (measured 13.11.2026)

* **The tempo comes from the XMI.**  Every one of the 281 converted SMF files
  carries a real tempo meta event (`FF 51`) inside its `MTrk` chunk, and the
  renderer follows it: 14 different tempos are in the set (24, 48, 54, 56,
  60, 66, 72, 78, 84, 96, 108, 120, 132 and 145 BPM; 158 of the files are at
  the default 120 BPM, the other 123 are not).  The render of a subsong
  matches the tempo map of its SMF: `LORE01A-2` is at 84 BPM and lasts
  36 726 ms, while at a fixed 120 BPM the same file would last 25 010 ms.
* **The timbre of the render is General MIDI (the FluidR3 bank); the mix of the
  CD is not.**  The music of the port is rendered from the General MIDI branch
  of the data of the game (`.C55`) with the soundbank FluidR3 GM.  The `.ADL`
  members of the CD mix are a different timbre and are not rendered (see
  below).  The tempo is not affected by the choice of the bank: every render
  follows the `FF 51` tempo of its source.
* **The renderer of the previous delivery was wrong in two ways (measured
  16.11.2026).**  It was `adlmidiplay`, which emulates the OPL2 (AdLib): the
  numbers of the patches of the MT-32 in the MIDI land on the instruments of
  another synthesizer (the cacophony of the wrong instruments), and the render
  of it is **truncated**: 114 of the 158 not empty tracks were more than 15 %
  shorter than the render of fluidsynth (the median 2.36 times, the maximum
  3.93 times; `LORE05B-3` lasted 4 898 ms against 19 263 ms).  The envelopes of
  the energy of the two renders agree (0.79…0.91), so it was the same music,
  cut off.  The renderer of the port is `fluidsynth` now.
* **The empty subsongs are silent, and they are marked as such.**  In the
  General MIDI branch every track carries a note (277 tracks, none of them
  empty), so the music of the port is not silent anywhere.  The MT-32 branch
  has 123 tracks without a note at all (a 54 byte SMF); they render into
  digital silence (peak 0) and the manifest names them: the column `notes` is 0
  and the column `wav_status` is `RENDERED_MIDI_EMPTY`.  One of them
  (`LOLTITLE-0`) is in the delivery, because the General MIDI branch has no
  title screen at all.
* **The title screen and the bank of the instruments are not music.**
  `LOLTITLE.XMI` and `LOLSYSEX.XMI` carry only SysEx and text meta events,
  no note; they are in `excluded.tsv` with that reason, and their WAV is
  delivered outside of `wav/music/` (under `wav/excluded/`), with
  `wav_status=EXCLUDED_NOT_MUSIC`.  They stay in the manifest, because the
  census counts the members: 21 XMI, not 19.
* **The .ADL members are not rendered.**  This build of libADLMIDI refuses
  them: `adlmidiplay LORE01A.ADL` answers "Unknown or unsupported file
  format".  Each ADL member is covered by its same-named XMI sibling, whose
  subsongs are the same music; the row of the ADL member names the sibling
  and the subsong.
* **The 135 WSA members are shape animations, not sound.**  Every one of
  them is a Westwood `WSAMovie` (the header is `numFrames`, `width`,
  `height`, `deltaBufferSize` as uint16 LE plus the table of the frame
  delays — exactly what the oracle reads in
  `scummvm-2026.4.0/engines/kyra/graphics/wsamovie.cpp`, v2); there is no
  audio payload in them, and there is no WSA audio decoder in ScummVM
  2026.4.0 or in upstream master.  So **no WAV is made for a WSA**, not even
  a silent placeholder: the row in the manifest has an empty `wav_path` and
  `wav_status=EXCLUDED_NO_AUDIO`, and the note carries the measured frames,
  the size and the reference to the oracle.  The 135 rows stay in the
  manifest, so the census is 341 VOC / 135 WSA / 21 XMI / 19 ADL.
* **The real sound effects are among the VOC.**  The oracle
  `scummvm-2026.4.0/engines/kyra/sound/sound_lol.cpp:184-190` takes the name
  of the file from `_ingameSoundList[vocIndex]` (the static resource
  `kLoLIngameSfxFiles`, 229 entries, `port/data/kyra.dat`) and plays it
  through the VOC reader.  The column `role` is therefore not a guess from
  the PAK layer: a member is `sfx` when its name is in that table of the game
  or when it lives in `voc.pak` (the 76 names of that container that the
  table does not name are named by the levels, e.g. `l02.pak/LEVEL2.INI`
  names `BOARMOVE`, `BOARATAK`, `BOARHIT`); the rest are the spoken lines
  of the intro and of the finale.
* **The unit of the sound is the pair (file, track index).**  The game plays
  one track of a file, not the whole file (the oracle:
  `scummvm-2026.4.0/engines/kyra/sound/sound_lol.cpp:247-270`, `loadSoundFile()`
  and then `playTrack()` with the index inside the file).  So the WAV of a
  track is delivered under `wav/music/<FILE>/<FILE>-<N>.wav`, and **there is
  no concatenation** of the tracks of a file: the sum of the subsongs of
  `LORE01A` is 319.6 s, while its longest subsong is 90.3 s.

## What is *not* taken

* The port does not link libADLMIDI, does not contain an OPL2/OPL3 emulator,
  an FMOPL port, an ADL parser or an ADL/MIDI player.
* The runtime dependency check of the port (`lolcore/tools/check_independence.py`)
  must stay green.
* The WAV/MIDI output of the converter is not committed to git (see
  `.gitignore`: `game/*` except `game/scenarios/` and `game/logs/`).

## MUNT (mt32emu) — the renderer of the tracks that the GM branch does not carry

| project | MUNT (mt32emu), Jerome Fisher / Sergey V. Mikayev |
| URL | https://github.com/munt/munt |
| commit | `f5b968c` ("Bumped versions: mt32emu 2.8.4, mt32emu-smf2wav 1.9.5") |
| version | munt 2.8.4, libmt32emu 2.8.6, mt32emu-smf2wav 1.9.5 |
| license | LGPL-2.1-or-later |
| taken part | the whole `mt32emu` library and the command line tool `mt32emu-smf2wav` (SMF to WAV) |
| why taken | the General MIDI branch of the data of the game does not carry ten tracks that the MT-32 branch has: `LOLTITLE-0` and `LORESFX-44…52`.  Those ten tracks are rendered with MUNT, the software Roland MT-32, and they are the only thing of the MT-32 branch that is in the delivery.  MUNT plays the MIDI files of the MT-32 branch as they are: the choice of the instrument there is a program change whose number is the patch of the MT-32 (2 541 program changes, 94 different patches, the drums on the channel 10), and MUNT is the synthesizer of those numbers.  The render of the whole MT-32 branch (281 tracks) was made and measured, it is the reference of the ten tracks |

### The ROM is not included

The MT-32 and the CM-32L are Roland's hardware: their sound data (the PCM
ROM and the control ROM) are copyrighted, and no project ships them — not
MUNT, not ScummVM, not 88Emu.  The renderer looks for them in a directory
and identifies every file by its SHA-1, so the names do not matter:

```
CM-32L / LAPC-I   control 64 536 B   73683d585cd6948cc19547942ca0e14a0319456d
                  control 65 536 B   a439fbb390da38cada95a7cbb1d6ca199cd66ef8
                  PCM  1 048 576 B   289cc298ad532b702461bfc738009d9ebe8025ea
MT-32             control 32 768 B   13f06b38f0d9e0fc050b6503ab777bb938603260
                  PCM    524 288 B   f6b1eebc4b2d200ec6d3d21d51325d5b48c60252
```

The command (the ROMs of the user, the MIDI files of the delivery):

```
mt32emu-smf2wav -m <dir with the ROMs> -i any -o <out.wav> <in.mid>
```

`-i any` tries the CM-32L first and the MT-32 after it (the help of the
tool).  Without the ROM the tool answers "ROMs not found for machine
configuration." and writes no WAV — the renderer itself is ready, the only
thing that is missing is the firmware of the synthesizer.

### The oracle

ScummVM plays these files as they are: its `MidiDriver_Miles_MIDI` reads the
Miles chunks (`TIMB` with the patches of the track, the program changes of
the events) and its `mt32` softsynth is MUNT
(`scummvm-2026.4.0/engines/kyra/sound/sound_pc_midi.cpp:42-47`, `:106`).
