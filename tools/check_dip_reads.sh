#!/bin/bash
# The criterion of the wave W21: the runtime of the new path opens no file of
# the text of the cinematics (.DIP) of the original game, and every read of
# the text comes out of the data of the port.
#
#     bash tools/check_dip_reads.sh [the root of the tree]
#
# The script traces a run of the scenario of the operator (the level 1 with
# the clicks in the room of the keep: it is the run that plays the intro, the
# cinematic that reads the text), counts the files of the text of the
# cinematics of the original game that the runtime opened, and reads the
# census at the end of the run.
#
# The script is red when the runtime opened a file of the text of the
# cinematics of the original game, when a read came out of the file of 1994,
# or when no read came out of the data of the port.

set -u
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_dip.log}"
LOG="${LOG:-/tmp/dip_census.log}"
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
python3 tools/check_dip_reads.py "$TRACE"
trace_rc=$?

echo "=== the census of the text of the cinematics"
census=$(grep -a "DIPCENSUS" "$LOG" | tail -1)
echo "${census:-the census of the text of the cinematics is not there}"
port_dip=$(echo "$census" | sed -nE 's/.*the text of the cinematics out of the data of the port: ([0-9]+).*/\1/p')
case "$census" in
	*"the text of the cinematics out of the file of 1994: 0") census_rc=0 ;;
	*) census_rc=1 ;;
esac
# a census without a read is a census of nothing: it is red.
if [ -z "$port_dip" ] || [ "$port_dip" -eq 0 ]; then
	echo "no read of the text of the cinematics came out of the data of the port: the census is empty"
	census_rc=1
fi

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ]; then
	echo "the criterion of the wave W21: ok"
	exit 0
fi

echo "the criterion of the wave W21: FAILED" >&2
exit 1
