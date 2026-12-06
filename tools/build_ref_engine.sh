#!/bin/bash
# E0.1 — build the reference ScummVM engine from the repository's own tree.
#
# The reference engine MUST be built from scummvm-2026.4.0/ in this repo (not
# the distro package): reference and port then run the same engine code, so a
# diff between them measures port fidelity, not engine versions.
#
# Re-runnable from scratch: deletes the build copy and rebuilds it.
# The in-repo tree scummvm-2026.4.0/ is READ-ONLY reference — the build
# happens exclusively in the copy at /workspace/build/ref-scummvm.
set -euo pipefail

SRC=/workspace/lol/scummvm-2026.4.0
DST=/workspace/build/ref-scummvm
JOBS=$(nproc)

# Build dependencies (idempotent).
DEPS="build-essential pkg-config libsdl2-dev libpng-dev libvorbis-dev libogg-dev libflac-dev libmad0-dev"
apt-get install -y -qq $DEPS

# Fresh copy outside the repository (rule 5: the in-repo tree stays untouched).
rm -rf "$DST"
mkdir -p "$(dirname "$DST")"
cp -a "$SRC" "$DST"

# The tarball unpacked without the executable bit on configure.
chmod +x "$DST/configure"

cd "$DST"
# Kyra only — skip every other engine (same code path, minimal build).
sh ./configure --disable-all-engines --enable-engine=kyra

# Link fix (build-system, not engine behaviour): the merged configure emits no
# PRE/POST_OBJS_FLAGS, so the link line is `ld $+ $(LIBS)` with the module
# archives in MODULES order — order-sensitive, and it fails with undefined
# references. Wrap the archive group in --start-group/--end-group.
# The same minimal config.mk also carries no platform flag: posix-main.cpp
# guards its whole body with #if defined(POSIX), so the C++ macro is what is
# missing (POSIX := 1 alone would only fix module.mk's object list, yielding an
# empty translation unit). -DPOSIX defines the macro; posix-main.cpp then
# provides main(). ENABLE_LOL := 1 switches on the Lands of Lore game layer in
# engines/kyra/module.mk (the merged configure has no per-game kyra flags;
# LoL-only matches the port's scope).
printf 'PRE_OBJS_FLAGS := -Wl,--start-group\nPOST_OBJS_FLAGS := -Wl,--end-group\nPOSIX := 1\nDEFINES += -DPOSIX\nENABLE_LOL := 1\n' >> config.mk

make -j"$JOBS"

"$DST/scummvm" --version
echo "BUILD OK: $DST/scummvm"
