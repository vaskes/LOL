#!/usr/bin/env python3
"""The map of the scenes of the game (the wave W34).

The port has no palette.  The picture of a member of the pack is baked
with the palette that was in force when the game drew the member, and the
key of the palette names its source:

  * the name of the scene ("KEEP"): the palette of the scene is the
    palette of the bitmap of the level of 1994 (the .VCN), and the port
    copies it into the palette of the screen when the scene is loaded;
  * "own:MEMBER": the member carries a palette of its own (a bitmap, an
    animation) and published it into the palette of the screen;
  * the name of a file of a palette of the game ("SWAMPICE.COL");
  * "boot": the palette of the screen when the game starts (the black one).

This tool writes the map of the scenes: the members of the pack that the
game draws in a scene, and the palette of the scene.  The map is read out
of the files of the original delivery:

  * the .INI of a level (an IFF form) names the scene of the level and the
    shapes of the level and of the scene;
  * the .PAK of a scene holds the shapes of the scene.

The palette of the scene is the palette of the .VCN of the scene: the
data of the port holds the decoded picture of the bitmap of 1994, and the
palette of the scene is the 384 bytes that follow the table of the
shifts and the table of the colours.

Usage:
    python3 tools/graphics/scene_map.py --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG --maps port/data/maps.json \\
        --out tools/graphics/scene_map.tsv
"""

import argparse
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402

TOOL_NAME = "tools/graphics/scene_map.py"


def iff_chunks(data):
    """The chunks of an IFF form: the pairs (the tag, the payload).

    The form of a level is not a plain IFF: the tag of the form is eight
    bytes long ("EMC2ORDR") and eight bytes of the header follow it, so
    the chunks are found by their tag.
    """
    chunks = []
    if len(data) < 12 or data[:4] != b"FORM":
        return chunks
    pos = 0
    while True:
        pos = data.find(b"TEXT", pos)
        if pos < 0:
            break
        if pos + 8 > len(data):
            break
        size = struct.unpack_from(">I", data, pos + 4)[0]
        if size and pos + 8 + size <= len(data):
            chunks.append(("TEXT", data[pos + 8:pos + 8 + size]))
        pos += 4
    return chunks


def text_strings(payload):
    """The strings of the chunk TEXT of an .INI of a level.

    The chunk holds a count, a table of offsets and the names.  The names
    are the tail of the chunk: every byte of the names is a letter, a
    digit, a dot or a zero.
    """
    def named(byte):
        return (65 <= byte <= 90) or (48 <= byte <= 57) or byte in (46, 95, 45) or byte == 0

    start = len(payload)
    while start > 0 and named(payload[start - 1]):
        start -= 1
    strings = []
    for part in payload[start:].split(b"\x00"):
        if not part:
            continue
        try:
            strings.append(part.decode("latin-1"))
        except Exception:
            pass
    return strings


def scene_palette(maps, scene):
    """The palette of a scene: the 384 bytes of the .VCN of the scene."""
    entry = maps.get(scene.upper() + ".VCN")
    if not entry:
        return None
    data = bytes.fromhex(entry["data"])
    if len(data) < 4:
        return None
    shift = struct.unpack_from("<H", data, 0)[0]
    offset = 2 + shift + 128
    if offset + 384 > len(data):
        return None
    return data[offset:offset + 384]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--extra-pak-dir", action="append", default=[])
    parser.add_argument("--maps", default="port/data/maps.json")
    parser.add_argument("--out", required=True)
    parser.add_argument("--index", default=None)
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))
    layer_prefixes = []
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + "/")

    raw_of = {}
    pak_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        for entry in info["entries"]:
            name = entry["name"].upper()
            if name in raw_of:
                continue
            path = info.get("path") or os.path.join(args.pak_dir, pak)
            with open(path, "rb") as handle:
                handle.seek(entry["offset"])
                raw_of[name] = handle.read(entry["size"])
            pak_of[name] = pak

    maps = {}
    if os.path.exists(args.maps):
        maps = json.load(open(args.maps)).get("maps", {})

    # The .INI of every level: the scene of the level and its shapes.
    scenes = {}
    level_of = {}
    for name in sorted(raw_of):
        if not name.endswith(".INI"):
            continue
        chunks = dict((tag, payload) for tag, payload in iff_chunks(raw_of[name]))
        if "TEXT" not in chunks:
            continue
        strings = text_strings(chunks["TEXT"])
        if len(strings) < 2:
            continue

        # The scene of the level: the name of the block data of the level
        # (the .DAT) or the name of the shapes of the scene (the .SHP) is
        # the name of the scene, and the scene has a bitmap of a level
        # (the .VCN).
        scene = None
        level = name[:-4]
        for item in strings:
            stem = item[:-4] if item.endswith((".DAT", ".SHP")) else item
            if (stem.upper() + ".VCN") in maps:
                scene = stem.upper()
                break
        if scene is None:
            print("WARNING: the scene of %s is not named" % name, file=sys.stderr)
            continue
        for item in strings:
            if item.upper().startswith("LEVEL") and item.upper().endswith((".CMZ", ".TLC")):
                level = item
        level_of[name] = (scene, level)
        for member in strings:
            if member.upper().endswith(".SHP"):
                scenes.setdefault(scene, set()).add(member.upper())

    # The shapes of the scene: the .PAK of the scene holds them.
    for name in sorted(raw_of):
        if not name.endswith(".SHP"):
            continue
        pak = pak_of[name]
        scene = os.path.splitext(os.path.basename(pak))[0].upper()
        if scene in scenes:
            scenes[scene].add(name)

    rows = []
    for scene in sorted(scenes):
        palette = scene_palette(maps, scene)
        for member in sorted(scenes[scene]):
            rows.append([scene, member, "yes" if palette else "no"])

    directory = os.path.dirname(args.out)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(args.out, "w") as handle:
        handle.write("scene\tmember\tpalette\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")

    levels = {}
    for name, (scene, level) in level_of.items():
        levels.setdefault(scene, set()).add(level)
    print("the levels: %d, the scenes: %d" % (len(level_of), len(scenes)))
    for scene in sorted(scenes):
        print("  %-12s %2d shapes, the levels %s, the palette %s" % (
            scene, len(scenes[scene]),
            ",".join(sorted(levels.get(scene, []))),
            "yes" if scene_palette(maps, scene) else "NO"))
    print("the map of the scenes: %s" % args.out)
    print("the tool: %s" % TOOL_NAME)
    return 0


if __name__ == "__main__":
    sys.exit(main())
