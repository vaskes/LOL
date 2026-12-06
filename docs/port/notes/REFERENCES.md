# The repositories we study

The port of Lands of Lore does not start from nothing: there are two public
repositories that solve close tasks.  They are listed here with their
licences, so that nobody copies a byte from them without knowing what the
licence says, and so that we do not write the same thing twice.

Both of them are kept outside of the tree of the port, in `/opt/refs/`, only
to read them:

```
/opt/refs/lands-of-lore-1-re   the clone of the first one
/opt/refs/open-lands           the clone of the second one
```

They are not a part of the port, and they are not published with it.

## https://github.com/KForestland/lands-of-lore-1-re

```
the licence:  MIT (LICENSE, 1056 bytes)
the commit:   3a7b95c, 2026-03-29, "Add LoL1 example images"
```

A study of the formats of Lands of Lore: the PAK archives, the WLL files, the
TIM images, the dialogue and the music.  What is useful for us is the way it
reads the formats and the JSON it writes down:

```
data/shp_render_results.json    the shapes of the scenes
data/wll_parsed.json            the WLL files
data/pak_index.json             the index of the PAK archives
data/dialogue_summary.json      the dialogue
data/tim_analysis.json          the TIM images
data/music_inventory.json       the music
data/wsa_inventory.json         the WSA files
data/shp_inventory.json         the shapes
data/wall_type_analysis.json    the walls
data/tileset_mapping.json       the tilesets
```

What we take from it: the approach, and the knowledge that the formats can be
read at all.  What we do not take: its data.  The JSON it writes holds the
content of the original game, and the content of the original game does not
go into the tree of the port.  If a piece of its code is ever copied, the
notice of the copyright has to go with it.

**The wave W13 (the cinematics of the game).**  The reference documents the
format of the TIM in its `tools/parse_tim.py` and in its
`data/tim_analysis.json`: the table of the 16 bit words, the entry points of
the functions, the instructions of the length, the delay, the opcode and the
parameters.  The description of the reference agrees with the reading of the
port (`TIMInterpreter::load`), and the parser of the wave is the port's own,
written in Python.  What the wave takes from the reference is the approach:
the data of the game is written down in the data of the port, and the notice
of the copyright of the reference travels with it.

**The wave W14 (the text of the game).**  The reference reads the dialogue
of the game as well and writes the result down in its
`data/dialogue_summary.json`.  The format of the files of the text (the
table of the offsets of the strings with the strings themselves, and the two
steps of the decoding of the strings) is the reading of the port
(`LoLEngine::getLangString` and `Util::decodeString1`), and the parser of
the wave is the port's own, written in Python.  What the wave takes from
the reference is the approach: the text of the game is written down in the
data of the port, as the text of the game in Unicode, and the notice of the
copyright of the reference travels with it.

**The wave W16 (the blocks of the levels).**  The reference has no tool for
the files `.CMZ` of the levels: its `tools/` hold the readers of the dialogue,
the music, the tiles and the levels, and nothing of the Westwood bitmaps of
the blocks.  The format of the files was read out of the port
(`Screen::loadBitmap` and `LoLEngine::loadBlockProperties`), and the tool of the wave
is the port's own, written in Python.  The decoder of the compression 4
(`tools/graphics/decode_frame4.py`) was taken from the reference repository (MIT)
and carries its notice of the copyright: the file of it is in the tree of
the port with the notice in it.

**The wave W15 (the scripts of the game).**  The reference has no tool
for the scripts of the game: its `tools/` hold the readers of the dialogue,
the music, the tiles and the levels, and nothing of the EMC of the scripts of
Lands of Lore.  The format of the scripts (the IFF `FORM EMC2` with the
chunks `ORDR`, `DATA` and `TEXT`) is the reading of the port
(`EMCInterpreter::load` of `lolcore/game/script/script.cpp`), and the
translator of the wave is the port's own, written in Python.  What the wave
takes from the reference is the approach: the data of the game is written
down in the data of the port (the strings and the masks of the triggers of
the scripts are in the Lua of the port), and the notice of the copyright of
the reference travels with it.

**The wave W12 (the fonts of the game).**  The reference has no tool for
the fonts: its `tools/` hold the readers of the dialogue, the music, the
tiles and the levels, and nothing of the FNT of DOS.  The parser of the
font of the wave is the parser of the port itself (`DOSFont::load`) written
in Python, so no line of the reference was copied here.  What the wave
takes from the reference is the approach of the waves that came before it:
the data of the game is written down in the data of the port (the JSON of
the metrics) and in the pictures of the atlas (the PNGs), and the notice of
the copyright of the reference travels with it.

## https://github.com/smgtoxa/open-lands

```
the licence:  GNU GPLv3 (LICENSE, 35149 bytes) -- not MIT
the commit:   c2e5884, 2026-10-19, "Open Lands 0.4.0"
```

A port of Lands of Lore to the browser and to C#.  It solves the same task as
we do with the static tables of the engine:

```
Legacy/LolCore/static-data.json   28 800 bytes
```

It holds the tables of the engine as JSON, under the names of its own
(`History`, `IngameSfxFiles`, `MusicTrackMap`, `ExpRequirements`,
`MonsterModifiers1` to `MonsterModifiers4` and others), the bytes of the
tables as numbers.  It shows that the task is solved and how the result looks.

It documents the same problem in `docs/port/BUGS-vs-ScummVM.md` (around the
line 100): the tables of `kyra.dat` (the modifiers of the monsters, the table
of the experience, the map of the music, the index of the sfx) are missing
from its checkout, because the repository does not hold `kyra.dat` at all.

**The licence is GPLv3, not MIT.**  It is compatible with our GPLv3, but if a
piece of its code is ever copied into the port, its notice of the copyright
has to be kept, and the NOTICE of the project has to be mentioned.

What we take from it: the approach, the shape of the result, the names of the
problems.  What we do not take: its data.  Its `static-data.json` is derived
from the original game; our JSON is extracted from our own `KYRA.DAT`, and
the two files are not the same thing.  Our JSON is the one that belongs to
our tree, with our own names and our own format: see
`docs/port/notes/KYRA-JSON.md`.
