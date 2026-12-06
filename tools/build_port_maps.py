#!/usr/bin/env python3
"""Build the data of the port for the maps of the levels: the .VMP and the
.VCN files as a JSON document.

A file of the CD is a Westwood bitmap: a head of ten bytes (the offset of
the data, the compression, the size of the picture and the size of the
palette) and the data of the picture, compressed with the compression 4 (the
LCW of the Westwood).

The engine of the port reads these files as bitmaps, and the decoded picture
is the table of the map of the level:

    the .VCN: the number of the bytes of the table of the shifts, the table
    of the shifts, the table of the colours (128 bytes), the palette (384
    bytes) and the blocks of the map (the number of the bytes of the table
    of the shifts times 32);
    the .VMP: the number of the values of the map and the values themselves
    (16 bits each).

The data of the port holds the decoded picture of every member as a string of
the hexadecimal digits, and the runtime puts it into the page of the screen
the way the file of 1994 did.  The file of 1994 is not read any more.

The usage:
    python3 tools/build_port_maps.py --pak-dir game/_iso/DATA \\
        --out port/data/maps.json
"""

import argparse
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
# the index of the PAK files is the tool of the graphics
sys.path.insert(0, os.path.join(HERE, "graphics"))

from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from decode_frame4 import decode_frame4  # noqa: E402

# The extensions of the members of the wave.
EXTENSIONS = (".VMP", ".VCN")

# The size of the table of the colours and the size of the palette in the
# picture of the .VCN.
COLOURS = 128
PALETTE = 384

# The number of the blocks of the map per byte of the table of the shifts.
BLOCKS_PER_SHIFT = 32


def bitmap_header(raw):
    """The head of the bitmap: the compression, the size and the palette."""
    if len(raw) < 10:
        return None
    comp = raw[2]
    size = struct.unpack_from("<I", raw, 4)[0]
    palette = struct.unpack_from("<H", raw, 8)[0]
    return comp, size, palette


def decode(raw):
    """The decoded picture of the bitmap of the Westwood."""
    head = bitmap_header(raw)
    if not head:
        return None
    comp, size, palette = head
    if comp != 4:
        # the decoder of the port that is here reads the compression 4
        # only: another compression is refused, never guessed
        return None
    data = raw[10 + palette:]
    try:
        picture = decode_frame4(data, size)
    except Exception:
        return None
    if len(picture) != size:
        return None
    return picture


def table_of(name, picture):
    """The table of the map that the picture holds, and its size."""
    if len(picture) < 2:
        return None

    count = struct.unpack_from("<H", picture, 0)[0]

    if name.upper().endswith(".VCN"):
        # the table of the shifts, the table of the colours, the palette and
        # the blocks of the map
        need = 2 + count + COLOURS + PALETTE + count * BLOCKS_PER_SHIFT
        if len(picture) < need:
            return None
        return count

    if name.upper().endswith(".VMP"):
        # the number of the values of the map and the values
        need = 2 + count * 2
        if len(picture) < need:
            return None
        return count

    return None


def members(pak_dir, layer_dir):
    """The members of the maps of the game: the name and the bytes."""
    index = build_index(pak_dir)
    prefixes = []
    if layer_dir:
        merge_layer(index, layer_dir)
        prefixes.append(
            os.path.basename(os.path.normpath(layer_dir)).upper() + "/")

    found = {}
    for pak in ordered_paks(index, prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not name.endswith(EXTENSIONS):
                    continue
                if name in found:
                    continue
                handle.seek(entry["offset"])
                found[name] = (pak, handle.read(entry["size"]))

    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True,
                        help="the directory of the PAK files")
    parser.add_argument("--layer-dir", default=None,
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument("--out", required=True,
                        help="the file of the data of the port")
    args = parser.parse_args(argv)

    maps = {}
    errors = []
    for name, (source, raw) in sorted(members(args.pak_dir, args.layer_dir).items()):
        picture = decode(raw)
        if picture is None:
            errors.append("%s (%s)" % (name, source))
            continue
        count = table_of(name, picture)
        if count is None:
            errors.append("%s (%s)" % (name, source))
            continue
        maps[name] = {
            "size": len(picture),
            "count": count,
            "data": picture.hex(),
        }
        print("the map %-14s %5d bytes, %d values (%s)" %
              (name, len(picture), count, source))

    document = {"version": 1, "maps": maps}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the members of the maps: %d" % len(maps))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))


if __name__ == "__main__":
    sys.exit(main())
