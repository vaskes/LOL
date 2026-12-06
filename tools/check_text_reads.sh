#!/bin/bash
# The criterion of the wave W14: the runtime of the new path opens no file
# of the text of the original game, every string of the run comes out of the
# data of the port, and the text of the port is the text of 1994.
#
#     bash tools/check_text_reads.sh [the root of the tree]
#
# The script traces a run of the level 1, counts the files of the text of
# the original game that the runtime opened, and reads the census of the
# text at the end of the run.  Then it runs the game once more with the
# check of the wave (--verify-text): that run reads the file of 1994 as
# well and compares every string of the run with the text of the port.
#
# The script is red when the runtime opened a file of the text of the
# original game, when a string came out of the file of 1994, when no string
# came out of the data of the port, or when the text of the port is not the
# text of 1994.

set -u
ROOT="${1:-/opt/lol}"
TRACE="${TRACE:-/tmp/strace_text.log}"
LOG="${LOG:-/tmp/text_census.log}"
VLOG="${VLOG:-/tmp/text_verify.log}"
BUILD="${BUILD:-build}"
ITERATIONS="${ITERATIONS:-25000}"

cd "$ROOT" || {
	echo "the tree of the game is not there: $ROOT" >&2
	exit 1
}

rm -f "$TRACE" "$LOG" "$VLOG"
timeout "${TIMEOUT:-300}" strace -f -e trace=openat -o "$TRACE" \
    "$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock \
    --input=docs/port/playthrough/level1.txt --quit-iterations="$ITERATIONS" \
    > "$LOG" 2>&1
rc=$?

echo "=== the run (rc=$rc)"
echo "=== the trace of the run"
python3 tools/check_text_reads.py "$TRACE" "$ROOT"
trace_rc=$?

echo "=== the census of the text"
census=$(grep -a "TEXTCENSUS" "$LOG" | tail -1)
echo "${census:-the census of the text is not there}"
port_strings=$(echo "$census" | sed -nE 's/.*the strings out of the data of the port: ([0-9]+).*/\1/p')
case "$census" in
	*"the strings out of the file of 1994: 0, the differences: 0") census_rc=0 ;;
	*) census_rc=1 ;;
esac
# a census without a string is a census of nothing: it is red.
if [ -z "$port_strings" ] || [ "$port_strings" -eq 0 ]; then
	echo "no string came out of the data of the port: the census is empty"
	census_rc=1
fi

echo "=== the check of the text (the run with --verify-text)"
timeout "${TIMEOUT:-300}" "$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock \
    --verify-text \
    --input=docs/port/playthrough/level1.txt --quit-iterations="$ITERATIONS" \
    > "$VLOG" 2>&1
vrc=$?
vcensus=$(grep -a "TEXTCENSUS" "$VLOG" | tail -1)
echo "${vcensus:-the census of the check is not there}"
case "$vcensus" in
	*"the differences: 0") verify_rc=0 ;;
	*) verify_rc=1 ;;
esac

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ] && [ "$verify_rc" -eq 0 ]; then
	echo "the criterion of the wave W14: ok"
	exit 0
fi

echo "the criterion of the wave W14: FAILED" >&2
exit 1
