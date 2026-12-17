#!/bin/bash
# The Windows tree of the port: the cross build of lolcore.exe and the
# release folder dist-win (the exe, the launcher run-lol.bat, the short
# README-WINDOWS.txt).
#
#   tools/build_windows.sh [OPTIONS]
#
#   --root DIR     the tree of the port to build (default: the tree of this
#                  script); it must hold lolcore/Makefile and host/windows/
#   --tree DIR     the tree of the game data (game/, port/data/,
#                  docs/port/scripts/) for the wine smoke; optional
#   --build DIR    the build folder (default: build-win)
#   --dist DIR     the release folder (default: dist-win)
#   --jobs N       the parallel make jobs (default: nproc)
#   --no-dist      build only, no release folder
#   --with-data    copy the data tree (--tree) into the release folder;
#                  the data is never copied into the repository
#
# The build is the Makefile of the two platforms (C008):
#
#   make -f lolcore/Makefile PLATFORM=windows CROSS=x86_64-w64-mingw32- \
#        BUILD=build-win -jN all
#
# The toolchain is the MinGW-w64 cross compiler (on Debian/Ubuntu the
# packages g++-mingw-w64-x86-64 and libz-mingw-w64-dev); wine64 is used
# only by the smoke. Without the cross compiler the script says what is
# missing and exits 1.
set -u

CROSS=x86_64-w64-mingw32-

usage() {
    sed -n '2,27p' "$0" | sed 's/^# \{0,1\}//'
}

fail() {
    echo "build_windows.sh: $*" >&2
    exit 1
}

ROOT=
TREE=
BUILD=build-win
DIST=dist-win
JOBS=$(nproc 2>/dev/null || echo 4)
MAKE_DIST=1
WITH_DATA=0

while [ $# -gt 0 ]; do
    case "$1" in
        --root)      ROOT=${2:?--root needs a DIR}; shift 2 ;;
        --tree)      TREE=${2:?--tree needs a DIR}; shift 2 ;;
        --build)     BUILD=${2:?--build needs a DIR}; shift 2 ;;
        --dist)      DIST=${2:?--dist needs a DIR}; shift 2 ;;
        --jobs)      JOBS=${2:?--jobs needs N}; shift 2 ;;
        --no-dist)   MAKE_DIST=0; shift ;;
        --with-data) WITH_DATA=1; shift ;;
        -h|--help)   usage; exit 0 ;;
        *)           usage >&2; fail "unknown option: $1" ;;
    esac
done

# The default tree is the one of this script; it is resolved only when the
# option did not give one (the resolution runs dirname and cd).
if [ -z "$ROOT" ]; then
    SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
    ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
fi

case "$JOBS" in
    ''|*[!0-9]*) fail "--jobs needs a number, got '$JOBS'" ;;
esac
[ "$JOBS" -ge 1 ] || fail "--jobs needs a number >= 1"

# The toolchain: the cross compiler or the build does not happen. wine64 is
# only the smoke; its absence skips the smoke and is said, not fatal.
missing=
command -v "${CROSS}g++" >/dev/null 2>&1 || missing="$missing ${CROSS}g++"
command -v "${CROSS}gcc" >/dev/null 2>&1 || missing="$missing ${CROSS}gcc"
if [ -n "$missing" ]; then
    echo "build_windows.sh: the Windows cross toolchain is not on this machine:$missing" >&2
    echo "  on Debian/Ubuntu: apt-get install g++-mingw-w64-x86-64 libz-mingw-w64-dev" >&2
    echo "  (the Makefile line it builds with: PLATFORM=windows CROSS=$CROSS)" >&2
    exit 1
fi

# The tree to build.
[ -f "$ROOT/lolcore/Makefile" ] || fail "no lolcore/Makefile in $ROOT: give the tree with --root"
cd "$ROOT" || fail "cannot enter $ROOT"

echo "=== build: PLATFORM=windows CROSS=$CROSS BUILD=$BUILD jobs=$JOBS ==="
make -f lolcore/Makefile PLATFORM=windows CROSS="$CROSS" BUILD="$BUILD" -j"$JOBS" all
rc=$?
[ "$rc" -eq 0 ] || fail "the build failed (rc=$rc)"

EXE="$BUILD/bin/lolcore.exe"
[ -f "$EXE" ] || fail "the build did not produce $EXE"
EXE_ABS=$(cd "$(dirname "$EXE")" && pwd)/$(basename "$EXE")
echo "the exe: $EXE ($(wc -c < "$EXE") bytes)"

# The release folder: the exe, the launcher, the short README. No game data
# in it by default: the data tree is the tree of the machine that plays.
if [ "$MAKE_DIST" -eq 1 ]; then
    echo "=== dist: $DIST ==="
    mkdir -p "$DIST" || fail "cannot create $DIST"
    cp "$EXE" "$DIST/lolcore.exe" || fail "the copy of the exe failed"

    # The launcher: the manifest of the pack of the factor 4 and the window
    # of the interactive run (the flags of the Linux interactive run).
    printf '@echo off\r\n' > "$DIST/run-lol.bat"
    printf 'rem Lands of Lore: the launcher of the Windows build.\r\n' >> "$DIST/run-lol.bat"
    printf 'rem The data tree (game/, port/data/, docs/port/scripts/) must be in\r\n' >> "$DIST/run-lol.bat"
    printf 'rem this folder: the exe runs with --path=. from here.\r\n' >> "$DIST/run-lol.bat"
    printf 'cd /d "%%~dp0"\r\n' >> "$DIST/run-lol.bat"
    printf 'set LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv\r\n' >> "$DIST/run-lol.bat"
    printf 'lolcore.exe --path=. --lang=en --interactive --window=1280x800 --content-scale=4 --no-wide\r\n' >> "$DIST/run-lol.bat"

    cat > "$DIST/README-WINDOWS.txt" <<'EOF'
Lands of Lore: the Throne of Chaos — the Windows build (lolcore.exe).

1. Put the data tree next to this file: the folders game/, port/data/ and
   docs/port/scripts/ (the assets of the port; the pipeline of the
   repository makes them from your own copy of the game).
2. Double-click run-lol.bat (or run it from a console): it sets
   LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv and runs
   lolcore.exe --path=. --lang=en --interactive --window=1280x800
   --content-scale=4 --no-wide.
3. This folder holds no game data by default; the build script copies
   the data tree into it only with --with-data.
EOF

    if [ "$WITH_DATA" -eq 1 ]; then
        [ -n "$TREE" ] || fail "--with-data needs the data tree: give it with --tree DIR"
        echo "the data of $TREE is copied into $DIST (--with-data): the folder holds game data now"
        for d in game port/data docs/port/scripts; do
            [ -d "$TREE/$d" ] || fail "--tree $TREE has no $d: it is not a data tree"
            mkdir -p "$DIST/$d" || fail "cannot create $DIST/$d"
            cp -r "$TREE/$d/." "$DIST/$d/" || fail "the copy of $d failed"
        done
    else
        echo "no game data in $DIST: the data tree goes next to the exe (--with-data copies it)"
    fi

    echo "the release folder:"
    ls -la "$DIST"
fi

# The smoke: the exe under wine64, headless, from the data tree (--path=.
# from its cwd). Only when the data tree is given and wine64 is there.
if [ -n "$TREE" ]; then
    if command -v wine64 >/dev/null 2>&1; then
        echo "=== smoke: wine64 headless, --quit-iterations=600, cwd=$TREE ==="
        SMOKE_LOG="$BUILD/smoke.log"
        ( cd "$TREE" \
          && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
             WINEDEBUG=-all \
             wine64 "$EXE_ABS" --path=. --lang=en --virtual-clock --quit-iterations=600 \
          > "$SMOKE_LOG" 2>&1 )
        rc=$?
        echo "smoke rc=$rc (the log: $SMOKE_LOG)"
        echo "the last lines of the log:"
        tail -3 "$SMOKE_LOG"
        [ "$rc" -eq 0 ] || fail "the smoke failed (rc=$rc)"
    else
        echo "the smoke is skipped: wine64 is not on this machine"
    fi
else
    echo "the smoke is skipped: no --tree (the data tree) was given"
fi

echo "done: $EXE_ABS"