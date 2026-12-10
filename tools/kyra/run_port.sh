#!/bin/bash
# The launcher of the port of Lands of Lore.
#
#   run_port.sh <mode> [the options of the mode]
#
# The modes:
#
#   info     what the tree holds: the binary, the pack of the PNGs, the
#            data of the game, the trees of the frames.  Nothing is run.
#   game     the game: the window of the desktop, or the input of the
#            census (--input=FILE) with --quit-frames=N.
#   census   the census of the draws: the measurement of the palettes of
#            the screen and the keys of the palettes of the members.
#   frames   the full frames of the animations: the background of the scene
#            with the frames of every movie of the game, 320x200 (the tree
#            game/graphics/full).
#   pack     the pack of the PNGs: the true colour of every member of the
#            game (the tree game/graphics/png).
#   gates    the gates of the tree: the palettes of the pack, the movies,
#            the cinematics, the final acceptance.
#   shot     a screenshot of the screen (the file shot.bmp in the work dir).
#   clean    the artefacts of the build: the directories build* and the
#            dumps of the fades.
#   all      frames and gates.
#
# The examples:
#
#   bash tools/kyra/run_port.sh info
#   bash tools/kyra/run_port.sh frames
#   bash tools/kyra/run_port.sh gates
#   bash tools/kyra/run_port.sh game --quit-frames=2000 --screenshot=/tmp/a.bmp
#
# The tree is the root of the tree of the port (the directory that holds
# game/, docs/ and tools/).  The launcher finds the binary of the tree (the
# newest build that holds bin/lolcore), the pack of the PNGs and the data
# of the game, and it says what it found before it runs anything.
#
# The trace of the port (the palettes, the steps of the fade) is a flood of
# lines: it goes to the log, the terminal stays clean.
set -u

ROOT=${LOL_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}
MODE=${1:-info}
if [ $# -gt 0 ]; then
	shift
fi

cd "$ROOT" || {
	echo "run_port.sh: no such directory: $ROOT" >&2
	exit 1
}

# The binary of the tree: the newest build that holds it.  The trees are
# built in the directories build, build100, build101... and the newest one
# is the one that is run.
BIN=""
for candidate in $(ls -d "$ROOT"/build* 2>/dev/null | sort -V); do
	if [ -x "$candidate/bin/lolcore" ]; then
		BIN="$candidate/bin/lolcore"
	fi
done

PACK_MANIFEST=$ROOT/game/graphics/png/manifest.tsv
ISO_DIR=$ROOT/game/_iso/DATA
CENSUS_DIR=$ROOT/docs/port/census
FULL_DIR=$ROOT/game/graphics/full

# The working directory: the dumps of the fade go there.
WORK=${LOL_WORK:-$ROOT/run}
mkdir -p "$WORK" 2>/dev/null || WORK=$(mktemp -d)
LOG=${LOL_LOG:-$WORK/port.log}

say() {
	echo "run_port.sh: $*"
}

need_binary() {
	if [ -z "$BIN" ]; then
		say "no binary in the tree (no build*/bin/lolcore)"
		say "build it with: bash tools/build.sh"
		exit 1
	fi
}

need_pack() {
	if [ ! -f "$PACK_MANIFEST" ]; then
		say "no pack of the PNGs ($PACK_MANIFEST)"
		say "make it with: bash tools/kyra/run_port.sh pack"
		exit 1
	fi
}

need_game() {
	if [ ! -d "$ISO_DIR" ] || [ ! -f "$ISO_DIR/GENERAL.PAK" ]; then
		say "no game in the tree ($ISO_DIR)"
		say "the game is the copy of the delivery: game/_iso/DATA"
		exit 1
	fi
}

# The display of the desktop, when the port is started over SSH (there is no
# DISPLAY in the environment then): take the one of the running session of
# the desktop, so the window opens there.
find_display() {
	if [ -n "${DISPLAY:-}" ]; then
		return
	fi
	for p in $(pgrep -u "$(id -un)" -f "gnome-shell|mutter|mate-session|xfce4-session" 2>/dev/null); do
		d=$(tr '\0' '\n' < /proc/$p/environ 2>/dev/null | sed -n 's/^DISPLAY=//p' | head -1)
		a=$(tr '\0' '\n' < /proc/$p/environ 2>/dev/null | sed -n 's/^XAUTHORITY=//p' | head -1)
		if [ -n "$d" ]; then
			export DISPLAY="$d"
			[ -n "$a" ] && export XAUTHORITY="$a"
			break
		fi
	done
}

# The pack of the PNGs is a generated artefact: the tree holds its manifest
# and its table of palettes, not its pictures.  The manifest names the commit
# of the tool that made it: when the tool of the tree has changed, the pack
# is stale, and it is made again.
PACK_TOOL=tools/graphics/build_pack_colours.py
PACK_TOOLS=tools/graphics

make_pack() {
	if [ ! -d "$ISO_DIR" ]; then
		say "no game in the tree ($ISO_DIR): the pack cannot be made"
		exit 1
	fi
	python3 "$ROOT/$PACK_TOOL" --pak-dir "$ISO_DIR" --extra-pak-dir "$ISO_DIR/ENG" \
		--keys "$ROOT/$CENSUS_DIR/palette-keys.tsv" \
		--palette-dir "$ROOT/$CENSUS_DIR/palettes" \
		--out "$ROOT/game/graphics/png" \
		--palettes-out "$ROOT/port/data/pack-palettes.json"
}

check_pack() {
	if [ ! -f "$PACK_MANIFEST" ] || [ ! -f "$ROOT/$PACK_TOOL" ]; then
		return
	fi
	PACK_BUILT=$(awk -F'\t' 'NR == 2 {print $11}' "$PACK_MANIFEST")
	PACK_COMMIT=$(git -C "$ROOT" log -1 --format=%H -- "$PACK_TOOLS" 2>/dev/null)
	if [ -n "$PACK_BUILT" ] && [ -n "$PACK_COMMIT" ] && [ "$PACK_BUILT" != "$PACK_COMMIT" ]; then
		say "the pack of the PNGs is stale (the tool is $PACK_COMMIT, the pack was made by $PACK_BUILT): it is made again"
		make_pack || say "the pack of the PNGs could not be made again"
	fi
}

case "$MODE" in
info)
	say "the tree: $ROOT"
	if [ -n "$BIN" ]; then
		say "the binary: $BIN"
	else
		say "the binary: none (no build*/bin/lolcore)"
	fi
	if [ -f "$PACK_MANIFEST" ]; then
		say "the pack of the PNGs: $(grep -c '' "$PACK_MANIFEST") rows of the manifest"
	else
		say "the pack of the PNGs: none"
	fi
	if [ -d "$ISO_DIR" ]; then
		say "the game: $(ls "$ISO_DIR"/*.PAK 2>/dev/null | wc -l) containers in $ISO_DIR"
	else
		say "the game: none ($ISO_DIR)"
	fi
	if [ -d "$FULL_DIR" ]; then
		say "the full frames: $(ls "$FULL_DIR" | grep -c 'WSA') movies in $FULL_DIR"
	else
		say "the full frames: none ($FULL_DIR)"
	fi
	say "the census: $CENSUS_DIR"
	say "the modes: info game census frames pack gates shot clean all"
	;;

game)
	need_binary
	check_pack
	find_display
	say "the port of Lands of Lore from $ROOT"
	if [ -n "${DISPLAY:-}" ]; then
		exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" --interactive \
			--window="${LOL_WINDOW:-640x400}" "$@" 2>"$LOG"
	fi
	say "no DISPLAY: the port runs without a window"
	exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" "$@" 2>"$LOG"
	;;

census)
	need_binary
	need_game
	say "the census of the draws (the palettes of the screen and the keys of the scenes)"
	mkdir -p "$CENSUS_DIR/palettes"
	( cd "$ROOT" && "$BIN" --path=. --lang=en --no-pack --virtual-clock \
		--input=docs/port/playthrough/census.txt \
		--quit-frames=20000 --quit-iterations=700000 \
		--dump-palette="$CENSUS_DIR/palettes/pal" \
		--dump-progress="$CENSUS_DIR/progress.txt" \
		--trace-input > "$CENSUS_DIR/census.log" 2>&1 )
	say "the census: $CENSUS_DIR/census.log"
	;;

frames)
	need_game
	say "the full frames of the animations: the background of the scene with the frames of every movie"
	python3 "$ROOT/tools/graphics/wsa_full_frames.py" \
		--pak-dir "$ISO_DIR" --extra-pak-dir "$ISO_DIR/ENG" \
		--census "$CENSUS_DIR/scenes" \
		--palette-dir "$CENSUS_DIR/scenes/palettes" \
		--palettes "$CENSUS_DIR/palettes" \
		--out "$FULL_DIR" "$@"
	say "the full frames: $FULL_DIR"
	;;

pack)
	need_game
	say "the pack of the PNGs: the true colour of every member of the game"
	make_pack
	;;

gates)
	need_binary
	need_pack
	say "the gates of the tree"
	( cd "$ROOT" && python3 tools/graphics/check_pack_palettes.py --pak-dir "$ISO_DIR" \
		--extra-pak-dir "$ISO_DIR/ENG" --tim port/data/tim.json \
		--pack game/graphics/png --palettes port/data/pack-palettes.json )
	( cd "$ROOT" && python3 tools/graphics/check_wsa_page.py --root "$ROOT" --pack )
	( cd "$ROOT" && python3 tools/graphics/check_cinematic_members.py )
	say "the gates are done"
	;;

shot)
	need_binary
	find_display
	SHOT=${LOL_SHOT:-$WORK/shot.bmp}
	say "a screenshot of the screen: $SHOT"
	"$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" --screenshot="$SHOT" "$@" 2>"$LOG"
	say "the screenshot: $SHOT"
	;;

clean)
	say "the artefacts of the build"
	for dir in $(ls -d "$ROOT"/build* 2>/dev/null); do
		[ "$dir" = "$ROOT/build" ] && continue
		say "the directory $dir is removed"
		rm -rf "$dir"
	done
	find "$ROOT" -maxdepth 2 -name 'fade_*.ppm' -delete 2>/dev/null
	find "$ROOT" -maxdepth 2 -name '*.ppm' -delete 2>/dev/null
	say "the artefacts are cleaned"
	;;

all)
	need_game
	"$0" frames
	"$0" gates
	;;

*)
	say "the mode is unknown: $MODE"
	say "the modes: info game census frames pack gates shot clean all"
	exit 2
	;;
esac
