#!/usr/bin/env python3
"""The manifest of the pack with the columns of the factor 4.

The manifest of the pack is a table of tab separated values.  This script
adds three columns to it:

    png_x4      the path of the picture of the factor 4, relative to the
                directory of the manifest (the pictures of the factor 4 are
                in the repository directory AssetsImproved at the root of the
                port, the Gitea directory of the improved pack)
    width_x4    the width of the picture of the factor 4
    height_x4   the height of the picture of the factor 4

The member that has no picture of the factor 4 yet (the run of the upscale
is not over) gets empty columns: the runtime draws it out of the picture of
the factor 1.

    python3 tools/make_x4_manifest.py /home/vaskes/loltest/LOL
    python3 tools/make_x4_manifest.py /home/vaskes/loltest/LOL \
        --assets /home/vaskes/loltest/LOL/AssetsImproved
"""
import argparse
import os
import struct
import sys


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("root", nargs="?", default="/home/vaskes/loltest/LOL",
                        help="the root of the port (the folder of the tree game/)")
    parser.add_argument("--assets", default=None,
                        help="the folder of the improved pack of the factor 4 "
                             "(the default: <root>/AssetsImproved)")
    return parser.parse_args()


ARGS = parse_args()
ROOT = os.path.abspath(ARGS.root)
ASSETS = (os.path.abspath(ARGS.assets) if ARGS.assets
          else os.path.join(ROOT, "AssetsImproved"))
PACK = os.path.join(ROOT, "game/graphics/png")
MANIFEST = os.path.join(PACK, "manifest.tsv")
OUT = os.path.join(PACK, "manifest_x4.tsv")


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
        x4 = os.path.join(ASSETS, png)
        size = png_size(x4)
        if size is None:
            columns += ["", "", ""]
            missing += 1
        else:
            relative = os.path.relpath(x4, PACK).replace(os.sep, "/")
            columns += [relative, str(size[0]), str(size[1])]
            done += 1
        out.append("\t".join(columns))

    with open(OUT, "w", encoding="utf-8") as handle:
        handle.write("\n".join(out) + "\n")

    print("the rows: %d with the picture of the factor 4, %d without" % (done, missing))
    print("the manifest: %s" % OUT)


main()
