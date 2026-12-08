#!/usr/bin/env python3
"""The pairs of the member and the key of the palette out of the census of
the draws of a run: the tool of the pack of the PNGs takes them, so that
every member is baked under every palette it was drawn with."""

import re
import sys

LINE = re.compile(r"^CENSUS: member (\S+) frame (\d+) key (\S*)$")


def main(argv):
    if len(argv) < 2:
        print("usage: census_keys.py <log> [out]", file=sys.stderr)
        return 2

    pairs = {}
    draws = 0
    with open(argv[1], "r", errors="replace") as handle:
        for line in handle:
            match = LINE.match(line.strip())
            if not match:
                continue
            draws += 1
            member, frame, key = match.group(1), match.group(2), match.group(3)
            pairs.setdefault(member, set()).add(key)

    out = argv[2] if len(argv) > 2 else None
    lines = []
    for member in sorted(pairs):
        for key in sorted(pairs[member]):
            lines.append("%s\t%s" % (member, key))

    text = "\n".join(lines) + ("\n" if lines else "")
    if out:
        with open(out, "w") as handle:
            handle.write(text)
    else:
        sys.stdout.write(text)

    print("%d draws, %d members, %d pairs" % (draws, len(pairs), len(lines)),
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
