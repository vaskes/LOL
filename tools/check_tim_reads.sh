#!/bin/bash
# The criterion of the wave W13: the runtime of the new path opens no
# member of the original game of the format of the cinematics, and every
# cinematic of the run comes out of the data of the port.
#
#     bash tools/check_tim_reads.sh [the root of the tree]
#
# The script traces a run of the level 1, counts the cinematics of the
# original game that the runtime opened, and reads the census of the
# cinematics at the end of the run.  It is red when the runtime opened a
# cinematic of the original game, or when a cinematic came out of the file
# of 1994.

set -u
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_tim.log}"
LOG="${LOG:-/tmp/tim_census.log}"
BUILD="${BUILD:-build}"
ITERATIONS="${ITERATIONS:-25000}"

cd "$ROOT" || {
	echo "the tree of the game is not there: $ROOT" >&2
	exit 1
}

rm -f "$TRACE" "$LOG"
timeout "${TIMEOUT:-300}" strace -f -e trace=openat -o "$TRACE" \
    "$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock \
    --input=docs/port/playthrough/level1.txt --quit-iterations="$ITERATIONS" \
    > "$LOG" 2>&1
rc=$?

echo "=== the run (rc=$rc)"
echo "=== the trace of the run"
python3 tools/check_tim_reads.py "$TRACE" "$ROOT"
trace_rc=$?

echo "=== the census of the cinematics"
census=$(grep -a "TIMCENSUS" "$LOG" | tail -1)
echo "${census:-the census of the cinematics is not there}"
case "$census" in
	*"the cinematics out of the file of 1994: 0") census_rc=0 ;;
	*) census_rc=1 ;;
esac

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ]; then
	echo "the criterion of the wave W13: ok"
	exit 0
fi

echo "the criterion of the wave W13: FAILED" >&2
exit 1
