# W17-WALLS: the walls of the levels come out of the data of the port

This is the seventh wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`tools/check_wall_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`);
3. **the census**: every read of the table of the walls comes out of the
   data of the port (`WALLCENSUS` at the end of a run).

## The format

A file `LEVELxx.WLL` of the CD is the table of the walls of the level:

| part | meaning |
|-------|-------|
| header | two bytes: number of the level's figure list (the level's SHP and DAT list) |
| body | wall records of 12 bytes each |

A record of the table (twelve bytes):

| bytes | meaning | does the engine read it |
|-------|-------|------------------|
| 0..1 | wall number | yes |
| 2 | VMP map value | yes |
| 3 | — | no |
| 4..5 | decoration figure (16-bit signed) | yes |
| 6 | special wall type | yes |
| 7 | — | no |
| 8 | wall flags | yes |
| 9 | — | no |
| 10 | automap data | yes |
| 11 | — | no |

The engine of the port reads the file (`LoLEngine::loadLevelWallData` in
`lolcore/game/engine/scene_lol.cpp`) and puts the values into the arrays of
the walls of the level: `_wllVmpMap`, `_wllShapeMap`, `_specialWallTypes`,
`_wllWallFlags` and `_wllAutomapData`.  The arrays hold 80 walls, and the
number of the wall of a record is the index in them.

## What the runtime does now

* **the data of the port** (`tools/build_port_wll.py` writes
  `port/data/walls.json`): the table of every level, the head and the six
  values of every record that the engine reads.  The tool refuses a file
  whose length does not fit the records of twelve bytes, a file without a
  record, and a file with a wall that the arrays of the engine cannot hold
  (the number of the wall is not below 80).
* **the runtime reads the data of the port** (`lolcore/data/lol_walls.h` and
  `lolcore/data/lol_walls.cpp`): the index of the run is read once, when the
  engine is set up, and the runtime takes the table of the level out of it.
* **the engine asks for the data, it does not open the file**
  (`LoLEngine::loadLevelWallData`): the path of the port takes the table out
  of the data of the port, and the path of 1994 (the oracle of the gates,
  `--no-pack`) still reads the file of the original game.

The number of the shape of the decoration keeps its meaning: a positive
number is the number of the decoration of the level, and a number that is
not positive is the low byte of the field, exactly as the file of 1994 does
it.

## The measurement

The conversion (the whole corpus):

| | |
|---|---|
| the files of the levels | 29 (`LEVEL1.WLL` … `LEVEL29.WLL`) |
| the walls of a level | from 41 to 80 records of six values |
| the file of the port data | `port/data/walls.json`, 31901 bytes |

The conversion is checked byte for byte: the head and every record of every
level of the data of the port are the head and the records of the file of
1994 (29 levels, 0 differences).

The criterion of the wave (the scenario of the operator, the level 1 with the
three clicks in the room of the keep, 80000 iterations):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W17: no file of the walls of the original game was opened: ok
=== the census of the walls
WALLCENSUS: the walls out of the data of the port: 1, the walls out of the file of 1994: 0
the criterion of the wave W17: ok
```

The path of 1994 (the same run with `--no-pack`) is the control: it opens the
file of the original game and reads the walls out of it.

```
openat(AT_FDCWD, "/opt/lol/port/data/LEVEL1.WLL", O_RDONLY) = -1 ENOENT (No such file or directory)
openat(AT_FDCWD, "/opt/lol/extracted/data/l01.pak/LEVEL1.WLL", O_RDONLY) = 14
WALLCENSUS: the walls out of the data of the port: 0, the walls out of the file of 1994: 1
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
```

The gate of the pixels is the check of the conversion itself: the new path
reads the table of the walls out of the JSON of the port, and the path of
1994 reads it out of the file of 1994.  The screens of the two paths are
not only the same picture: outside the fade they are the same bytes (the
sha256 of the screen is the same in six scenes of the seven).

### The gate of the runtime and the time of the game

The gate of the runtime (the scenario of the operator, 85000 iterations) is
red, and it is red for the build of the wave W16 as well:

```
# the build of the wave W16 (build94)
FAIL the logs have 30666 and 30892 lines
FAIL the line 30664 of the log: the EMC says 'PAL: the host got 256 colours at 0: 00 00 00 00 00 00', the Lua says 'TIMInterpreter::cmd_processDialogue(0xADDR)'

# the build of the wave W17 (build95), the first run
FAIL the logs have 30281 and 30894 lines
FAIL the line 30277 of the log: the EMC says 'TIMInterpreter::cmd_continueLoop(0xADDR)', the Lua says 'TIMInterpreter::cmd_processDialogue(0xADDR)'

# the build of the wave W17 (build95), the second run
FAIL the logs have 30894 and 30586 lines
FAIL the line 30582 of the log: the EMC says 'TIMInterpreter::cmd_processDialogue(0xADDR)', the Lua says 'TIMInterpreter::cmd_continueLoop(0xADDR)'
```

The symptom is the known one: the tempo of the dialogue of the guard of the
keep (the interpreter of the EMC and the runtime of the Lua do not finish it
at the same iteration).  It is not the wave: two runs of the **same** build
with the **same** data differ the same way, and the direction of the
difference changes from one run to the next.

```
# two runs of the build of the wave W17, the same data of the port
the lines of the logs: 29147 29403
the logs are NOT the same
the line 29144 : 'TIMInterpreter::cmd_continueLoop(0xADDR)' against 'TIMInterpreter::cmd_processDialogue(0xADDR)'
the journals are the same: True
```

The journal of the run (the progress of the game) is the same in every case,
and the wall data of the port is the same, byte for byte, as the file of
1994.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of November)
does not go into the level: it stops at the screen of the choice of the hero
and loads no wall of any level.  The criterion of the wave uses the
scenario of the operator instead, and the gate of the pixels compares the two
paths of the same build.

The corpus of the 18th of November is still red in two scenes (`chargen`, 1170
different pixels, and `base25000`, 559): the same numbers as in the waves
before this one, and the same numbers on the build of the wave W14.

The gate of the runtime is red for the build of the wave W16 as well, and
two runs of the same build differ the same way: the time of the game is the
known subject of it (the tempo of the dialogue of the guard), and not the
wave.

The check of the palettes of the pack of the PNGs (`pack-reader-check`) is
red since the wave W10.7: the wave does not touch the pack.

## The credit

The format of the files was read out of the port itself
(`LoLEngine::loadLevelWallData`).  The reference repository
<https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no tool for the
files `.WLL` of the levels.  What the wave takes from the reference is the
**approach**: the data of the game is written down in the data of the port,
and the notice of the copyright of the reference travels with it.  The notice
is in `tools/graphics/PROVENANCE.md` and in `docs/port/notes/REFERENCES.md`.
