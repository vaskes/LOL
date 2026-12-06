# Acceptance of the W8 extraction

The numbers of the last green run. The corpus is the `DATA` directory of the
game (81 `.PAK` files, 290 MB); the tools are in `tools/graphics/`.

## The commands

```sh
python3 tools/graphics/extract_graphics.py game/_iso/DATA game/graphics/png
python3 tools/graphics/check_graphics.py game/_iso/DATA game/graphics/png
python3 tools/graphics/compare_with_port.py game/_iso/DATA game/graphics/png --count 20
# no hard coded path of the reference author in the tools
grep -rn "<the two absolute paths of the reference author>" tools/graphics/   # -> 0 lines
# (the pattern of the wave: the home directory of the reference author and the
#  directory of the game data on the machine of the reference author)
make -f lolcore/Makefile BUILD=build23 -j$(nproc)
python3 lolcore/tools/check_frame_reproducibility.py --frames 600
python3 lolcore/tools/check_independence.py
```

## The counters

| | measured | the baseline |
|---|---|---|
| the PAK corpus | 81 PAKs, 1163 members | 81 PAKs, 1163 members |
| the SHP members | 89 | 89 |
| the SHP frames | 3492 | 3492 |
| the SHP errors | 0 | 0 |
| the WSA members | 241 | 241 |
| the WSA members decoded | 241 | 241 |
| the WSA errors | 0 | 0 |
| the WSA frames | 4480 | - (the baseline counts the members) |
| the PNG files | 7972 | - |
| the PNG bytes | 21134019 | - |
| the manifest rows | 7972 | - |

The metadata of all 241 WSA members (`numFrames`, `width`, `height`, `xAdd`,
`yAdd`, `flags`, `deltaBufSize`) was compared with the baseline of the
reference repository: 0 differences.

## The checks of the PNG files

`check_graphics.py` walks the manifest and checks every row: 7972 rows checked,
7972 pictures rebuilt from the member data and identical to the PNG, 0 failures.

For every picture it checks that

* the width and the height of the PNG are the width and the height of the
  shape header;
* the sha256 of the PNG is the sha256 of the manifest;
* the PNG is an 8 bit RGBA picture;
* the picture is identical, pixel by pixel, to the picture that is rebuilt
  from the member of the `.PAK` file (which also proves that the palette index
  0 is transparent and every other pixel is opaque).

## The comparison with the port

`compare_with_port.py` compares the extracted sprites with the pixels that the
port draws in `Screen::drawShape`
(`lolcore/game/graphics/screen.cpp:1823`), mirrored step by step: the shape
header (screen.cpp:1823-1846), the LCW decompression (screen.cpp:1856-1859),
the line decoding (screen.cpp:2113), the colour table of the shape
(screen.cpp:2338) and the transparency.

20 members of 20 different files were compared, 1 frame of each: 20 compared,
20 identical, 0 different.

## The shapes with the defects of the reference code

The census of the 3492 shapes (the flags of the shape header):

| the flags | the shapes | what it means (the port) |
|---|---|---|
| 0x00 | 314 | the plain shape |
| 0x01 | 2178 | the shape has its own 16 colour table |
| 0x02 | 42 | the payload is not LCW compressed |
| 0x03 | 154 | the own colour table and the uncompressed payload |
| 0x04 | 0 | - |
| 0x05 | 804 | the counted colour table and the LCW compressed payload |

* **Defect (c), the own colour table of a shape**: 3136 of the 3492 shapes
  carry one (the flags & 0x01). The reference code skipped the table over but
  never applied it, so the colours of those 3136 shapes were wrong. The table
  is applied now, like the port does it in its plot functions.
* **Defect (d), the flags & 0x02**: 196 of the 3492 shapes carry this flag.
  The reference code called it a 4bpp mode ("two pixels per byte"), the port
  uses it for "the payload is not LCW compressed, it is the line encoded pixel
  data" (screen.cpp:1856). Measured on those 196 shapes: the line format of
  the port consumes the payload of the shape exactly in 177 cases and stays
  inside the range of the colour table in 133 cases; the 4bpp reading consumes
  it exactly in 9 cases and stays inside the range in 2 cases. The port's
  reading is the one that was implemented - it is also the one that the
  comparison with the port demands (20 of 20 identical).

## The port

| | result |
|---|---|
| `make -f lolcore/Makefile BUILD=build23 -j$(nproc)` | rc=0, no error in the log |
| `lolcore/tools/check_frame_reproducibility.py --frames 600` | rc=0, the frame is reproducible and identical to the oracle's (sha256 071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376) |
| `lolcore/tools/check_independence.py` | rc=0, 0 violations |

Nothing of the port runtime was changed by this wave: the port still reads the
original `.SHP` / `.TIM` / `.CPS` members.
