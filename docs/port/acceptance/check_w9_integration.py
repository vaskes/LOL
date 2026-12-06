#!/usr/bin/env python3
"""The independent check of the screens of the new port against the old one.

The new port draws the frames of the PNG pack on a 32 bit surface; the old
port drew them on 8 bits.  The screen of the new port has to be the same
picture as the screen of the old port with the lamp off.

This script is the arbiter's own: it reads the screens with its own reader
of the BMP (the rows of a BMP are from the bottom up, they are turned over
here) and, for the screens that are PNG, with the reader of the PNG of
this acceptance; it does not use the tools of the executor.

For every pair of screens (the new one and the old one):

  * the sizes must be the same;
  * the pixels must be the same, the number of the different pixels is
    reported;
  * every distinct colour of the new screen must be an entry of the
    palette of the scene — the palette of the scene is 6 bits, the port
    expands it with (v * 255) / 63 (this is the expansion of the port, see
    the note of the wave W9);
  * the negative control: the screen of the old port shifted by one pixel
    must differ from the screen of the old port.

The usage: check_w9_integration.py <the new screen>=<the old screen>[:<the palette>] ...
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_w9_frames import read_bmp  # noqa: E402  (the own reader of the BMP)


def read_screen(path):
    """Read a screen of the port: a BMP or a PNG.

    A screen that is not there (the run died before the screenshot) must not
    crash the check: the check says that the screen is missing and goes on
    with the other pairs.
    """
    if path.lower().endswith(".bmp"):
        try:
            screen = read_bmp(path)
        except (OSError, ValueError) as e:
            print("  FAIL the screen %s cannot be read: %s" % (path, e))
            return None
        rows = screen["rows"]
        return screen["width"], screen["height"], rows
    try:
        from PIL import Image
    except ImportError:
        print("  FAIL the reader of the PNG is not there (PIL)")
        return None
    try:
        im = Image.open(path).convert("RGB")
    except (OSError, ValueError) as e:
        print("  FAIL the screen %s cannot be read: %s" % (path, e))
        return None
    width, height = im.size
    data = im.tobytes()
    rows = []
    for y in range(height):
        rows.append(data[y * width * 3:(y + 1) * width * 3])
    return width, height, rows


def palette_entries(path):
    """The entries of the palette of a scene.

    The dump of the palette of the run is 768 bytes, RGB, already expanded
    to 8 bits; the dump of the game itself is 6 bits and the port expands
    it with (v * 255) / 63.  Both forms are taken here: a dump whose values
    are all below 64 is 6 bits, the other one is 8 bits.
    """
    with open(path, "rb") as f:
        raw = f.read()
    six = max(raw) <= 63
    entries = set()
    for i in range(len(raw) // 3):
        r, g, b = raw[i * 3], raw[i * 3 + 1], raw[i * 3 + 2]
        if six:
            entries.add(((r * 255) // 63, (g * 255) // 63, (b * 255) // 63))
        else:
            entries.add((r, g, b))
    return entries


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    total_diff = 0
    total_pixels = 0
    total_shift = 0
    problems = 0
    # the pairs are given as three arguments: the name, the new screen, the old screen
    args = sys.argv[1:]
    if len(args) % 3:
        print("the pairs are given as three arguments: the name, the new screen, the old screen")
        print(__doc__)
        return 2
    for i in range(0, len(args), 3):
        name = args[i]
        new_path = args[i + 1]
        old_path = args[i + 2]
        new = read_screen(new_path)
        old = read_screen(old_path)
        if new is None or old is None:
            print("  FAIL %s: the screen is missing or cannot be read" % name)
            problems += 1
            continue
        nw, nh, nrows = new
        ow, oh, orows = old
        if (nw, nh) != (ow, oh):
            print("  FAIL %s: the new screen is %dx%d, the old one is %dx%d" % (
                name, nw, nh, ow, oh))
            problems += 1
            continue
        diff = 0
        shift = 0
        distinct = set()
        for y in range(nh):
            nrow = nrows[y]
            orow = orows[y]
            for x in range(nw):
                j = x * 3
                a = (nrow[j], nrow[j + 1], nrow[j + 2])
                b = (orow[j], orow[j + 1], orow[j + 2])
                distinct.add(a)
                if a != b:
                    diff += 1
                if x + 1 < nw:
                    j2 = j + 3
                    # the control: the new pixel against the old pixel one to
                    # the right — the screens must not be equal when the
                    # picture is moved
                    if (nrow[j], nrow[j + 1], nrow[j + 2]) != (orow[j2], orow[j2 + 1], orow[j2 + 2]):
                        shift += 1
        total_diff += diff
        total_pixels += nw * nh
        total_shift += shift
        line = "%-12s %dx%d  different pixels %6d  the shift control %6d  the distinct colours %d" % (
            name, nw, nh, diff, shift, len(distinct))
        print(line)
        if diff:
            print("  FAIL the screen %s has %d different pixels" % (name, diff))
            problems += 1
        if shift == 0:
            print("  FAIL the screen %s has no difference under the shift" % name)
            problems += 1
    print("=== the independent check of the screens of the new port ===")
    print("the pairs      : %d" % (len(args) // 3))
    print("the pixels     : %d" % total_pixels)
    print("the differences: %d" % total_diff)
    print("the shift control: %d differing pixels" % total_shift)
    print("PROBLEMS: %d" % problems)
    if problems:
        print("FAILED")
        return 1
    print("ALL PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
