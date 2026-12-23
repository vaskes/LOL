#!/usr/bin/env python3
"""Acceptance corr43: trajectory of palette publications (fade step).

Wave criterion: the fade of the true-colour path must be at the same step as the
fade of the 8-bit path.  The number of publications (PALPUB) by itself does not prove
this: publication occurs identically in both paths (fadePalStep -> setScreenPalette
-> publishPalette).  What proves it is the CONTENT of the palettes and their order.

The script compares two run logs:
  --old  log of the 8-bit path  (W9 wave corpus)
  --new  log of the true colour path

Output: 0 — trajectories match, 1 — mismatch (and prints the difference).
"""
import argparse
import re
import sys

PUB = re.compile(r"PALPUB:\s*pub\s+(\d+)\s+count\s+(\d+)\s+start\s+(\d+)\s+pal\s+([0-9a-f]+)")


def read_track(path):
    """List of (pub, hash) palette publications in order of appearance."""
    track = []
    with open(path, "r", errors="replace") as fh:
        for line in fh:
            m = PUB.search(line)
            if m:
                track.append((int(m.group(1)), m.group(4)))
    return track


def first_divergence(old, new):
    """Index of the first mismatch by palette content (ignoring the pub number)."""
    n = min(len(old), len(new))
    for i in range(n):
        if old[i][1] != new[i][1]:
            return i
    if len(old) != len(new):
        return n
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--old", required=True)
    ap.add_argument("--new", required=True)
    args = ap.parse_args()

    old = read_track(args.old)
    new = read_track(args.new)

    print("palette publications: 8-bit %d, true colour %d" % (len(old), len(new)))
    if not old or not new:
        print("PROBLEM: there is not a single palette publication in the log")
        return 1

    div = first_divergence(old, new)
    old_hashes = set(h for _, h in old)
    new_hashes = set(h for _, h in new)

    if div is None:
        print("trajectories match: publication %d = publication %d" % (len(old), len(new)))
        print("PROBLEMS: 0")
        return 0

    print("first divergence in order: position %d" % div)
    lo = max(0, div - 2)
    print("  8-bit:   " + " ".join("%d:%s" % (i, h) for i, h in old[lo:div + 4]))
    print("  true colour:" + " ".join("%d:%s" % (i, h) for i, h in new[lo:div + 4]))
    only_old = [h for h in (x[1] for x in old) if h not in new_hashes]
    only_new = [h for h in (x[1] for x in new) if h not in old_hashes]
    print("only in 8-bit (%d): %s" % (len(only_old), " ".join(only_old[:12])))
    print("only in true colour (%d): %s" % (len(only_new), " ".join(only_new[:12])))
    print("last palette: 8-bit %s, true colour %s" % (old[-1][1], new[-1][1]))
    print("PROBLEM: palette trajectory does not match (position %d)" % div)
    return 1


if __name__ == "__main__":
    sys.exit(main())
