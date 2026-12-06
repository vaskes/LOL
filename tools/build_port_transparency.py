#!/usr/bin/env python3
"""Build the data of the port for the transparency of the levels: the .TLC
files as a JSON document.

A file LEVELxx.TLC of the CD holds the tables of the transparency of the
level:

    the table of the transparency of the colours (256 bytes) and the table
    of the transparency of the shapes (5120 bytes).

The engine of the port reads the file when the game is the talkie edition
(`LoLEngine::loadLevelGraphics`), and the other editions build the tables
from the palette of the level.

The data of the port holds the tables of every level as a string of the
hexadecimal digits, and the runtime copies them into the tables of the
engine the way the file of 1994 did.  The file of 1994 is not read any more.

The usage:
    python3 tools/build_port_transparency.py --pak-dir game/_iso/DATA \\
        --out port/data/transparency.json
"""

import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
# the index of the PAK files is the tool of the graphics
sys.path.insert(0, os.path.join(HERE, "graphics"))

from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402

# The extension of the members of the wave.
EXTENSION = ".TLC"

# The size of the table of the colours and the size of the table of the
# shapes.
COLOURS = 256
SHAPES = 5120

# The size of the file of the tables of a level.
SIZE = COLOURS + SHAPES


def members(pak_dir, layer_dir):
    """The members of the transparency of the game: the name and the bytes."""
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
                if not name.endswith(EXTENSION):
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

    tables = {}
    errors = []
    for name, (source, raw) in sorted(members(args.pak_dir, args.layer_dir).items()):
        if len(raw) != SIZE:
            # the tables of the engine have a fixed size: a file of another
            # size is not the file of the game
            errors.append("%s (%s): %d bytes" % (name, source, len(raw)))
            continue
        tables[name] = {
            "size": len(raw),
            "data": raw.hex(),
        }
        print("the transparency %-14s %5d bytes (%s)" %
              (name, len(raw), source))

    document = {"version": 1, "transparency": tables}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the members of the transparency: %d" % len(tables))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))


if __name__ == "__main__":
    sys.exit(main())
