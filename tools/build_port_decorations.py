#!/usr/bin/env python3
"""Build the data of the port for the decorations of the levels: the .DAT
files as a JSON document.

A file of the CD (for example KEEP.DAT) holds the data of the decorations of
the level: the number of the decorations and the record of every decoration:

    the numbers of the ten shapes of the decoration (16 bits each), the ten
    flags of the scale (a byte each), the ten positions of the shapes (16
    bits with a sign each) on the x and on the y, the number of the next
    decoration of the chain (a byte with a sign) and the flags of the
    decoration (a byte).

The engine of the port reads the file (LoLEngine::loadLevelShpDat) and puts
the records into the table of the decorations of the level.

The data of the port holds the records of every level, and the runtime puts
them into the table of the engine the way the file of 1994 did.  The file of
1994 is not read any more.

The usage:
    python3 tools/build_port_decorations.py --pak-dir game/_iso/DATA \\
        --out port/data/decorations.json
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

# The extension of the members of the wave.
EXTENSION = ".DAT"

# The number of the shapes of a decoration.
SHAPES = 10

# The size of the record of a decoration.
RECORD = SHAPES * 2 + SHAPES + SHAPES * 2 + SHAPES * 2 + 2


def records(raw):
    """The records of the decorations of a level."""
    if len(raw) < 2:
        return None

    count = struct.unpack_from("<H", raw, 0)[0]
    if len(raw) != 2 + count * RECORD:
        # the file of the game holds the records of the count: a file of
        # another size is not the file of the game
        return None

    out = []
    pos = 2
    for _ in range(count):
        shape = list(struct.unpack_from("<%dH" % SHAPES, raw, pos))
        pos += SHAPES * 2
        scale = list(raw[pos:pos + SHAPES])
        pos += SHAPES
        x = list(struct.unpack_from("<%dh" % SHAPES, raw, pos))
        pos += SHAPES * 2
        y = list(struct.unpack_from("<%dh" % SHAPES, raw, pos))
        pos += SHAPES * 2
        nxt = struct.unpack_from("<b", raw, pos)[0]
        pos += 1
        flags = raw[pos]
        pos += 1

        out.append({
            "shape": shape,
            "scale": scale,
            "x": x,
            "y": y,
            "next": nxt,
            "flags": flags,
        })

    return out


def members(pak_dir, layer_dir):
    """The members of the decorations of the game: the name and the bytes."""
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

    decorations = {}
    errors = []
    for name, (source, raw) in sorted(members(args.pak_dir, args.layer_dir).items()):
        data = records(raw)
        if data is None:
            errors.append("%s (%s)" % (name, source))
            continue
        decorations[name] = {"count": len(data), "records": data}
        print("the decorations %-14s %3d records (%s)" %
              (name, len(data), source))

    document = {"version": 1, "decorations": decorations}
    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    print("the members of the decorations: %d" % len(decorations))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))


if __name__ == "__main__":
    sys.exit(main())
