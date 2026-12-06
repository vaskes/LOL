#!/bin/bash
# The criterion of the wave W18: the runtime of the new path opens no file
# of the maps of the levels (.VMP and .VCN) of the original game, and every
# read of a map comes out of the data of the port.
#
#     bash tools/check_map_reads.sh [the root of the tree]
#
# The script traces a run of the scenario of the operator (the level 1 with
# the clicks in the room of the keep: it is the run that loads the maps of
# the level), counts the files of the maps of the original game that the
# runtime opened, and reads the census of the maps at the end of the run.
#
# The script is red when the runtime opened a file of the maps of the
# original game, when a read of a map came out of the file of 1994, or when
# no read came out of the data of the port.

set -u
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_maps.log}"
LOG="${LOG:-/tmp/map_census.log}"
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
python3 tools/check_map_reads.py "$TRACE"
trace_rc=$?

echo "=== the census of the maps"
census=$(grep -a "MAPCENSUS" "$LOG" | tail -1)
echo "${census:-the census of the maps is not there}"
port_maps=$(echo "$census" | sed -nE 's/.*the maps out of the data of the port: ([0-9]+).*/\1/p')
case "$census" in
	*"the maps out of the file of 1994: 0") census_rc=0 ;;
	*) census_rc=1 ;;
esac
# a census without a read is a census of nothing: it is red.
if [ -z "$port_maps" ] || [ "$port_maps" -eq 0 ]; then
	echo "no read of a map came out of the data of the port: the census is empty"
	census_rc=1
fi

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ]; then
	echo "the criterion of the wave W18: ok"
	exit 0
fi

echo "the criterion of the wave W18: FAILED" >&2
exit 1
