#!/usr/bin/env python3
"""The trajectory of the fade (the criterion C2 of TASK-W9-FADE-PIXEL).

The counter of the frames of the host must not shift: the same moment of the game must
be the same number of the frame in the 8 bit path and in the true colour path.  The
fade is the place where the two paths could part: the number of the presented frames
of a fade is the number of the steps of the fade plus one (the last step is presented
once more, when the ramp is over and nothing changes any more).

The script counts the presented frames inside every fade of two logs and compares
them.  The log of the run has the lines of the host:
    present: t=%ums frames=%u

Usage:
    check_fade_trajectory.py <log-true-colour> <log-8-bit> [--tol 0]

Exit code 0 = the trajectory is the same, 1 = it parted, 2 = nothing to judge.
"""

import argparse
import os
import re
import sys


def fades_of(path):
    """The number of the presented frames of every fade of a log."""
    counts = {}
    current = None
    with open(path, "r", errors="replace") as handle:
        for line in handle:
            match = re.match(r"FADEIN: seq (\d+)", line)
            if match:
                current = int(match.group(1))
                counts.setdefault(current, {"presents": 0, "steps": [], "declared": 0})
                continue
            if current is None:
                continue
            match = re.match(r"present: t=\d+ms frames=(\d+)", line)
            if match:
                counts[current]["presents"] += 1
                continue
            match = re.match(r"FADEPIX: seq=(\d+) step=(\d+) of (\d+)", line)
            if match:
                seq, step, of = (int(g) for g in match.groups())
                entry = counts.setdefault(seq, {"presents": 0, "steps": [], "declared": 0})
                entry["steps"].append(step)
                entry["declared"] = of
    return counts


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log_true")
    parser.add_argument("log_8bit")
    parser.add_argument("--tol", type=int, default=0)
    args = parser.parse_args()

    for path in (args.log_true, args.log_8bit):
        if not os.path.exists(path):
            print("FAIL: no log: %s" % path)
            return 2

    tc = fades_of(args.log_true)
    old = fades_of(args.log_8bit)
    if not tc or not old:
        print("FAIL: no fade in one of the logs")
        return 2

    problems = 0
    checked = 0
    print("fade | the true colour path | the 8 bit path | the difference")
    for seq in sorted(tc):
        if seq not in old:
            print("  %3d | %6d presents | %s | the 8 bit path has no such fade"
                  % (seq, tc[seq]["presents"], "-"))
            continue
        a = tc[seq]["presents"]
        b = old[seq]["presents"]
        diff = a - b
        flag = ""
        if abs(diff) > args.tol:
            flag = "  <-- the trajectory parted"
            problems += 1
        checked += 1
        print("  %3d | %6d presents | %6d presents | %+d%s" % (seq, a, b, diff, flag))

    print("fades compared: %d, differences above the tolerance: %d" % (checked, problems))
    if not checked:
        print("FAIL: nothing to judge")
        return 2
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
