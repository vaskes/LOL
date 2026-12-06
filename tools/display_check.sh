#!/bin/bash
# E0.2 — display check: exit 0 only if the virtual display is alive.
set -u
xdpyinfo -display :99 >/dev/null 2>&1
