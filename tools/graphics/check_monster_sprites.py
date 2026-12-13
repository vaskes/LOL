#!/usr/bin/env python3
"""The gate of the whole sprites of the monsters (the wave W42.18).

The pack of the PNGs holds the whole sprite of every subclass of every
monster of the game: the monster and the equipment of its slots, in every
bank of the palette of the monster.  The engine of 1994 drew the monster and
then the equipment of every slot over it.

This tool rebuilds the whole sprites out of the data of the game (the SHP of
the monster and the picture of its palette) and compares them with the
pictures of the pack: the pack must hold the picture of the engine of 1994,
byte for byte.

    python3 tools/graphics/check_monster_sprites.py --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG --pack game/graphics/png \\
        --palettes port/data/pack-palettes.json \\
        --monsters docs/port/census/monsters.tsv \\
        --data port/data/graphics-index.json
"""

import argparse
import base64
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from build_pack_colours import png_bytes, frame_rgba  # noqa: E402
from monster_sprites import monster_frames, read_spawn_keys  # noqa: E402
from pak_indexer import build_index, merge_layer  # noqa: E402


def read_monsters(path):
    """The members that are the monsters of the game: every member is named
    once, even when the scripts of the game load it in two slots of the
    monster."""
    members = set()
    if not path or not os.path.exists(path):
        return sorted(members)

    with open(path) as handle:
        handle.readline()
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 1 or not row[0]:
                continue
            members.add(row[0].upper())
    return sorted(members)


def member_bytes(index, pak_dir, name):
    """The bytes of the member of the corpus."""
    for pak in sorted(index["pak_files"]):
        path = os.path.join(pak_dir, pak)
        if not os.path.exists(path):
            continue
        for entry in index["pak_files"][pak]["entries"]:
            if entry["name"].upper() == name:
                with open(path, "rb") as handle:
                    handle.seek(entry["offset"])
                    return handle.read(entry["size"])
    return None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--extra-pak-dir", action="append", default=[])
    parser.add_argument("--pack", default="game/graphics/png")
    parser.add_argument("--palettes", default="port/data/pack-palettes.json")
    parser.add_argument("--monsters", default="docs/port/census/monsters.tsv")
    parser.add_argument("--monster-keys", default="docs/port/census/monster-keys.tsv")
    parser.add_argument("--data", default="port/data/graphics-index.json")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir)
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)

    table = json.load(open(args.palettes))
    document = json.load(open(args.data))
    monsters = document.get("monsters", {})

    members = read_monsters(args.monsters)
    monster_keys = read_spawn_keys(args.monster_keys)
    if not monster_keys:
        print("ERROR: the table of the keys of the monsters is not there: %s" %
              args.monster_keys, file=sys.stderr)
        return 1
    problems = 0
    pictures = 0
    sprites = 0

    for name in members:
        raw = member_bytes(index, args.pak_dir, name)
        if raw is None:
            print("PROBLEM: %s is not in the delivery" % name)
            problems += 1
            continue

        frames, info = monster_frames(raw, monster_keys.get(name))
        if frames is None:
            print("PROBLEM: %s does not decode as a monster" % name)
            problems += 1
            continue

        entry = monsters.get(name)
        if entry is None:
            print("PROBLEM: %s is not in the data of the port" % name)
            problems += 1
            continue

        if entry.get("groups") != info["groups"] or \
                entry.get("poses") != info["poses"] or \
                entry.get("banks") != info["banks"] or \
                entry.get("sequences") != info["sequences"]:
            print("PROBLEM: the data of the port and the data of the game do not "
                  "agree about %s" % name)
            problems += 1
            continue

        palette_id = table["members"].get(name)
        if palette_id is None:
            print("PROBLEM: %s has no palette in the pack" % name)
            problems += 1
            continue

        pal = base64.b64decode(table["palettes"][palette_id])
        colors = [(pal[i * 3], pal[i * 3 + 1], pal[i * 3 + 2]) for i in range(256)]

        directory = os.path.join(args.pack, "SHP", name)
        if not os.path.isdir(directory):
            print("PROBLEM: the pack holds no picture of %s" % name)
            problems += 1
            continue

        # The pictures of the member: the copy of the container that the
        # engine reads is at the top of the directory of the member, and the
        # copies of the other containers are in a directory of their own.
        stored = sorted(f for f in os.listdir(directory)
                        if f.startswith("frame_") and f.endswith(".png"))
        if len(stored) != len(frames):
            print("PROBLEM: %s holds %d pictures, the game asks for %d" %
                  (name, len(stored), len(frames)))
            problems += 1
            continue

        for number, (width, height, plane) in enumerate(frames):
            path = os.path.join(directory, "frame_%03d.png" % number)
            if not os.path.exists(path):
                print("PROBLEM: %s is not in the pack" % path)
                problems += 1
                continue

            with open(path, "rb") as handle:
                data = handle.read()
            rgba = frame_rgba(plane, width, height, colors)
            if png_bytes(width, height, rgba) != data:
                print("PROBLEM: the picture %s is not the picture of the game" % path)
                problems += 1
                continue
            pictures += 1

        sprites += len(frames)

    print("the whole sprites of the monsters: %d members, %d pictures, %d problems" %
          (len(members), pictures, problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
