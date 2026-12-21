#!/bin/bash
# The legacy run of Lands of Lore: the graphics of 1994 at 320x200 cells,
# the 8-bit path of the game (no pack of the PNGs, no wide field).
#
# It runs the same binary as run-x4.sh: build100/bin/lolcore.
set -u

ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT" || exit 1

BIN="$ROOT/build100/bin/lolcore"
if [ ! -x "$BIN" ]; then
    echo "run-legacy.sh: there is no executable $BIN" >&2
    exit 1
fi

# The legacy path takes no manifest of the factor 4, and it does not read
# the pack of the PNGs.
unset LOL_PACK_MANIFEST LOL_PACK_FRAME
export LOL_PACK=off

exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" --interactive \
    --window="${LOL_WINDOW:-800x600}" --content-scale=1 --no-wide --no-pack "$@"
