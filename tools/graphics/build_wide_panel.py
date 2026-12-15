#!/usr/bin/env python3
"""The panel of the wide field: our own asset of the game (wave W42.54).

The field of the game of 1994 is 320x200: the interface on the left (the
plaque of the map, the buttons), the window of the scene in the middle and
the inventory at the bottom.  The port shows the field on the field of 16:9:
the field of the game is on the left (320 cells) and the panel of the atlas
is on the right (108 cells), 320 + 108 = 428 cells wide.  The picture of
1994 is 4:3 (the pixel of the game is 1.2 times taller than wide), so the
field of 428x200 is 16:9: 428 * 5 / 6 / 200 = 1.783.

While the party has no Magic Atlas the panel of the atlas holds no map: the
game draws the placeholder in its place.  The placeholder is our own asset
of the game: the rectangle of PLAYFLD.CPS with the stone plaque of the map
(the left column of the field of 1994, the cells (0,0)-(111,127)), fitted
to the aspect ratio and the size of the panel.  The panel is two pictures:

    game/graphics/wide/PANEL.CPS/frame_000.png     108x200   the scale of 1
    game/graphics/wide/PANEL.CPS/frame_000_x4.png  432x800   the scale of 4

The picture of the factor of 4 is made of the art of the factor of 4 of
PLAYFLD.CPS (the upscale of the pack), so the panel is as sharp as the
field beside it.  The manifest of the pack of the panel is a manifest of a
pack like the art of the maps: the member of the pack is PANEL.CPS, the
frame is 0, and the picture of the factor of 4 is the column png_x4.

    python3 tools/graphics/build_wide_panel.py --root=/home/vaskes/loltest/LOL

The assets of the panel are our own pictures of the port: they are made of
PLAYFLD.CPS of the original game, and they are not in the repository (the
tree of the pack of the PNGs is not in the repository either).
"""

import argparse
import hashlib
import os
import struct
import sys

from PIL import Image

# The panel of the wide field: the width of it in the cells of the game (the
# field is 320 + 108 = 428 cells wide, 16:9).
PANEL_WIDTH = 108
FIELD_HEIGHT = 200

# The rectangle of PLAYFLD.CPS that the placeholder is made of: the left
# column of the field of 1994 with the stone plaque of the map of the level,
# the cells (X0, Y0)-(X1, Y1) of the field of 320x200.
SRC_X0, SRC_Y0, SRC_X1, SRC_Y1 = 0, 0, 112, 128

# The member of the pack of the panel and the names of the pictures.
MEMBER = "PANEL.CPS"
FRAME = 0
PNG = "PANEL.CPS/frame_000.png"
PNG_X4 = "PANEL.CPS/frame_000_x4.png"

# The columns of the manifest: the manifest of a pack (the reader of the
# pack reads member, frame and png, and the columns of the factor 4).
HEADER = ["pak", "member", "frame", "png", "width", "height", "sha256_png",
          "png_x4", "width_x4", "height_x4"]


def png_size(path):
    with open(path, "rb") as handle:
        head = handle.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n" or head[12:16] != b"IHDR":
        return None
    return struct.unpack(">II", head[16:24])


def sha256(path):
    with open(path, "rb") as handle:
        return hashlib.sha256(handle.read()).hexdigest()


def make_panel(source, scale, out_path):
    """The rectangle of the field of 1994 fitted to the panel."""
    image = Image.open(source).convert("RGB")
    width, height = image.size
    if width != 320 * scale or height != 200 * scale:
        sys.exit("the field of %s is %dx%d, and the field of the scale of %d "
                 "is %dx%d" % (source, width, height, scale, 320 * scale, 200 * scale))

    # The rectangle in the pixels of the picture at this scale.
    box = (SRC_X0 * scale, SRC_Y0 * scale, SRC_X1 * scale, SRC_Y1 * scale)
    part = image.crop(box)
    panel = part.resize((PANEL_WIDTH * scale, FIELD_HEIGHT * scale), Image.LANCZOS)

    if os.path.isdir(os.path.dirname(out_path)) is False:
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
    panel.save(out_path)
    return part.size, panel.size, sha256(out_path)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default="/home/vaskes/loltest/LOL",
                        help="the tree of the port (the pack of the PNGs is in it)")
    parser.add_argument("--playfld-x1", default="",
                        help="PLAYFLD.CPS at the scale of 1 (the default: the pack of the tree)")
    parser.add_argument("--playfld-x4", default="",
                        help="PLAYFLD.CPS at the scale of 4 (the default: the upscale of the tree)")
    parser.add_argument("--out", default="",
                        help="the folder of the pack of the panel (the default: game/graphics/wide)")
    args = parser.parse_args()

    x1 = args.playfld_x1 or os.path.join(args.root, "game/graphics/png/CPS/PLAYFLD.CPS/frame_000.png")
    x4 = args.playfld_x4 or os.path.join(args.root, "game/graphics/png_x4/CPS/PLAYFLD.CPS/frame_000.png")
    out = args.out or os.path.join(args.root, "game/graphics/wide")
    for path in (x1, x4):
        if not os.path.exists(path):
            sys.exit("no picture of PLAYFLD.CPS: %s" % path)

    part1, size1, sha1 = make_panel(x1, 1, os.path.join(out, PNG))
    part4, size4, sha4 = make_panel(x4, 4, os.path.join(out, PNG_X4))
    if size1 != (PANEL_WIDTH, FIELD_HEIGHT) or size4 != (PANEL_WIDTH * 4, FIELD_HEIGHT * 4):
        sys.exit("the pictures of the panel are not the size of the panel")

    line = ["WIDE", MEMBER, str(FRAME), PNG, str(size1[0]), str(size1[1]), sha1,
            PNG_X4, str(size4[0]), str(size4[1])]
    manifest = os.path.join(out, "manifest.tsv")
    with open(manifest, "w", encoding="utf-8") as handle:
        handle.write("\t".join(HEADER) + "\n" + "\t".join(line) + "\n")

    print("the panel of the wide field: the rectangle %dx%d of PLAYFLD.CPS (the cells %d,%d-%d,%d)"
          % (part1[0], part1[1], SRC_X0, SRC_Y0, SRC_X1, SRC_Y1))
    print("  the scale of 1: %s  %dx%d  sha256 %s" % (os.path.join(out, PNG), size1[0], size1[1], sha1))
    print("  the scale of 4: %s  %dx%d  sha256 %s" % (os.path.join(out, PNG_X4), size4[0], size4[1], sha4))
    print("  the manifest: %s" % manifest)


main()
