#!/bin/bash
# Запуск просмотрщика графики: DIR и ROOT считаются от места скрипта (кит),
# лог и pid пишутся в /tmp -- в ките ничего не накапливается.
# Показываются два пака: пак игры (game/graphics/png) и пак карт уровней
# (game/graphics/maps_x4) -- во вкладках, не в отдельной странице.
DIR=$(cd "$(dirname "$0")" && pwd)
TREE=$(cd "$DIR/../../.." && pwd)
ROOT=$TREE/game/graphics/png
MAPS=$TREE/game/graphics/maps_x4
PORT=${1:-8123}
LOG=/tmp/wsa-viewer.log
PIDF=/tmp/wsa-viewer.pid
pkill -f "wsa-viewer/server.py" 2>/dev/null
sleep 1
setsid --fork python3 "$DIR/server.py" --root "$ROOT" --extra "карты=$MAPS" \
  --port "$PORT" --host 0.0.0.0 >> "$LOG" 2>&1 < /dev/null
sleep 3
pgrep -f "wsa-viewer/server.py" | head -1 > "$PIDF"
IP=$(hostname -I | cut -d" " -f1)
echo "viewer: http://$IP:$PORT/ pid=$(cat $PIDF)"
