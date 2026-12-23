# W16-BLOCKS: the properties of the blocks of the levels come out of the data of the port

This is the sixth wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`tools/check_block_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`);
3. **the census**: every read of the properties of the blocks comes out of the
   data of the port (`BLOCKCENSUS` at the end of a run).

## The format

A file `LEVELxx.CMZ` of the CD is a Westwood bitmap:

| part | meaning |
|-------|-------|
| header | ten bytes: data offset, compression type, image size (32 bits), palette size (16 bits) |
| body | image data compressed with compression 4 (LCW Westwood) |

The engine of the port reads the file as a bitmap (`Screen::loadBitmap`), and the
decoded picture is the table of the blocks of the level:

| part | meaning |
|-------|-------|
| header | six bytes; block record length — in bytes 4 and 5 |
| body | block records: 1024 records of 4 bytes each (four walls of the block) |

The engine reads the walls of the blocks out of that table
(`LoLEngine::loadBlockProperties`), and the same table is the data of the
save files of the game (`LoLEngine::getBlockFileData`).

## What the runtime does now

* **the data of the port** (`tools/build_port_blocks.py` writes
  `port/data/blocks.json`): the decoded picture of every level, as a string of
  the hexadecimal digits.  The tool decodes the files with the decoder of the
  port itself (`tools/graphics/decode_frame4.py`) and refuses a file whose
  compression is not the one it knows, and a file whose table does not hold
  the 1024 blocks.
* **the runtime reads the data of the port** (`lolcore/data/lol_blocks.h` and
  `lolcore/data/lol_blocks.cpp`): the index of the run is read once, when the
  engine is set up, and the runtime takes the bytes of the level out of it.
* **the engine asks for the data, it does not open the file**
  (`LoLEngine::loadBlockProperties` and `LoLEngine::getBlockFileData` in
  `lolcore/game/engine/scene_lol.cpp`): the path of the port takes the bytes out of
  the data of the port, and the path of 1994 (the oracle of the gates,
  `--no-pack`) still reads the file of the original game.

## The measurement

The conversion (the whole corpus):

| | |
|---|---|
| the files of the levels | 29 (`LEVEL1.CMZ` … `LEVEL29.CMZ`) |
| the decoded picture of a level | 4102 bytes (the head of six bytes and 1024 records of four bytes) |
| the file of the port data | `port/data/blocks.json`, 249592 bytes |

The criterion of the wave (the scenario of the operator, the level 1 with the
three clicks in the room of the keep, 80000 iterations):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W16: no file of the blocks of the original game was opened: ok
=== the census of the blocks
BLOCKCENSUS: the blocks out of the data of the port: 1, the blocks out of the file of 1994: 0
the criterion of the wave W16: ok
```

The path of 1994 (the same run with `--no-pack`) is the control: it opens the file
of the original game and reads the blocks out of it.

```
      1 "/opt/lol/extracted/data/l01.pak/LEVEL1.CMZ"
      1 "/opt/lol/port/data/LEVEL1.CMZ"        (not found: the search goes first in port/data)
BLOCKCENSUS: the blocks out of the data of the port: 0, the blocks out of the file of 1994: 1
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
reads the properties of the blocks out of the JSON of the port, and the path
of 1994 reads them out of the file of 1994, and the pictures are the same.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of November)
does not go into the level: it stops at the screen of the choice of the hero
and loads no block of any level.  The criterion of the wave uses the
scenario of the operator instead, and the gate of the pixels compares the two
paths of the same build.

The corpus of the 18th of November is still red in two scenes (`chargen`, 1170
different pixels, and `base25000`, 559): the same numbers as in the waves before
this one, and the same numbers on the build of the wave W14.

## The credit

The format of the files was read out of the port itself
(`Screen::loadBitmap` and `LoLEngine::loadBlockProperties`).  The reference
repository <https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no
tool for the files `.CMZ` of the levels.  The decoder of the compression 4
(`tools/graphics/decode_frame4.py`) was taken from the reference repository and
carries its notice of the copyright in the file itself.  What the wave takes
from the reference is the **approach**: the data of the game is written down
in the data of the port, and the notice of the copyright of the reference
travels with it.  The notice is in `tools/graphics/PROVENANCE.md` and in
`docs/port/notes/REFERENCES.md`.
