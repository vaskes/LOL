#!/bin/bash
# The mouth of the speaker follows the voice of the line (the defect B3).
#
# The run of the measurement is on the REAL clock.  The voice is played by
# the mixer of the host in the real time (the mixer eats the samples of the
# sound by itself), while the virtual clock of the acceptance runs the time
# of the game faster than the voice: on the virtual clock the length of the
# animation of the mouth (in the time of the game) is not comparable with
# the length of the voice, and the same scenario does not pass there.
#
#   check_voice_mouth.sh [--control] [--log=<the stamped trace>]
#
#   --control  the same scenario on the virtual clock is run as well: the
#              instrument must say that the sync is broken there (the clock
#              of the corpus is not the clock of the criterion);
#   --log      the trace is not run again, it is read (the trace of a run
#              that is already made).
#
# The environment:
#   LOL_TREE  the tree of the port (default /opt/lol)
#   LOL_BUILD the build directory of the port (default build)
#   LOL_INPUT the scenario of the dialogue (default the one of the acceptance)
#   LOL_QUIT  the iteration the run stops at (default 27000)
#   LOL_TIMEOUT the seconds of a run (default 1500)
set -u
set -o pipefail

TREE=${LOL_TREE:-/opt/lol}
BUILD=${LOL_BUILD:-build}
HERE=$(cd "$(dirname "$0")" && pwd)
SCENARIO=${LOL_INPUT:-$HERE/b3-voice.txt}
QUIT=${LOL_QUIT:-27000}
TIMEOUT=${LOL_TIMEOUT:-1500}
CONTROL=0
LOG=""
for arg in "$@"; do
  case "$arg" in
    --control) CONTROL=1 ;;
    --log=*) LOG=${arg#--log=} ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

BIN=$TREE/$BUILD/bin/lolcore
if [ ! -x "$BIN" ]; then
  echo "no binary: $BIN" >&2
  echo "build it:  cd $TREE && make -f lolcore/Makefile BUILD=$BUILD" >&2
  exit 1
fi

if [ -f "$TREE/game/graphics/png/manifest.tsv" ]; then
  export LOL_PACK_MANIFEST=$TREE/game/graphics/png/manifest.tsv
fi

echo "the tree     : $TREE"
echo "the binary   : $BIN"
echo "the scenario : $SCENARIO"

run_port() {
  name=$1
  clock=$2
  trace=/tmp/lol_mouth_${name}_$$.trace
  echo "=== the run: $name ($clock) ==="
  ( cd "$TREE" && timeout "$TIMEOUT" "$BIN" --path="$TREE" --lang=en $clock \
      --input="$SCENARIO" --quit-iterations="$QUIT" 2>&1 \
      | python3 "$HERE/stamp_log.py" > "$trace" )
  echo "  the rc of the run: $? (the trace: $trace, $(wc -l < "$trace") lines)"
  echo "$trace"
}

rc=0
if [ -n "$LOG" ]; then
  trace=$LOG
  echo "=== the trace is read: $trace ==="
else
  trace=$(run_port real "" | tail -1)
fi
python3 "$HERE/check_voice_mouth.py" --path="$TREE" --log="$trace" || rc=1

if [ "$CONTROL" = 1 ]; then
  echo "=== the control: the same scenario on the virtual clock ==="
  vtrace=$(run_port virtual --virtual-clock | tail -1)
  python3 "$HERE/check_voice_mouth.py" --path="$TREE" --log="$vtrace"
  if [ $? = 0 ]; then
    echo "  THE CONTROL IS RED: the instrument passes on the virtual clock, where the"
    echo "  time of the game runs faster than the voice: the measurement is blind"
    rc=1
  else
    echo "  the control is green: the instrument sees that the virtual clock breaks"
    echo "  the sync (the criterion is measured on the real clock)"
  fi
fi

exit $rc
