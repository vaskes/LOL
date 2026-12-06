#!/usr/bin/env python3
"""The trace of the wave W24: the runtime of the new path opens no file of the
original delivery of the game at all.

    usage: python3 tools/check_no_original.py <the trace of the run>

The exit code is 0 when the trace holds no open of a file of the original
delivery (the extracted members, the files of the ISO and the files of the
delivery of the floppy) and 1 otherwise.

The paths of the original delivery are the ones that the tree of the port
keeps for the build (the pipeline reads them) and for the gates of 1994 (the
path --no-pack reads them as the oracle).  The runtime of the new path must
not touch them: the assets of the port are the files of the tree of the port.
"""

import re
import sys

# The open of a file: the name of the file is in the quotes.
OPEN_RE = re.compile(r'openat\([^,]+, "([^"]+)"')

# The places of the tree that hold the original delivery of the game.
ORIGINAL_PLACES = ("/extracted/", "/game/_iso/", "/source/")

# The formats of the game that the port must not open any more.
ORIGINAL_FORMATS = (
    ".shp", ".cps", ".wsa", ".fnt", ".tim", ".inf", ".ini", ".cmz", ".wll",
    ".vmp", ".vcn", ".tlc", ".dat", ".dip", ".fdt", ".tlk", ".pal", ".pak",
)


def main():
    if len(sys.argv) < 2:
        print("the trace of the run is not there")
        return 1

    with open(sys.argv[1], "r", encoding="utf-8", errors="replace") as handle:
        lines = handle.readlines()

    original = []
    formats = []
    port = []
    for line in lines:
        match = OPEN_RE.search(line)
        if not match:
            continue
        name = match.group(1)
        if not name.startswith("/"):
            continue
        if any(place in name for place in ORIGINAL_PLACES):
            original.append(line.strip())
        elif name.lower().endswith(ORIGINAL_FORMATS):
            formats.append(line.strip())
        elif "/port/data/" in name or "/game/graphics/png/" in name:
            port.append(line.strip())

    if original:
        print("the trace of the wave W24: the runtime opened %d file(s) of the "
              "original delivery of the game:" % len(original))
        for line in original:
            print("  %s" % line)
        return 1

    if formats:
        print("the trace of the wave W24: the runtime opened %d file(s) of the "
              "formats of the original game:" % len(formats))
        for line in formats:
            print("  %s" % line)
        return 1

    if not port:
        print("the trace of the wave W24: the runtime opened no file of the "
              "original delivery, but it did not read the assets of the port "
              "either: the criterion cannot judge")
        return 1

    print("the trace of the wave W24: no file of the original delivery was "
          "opened: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
