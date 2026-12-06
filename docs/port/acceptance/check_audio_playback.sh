#!/bin/sh
# What the port really plays - measured at the mixer of the port.
#
# The recording of the sink is not the measurement: on this host the USB
# output is switched off (PCM,1 Front Left: [off]), so every recording of
# the device is silent even for a test tone.  The honest measurement is the
# dump of the mixer of the port itself (--dump-audio): it holds exactly the
# samples that went to the device.
#
#   check_audio_playback.sh [seconds] [frames]
#
# The environment:
#   LOL_TREE  the tree of the port (default /opt/lol)
#   LOL_BUILD the build directory (default build18)
#   LOL_USER  the user of the desktop session (default vaskes)
#   LOL_INPUT the scenario of the playthrough (default the one of the level)
#
# Before the verdict, the path of the measurement is checked with a test
# tone: a measurement that cannot record a known signal cannot say
# anything about the port either.
set -u

TREE=${LOL_TREE:-/opt/lol}
BUILD=${LOL_BUILD:-build18}
USER_NAME=${LOL_USER:-vaskes}
SECS=${1:-40}
FRAMES=${2:-400000}
BIN=$TREE/$BUILD/bin/lolcore
INPUT=${LOL_INPUT:-docs/port/playthrough/level1.txt}
RUNDIR=/run/user/$(id -u "$USER_NAME" 2>/dev/null || echo 1000)
DUMP=/tmp/lol_playback_dump_$$.wav

if [ ! -x "$BIN" ]; then
    echo "no binary: $BIN" >&2
    echo "build it:  cd $TREE && make -f lolcore/Makefile BUILD=$BUILD" >&2
    exit 1
fi

echo "the tree  : $TREE"
echo "the binary: $BIN"
echo "the user  : $USER_NAME ($RUNDIR)"

# the header of the dump is written at once, the size of the data only at
# the end; a killed port leaves the data size at zero, so the samples are
# read from the end of the header.
measure() {
    python3 - "$1" <<'PY'
import struct, array, sys, os
path = sys.argv[1]
if not os.path.exists(path) or os.path.getsize(path) < 44:
    print("  no dump"); raise SystemExit(1)
raw = open(path, 'rb').read()
rate = struct.unpack('<I', raw[24:28])[0]
data = raw[44:]
a = array.array("h"); a.frombytes(data[:len(data) - (len(data) % 2)])
if not a:
    print("  the dump is empty"); raise SystemExit(1)
peak = max(abs(x) for x in a)
rms = (sum(x * x for x in a) / len(a)) ** 0.5
loud = sum(1 for x in a if abs(x) > 3000) / len(a) * 100
print("  the samples : %d (%.1f s at %d Hz)" % (len(a), len(a) / float(rate), rate))
print("  the peak    : %d" % peak)
print("  the rms     : %.1f" % rms)
print("  the loud    : %.1f%% of the samples" % loud)
PY
}

echo "=== the port: the scenario of the level ==="
su - "$USER_NAME" -c "export XDG_RUNTIME_DIR=$RUNDIR; cd '$TREE' && timeout $SECS ./$BUILD/bin/lolcore --path='$TREE' --lang=en --virtual-clock --input='$INPUT' --quit-frames=$FRAMES --dump-audio='$DUMP'" \
    > /tmp/lol_playback_run.log 2>&1
echo "  the port rc=$? (124 = the timeout of the scenario, that is expected)"

echo "=== what the port played ==="
measure "$DUMP"

echo "=== the check of the path of the measurement ==="
cat > /tmp/lol_tone_$$.wav <<'PY'
import wave, math, struct
w = wave.open('/tmp/lol_tone.wav', 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = []
for i in range(48000 * 3):
    v = int(12000 * math.sin(2 * math.pi * 440 * i / 48000))
    frames.append(struct.pack('<hh', v, v))
w.writeframes(b''.join(frames)); w.close()
PY
TONE=/tmp/lol_tone.wav
SINK=""
if [ -n "${LOL_SINK:-}" ]; then
    SINK=$LOL_SINK
else
    SINK=$(su - "$USER_NAME" -c "export XDG_RUNTIME_DIR=$RUNDIR; pw-cli ls Node" 2>/dev/null \
           | sed -n 's/.*node.name = "\(alsa_output[^"]*\)".*/\1/p' | head -1)
fi
if [ -z "$SINK" ]; then
    echo "  no alsa_output sink found; the check of the path is skipped"
else
    RECOUT=/tmp/lol_playback_rec_$$.wav
    su - "$USER_NAME" -c "export XDG_RUNTIME_DIR=$RUNDIR; pw-record --target=$SINK --rate 48000 --channels 2 '$RECOUT'" >/dev/null 2>&1 &
    REC=$!
    sleep 2
    su - "$USER_NAME" -c "export XDG_RUNTIME_DIR=$RUNDIR; timeout 5 pw-play --target=$SINK '$TONE'" >/dev/null 2>&1
    sleep 1
    pkill -f 'pw-recor[d]' 2>/dev/null
    kill "$REC" 2>/dev/null
    wait "$REC" 2>/dev/null
    python3 - "$RECOUT" <<'PY'
import wave, array, sys, os
path = sys.argv[1]
if not os.path.exists(path) or os.path.getsize(path) < 44:
    print("  the recording of the sink is missing"); raise SystemExit(0)
w = wave.open(path, "rb"); n = w.getnframes()
a = array.array("h"); a.frombytes(w.readframes(n))
if not a:
    print("  the recording is empty"); raise SystemExit(0)
peak = max(abs(x) for x in a)
print("  the sink %s: the peak of the test tone is %d" % ("", peak))
if peak <= 3000:
    print("  the path of the recording is DEAD: the tone is not recorded either.")
    print("  The verdict of the port rests on the dump of its mixer, not on the recording.")
else:
    print("  the path of the recording works")
PY
    rm -f "$RECOUT"
fi
rm -f "$DUMP" "$TONE"
