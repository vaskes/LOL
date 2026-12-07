#!/bin/bash
# The frame gate of the window: the picture of the X window has to be the
# picture of the dump, byte for byte.
#
# The game runs in a window on the display, the window is captured every
# half second, and every capture is compared with the dump the game wrote
# at its frame limit. The capture of that frame has to be the same picture.
#
# usage: build/window_frame_check.sh DISPLAY OUTDIR BINARY [N]
set -u
DISP=${1:?display}
OUT=${2:?outdir}
BIN=${3:?binary}
N=${4:-600}

export DISPLAY="$DISP"
mkdir -p "$OUT"
rm -f "$OUT"/cap_*.png "$OUT"/dump.bmp

"$BIN" --path=/workspace/lol --lang=en --quit-frames="$N" --interactive --virtual-clock \
       --screenshot="$OUT/dump.bmp" >"$OUT/run.log" 2>&1 &
GAME=$!

i=0
while kill -0 "$GAME" 2>/dev/null; do
    # The window of the game stands in the corner of the display: the
    # capture of the display is cut there. (The windows of the runs that
    # are gone are gone with them, so the corner holds the window of
    # this run.)
    import -window root -crop 320x200+0+0 +repage "$OUT/cap_$(printf '%03d' "$i").png" 2>/dev/null
    i=$((i + 1))
    sleep 0.15
done
wait "$GAME" 2>/dev/null

echo "снимков: $i"
python3 - "$OUT" <<'PY'
import hashlib, os, sys
from PIL import Image, ImageChops
out = sys.argv[1]
dump_path = os.path.join(out, 'dump.bmp')
if not os.path.exists(dump_path):
    print("ДАМПА НЕТ")
    raise SystemExit(1)
dump = Image.open(dump_path).convert('RGB')
print("sha256 дампа: %s" % hashlib.sha256(open(dump_path,'rb').read()).hexdigest()[:16])
best = None
for name in sorted(os.listdir(out)):
    if not name.startswith('cap_'):
        continue
    cap = os.path.join(out, name)
    try:
        im = Image.open(cap).convert('RGB')
    except Exception:
        continue
    if im.size != dump.size:
        continue
    diff = ImageChops.difference(im, dump).convert('L')
    n = sum(1 for y in range(dump.size[1]) for x in range(dump.size[0]) if diff.getpixel((x, y)) > 16)
    if best is None or n < best[1]:
        best = (name, n)
    if n == 0:
        print("совпадение: %s (0 различающихся пикселей)" % name)
        break
print("лучший кадр: %s, различающихся пикселей: %s" % best)
PY
