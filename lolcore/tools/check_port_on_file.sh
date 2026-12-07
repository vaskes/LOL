#!/bin/sh
# check_port_on_file.sh -- the port lives on the file of the tables.
#
# The port must read the tables of the engine out of the file of the tables
# (the JSON of the contract) and never out of the binary archive of the
# engine data.  This check runs the port with the trace of the openings and
# proves that:
#
#   (a) the file of the tables is opened exactly once;
#   (b) the archive of the engine data is never opened;
#   (c) the level of the first level loads ("location: KEEP");
#   (d) the frame of the dialogue is the same as the frame that is given
#       (the same md5).
#
# The run is limited: --quit-frames and a timeout.  The log of the run and
# the trace are written in the directory that is given, not in /tmp: the log
# of a run to the dialogue is big, and /tmp is a small tmpfs.
#
# Usage (from the root of the port):
#
#   sh lolcore/tools/check_port_on_file.sh <the run directory> [the md5 of
#   the frame that is expected] [the iteration of the frame]
#
# The md5 of the frame is optional: without it the check does the three
# first points and prints the md5 of the frame it took.

set -u

TREE="$(cd "$(dirname "$0")/../.." && pwd)"
RUN="${1:-/tmp/port-on-file}"
EXPECT="${2:-}"
# The iteration of the frame of the dialogue is not a constant: it is the
# iteration at which the run loads the level, and the run says it in its
# journal.  A number written down here goes stale as soon as the timing of
# the game changes, so the number is taken from the run when it is not given.
ITER="${3:-}"

BIN="$TREE/build/bin/lolcore"
if [ ! -x "$BIN" ]; then
	echo "FAIL: there is no binary $BIN; build it first"
	exit 2
fi
if [ ! -f "$TREE/port/data/static-data-v2.json" ]; then
	echo "FAIL: there is no file of the tables in $TREE/port/data"
	exit 2
fi

mkdir -p "$RUN" || exit 2
STRACE="$RUN/openat.strace"
LOG="$RUN/run.log"
SHOT="$RUN/frame.png"

rm -f "$STRACE" "$LOG" "$SHOT"

echo "=== the run of the port (the trace: $STRACE) ==="
# The run is made twice: the first one only to learn the iteration at which
# the game loads the level (the journal of the run says it), the second one
# to take the frame of the dialogue at that iteration.  The iteration is a
# property of the build, not a constant of this script: the audio of the
# game moves it.
( cd "$TREE" && timeout 500 "$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/level1.txt --quit-frames=25100 \
	> "$LOG" 2>&1 )
RC=$?
echo "the exit code of the run: $RC (124 = the timeout, it is not a defect)"

if [ -z "$ITER" ]; then
	ITER=$(sed -n 's/^iteration \([0-9][0-9]*\) frame .*level loaded: KEEP.*/\1/p' "$LOG" | head -1)
	if [ -z "$ITER" ]; then
		echo "FAIL (d) the run does not load the level, so there is no frame of the dialogue"
		exit 1
	fi
	echo "     the run loads the level at the iteration $ITER"
fi

echo "=== the run of the port with the trace (the trace: $STRACE) ==="
( cd "$TREE" && timeout 500 strace -f -e trace=openat -o "$STRACE" \
	"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/level1.txt --quit-frames=25100 \
	--screenshot="$SHOT" --screenshot-iteration="$ITER" \
	> "$LOG" 2>&1 )
RC=$?
echo "the exit code of the run: $RC (124 = the timeout, it is not a defect)"

rc=0

TABLES=$(grep -c 'static-data-v2.json.*= [0-9]' "$STRACE")
if [ "$TABLES" -eq 1 ]; then
	echo "OK   (a) the file of the tables is opened once"
else
	echo "FAIL (a) the file of the tables is opened $TABLES times"
	rc=1
fi

ARCHIVE=$(grep -c 'kyra.dat' "$STRACE")
if [ "$ARCHIVE" -eq 0 ]; then
	echo "OK   (b) the archive of the engine data is never opened"
else
	echo "FAIL (b) the archive of the engine data is opened $ARCHIVE times"
	rc=1
fi

if grep -q 'location: KEEP' "$LOG"; then
	echo "OK   (c) the level of the first level loads"
else
	echo "FAIL (c) the level of the first level does not load"
	rc=1
fi

if [ -f "$SHOT" ]; then
	MD5=$(md5sum "$SHOT" | cut -d' ' -f1)
	echo "     the md5 of the frame at the iteration $ITER: $MD5"
	if [ -n "$EXPECT" ] && [ "$MD5" != "$EXPECT" ]; then
		echo "FAIL (d) the frame is not the frame that was expected ($EXPECT)"
		rc=1
	elif [ -n "$EXPECT" ]; then
		echo "OK   (d) the frame of the dialogue is the same"
	fi
else
	echo "FAIL (d) there is no frame at the iteration $ITER"
	rc=1
fi

if [ "$rc" -eq 0 ]; then
	echo "OK: the port lives on the file of the tables"
else
	echo "FAILED"
fi
exit $rc
