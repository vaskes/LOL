#!/bin/bash
# W10.10 -- the instrument of the autosave of the port.
#
# The instrument plays the game three times:
#
#   1. THE RUN IN THE FIELD: the script loads a savegame, the menu of the
#      game opens, the item of the autosave is turned on, the game goes on
#      in the field, and it waits for the five minutes of play.  The
#      autosave has to be written.
#
#   2. THE RUN IN THE MENU: the same game, but the player stays in the menu
#      of the game and does not go back to the field.  The game is not in
#      the field, and the autosave has to wait for the field: nothing has
#      to be written.
#
#   3. THE RUN IN THE DIALOGUE: a new game, and nobody moves the dialogue
#      of the guard on.  The game is not in the field, and the autosave has
#      to wait for the field: nothing has to be written.
#
# The autosave is on in the runs 2 and 3: the run 1 turned it on in the menu
# of the game, and the setting of the menu lives from one run of the game to
# the next one.
#
# The savegame of the test is written by the instrument of the wave W29 (the
# round trip of the savegame), and it is put in the slot 1: the name of the
# file of a savegame is its slot.
#
# The settings of the player live in the directory of the run: the
# instrument does not touch the settings of the user of the machine.
#
# Usage: accept_autosave.sh [RUN_DIR]
set -u
TREE=${TREE:-/opt/lol}
# The binary of the port: the build of the tree is the default, another
# build can be named (LOLCORE=build100/bin/lolcore).
BIN=${LOLCORE:-./build/bin/lolcore}
RUN=${1:-/tmp/maviswave/autosave}
rm -rf "$RUN"
mkdir -p "$RUN/field" "$RUN/menu" "$RUN/dialogue" "$RUN/saves" "$RUN/config"
cd "$TREE" || {
	echo "accept_autosave.sh: no such tree: $TREE" >&2
	exit 1
}

export XDG_CONFIG_HOME="$RUN/config"

# The scenarios of the runs go into the run directory: the arbiter of the
# wave reads the iterations of the menu of the game out of them.
cp docs/port/playthrough/autosave.txt docs/port/playthrough/autosave-menu.txt "$RUN/" || exit 1

echo "=== the savegame of the test (the instrument of the wave W29)"
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/level1_click.txt --saves="$RUN/saves" \
	--save-roundtrip=1000 --quit-iterations=60000 > "$RUN/roundtrip.log" 2>&1
echo "  the exit of the run: $?"
grep -a "instrument of the savegame\|savegame roundtrip" "$RUN/roundtrip.log" | sed 's/^/  /'
ls "$RUN/saves" | sed 's/^/  /' || exit 1

# The slot 1 of the test: the name of the file of a savegame is its slot.
# Every run of the instrument has the savegame of the test in its slot 1:
# the title menu of the game shows the item "Load a Game" only when the
# game has a savegame.
cp "$RUN/saves/lol.990" "$RUN/saves/lol.001" || exit 1
cp "$RUN/saves/lol.001" "$RUN/field/lol.001" || exit 1
cp "$RUN/saves/lol.001" "$RUN/menu/lol.001" || exit 1
cp "$RUN/saves/lol.001" "$RUN/dialogue/lol.001" || exit 1

echo "=== the run in the field"
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/autosave.txt --saves="$RUN/field" \
	--quit-iterations=280000 > "$RUN/field.log" 2>&1
echo "  the exit of the run: $?"
grep -a "lolcore: the autosave" "$RUN/field.log" | sed 's/^/  /'

echo "=== the run in the menu of the game"
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/autosave-menu.txt --saves="$RUN/menu" \
	--quit-iterations=150000 > "$RUN/menu.log" 2>&1
echo "  the exit of the run: $?"
grep -a "lolcore: the autosave" "$RUN/menu.log" | sed 's/^/  /'

echo "=== the run in the dialogue of the guard"
"$BIN" --path="$TREE" --lang=en --virtual-clock \
	--input=docs/port/playthrough/autosave-dialogue.txt --saves="$RUN/dialogue" \
	--quit-iterations=160000 > "$RUN/dialogue.log" 2>&1
echo "  the exit of the run: $?"
grep -a "lolcore: the autosave" "$RUN/dialogue.log" | sed 's/^/  /'

echo "=== the settings of the player"
sed 's/^/  /' "$RUN/config/lolcore/lolcore.cfg" 2>/dev/null

echo "=== the gate"
python3 docs/port/acceptance/check_autosave.py "$RUN" --control
