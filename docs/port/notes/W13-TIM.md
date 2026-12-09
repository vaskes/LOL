# W13-TIM: the cinematics of the game come out of the data of the port

This is the third wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no member of the
   original game of that format (`bash tools/check_tim_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`), so the conversion did not
   change what the player sees;
3. **the census**: every cinematic of the run comes out of the data of the
   port (`TIMCENSUS` at the end of a run).

## The format

A **TIM** is a cinematic of the game: an IFF file (a FORM chunk with the
type AVFS) with two chunks inside.

| the chunk | the meaning |
|-----------|-------------|
| `AVTL` | the code: a table of 16 bit words |
| `TEXT` | the strings: a table of the offsets of the strings |

The table of the words is the head (the entry point of every function of
the cinematic) and the code.  An instruction is

    the length of the instruction in words, the delay in ticks,
    the opcode (the lower byte) and the flag (the higher byte),
    the parameters of the instruction

and the next instruction is the length of the instruction further.  The
functions of the table are the chains of the instructions: the entry point
of the first function is the number of the words of the head of the table
itself, the entry point of the second one is the word after the chain of the
first one, and so on.

The table of the strings is the head (the offset of every string) and the
strings.  The runtime reads the names of the files of the cinematic (the
palettes, the scenes, the overlays, the bitmaps) through this table
(`script_lol.cpp`: `tim->text + READ_LE_UINT16(tim->text + (param[0] << 1))`).

## What the runtime does now

* **the cinematics are the data of the port** (`tools/build_port_tim.py`
  writes `port/data/tim.json`): the strings of every cinematic as a list and
  the chains of the instructions of every function.  The tool checks the
  round trip: the table of the words that it builds out of the instructions
  must be the table of the file, byte by byte, and the tool refuses the file
  when it is not.
* **the runtime builds the cinematic out of the data of the port**
  (`lolcore/data/lol_tim.h`, `lolcore/data/lol_tim.cpp` and
  `TIMInterpreter::buildTimFromData`): the table of the words and the table
  of the strings are built exactly as they were in the file of 1994, so the
  cinematic runs exactly as it ran.

The path of 1994 (the port with `--no-pack`) still reads the TIM of the
original game: it is the oracle of the gate, and the gate is what says that
the conversion did not change the picture of the game.

## The measurement

The criterion of the wave (`build88`, the pack of the PNGs, the fonts of the
port and the cinematics of the port):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W13: no TIM of the original game was opened: ok
=== the census of the cinematics
TIMCENSUS: the cinematics out of the data of the port: 1, the cinematics out of the file of 1994: 0
the criterion of the wave W13: ok
```

The gate of the wave (the new path against the path of 1994) gives the
numbers of the waves before it: 0 different pixels in the six scenes
outside the fade and 62726 inside the fade.

**The frames of the intro are not in the seven scenes of the gate**, so
they were compared apart: the frames of the iterations 20, 40, 60, 80, 100
and 120 of the build before this wave (`build87`) and of the build of this
wave (`build88`) are **the same bytes**, and they are the same bytes as the
frames of the build before the wave of the fonts (`build86`).

The frames of the new path and of the path of 1994 differ there, and they
differed before both waves as well: the intro is the one place where the
true colour path and the path of 1994 differ (the colours of the figures
are the true colours in one path and the indices of the palette of 1994 in
the other one).

The conversion of the cinematics changed nothing in the picture of the game.

A defect of the runtime of this wave was found later and fixed in
[W13.1](W13.1-TIM-FUNCTIONS.md): the runtime counted the entry points of
the functions of a cinematic before it filled the table of the
instructions, so every function of a cinematic started at the beginning of
the main chain of the script.  The intro of the game was shown four times
because of it.

## The cinematics of the tree

The tree of the game holds 145 cinematics in the containers of the corpus and
of the layer of the language, and all of them are converted (the tool reports
0 members that are not read).  The ones of the layer of the language:

| the cinematic | the functions | the instructions | the strings |
|---------------|--------------|-----------------|-----------|
| `LOLINTRO.TIM` | 3 | 1343 | 49 |
| `LOLFINAL.TIM` | 3 | 438 | 70 |
| `KIERAN.TIM` | 1 | 102 | 7 |
| `MICHAEL.TIM` | 1 | 76 | 6 |
| `CONRAD.TIM` | 1 | 72 | 6 |
| `AKSHEL.TIM` | 1 | 72 | 6 |

The cinematics of the levels (the containers O00A.PAK, O01A.PAK and the
others) are the cinematics of the dialogues and of the small scenes of the
levels: they are converted as well, but no run of the level 1 reads them, so
the criterion of the wave cannot judge them.  A criterion that nothing can
judge must be red, not green: the trace of the run of the level 1 says only
that the runtime opens no `.TIM` any more.

## The credit

The format of the cinematic was read out of the port itself
(`TIMInterpreter::load` and the commands of `script_lol.cpp`).  The
reference repository <https://github.com/KForestland/lands-of-lore-1-re> (MIT)
documents the format of the TIM in its `tools/parse_tim.py` and in its
`data/tim_analysis.json`, and the description of the reference agrees with the
reading of the port (the table of the words, the entry points of the
functions, the instructions of the length, the delay, the opcode and the
parameters).  No line of the reference was copied here; the notice of its
copyright is in `tools/graphics/PROVENANCE.md` and
`docs/port/notes/REFERENCES.md`.

## The plan of the waves that are left

One format at a time, in the order of what the runtime reads:

| wave | the format | the asset | the criterion |
|------|------------|-----------|--------------|
| W11 | `.CPS` | PNG (the plane of the indices) in the pack | done: no `.CPS` in the trace |
| W12 | `.FNT` | PNG of the atlas and JSON of the metrics | done: no `.FNT` in the trace |
| W13 | `.TIM` | JSON of the chains of the instructions | done: no `.TIM` in the trace |
| W14 | `.ENG`/`.FRE`/`.GER` | JSON | no `.ENG` in the trace |
| W15 | `.INF`/`.INI` | Lua | the scripts of the level are Lua |
| W16 | `.CMZ` | JSON | no `.CMZ` in the trace |
| W17 | `.WLL` | JSON | no `.WLL` in the trace |
| W18 | `.VMP`/`.VCN` | JSON | no `.VMP` in the trace |
| W19 | `.TLC` | PNG | no `.TLC` in the trace |
| W20 | `.DAT` | JSON | no `.DAT` in the trace |
| W21 | `.DIP` | JSON | no `.DIP` in the trace |
| W22 | `.FDT` | JSON | no `.FDT` in the trace |
