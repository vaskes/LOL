#!/usr/bin/env python3
"""The art of the maps of the levels at the factor of 4: the nearest pixel.

The pictures of the factor of 1 of the primitives of the maps live in the
folder of the pack of the maps (game/graphics/maps_x4/LEVELxx/*.png), and
the pictures of the factor of 4 live in the folder next to it
(game/graphics/maps_x4_x4/LEVELxx/*.png).  The pass of the model (the wave
W42.48, tools/graphics/esrgan_batch.py) made the pictures of the factor of 4
out of the pictures of the factor of 1; the report of the operator of the
16th of December 2026: the model invents the detail that the primitive of
1994 does not hold, and the walls and the ground of the level are not
accurate.  The word of the operator: the pictures of the levels are scaled
by the nearest pixel.

This tool makes the picture of the factor of 4 as the pixel of the picture
of the factor of 1, every cell of 4x4 pixels of one colour (the way the
field of the factor of 1 is scaled to the host).  The manifest of the art
of the maps is written after the pass the way build_map_art.py writes it
(the digest of the picture of the factor of 1 and the sizes of the factor
of 4 do not move).

    python3 tools/graphics/nearest_map_art.py --out=game/graphics/maps_x4
    python3 tools/graphics/nearest_map_art.py --out=game/graphics/maps_x4 --check
"""

import argparse
import os
import sys

from PIL import Image
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_map_art


def pictures(out):
    """The pictures of the factor of 1: the path relative to the folder."""
    found = []
    for level in sorted(os.listdir(out)):
        folder = os.path.join(out, level)
        if not level.startswith("LEVEL") or not os.path.isdir(folder):
            continue
        for name in sorted(os.listdir(folder)):
            if name.endswith(".png"):
                found.append(os.path.join(level, name))
    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", default="game/graphics/maps_x4",
                        help="the folder of the pictures of the factor of 1")
    parser.add_argument("--x4", default="",
                        help="the folder of the factor of 4 (default: out + _x4)")
    parser.add_argument("--check", action="store_true",
                        help="check the folder of the factor of 4, write nothing")
    args = parser.parse_args(argv)

    out = os.path.abspath(args.out)
    x4 = os.path.abspath(args.x4) if args.x4 else out + "_x4"
    rels = pictures(out)
    if not rels:
        print("no pictures of the factor of 1 in %s" % out, file=sys.stderr)
        return 1

    bad = []
    for rel in rels:
        src = Image.open(os.path.join(out, rel)).convert("RGBA")
        dst = os.path.join(x4, rel)
        if args.check:
            if not os.path.exists(dst):
                bad.append((rel, "missing"))
                continue
            got = np.asarray(Image.open(dst).convert("RGBA"))
            want = np.asarray(src.resize((src.width * 4, src.height * 4), Image.NEAREST))
            if got.shape != want.shape:
                bad.append((rel, "size %dx%d" % (got.shape[1], got.shape[0])))
            elif not bool((got == want).all()):
                bad.append((rel, "pixels"))
        else:
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            src.resize((src.width * 4, src.height * 4), Image.NEAREST).save(dst, optimize=True)

    if args.check:
        print("the pictures of the factor of 4: %d checked, %d bad" % (len(rels), len(bad)))
        for rel, why in bad[:10]:
            print("  %s: %s" % (rel, why))
        return 1 if bad else 0

    print("the pictures of the factor of 4: %d written" % len(rels))
    if os.path.exists(os.path.join(out, "index.tsv")):
        build_map_art.write_manifest(out, build_map_art.read_index(out), x4)
    return 0


if __name__ == "__main__":
    sys.exit(main())
