#!/bin/bash
# The criterion of the wave W9-CONNECT: the runtime does not open a .SHP or
# a .WSA of the original game.  The script traces a run of the level 1 and
# counts the files it opens.
#
#     bash tools/graphics/measure_pack_reads.sh [the root of the tree]

set -e
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_pack.log}"
BUILD="${BUILD:-build29}"

cd "$ROOT"
rm -f "$TRACE"
timeout "${TIMEOUT:-300}" strace -f -e trace=openat,read,pread64 -o "$TRACE" \
    "$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock \
    --input=docs/port/playthrough/level1.txt --quit-iterations=25000 \
    --screenshot-iteration=25000 --screenshot=/tmp/strace_pack.bmp \
    > /dev/null 2>&1

python3 tools/graphics/measure_pack_reads.py "$TRACE" "$ROOT"
