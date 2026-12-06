#!/usr/bin/env python3
"""The trace of the wave W16: the runtime of the new path opens no file of
the blocks of the levels (.CMZ) of the original game.

    usage: python3 tools/check_block_reads.py <the trace of the run>

The exit code is 0 when the trace holds no file of the .CMZ of the original
game, and 1 otherwise.
"""

import re
import sys

# The open of a file: the name of the file is in the quotes.
OPEN_RE = re.compile(r'openat\([^,]+, "([^"]+)"')


def main():
    if len(sys.argv) < 2:
        print("the trace of the run is not there")
        return 1

    with open(sys.argv[1], "r", encoding="utf-8", errors="replace") as handle:
        lines = handle.readlines()

    opened = []
    for line in lines:
        match = OPEN_RE.search(line)
        if not match:
            continue
        name = match.group(1)
        if not name.upper().endswith(".CMZ"):
            continue
        # the attempt that failed is not a read of the file of 1994, but
        # it is a try to open it, and the runtime of the new path does not
        # even try
        opened.append(line.strip())

    if not opened:
        print("the trace of the wave W16: no file of the blocks of the original ",
              "game was opened: ok")
        return 0

    print("the trace of the wave W16: the runtime opened %d file(s) of the ",
          "blocks of the original game:" % len(opened))
    for line in opened:
        print("  %s" % line)
    return 1


if __name__ == "__main__":
    sys.exit(main())
