#!/bin/bash
# The sweep of the level 1: the two paths at every STEP iterations.
#
# The gate of the wave compares seven moments.  The artefacts of the
# operator are transient (the trails of the animations), so the sweep
# compares the two paths at every STEP iterations of the same scenario.
#
# The two paths are the pack of the PNGs (the true colour path) and the
# supply of the graphics of 1994 (the path of the 8 bit indices, --no-pack).
# The sweep must compare two DIFFERENT paths: the guard below refuses to
# run when the pack is read in both of them, because then the comparison
# would be a comparison of the path with itself and would always pass.
#
# Usage: sweep_paths.sh [RUN_DIR] [STEP] [LAST] [FROM]
set -u
TREE=${TREE:-/opt/lol}
RUN=${1:-/tmp/maviswave/sweep1}
STEP=${2:-100}
LAST=${3:-25600}
# The first iteration of the sweep: the step itself when it is not named.
FROM=${4:-$STEP}
# The binary of the port: the build of the tree is the default, another build
# can be named (LOLCORE=build29/bin/lolcore).
BIN=${LOLCORE:-./build/bin/lolcore}
# The scenario of the playthrough: the level 1 by default, the intro with the
# title screen (SCENARIO=docs/port/playthrough/title-screen.txt).
SCENARIO=${SCENARIO:-docs/port/playthrough/level1.txt}
mkdir -p "$RUN/new" "$RUN/old" "$RUN/log"
cd "$TREE" || exit 1

# The guard: the two paths must be different.
check_modes() {
	local marker
	marker=$(timeout 300 "$BIN" --path="$TREE" --lang=en --virtual-clock \
		--input="$SCENARIO" --quit-iterations=200 2>&1 \
		| grep -ac "PACK: the palettes of the pack are read" || true)
	if [ "$marker" -lt 1 ]; then
		echo "FAIL the pack is not read in the new path"
		return 1
	fi
	marker=$(timeout 300 "$BIN" --no-pack --path="$TREE" --lang=en --virtual-clock \
		--input="$SCENARIO" --quit-iterations=200 2>&1 \
		| grep -ac "PACK: the palettes of the pack are read" || true)
	if [ "$marker" -gt 0 ]; then
		echo "FAIL the pack is read in the old path"
		return 1
	fi
	echo "the two paths are different: the pack is on in one and off in the other"
	return 0
}

check_modes || exit 1

run() {
	local path="$1" it="$2"
	local shot="$RUN/$path/$it.bmp"
	rm -f "$shot"
	local args=(--path="$TREE" --lang=en --virtual-clock
		--input="$SCENARIO" --trace-input
		--quit-iterations="$it" --screenshot-iteration="$it"
		--screenshot="$shot")
	if [ "$path" = "new" ]; then
		timeout 900 "$BIN" "${args[@]}" \
			2> >(grep -aE "^(present:|FADEIN:|FADEPIX:)" > "$RUN/log/new_$it.log") > /dev/null
	else
		timeout 900 "$BIN" --no-pack "${args[@]}" \
			2> >(grep -aE "^(present:|FADEIN:|FADEPIX:)" > "$RUN/log/old_$it.log") > /dev/null
	fi
}

i=$FROM
while [ "$i" -le "$LAST" ]; do
	run old "$i" &
	run new "$i" &
	while [ "$(jobs -r | wc -l)" -ge 12 ]; do sleep 0.2; done
	i=$((i + STEP))
done
wait
echo "=== the sweep is done: $RUN"
