#!/usr/bin/env python3
"""The frame of the wide field: our own asset of the game (wave W42.55).

The field of the game of 1994 is 320x200: the interface on the left (the
plaque of the map, the buttons), the window of the scene in the middle and
the inventory at the bottom.  The port shows the field in the frame of 16:9:
416x234 cells -- the field of the game (320x200) with the stone band of 17
cells above and below it and the panel of the atlas of 96 cells on the right
of it.  416 / 234 = 16 / 9 and the field of 320x200 keeps its own 4:3.

    +--------------------------------------+----------+
    |            the stone band 17         |          |
    +--------------------------------------+  panel   |
    |                                      |  96      |
    |          the field of the game       |  cells   |
    |               320 x 200              | (the map |
    |                                      |  plaque) |
    +--------------------------------------+          |
    |            the stone band 17         |          |
    +--------------------------------------+----------+

The panel of the atlas is our own asset of the game: the rectangle of
PLAYFLD.CPS with the stone plaque of the map (the cells (7,0)-(102,198) of
the field of 1994) and the stone below it, the picture of the panel that
the operator gave for the panel of the field (the strip of 96x199 cells, the
palette of the original picture).  The stone above and below the panel is
the stone of the same strip; the left edge of the panel is one cell of the
next lighter tone of the palette, so that the panel is seen as a panel.

The frame of the plaque is made along the big square of the panel (the
wave W42.58): the art of 1994 draws the plaque with a wide ornamental frame
of nine cells ((14,34)-(82,93) of the panel, the opening (22,42)-(74,85))
and the window of the map of the port is the big square (13,33)-(83,94) of
the panel, so the frame of nine cells fell under the map.  The report of
the operator of the 16th of December: the frame of the plaque is exactly
along the big square.  repaint_plaque() keeps the carving of the field of
the art (the cells (22,42)-(74,85)), paints over the ring of the art around
it with the stone of the field and draws the ring of two cells (the dark
line along the big square and the light line inside it); the window of the
map is the square (15,35)-(81,92) inside that ring.

The frame is two pictures:

    game/graphics/wide/FRAME.CPS/frame_000.png     416x234   the scale of 1
    game/graphics/wide/FRAME.CPS/frame_000_x4.png  1664x936  the scale of 4

The picture of the factor of 4 is made of the art of the factor of 4 of
PLAYFLD.CPS (the upscale of the pack) where the strip has the picture of it
(the plaque and the stone around it), and out of the picture of the scale of
1 (the stone that the strip holds) with the upscale of the pack applied to
it.  The palette of the game is the palette of the pack of the PNGs: the
strip of the operator is in the palette of the original picture, and every
colour of it is taken to the nearest colour of the art of the pack.

    python3 tools/graphics/build_wide_frame.py --root=/home/vaskes/loltest/LOL

The assets of the frame are our own pictures of the port: they are made of
PLAYFLD.CPS of the original game, and they are not in the repository (the
tree of the pack of the PNGs is not in the repository either).
"""

import argparse
import hashlib
import os
import struct
import sys

from PIL import Image, ImageFilter

# The geometry of the frame of the wide field: the field of the game, the
# panel of the atlas on the right of it and the stone band above and below.
SCREEN_W = 320
SCREEN_H = 200
PANEL_W = 96
PAD_Y = 17
FRAME_W = SCREEN_W + PANEL_W
FRAME_H = SCREEN_H + 2 * PAD_Y

# The strip of the panel in PLAYFLD.CPS: the cells (7,0)-(102,199) of the
# field of 1994 (96 x 200 cells).
STRIP_X0, STRIP_Y0, STRIP_W, STRIP_H = 7, 0, 96, 200

# The stone bands above and below the field of the game: the clean stone
# rows of the strip, 17 rows each.
BAND_TOP_ROW = 140
BAND_BOTTOM_ROW = 181
BAND_H = 17

# The stone of the bands and of the ground of the frame: the main tone of
# the stone of the game, and the left edge of the panel: the next lighter
# tone of the palette of the game.
STONE = (76, 56, 44)
STRIPE = (93, 68, 56)

# The rows of the strip that the picture of the factor of 4 holds (the
# plaque and the stone around it); the rows below them are the stone of the
# strip, which the art of the factor of 4 does not hold (the buttons of the
# field of 1994 are drawn there).
CRISP_ROWS = 121

# The big square of the plaque and the frame along it (wave W42.58).  The
# art of the panel of 1994 draws the plaque with a wide ornamental frame of
# nine cells (the cells (14,34)-(82,93) of the panel, the opening
# (22,42)-(74,85)); the window of the map of the port is the big square
# (13,33)-(83,94) of the panel, and the frame of nine cells fell under it.
# The report of the operator of the 16th of December: the frame of the
# plaque is made exactly along the big square -- the ring of two cells
# (the dark line and the light line), the field inside it, so that the map
# of the level is drawn inside the frame without the lost cells of the
# plaque.
PLAQUE_X0, PLAQUE_Y0 = 13, 33
PLAQUE_X1, PLAQUE_Y1 = 84, 95
PLAQUE_RING = 2
# The opening of the frame of the art of 1994: the carving of the field is
# kept, the ring around it is painted over with the stone of the field.
PLAQUE_KEEP = (22, 42, 74, 85)
PLAQUE_FIELD = (101, 64, 52)
PLAQUE_LINE = (52, 28, 24)
PLAQUE_LIGHT = (117, 76, 64)

# The member of the pack of the frame and the names of the pictures.
MEMBER = "FRAME.CPS"
FRAME = 0
PNG = "FRAME.CPS/frame_000.png"
PNG_X4 = "FRAME.CPS/frame_000_x4.png"

# The pictures of the panel of the atlas and of the panel of the backpack
# (waves W42.56, W42.57): the frames of AUTOBUT.SHP (the walls and the marks
# of the map, the cursor of the party and the marks of the legend), the
# frames of GAMESHP.SHP (17 and 18: the button of the backpack folded and
# unfolded; 4: the tile of a slot of the backpack) and the icons of the
# items (ITEMICN.SHP).  The frames are copied from the pack of the PNGs of
# the game next to the frame of the wide field, so that the path of 8 bit
# reads the same pictures out of the pack of the frame.
PANEL_SHP = (
    ("AUTOBUT.SHP", range(11, 120)),
    ("GAMESHP.SHP", (4, 17, 18)),
    ("ITEMICN.SHP", range(0, 138)),
)

# The columns of the manifest: the manifest of a pack (the reader of the
# pack reads member, frame and png, and the columns of the factor 4).
HEADER = ["pak", "member", "frame", "png", "width", "height", "sha256_png",
          "png_x4", "width_x4", "height_x4"]

# The furthest colour of the strip from the palette of the game: a colour of
# the strip that has no colour of the game near it is an error.
COLOUR_LIMIT = 500


def png_size(path):
    with open(path, "rb") as handle:
        head = handle.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n" or head[12:16] != b"IHDR":
        return None
    return struct.unpack(">II", head[16:24])


def sha256(path):
    with open(path, "rb") as handle:
        return hashlib.sha256(handle.read()).hexdigest()


def tile_mirror(strip, width):
    """The strip tiled to the width with a turn of the tiles (the seams are
    the reflections of the stone)."""
    w, h = strip.size
    out = Image.new("RGB", (width, h))
    x = 0
    turn = False
    while x < width:
        part = strip.transpose(Image.FLIP_LEFT_RIGHT) if turn else strip
        out.paste(part, (x, 0))
        x += w
        turn = not turn
    return out


def game_palette(art_x1):
    """The colours of the art of the pack: the palette of the game."""
    colours = set()
    for _, colour in art_x1.getcolors(1 << 20):
        colours.add(colour)
    return sorted(colours)


def to_game(image, palette):
    """Every colour of the picture to the nearest colour of the palette."""
    table = {}
    out = Image.new("RGB", image.size)
    src = image.load()
    dst = out.load()
    w, h = image.size
    for y in range(h):
        for x in range(w):
            colour = src[x, y]
            near = table.get(colour)
            if near is None:
                near = min(palette, key=lambda c: (c[0] - colour[0]) ** 2 +
                                                  (c[1] - colour[1]) ** 2 +
                                                  (c[2] - colour[2]) ** 2)
                distance = ((near[0] - colour[0]) ** 2 + (near[1] - colour[1]) ** 2 +
                            (near[2] - colour[2]) ** 2)
                if distance > COLOUR_LIMIT:
                    sys.exit("the colour %s of the strip has no colour of the game near it "
                             "(%s is the nearest, the distance is %d)"
                             % (str(colour), str(near), distance))
                table[colour] = near
            dst[x, y] = near
    return out


def read_strip(art_x1, path):
    """The strip of the panel: 96 x 200 cells in the palette of the game.

    The strip of the operator is 96 x 199 cells (the rows 0..198 of the
    picture); the last row of the panel is the last row of the strip.  When
    the strip is not in the tree, the strip is taken out of PLAYFLD.CPS: the
    cells (7,0)-(102,199) of the field of the picture, and the rows below
    the plaque (where the buttons of the field of 1994 stand) are the clean
    stone of the picture.
    """
    strip = Image.new("RGB", (PANEL_W, STRIP_H))
    if path and os.path.exists(path):
        image = Image.open(path).convert("RGB")
        w, h = image.size
        if w != STRIP_W or h not in (STRIP_H - 1, STRIP_H):
            sys.exit("the strip of the panel is %dx%d, and the strip of the panel is %dx%d"
                     % (w, h, STRIP_W, STRIP_H))
        palette = game_palette(art_x1)
        mapped = to_game(image, palette)
        strip.paste(mapped, (0, 0))
        if h == STRIP_H - 1:
            strip.paste(mapped.crop((0, h - 1, STRIP_W, h)), (0, STRIP_H - 1))
        return strip, path

    cropped = art_x1.crop((STRIP_X0, STRIP_Y0, STRIP_X0 + STRIP_W, STRIP_Y0 + STRIP_H))
    strip.paste(cropped, (0, 0))
    # The clean stone of the picture below the plaque: the rows 115..130.
    stone = art_x1.crop((STRIP_X0, 115, STRIP_X0 + STRIP_W, 131)).transpose(Image.FLIP_TOP_BOTTOM)
    rows = 131
    turn = True
    while rows < STRIP_H:
        part = stone if turn else stone.transpose(Image.FLIP_TOP_BOTTOM)
        strip.paste(part, (0, rows))
        rows += 16
        turn = not turn
    return strip, "(PLAYFLD.CPS)"


def repaint_plaque(image, scale, ox, oy):
    """The frame of the plaque along the big square (wave W42.58).

    The cells of the big square (13,33)-(83,94) of the strip of the panel
    (the cells of the strip, which are the cells of the field of 1994 down
    the rows): the motif of the field of the art (the cells of
    PLAQUE_KEEP) is kept, the ring of the art around it and the stone of
    the square are painted over with the stone of the field, and the ring
    of PLAQUE_RING cells (the dark line along the square and the light
    line inside it) is drawn along the square.  The image is the strip of
    the panel or the art of the factor of 4 of it (the crop of PLAYFLD.CPS
    from the cell STRIP_X0): the cell (0,0) of the image is the cell (ox,oy)
    of the strip, and every cell is scale pixels."""
    w, h = image.size
    px = image.load()
    keepX0, keepY0, keepX1, keepY1 = PLAQUE_KEEP
    for fy in range(PLAQUE_Y0, PLAQUE_Y1):
        for fx in range(PLAQUE_X0, PLAQUE_X1):
            if keepX0 <= fx <= keepX1 and keepY0 <= fy <= keepY1:
                continue
            border = min(fx - PLAQUE_X0, PLAQUE_X1 - 1 - fx,
                         fy - PLAQUE_Y0, PLAQUE_Y1 - 1 - fy)
            if border >= PLAQUE_RING:
                colour = PLAQUE_FIELD
            elif border == 0:
                colour = PLAQUE_LINE
            else:
                colour = PLAQUE_LIGHT
            x0 = (fx - ox) * scale
            y0 = (fy - oy) * scale
            if x0 < 0 or y0 < 0 or x0 + scale > w or y0 + scale > h:
                continue
            for yy in range(y0, y0 + scale):
                for xx in range(x0, x0 + scale):
                    px[xx, yy] = colour
    return image


def build_scale1(strip):
    """The frame of the scale of 1 out of the strip of the panel."""
    frame = Image.new("RGB", (FRAME_W, FRAME_H), STONE)
    top = strip.crop((0, BAND_TOP_ROW, PANEL_W, BAND_TOP_ROW + BAND_H))
    bottom = strip.crop((0, BAND_BOTTOM_ROW, PANEL_W, BAND_BOTTOM_ROW + BAND_H))
    frame.paste(tile_mirror(top, FRAME_W), (0, 0))
    frame.paste(tile_mirror(bottom, FRAME_W), (0, PAD_Y + SCREEN_H))
    frame.paste(strip, (SCREEN_W, PAD_Y))
    frame.paste(Image.new("RGB", (1, FRAME_H), STRIPE), (SCREEN_W, 0))
    return frame


def build_scale4(frame1, art_x4):
    """The frame of the factor of 4: the plaque out of the art of the factor
    of 4 and the stone out of the frame of the scale of 1."""
    frame = frame1.resize((FRAME_W * 4, FRAME_H * 4), Image.LANCZOS)
    frame = frame.filter(ImageFilter.UnsharpMask(radius=2, percent=60, threshold=0))

    # The plaque and the stone around it: the art of the factor of 4 itself.
    crisp = art_x4.crop((STRIP_X0 * 4, STRIP_Y0 * 4,
                         (STRIP_X0 + STRIP_W) * 4, (STRIP_Y0 + CRISP_ROWS) * 4))
    repaint_plaque(crisp, 4, 0, STRIP_Y0)
    frame.paste(crisp, (SCREEN_W * 4, (PAD_Y + STRIP_Y0) * 4))

    # The left edge of the panel: one cell of the palette at the scale of 1.
    frame.paste(Image.new("RGB", (4, FRAME_H * 4), STRIPE), (SCREEN_W * 4, 0))
    return frame


def add_panel_pictures(out, root, lines):
    # The frames of the panel of the atlas into the pack of the frame.
    for member, frames in PANEL_SHP:
        for frame in frames:
            rel = "%s/frame_%03d.png" % (member, frame)
            src1 = os.path.join(root, "game/graphics/png/SHP", rel)
            if not os.path.exists(src1):
                continue
            size1 = png_size(src1)
            if size1 is None:
                sys.exit("the picture of the panel is not a PNG: %s" % src1)
            dst1 = os.path.join(out, rel)
            if not os.path.isdir(os.path.dirname(dst1)):
                os.makedirs(os.path.dirname(dst1), exist_ok=True)
            with open(src1, "rb") as handle:
                data = handle.read()
            with open(dst1, "wb") as handle:
                handle.write(data)
            sha = hashlib.sha256(data).hexdigest()

            rel4 = "%s/frame_%03d_x4.png" % (member, frame)
            src4 = os.path.join(root, "game/graphics/png_x4/SHP", rel)
            size4 = None
            if os.path.exists(src4):
                size4 = png_size(src4)
                if size4 is None:
                    sys.exit("the picture of the panel of the factor 4 is not a PNG: %s" % src4)
                dst4 = os.path.join(out, rel4)
                if not os.path.isdir(os.path.dirname(dst4)):
                    os.makedirs(os.path.dirname(dst4), exist_ok=True)
                with open(src4, "rb") as handle:
                    data4 = handle.read()
                with open(dst4, "wb") as handle:
                    handle.write(data4)
            else:
                rel4 = ""
            line = ["WIDE", member, str(frame), rel, str(size1[0]), str(size1[1]), sha,
                    rel4,
                    str(size4[0]) if size4 else "",
                    str(size4[1]) if size4 else ""]
            lines.append("\t".join(line))
    return len(lines) - 1


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default="/home/vaskes/loltest/LOL",
                        help="the tree of the port (the pack of the PNGs is in it)")
    parser.add_argument("--playfld-x1", default="",
                        help="PLAYFLD.CPS at the scale of 1 (the default: the pack of the tree)")
    parser.add_argument("--playfld-x4", default="",
                        help="PLAYFLD.CPS at the scale of 4 (the default: the upscale of the tree)")
    parser.add_argument("--strip", default="",
                        help="the strip of the panel 96x199 (the default: "
                             "game/graphics/wide/minimap.png of the tree)")
    parser.add_argument("--out", default="",
                        help="the folder of the pack of the frame (the default: game/graphics/wide)")
    args = parser.parse_args()

    x1 = args.playfld_x1 or os.path.join(args.root, "game/graphics/png/CPS/PLAYFLD.CPS/frame_000.png")
    x4 = args.playfld_x4 or os.path.join(args.root, "game/graphics/png_x4/CPS/PLAYFLD.CPS/frame_000.png")
    out = args.out or os.path.join(args.root, "game/graphics/wide")
    strip_path = args.strip or os.path.join(out, "minimap.png")
    for path in (x1, x4):
        if not os.path.exists(path):
            sys.exit("no picture of PLAYFLD.CPS: %s" % path)

    art_x1 = Image.open(x1).convert("RGB")
    art_x4 = Image.open(x4).convert("RGB")
    if art_x1.size != (SCREEN_W, SCREEN_H):
        sys.exit("the art of PLAYFLD.CPS at the scale of 1 is %dx%d"
                 % (art_x1.size[0], art_x1.size[1]))
    if art_x4.size != (SCREEN_W * 4, SCREEN_H * 4):
        sys.exit("the art of PLAYFLD.CPS at the scale of 4 is %dx%d"
                 % (art_x4.size[0], art_x4.size[1]))

    strip, source = read_strip(art_x1, strip_path if os.path.exists(strip_path) else "")
    repaint_plaque(strip, 1, 0, 0)
    frame1 = build_scale1(strip)
    frame4 = build_scale4(frame1, art_x4)

    for path, image in ((os.path.join(out, PNG), frame1), (os.path.join(out, PNG_X4), frame4)):
        if os.path.isdir(os.path.dirname(path)) is False:
            os.makedirs(os.path.dirname(path), exist_ok=True)
        image.save(path)

    sha1 = sha256(os.path.join(out, PNG))
    sha4 = sha256(os.path.join(out, PNG_X4))
    lines = ["\t".join(HEADER)]
    lines.append("\t".join(["WIDE", MEMBER, str(FRAME), PNG, str(FRAME_W), str(FRAME_H), sha1,
                              PNG_X4, str(FRAME_W * 4), str(FRAME_H * 4)]))
    panel = add_panel_pictures(out, args.root, lines)
    manifest = os.path.join(out, "manifest.tsv")
    with open(manifest, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")

    print("the frame of the wide field: the field 320x200, the panel 96 cells on the right "
          "(the strip %s), the stone band %d cells above and below" % (source, PAD_Y))
    print("  the frame: %dx%d cells (%d:%d), the scale of 4: %dx%d"
          % (FRAME_W, FRAME_H, FRAME_W // 26, FRAME_H // 26, FRAME_W * 4, FRAME_H * 4))
    print("  the scale of 1: %s  %dx%d  sha256 %s"
          % (os.path.join(out, PNG), FRAME_W, FRAME_H, sha1))
    print("  the scale of 4: %s  %dx%d  sha256 %s"
          % (os.path.join(out, PNG_X4), FRAME_W * 4, FRAME_H * 4, sha4))
    print("  the pictures of the panel (AUTOBUT.SHP, GAMESHP.SHP): %d" % panel)
    print("  the manifest: %s" % manifest)


main()
