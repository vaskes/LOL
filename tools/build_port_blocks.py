#!/usr/bin/env python3
"""Build the data of the port for the blocks of the levels: the .CMZ files
as a JSON document.

A file LEVELxx.CMZ of the CD is a Westwood bitmap: a head of ten bytes (the
offset of the data, the compression, the size of the picture and the size of
the palette) and the data of the picture, compressed with the compression 4
(the LCW of the Westwood).

The engine of the port reads the file as a bitmap, and the decoded picture is
the table of the blocks of the level: a head of six bytes (the length of a
record is in the bytes 4 and 5) and then the record of every one of the 1024
blocks (the four walls of the block).

The data of the port holds the decoded picture of every level as a string of
the hexadecimal digits, and the runtime puts it into the page of the screen
the way the file of 1994 did.  The file of 1994 is not read any more.

The usage:
    python3 tools/build_port_blocks.py --pak-dir game/_iso/DATA \\
        --out port/data/blocks.json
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

# The number of the blocks of a level.
BLOCKS = 1024

# The walls of a block.
WALLS = 4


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


def blocks_of(picture):
    """The table of the blocks: the length of a record and the records."""
    if len(picture) < 6:
        return None
    length = struct.unpack_from("<H", picture, 4)[0]
    if length < WALLS:
        return None
    if len(picture) < 6 + BLOCKS * length:
        return None
    return length


def members(pak_dir, layer_dir):
    """The CMZ members of the game: the name of the member and the bytes."""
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
                if not name.endswith(".CMZ"):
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

    blocks = {}
    errors = []
    for name, (source, raw) in sorted(members(args.pak_dir, args.layer_dir).items()):
        picture = decode(raw)
        if picture is None:
            errors.append("%s (%s)" % (name, source))
            continue
        length = blocks_of(picture)
        if length is None:
            errors.append("%s (%s)" % (name, source))
            continue
        blocks[name] = {
            "size": len(picture),
            "record": length,
            "data": picture.hex(),
        }
        print("the CMZ %-14s %5d bytes, the record of %d bytes (%s)" %
              (name, len(picture), length, source))

    document = {"version": 1, "blocks": blocks}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the CMZ: %d" % len(blocks))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))


if __name__ == "__main__":
    sys.exit(main())
