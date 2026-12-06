#!/usr/bin/env python3
"""The trace of the wave W20: the runtime of the new path opens no file of
the decorations of the levels (.DAT) of the original game, and it reads the
data of the port.

    usage: python3 tools/check_decoration_reads.py <the trace of the run> \
                                      [the data of the port]

The members of the format are the ones the data of the port holds (the .DAT
files of the levels).  The file SOUND.DAT is not one of them: it is the
sound of the cinematics, another format, and the trace of the wave does not
judge it.

The exit code is 0 when the trace holds no file of the .DAT of the original
game and holds the file of the data of the port, and 1 otherwise.
"""

import json
import os
import re
import sys

# The open of a file: the name of the file is in the quotes.
OPEN_RE = re.compile(r'openat\([^,]+, "([^"]+)"')

# The name of the file of the data of the port.
PORT_DATA = "port/data/decorations.json"


def members(path):
    """The names of the members of the format: the .DAT of the levels."""
    if not os.path.exists(path):
        return []

    try:
        with open(path, "r", encoding="utf-8", errors="replace") as handle:
            document = json.load(handle)
    except ValueError:
        return []

    levels = document.get("decorations")
    if not isinstance(levels, dict):
        return []

    return [name.upper() for name in levels.keys()]


def main():
    if len(sys.argv) < 2:
        print("the trace of the run is not there")
        return 1

    port_data = sys.argv[2] if len(sys.argv) > 2 else PORT_DATA
    names = members(port_data)
    if not names:
        print("the members of the format are not known: the data of the port "
              "is not there (%s)" % port_data)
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
        base = os.path.basename(name).upper()
        if base in names:
            # the attempt that failed is not a read of the file of 1994,
            # but it is a try to open it, and the runtime of the new path
            # does not even try
            opened.append(line.strip())
        elif base.lower() == "decorations.json":
            port.append(line.strip())

    if opened:
        print("the trace of the wave W20: the runtime opened %d file(s) of "
              "the decorations of the original game:" % len(opened))
        for line in opened:
            print("  %s" % line)
        return 1

    if not port:
        print("the trace of the wave W20: the data of the port was not read: "
              "the runtime opened no file of the decorations of the original "
              "game, but it did not read the decorations of the port either")
        return 1

    print("the trace of the wave W20: no file of the decorations of the "
          "original game was opened: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
