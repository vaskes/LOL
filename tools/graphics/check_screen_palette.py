#!/usr/bin/env python3
"""Check that the colours of a screen are the entries of the palette of the scene.

The lamp of the game of 1994 is a uniform multiplier of the palette of the
screen, so a screen with the lamp on holds colours that are not the entries
of the palette of its scene.  With the lamp off every colour of the screen is
an entry of the palette of the scene: the palette is 6 bit and the entry is
expanded to 8 bit with v * 255 / 63.

Usage:
    python3 tools/graphics/check_screen_palette.py --shot SCREEN.bmp --palette DUMP
"""

import argparse
import sys

from PIL import Image
import numpy as np


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--shot", required=True, help="the screen of the port")
    parser.add_argument("--palette", required=True, help="the dump of the palette of the screen")
    args = parser.parse_args(argv)

    with open(args.palette, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        print("PROBLEM: the dump of the palette is %d bytes, 768 expected" % len(data))
        return 1

    entries = set()
    for i in range(256):
        r = (data[i * 3 + 0] * 255) // 63
        g = (data[i * 3 + 1] * 255) // 63
        b = (data[i * 3 + 2] * 255) // 63
        entries.add((r, g, b))

    screen = np.array(Image.open(args.shot).convert("RGB"))
    colours = set(map(tuple, screen.reshape(-1, 3)))

    inside = colours & entries
    outside = colours - entries

    print("the distinct colours of the screen: %d" % len(colours))
    print("the entries of the palette of the scene: %d" % len(entries))
    print("the colours of the screen that are in the palette: %d (%.1f%%)" %
          (len(inside), 100.0 * len(inside) / max(1, len(colours))))
    if outside:
        print("the colours of the screen that are not in the palette: %d" % len(outside))
        for colour in sorted(outside)[:10]:
            print("  %s" % (colour,))
    else:
        print("the colours of the screen that are not in the palette: 0")

    return 0 if not outside else 1


if __name__ == "__main__":
    sys.exit(main())
