#!/usr/bin/env python3
"""Build the data of the port for the fonts: the metrics of the fonts of the
game in a JSON document and the glyphs of every font in an atlas of PNGs.

The font of the game is a font of DOS (the format of the system of DOS, the
signature 0x0500 at the offset 2).  The runtime does not read it any more:
it reads the metrics of the font out of the data of the port and the glyphs
out of the atlas of the PNGs.

The file of DOS holds:

    offset 2   the signature, 0x0500
    offset 4   the offset of the descriptor
    offset 6   the offset of the table of the offsets of the bitmaps
    offset 8   the offset of the table of the widths
    offset 12  the offset of the table of the heights

and the descriptor holds:

    descriptor + 3   the number of the glyphs, less one
    descriptor + 4   the height of the cell of a glyph
    descriptor + 5   the width of the cell of a glyph

The bitmap of a glyph is a picture of four bits per pixel: the lower nibble
of a byte is the left pixel of the pair, the higher one is the right pixel.
The rows of the bitmap are the rows of the table of the heights: the first
of the two entries of a glyph is the number of the rows of the cell above
the bitmap, the second one is the number of the rows of the bitmap itself.

The index of a pixel is the index of the colour map of the text, not a
colour: the text of the game is drawn in the colours of the moment, and
the runtime gives the colour of the index with the colour map of the
screen.  The atlas of a font holds the indices therefore: the red channel
of a pixel is the index of the colour map of the pixel, and the alpha is
255 (the pixel is drawn, and the index tells the colour of it).

The metrics of a glyph are six numbers: the width of the glyph, the rows of
the cell above the bitmap, the rows of the bitmap, the place of the glyph
in the atlas (the x and the y) and the flag that the file of 1994 had a
bitmap for this glyph.  The flag is not the same as the width: a glyph of
the width of 5 and no bitmap is not drawn at all, and the layout of the
text keeps its width.

The usage:
    python3 tools/graphics/build_port_fonts.py --pak-dir game/_iso/DATA \
        --layer-dir game/_iso/DATA/ENG --out port/data/fonts.json
"""

import argparse
import hashlib
import json
import os
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402

TOOL_NAME = "tools/graphics/build_port_fonts.py"

FNT_SIGNATURE = 0x0500

# The width of the atlas of a font.  The atlas is a shelf of the glyphs:
# the glyphs are put side by side, and a new row is started when the row
# is full.
ATLAS_WIDTH = 256


def png_bytes(width, height, rgba):
    """Encode an RGBA buffer as a PNG (the colour type 6, 8 bit)."""
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        raw += rgba[y * width * 4:(y + 1) * width * 4]

    def chunk(tag, payload):
        return (struct.pack(">I", len(payload)) + tag + payload
                + struct.pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def parse_fnt(raw):
    """The metrics and the bitmaps of a font of DOS.

    None when the file is not a font of DOS.
    """
    if len(raw) < 16:
        return None

    if struct.unpack_from("<H", raw, 2)[0] != FNT_SIGNATURE:
        return None

    desc = struct.unpack_from("<H", raw, 4)[0]
    if desc + 6 > len(raw):
        return None

    count = raw[desc + 3] + 1
    cell_width = raw[desc + 5]
    cell_height = raw[desc + 4]

    offsets_at = struct.unpack_from("<H", raw, 6)[0]
    widths_at = struct.unpack_from("<H", raw, 8)[0]
    heights_at = struct.unpack_from("<H", raw, 12)[0]

    if offsets_at + 2 * count > len(raw):
        return None

    glyphs = []
    for code in range(count):
        width = raw[widths_at + code] if widths_at + code < len(raw) else 0
        top = raw[heights_at + 2 * code] if heights_at + 2 * code < len(raw) else 0
        height = raw[heights_at + 2 * code + 1] if heights_at + 2 * code + 1 < len(raw) else 0
        offset = struct.unpack_from("<H", raw, offsets_at + 2 * code)[0]

        # The font of 1994 draws nothing when the glyph has no bitmap or
        # when it has no width: the glyph is there, but nothing of it is
        # drawn.
        present = offset != 0 and width != 0

        pixels = []
        if present and height > 0:
            # The bytes of a row of the bitmap are the bytes of the pair
            # of the pixels: the row of the bitmap of 1994 ends where the
            # row of the file ends, and the next row starts at the next
            # byte.
            stride = (width + 1) // 2
            for row in range(height):
                line = []
                for i in range(width):
                    at = offset + row * stride + i // 2
                    byte = raw[at] if at < len(raw) else 0
                    line.append(byte >> 4 if (i & 1) else byte & 0x0F)
                pixels.append(line)

        glyphs.append({"width": width, "top": top, "height": height,
                        "present": present, "pixels": pixels})

    return {"cell_width": cell_width, "cell_height": cell_height,
            "glyphs": glyphs}


def build_atlas(font):
    """The places of the glyphs in the atlas and the pixels of the atlas.

    The atlas is a shelf: the glyphs are put side by side, and a new row
    is started when the row is full.  The pixels of the atlas are the
    indices of the colour map of the glyphs.
    """
    places = []
    x = 0
    y = 0
    row_height = 0

    for glyph in font["glyphs"]:
        if not glyph["present"] or not glyph["width"] or not glyph["height"]:
            places.append((0, 0))
            continue
        if x + glyph["width"] > ATLAS_WIDTH:
            x = 0
            y += row_height
            row_height = 0
        places.append((x, y))
        x += glyph["width"]
        row_height = max(row_height, glyph["height"])

    width = 0
    height = 0
    for glyph, (gx, gy) in zip(font["glyphs"], places):
        if not glyph["present"] or not glyph["width"] or not glyph["height"]:
            continue
        width = max(width, gx + glyph["width"])
        height = max(height, gy + glyph["height"])

    pixels = bytearray(width * height * 4)
    for glyph, (gx, gy) in zip(font["glyphs"], places):
        if not glyph["present"]:
            continue
        for row, line in enumerate(glyph["pixels"]):
            for col, index in enumerate(line):
                at = ((gy + row) * width + gx + col) * 4
                pixels[at] = index
                pixels[at + 3] = 255

    return width, height, bytes(pixels), places


def font_members(pak_dir, layer_dir):
    """The fonts of the game: the name of the member and the bytes of it.

    The containers are read in the order the engine opens them, so the
    first copy of a member is the copy the runtime reads.  The fonts that
    are loose files of the tree of the game come after the containers.
    """
    index = build_index(pak_dir)
    layer_prefixes = []
    if layer_dir:
        merge_layer(index, layer_dir)
        layer_prefixes.append(
            os.path.basename(os.path.normpath(layer_dir)).upper() + "/")

    found = {}

    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not name.endswith(".FNT"):
                    continue
                if name in found:
                    continue
                handle.seek(entry["offset"])
                found[name] = (pak, handle.read(entry["size"]))

    for directory in [layer_dir, pak_dir]:
        if not directory or not os.path.isdir(directory):
            continue
        for name in sorted(os.listdir(directory)):
            if not name.upper().endswith(".FNT"):
                continue
            path = os.path.join(directory, name)
            if not os.path.isfile(path):
                continue
            key = name.upper()
            if key in found:
                continue
            with open(path, "rb") as handle:
                found[key] = (path, handle.read())

    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True,
                        help="the directory of the PAK files")
    parser.add_argument("--layer-dir", default=None,
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument("--out", required=True,
                        help="the file of the data of the port")
    parser.add_argument("--atlas-dir", default=None,
                        help="the directory of the atlases (next to the file)")
    args = parser.parse_args(argv)

    atlas_dir = args.atlas_dir
    if not atlas_dir:
        atlas_dir = os.path.join(
            os.path.dirname(os.path.abspath(args.out)), "fonts")

    os.makedirs(atlas_dir, exist_ok=True)

    fonts = {}
    errors = []
    for name, (source, raw) in sorted(font_members(args.pak_dir, args.layer_dir).items()):
        font = parse_fnt(raw)
        if font is None:
            errors.append("%s (%s)" % (name, source))
            continue

        width, height, pixels, places = build_atlas(font)

        atlas = "fonts/%s.png" % os.path.splitext(name)[0]
        png = png_bytes(width, height, pixels)
        with open(os.path.join(atlas_dir, os.path.basename(atlas)), "wb") as handle:
            handle.write(png)

        metrics = []
        for glyph, (gx, gy) in zip(font["glyphs"], places):
            metrics.append([glyph["width"], glyph["top"], glyph["height"],
                            gx, gy, 1 if glyph["present"] else 0])

        fonts[name] = {
            "cell_width": font["cell_width"],
            "cell_height": font["cell_height"],
            "atlas": atlas,
            "sha256": hashlib.sha256(png).hexdigest(),
            "metrics": metrics,
        }

        drawn = sum(1 for glyph in font["glyphs"] if glyph["present"])
        print("the font %-14s %3d glyphs (%3d with a bitmap), the cell %2dx%2d, "
              "the atlas %3dx%3d, %s" %
              (name, len(font["glyphs"]), drawn, font["cell_width"],
               font["cell_height"], width, height, source))

    document = {"version": 1, "fonts": fonts}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the fonts: %d" % len(fonts))
    print("the members that are not fonts of DOS: %d %s" %
          (len(errors), sorted(errors)[:8]))
    print("the file of the port data: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
