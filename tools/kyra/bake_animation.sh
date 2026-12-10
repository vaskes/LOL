#!/bin/bash
# Bake the frames of a movie into a video.
#
#   bash tools/kyra/bake_animation.sh <MEMBER> [the file of the video]
#
# The frames are the full frames of the screen (the tree
# game/graphics/full): 320x200, the background of the scene with the movie
# over it.  The time between the frames is the delay of the game (the
# meta.json of the movie holds it in milliseconds), and the sound of the
# movie is the WAV of the tree of the sound (the metadata of the movie,
# game/graphics/wsa/<MEMBER>.json, holds the name of it).
#
# Without ffmpeg the frames are only listed: the tree of the frames is the
# delivery, and ffmpeg is not in every machine.
set -u

ROOT=${LOL_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}
MEMBER=${1:-}
if [ -z "$MEMBER" ]; then
	echo "bake_animation.sh: the name of a movie is needed (ACCEPT.WSA)" >&2
	exit 2
fi
OUT=${2:-$ROOT/game/graphics/full/$MEMBER/movie.mp4}

DIR=$ROOT/game/graphics/full/$MEMBER
if [ ! -d "$DIR" ]; then
	echo "bake_animation.sh: no frames of $MEMBER in $DIR" >&2
	echo "bake_animation.sh: make them with: bash tools/kyra/run_port.sh frames" >&2
	exit 1
fi

DELAY=$(python3 - "$DIR/meta.json" <<'PYEOF'
import json
import sys
try:
    meta = json.load(open(sys.argv[1]))
except Exception:
    print("")
    raise SystemExit(0)
print(meta.get("frame_delay_ms") or "")
PYEOF
)

SOUND=$(python3 - "$ROOT/game/graphics/wsa/$MEMBER.json" <<'PYEOF'
import json
import os
import sys
path = sys.argv[1]
if not os.path.exists(path):
    print("")
    raise SystemExit(0)
try:
    meta = json.load(open(path))
except Exception:
    print("")
    raise SystemExit(0)
for sound in meta.get("sounds", []):
    name = sound.get("file") or ""
    if name and os.path.exists(os.path.join(sys.argv[2], name)):
        print(name)
        break
PYEOF
"$ROOT" "$ROOT/game/audio/wav"
)

if [ -z "$DELAY" ]; then
	DELAY=160
	echo "bake_animation.sh: no delay in the metadata of $MEMBER: $DELAY ms is used"
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
	echo "bake_animation.sh: no ffmpeg: the frames of $MEMBER are in $DIR"
	ls "$DIR" | head -20
	exit 0
fi

FPS=$(python3 -c "print(1000.0 / $DELAY)")
ARGS=(-y -framerate "$FPS" -i "$DIR/frame_%03d.png")
if [ -n "$SOUND" ] && [ -f "$ROOT/game/audio/wav/$SOUND" ]; then
	ARGS=(-y -framerate "$FPS" -i "$DIR/frame_%03d.png" -i "$ROOT/game/audio/wav/$SOUND" -shortest)
fi
echo "bake_animation.sh: $MEMBER, $FPS fps, the sound: ${SOUND:-none}"
ffmpeg "${ARGS[@]}" -pix_fmt yuv420p -vf "scale=640:400:flags=neighbor" "$OUT"
echo "bake_animation.sh: the video: $OUT"
