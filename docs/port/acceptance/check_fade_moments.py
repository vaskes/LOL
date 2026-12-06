#!/usr/bin/env python3
"""Where the fades stand by the frames, and are the moments of the wave inside them?

The probe holds the lines of the presented frames ("present: t=...ms frames=N") and the
lines of the fades ("FADEIN: seq N ...").  The frame of a fade is the frame of the last
presented frame before the line of the fade.  The window of a fade is the frames from
its line to the line of the next fade.

Usage:
    check_fade_moments.py <probe.log> [moment ...]

The moments are the frames of the scenes of the wave (chargen 15000, keep 25500,
base25000 25000, sw2_30000 7600, scene3 7596, scene3b 7586).
"""

import re
import sys


def main():
    if len(sys.argv) < 2:
        print("usage: check_fade_moments.py <probe.log> [moment ...]")
        return 2

    path = sys.argv[1]
    moments = [int(a) for a in sys.argv[2:]]

    frame = 0
    fades = []
    with open(path, "r", errors="replace") as handle:
        for line in handle:
            match = re.match(r"present: t=\d+ms frames=(\d+)", line)
            if match:
                frame = int(match.group(1))
                continue
            match = re.match(r"FADEIN: seq (\d+) screen ([0-9a-f]+) target ([0-9a-f]+)", line)
            if match:
                fades.append((int(match.group(1)), frame, match.group(2), match.group(3)))

    if not fades:
        print("no fade in the log")
        return 2

    print("fades: %d, the last frame of the probe: %d" % (len(fades), frame))
    inside = 0
    for index, (seq, start, screen, target) in enumerate(fades):
        end = fades[index + 1][1] if index + 1 < len(fades) else frame
        print("  seq %d: the frames %d..%d (the palette %s -> %s)"
              % (seq, start, end, screen, target))
        for moment in moments:
            if start <= moment <= end:
                inside += 1
                print("      the moment %d is INSIDE this fade" % moment)

    print("the moments inside a fade: %d of %d" % (inside, len(moments)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
