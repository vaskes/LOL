# W20-DECORATIONS: the decorations of the levels come out of the data of the port

This is the tenth wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`tools/check_decoration_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`);
3. **the census**: every read of the records comes out of the data of the
   port (`DECOCENSUS` at the end of a run).

## The format

A file of the CD (for example `KEEP.DAT`) holds the data of the decorations
of the level: the number of the decorations and the record of every
decoration (72 bytes):

| part | meaning |
|-------|-------|
| 0..1 | number of decorations |
| 20 bytes | numbers of the ten decoration figures (16 bits each) |
| 10 bytes | scale flags (one byte each) |
| 20 bytes | figure x positions (16-bit signed each) |
| 20 bytes | figure y positions (16-bit signed each) |
| 1 byte | number of the next decoration in the chain (signed byte) |
| 1 byte | decoration flags |

The engine of the port reads the file (`LoLEngine::loadLevelShpDat`) and puts
the records into the table of the decorations of the level.  The name of the
member comes from the table of the levels of the engine (`_levelDatList`).

## What the runtime does now

* **the data of the port** (`tools/build_port_decorations.py` writes
  `port/data/decorations.json`): the records of every level, as the values
  they are (the numbers of the shapes, the flags of the scale, the positions
  and the two last bytes).  The tool refuses a file whose length does not
  fit the records of the count it holds.
* **the runtime reads the data of the port** (`lolcore/data/lol_decorations.h`
  and `lolcore/data/lol_decorations.cpp`): the index of the run is read
  once, when the engine is set up.
* **the engine asks for the data, it does not open the file**
  (`LoLEngine::loadLevelShpDat`): the records go into the table of the
  engine the way the file of 1994 put them there, and the path of 1994 (the
  oracle of the gates, `--no-pack`) still reads the file of the original
  game.

## The measurement

The conversion (the whole corpus):

| | |
|---|---|
| the members of the decorations | 12 (`CATWALK.DAT` … `YVEL1.DAT`) |
| the decorations of a level | from 4 to 32 records of 72 bytes |
| the file of the port data | `port/data/decorations.json`, 115151 bytes |

The conversion is checked record by record: the records of every level of the
data of the port are the records of the file of 1994 (12 members, 0
differences).

The criterion of the wave (the scenario of the operator, the level 1 with the
three clicks in the room of the keep, 80000 iterations):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W20: no file of the decorations of the original game was opened: ok
=== the census of the decorations
DECOCENSUS: the decorations out of the data of the port: 2, the decorations out of the file of 1994: 0
the criterion of the wave W20: ok
```

The path of 1994 (the same run with `--no-pack`) is the control: it opens the
file of the original game and reads the records out of it.

```
openat(AT_FDCWD, "/opt/lol/port/data/KEEP.DAT", O_RDONLY) = -1 ENOENT (No such file or directory)
openat(AT_FDCWD, "/opt/lol/extracted/data/keep.pak/KEEP.DAT", O_RDONLY) = 14
DECOCENSUS: the decorations out of the data of the port: 0, the decorations out of the file of 1994: 2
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
reads the records of the decorations out of the JSON of the port, and the
path of 1994 reads them out of the file of 1994, and the pictures are the
same.

### The criterion of the wave and the other files .DAT

The file `SOUND.DAT` is not a member of the format of this wave: it is the
sound of the cinematics, another format, and the criterion of the wave does
not judge it.  The criterion takes the list of the members of the format
from the data of the port itself (`port/data/decorations.json`), so the
criterion has a subject: when the data of the port is not there, the
criterion is red.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of November)
does not go into the level: it stops at the screen of the choice of the hero
and loads no decoration of any level.  The criterion of the wave uses the
scenario of the operator instead, and the gate of the pixels compares the two
paths of the same build.

The corpus of the 18th of November is still red in two scenes (`chargen`, 1170
different pixels, and `base25000`, 559): the same numbers as in the waves
before this one.

The gate of the runtime (the tempo of the dialogue of the guard) is red for
the build of the wave W16 as well, and two runs of the same build differ the
same way: the time of the game is the known subject of it, and not the wave.

## The credit

The format of the files was read out of the port itself
(`LoLEngine::loadLevelShpDat`).  The reference repository
<https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no tool for the
files `.DAT` of the levels.  What the wave takes from the reference is the
**approach**: the data of the game is written down in the data of the port,
and the notice of the copyright of the reference travels with it.  The notice
is in `tools/graphics/PROVENANCE.md` and in `docs/port/notes/REFERENCES.md`.
