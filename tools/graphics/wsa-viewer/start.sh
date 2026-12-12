#!/bin/bash
# Запуск просмотрщика графики: DIR и ROOT считаются от места скрипта (кит),
# лог и pid пишутся в /tmp -- в ките ничего не накапливается.
DIR=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$DIR/../../.." && pwd)/game/graphics/png
PORT=${1:-8123}
LOG=/tmp/wsa-viewer.log
PIDF=/tmp/wsa-viewer.pid
pkill -f "wsa-viewer/server.py" 2>/dev/null
sleep 1
setsid --fork python3 "$DIR/server.py" --root "$ROOT" --port "$PORT" --host 0.0.0.0 >> "$LOG" 2>&1 < /dev/null
sleep 3
pgrep -f "wsa-viewer/server.py" | head -1 > "$PIDF"
IP=$(hostname -I | cut -d" " -f1)
echo "viewer: http://$IP:$PORT/ pid=$(cat $PIDF)"