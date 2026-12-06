#!/bin/bash
# The assembly of a runnable build of the port from a copy of the game.
#
#   make_runnable.sh [ROOT] [DIR_WITH_THE_CD_IMAGE]
#
# ROOT is the tree of the port (by default the tree of this script).
# DIR_WITH_THE_CD_IMAGE is the folder of the files of the original game
# (the CD image of 1994: DATA/, DEMOS/, INSTALL.EXE, the language packs).
# It is optional: if the data of the game are already in the tree, nothing
# is extracted.
#
# What the script does:
#   1. checks that the code and the packs of the assets are in place;
#   2. puts the data of the game in place and extracts them (the manifest
#      of the members and one file per asset);
#   3. runs the smoke test of the port (300 frames, no window);
#   4. prints the command of the launch.
#
# The data of the game are the data of the player: the script never copies
# them anywhere, it only reads them and writes the extracted tree next to
# the code.
set -u

ROOT=${1:-$(cd "$(dirname "$0")/../.." && pwd)}
ISO=${2:-}
cd "$ROOT" || exit 1

fail() {
	echo "make_runnable.sh: $*" >&2
	exit 1
}

echo "=== 1. the code and the packs"
[ -x build/bin/lolcore ] || fail "no binary build/bin/lolcore (build it: make -f lolcore/Makefile -j8)"
if [ -f game/graphics/png/manifest.tsv ]; then
	echo "the pack of the graphics: $(grep -c '' game/graphics/png/manifest.tsv) rows of the manifest"
else
	echo "the pack of the graphics is ABSENT: the port will draw the graphics of 1994"
fi
if [ -f game/audio/wav/index.tsv ]; then
	echo "the pack of the sound: $(grep -c '' game/audio/wav/index.tsv) rows of the index"
else
	echo "the pack of the sound is ABSENT: the port will be silent"
fi

echo "=== 2. the data of the game"
if [ -n "$ISO" ]; then
	if [ -d "$ISO" ]; then
		echo "the copy of the game: $ISO"
		mkdir -p game/_iso
		cp -rn "$ISO"/. game/_iso/ 2>/dev/null || true
		echo "the copy of the game is in game/_iso"
	else
		fail "no such folder: $ISO"
	fi
fi

if [ ! -f extracted/manifest.json ]; then
	echo "the manifest of the members is absent: it is built"
	python3 tools/build_manifest.py || fail "the build of the manifest failed"
fi

echo "the extraction of the assets"
python3 tools/extract.py || fail "the extraction failed"

if [ ! -d extracted/data ]; then
	fail "there is no extracted/data: the data of the game are not in the tree"
fi
echo "the tree of the data: $(du -sh extracted 2>/dev/null | cut -f1)"

echo "the tables of the engine"
# The tables of the engine (the static data of the ScummVM Kyra engine) are
# generated out of KYRA.DAT and are NOT in the repository (the .gitignore
# keeps port/data/* out of the tree).  Without them the port starts, writes
# "ERROR: You're missing the 'static-data-v2.json' file of the tables of the
# engine" and dies with a segmentation fault after the choice of the
# character.  So the tables are built here, every time.
# The names of the fields of the tables are in the file of the names: the
# port reads the tables of the task by the names of their fields.
python3 tools/kyra/make_kyra_json.py 	--names docs/port/notes/table-names.json 	--out port/data/static-data-v2.json ||
	fail "the build of the tables of the engine failed"
echo "the tables of the engine: $(wc -c < port/data/static-data-v2.json) bytes"

echo "=== 3. the smoke test of the port (300 frames, no window)"
# The script of the level 1 is needed: without it the game waits for the
# player and the counter of the frames does not go on.
timeout 180 ./build/bin/lolcore --path="$ROOT" --lang=en --virtual-clock \
	--input=docs/port/playthrough/level1.txt \
	--quit-frames=300 --screenshot=/tmp/make_runnable_smoke.bmp \
	>/dev/null 2>/tmp/make_runnable_smoke.err
rc=$?
if [ "$rc" != "0" ] || [ ! -f /tmp/make_runnable_smoke.bmp ]; then
	echo "the smoke test failed (rc=$rc):" >&2
	grep -avE "ALSA|snd_|pcm|jack" /tmp/make_runnable_smoke.err | tail -10 >&2
	exit 1
fi
echo "the port runs: the screen of the 300th frame is /tmp/make_runnable_smoke.bmp"

echo "=== 4. the launch"
echo "  tools/kyra/run_port.sh"
echo "(a window needs a DISPLAY; without one the port runs without a window)"
