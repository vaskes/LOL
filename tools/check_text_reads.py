#!/usr/bin/env python3
"""The criterion of the wave W14: the runtime of the new path opens no
file of the text of the original game (the files LANDS.ENG, LEVELxx.ENG and
their siblings in French and in German).

The tool reads the trace of the system calls of a run and says whether the
runtime opened a file of the text of the original game.  The text of the
port (the JSON of the strings) is not a file of the original game, and the
trace of it is not a failure.

    python3 tools/check_text_reads.py /tmp/strace_text.log /opt/lol

The tool is red when the runtime opened a file of the text of the original
game: the criterion that nothing can judge must be red, not green.
"""

import os
import re
import sys

OPEN = re.compile(r'openat\([^,]+, "([^"]+)"')

# The extensions of the files of the text of the game.
LANGUAGES = (".ENG", ".FRE", ".GER")


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else '/tmp/strace_text.log'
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
        if not name.upper().endswith(LANGUAGES):
            continue
        opened[name] = opened.get(name, 0) + 1

    if not opened:
        print("the trace of the wave W14: no file of the text of the original game was opened: ok")
        return 0

    print("the trace of the wave W14: the runtime opened %d files of the text of the original game:" % len(opened))
    for name in sorted(opened):
        print("        %s x%d" % (name, opened[name]))
    return 1


if __name__ == '__main__':
    sys.exit(main())
