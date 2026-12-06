#!/bin/bash
# W9: the gate of the wave.
#
# THE GATE: the new path (the true colour, the pack of the PNGs) against the
# old path (the 8 bit path of 1994) of the SAME build, scene by scene.
#
# THE SCENES ARE ITERATIONS, NOT FRAME LIMITS.
# The game does not draw while it waits for the player: the counter of the
# frames stands still and the counter of the iterations goes on.  A frame
# limit is therefore a number of pictures and not a moment of the game, and
# it moves with every change of the timing of the engine: the commit of the
# voice (b314bcf3) took the pictures of the level 1 from 7663 to 2382, and
# the three scenes of the corpus that were frame limits (7586, 7596, 7600)
# became unreachable.  The iteration is the moment of the game: the same
# script gives the same picture at the same iteration, in every build.
#
# THE SCENES (measured in the build of the wave W25; the frame of a scene
# is the number of the pictures the game had presented at that iteration):
#   title       200     frame 77     the title screen
#   chargen   15000     frame 1325   the choice of the hero (a moment of the corpus)
#   heroinfo  18500     frame 2648   the info of the hero
#   base25000 25100     frame 8744   the dialogue of the level (a moment of the corpus)
#   fade      24780     frame 8628   INSIDE the fade seq 6 (the frames 8591..8655)
#   keep      25500     frame 8761   the dialogue of the level (a moment of the corpus)
#   tail      26000     frame 8770   the last picture of the level
#
# The scenes were measured again in the wave W25: the mixer of the sound
# came onto the virtual clock of the game, the game waits for the voice in
# the ticks of the game now, and the tempo of the game is the tempo of the
# ticks.  The moments of the game moved with it, and the moments that were
# given by an iteration of another wave are not the moments of this build.
#
# THE RULES OF THE CHECK (docs/port/acceptance/check_w9_wave.py):
#  1. FRESHNESS: the screen of every scene is REMOVED before the run.  A
#     screen that the run did not write (the run died, the machine was
#     busy) must never pass as if it were fresh.
#  2. THE SUBJECT: the seven screens must be different from each other; the
#     two paths must present the same number of frames at the same iteration
#     and the same fades in the same frames.  A criterion that has no
#     subject must be red, not green.
#  3. THE ZERO: outside a fade the two paths must be the same picture, pixel
#     by pixel.
#  4. THE FADE: inside a fade the two paths MUST differ: the fade of the
#     true colour path is a dissolve of the pixels, the fade of 1994 is a
#     ramp of the palette, and the operator has ordered the first one.
#  5. THE CONTROL: the check of the pixels counts the differing pixels of
#     the screen moved by one pixel to the right as well: if that control is
#     zero, the zeros of the comparison mean nothing.
#
# The corpus of the wave (the screens of the build) is a reference for the
# moments that are given by an ITERATION: the pictures of those moments do
# not change from one run to another, they are the same bytes.  The corpus
# is in the tree (docs/port/acceptance/corpus) and it is taken from the
# build of the tree by tools/make_corpus.sh: the oracle of the gate is the
# path of 1994 (the gate runs both paths), and the corpus is the reference
# of the build, so that the gate of a wave can be run without the path of
# 1994 at hand.
#
# Usage: accept_wave.sh [RUN_DIR]
set -u
TREE=${TREE:-/opt/lol}
# The binary of the port: the build of the tree is the default, another build
# can be named (LOLCORE=build25/bin/lolcore).
BIN=${LOLCORE:-./build/bin/lolcore}
# The corpus of the wave: the screens of the moments that the gate names.
# It is in the tree: the corpus of 18.11 was taken from a build of another
# wave and was red for a reason that had nothing to do with the port, and it
# lived outside the repository, where nobody could take it again.
CORPUS=${CORPUS:-$TREE/docs/port/acceptance/corpus}
RUN=${1:-/tmp/maviswave/gate}
mkdir -p "$RUN/new" "$RUN/old" "$RUN/log"
cd "$TREE" || {
	echo "accept_wave.sh: no such tree: $TREE" >&2
	exit 1
}

SCENES="title:200 chargen:15000 heroinfo:18500 base25000:25100 fade:24780 keep:25500 tail:26000"
: > "$RUN/scenes.tsv"
for s in $SCENES; do
	echo "$s" >> "$RUN/scenes.tsv"
done

# The moments of the corpus: the tag and the screen of 18.11.
: > "$RUN/corpus.tsv"
echo "chargen:$CORPUS/chargen.bmp" >> "$RUN/corpus.tsv"
echo "base25000:$CORPUS/base25000.bmp" >> "$RUN/corpus.tsv"
echo "keep:$CORPUS/keep.bmp" >> "$RUN/corpus.tsv"

echo "=== the run of both paths (the scenes: $SCENES)"

run() {
	local path="$1" tag="$2" it="$3"
	local shot="$RUN/$path/$tag.bmp"
	local log="$RUN/log/${path}_$tag.log"
	# FRESHNESS: the screen of the previous run must not survive.
	rm -f "$shot"
	local args=(--path="$TREE" --lang=en --virtual-clock
		--input=docs/port/playthrough/level1.txt --trace-input
		--quit-iterations="$it" --screenshot-iteration="$it"
		--screenshot="$shot")
	local start=$SECONDS
	if [ "$path" = "new" ]; then
		# The pack of the PNGs is the default of the port: the run of the
		# new path needs no environment.
		timeout 900 "$BIN" "${args[@]}" \
			2> >(grep -aE "^(present:|FADEIN:|FADEPIX:)" > "$log") > /dev/null
	else
		# The path of 1994: the pack is switched off.
		timeout 900 "$BIN" --no-pack "${args[@]}" \
			2> >(grep -aE "^(present:|FADEIN:|FADEPIX:)" > "$log") > /dev/null
	fi
	local rc=$?
	local fresh="MISSING"
	if [ -f "$shot" ]; then
		fresh="fresh ($(date -u +%H:%M:%S), $(sha256sum "$shot" | cut -c1-16))"
	else
		fresh="MISSING"
	fi
	echo "$path/$tag it=$it rc=$rc time=$((SECONDS-start))s $fresh frames=$(grep -ac '^present:' "$log" 2>/dev/null)"
}

# The runs go in parallel: a run of a scene is a second of work, and the
# machine has twenty cores.
for s in $SCENES; do
	IFS=: read -r tag it <<< "$s"
	run old "$tag" "$it" &
	run new "$tag" "$it" &
	while [ "$(jobs -r | wc -l)" -ge 8 ]; do sleep 0.2; done
done
wait

echo "=== the gate"
python3 "$TREE/docs/port/acceptance/check_w9_wave.py" "$RUN"
