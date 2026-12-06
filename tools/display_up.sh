#!/bin/bash
# E0.2 — bring up the virtual display (idempotent).
# Xvfb is used (headless and reproducible); Xvnc/Xtigervnc exist in the image
# as the escalation path if a human ever needs to watch — no ports are published.
set -u

DISPLAY_NUM=:99
GEOMETRY=1024x768x24

if pgrep -f "Xvfb $DISPLAY_NUM" >/dev/null 2>&1; then
    echo "display $DISPLAY_NUM already alive"
    exit 0
fi

Xvfb $DISPLAY_NUM -screen 0 "$GEOMETRY" -nolisten tcp >/tmp/xvfb.log 2>&1 &
sleep 1

if xdpyinfo -display "$DISPLAY_NUM" >/dev/null 2>&1; then
    echo "display $DISPLAY_NUM up ($GEOMETRY)"
    exit 0
fi

echo "display $DISPLAY_NUM failed to come up" >&2
exit 1
