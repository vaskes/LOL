#!/bin/bash
# The test of the scale of the content of 4 (the wave W42.41).
#
# The gate of the wave: the frame of the scale of 1 with the manifest of the
# pack must be the frame of the binary of the operator, byte for byte.
# The frame of the scale of 4 is 1280x800, and the cells that are black in
# it and are not black in the frame of the scale of 1 are the defect of the
# wave (34 cells of the intro, 122 cells of the game).
#
# The run: cd /home/vaskes/loltest/LOL && LOL_FADE_DUMP=0 tools/test_scale4.sh

set -u
cd "$(dirname "$0")/.."

BIN=build-x4/bin/lolcore
MANIFEST=game/graphics/png/manifest_x4.tsv
export LOL_FADE_DUMP=0

if [ ! -x "$BIN" ]; then
	echo "the build of the scale of 4 is not there: $BIN"
	echo "the build of the wave: make -f lolcore/Makefile BUILD=build-x4 -j8"
	exit 1
fi
if [ ! -f "$MANIFEST" ]; then
	echo "the manifest of the factor of 4 is not there: $MANIFEST"
	exit 1
fi

OUT=${TMPDIR:-/tmp}/scale4
mkdir -p "$OUT"

for F in 1200 3000; do
	./$BIN --path=. --lang=en --virtual-clock --quit-frames=$F --screenshot="$OUT/x1-$F.bmp" >"$OUT/x1-$F.log" 2>&1
	LOL_PACK_MANIFEST=$MANIFEST ./$BIN --path=. --lang=en --virtual-clock --quit-frames=$F --screenshot="$OUT/x1m-$F.bmp" >"$OUT/x1m-$F.log" 2>&1
	LOL_PACK_MANIFEST=$MANIFEST ./$BIN --path=. --lang=en --virtual-clock --content-scale=4 --quit-frames=$F --screenshot="$OUT/x4-$F.bmp" >"$OUT/x4-$F.log" 2>&1
	echo "=== $F frames"
	md5sum "$OUT/x1-$F.bmp" "$OUT/x1m-$F.bmp" "$OUT/x4-$F.bmp"
done

echo "=== the gate: the scale of 1 with the manifest is the frame of the operator"
for F in 1200 3000; do
	if cmp -s "$OUT/x1-$F.bmp" "$OUT/x1m-$F.bmp"; then
		echo "$F frames: the frames are the same, the gate holds"
	else
		echo "$F frames: THE GATE IS BROKEN, the frames are not the same"
	fi
done

echo "=== the defect: the cells that are black in the scale of 4 and are not black in the scale of 1"
python3 - "$OUT" <<'PY'
import sys
from PIL import Image
import numpy as np

out = sys.argv[1]
for frames in (1200, 3000):
    try:
        x4 = np.array(Image.open('%s/x4-%d.bmp' % (out, frames)).convert('RGB')).astype(int)
        x1 = np.array(Image.open('%s/x1-%d.bmp' % (out, frames)).convert('RGB')).astype(int)
    except IOError as e:
        print('%d frames: %s' % (frames, e))
        continue
    blocks = x4.reshape(200, 4, 320, 4, 3).transpose(0, 2, 1, 3, 4).reshape(200 * 320, 16, 3)
    cells1 = x1.reshape(200 * 320, 3)
    black4 = (blocks.max(axis=2) == 0).all(axis=1)
    black1 = (cells1.max(axis=1) == 0)
    bad = black4 & ~black1
    print('%d frames: %d cells (%d pixels) are black and are not black at the scale of 1' % (
        frames, bad.sum(), bad.sum() * 16))
PY
