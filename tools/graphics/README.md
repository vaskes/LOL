# tools/graphics/ - the graphics of the game as PNG files

The extraction of the Lands of Lore (DOS) graphics: every sprite of every
`.SHP` member and every frame of every `.WSA` member becomes one PNG file.
Nothing of the port runtime is touched: the port keeps reading the original
`.SHP` / `.TIM` / `.CPS` members. The integration of the PNG files into the
port is a separate wave that only starts when this extraction is green.

The code is derived from an external reference repository; what was taken,
what was changed and why is written down in [PROVENANCE.md](PROVENANCE.md).

## The tools

| tool | what it does |
|---|---|
| `pak_indexer.py` | indexes the `.PAK` containers (the format of `ResLoaderPak::load`) |
| `decode_frame4.py` | the LCW decoder (`Screen::decodeFrame4`) |
| `shp_renderer.py` | the `.SHP` shape container parser and the sprite renderer |
| `wsa_all_frames_extract.py` | the `.WSA` member reader and the all frames extractor |
| `wsa_extract.py` | the first frame of every `.WSA` member and the WSA inventory |
| `extract_graphics.py` | the entry point: extracts everything and writes the manifest |
| `check_graphics.py` | checks every PNG against the manifest and the member data |
| `compare_with_port.py` | compares the extracted sprites with the pixels the port draws |

## The usage

```sh
python3 tools/graphics/extract_graphics.py <dir-with-PAKs> <out-dir>
```

The corpus is the `DATA` directory of the game (81 `.PAK` files, 290 MB). The
output is

```
<out-dir>/SHP/<MEMBER>/frame_000.png ...   one PNG per sprite
<out-dir>/WSA/<MEMBER>/frame_000.png ...   one PNG per animation frame
<out-dir>/manifest.tsv                     one row per PNG
<out-dir>/summary.json                     the counters of the run
```

The member names are the names the game uses (`GUARD.SHP`, `BEZEL.WSA`, ...):
the name of the member is the provenance of the picture, no synthetic ids are
generated.

The manifest has one row per PNG:

```
pak  member  frame  png  width  height  sha256_png  sha256_palette
palette_source  member_offset  member_size  flags  tool  tool_commit
```

`member_offset` and `member_size` are the position of the member inside its
`.PAK` file, `sha256_palette` is the checksum of the palette the picture was
rendered with (the own palette of the member for a `.WSA` with a palette, the
palette of the first `.CPS` member of the corpus otherwise), `tool` and
`tool_commit` name the tool and the commit of the reference repository it is
based on.

The PNG files are the content of Westwood: they live in the development tree
(`game/graphics/png/`) and are ignored by git. Only the tools, the baselines
and the manifest are committed.

## The acceptance

```sh
# the extraction itself
python3 tools/graphics/extract_graphics.py game/_iso/DATA game/graphics/png

# every PNG against the manifest and the member data
python3 tools/graphics/check_graphics.py game/_iso/DATA game/graphics/png

# 20 sprites of 20 different members against the pixels the port draws
python3 tools/graphics/compare_with_port.py game/_iso/DATA game/graphics/png --count 20

# no hard coded path of the reference author in the tools
grep -rn "<the two absolute paths of the reference author>" tools/graphics/   # -> 0 lines
# (the pattern of the wave: the home directory of the reference author and the
#  directory of the game data on the machine of the reference author)

# the port is not broken
make -f lolcore/Makefile BUILD=build23 -j$(nproc)
python3 lolcore/tools/check_frame_reproducibility.py --frames 600
python3 lolcore/tools/check_independence.py
```

The numbers of the last green run are in [ACCEPTANCE.md](ACCEPTANCE.md).
