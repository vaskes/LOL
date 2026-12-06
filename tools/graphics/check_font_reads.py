#!/usr/bin/env python3
"""The criterion of the wave W12: the runtime of the new path opens no
member of the original game of the format of the fonts (the FNT of DOS).

The tool reads the trace of the system calls of a run and says whether the
runtime opened a font of the original game.  A font of the port (the JSON
of the metrics and the atlas of the PNGs) is not a font of the original
game, and the trace of it is not a failure.

    python3 tools/graphics/check_font_reads.py /tmp/strace_fnt.log /opt/lol

The tool is red when the runtime opened a font of the original game: the
criterion that nothing can judge must be red, not green.
"""

import os
import re
import sys

OPEN = re.compile(r'openat\([^,]+, "([^"]+)"')


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else '/tmp/strace_fnt.log'
    root = sys.argv[2] if len(sys.argv) > 2 else '/opt/lol'
    root = root.rstrip('/') + '/'

    opened = {}
    for line in open(path, errors='replace'):
        match = OPEN.search(line)
        if not match:
            continue
        name = match.group(1)
        if not name.startswith(root):
            continue
        if os.path.splitext(name)[1].upper() != '.FNT':
            continue
        opened[name] = opened.get(name, 0) + 1

    if not opened:
        print("the trace of the wave W12: no FNT of the original game was opened: ok")
        return 0

    print("the trace of the wave W12: the runtime opened %d FNT of the original game:"
          % len(opened))
    for name in sorted(opened):
        print("        %s x%d" % (name, opened[name]))
    return 1


if __name__ == '__main__':
    sys.exit(main())
