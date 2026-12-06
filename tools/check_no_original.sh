#!/bin/bash
# The criterion of the wave W24: the runtime of the new path opens no file of
# the original delivery of the game at all.
#
#     bash tools/check_no_original.sh [the root of the tree] [--without-original]
#
# The script traces a run of the scenario of the operator (the level 1 with the
# clicks in the room of the keep), counts the files of the original delivery
# (the extracted members, the files of the ISO and the files of the delivery of
# the floppy) that the runtime opened, and reads the census at the end of the
# run.
#
# The script is red when the runtime opened a file of the original delivery,
# when a read came out of the file of 1994, when a census of the run is empty
# (the criterion cannot judge), or when the run did not finish with the code 0.
#
# The strong mode of the criterion (the flag --without-original) hides the
# original delivery of the game before the run and restores it after: the run
# must finish with the same code, the trace must hold no attempt to open the
# files of the original delivery at all, and the tree must be whole after it.

set -u
ROOT="${1:-/opt/lol}"
MODE="${2:-}"
TRACE="${TRACE:-/tmp/strace_no_original.log}"
LOG="${LOG:-/tmp/no_original_census.log}"
BUILD="${BUILD:-build}"
ITERATIONS="${ITERATIONS:-80000}"
SCENARIO="${SCENARIO:-docs/port/playthrough/level1_click.txt}"
HIDE="${HIDE:-/opt/hidden_original}"

cd "$ROOT" || {
	echo "the tree of the game is not there: $ROOT" >&2
	exit 1
}

restore_original() {
	if [ -d "$HIDE/extracted" ]; then mv "$HIDE/extracted" "$ROOT/extracted"; fi
	if [ -d "$HIDE/source" ]; then mv "$HIDE/source" "$ROOT/source"; fi
	if [ -d "$HIDE/_iso" ]; then mv "$HIDE/_iso" "$ROOT/game/_iso"; fi
	rmdir "$HIDE" 2>/dev/null
}

attempts=0

if [ "$MODE" = "--without-original" ]; then
	mkdir -p "$HIDE"
	mv extracted "$HIDE/extracted"
	mv source "$HIDE/source"
	mv game/_iso "$HIDE/_iso"
	trap restore_original EXIT
	echo "=== the original delivery of the game is hidden"
fi

rm -f "$TRACE" "$LOG"
timeout "${TIMEOUT:-600}" strace -f -e trace=openat -o "$TRACE"     "$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock     --input="$SCENARIO" --quit-iterations="$ITERATIONS"     > "$LOG" 2>&1
rc=$?

if [ "$MODE" = "--without-original" ]; then
	echo "=== the attempts to open the files of the original delivery:"
	attempts=$(grep -a -c -E 'extracted|game/_iso|/source/' "$TRACE")
	echo "$attempts"
	restore_original
	trap - EXIT
	echo "=== the original delivery of the game is restored"
fi

echo "=== the run (rc=$rc)"
echo "=== the trace of the run"
python3 tools/check_no_original.py "$TRACE"
trace_rc=$?

echo "=== the census of the run"
census=$(grep -a -E "CENSUS" "$LOG" | tail -20)
echo "${census:-the census of the run is not there}"

# Every census that counts the reads of the port must be non-empty, and not
# one read may come out of the file of 1994.  The censuses that have another
# shape (the pack, the glyphs) are read as they are.
census_rc=0
empty=$(echo "$census" | grep -E "CENSUS" | grep "out of the data of the port" | grep -v -E "out of the data of the port: [1-9]")
if [ -n "$empty" ]; then
	echo "a census of the run is empty: the criterion cannot judge"
	echo "$empty"
	census_rc=1
fi
from1994=$(echo "$census" | grep -E "CENSUS" | grep "out of the file of 1994" | grep -v -E "out of the file of 1994: 0")
if [ -n "$from1994" ]; then
	echo "a read came out of the file of 1994: the criterion is red"
	echo "$from1994"
	census_rc=1
fi

run_rc=0
if [ "$rc" -ne 0 ]; then
	echo "the run did not finish with the code 0: rc=$rc"
	run_rc=1
fi

if [ "$MODE" = "--without-original" ] && [ "$attempts" -ne 0 ]; then
	echo "the runtime tried to open $attempts file(s) of the original delivery: the criterion is red"
	trace_rc=1
fi

if [ "$trace_rc" -eq 0 ] && [ "$census_rc" -eq 0 ] && [ "$run_rc" -eq 0 ]; then
	echo "the criterion of the wave W24: ok"
	exit 0
fi

echo "the criterion of the wave W24: FAILED" >&2
exit 1
