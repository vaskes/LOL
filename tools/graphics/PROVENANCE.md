# Provenance of `tools/graphics/`

The graphics extraction tools in this directory are derived from an external
reference repository. The original work is credited below; the fixes that were
made to it are listed explicitly.

## The reference

| | |
|---|---|
| URL | <https://github.com/KForestland/lands-of-lore-1-re> |
| commit | `3a7b95c19fb71559975c7d609e7f5c5261057bcd` |
| author | KForestland |
| date of the commit | Sun Mar 29 2026 |
| licence | MIT (see the `LICENSE` file of the reference repository) |

The MIT licence of the reference permits the use, the modification and the
redistribution of the code with the copyright notice. The notice is kept in
this file and in the header of every file that was taken from the reference.

## What was taken from the reference

| file of the reference | file here | what it is used for |
|---|---|---|
| `tools/decode_frame4.py` | `decode_frame4.py` | the LCW (Frame4) decoder |
| `tools/shp_renderer.py` | `shp_renderer.py` | the SHP shape container parser and the sprite renderer |
| `tools/wsa_all_frames_extract.py` | `wsa_all_frames_extract.py` | the WSA member reader and the all frames extractor |
| `tools/wsa_extract.py` | `wsa_extract.py` | the first frame extractor and the WSA inventory |
| `tools/pak_indexer.py` | `pak_indexer.py` | the PAK container indexer |
| `data/pak_index.json` | `baseline/pak_index.json` | the baseline PAK index (81 PAKs, 1163 members) |
| `data/shp_inventory.json` | `baseline/shp_inventory.json` | the baseline SHP inventory (89 members, 3492 shapes) |
| `data/shp_render_results.json` | `baseline/shp_render_results.json` | the baseline SHP render result (89 files, 3492 frames, 0 errors) |
| `data/wsa_inventory.json` | `baseline/wsa_inventory.json` | the baseline WSA inventory (241 members) |

`extract_graphics.py` and `compare_with_port.py` are new files of the port
(executor layer): the first one drives the extraction and writes the
manifest, the second one compares the extracted PNG with the pixels the port
draws.

## The fixes that were made to the reference code

The reference code did not run as it was. The following defects were repaired
against the port's own code (`lolcore/game/graphics/screen.cpp`,
`lolcore/game/graphics/wsamovie.cpp`) and against the upstream ScummVM engine
(`engines/kyra/graphics/screen.cpp`, `engines/kyra/graphics/wsamovie.cpp`),
which are the authority for the file formats:

1. **The import** - `shp_renderer.py` and `wsa_all_frames_extract.py` imported
   `lol1_decode_frame4`, a module that does not exist in the reference
   repository either (the module there is called `decode_frame4.py`). The
   import is now `from decode_frame4 import decode_frame4` and the module
   directory is added to `sys.path` relative to the file itself, so the tools
   work from any working directory.

2. **The hard coded paths** - the constants `PAK_DIR`, `INDEX_FILE`,
   `INVENTORY_FILE`, `OUTPUT_DIR`, `OUTPUT_BASE` and the `sys.path` insertion
   of the home directory of the reference author were replaced by command line
   arguments. The check for the two absolute paths of the reference author
   prints nothing again (see the acceptance section of this file). The one
   absolute path that was left in the baseline data
   (`baseline/pak_index.json`, the `source_path` field) was replaced by a
   pointer to this file.

3. **The own colour table of a shape was skipped but not applied**
   (`shp_renderer.py`) - the reference advanced the data offset by the 16
   bytes of the table but never mapped the pixel indices through it, so the
   colours of 3012 of the 3492 shapes were wrong. The table is applied now,
   exactly like the port does it in its plot functions
   (`lolcore/game/graphics/screen.cpp`: `drawShapePlotType20`,
   `drawShapePlotType37`, `drawShapePlotType52` - `cmd = _dsColorTable[cmd]`).

4. **The line format of the shapes** (`shp_renderer.py`) - the reference
   decoded the shape payload with its own format ("the high bit of a byte
   means: skip that many transparent pixels"). The port and the upstream
   ScummVM use another one ("a zero byte means: skip the number of pixels
   that the next byte names", `Screen::drawShapeProcessLineNoScaleUpwind`,
   `lolcore/game/graphics/screen.cpp:2113`). The port is the authority, so
   the port's format is implemented.

5. **The silent grayscale palette fallback** (`shp_renderer.py`,
   `wsa_all_frames_extract.py`, `wsa_extract.py`) - the reference fell back to
   a gray ramp when it did not find a palette. The real palette is loaded from
   the CPS members of the corpus now; when no palette is found the tools stop
   with an error instead of writing gray pictures.

6. **The shape offsets of a SHP member** (`shp_renderer.py`) - the reference
   took the length of a shape from the next offset of the offset table. The
   port reads the length from the `shapeSize` field of the shape itself
   (`Screen::getShapeSize`, `lolcore/game/graphics/screen_v2.cpp:228`),
   because the shapes of one member may share their data and the offsets are
   not monotonic. With the reference's rule 138 of the 3492 shapes were empty.

7. **The frame offsets of a WSA member** (`wsa_all_frames_extract.py`,
   `wsa_extract.py`) - the reference used the raw offsets as absolute file
   positions. The port subtracts the offset of the frame data block from them
   (`WSAMovie_v2::open`, `lolcore/game/graphics/wsamovie.cpp:444`), so every
   frame of a member with a palette starts 768 bytes later than the raw
   offset says. The reference's "absolute or relative" guess was replaced by
   the port's rule.

8. **The transparency** - the reference wrote RGB pictures. The pictures are
   RGBA now and the palette index 0 is transparent.

9. **The PAK indexer** - the `pak_indexer.py` of the reference is not a PAK
   indexer at all (it is a generic directory scanner that does not even
   produce `data/pak_index.json`). The indexer here implements the container
   format of the port
   (`lolcore/game/resource/resource_intern.cpp:305`, `ResLoaderPak::load`).

## The wave W12: the fonts of the game

The tool `build_port_fonts.py` of the wave W12 (the fonts of the game come
out of the data of the port) is **new code of the port**: the parser of the
FNT of DOS is the parser of the port itself
(`DOSFont::load`, `lolcore/game/graphics/screen.cpp`) written in Python,
and the reference repository has no tool for the fonts at all (its tools
are the ones of the table above and the readers of the dialogue, the music,
the tiles and the levels).

What the wave takes from the reference is the **approach**: the data of the
game is written down in the JSON of the port (the metrics of the fonts) and
in the PNGs (the atlas of the glyphs), and the notice of the copyright of
the reference is in this file and in `docs/port/notes/REFERENCES.md`.

## The wave W13: the cinematics of the game

The tool `build_port_tim.py` of the wave W13 (the cinematics of the game come
out of the data of the port) is **new code of the port**.  The format of the
cinematic was read out of the port itself (`TIMInterpreter::load` and the
commands of `script_lol.cpp`), and the reference repository documents the
same format in its `tools/parse_tim.py` and in its `data/tim_analysis.json`
(the table of the 16 bit words, the entry points of the functions, the
instructions of the length, the delay, the opcode and the parameters).  No
line of the reference was copied here.

## The wave W14: the text of the game

The tool `build_port_text.py` of the wave W14 (the text of the game comes
out of the data of the port) is **new code of the port**.  The format of the
files of the text was read out of the port itself (`LoLEngine::getLangString`
and the two steps of the decoding of the strings, `Util::decodeString1` and
`Util::decodeString2` of `lolcore/game/engine/util.cpp`), and the code page
of the text of the game is the table of the platform
(`lolcore/platform/lol_text.cpp`, the high half of the code page 850).

The reference repository reads the dialogue of the game as well, and writes
the result of that reading down in its `data/dialogue_summary.json`.  What
the wave takes from the reference is the **approach**: the text of the game
is written down in the data of the port (the JSON of the strings, in the
Unicode of the game), and the notice of the copyright of the reference is
in this file and in `docs/port/notes/REFERENCES.md`.  No line of the
reference was copied here.

## The wave W15: the scripts of the game

The translator `tools/script_lua.py` of the wave W15 (the data of the
scripts comes out of the translation of the port) is **new code of the
port**.  The format of the scripts (the IFF `FORM EMC2` with the chunks
`ORDR`, `DATA` and `TEXT`) was read out of the port itself
(`EMCInterpreter::load` of `lolcore/game/script/script.cpp`, the chunks
of the IFF of `lolcore/game/script/lol_iff.cpp` and the macro
`stackPosString` of `lolcore/game/script/script.h`).

The reference repository has no tool for the scripts of the game: its
`tools/` hold the readers of the dialogue, the music, the tiles and the
levels, and nothing of the EMC of the scripts of Lands of Lore.  What the
wave takes from the reference is the **approach**: the data of the game is
written down in the data of the port, and the notice of the copyright of the
reference travels with it.  No line of the reference was copied here.

## The wave W16: the blocks of the levels

The tool `tools/build_port_blocks.py` of the wave W16 (the properties of the
blocks of the levels come out of the data of the port) is **new code of the
port**.  The format of the files `.CMZ` was read out of the port itself: they are
the Westwood bitmaps that `Screen::loadBitmap` reads (the head of ten bytes, the
compression, the size of the picture and the size of the palette), and the
decoded picture is the table of the blocks of the level (the length of a
record is in the bytes 4 and 5, and the record of every block holds the four
walls of the block).

The decoder of the compression 4 is the one of the port
(`tools/graphics/decode_frame4.py`), and that file carries the notice of the
copyright of the reference repository: the decoder itself was taken from it
(MIT).  What the wave takes from the reference is therefore only the
**approach** on top of it: the data of the game is written down in the data
of the port, and the notice of the copyright of the reference travels with
it.

## What was not taken

* No game asset is committed to the repository. The PNG files live in the
  development tree under `game/graphics/png/` and are ignored by git, the
  same way the reference repository keeps its rendered images out of the
  public repository.
* The port runtime is not touched by this wave: it keeps reading the original
  `.SHP` / `.TIM` / `.CPS` members. The integration of the PNG files is a
  separate wave that only starts when the extraction is green.
