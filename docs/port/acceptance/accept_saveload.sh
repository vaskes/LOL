#!/bin/bash
# W10.10 -- the instrument of the windows of the saves and of the loads.
#
# The instrument plays the game twice:
#
#   1. THE RUN OF THE WINDOW OF THE SAVES: the script loads a savegame, the
#      menu of the game opens, the item "Save this game" opens the window of
#      the saves, the first slot of the window is taken, the name of the
#      savegame is typed, and the key of the name is pressed.  The
#      savegame has to be written, with the name that was typed.
#
#   2. THE RUN OF THE WINDOW OF THE LOADS: the script opens the window of
#      the loads from the title menu, scrolls the list of the saves with the
#      button of the scroll three times, and takes the first slot of the
#      list that is on the screen.  The journal of the game has to say the
#      slot that was loaded: the list goes from the biggest slot to the
#      smallest one, and the scroll moved it three slots down.
#
# The savegame of the test is written by the instrument of the wave W29 (the
# round trip of the savegame), and it is put in the slots 1..20 with a
# description of its own in every slot.
#
# The settings of the player live in the directory of the run: the
# instrument does not touch the settings of the user of the machine.
#
# Usage: accept_saveload.sh [RUN_DIR]
set -u
TREE=${TREE:-/opt/lol}
# The binary of the port: the build of the tree is the default, another
# build can be named (LOLCORE=build100/bin/lolcore).
BIN=${LOLCORE:-./build/bin/lolcore}
RUN=${1:-/tmp/maviswave/saveload}
rm -rf "$RUN"
mkdir -p "$RUN/save" "$RUN/load" "$RUN/saves" "$RUN/config"
cd "$TREE" || {
	echo "accept_saveload.sh: no such tree: $TREE" >&2
	exit 1
}

export XDG_CONFIG_HOME="$RUN/config"

echo "=== the savegames of the test (the instrument of the wave W29)"
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/level1_click.txt --saves="$RUN/saves" \
	--save-roundtrip=1000 --quit-iterations=60000 > "$RUN/roundtrip.log" 2>&1
echo "  the exit of the run: $?"
grep -a "instrument of the savegame\|savegame roundtrip" "$RUN/roundtrip.log" | sed 's/^/  /'
python3 docs/port/acceptance/make_test_saves.py "$RUN/saves" 20 || exit 1

echo "=== the run of the window of the saves"
cp "$RUN/saves/lol.001" "$RUN/save/lol.001" || exit 1
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/saveload-save.txt --saves="$RUN/save" \
	--quit-iterations=120000 > "$RUN/save.log" 2>&1
echo "  the exit of the run: $?"
grep -a "the savegame is " "$RUN/save.log" | sed 's/^/  /'
ls "$RUN/save" | sed 's/^/  /'

echo "=== the run of the window of the loads"
cp "$RUN"/saves/lol.* "$RUN/load/" || exit 1
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/saveload-load.txt --saves="$RUN/load" \
	--quit-iterations=60000 > "$RUN/load.log" 2>&1
echo "  the exit of the run: $?"
grep -a "the savegame is " "$RUN/load.log" | sed 's/^/  /'

echo "=== the gate"
python3 docs/port/acceptance/check_saveload.py "$RUN" --control
