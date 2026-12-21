#!/bin/bash
# The x4 run of Lands of Lore: the true-colour pack of the factor of 4
# (the pictures in AssetsImproved at the root of the tree, the manifest
# game/graphics/png/manifest_x4.tsv), the art of the maps at the factor of 4
# (game/graphics/maps_x4/manifest.tsv) and the wide field of 416x234 cells
# (the panel of the atlas with the minimap when the game loads a save).
#
# It runs the same binary as run-legacy.sh: build100/bin/lolcore.
set -u

ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT" || exit 1

BIN="$ROOT/build100/bin/lolcore"
MANIFEST="$ROOT/game/graphics/png/manifest_x4.tsv"
MAPART="$ROOT/game/graphics/maps_x4/manifest.tsv"

if [ ! -x "$BIN" ]; then
    echo "run-x4.sh: there is no executable $BIN" >&2
    exit 1
fi
if [ ! -f "$MANIFEST" ]; then
    echo "run-x4.sh: there is no manifest of the factor 4: $MANIFEST" >&2
    exit 1
fi
if [ ! -f "$MAPART" ]; then
    echo "run-x4.sh: there is no manifest of the art of the maps: $MAPART" >&2
    exit 1
fi

unset LOL_PACK LOL_PACK_FRAME
export LOL_PACK_MANIFEST="$MANIFEST"

exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" --interactive \
    --window="${LOL_WINDOW:-1280x800}" --content-scale=4 "$@"
