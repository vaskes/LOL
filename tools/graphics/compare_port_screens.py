#!/usr/bin/env python3
"""Compare the screen of the new port (the true colour path) with the screen
of the old port (the 8 bit path) of the same moment.

The frames of the pack that are on the screen are the ones the report of the
locator of the wave W9 names: every one of them is compared pixel by pixel,
and the whole screen is compared as well.

The control is the same screen with the frames moved by one pixel: it has to
differ, otherwise the zeros would mean nothing.

Usage:
    python3 tools/graphics/compare_port_screens.py --old OLD.bmp --new NEW.bmp \\
        --located REPORT.json [--out REPORT.md]
"""

import argparse
import json
import os
import sys

from PIL import Image
import numpy as np


def read_image(path):
    image = Image.open(path).convert("RGB")
    return np.array(image)


def compare(old, new, frames):
    """The frames that are the same, the pixels and the differences."""
    same = 0
    pixels = 0
    diff = 0
    failed = []
    for frame in frames:
        x = frame["x"]
        y = frame["y"]
        w = frame["width"]
        h = frame["height"]
        if x + w > old.shape[1] or y + h > old.shape[0]:
            failed.append((frame, "the frame is outside of the screen"))
            continue
        a = old[y:y + h, x:x + w].astype(int)
        b = new[y:y + h, x:x + w].astype(int)
        d = int((a != b).any(axis=2).sum())
        pixels += w * h
        if d == 0:
            same += 1
        else:
            diff += d
            failed.append((frame, "%d differing pixels" % d))
    return same, pixels, diff, failed


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--old", required=True, help="the screen of the old port")
    parser.add_argument("--new", required=True, help="the screen of the new port")
    parser.add_argument("--located", required=True, help="the report of the locator")
    parser.add_argument("--out", help="the file of the report")
    args = parser.parse_args(argv)

    old = read_image(args.old)
    new = read_image(args.new)
    if old.shape != new.shape:
        print("PROBLEM: the sizes of the screens are different: %s and %s" %
              (old.shape, new.shape))
        return 1

    with open(args.located) as handle:
        frames = json.load(handle)

    same, pixels, diff, failed = compare(old, new, frames)

    # The control: the whole screen, moved by one pixel to the right.  The
    # screen of the new port against the screen of the old port one pixel
    # further to the right has to differ, or the zeros would mean nothing.
    shifted_old = old[:, :-1]
    shifted_new = new[:, 1:]
    c_diff = int((shifted_old.astype(int) != shifted_new.astype(int)).any(axis=2).sum())

    whole = int((old.astype(int) != new.astype(int)).any(axis=2).sum())

    print("the frames of the pack on the screen   %d" % len(frames))
    print("the frames that are the same            %d" % same)
    print("the pixels of the frames                %d" % pixels)
    print("the differing pixels of the frames      %d" % diff)
    print("the control (the whole screen one pixel right) %d differing pixels" % c_diff)
    print("the differing pixels of the whole screen %d of %d" % (whole, old.shape[0] * old.shape[1]))
    for frame, why in failed:
        print("  the frame %s#%d at %d,%d: %s" %
              (frame["member"], frame["frame"], frame["x"], frame["y"], why))

    if args.out:
        with open(args.out, "w") as handle:
            handle.write("the old port: %s\n" % args.old)
            handle.write("the new port: %s\n" % args.new)
            handle.write("the frames of the pack on the screen: %d\n" % len(frames))
            handle.write("the frames that are the same: %d\n" % same)
            handle.write("the pixels of the frames: %d\n" % pixels)
            handle.write("the differing pixels of the frames: %d\n" % diff)
            handle.write("the control (the whole screen one pixel right): %d differing pixels\n" % c_diff)
            handle.write("the differing pixels of the whole screen: %d of %d\n" %
                         (whole, old.shape[0] * old.shape[1]))
            for frame, why in failed:
                handle.write("  the frame %s#%d at %d,%d: %s\n" %
                             (frame["member"], frame["frame"], frame["x"], frame["y"], why))

    return 0 if diff == 0 and c_diff > 0 else 1


if __name__ == "__main__":
    sys.exit(main())
