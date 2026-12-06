#!/usr/bin/env python3
"""The trace of the wave W21: the runtime of the new path opens no file of
the text of the cinematics (.DIP) of the original game, and it reads the data
of the port.

    usage: python3 tools/check_dip_reads.py <the trace of the run>

The exit code is 0 when the trace holds no file of the .DIP of the original
game and holds the file of the data of the port, and 1 otherwise.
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
    port = []
    for line in lines:
        match = OPEN_RE.search(line)
        if not match:
            continue
        name = match.group(1)
        if name.upper().endswith(".DIP"):
            # the attempt that failed is not a read of the file of 1994,
            # but it is a try to open it, and the runtime of the new path
            # does not even try
            opened.append(line.strip())
        elif name.lower().endswith("dip.json"):
            port.append(line.strip())

    if opened:
        print("the trace of the wave W21: the runtime opened %d file(s) of "
              "the text of the cinematics of the original game:" % len(opened))
        for line in opened:
            print("  %s" % line)
        return 1

    if not port:
        print("the trace of the wave W21: the data of the port was not read: "
              "the runtime opened no file of the text of the cinematics of the "
              "original game, but it did not read the text of the port either")
        return 1

    print("the trace of the wave W21: no file of the text of the cinematics "
          "of the original game was opened: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
