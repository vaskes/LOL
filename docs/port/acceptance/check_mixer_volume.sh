#!/bin/bash
# The law of the volume of the mixer of the host: is the sound heard at the
# volume of the game?  (the defect A2 of the report of the player of 21.11)
#
#   check_mixer_volume.sh [the tree of the port] [the tree before the fix]
#
# The tree of the port defaults to /opt/lol.  The tree before the fix is the
# control: it is the tree of the commit 932d04ef, and there the volume of the
# sound does not change the amplitude at all.  The control is what makes the
# measurement mean something: a criterion that cannot see the defect cannot
# certify that the defect is gone.
#
# The probe is the arbiter's own: host/linux/tests/mixer_volume_probe.cpp.
# It plays a constant signal through the real mixer of the host and measures
# the peak of the dump of the mixer (the samples that went to the device).
set -u

TREE=${1:-/opt/lol}
PRE=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
PROBE=$TREE/host/linux/tests/mixer_volume_probe.cpp

build_probe() {
	# $1: the tree, $2: the output, $3: the extra flags
	local tree=$1 out=$2 extra=${3:-}
	[ -f "$tree/host/linux/tests/mixer_volume_probe.cpp" ] || {
		echo "no probe in $tree" >&2
		return 1
	}
	( cd "$tree" && \
	  OBJS=$(find build/obj -name '*.o' | grep -v 'lol_main[.]o') && \
	  g++ -std=c++17 -O1 $extra -I lolcore -I host/linux \
	      -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1 \
	      host/linux/tests/mixer_volume_probe.cpp $OBJS \
	      -o "$out" -lz -lm -lX11 -lpthread ) || return 1
}

run_matrix() {
	# $1: the probe, $2: the label
	local probe=$1 label=$2 rc=0 volume
	echo "=== $label ==="
	for volume in 64 128 256; do
		echo "--- the volume of the sound = $volume (the category = 256) ---"
		"$probe" --dump "/tmp/check_mixer_volume_$volume.wav" \
		         --value 10000 --category 256 --volume "$volume" 2>/dev/null \
		         | grep -E "the peak|the law"
		"$probe" --dump "/tmp/check_mixer_volume_$volume.wav" \
		         --value 10000 --category 256 --volume "$volume" 2>/dev/null \
		         | grep -q "the volume of the sound is applied" || rc=1
	done
	return $rc
}

if [ ! -x "$TREE/build/bin/lolcore" ]; then
	echo "no binary in $TREE: build it with make -f lolcore/Makefile -j8" >&2
	exit 1
fi

echo "the tree  : $TREE"
echo "the probe : $PROBE"

echo "=== the build of the probe ==="
build_probe "$TREE" /tmp/check_mixer_volume_probe || exit 1
ls -l /tmp/check_mixer_volume_probe

rc=0
run_matrix /tmp/check_mixer_volume_probe "the tree of the port" || rc=1

if [ -n "$PRE" ] && [ -d "$PRE" ]; then
	echo
	echo "=== the control: the tree before the fix ($PRE) ==="
	# the probe is the arbiter's own: the tree before the fix does not have it,
	# it is copied there and it is built against the old headers
	if [ ! -f "$PRE/host/linux/tests/mixer_volume_probe.cpp" ]; then
		mkdir -p "$PRE/host/linux/tests"
		cp "$PROBE" "$PRE/host/linux/tests/mixer_volume_probe.cpp"
	fi
	build_probe "$PRE" /tmp/check_mixer_volume_probe_pre -DMAVIS_PRE_FIX || exit 1
	ls -l /tmp/check_mixer_volume_probe_pre
	echo "--- the same matrix, the control ---"
	for volume in 64 128 256; do
		echo "--- the volume of the sound = $volume (the category = 256) ---"
		/tmp/check_mixer_volume_probe_pre \
			--dump "/tmp/check_mixer_volume_pre_$volume.wav" \
			--value 10000 --category 256 --volume "$volume" 2>/dev/null \
			| grep -E "the peak|the law"
	done
	echo "the control is expected to say: THE VOLUME OF THE SOUND IS LOST"
fi

echo
if [ $rc -eq 0 ]; then
	echo "OK: the volume of the sound is applied: the sound is heard at the volume of the game"
else
	echo "FAIL: the volume of the sound is lost"
fi
exit $rc
