#!/usr/bin/env python3
"""The negative control of the criterion of the fade (TASK-W9-FADE-PIXEL).

The criterion C3 says: the frame of a step of a fade is the lerp of the frame of the
source palette and the frame of the target palette, within 2 on a channel.  The control
of the criterion is the mechanism of 1994: the ramp of the palette.  Every entry of the
palette moves to its own target by a constant per step, so the palette of a step is NOT
the lerp of the two ends.  This script measures the margin of the failure on the
palettes of the corpus (the publications of the palette of a run of the 8 bit path).

Usage:
    check_fade_ramp.py <run-dir> [--tol 2]

The run directory holds:
    run.log         the stderr of the run (the FADEIN and the PALPUB lines)
    pal.NNN         the palette of the publication NNN (256 RGB triples)

Exit code 0 = the criterion discriminates (the old mechanism is outside the
tolerance), 1 = the criterion does not discriminate, 2 = the run does not hold the
subject.
"""

import argparse
import os
import re
import sys


def read_palette(path):
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) < 768:
        raise ValueError("%s is too short (%d bytes)" % (path, len(data)))
    return data[:768]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("run_dir")
    parser.add_argument("--tol", type=int, default=2)
    args = parser.parse_args()

    log_path = os.path.join(args.run_dir, "run.log")
    if not os.path.exists(log_path):
        print("FAIL: no run.log in %s" % args.run_dir)
        return 2

    windows = []
    current = None
    with open(log_path, "r", errors="replace") as handle:
        for line in handle:
            match = re.match(r"FADEIN: seq (\d+) screen ([0-9a-f]+) target ([0-9a-f]+)", line)
            if match:
                current = {"seq": int(match.group(1)), "pubs": []}
                windows.append(current)
                continue
            match = re.match(r"PALPUB: pub (\d+) count \d+ start \d+ pal ([0-9a-f]+)", line)
            if match and current is not None:
                current["pubs"].append(int(match.group(1)))

    if not windows:
        print("FAIL: no fade in the log")
        return 2

    worst = 0.0
    worst_seq = -1
    print("fades: %d" % len(windows))
    for window in windows:
        pubs = window["pubs"]
        if len(pubs) < 3:
            print("  seq %d: %d publications, too few" % (window["seq"], len(pubs)))
            continue
        first, last = pubs[0], pubs[-1]
        try:
            src = read_palette(os.path.join(args.run_dir, "pal.%03d" % first))
            tgt = read_palette(os.path.join(args.run_dir, "pal.%03d" % last))
        except (IOError, OSError, ValueError) as exc:
            print("  seq %d: %s" % (window["seq"], exc))
            continue
        span = last - first
        dev_max = 0.0
        dev_at = None
        for pub in pubs[1:-1]:
            try:
                pal = read_palette(os.path.join(args.run_dir, "pal.%03d" % pub))
            except (IOError, OSError, ValueError):
                continue
            t = (pub - first) / float(span)
            for i in range(768):
                want = src[i] + (tgt[i] - src[i]) * t
                dev = abs(pal[i] - want)
                if dev > dev_max:
                    dev_max = dev
                    dev_at = (pub, i, pal[i], want)
        print("  seq %d: publications %d..%d (%d), max deviation from the lerp: %.2f"
              % (window["seq"], first, last, len(pubs), dev_max))
        if dev_at:
            print("      at the publication %d, the entry %d: %d, the lerp would give %.2f"
                  % dev_at)
        if dev_max > worst:
            worst = dev_max
            worst_seq = window["seq"]

    print("worst deviation of the ramp of the palette: %.2f (tolerance %d), fade seq %d"
          % (worst, args.tol, worst_seq))
    if worst > args.tol:
        print("CONTROL OK: the mechanism of 1994 is outside the tolerance => the "
              "criterion C3 sees its subject")
        return 0
    print("CONTROL FAIL: the ramp of the palette is inside the tolerance => the "
          "criterion C3 does not see the difference of the mechanisms")
    return 1


if __name__ == "__main__":
    sys.exit(main())
