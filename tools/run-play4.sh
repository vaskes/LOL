#!/bin/bash
# The launch of the game at the scale of the content of 4 (the wave W42.43).
#
#   cd /home/vaskes/loltest/LOL
#   tools/run-play4.sh [the options of the run]
#
# The window is 1280x800: the frame of the scale of 4 is 1280x800 (the frame
# of the game of 1994 is 320x200 and every cell of the game is a block of
# 4x4 pixels).  The mouse of the player is given the coordinates of the
# cells of the game, so the click lands on the same place as at the scale
# of 1.  Another size of the window: --window=640x400 (the frame of the
# scale of 4 is then shown in it, reduced).
#
# The manifest of the factor of 4 is needed: it tells the port where the
# picture of the factor of 4 of every member of the pack is.
#
# The scale of 1 (the binary of the operator) is launched as it always was:
#
#   LOL_FADE_DUMP=0 ./build100/bin/lolcore --path=. --interactive --window=640x400
#
# The language of the game: the port has the English, the French and the
# German one (--lang=en|fr|de).

set -u
cd "$(dirname "$0")/.."
ROOT=$PWD

if [ ! -x "$ROOT/build-x4/bin/lolcore" ]; then
	echo "the build of the scale of 4 is not there: build-x4/bin/lolcore"
	echo "the build of the wave: make -f lolcore/Makefile BUILD=build-x4 -j8"
	exit 1
fi

MANIFEST=$ROOT/game/graphics/png/manifest_x4.tsv
if [ ! -f "$MANIFEST" ]; then
	echo "the manifest of the factor of 4 is not there: $MANIFEST"
	exit 1
fi

# The window of the scale of 4 is 1280x800, unless the run asks for another
# one.
HAS_WINDOW=0
for arg in "$@"; do
	case "$arg" in
		--window=*) HAS_WINDOW=1 ;;
	esac
done
if [ "$HAS_WINDOW" -eq 0 ]; then
	set -- --window=1280x800 "$@"
fi

# The frames of the steps of the fade are not written (they are 3 MB a
# piece): the acceptance writes them when it needs them.
export LOL_FADE_DUMP=0
export LOL_PACK_MANIFEST="$MANIFEST"

exec "$ROOT/build-x4/bin/lolcore" --path="$ROOT" --lang=en --interactive \
	--content-scale=4 "$@"
