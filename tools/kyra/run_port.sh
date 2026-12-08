#!/bin/bash
# The launcher of the port of Lands of Lore.
#
#   run_port.sh [ROOT] [--window=WxH] [the arguments of the port]
#
# ROOT is the directory that holds build/, game/ and the tree of the data of
# the game (decomp/).  By default it is the root of the tree of the port.
#
# The port reads the modern assets from the packs of the tree:
#   the graphics: the PNGs of the pack, LOL_PACK_MANIFEST (the manifest of
#   the pack of the true colour);
#   the sound: the WAVs of the pack, the index game/audio/wav/index.tsv.
# Both paths are relative to ROOT, so nothing has to be installed.
#
# The window is an X11 one: the port needs a DISPLAY.  On a desktop with
# Wayland only it goes through XWayland.
#
# The trace of the port (the palettes, the steps of the fade) is a flood of
# lines: it goes to the log, the terminal stays clean.  The dumps of the fade
# are written into the working directory, which must be writable: the tree of
# the port often belongs to another user.
set -u

ROOT=${1:-$(cd "$(dirname "$0")/../.." && pwd)}
if [ $# > 0 ]; then
	shift
fi

cd "$ROOT" || {
	echo "run_port.sh: no such directory: $ROOT" >&2
	exit 1
}

BIN=$ROOT/build/bin/lolcore
if [ ! -x "$BIN" ]; then
	echo "run_port.sh: no binary at $ROOT/$BIN" >&2
	echo "run_port.sh: build it with: make -f lolcore/Makefile -j8" >&2
	exit 1
fi

if [ ! -f game/graphics/png/manifest.tsv ]; then
	echo "run_port.sh: no pack of the PNGs (game/graphics/png/manifest.tsv)" >&2
	echo "run_port.sh: the port falls back to the graphics of 1994" >&2
else
	export LOL_PACK_MANIFEST=$ROOT/game/graphics/png/manifest.tsv
fi

# The pack of the PNGs is a generated artefact: the tree holds its manifest
# and the table of the colours of the primitives, not its pictures.  The
# manifest names the commit of the tool that made it: when the tool of the
# tree has changed, the pack is stale, and it is made again (the pictures of
# the pack are the pictures the tool makes, and nothing else).
PACK_TOOL=tools/graphics/build_pack_keys.py
# The pack is made by the builder and by the modules it uses, so the whole
# directory of the tools is watched: a change of any of them makes the pack
# stale.
PACK_TOOLS=tools/graphics
PACK_MANIFEST=$ROOT/game/graphics/png/manifest.tsv
if [ -f "$PACK_MANIFEST" ] && [ -f "$ROOT/$PACK_TOOL" ]; then
	PACK_BUILT=$(awk -F'\t' 'NR == 2 {print $15}' "$PACK_MANIFEST")
	PACK_COMMIT=$(git -C "$ROOT" log -1 --format=%H -- "$PACK_TOOLS" 2>/dev/null)
	if [ -n "$PACK_BUILT" ] && [ -n "$PACK_COMMIT" ] && [ "$PACK_BUILT" != "$PACK_COMMIT" ]; then
		echo "run_port.sh: the pack of the PNGs is stale (the tool is $PACK_COMMIT, the pack was made by $PACK_BUILT): it is made again" >&2
		if python3 "$ROOT/$PACK_TOOL" --pak-dir "$ROOT/game/_iso/DATA" --extra-pak-dir "$ROOT/game/_iso/DATA/ENG" --out "$ROOT/game/graphics/png" --primitives-out "$ROOT/port/data/primitives.json" --scene-map "$ROOT/tools/graphics/scene_map.tsv" --keys-from "$ROOT/docs/port/census/2026-12-07/palette-keys.tsv" --scene-keys-from "$ROOT/docs/port/census/2026-12-07/scene-keys.tsv" --primitives-key "$(cat "$ROOT/docs/port/census/2026-12-07/primitives-key.txt")"; then
			echo "run_port.sh: the pack of the PNGs is made again" >&2
		else
			echo "run_port.sh: the pack of the PNGs could not be made again" >&2
		fi
	fi
fi

if [ ! -f game/audio/wav/index.tsv ]; then
	echo "run_port.sh: no pack of the sound (game/audio/wav/index.tsv)" >&2
	echo "run_port.sh: the port is silent" >&2
fi

# The working directory: the dumps of the fade go there.
WORK=${LOL_WORK:-$ROOT/run}
if ! mkdir -p "$WORK" 2>/dev/null || [ ! -w "$WORK" ]; then
	WORK=$(mktemp -d) || exit 1
fi
cd "$WORK" || exit 1

# The log of the trace.
LOG=${LOL_LOG:-$ROOT/port.log}
mkdir -p "$(dirname "$LOG")" 2>/dev/null || true

echo "run_port.sh: the port of Lands of Lore from $ROOT"
echo "run_port.sh: the trace is in $LOG"

# The display of the desktop, when the port is started over SSH (there is no
# DISPLAY in the environment then): take the one of the running session of
# the desktop, so the window opens there.
if [ -z "${DISPLAY:-}" ]; then
	for p in $(pgrep -u vaskes -f "gnome-shell|mutter|mate-session|xfce4-session" 2>/dev/null); do
		d=$(tr '\0' '\n' < /proc/$p/environ 2>/dev/null | sed -n 's/^DISPLAY=//p' | head -1)
		a=$(tr '\0' '\n' < /proc/$p/environ 2>/dev/null | sed -n 's/^XAUTHORITY=//p' | head -1)
		if [ -n "$d" ]; then
			export DISPLAY="$d"
			[ -n "$a" ] && export XAUTHORITY="$a"
			break
		fi
	done
fi

# The window needs X11.  Without a DISPLAY the port runs without a window:
# it is the mode of the acceptance of the port (the frames go to the
# screenshots and to the dumps of the palettes).
if [ -n "${DISPLAY:-}" ]; then
	exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" --interactive \
		--window="${LOL_WINDOW:-640x400}" "$@" 2>"$LOG"
fi

echo "run_port.sh: no DISPLAY: the port runs without a window" >&2
exec "$BIN" --path="$ROOT" --lang="${LOL_LANG:-en}" "$@" 2>"$LOG"
