#!/bin/bash
# The interactive session of the port: an X server with a VNC port on
# 5901, and the game in a window on that display.
#
# usage: build/vnc_session.sh [DISPLAY] [PORT] [N_FRAMES]
#
# The operator reaches the picture with:
#   ssh -L 5901:127.0.0.1:5901 workstation
# and then a VNC client on localhost:5901.
set -u
DISP=${1:-:77}
RFB=${2:-5901}
FRAMES=${3:-0}

BIN=${BIN:-build/bin/lolcore}
GAME=${GAME:-/workspace/lol}

# The VNC server brings its own X server up: Xtigervnc refuses to start
# on a display that another X server already holds.
Xtigervnc "$DISP" -geometry 640x480 -rfbport "$RFB" -localhost \
    -SecurityTypes None -AlwaysShared -desktop lolcore &
VNC_PID=$!
sleep 3

if ! python3 -c "
import socket, sys
s = socket.create_connection(('127.0.0.1', $RFB), 3)
print('RFB:', s.recv(12).decode(errors='replace').strip())
s.close()"; then
    echo "port $RFB is not listening"
    kill "$VNC_PID" 2>/dev/null
    exit 1
fi

echo "display $DISP, VNC on 127.0.0.1:$RFB"
echo "operator: ssh -L $RFB:127.0.0.1:$RFB workstation, then VNC client on localhost:$RFB"

DISPLAY="$DISP" "$BIN" --path="$GAME" --lang=en --interactive ${FRAMES:+--quit-frames=$FRAMES} &
GAME_PID=$!
trap 'kill "$GAME_PID" "$VNC_PID" 2>/dev/null' EXIT
wait "$GAME_PID"
