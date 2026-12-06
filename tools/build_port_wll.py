#!/usr/bin/env python3
"""Build the data of the port for the walls of the levels: the .WLL files as
a JSON document.

A file LEVELxx.WLL of the CD is a table of the walls of the level: a head of
two bytes (the number of the shape list of the level, the list of the SHP
and of the DAT of the level) and then the records of the walls, twelve bytes
every:

    the index of the wall (16 bit little endian), the value of the map of
    the VMP, the shape of the decoration (16 bit little endian), the special
    type of the wall, the flags of the wall, the data of the automap

The bytes that the engine does not read are not in the data of the port: the
records of the data of the port hold the six values that the engine uses.

The usage:
    python3 tools/build_port_wll.py --pak-dir game/_iso/DATA \\
        --out port/data/walls.json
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

# The size of a record of the table of the walls.
RECORD = 12

# The number of the walls of a level (the arrays of the engine).
WALLS = 80


def parse(raw):
    """The head of the table and the records of the walls."""
    if len(raw) < 2 or (len(raw) - 2) % RECORD:
        return None

    head = struct.unpack_from("<H", raw, 0)[0]
    records = []
    pos = 2
    while pos + RECORD <= len(raw):
        index = struct.unpack_from("<H", raw, pos)[0]
        vmp = raw[pos + 2]
        shape = struct.unpack_from("<h", raw, pos + 4)[0]
        special = raw[pos + 6]
        flags = raw[pos + 8]
        automap = raw[pos + 10]
        if index >= WALLS:
            # the arrays of the engine hold 80 walls: a bigger index is a
            # file that is not the one of the game
            return None
        records.append([index, vmp, shape, special, flags, automap])
        pos += RECORD

    if not records:
        return None

    return {"head": head, "records": records}


def members(pak_dir, layer_dir):
    """The WLL members of the game: the name of the member and the bytes."""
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
                if not name.endswith(".WLL"):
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

    walls = {}
    errors = []
    for name, (source, raw) in sorted(members(args.pak_dir, args.layer_dir).items()):
        data = parse(raw)
        if data is None:
            errors.append("%s (%s)" % (name, source))
            continue
        walls[name] = data
        print("the WLL %-14s %3d walls, the list %d (%s)" %
              (name, len(data["records"]), data["head"], source))

    document = {"version": 1, "wll": walls}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the WLL: %d" % len(walls))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))


if __name__ == "__main__":
    sys.exit(main())
