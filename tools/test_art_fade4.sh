#!/bin/bash
# The acceptance of the art of the factor of 4 under the fade and of the path
# of the geometry of the figures of the pack (the wave W42.43).
#
# The path of the geometry of the figures is the path of the draw of 1994
# that is not a plain one (the shape is cut, turned over or scaled): the
# figures of the level (the monsters, the doors, the items of the map) are
# drawn with it.  The art of the factor of 4 must be the art of the picture
# of the factor of 4, and the fade to the black must take it to the black
# with the same share that the layer of the indices takes.
#
# The run: cd /home/vaskes/loltest/LOL && tools/test_art_fade4.sh [the frames]
#
# The frames: the level of the first scene is loaded at the frame 9286, so
# 12000 frames are enough for the fades of the level and for the figures of
# the path of the geometry.

set -u
cd "$(dirname "$0")/.."

BIN=build-x4/bin/lolcore
MANIFEST=game/graphics/png/manifest_x4.tsv
PLAY=docs/port/playthrough/level1.txt
CHECK=docs/port/acceptance/check_art_fade4.py
FRAMES=${1:-12000}

if [ ! -x "$BIN" ]; then
	echo "the build of the scale of 4 is not there: $BIN"
	echo "the build of the wave: make -f lolcore/Makefile BUILD=build-x4 -j8"
	exit 1
fi
if [ ! -f "$MANIFEST" ]; then
	echo "the manifest of the factor of 4 is not there: $MANIFEST"
	exit 1
fi
if [ ! -f "$PLAY" ]; then
	echo "the script of the playthrough is not there: $PLAY"
	exit 1
fi
if [ ! -f "$CHECK" ]; then
	echo "the checker of the acceptance is not there: $CHECK"
	exit 1
fi

ROOT=$PWD
OUT=${TMPDIR:-/tmp}/artfade4
rm -rf "$OUT"
mkdir -p "$OUT"

# The run of the level at the scale of 4: the measure of the art under the
# fade (LOL_ART_FADE) and the trace of the path of the geometry
# (LOL_GEOM_TRACE) are written in the log of the run.
( cd "$OUT" && LOL_FADE_DUMP=0 LOL_ART_FADE=1 LOL_GEOM_TRACE=1 \
	LOL_PACK_MANIFEST="$ROOT/$MANIFEST" "$ROOT/$BIN" --path="$ROOT" --lang=en \
	--virtual-clock --trace-input --input="$ROOT/$PLAY" --content-scale=4 \
	--quit-frames=$FRAMES --screenshot="$OUT/x4.bmp" >"$OUT/run.log" 2>&1 )

echo "=== the run: $(grep -c 'ARTFADE:' "$OUT/run.log") measures of the art, $(grep -c 'GEOM:' "$OUT/run.log") figures of the path of the geometry"
python3 "$CHECK" "$OUT/run.log"
rc=$?

# The frame of the run is not needed after the acceptance.
rm -f "$OUT/x4.bmp"
echo "the log of the run is in $OUT/run.log"
exit $rc
