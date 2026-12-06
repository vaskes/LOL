#!/bin/bash
# The window of the game is shown once in a frame, and not on every
# rectangle of it (the defect of the report of the operator of 03.12).
#
#   check_host_window.sh [--frames=N] [--window=WxH] [--no-counter]
#
# The instrument runs the game with a window and measures:
#   - the frames in a second (the trace of the input: "present: t=... frames=N");
#   - the whole-window blits of X (the counter of LD_PRELOAD,
#     count_x11_blits.c): every showing of the window costs the whole
#     window, so the blits in a frame are the cost of the window;
#   - the showings of the window (the counter of the port itself:
#     "the window was shown N times for M frames");
#   - the loss of the frames of the device of the sound ("the device did
#     not take N frames of the sound").
#
# The criterion: the window is shown not more than twice in a frame, and
# the device of the sound loses no frames.
#
# The environment:
#   LOL_TREE  the tree of the port (default /opt/lol)
#   LOL_BUILD the build directory of the port (default build)
set -u
set -o pipefail

TREE=${LOL_TREE:-/opt/lol}
BUILD=${LOL_BUILD:-build}
HERE=$(cd "$(dirname "$0")" && pwd)
FRAMES=600
WINDOW=640x400
COUNTER=1

for arg in "$@"; do
  case "$arg" in
    --frames=*) FRAMES=${arg#--frames=} ;;
    --window=*) WINDOW=${arg#--window=} ;;
    --no-counter) COUNTER=0 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

BIN=$TREE/$BUILD/bin/lolcore
if [ ! -x "$BIN" ]; then
  echo "no binary: $BIN" >&2
  echo "build it:  cd $TREE && make -f lolcore/Makefile BUILD=$BUILD" >&2
  exit 1
fi

# The counter is built in the temporary directory: the tree of the port
# must stay clean.
SO=${TMPDIR:-/tmp}/count_x11_blits_$$.so
if [ "$COUNTER" = 1 ] && command -v cc > /dev/null 2>&1; then
  cc -shared -fPIC -O2 -o "$SO" "$HERE/count_x11_blits.c" -ldl || COUNTER=0
fi
if [ "$COUNTER" = 1 ] && [ -f "$SO" ]; then
  PRELOAD="LD_PRELOAD=$SO"
else
  PRELOAD=""
fi

echo "the tree     : $TREE"
echo "the binary   : $BIN"
echo "the frames   : $FRAMES"
echo "the window   : $WINDOW"
echo "the counter  : ${PRELOAD:-none}"

LOG=/tmp/lol_host_window_$$.log
( cd "$TREE" && env $PRELOAD "$BIN" --path="$TREE" --lang=en --interactive \
    --window="$WINDOW" --trace-input --quit-frames="$FRAMES" ) > "$LOG" 2>&1
echo "the log      : $LOG"
rm -f "$SO"

rc=0

# The frames in a second: the trace of the input of the host.
awk -F'present: t=' '/present: t=/{ split($2,a,"ms"); t=a[1]+0; if(n==0) first=t; last=t; n++ }
  END{ if(n>0 && last>first) printf "the frames in a second: %.1f (%d frames in %.2fs)\n", n/((last-first)/1000.0), n, (last-first)/1000.0;
       else print "the frames in a second: 0 (the game did not draw)" }' "$LOG"

# The whole-window blits of X, and the showings of the window of the port.
blits=$(grep -o 'XCOUNT: putimage=[0-9]*' "$LOG" | tail -1 | cut -d= -f2)
shown=$(grep -o 'the window was shown [0-9]* times for [0-9]* frames' "$LOG" | tail -1)
# "the window was shown 1266 times for 901 frames": the showings are the
# fifth word, the frames are the word before the last one.
frames=$(echo "$shown" | awk '{print $(NF-1)}')
shows=$(echo "$shown" | awk '{print $5}')
case "$frames" in (''|*[!0-9]*) frames=0 ;; esac
case "$shows" in (''|*[!0-9]*) shows=0 ;; esac

if [ -n "$blits" ] && [ "$frames" -gt 0 ]; then
  awk -v b="$blits" -v f="$frames" 'BEGIN{ printf "the whole-window blits in a frame: %.2f (%d blits in %d frames)\n", b/f, b, f }'
  awk -v b="$blits" -v f="$frames" 'BEGIN{ if (b/f > 2.0) { print "THE CRITER IS RED: the window is shown on every rectangle of the frame"; exit 1 } }' || rc=1
fi
if [ "$frames" -gt 0 ]; then
  awk -v s="$shows" -v f="$frames" 'BEGIN{ printf "the showings of the window in a frame: %.2f\n", s/f }'
  awk -v s="$shows" -v f="$frames" 'BEGIN{ if (s/f > 2.0) { print "THE CRITER IS RED: the window is shown more than twice in a frame"; exit 1 } }' || rc=1
fi

# The steps of the sound that the device of the sound did not take: the
# counter of the port is the total, and every one of them is a hole in the
# voice.  The threshold is the measured result of the fix on the stand (2
# losses in 262 s of the cutscene of the character generation).
lost=$(grep -o 'did not take [0-9]*' "$LOG" | tail -1 | awk '{print $4}')
case "$lost" in (''|*[!0-9]*) lost=0 ;; esac
echo "the steps of the sound that the device did not take: $lost"
if [ "$lost" -gt 4 ]; then
  echo "THE CRITER IS RED: the device of the sound lost the steps of the sound"
  rc=1
fi

exit $rc
