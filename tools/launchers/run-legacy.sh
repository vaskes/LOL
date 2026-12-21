#!/bin/bash
# The legacy run of Lands of Lore: the pack of the factor 1 (the true-colour
# path of 1994) in the wide field of 416x234 cells, the field of the game at
# 320x200 cells.  The atlas panel and the minimap come with the first frame of
# the game (startupNew / loadGameState), the way the tested build runs.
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

# The legacy path reads the manifest of the factor 1 of the pack
# (game/graphics/png/manifest.tsv) and the wide field is on by default.
unset LOL_PACK LOL_PACK_MANIFEST LOL_PACK_FRAME

exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" --interactive \
    --window="${LOL_WINDOW:-600x450}" --content-scale=1 "$@"
