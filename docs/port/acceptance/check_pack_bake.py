#!/usr/bin/env python3
"""The pack of the PNGs must be the pack that the tool of the tree makes.

The pack is a generated artefact: the tree holds its manifest and the table
of its palettes, not its pictures.  A pack that was made with another rule
(the deltas of the frames of a WSA that are written instead of being XORed,
for example) looks right in the manifest and is wrong on the screen: the
guard of Gladstone was a face of coloured dust.

This criterion makes the pictures again, with the tool of the tree, and
compares their digest with the manifest.  The pack that does not match is
red.

    python3 docs/port/acceptance/check_pack_bake.py [--all] [--member=NAME]

The members that are checked are the members the census of the draws has
seen (the members that reach the screen), plus the members that are named
on the command line.  With --all every member of the manifest is made again
(a few minutes).
"""

import argparse
import hashlib
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "graphics"))

from build_pack_colours import (decode_member, member_own_palette,  # noqa: E402
                                read_palette, read_keys, used_slots,
                                fix_palette, frame_rgba, frame_rgba_full,
                                png_bytes, sha256_bytes)
from pak_indexer import build_index, merge_layer  # noqa: E402


def read_manifest(path):
    """The rows of the manifest: the member, the frame, the digest."""
    rows = []
    with open(path) as handle:
        header = handle.readline().rstrip("\n").split("\t")
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) != len(header):
                continue
            rows.append(dict(zip(header, row)))
    return rows


def palette_of(palettes_dir, keys, member, raw):
    """The palette the member is baked with: its own, or the one of the scene."""
    own = member_own_palette(raw)
    if own is not None:
        return [(own[i * 3], own[i * 3 + 1], own[i * 3 + 2]) for i in range(256)]
    key = keys.get(member.upper(), "pub065")
    path = os.path.join(palettes_dir, "pal.%s" % key[3:])
    if not os.path.exists(path):
        return None
    _data, colors = read_palette(path)
    return colors


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--tree", default=ROOT)
    parser.add_argument("--pack", default=None,
                        help="the directory of the pack (the tree by default)")
    parser.add_argument("--keys",
                        default=os.path.join("docs", "port", "census", "palette-keys.tsv"))
    parser.add_argument("--palette-dir",
                        default=os.path.join("docs", "port", "census", "palettes"))
    parser.add_argument("--census",
                        default=os.path.join("docs", "port", "census", "members.tsv"))
    parser.add_argument("--member", action="append", default=[],
                        help="a member to check again (it may be given many times)")
    parser.add_argument("--all", action="store_true",
                        help="check every member of the manifest")
    args = parser.parse_args(argv)

    tree = args.tree
    pack = args.pack or os.path.join(tree, "game", "graphics", "png")
    manifest_path = os.path.join(pack, "manifest.tsv")
    if not os.path.exists(manifest_path):
        print("FAIL there is no pack: %s" % manifest_path)
        return 1

    rows = read_manifest(manifest_path)
    by_member = {}
    for row in rows:
        by_member.setdefault(row["member"].upper(), []).append(row)

    wanted = set(m.upper() for m in args.member)
    if args.all:
        wanted = set(by_member.keys())
    else:
        census_path = os.path.join(tree, args.census)
        if os.path.exists(census_path):
            with open(census_path) as handle:
                handle.readline()
                for line in handle:
                    parts = line.rstrip("\n").split("\t")
                    if parts and parts[0]:
                        wanted.add(parts[0].upper())

    keys = read_keys(os.path.join(tree, args.keys))
    palettes_dir = os.path.join(tree, args.palette_dir)

    index = build_index(os.path.join(tree, "game", "_iso", "DATA"))
    merge_layer(index, os.path.join(tree, "game", "_iso", "DATA", "ENG"))

    raws = {}
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            name = entry["name"].upper()
            if name in wanted and name not in raws:
                path = info.get("path") or os.path.join(
                    tree, "game", "_iso", "DATA", pak)
                with open(path, "rb") as handle:
                    handle.seek(entry["offset"])
                    raws[name] = handle.read(entry["size"])

    checked = 0
    bad = []
    missing = []
    for member in sorted(wanted):
        if member not in by_member:
            continue
        raw = raws.get(member)
        if raw is None:
            missing.append(member)
            continue
        kind, frames = decode_member(member, raw)
        if frames is None:
            missing.append(member)
            continue
        colors = palette_of(palettes_dir, keys, member, raw)
        if colors is None:
            missing.append(member)
            continue
        colors, _moved = fix_palette(colors, used_slots(frames))
        for row in by_member[member]:
            number = int(row["frame"])
            if number >= len(frames) or frames[number] is None:
                continue
            width, height, pixels = frames[number]
            if kind == "CPS":
                rgba = frame_rgba_full(pixels, width, height, colors)
            else:
                rgba = frame_rgba(pixels, width, height, colors)
            png = png_bytes(width, height, rgba)
            checked += 1
            if sha256_bytes(png) != row["sha256_png"]:
                bad.append((member, number))

    print("the pack: %s" % pack)
    print("the members that are checked again: %d" % len(wanted))
    print("the pictures that are made again: %d" % checked)
    if missing:
        print("the members that are not in the corpus of the game: %d (%s)" %
              (len(missing), ", ".join(missing[:8])))
    if bad:
        print("PROBLEMS the pictures of the pack are not the pictures the tool makes: %d" % len(bad))
        for member, number in bad[:20]:
            print("   %s frame %d" % (member, number))
        return 1
    print("PROBLEMS: 0")
    print("the pack is the pack the tool of the tree makes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
