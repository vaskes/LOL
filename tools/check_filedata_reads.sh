#!/bin/bash
# The criterion of the wave W22: the runtime of the new path opens no file of
# the list of the files of the game (.FDT) of the original game, and every
# read of the list comes out of the data of the port.
#
#     bash tools/check_filedata_reads.sh [the root of the tree]
#
# The script traces a run of the scenario of the operator (the level 1 with
# the clicks in the room of the keep: it is the run that loads the list of the
# files of the game), counts the files of the list of the original game that
# the runtime opened, and reads the census at the end of the run.
#
# The script is red when the runtime opened a file of the list of the files of
# the original game, when a read came out of the file of 1994, or when no read
# came out of the data of the port.

set -u
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_filedata.log}"
LOG="${LOG:-/tmp/filedata_census.log}"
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
python3 tools/check_filedata_reads.py "$TRACE"
trace_rc=$?

echo "=== the census of the list of the files of the game"
census=$(grep -a "FDTCENSUS" "$LOG" | tail -1)
echo "${census:-the census of the list of the files of the game is not there}"
port_fdt=$(echo "$census" | sed -nE 's/.*the list of the files of the game out of the data of the port: ([0-9]+).*/\1/p')
case "$census" in
	*"the list of the files of the game out of the file of 1994: 0") census_rc=0 ;;
	*) census_rc=1 ;;
esac
# a census without a read is a census of nothing: it is red.
if [ -z "$port_fdt" ] || [ "$port_fdt" -eq 0 ]; then
	echo "no read of the list of the files of the game came out of the data of the port: the census is empty"
	census_rc=1
fi

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ]; then
	echo "the criterion of the wave W22: ok"
	exit 0
fi

echo "the criterion of the wave W22: FAILED" >&2
exit 1
