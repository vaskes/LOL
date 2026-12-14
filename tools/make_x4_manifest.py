#!/usr/bin/env python3
"""The manifest of the pack with the columns of the factor 4.

The manifest of the pack is a table of tab separated values.  This script
adds three columns to it:

    png_x4      the path of the picture of the factor 4, relative to the
                directory of the manifest (the pictures of the factor 4 are
                in the tree of the factor 4, beside the tree of the pack)
    width_x4    the width of the picture of the factor 4
    height_x4   the height of the picture of the factor 4

The member that has no picture of the factor 4 yet (the run of the upscale
is not over) gets empty columns: the runtime draws it out of the picture of
the factor 1.
"""
import os
import struct
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else "/home/vaskes/loltest/LOL"
PACK = os.path.join(ROOT, "game/graphics/png")
X4 = os.path.join(ROOT, "game/graphics/png_x4")
MANIFEST = os.path.join(PACK, "manifest.tsv")
OUT = os.path.join(ROOT, "game/graphics/png/manifest_x4.tsv")


def png_size(path):
    try:
        with open(path, "rb") as handle:
            head = handle.read(24)
    except OSError:
        return None
    if len(head) < 24 or head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    if head[12:16] != b"IHDR":
        return None
    width, height = struct.unpack(">II", head[16:24])
    return width, height


def main():
    with open(MANIFEST, encoding="utf-8") as handle:
        lines = handle.read().split("\n")

    header = lines[0].split("\t")
    if "png_x4" in header:
        print("the manifest has the columns of the factor 4 already")
        return

    out = ["\t".join(header + ["png_x4", "width_x4", "height_x4"])]
    done = 0
    missing = 0
    for line in lines[1:]:
        if not line.strip():
            continue
        columns = line.split("\t")
        while len(columns) < len(header):
            columns.append("")
        png = columns[header.index("png")]
        x4 = os.path.join(X4, png)
        size = png_size(x4)
        if size is None:
            columns += ["", "", ""]
            missing += 1
        else:
            columns += ["../png_x4/" + png, str(size[0]), str(size[1])]
            done += 1
        out.append("\t".join(columns))

    with open(OUT, "w", encoding="utf-8") as handle:
        handle.write("\n".join(out) + "\n")

    print("the rows: %d with the picture of the factor 4, %d without" % (done, missing))
    print("the manifest: %s" % OUT)


main()
