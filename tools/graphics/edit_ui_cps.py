#!/usr/bin/env python3
"""The baked controls of the two CPS redrawn from the nearest GAMESHP sprites.

The operator's ruling of the 17th of December 2026 (the card C007):
PLAYFLD.CPS and PARCH.CPS carry the UI controls baked in the picture, and at
the factor 4 the neural upscale of the model makes those controls soft and a
little different from the buttons drawn from the pack.  The two pictures of
the factor 4 keep the neural background, and ONLY the rectangles of the baked
controls are replaced by the nearest neighbour x4 of the factor 1 sprites of
GAMESHP.SHP (Image.NEAREST), so the GUI controls come to one standard of the
upscale.  The background outside the 12 rectangles stays the neural upscale
of the model.

The table of the 12 rectangles (UI_RECTS below, the card C007, measured by
the architect on the kit): the rect (member, frame, x, y, w, h) is the rect
(x, y, w, h) of the CPS of the factor 1 (320x200) and the frame of
GAMESHP.SHP; the rect of the factor 4 is (4x, 4y, 4w, 4h).  The 10 rectangles
of PLAYFLD.CPS are the entries idx = frame - 74 of the table buttonX/buttonY
of the engine (gui_lol.cpp:702-703); the frame 78 (the book, 30x19 at
(290, 32)) is NOT baked in the CPS and is left alone; the 2 rectangles of
PARCH.CPS are the two arrow buttons of the map page.  No AUTOBUT.SHP frame
is baked in either CPS.

The source of the sprites is the factor 1 (game/graphics/png/SHP/GAMESHP.SHP);
the target is the factor 4 tree only (game/graphics/png_x4/CPS).  The write is
atomic (the temporary file in the folder of the target and the rename), the
run is idempotent (a picture whose 12 rectangles already hold the edit is
not written again: the second run leaves the files byte-identical), and the
hook of the driver (AssetsImprovementPipelines/SeedVR2/x4_pipeline.py, after
the CPS block) calls edit_all() so a re-bake of the two CPS by the model
cannot undo the edit.

    python3 tools/graphics/edit_ui_cps.py --root /home/vaskes/loltest/LOL
"""
import argparse
import hashlib
import os
import sys

from PIL import Image

FACTOR = 4

# The typed table of the baked controls (the card C007):
# (member, frame of GAMESHP.SHP, x, y, w, h) in the coordinates of the CPS
# of the factor 1 (320x200).  The frame 78 of PLAYFLD is NOT baked (the
# engine draws the book over the stone); the dark plate (276..313, 177..195)
# of PARCH is not a button and is not here.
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
    ("PARCH.CPS", 74, 231, 176, 20, 20),
    ("PARCH.CPS", 75, 252, 176, 20, 20),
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


def nearest_patch(root, frame, width, height):
    """The nearest neighbour x4 of the factor 1 sprite of the frame."""
    source = os.path.join(root, "game/graphics/png/SHP/GAMESHP.SHP",
                          "frame_%03d.png" % frame)
    with Image.open(source) as sprite:
        patch = sprite.convert("RGBA").resize(
            (width * FACTOR, height * FACTOR), Image.NEAREST)
    return patch


def edit_all(root, log=print):
    """The edit of the two CPS of the factor 4; returns 0 when 12 of 12
    rectangles hold the exact nearest x4 after the call."""
    exact = 0
    total_pixels = 0
    for member in MEMBERS:
        target = os.path.join(root, "game/graphics/png_x4/CPS", member,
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
            patch = nearest_patch(root, frame, w, h)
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
        if changed:
            temporary = target + ".tmp"
            picture.save(temporary, format="PNG")
            os.replace(temporary, target)
        with Image.open(target) as check:
            checked = check.convert("RGBA")
        good = 0
        for member_of, frame, x, y, w, h in UI_RECTS:
            if member_of != member:
                continue
            box = (x * FACTOR, y * FACTOR,
                   (x + w) * FACTOR, (y + h) * FACTOR)
            if checked.crop(box) == nearest_patch(root, frame, w, h):
                good += 1
        exact += good
        log("  %s: %d of %d rects written (%d px), %d of %d exact after the "
            "write, sha256 %s -> %s"
            % (member, changed, sum(1 for r in UI_RECTS if r[0] == member),
               sum(r[4] * FACTOR * r[5] * FACTOR
                   for r in UI_RECTS if r[0] == member),
               good, sum(1 for r in UI_RECTS if r[0] == member),
               sha_before[:16], sha256_of_file(target)[:16]))
        if good != sum(1 for r in UI_RECTS if r[0] == member):
            return 1
    log("the edit of the UI CPS: %d of 12 rects exact, %d px of the factor 4"
        % (exact, total_pixels))
    return 0 if exact == len(UI_RECTS) else 1


def main():
    parser = argparse.ArgumentParser(
        description=__doc__.split("\n")[0])
    parser.add_argument("--root", default="/home/vaskes/loltest/LOL",
                        help="the root of the port (the folder of the tree "
                             "game/)")
    args = parser.parse_args()
    return edit_all(os.path.abspath(args.root))


if __name__ == "__main__":
    sys.exit(main())