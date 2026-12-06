#!/bin/bash
# The rate of the mixer of the host (the defect A4).
#
#   check_mixer_rate.sh [the tree of the port]
#
# The question: what frequency comes out of the mixer of the host?  The
# music of the pack is at 44100 Hz and the voices of 1994 are at 22050 Hz.
# Before the decision of the operator of 02.12.2026 the mixer played at
# 22050 Hz, so the music was read every second sample and the band above
# 11 kHz was folded down into it (a tone of 15 kHz was heard as 7,05 kHz).
#
# The probe (host/linux/tests/mixer_tone_probe.cpp) plays a tone through the
# REAL mixer of the host and leaves the dump of the mixer on the disk.
#
# The control is the same binary and the same probe: the only difference is
# LOL_MIXER_RATE=22050, and there the tone of 15 kHz MUST fold down to
# 7050 Hz.  A detector that cannot see the fold cannot certify that the band
# is kept.
set -u

TREE=${1:-/opt/lol}
HERE=$(cd "$(dirname "$0")" && pwd)
PROBE=$TREE/host/linux/tests/mixer_tone_probe.cpp

if [ ! -x "$TREE/build/bin/lolcore" ]; then
	echo "no binary in $TREE: build it with make -f lolcore/Makefile -j8" >&2
	exit 1
fi

echo "the tree  : $TREE"
echo "the probe : $PROBE"

echo "=== the build of the probe ==="
( cd "$TREE" && \
  OBJS=$(find build/obj -name '*.o' | grep -v 'lol_main[.]o') && \
  g++ -std=c++17 -O1 -I lolcore -I host/linux \
      -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1 \
      host/linux/tests/mixer_tone_probe.cpp $OBJS \
      -o /tmp/check_mixer_tone_probe -lz -lm -lX11 -lpthread ) || exit 1
ls -l /tmp/check_mixer_tone_probe

rc=0

echo ""
echo "=== the music: the source at 44100 Hz, the tone of 15 kHz ==="
echo "--- the rate of the mixer of the game (the default) ---"
/tmp/check_mixer_tone_probe --dump /tmp/check_mixer_rate_music.wav \
	--freq 15000 --src-rate 44100 --msec 2000 2>/dev/null | tail -2
python3 "$HERE/check_mixer_rate.py" /tmp/check_mixer_rate_music.wav \
	--expect 15000 --forbid 7050 || rc=1

echo ""
echo "--- the control: the same binary at 22050 Hz (the old rate) ---"
LOL_MIXER_RATE=22050 /tmp/check_mixer_tone_probe --dump /tmp/check_mixer_rate_music_old.wav \
	--freq 15000 --src-rate 44100 --msec 2000 2>/dev/null | tail -2
python3 "$HERE/check_mixer_rate.py" /tmp/check_mixer_rate_music_old.wav \
	--expect 7050 --forbid 15000 || rc=1

echo ""
echo "=== the voice: the source at 22050 Hz, the tone of 5 kHz ==="
echo "--- the rate of the mixer of the game (the default) ---"
/tmp/check_mixer_tone_probe --dump /tmp/check_mixer_rate_voice.wav \
	--freq 5000 --src-rate 22050 --msec 2000 2>/dev/null | tail -2
python3 "$HERE/check_mixer_rate.py" /tmp/check_mixer_rate_voice.wav \
	--expect 5000 --forbid 21550 || rc=1

echo ""
if [ $rc -eq 0 ]; then
	echo "OK: the music of the pack goes to the device as it is, and the voices of 1994 keep their pitch"
else
	echo "FAIL: the rate of the mixer does not keep the band of the sound"
fi
exit $rc
