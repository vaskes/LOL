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

# The delay between the frames (the meta.json of the movie).
DELAY=$(python3 -c 'import json,sys
try:
    meta = json.load(open(sys.argv[1]))
except Exception:
    print("")
    sys.exit(0)
print(meta.get("frame_delay_ms") or "")' "$DIR/meta.json")

# The sound of the movie (the metadata of the movie and the tree of the
# sound).
SOUND=$(python3 -c 'import json,os,sys
path = sys.argv[1]
root = sys.argv[2]
if not os.path.exists(path):
    print("")
    sys.exit(0)
try:
    meta = json.load(open(path))
except Exception:
    print("")
    sys.exit(0)
for sound in meta.get("sounds", []):
    name = sound.get("file") or ""
    if name and os.path.exists(os.path.join(root, name)):
        print(name)
        break' "$ROOT/game/graphics/wsa/$MEMBER.json" "$ROOT/game/audio/wav")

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
if [ -n "$SOUND" ] && [ -f "$ROOT/game/audio/wav/$SOUND" ]; then
	echo "bake_animation.sh: $MEMBER, $FPS fps, the sound: $SOUND"
	ffmpeg -y -framerate "$FPS" -i "$DIR/frame_%03d.png" \
		-i "$ROOT/game/audio/wav/$SOUND" -shortest \
		-pix_fmt yuv420p -vf "scale=640:400:flags=neighbor" "$OUT"
else
	echo "bake_animation.sh: $MEMBER, $FPS fps, no sound"
	ffmpeg -y -framerate "$FPS" -i "$DIR/frame_%03d.png" \
		-pix_fmt yuv420p -vf "scale=640:400:flags=neighbor" "$OUT"
fi
echo "bake_animation.sh: the video: $OUT"
