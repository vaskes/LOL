# W15-SCRIPTS: the data of the scripts comes out of the translation of the port

This is the fifth wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format;
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`), so the conversion did
   not change what the player sees;
3. **the census**: every script of the run comes out of the translation of
   the port (`SCRIPTCENSUS` at the end of a run), and the trace of the
   calls of the engine is the same in the two paths
   (`docs/port/acceptance/check_script_trace.py`).

## The format

A script of the game (`.INF` and `.INI`) is an IFF file of the form
`FORM EMC2` with three chunks:

| the chunk | the meaning |
|----------|-------------|
| `ORDR` | the table of the functions: 16 bit big endian offsets of the words of the table `DATA`, one for every function of the script; the value 0xFFFF means that there is no such function |
| `DATA` | the words of the code of the script: the mask of the trigger of a function stands in the word that the table `ORDR` points at |
| `TEXT` | the table of the strings of the script: 16 bit big endian offsets, and the strings themselves, every one of them ends with a zero byte |

The `.INI` of the level has the chunk `TEXT`, the `.INF` of the level has
none: the strings of the `.INF` are the ones of the level of the player.

Two things of the script are read by the engine, and not by the code of the
script itself:

* **the mask of the trigger** of a function: the word of `DATA` that the
  table `ORDR` points at.  The engine calls the function of the table
  `ORDR` with the flags of the trigger, and the function runs only when the
  mask of the function and the flags have a part in common;
* **the strings** of the script: the engine reads a string of the script by
  its index in the table of the offsets of the chunk `TEXT`
  (the macro `stackPosString` of `lolcore/game/script/script.h`).

## What the runtime does now

The code of the scripts was translated into Lua in the wave W10.5, and the
runtime of the port runs the Lua.  What was still missing was the **data**
of the scripts: the runtime of the Lua read the file of the original game
to get the strings and the masks of the triggers.

* **the data of the script is in the translation** (`tools/script_lua.py`):
  every file of Lua has two new tables, `M.strings` (the names of the chunk
  `TEXT`) and `M.masks` (the mask of the trigger of every function of the
  table `ORDR`).  The tool writes the model of the translation in the header
  of every file it makes: the digest (sha256) of the tool that made it.
* **the runtime does not read the file of the original game**
  (`ScriptRuntime::loadData` of `lolcore/game/script/script_lua.cpp`): the
  runtime builds the data of the script out of the two tables of the
  translation, in the shape the engine expects (`EMCData`): the table of the
  offsets of the strings with the strings themselves, the table of the
  functions of the table `ORDR` and the words of the masks.  The engine
  reads the strings and the masks out of that data, exactly as it read them
  out of the file of 1994.
* **the engine asks for the data, it does not open the file**
  (`LoLEngine::runInitScript`, `LoLEngine::runInfScript` and
  `LoLEngine::initGame` in `lolcore/game/engine/lol.cpp`): the path of the port
  takes the data out of the translation, and the path of 1994 (the oracle
  of the gates, `--script-runtime=emc`) still reads the file of the original game.

The 60 scripts of the game are all of them translated: the 31 `.INF` and the
29 `.INI` of the levels, the items (`ITEM.INF`) and the one time events
(`ONETIME.INF`).

## The measurement

The scripts of the game (the whole corpus):

| | |
|---|---|
| the scripts of the game | 60 (31 `.INF` and 29 `.INI`) |
| the translations | 60 files of Lua, `docs/port/scripts/` |
| the model of the translation | the digest of `tools/script_lua.py` in the header of every file |

The criterion of the wave (the scenario of the operator, the level 1 with
the three clicks in the room of the keep, 80000 iterations):

```
=== the census: the new path (the scripts of the game run in Lua)
rc=0
lolcore: the scripts of the game run in Lua
SCRIPTCENSUS: the scripts out of the translation of the port: 4, the scripts out of the file of 1994: 0
=== the census: the oracle (the scripts of the game run in the EMC of 1994)
rc=0
lolcore: the scripts of the game run in the EMC of 1994
SCRIPTCENSUS: the scripts out of the translation of the port: 0, the scripts out of the file of 1994: 4
=== the trace: the new path
the .INF/.INI that the new path opened: (none)
the opens of the new path: 409 (of which 8 are the files of Lua of the port)
=== the trace: the oracle
the .INF/.INI that the oracle opened:
      1 /opt/lol/extracted/data/l01.pak/LEVEL1.INF
      1 /opt/lol/extracted/data/l01.pak/LEVEL1.INI
      1 /opt/lol/extracted/data/startup.pak/ITEM.INF
      1 /opt/lol/extracted/data/startup.pak/ONETIME.INF
the opens of the oracle: 411 (of which 8 are the files of the scripts of 1994)
```

The four scripts of the run are `ONETIME.INF` (the one time events),
`ITEM.INF` (the things), `LEVEL1.INI` (the start of the level) and
`LEVEL1.INF` (the level itself).  The new path opens **no** file of the
scripts: not one attempt, not one error.  The oracle opens the four files
of the original game, and the four attempts that failed before them (the
resource manager looks into `port/data/` first, and the scripts of 1994 are
not there).  The new path reads the four files of Lua of the port
instead: `docs/port/scripts/ONETIME.INF.lua`, `ITEM.INF.lua`, `LEVEL1.INI.lua` and `LEVEL1.INF.lua`.

The gates of the scripts:

```
=== the gate of the scripts (the trace of the calls)
rc=0
the stop of the script: ok
the scripts: 60, the runs: 3232, the calls of the engine: 3809884
the check of the trace of the scripts: ok
=== the gate of the runtime (the title screen)
rc=0
the events of the sound are the same: 9
the check of the runtime of the scripts: ok
=== the gate of the runtime (the scenario of the operator, 85000 iterations)
rc=0
the events of the sound are the same: 26
the check of the runtime of the scripts: ok
```

The gate of the runtime with the scenario of the operator is the one that
judges the scripts of the level: the two paths (the Lua and the EMC of 1994)
play the same level, and the frames, the sound, the journal and the log of
the two runs have to be the same.  The gate takes the scenario from the
environment (`SCENARIO` and `SCENARIO_ITERATIONS`), and it drops the
lines that are not the game: the trace of the interpreter of the EMC (the
path of the EMC prints every opcode, and the runtime of the Lua has no such
trace) and the census of the run (it counts the data by the path it came
from, so the two paths say different numbers on purpose).

The gate of the wave (the new path against the path of 1994, the seven
scenes) gives the numbers of the waves before it: 0 different pixels in the
six scenes outside the fade and 62726 inside the fade.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of
November) does not go into the level: it stops at the screen of the choice
of the hero, and it loads no script of the level at all.  The scripts are
judged by the scenario of the operator instead (the level 1 with the three
clicks in the room of the keep), and by the gate of the trace, which plays
every function of the table `ORDR` of every script of the game (3232 runs,
3809884 calls of the engine).

The cut of the scenario matters, and the gate says so.  At 60000, 70000,
80000 and 85000 iterations the two paths are the same; at 90000 they are
not, and the difference is in the moment when the dialogue of the guard
ends: the path of the EMC ends the dialogue at the iteration 77955 and the
path of the Lua is still in it at the iteration 80015.  The build of the
wave before this one (`build89`) does the same: the same green at the
same four cuts and the same red at the 90000.  The difference is therefore
not of this wave: it belongs to the model of the time of the game (the
virtual clock and the chains of the cinematics), and it is a task of its
own.

## The credit

The format of the scripts was read out of the port itself
(`EMCInterpreter::load` of `lolcore/game/script/script.cpp`, the chunks of
the IFF of `lolcore/game/script/lol_iff.cpp`, and the macro
`stackPosString` of `lolcore/game/script/script.h`).  The reference
repository <https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no
tool for the scripts of the game: its `tools/` hold the readers of the dialogue,
the music, the tiles and the levels.  What the wave takes from the
reference is the **approach**: the data of the game is written down in the
data of the port, and the notice of the copyright of the reference travels
with it.  No line of the reference was copied here; the notice is in
`tools/graphics/PROVENANCE.md` and in `docs/port/notes/REFERENCES.md`.
