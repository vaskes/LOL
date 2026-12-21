#!/bin/bash
pkill -f '^python3 .*wsa-viewer/server.py' 2>/dev/null && echo "viewer: stopped" || echo "viewer: not running"
