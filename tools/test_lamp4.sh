#!/bin/bash
# The acceptance of the lamp and the fades under the scale of 4 (the wave
# W42.42).
#
# The lamp of the level is not lit in the first frames of the intro, so the
# environment LOL_LAMP_FACTOR lights it: the lamp of the factor F scales the
# palette of the screen and the art of the factor 4 by the factor F.  The
# script writes the frames of the fade of the lamp (LOL_FADE_DUMP) and prints
# the curve of the art of the factor 4 against the share of the fade: the art
# must be scaled by the factor of the lamp, the way the layer of the indices
# is.
#
# The run: cd /home/vaskes/loltest/LOL && tools/test_lamp4.sh [the factor]

set -u
cd "$(dirname "$0")/.."

BIN=build-x4/bin/lolcore
MANIFEST=game/graphics/png/manifest_x4.tsv
FACTOR=${1:-192}
FRAMES=${2:-1200}

if [ ! -x "$BIN" ]; then
	echo "the build of the scale of 4 is not there: $BIN"
	echo "the build of the wave: make -f lolcore/Makefile BUILD=build-x4 -j8"
	exit 1
fi
if [ ! -f "$MANIFEST" ]; then
	echo "the manifest of the factor of 4 is not there: $MANIFEST"
	exit 1
fi

ROOT=$PWD
OUT=${TMPDIR:-/tmp}/lamp4
rm -rf "$OUT"
mkdir -p "$OUT"

# The frames of the fade are written in the folder of the run, so the run is
# made in the folder of the acceptance.
( cd "$OUT" && LOL_FADE_DUMP=1 LOL_LAMP_FACTOR=$FACTOR LOL_PACK_MANIFEST="$ROOT/$MANIFEST" \
	"$ROOT/$BIN" --path="$ROOT" --lang=en --virtual-clock --content-scale=4 \
	--quit-frames=$FRAMES --screenshot="$OUT/x4.bmp" >"$OUT/run.log" 2>&1 )

if ! grep -q acceptance "$OUT/run.log"; then
	echo "the lamp of the acceptance was not lit: the art of the factor 4 was not on the screen"
	grep -c FADEPIX "$OUT/run.log"
	rm -rf "$OUT"
	exit 1
fi

# The fade of the lamp is the one that follows the acceptance.
SEQ=$(awk '/acceptance/{found=1} found && /FADEPIX: seq=/{split($2,a,"="); print a[2]; exit}' "$OUT/run.log")
STEPS=$(awk -v s="$SEQ" '$2 == "seq="s {split($3,b,"="); if (b[2] > m) m = b[2]} END {print m}' "$OUT/run.log")

echo "=== the lamp of the factor $FACTOR: the fade of the sequence $SEQ, $STEPS steps"
python3 - "$OUT" "$SEQ" "$STEPS" "$FACTOR" <<'PY'
import sys
from PIL import Image
import numpy as np

out, seq, steps, factor = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])

# The art of the factor 4: the portrait of the wizard (the cells 72,32, the
# picture is 176x120, the scale of the content is 4).
ART = (288, 128, 992, 608)

def frame(step):
    return np.array(Image.open('%s/fade_%s_%d.ppm' % (out, seq, step)).convert('RGB')).astype(np.float64)

base = frame(0)
last = frame(steps)
art_base = base[ART[1]:ART[3], ART[0]:ART[2]].mean()
art_last = last[ART[1]:ART[3], ART[0]:ART[2]].mean()

print('the step | the share | the art of the factor 4 | the expected | the difference')
bad = 0
for step in range(1, steps + 1):
    cur = frame(step)
    art = cur[ART[1]:ART[3], ART[0]:ART[2]].mean()
    share = float(step) / steps
    expect = art_base + (art_last - art_base) * share
    diff = art - expect
    if abs(diff) > max(2.0, 0.02 * art_last):
        bad += 1
    print('%6d | %7.4f | %21.2f | %14.2f | %8.2f' % (step, share, art, expect, diff))

# The factor of the lamp: the art of the factor 4 must be scaled by it.
scale = art_last / art_base if art_base else 0
print('the factor of the lamp: %d/256 = %.4f | the art of the factor 4: %.4f | the difference %.4f' % (
    factor, factor / 256.0, scale, abs(scale - factor / 256.0)))
print('the steps that are off: %d of %d' % (bad, steps))
PY

# The frames of the fade are big (3 MB each), and they are not needed after
# the acceptance.
rm -f "$OUT"/fade_*.ppm
echo "the frames of the fade are removed"
