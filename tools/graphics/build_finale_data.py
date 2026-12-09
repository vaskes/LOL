#!/usr/bin/env python3
"""Build the data of the port for the finale of the game.

The finale of the game (the cinematic of the end of the game) reads four
members of the original delivery:

  * BLEND.TAB and BLEND2.TAB: the tables of the overlay of the fade of a
    scene of the finale;
  * CREDITS.TXT: the text of the credits;
  * MONSTERS.PAL: the palette of the monsters of the credits.

The data of the port holds them, and the runtime serves them out of it: the
files of the original game are not read any more (the wave W10.17).

This tool writes those members into one file of the port data:

    port/data/finale.json

    {
      "version": 1,
      "overlays": {"BLEND.TAB": "<base64 of the bytes of the file>",
                   "BLEND2.TAB": "<base64 of the bytes of the file>"},
      "credits": "<base64 of the bytes of the file>",
      "monsters_palette": "<base64 of the bytes of the file>"
    }

The usage:
    python3 tools/graphics/build_finale_data.py --pak-dir game/_iso/DATA \
        --layer-dir game/_iso/DATA/ENG --out port/data/finale.json
"""

import argparse
import base64
import hashlib
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from pak_indexer import index_pak  # noqa: E402

# The tables of the overlay of the finale: the files of the layer of the
# language (they are not in a container of the game).
OVERLAYS = ["BLEND.TAB", "BLEND2.TAB"]

# The members of the container of the finale.
FINALE_CONTAINER = "FINALE2.PAK"
CREDITS = "CREDITS.TXT"
MONSTERS = "MONSTERS.PAL"


def member_bytes(pak_path, name):
    """The bytes of a member of a container of the game."""
    with open(pak_path, "rb") as f:
        data = f.read()

    for entry in index_pak(pak_path):
        if entry["name"].upper() != name.upper():
            continue

        return data[entry["offset"]:entry["offset"] + entry["size"]]

    raise SystemExit("the member %s is not in the container %s" % (name, pak_path))


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pak-dir", required=True,
                        help="the directory of the containers of the delivery")
    parser.add_argument("--layer-dir", required=True,
                        help="the directory of the layer of the language")
    parser.add_argument("--out", required=True,
                        help="the file of the data of the port to write")
    args = parser.parse_args()

    overlays = {}
    for name in OVERLAYS:
        path = os.path.join(args.layer_dir, name)
        if not os.path.isfile(path):
            raise SystemExit("the file %s is not there" % path)

        with open(path, "rb") as f:
            data = f.read()

        overlays[name] = base64.b64encode(data).decode("ascii")
        print("the overlay %s: %d bytes, the digest %s" % (name, len(data), digest(data)))

    pak = os.path.join(args.layer_dir, FINALE_CONTAINER)
    if not os.path.isfile(pak):
        raise SystemExit("the container %s is not there" % pak)

    credits = member_bytes(pak, CREDITS)
    print("the text of the credits: %d bytes, the digest %s" % (len(credits), digest(credits)))

    monsters = member_bytes(pak, MONSTERS)
    print("the palette of the monsters: %d bytes, the digest %s" % (len(monsters), digest(monsters)))

    document = {
        "version": 1,
        "overlays": overlays,
        "credits": base64.b64encode(credits).decode("ascii"),
        "monsters_palette": base64.b64encode(monsters).decode("ascii"),
    }

    with open(args.out, "w") as f:
        json.dump(document, f, indent=1, sort_keys=True)
        f.write("\n")

    print("the data of the finale is written: %s" % args.out)


if __name__ == "__main__":
    main()
