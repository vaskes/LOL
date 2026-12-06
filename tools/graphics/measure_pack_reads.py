#!/usr/bin/env python3
"""Count the files that a run of the port opens, by their kind.

The criterion of the wave W9-CONNECT is that the runtime does not open a
member of the original game of the two formats of the graphics (the SHP and
the WSA): every figure comes out of the pack of the PNGs.  The tool reads
the trace of the system calls of a run and says which files of the tree the
runtime opened.

    strace -f -e trace=openat,read,pread64 -o /tmp/strace.log build29/bin/lolcore ...
    python3 tools/graphics/measure_pack_reads.py /tmp/strace.log

The files of the pack and the data of the port are counted apart: they are
the files the port is meant to read.
"""

import collections
import os
import re
import sys

OPEN = re.compile(r'openat\([^,]+, "([^"]+)"')


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else '/tmp/strace_pack.log'
    root = sys.argv[2] if len(sys.argv) > 2 else '/opt/lol'
    root = root.rstrip('/') + '/'

    groups = collections.defaultdict(set)
    counts = collections.Counter()

    for line in open(path, errors='replace'):
        match = OPEN.search(line)
        if not match:
            continue
        name = match.group(1)
        if not name.startswith(root):
            continue
        rel = name[len(root):]
        ext = os.path.splitext(rel)[1].upper()
        if rel.startswith('game/graphics/png/'):
            groups['THE PACK OF THE PNGS'].add('')
            continue
        if rel.startswith('port/data/'):
            groups['THE DATA OF THE PORT'].add(os.path.basename(rel))
            continue
        groups[ext].add(rel)
        counts[rel] += 1

    for ext in sorted(groups):
        names = sorted(groups[ext])
        print('%-6s %3d members' % (ext or '?', len(names)))
        for name in names[:40]:
            print('        %s x%d' % (name, counts[name]))
        if len(names) > 40:
            print('        ... and %d more' % (len(names) - 40))


if __name__ == '__main__':
    main()
