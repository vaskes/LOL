#!/bin/bash
# The corpus of the gate of the wave: the screens of the moments that the
# gate names.
#
# The corpus of the wave was taken on 18.11 from a build of another wave.
# The moments of the game had moved since (the commit of the voice moved the
# counter of the frames), and the corpus was red: the corpus and the build
# were of different waves, and the red said nothing about the port.  The
# corpus is taken from the build of the tree now, and it is IN the tree: the
# gate does not depend on a path that is outside the repository any more.
#
# The corpus is the screen of the NEW path (the pack of the PNGs): it is the
# screen of the port itself, and anyone with the tree can take it again.
# The oracle of the gate is the path of 1994 (the gate runs it and compares
# the two paths), and the corpus is the reference of the build.
#
#   tools/make_corpus.sh [the build] [the tree]
#
# The moments of the corpus (the same as in the gate):
#   chargen      15000   the choice of the hero
#   base25000    25100   the dialogue of the level
#   keep         25500   the dialogue of the level
set -u
BUILD=${1:-build}
TREE=${2:-/opt/lol}
BIN=$TREE/$BUILD/bin/lolcore
OUT=$TREE/docs/port/acceptance/corpus
SCENES="chargen:15000 base25000:25100 keep:25500"

if [ ! -x "$BIN" ]; then
	echo "no binary: $BIN" >&2
	echo "build it:  cd $TREE && make -f lolcore/Makefile BUILD=$BUILD" >&2
	exit 1
fi

mkdir -p "$OUT"
cd "$TREE" || exit 1

for s in $SCENES; do
	IFS=: read -r tag it <<< "$s"
	rm -f "$OUT/$tag.bmp"
	timeout 900 "$BIN" --path="$TREE" --lang=en --virtual-clock \
		--input=docs/port/playthrough/level1.txt --trace-input \
		--quit-iterations="$it" --screenshot-iteration="$it" \
		--screenshot="$OUT/$tag.bmp" > /dev/null 2>&1
	if [ ! -f "$OUT/$tag.bmp" ]; then
		echo "the screen of $tag is not there" >&2
		exit 1
	fi
	echo "$tag: iteration $it -> $OUT/$tag.bmp ($(stat -c%s "$OUT/$tag.bmp") bytes)"
done

echo "the corpus is in $OUT"
