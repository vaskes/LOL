#!/bin/bash
# The criterion of the wave W17: the runtime of the new path opens no file
# of the walls of the levels (.WLL) of the original game, and every read
# of the table of the walls comes out of the data of the port.
#
#     bash tools/check_wall_reads.sh [the root of the tree]
#
# The script traces a run of the scenario of the operator (the level 1 with
# the clicks in the room of the keep: it is the run that loads the walls of
# the level), counts the files of the walls of the original game that the
# runtime opened, and reads the census of the walls at the end of the run.
#
# The script is red when the runtime opened a file of the walls of the
# original game, when a read of the walls came out of the file of 1994, or
# when no read came out of the data of the port.

set -u
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_walls.log}"
LOG="${LOG:-/tmp/wall_census.log}"
BUILD="${BUILD:-build}"
ITERATIONS="${ITERATIONS:-80000}"
SCENARIO="${SCENARIO:-docs/port/playthrough/level1_click.txt}"

cd "$ROOT" || {
	echo "the tree of the game is not there: $ROOT" >&2
	exit 1
}

rm -f "$TRACE" "$LOG"
timeout "${TIMEOUT:-600}" strace -f -e trace=openat -o "$TRACE" \
    "$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock \
    --input="$SCENARIO" --quit-iterations="$ITERATIONS" \
    > "$LOG" 2>&1
rc=$?

echo "=== the run (rc=$rc)"
echo "=== the trace of the run"
python3 tools/check_wall_reads.py "$TRACE"
trace_rc=$?

echo "=== the census of the walls"
census=$(grep -a "WALLCENSUS" "$LOG" | tail -1)
echo "${census:-the census of the walls is not there}"
port_walls=$(echo "$census" | sed -nE 's/.*the walls out of the data of the port: ([0-9]+).*/\1/p')
case "$census" in
	*"the walls out of the file of 1994: 0") census_rc=0 ;;
	*) census_rc=1 ;;
esac
# a census without a read is a census of nothing: it is red.
if [ -z "$port_walls" ] || [ "$port_walls" -eq 0 ]; then
	echo "no read of the walls came out of the data of the port: the census is empty"
	census_rc=1
fi

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ]; then
	echo "the criterion of the wave W17: ok"
	exit 0
fi

echo "the criterion of the wave W17: FAILED" >&2
exit 1
