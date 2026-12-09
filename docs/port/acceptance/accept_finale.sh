#!/bin/bash
# The instrument of the finale of the game (the wave W10.17).
#
#   bash docs/port/acceptance/accept_finale.sh /root/w47/finale
#
# The instrument plays the finale of the game (the option --outro of the
# host) with the original delivery of the game hidden, and the arbiter reads
# the journal of the run:
#
#   * the runtime must open no file of the original delivery;
#   * the members of the finale must come out of the data of the port;
#   * the three movies with the flag of the XOR (DEATH, DAWNFIN and GIVE)
#     must be drawn out of the pack of the PNGs.
#
# The instrument has a control: the same run without the data of the finale
# of the port.  The arbiter must find the problems of the broken run.

set -u

ROOT="${TREE:-/opt/lol}"
BUILD="${BUILD:-build121}"
OUT="${1:-/root/w47/finale}"
HIDE="${HIDE:-$ROOT/hidden_original}"
ITERATIONS="${ITERATIONS:-20000}"

cd "$ROOT" || {
	echo "the tree of the game is not there: $ROOT" >&2
	exit 1
}

mkdir -p "$OUT"

restore_original() {
	if [ -d "$HIDE/extracted" ]; then mv "$HIDE/extracted" "$ROOT/extracted"; fi
	if [ -d "$HIDE/source" ]; then mv "$HIDE/source" "$ROOT/source"; fi
	if [ -d "$HIDE/_iso" ]; then mv "$HIDE/_iso" "$ROOT/game/_iso"; fi
	rmdir "$HIDE" 2>/dev/null
}

run_finale() {
	tag="$1"
	shift

	timeout 250 strace -f -e trace=openat -o "$OUT/trace_$tag.log" \
		"$BUILD/bin/lolcore" --path="$ROOT" --lang=en --virtual-clock --outro=0 \
		--quit-iterations="$ITERATIONS" "$@" > "$OUT/run_$tag.log" 2>&1
	echo "$?" > "$OUT/rc_$tag"
}

# The run of the finale with the original delivery of the game hidden: the
# finale must be played out of the data of the port alone.
mkdir -p "$HIDE"
mv extracted "$HIDE/extracted"
mv source "$HIDE/source"
mv game/_iso "$HIDE/_iso"
trap restore_original EXIT
run_finale port
restore_original
trap - EXIT

# The control: the same run without the data of the finale of the port.  The
# runtime reads the files of the original delivery, and the arbiter must
# find it.
mv port/data/finale.json "$OUT/finale.json"
run_finale broken
mv "$OUT/finale.json" port/data/finale.json

echo "=== the run of the finale"
cat "$OUT/rc_port" | sed 's/^/the code of the run: /'
echo "the attempts to open the files of the original delivery:"
grep -a -c -E 'extracted|game/_iso|/source/' "$OUT/trace_port.log"
grep -a "FINALEINDEX\|FINALECENSUS" "$OUT/run_port.log"

echo "=== the arbiter"
python3 docs/port/acceptance/check_finale.py \
	--log "$OUT/run_port.log" --trace "$OUT/trace_port.log" --rc "$OUT/rc_port" \
	--control-log "$OUT/run_broken.log" --control-trace "$OUT/trace_broken.log" \
	--control-rc "$OUT/rc_broken"
