#!/bin/bash
# E1 — apply the telemetry fixture (tools/telemetry.patch) to an engine tree.
#
# Targets: the reference build copy (/workspace/build/ref-scummvm) and a
# scratch copy of the port (see report). The patch is applied with
# `git apply --check` first; the real application uses `patch -p1`.
#
# This script is the delivery channel: the port side is applied by its owner,
# never by us, in the real port tree.
set -euo pipefail

usage() {
    echo "usage: $0 <target-dir> [--check]" >&2
    exit 2
}

[ $# -ge 1 ] || usage
TARGET=$1
CHECK=${2:-}
PATCH="$(dirname "$(readlink -f "$0")")/telemetry.patch"

[ -d "$TARGET" ] || { echo "no such directory: $TARGET" >&2; exit 1; }
[ -f "$PATCH" ]  || { echo "patch not found: $PATCH" >&2; exit 1; }

cd "$TARGET"

if command -v git >/dev/null 2>&1; then
    if git apply --check --unsafe-paths -p1 "$PATCH" 2>/dev/null; then
        echo "git apply --check: OK ($TARGET)"
    else
        echo "git apply --check: FAIL ($TARGET)" >&2
        git apply --check --unsafe-paths -p1 "$PATCH" || true
        exit 1
    fi
fi

if [ "$CHECK" = "--check" ]; then
    exit 0
fi

patch -p1 -N --quiet < "$PATCH"
echo "applied: $PATCH -> $TARGET"

# Per-tree include wiring (the trees' include blocks differ, so this is not
# part of the symmetric code patch): random.cpp gets the telemetry include.
sed -i 's|#include "common/config-manager.h"|#include "common/config-manager.h"\n#include "common/telemetry.h"|' common/random.cpp
grep -q 'common/telemetry.h' common/random.cpp && echo "include wiring: common/random.cpp -> common/telemetry.h"

# Build wiring is tree-specific and therefore NOT in the code patch:
# - reference build copy: common/module.mk exists → wire telemetry.o there;
# - port tree: its owner wires common/telemetry.cpp into port/Makefile.
if [ -f common/module.mk ]; then
    sed -i 's/^\ttranslation.o \\$/\ttranslation.o \\\n\ttelemetry.o \\/' common/module.mk
    grep -q 'telemetry.o' common/module.mk && echo "build wiring: telemetry.o added to common/module.mk"
    sed -i 's/^\ttelemetry.o \\$/\ttelemetry.o \\\n\tinput_script.o \\/' common/module.mk
    grep -q 'input_script.o' common/module.mk && echo "build wiring: input_script.o added to common/module.mk"
else
    echo "build wiring NOT done (not a module.mk tree): add common/telemetry.cpp to the port build (port/Makefile) — owner's task"
fi
