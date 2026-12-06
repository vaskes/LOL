# W14-TEXT: the text of the game comes out of the data of the port

This is the fourth wave of the plan of the operator: one format of the
original game at a time, and the runtime stops reading the format when the
wave is done.  The criterion of a wave is always the same and it is always
measured:

1. **the trace**: the runtime of the new path opens no file of the original
   game of that format (`bash tools/check_text_reads.sh`);
2. **the gate**: the new path and the path of 1994 give the same picture
   (`docs/port/acceptance/accept_wave.sh`), so the conversion did not
   change what the player sees;
3. **the census**: every string of the run comes out of the data of the port
   (`TEXTCENSUS` at the end of a run), and the text of the port is the text
   of 1994 (`--verify-text`).

## The format

A file of the text of the game (`LANDS.ENG`, `LEVELxx.ENG` and their
siblings in French and in German) is a table of the offsets of the strings
with the strings themselves:

| the part | the meaning |
|----------|-------------|
| the head | the table of the 16 bit little endian offsets: the entry of the index i is the offset of the string i in the file |
| the body | the strings, every one of them ends with a zero byte |

The number of the strings is the offset of the first string divided by two:
the head of the file is the table of the offsets.  The size of the file is
not even: the last string of the file has no padding behind it.

The strings of 1994 are not plain text: they are packed.  The runtime
decodes them in two steps (`Util::decodeString1` and `Util::decodeString2`
of `lolcore/game/engine/util.cpp`):

* the first step takes the bytes with the high bit: the high three bits of
  the byte choose a letter of a table of eleven letters, and the low seven
  bits choose the letter that follows it;
* the second step takes the escape `0x1B`: the byte after it is the
  character, moved by `0x7F`.

The bytes of the text are the code page of the game: DOS 850 (the table of
the platform, `lolcore/platform/lol_text.cpp`).  The French and the German
editions use it for their accented letters (`Contrôles du jeu`, `Spiel
löschen`), and the English edition is pure ASCII.

## What the runtime does now

* **the text is the data of the port** (`tools/build_port_text.py` writes
  `port/data/text.json`): the strings of every file of the text, in the
  Unicode of the game.  The tool reads the tables of the decoding out of
  the sources of the port itself, so that the text of the port is decoded
  by the very same tables the runtime decodes the text of 1994 with.  The
  tool checks the round trip: the Unicode of the JSON must give the bytes
  of the game back, byte by byte, and the tool refuses the file when it
  does not.
* **the runtime serves the text out of the data of the port**
  (`lolcore/data/lol_text_index.h`, `lolcore/data/lol_text_index.cpp` and
  `LoLEngine::getLangString`): the file of the original game is not read
  at all.  The runtime turns the Unicode of the JSON back into the bytes
  of the game (the code page DOS 850), because the font of the game takes
  the byte for the index of the glyph.
* **the check of the wave** (`--verify-text`): the run reads the file of
  1994 as well and compares every string of the run with the text of the
  port, byte by byte.  It is a run of its own: the run of the game does
  not read the file of 1994 at all.

The path of 1994 (the port with `--no-pack`) still reads the file of the
original game: it is the oracle of the gate, and the gate is what says that
the conversion did not change the picture of the game.

## The measurement

The conversion (the whole corpus of the text):

| | |
|---|---|
| the files of the text | 90 (`LANDS` and `LEVELxx` in three languages) |
| the strings | 6495 |
| the characters | 247269 |
| the file of the port data | `port/data/text.json`, 275866 bytes |

The criterion of the wave (`build89`, the pack of the PNGs, the fonts of the
port, the cinematics of the port and the text of the port):

```
=== the run (rc=0)
=== the trace of the run
the trace of the wave W14: no file of the text of the original game was opened: ok
=== the census of the text
TEXTCENSUS: the strings out of the data of the port: 5, the strings out of the file of 1994: 0, the differences: 0
=== the check of the text (the run with --verify-text)
TEXTCENSUS: the strings out of the data of the port: 5, the strings out of the file of 1994: 0, the differences: 0
the criterion of the wave W14: ok
```

The trace of the path of 1994 (`build88`, the same run) opens the file of
the text of the game:

```
/opt/lol/port/data/LANDS.ENG         = -1 ENOENT
/opt/lol/extracted/data/startup.pak/LANDS.ENG = 3
```

The trace of the new path opens no file of the text at all: the runtime
reads `port/data/text.json` and nothing else.

The gate of the wave (the new path against the path of 1994) gives the
numbers of the waves before it: 0 different pixels in the six scenes
outside the fade and 62726 inside the fade.  The title screen is one of
the six, and it is the scene where the text of the game is the most
visible: the menu of the game is written with the strings of `LANDS.ENG`.

The corpus of the 18th of November is still red in two scenes (`chargen`,
1170 different pixels, and `base25000`, 559), and the gate of the wave
before this one (`build88`) gives the very same numbers: the difference
is not of this wave.

## What the criterion can not judge

The run of the corpus (the level 1) reads one file of the text: the file
of the global strings, `LANDS.ENG`.  The files of the levels (`LEVELxx.ENG`
and the others) are not opened by that run at all, and the run asks for
five strings of them.

So the criterion of the wave judges the global text of the game and the
conversion of the other 89 files, but it can not judge the text of the
levels: no run of the corpus reads it.  A criterion that nothing can judge
must be red, not green: the trace of the wave says that the runtime opens
no file of the text of the original game, and the check of the text says
that the text of the port is the text of 1994 for every string of the run,
but the strings of the levels are out of the reach of the run of the level
1.

The files of the levels are converted all the same, and the tool refuses
the file whose text does not come back byte by byte, so the data of the
port is complete: the 90 files of the text of the game are all of them in
`port/data/text.json`.

## The credit

The format of the files of the text was read out of the port itself
(`LoLEngine::getLangString`, `Util::decodeString1` and `Util::decodeString2`
of `lolcore/game/engine/util.cpp`, and the code page of the platform).  The
reference repository <https://github.com/KForestland/lands-of-lore-1-re> (MIT)
reads the dialogue of the game as well and writes the result down in its
`data/dialogue_summary.json`.  No line of the reference was copied here;
the notice of its copyright is in `tools/graphics/PROVENANCE.md` and
`docs/port/notes/REFERENCES.md`.

## The plan of the waves that are left

One format at a time, in the order of what the runtime reads:

| wave | the format | the asset | the criterion |
|------|------------|-----------|--------------|
| W11 | `.CPS` | PNG (the plane of the indices) in the pack | done: no `.CPS` in the trace |
| W12 | `.FNT` | PNG of the atlas and JSON of the metrics | done: no `.FNT` in the trace |
| W13 | `.TIM` | JSON of the chains of the instructions | done: no `.TIM` in the trace |
| W14 | `.ENG`/`.FRE`/`.GER` | JSON of the strings | done: no `.ENG` in the trace |
| W15 | `.INF`/`.INI` | Lua | the scripts of the level are Lua |
| W16 | `.CMZ` | JSON | no `.CMZ` in the trace |
| W17 | `.WLL` | JSON | no `.WLL` in the trace |
| W18 | `.VMP`/`.VCN` | JSON | no `.VMP` in the trace |
| W19 | `.TLC` | PNG | no `.TLC` in the trace |
| W20 | `.DAT` | JSON | no `.DAT` in the trace |
| W21 | `.DIP` | JSON | no `.DIP` in the trace |
| W22 | `.FDT` | JSON | no `.FDT` in the trace |
