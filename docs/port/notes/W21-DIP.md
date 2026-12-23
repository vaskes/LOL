# W21-DIP: the text of the cinematics comes out of the data of the port

This is the eleventh wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`tools/check_dip_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`) and the same game
   (`docs/port/acceptance/check_script_runtime.py`);
3. **the census**: every read of the text comes out of the data of the port
   (`DIPCENSUS` at the end of a run).

## The format

A file of the CD (for example `LOLINTRO.DIP`) holds the text of the strings
of a cinematic: the table of the offsets of the strings and the strings
themselves.

| part | meaning |
|-------|-------|
| 2 bytes per line | line offset from the start of the file (16 bits, little endian) |
| lines | text, each line terminated by a null byte |

The first word of the table is the size of the table (two bytes per string),
and it is the offset of the first string as well: the table of 1994 is read
as it is, without a header.  The runtime of the cinematics reads the file
(`TIMInterpreter::setLangData`) and shows the text through the table
(`TIMInterpreter::getTableEntry`: the word of the number of the string is
the offset of the string).

The name of the file is the same in every language of the game: the layer of
the language (`ENG`, `FRE`, `GER`) holds its own copy of the file, and
the runtime takes the copy of the language of the run.  The data of the port
keeps the same rule: the strings of every language lie under the name of the
file.

## What the runtime does now

* **the data of the port** (`tools/build_port_dip.py` writes
  `port/data/dip.json`): the strings of every file of the text, in every
  language of the game, in Unicode.  The bytes of the strings are the code
  page of the game (Latin-1, the code page of the Western European
  editions), and the JSON holds the characters they stand for: the round trip
  is exact, and the English text holds bytes over `0x7F` as well.
* **the runtime reads the data of the port** (`lolcore/data/lol_dip.h` and
  `lolcore/data/lol_dip.cpp`): the index of the run is read once, when the
  engine is set up, and the file of 1994 is rebuilt out of the strings of the
  JSON (the table of the offsets and the strings, exactly as they were laid
  out in 1994).
* **the engine asks for the data, it does not open the file**
  (`TIMInterpreter::setLangData`): the new path takes the rebuilt file, and
  the path of 1994 (the oracle of the gates, `--no-pack`) still reads the
  file of the original game.

The name of the member is the name of the file of the game
(`LOLINTRO.DIP`, `LOLFINAL.DIP`), and the runtime asks the index for it,
the same way it asks the resource for it.

## The measurement

The conversion (the whole corpus):

| | |
|---|---|
| the members of the text | 3 (`HISTORY.DIP`, `LOLFINAL.DIP`, `LOLINTRO.DIP`) |
| the languages | 3 (`en`, `fr`, `de`), 9 files |
| the strings of a file | from 20 to 72 |
| the file of the port data | `port/data/dip.json`, 18851 bytes |

The conversion is checked byte by byte: the file of 1994, rebuilt out of the
JSON of the port, is the file of 1994 (9 files, 0 differences).

The criterion of the wave (the scenario of the operator, the level 1 with the
three clicks in the room of the keep, 80000 iterations):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W21: no file of the text of the cinematics of the original game was opened: ok
=== the census of the text of the cinematics
DIPCENSUS: the text of the cinematics out of the data of the port: 2, the text of the cinematics out of the file of 1994: 0
the criterion of the wave W21: ok
```

The path of 1994 (the same run with `--no-pack`) is the control: it opens the
file of the original game and reads the text out of it.

```
openat(AT_FDCWD, "/opt/lol/port/data/LOLINTRO.DIP", O_RDONLY) = -1 ENOENT (No such file or directory)
openat(AT_FDCWD, "/opt/lol/extracted/data/eng/startup.pak/LOLINTRO.DIP", O_RDONLY) = 3
DIPCENSUS: the text of the cinematics out of the data of the port: 0, the text of the cinematics out of the file of 1994: 2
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
rebuilds the file of the text out of the JSON of the port, and the path of
1994 reads the file of 1994, and the text on the screen is the same.

## What the criterion can not judge

The corpus of the waves before this one (the level 1 of the 18th of November)
does not go into the level: it stops at the screen of the choice of the hero
and shows no cinematic of the text.  The criterion of the wave uses the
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
(`TIMInterpreter::setLangData` and `TIMInterpreter::getTableEntry`).  The
reference repository <https://github.com/KForestland/lands-of-lore-1-re>
(MIT) has no tool for the files `.DIP` of the text.  What the wave takes
from the reference is the **approach**: the data of the game is written down
in the data of the port, and the notice of the copyright of the reference
travels with it.  The notice is in `tools/graphics/PROVENANCE.md` and in
`docs/port/notes/REFERENCES.md`.
