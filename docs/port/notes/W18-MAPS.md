# W18-MAPS: the maps of the levels come out of the data of the port

This is the eighth wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`tools/check_map_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`);
3. **the census**: every read of a map comes out of the data of the port
   (`MAPCENSUS` at the end of a run).

## The format

The files `.VCN` and `.VMP` of the CD are Westwood bitmaps:

| part | meaning |
|-------|-------|
| header | ten bytes: data offset, compression type, image size (32 bits), palette size (16 bits) |
| body | image data compressed with compression 4 (LCW Westwood) |

The engine of the port reads them as bitmaps (`Screen::loadBitmap`), and the
decoded picture is the table of the map of the level
(`LoLEngine::loadLevelGraphics`):

| file | part | meaning |
|------|-------|-------|
| `.VCN` | 0..1 | number of bytes in the offset table |
| | 2.. | offset table |
| | | color table (128 bytes) |
| | | palette (384 bytes) |
| | | map blocks (number of bytes in the offset table multiplied by 32) |
| `.VMP` | 0..1 | number of map values |
| | 2.. | map values (16 bits each) |

The name of the member is the name of the data of the level
(`KEEP.VCN`, `KEEP.VMP`), and the name comes from the script of the level
(the opcode `loadLevelGraphics`).

## What the runtime does now

* **the data of the port** (`tools/build_port_maps.py` writes
  `port/data/maps.json`): the decoded picture of every member, as a string
  of the hexadecimal digits.  The tool decodes the files with the decoder of
  the port itself (`tools/graphics/decode_frame4.py`), refuses a file whose
  compression is not the one it knows, and refuses a file whose picture does
  not hold the table of the map.
* **the runtime reads the data of the port** (`lolcore/data/lol_maps.h` and
  `lolcore/data/lol_maps.cpp`): the index of the run is read once, when the
  engine is set up, and the runtime takes the picture of the member out of
  it.
* **the engine asks for the data, it does not open the file**
  (`LoLEngine::loadLevelBitmap`): the picture of the map goes into the page
  of the screen the way the file of 1994 put it there, and the path of 1994
  (the oracle of the gates, `--no-pack`) still reads the file of the original
  game.

## The measurement

The conversion (the whole corpus):

| | |
|---|---|
| the members of the maps | 26 (13 `.VCN` and 13 `.VMP`) |
| the decoded picture of a member | from 2386 to 63313 bytes |
| the file of the port data | `port/data/maps.json`, 1387952 bytes |

The conversion is checked byte for byte: the decoded picture of every member
of the data of the port is the decoded picture of the file of 1994 (26
members, 0 differences).

The criterion of the wave (the scenario of the operator, the level 1 with the
three clicks in the room of the keep, 80000 iterations):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W18: no file of the maps of the original game was opened: ok
=== the census of the maps
MAPCENSUS: the maps out of the data of the port: 2, the maps out of the file of 1994: 0
the criterion of the wave W18: ok
```

The path of 1994 (the same run with `--no-pack`) is the control: it opens the
files of the original game and reads the maps out of them.

```
openat(AT_FDCWD, "/opt/lol/port/data/KEEP.VCN", O_RDONLY) = -1 ENOENT (No such file or directory)
openat(AT_FDCWD, "/opt/lol/extracted/data/keep.pak/KEEP.VCN", O_RDONLY) = 14
openat(AT_FDCWD, "/opt/lol/port/data/KEEP.VMP", O_RDONLY) = -1 ENOENT (No such file or directory)
openat(AT_FDCWD, "/opt/lol/extracted/data/keep.pak/KEEP.VMP", O_RDONLY) = 14
MAPCENSUS: the maps out of the data of the port: 0, the maps out of the file of 1994: 2
```

The gates of the wave:

```
=== the gate of the wave (the pixels: the new path against the path of 1994)
scene       iter     frames pixels diff      control   the fade
title       200      77     64000  0         27327     outside
chargen     15000    582    64000  0         31880     outside
heroinfo    18500    1078   64000  0         33133     outside
base25000   25100    2062   64000  0         32837     outside
fade        25350    2302   64000  62726     62704     in the fade 6
keep        25500    2429   64000  0         26280     outside
tail        25600    2433   64000  0         27219     outside

=== the gate of the runtime (the scenario of the operator, 85000 iterations)
rc=0
the events of the sound are the same: 26
the check of the runtime of the scripts: ok
```

The gate of the pixels is the check of the conversion itself: the new path
reads the map of the level out of the JSON of the port, and the path of 1994
reads it out of the file of 1994, and the pictures are the same.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of November)
does not go into the level: it stops at the screen of the choice of the hero
and loads no map of any level.  The criterion of the wave uses the scenario
of the operator instead, and the gate of the pixels compares the two paths of
the same build.

The corpus of the 18th of November is still red in two scenes (`chargen`, 1170
different pixels, and `base25000`, 559): the same numbers as in the waves
before this one.

The gate of the runtime (the tempo of the dialogue of the guard) is red for
the build of the wave W16 as well, and two runs of the same build differ the
same way: the time of the game is the known subject of it, and not the wave.

## The credit

The format of the files was read out of the port itself
(`Screen::loadBitmap` and `LoLEngine::loadLevelGraphics`).  The reference
repository <https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no
tool for the files `.VCN` and `.VMP` of the levels.  The decoder of the
compression 4 (`tools/graphics/decode_frame4.py`) was taken from the reference
repository and carries its notice of the copyright in the file itself.  What
the wave takes from the reference is the **approach**: the data of the game is
written down in the data of the port, and the notice of the copyright of the
reference travels with it.  The notice is in `tools/graphics/PROVENANCE.md`
and in `docs/port/notes/REFERENCES.md`.
