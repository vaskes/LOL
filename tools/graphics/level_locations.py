#!/usr/bin/env python3
"""The table of the levels for the sweep of the art of the maps.

Every level of the game has its own map (the location of the room) and its
own data of the blocks.  The script of the level says where they are: the
call of the load of the graphics of the level holds the name of the location
and the sizes of the files of the map, and the call of the load of the
properties of the blocks holds the name of the file of the blocks.

This tool reads the translation of the scripts of the levels into Lua (the
folder docs/port/scripts of the tree) and writes the table of the levels:
the level, the location of the map, the colour, the weight, the size of the
VCN, the size of the VMP, the file of the palette and the file of the blocks.

    python3 tools/graphics/level_locations.py --scripts=docs/port/scripts \
        --out=/tmp/levels.tsv
"""
import argparse
import os
import re
import sys

STRINGS_RE = re.compile(r"M\.strings\s*=\s*\{(.*?)\}", re.S)
STRING_RE = re.compile(r'"((?:[^"\\]|\\.)*)"')
GRAPHICS_RE = re.compile(
    r"olol_loadLevelGraphics\(\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*,"
    r"\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*,")
BLOCKS_RE = re.compile(r"olol_loadBlockProperties\(\s*(-?\d+)\s*,")


def unescape(value):
    out = []
    index = 0
    while index < len(value):
        char = value[index]
        if char == "\\" and index + 1 < len(value):
            index += 1
            nxt = value[index]
            out.append({"n": "\n", "t": "\t", "r": "\r"}.get(nxt, nxt))
        else:
            out.append(char)
        index += 1
    return "".join(out)


def read_strings(text):
    match = STRINGS_RE.search(text)
    if not match:
        return []
    return [unescape(value) for value in STRING_RE.findall(match.group(1))]


def level_number(name):
    for part in name.replace(".", " ").split():
        if part.upper().startswith("LEVEL") and part[5:].isdigit():
            return int(part[5:])
    return 0


def level_rows(path):
    with open(path, "r", encoding="utf-8", errors="replace") as handle:
        text = handle.read()

    strings = read_strings(text)
    number = level_number(os.path.basename(path))
    if not number or not strings:
        return []

    blocks = BLOCKS_RE.search(text)
    cmz = strings[int(blocks.group(1))] if blocks and int(blocks.group(1)) < len(strings) else ""

    rows = []
    for match in GRAPHICS_RE.finditer(text):
        index = int(match.group(1))
        if index < 0 or index >= len(strings):
            continue
        location = strings[index]
        special = int(match.group(2))
        weight = int(match.group(3))
        vcn = int(match.group(4))
        vmp = int(match.group(5))
        pal_index = int(match.group(6))
        # the runtime takes the sizes of the files as words of 16 bits
        vcn = -1 if vcn == -1 else vcn & 0xFFFF
        vmp = -1 if vmp == -1 else vmp & 0xFFFF
        pal = strings[pal_index] if 0 <= pal_index < len(strings) else ""
        rows.append((number, location, special, weight, vcn, vmp, pal, cmz))
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--scripts", default="docs/port/scripts",
                        help="the folder of the scripts of the levels")
    parser.add_argument("--out", default="-",
                        help="the file of the table of the levels")
    args = parser.parse_args()

    if not os.path.isdir(args.scripts):
        print("there is no such folder: %s" % args.scripts, file=sys.stderr)
        return 1

    rows = []
    for name in sorted(os.listdir(args.scripts)):
        if not name.startswith("LEVEL") or not name.endswith(".INI.lua"):
            continue
        rows.extend(level_rows(os.path.join(args.scripts, name)))

    out = ["# the level, the location, the colour, the weight, the size of the VCN,",
           "# the size of the VMP, the file of the palette, the file of the blocks"]
    for row in rows:
        out.append("\t".join(str(cell) for cell in row))
    text = "\n".join(out) + "\n"

    if args.out == "-":
        sys.stdout.write(text)
    else:
        with open(args.out, "w", encoding="utf-8") as handle:
            handle.write(text)
    print("the levels of the sweep: %d rows" % len(rows))
    return 0


if __name__ == "__main__":
    sys.exit(main())
