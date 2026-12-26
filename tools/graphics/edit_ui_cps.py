#!/usr/bin/env python3
"""The baked controls of the two CPS redrawn from the nearest sprites.

The operator's ruling of the 17th of December 2026 (the card C007):
PLAYFLD.CPS and PARCH.CPS carry the UI controls baked in the picture, and at
the factor 4 the neural upscale of the model makes those controls soft and a
little different from the buttons drawn from the pack.  The two pictures of
the factor 4 keep the neural background, and ONLY the controls are redrawn
from the nearest neighbour x4 sprites, so the GUI controls come to one
standard of the upscale.

There are two kinds of controls (the correction of the operator, 17.12):

  * PLAYFLD.CPS: the 10 rects of the buttons are the whole GAMESHP.SHP frames
    74..77 (20x20) and 79..84 (20x17) pasted into the picture (the factor 1
    PLAYFLD.CPS holds those 10 frames exactly).  The rect of the factor 1
    (x, y, w, h) becomes (4x, 4y, 4w, 4h) and is overwritten by the nearest
    neighbour x4 of the frame.  The frame 78 (the book, 30x19 at (290, 32)) is
    NOT baked: the engine draws it over the stone, and it is left alone.
  * PARCH.CPS (the map page): the two arrow buttons are the AUTOBUT.SHP
    frames 0 (the left arrow, 16x16) and 1 (the right arrow, 17x16) OVERLAID
    on the parchment tile (the sprite has the transparent background; the
    baked tile of PARCH.CPS stays under it).  The frames take the places the
    map page uses: (232, 178) for the left arrow and (254, 178) for the right
    one (the card C017 of the 17th of December 2026: the operator reported
    the overlaid arrows a couple of pixels too high; measured on the factor
    1 art the baked glyph of both arrows sits with its centroid at the row
    185, the overlay diamond of the left arrow one row and of the right
    arrow two rows above it; the overlays were lowered by the measured
    delta, the C007 positions being (232, 177) and (254, 176)).  The overlay
    is pasted with its transparency
    over the neural background: the background of the rect stays neural.
    The whole tiles of GAMESHP.SHP frames 74/75 (their own pink tile) are NOT
    the map page buttons and are not used here (the mistake of the first
    delivery of C007).

No AUTOBUT.SHP frame is baked in PLAYFLD.CPS; no GAMESHP.SHP frame is baked
in PARCH.CPS.

The source of the sprites is the factor 1 (game/graphics/png/SHP); the target
is the factor 4 tree only (AssetsImproved/CPS at the root of the port, the
Gitea directory of the improved pack).  The write is atomic (the temporary
file in the folder of the target and the rename), the run is idempotent (a
picture whose controls already hold the edit is not written again: the second
run leaves the files byte-identical), and the hook of the driver
(AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py, after the CPS block)
calls edit_all() so a re-bake of the two CPS by the model cannot undo the
edit.

    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL
    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL \
        --assets /home/vaskes/loltest/LOL/AssetsImproved
"""
import argparse
import hashlib
import os
import sys

from PIL import Image

FACTOR = 4

# The whole tiles of PLAYFLD.CPS: (member, frame of GAMESHP.SHP, x, y, w, h)
# in the coordinates of the CPS of the factor 1 (320x200).  The 10 rects are
# the entries idx = frame - 74 of the table buttonX/buttonY of the engine
# (gui_lol.cpp:702-703).  The frame 78 of PLAYFLD is NOT baked.
UI_RECTS = (
    ("PLAYFLD.CPS", 74, 86, 180, 20, 20),
    ("PLAYFLD.CPS", 75, 296, 180, 20, 20),
    ("PLAYFLD.CPS", 76, 12, 180, 20, 20),
    ("PLAYFLD.CPS", 77, 33, 180, 20, 20),
    ("PLAYFLD.CPS", 79, 12, 132, 20, 17),
    ("PLAYFLD.CPS", 80, 33, 132, 20, 17),
    ("PLAYFLD.CPS", 81, 54, 132, 20, 17),
    ("PLAYFLD.CPS", 82, 12, 150, 20, 17),
    ("PLAYFLD.CPS", 83, 33, 150, 20, 17),
    ("PLAYFLD.CPS", 84, 54, 150, 20, 17),
)

# The overlaid sprites of PARCH.CPS (the map page): (member, frame of
# AUTOBUT.SHP, x, y) in the coordinates of the CPS of the factor 1.  The
# sprite keeps its own transparent background: the neural tile of PARCH.CPS
# stays under the opaque part of the sprite.  The card C017 (the operator's
# report of 17.12: the arrows sat a couple of pixels too high): the overlays
# were lowered by the measured delta (left +1 row, right +2 rows; the baked
# glyph of both arrows has its centroid at the row 185 of the factor 1);
# the C007 positions were (232, 177) and (254, 176).
AUTOBUT_OVERLAYS = (
    ("PARCH.CPS", 0, 232, 178),
    ("PARCH.CPS", 1, 254, 178),
)

MEMBERS = ("PLAYFLD.CPS", "PARCH.CPS")


def sha256_of_file(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def region_sha(picture, box):
    digest = hashlib.sha256()
    digest.update(picture.crop(box).tobytes())
    return digest.hexdigest()


def nearest_patch(root, member, frame, width, height):
    """The nearest neighbour x4 of the factor 1 sprite of the frame."""
    source = os.path.join(root, "game/graphics/png/SHP", member,
                          "frame_%03d.png" % frame)
    with Image.open(source) as sprite:
        patch = sprite.convert("RGBA").resize(
            (width * FACTOR, height * FACTOR), Image.NEAREST)
    return patch


def overlay_present(picture, patch, box):
    """True when every opaque pixel of the sprite already is in the picture
    at the box (the overlay is already applied)."""
    region = picture.crop(box)
    pixels = region.load()
    source = patch.load()
    for y in range(patch.height):
        for x in range(patch.width):
            if source[x, y][3] >= 128 and pixels[x, y] != source[x, y]:
                return False
    return True


def edit_all(root, log=print, assets_root=None):
    """The edit of the two CPS of the factor 4; returns 0 when the 10 rects
    of the buttons and the 2 overlays of the map page are exact after the
    call."""
    if assets_root is None:
        assets_root = os.path.join(root, "AssetsImproved")
    exact_rects = 0
    exact_overlays = 0
    total_pixels = 0
    for member in MEMBERS:
        target = os.path.join(assets_root, "CPS", member,
                              "frame_000.png")
        if not os.path.isfile(target):
            log("  the picture of the factor 4 is not there: %s" % target)
            return 1
        sha_before = sha256_of_file(target)
        with Image.open(target) as opened:
            picture = opened.convert("RGBA")
        if picture.size != (320 * FACTOR, 200 * FACTOR):
            log("  the size of the picture is not the expected one: %s %s"
                % (target, picture.size))
            return 1
        changed = 0
        for member_of, frame, x, y, w, h in UI_RECTS:
            if member_of != member:
                continue
            box = (x * FACTOR, y * FACTOR,
                   (x + w) * FACTOR, (y + h) * FACTOR)
            patch = nearest_patch(root, "GAMESHP.SHP", frame, w, h)
            before = region_sha(picture, box)
            if picture.crop(box) != patch:
                picture.paste(patch, box[:2])
                changed += 1
                total_pixels += w * FACTOR * h * FACTOR
                log("  rect %s frame %d at (%d, %d) %dx%d -> x4 at (%d, %d) "
                    "%dx%d: %d px written, region sha256 %s -> %s"
                    % (member, frame, x, y, w, h, box[0], box[1],
                       w * FACTOR, h * FACTOR, w * FACTOR * h * FACTOR,
                       before[:16], region_sha(picture, box)[:16]))
            else:
                log("  rect %s frame %d at (%d, %d) %dx%d: already the "
                    "nearest x4 (%d px, region sha256 %s)"
                    % (member, frame, x, y, w, h,
                       w * FACTOR * h * FACTOR, before[:16]))
        for member_of, frame, x, y in AUTOBUT_OVERLAYS:
            if member_of != member:
                continue
            patch = nearest_patch(root, "AUTOBUT.SHP", frame,
                                  patch_w(frame), patch_h(frame))
            box = (x * FACTOR, y * FACTOR,
                   x * FACTOR + patch.width, y * FACTOR + patch.height)
            before = region_sha(picture, box)
            if not overlay_present(picture, patch, box):
                source = patch.load()
                pixels = picture.load()
                written = 0
                for py in range(patch.height):
                    for px in range(patch.width):
                        if source[px, py][3] >= 128:
                            if pixels[box[0] + px, box[1] + py] != source[px, py]:
                                written += 1
                picture.paste(patch, box[:2], patch)
                changed += 1
                total_pixels += written
                log("  overlay %s AUTOBUT frame %d at (%d, %d) %dx%d -> x4 at "
                    "(%d, %d) %dx%d: %d px written, region sha256 %s -> %s"
                    % (member, frame, x, y, patch_w(frame), patch_h(frame),
                       box[0], box[1], patch.width, patch.height, written,
                       before[:16], region_sha(picture, box)[:16]))
            else:
                log("  overlay %s AUTOBUT frame %d at (%d, %d) %dx%d: already "
                    "overlaid (%d px, region sha256 %s)"
                    % (member, frame, x, y, patch_w(frame), patch_h(frame),
                       patch.width * patch.height, before[:16]))
        if changed:
            temporary = target + ".tmp"
            picture.save(temporary, format="PNG")
            os.replace(temporary, target)
        with Image.open(target) as check:
            checked = check.convert("RGBA")
        good_rects = 0
        for member_of, frame, x, y, w, h in UI_RECTS:
            if member_of != member:
                continue
            box = (x * FACTOR, y * FACTOR,
                   (x + w) * FACTOR, (y + h) * FACTOR)
            if checked.crop(box) == nearest_patch(root, "GAMESHP.SHP", frame, w, h):
                good_rects += 1
        good_overlays = 0
        for member_of, frame, x, y in AUTOBUT_OVERLAYS:
            if member_of != member:
                continue
            patch = nearest_patch(root, "AUTOBUT.SHP", frame,
                                  patch_w(frame), patch_h(frame))
            box = (x * FACTOR, y * FACTOR,
                   x * FACTOR + patch.width, y * FACTOR + patch.height)
            if overlay_present(checked, patch, box):
                good_overlays += 1
        exact_rects += good_rects
        exact_overlays += good_overlays
        log("  %s: %d of %d rects and %d of %d overlays exact after the "
            "write, sha256 %s -> %s"
            % (member, good_rects,
               sum(1 for r in UI_RECTS if r[0] == member),
               good_overlays,
               sum(1 for r in AUTOBUT_OVERLAYS if r[0] == member),
               sha_before[:16], sha256_of_file(target)[:16]))
        if (good_rects != sum(1 for r in UI_RECTS if r[0] == member)
                or good_overlays != sum(1 for r in AUTOBUT_OVERLAYS
                                        if r[0] == member)):
            return 1
    log("the edit of the UI CPS: %d of %d rects and %d of %d overlays exact, "
        "%d px of the factor 4 written"
        % (exact_rects, len(UI_RECTS), exact_overlays, len(AUTOBUT_OVERLAYS),
           total_pixels))
    return 0 if (exact_rects == len(UI_RECTS)
                 and exact_overlays == len(AUTOBUT_OVERLAYS)) else 1


# The sizes of the factor 1 AUTOBUT.SHP sprites of the map page (frames 0
# and 1): the left arrow 16x16 and the right arrow 17x16.
_AUTOBUT_SIZE = {0: (16, 16), 1: (17, 16)}


def patch_w(frame):
    return _AUTOBUT_SIZE[frame][0]


def patch_h(frame):
    return _AUTOBUT_SIZE[frame][1]


def main():
    parser = argparse.ArgumentParser(
        description=__doc__.split("\n")[0])
    parser.add_argument("--root", default="/home/vaskes/loltest/LOL",
                        help="the root of the port (the folder of the tree "
                             "game/)")
    parser.add_argument("--assets", default=None,
                        help="the folder of the improved pack (the default: "
                             "the root of the port + AssetsImproved)")
    args = parser.parse_args()
    root = os.path.abspath(args.root)
    assets_root = (os.path.abspath(args.assets) if args.assets
                   else os.path.join(root, "AssetsImproved"))
    return edit_all(root, assets_root=assets_root)


if __name__ == "__main__":
    sys.exit(main())
