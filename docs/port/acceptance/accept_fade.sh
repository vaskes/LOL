#!/bin/sh
# The acceptance of the fade of the true colour path (TASK-W9-FADE-PIXEL).
#
# usage: accept_fade.sh [dir] [frames] [tree]
#   dir    = the directory of the run (the PPM dumps of the steps land there)
#   frames = the limit of the frames of the run (the first fades are early)
#   tree   = the tree of the port (the default: /opt/lol)
#
# Two runs with the same limit of the frames (the same moment of the game):
#   1. the true colour path (the pack is loaded) — the subject of the wave;
#   2. the 8 bit path (no pack) — the corpus of 1994, the trajectory to compare with.
# The trace of the input is on, so that the log holds the line of every presented
# frame ("present: t=...ms frames=N"): the number of the presented frames of a fade
# is the check that the counter of the frames did not shift (the criterion C2).
#
# The PPM dumps of the steps of the fade are opt-in: the true colour run
# sets LOL_FADE_DUMP=1 (the default of the port is off), the 8 bit run
# sets LOL_FADE_DUMP=0; the checker reads the dumps together with the log.
set -e

DIR=${1:-/tmp/fade_accept}
FRAMES=${2:-400}
TREE=${3:-/opt/lol}
BIN=${LOLCORE:-$TREE/build/bin/lolcore}
PACK=${LOL_PACK_MANIFEST:-$TREE/game/graphics/png/manifest.tsv}
CHECK=$TREE/docs/port/acceptance/check_fade_pixel.py
TRAJ=$TREE/docs/port/acceptance/check_fade_trajectory.py

if [ ! -x "$BIN" ]; then
	echo "no binary: $BIN" >&2
	exit 2
fi
if [ ! -f "$PACK" ]; then
	echo "no pack: $PACK" >&2
	exit 2
fi

rm -rf "$DIR" "${DIR}_8bit"
mkdir -p "$DIR" "${DIR}_8bit"

echo "== 1. the true colour path: the subject of the wave ($FRAMES frames)"
cd "$DIR"
# The pack of the PNGs is the default of the port.  The dumps are opt-in.
LOL_FADE_DUMP=1 "$BIN" \
	--path="$TREE" --lang=en --virtual-clock --trace-input \
	--input="$TREE/docs/port/playthrough/level1.txt" \
	--quit-frames="$FRAMES" > "$DIR/run.log" 2>&1 || echo "the run ended with rc=$?"
cp "$DIR/run.log" "$DIR/fade.log"

echo "== 2. the 8 bit path: the trajectory of the corpus of 1994 ($FRAMES frames)"
cd "${DIR}_8bit"
# The path of 1994: the pack is switched off; no fade dumps.
LOL_FADE_DUMP=0 "$BIN" --no-pack \
	--path="$TREE" --lang=en --virtual-clock --trace-input \
	--input="$TREE/docs/port/playthrough/level1.txt" \
	--quit-frames="$FRAMES" > "${DIR}_8bit/run.log" 2>&1 || echo "the run ended with rc=$?"

echo "== 3. the frames of the steps of the fade:"
ls "$DIR"/fade_*.ppm 2>/dev/null | head -5 || echo "no PPM dumps: the port did not dump them"

echo "== 4. the checker of the frames (C1 and C3):"
python3 "$CHECK" "$DIR" --tol 2

echo "== 5. the checker of the trajectory (C2):"
python3 "$TRAJ" "$DIR/run.log" "${DIR}_8bit/run.log"
