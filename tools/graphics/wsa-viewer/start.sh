#!/bin/bash
# The asset viewer of THIS build tree: DIR and TREE are derived from the path
# of this script (tools/graphics/wsa-viewer under lolbuild); nothing points at
# a kit or an old build.  The viewer shows game/graphics/png, the art of the
# maps game/graphics/maps_x4 and the M007 mp4 clips with sound under
# AssetsImproved/movies-v6-x4 of this tree, restarts an already running viewer,
# and prints the URL of the server it started.  The log and the pid stay in
# /tmp, outside the tree.
set -u

DIR=$(cd "$(dirname "$0")" && pwd -P)
TREE=$(cd "$DIR/../../.." && pwd -P)
ROOT=$TREE/game/graphics/png
MAPS=$TREE/game/graphics/maps_x4
PORT=${1:-${LOL_VIEWER_PORT:-8123}}
HOST=${LOL_VIEWER_HOST:-0.0.0.0}
MYUID=$(id -u)
LOG=${LOL_VIEWER_LOG:-/tmp/wsa-viewer.$MYUID.log}
PIDF=${LOL_VIEWER_PID:-/tmp/wsa-viewer.$MYUID.pid}

[ -d "$ROOT" ] || { echo "viewer: there is no pack directory: $ROOT" >&2; exit 1; }
[ -d "$MAPS" ] || { echo "viewer: there is no map art directory: $MAPS" >&2; exit 1; }

# Restart the viewer of the machine: the old process loses the port before the
# new one starts.  The pattern is anchored at the python3 command line, so a
# shell or a grep that merely mentions the path is never killed.  The server
# derives its defaults from its own path too, so a direct run shows this tree
# and not a hardcoded one.
KILL_RE='^python3 .*wsa-viewer/server.py'
pkill -f "$KILL_RE" 2>/dev/null || true
for i in 1 2 3 4 5; do
    pgrep -f "$KILL_RE" >/dev/null 2>&1 || break
    sleep 1
done

setsid --fork python3 "$DIR/server.py" --port "$PORT" --host "$HOST" \
    >> "$LOG" 2>&1 < /dev/null

PID=""
READY=0
for i in 1 2 3 4 5 6 7 8; do
    sleep 1
    PID=$(pgrep -f -- "$DIR/server.py" | head -1 || true)
    if [ -n "$PID" ] && (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; then
        READY=1
        break
    fi
done
if [ "$READY" -ne 1 ]; then
    echo "viewer: failed to start on port $PORT; log $LOG:" >&2
    tail -20 "$LOG" >&2 || true
    exit 1
fi
printf '%s\n' "$PID" > "$PIDF"
IP=$(hostname -I 2>/dev/null | awk '{print $1}')
[ -n "$IP" ] || IP=127.0.0.1
echo "viewer: http://$IP:$PORT/ pid=$PID root=$TREE"
