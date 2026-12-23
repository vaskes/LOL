# W22-FILEDATA: the list of the files of the game comes out of the data of the port

This is the twelfth wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`tools/check_filedata_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`);
3. **the census**: every read of the list comes out of the data of the port
   (`FDTCENSUS` at the end of a run).

## The format

The file `FILEDATA.FDT` holds the list of the files of the disc: the name of
every file of the game, in the order of the disc.

| part | meaning |
|-------|-------|
| 4 bytes | offset of the file name from the start of the file (32 bits, little endian) |
| 16 bytes | record reserved (the engine does not read them) |
| file tail | file names, each terminated by a null byte |

Every record is 20 bytes long, and the list ends with a word of zero.  The
names themselves lie at the end of the file, one after another, and the record
holds the offset of the name.

The runtime of the game reads the file when the level starts
(`LoLEngine::go` -> `Resource::loadFileList`) and loads the archives of the
game out of it: only the names that end with `.PAK` are loaded, the rest of
the list is the list of the files of the disc (the files `.TLK`, the files of
the levels, the files of the cinematics).

The CD edition of the game is the "talkie" edition (`flags.isTalkie = true`
in `port/src/port/main.cpp`, the detection table of upstream), and only that
edition reads the list: the floppy edition takes its list from the tables of
the engine instead.

## What the runtime does now

* **the data of the port** (`tools/build_port_filedata.py` writes
  `port/data/filedata.json`): the names of the files of the disc, in the
  order of the disc.
* **the runtime reads the data of the port** (`lolcore/data/lol_filedata.h`
  and `lolcore/data/lol_filedata.cpp`): the index of the run is read once,
  when the engine is set up.
* **the engine asks for the data, it does not open the file**
  (`LoLEngine::go`): the list of the port is given to the loader of the
  archives of the game, and the path of 1994 (the oracle of the gates,
  `--no-pack`) still reads the file of the original game.

The loader of the archives walks the list backwards, so the list of the port
is given to it upside down: the archives are loaded in the order of the disc,
the same way the file of 1994 loaded them.

## The measurement

The conversion (the whole corpus):

| | |
|---|---|
| the files of the disc | 1274 names |
| the archives of the game | 81 files `.PAK` |
| the file of the port data | `port/data/filedata.json`, 17025 bytes |

The conversion is checked name by name: the list of the port is the list of
the file of 1994, the same names in the same order (1274 names, 0
differences).

The criterion of the wave (the scenario of the operator, the level 1 with the
three clicks in the room of the keep, 80000 iterations):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W22: no file of the list of the files of the original game was opened: ok
=== the census of the list of the files of the game
FDTCENSUS: the list of the files of the game out of the data of the port: 1, the list of the files of the game out of the file of 1994: 0
the criterion of the wave W22: ok
```

The path of 1994 (the same run with `--no-pack`) is the control: it opens the
file of the original game and reads the list out of it.

```
openat(AT_FDCWD, "/opt/lol/extracted/data/filedata.fdt/filedata.fdt", O_RDONLY) = 15
FDTCENSUS: the list of the files of the game out of the data of the port: 0, the list of the files of the game out of the file of 1994: 1
```

The archives of the game are the same ones: the run of the new path loads
the same 93 archives as the run of the path of 1994, with the same members
(the lists of the archives of the two runs are the same).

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
takes the list of the archives out of the JSON of the port, and the path of
1994 takes it out of the file of 1994, and the archives of the game are the
same ones, in the same order.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of November)
does not go into the level: it stops at the screen of the choice of the hero
and loads no list of the files of the game.  The criterion of the wave uses
the scenario of the operator instead, and the gate of the pixels compares the
two paths of the same build.

The corpus of the 18th of November is still red in two scenes (`chargen`, 1170
different pixels, and `base25000`, 559): the same numbers as in the waves
before this one.

## The credit

The format of the file was read out of the port itself
(`Resource::loadFileList` and `LoLEngine::go`).  The reference repository
<https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no tool for the
file `FILEDATA.FDT`.  What the wave takes from the reference is the
**approach**: the data of the game is written down in the data of the port,
and the notice of the copyright of the reference travels with it.  The notice
is in `tools/graphics/PROVENANCE.md` and in `docs/port/notes/REFERENCES.md`.
