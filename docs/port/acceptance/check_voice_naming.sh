#!/bin/sh
# Acceptance for the naming of the dialogue voices of the port.
#
# The criterion is the trace of the port, not the picture: the port must open
# the voice of the first dialogue line out of the pack, under the name of the
# game, and must not fall back to the voice of the chargen by dropping the
# segment of the name.
#
# Usage:  docs/port/acceptance/check_voice_naming.sh [BINARY] [TREE]
# Exit:   0 - every point of the criterion is met
#         1 - at least one point is not met (the list is printed)
#
# The points of the criterion (one wording, no second version):
#   (a) voice/tlk/01/000_0.01.wav is opened          - the voice of the line
#   (b) no voice/tlk/NN/000C*.wav before LEVEL01.ENG - the voice of another talk file
#   (c) no introvoc.pak/000C*.wav after LEVEL01.ENG  - the chargen voice, by a wrong name
#   (d) the text of the level is read                 - LEVEL01.ENG is opened
#
# The run is limited: --quit-frames and a timeout, the trace is read from the
# disk, nothing is guessed.  The dialogue of the first level begins around the
# iteration 25000, so the frames are counted with that in mind.

set -u

BIN="${1:-}"
TREE="${2:-}"

if [ -z "$BIN" ]; then
    BIN="./build/bin/lolcore"
fi
if [ -z "$TREE" ]; then
    TREE="$(pwd)"
fi
cd "$TREE" || exit 2

if [ ! -x "$BIN" ]; then
    echo "FAIL: there is no binary '$BIN' in '$TREE'"
    exit 2
fi

STRACE=/tmp/voice_naming.strace
LOG=/tmp/voice_naming.log
ALL=/tmp/voice_naming.all
PACK=/tmp/voice_naming.pack

rm -f "$STRACE" "$LOG" "$ALL" "$PACK"

echo "=== the run: $BIN (tree $TREE) ==="
( timeout 400 strace -f -e trace=openat -o "$STRACE" \
    "$BIN" --path="$TREE" --lang=en --virtual-clock \
    --input=docs/port/playthrough/level1.txt --quit-frames=30000 \
    > "$LOG" 2>&1 )
RC=$?
echo "the exit code of the run: $RC (124 = the timeout, it is not a defect by itself)"
echo "the size of the trace: $(wc -c < "$STRACE") bytes"

# Only the SUCCESSFUL openings count; a failed one is written into the trace
# too, and it is easy to mistake it for a success.
grep -o 'openat(AT_FDCWD, "[^"]*"[^)]*) = -\?[0-9]*' "$STRACE" \
  | sed -n 's/^openat(AT_FDCWD, "\([^"]*\)".*= \(-\?[0-9]*\)$/\1|\2/p' \
  | awk -F'|' '$2 >= 0 { print $1 }' > "$ALL"

grep 'game/audio/wav' "$ALL" > "$PACK"

TOTAL=$(wc -l < "$ALL")
echo "the successful openings: $TOTAL, of them of the pack: $(wc -l < "$PACK")"
echo

# The position of the text of the level in the trace: the phase of the
# dialogue begins there.
D_POS=$(grep -n 'LEVEL01\.ENG$' "$ALL" | head -1 | cut -d: -f1)
D_COUNT=$(grep -c 'LEVEL01\.ENG$' "$ALL")
echo "--- (d) LEVEL01.ENG ---"
echo "the count: $D_COUNT"
echo "the position in the trace: ${D_POS:-none}"
if [ -z "${D_POS:-}" ]; then
    echo "NOTE: the run did not reach the dialogue - the points (b) and (c) are then"
    echo "      counted over the whole trace, and the run is too short for (a)."
fi
echo

# (a) the voice of the first line of the first dialogue
A_COUNT=$(grep -c 'voice/tlk/01/000_0\.01\.wav$' "$PACK")
echo "--- (a) voice/tlk/01/000_0.01.wav ---"
echo "the count: $A_COUNT"
grep 'voice/tlk/01/000_0\.01\.wav$' "$PACK" | head -5
echo

# (b) a voice of another talk file, before the text of the level
if [ -n "${D_POS:-}" ]; then
    B_COUNT=$(head -n "$D_POS" "$ALL" | grep -c 'voice/tlk/[0-9][0-9]/000C')
else
    B_COUNT=$(grep -c 'voice/tlk/[0-9][0-9]/000C' "$ALL")
fi
echo "--- (b) voice/tlk/NN/000C*.wav before LEVEL01.ENG ---"
echo "the count: $B_COUNT"
echo

# (c) the chargen voice under a wrong name, after the text of the level
if [ -n "${D_POS:-}" ]; then
    C_COUNT=$(tail -n +"$D_POS" "$ALL" | grep -c 'introvoc\.pak/000C')
else
    C_COUNT=$(grep -c 'introvoc\.pak/000C' "$ALL")
fi
echo "--- (c) introvoc.pak/000C*.wav after LEVEL01.ENG ---"
echo "the count: $C_COUNT"
grep 'introvoc\.pak/000C' "$ALL" | head -8
echo

echo "=== the verdict ==="
FAIL=0
if [ "$A_COUNT" -ge 1 ]; then
    echo "OK   (a) the voice of the line is opened"
else
    echo "FAIL (a) the voice of the line is NOT opened"
    FAIL=1
fi
if [ "$D_COUNT" -ge 1 ]; then
    echo "OK   (d) the text of the level is read"
else
    echo "FAIL (d) the text of the level is NOT read (the run was too short)"
    FAIL=1
fi
if [ "$B_COUNT" -eq 0 ]; then
    echo "OK   (b) no voice of another talk file before the text of the level"
else
    echo "FAIL (b) $B_COUNT openings of a voice of another talk file before the text of the level"
    FAIL=1
fi
if [ "$C_COUNT" -eq 0 ]; then
    echo "OK   (c) no chargen voice under a wrong name after the text of the level"
else
    echo "FAIL (c) $C_COUNT openings of the chargen voice under a wrong name after the text of the level"
    FAIL=1
fi

exit $FAIL
