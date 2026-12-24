#!/bin/bash
# The release kits of the port.
#
#   tools/package_release.sh [OPTIONS]
#
#   --build          build the binaries before packaging:
#                    Linux   build100/bin/lolcore  (lolcore/Makefile)
#                    Windows dist-win/            (tools/build_windows.sh)
#   --linux-bin P    the Linux binary to pack (default build100/bin/lolcore)
#   --windows-dist D the Windows release folder of build_windows.sh, with
#                    lolcore.exe, run-lol.bat and README-WINDOWS.txt
#                    (default dist-win)
#   --out DIR        the output folder (default dist-release)
#   --no-sha         do not write SHA256SUMS
#   -h|--help        this text
#
# The kits (the version is the first line of lolcore/VERSION):
#
#   lol-<ver>-linux-x64.tar.gz   the repository tree + build100/bin/lolcore
#   lol-<ver>-windows-x64.zip    the repository tree + lolcore.exe,
#                                run-lol.bat, README-WINDOWS.txt
#
# Each kit is the whole source tree of the release (the Python pipeline of
# the assets, tools/build_from_iso.sh, build.sh, the C++ source) plus the
# prebuilt engine binary of the platform: the kit is NOT a standalone
# binary -- the data tree is made out of your own copy of the CD by the
# pipeline inside the kit (docs/guide/BUILDING.md).
set -u

SELF=$(readlink -f "$0" 2>/dev/null || echo "$0")
ROOT=$(cd "$(dirname "$SELF")/.." && pwd)
cd "$ROOT" || exit 1

DO_BUILD=0
LINUX_BIN=build100/bin/lolcore
WIN_DIST=dist-win
OUT=dist-release
DO_SHA=1
JOBS=$(nproc 2>/dev/null || echo 4)

usage() {
    sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'
}
fail() {
    echo "package_release.sh: $*" >&2
    exit 1
}

while [ $# -gt 0 ]; do
    case "$1" in
        --build)        DO_BUILD=1; shift ;;
        --linux-bin)    LINUX_BIN=${2:?--linux-bin needs a PATH}; shift 2 ;;
        --windows-dist) WIN_DIST=${2:?--windows-dist needs a DIR}; shift 2 ;;
        --out)          OUT=${2:?--out needs a DIR}; shift 2 ;;
        --no-sha)       DO_SHA=0; shift ;;
        -h|--help)      usage; exit 0 ;;
        *)              usage >&2; fail "unknown option: $1" ;;
    esac
done

[ -f lolcore/VERSION ] || fail "no lolcore/VERSION: run from the repository root"
VERSION=$(head -n 1 lolcore/VERSION | tr -d '[:space:]')
[ -n "$VERSION" ] || fail "lolcore/VERSION is empty"
case "$VERSION" in
    [0-9]*.[0-9]*.[0-9]*) ;;
    *) fail "lolcore/VERSION is not a version number: $VERSION" ;;
esac

if [ "$DO_BUILD" -eq 1 ]; then
    echo "=== build: Linux (make -f lolcore/Makefile BUILD=build100 -j$JOBS all) ==="
    make -f lolcore/Makefile BUILD=build100 -j"$JOBS" all || fail "the Linux build failed"
    echo "=== build: Windows (tools/build_windows.sh) ==="
    bash tools/build_windows.sh --build build-win --dist "$WIN_DIST" --jobs "$JOBS" \
        || fail "the Windows build failed"
fi

[ -x "$LINUX_BIN" ] || fail "the Linux binary is not there or not executable: $LINUX_BIN"
for f in lolcore.exe run-lol.bat README-WINDOWS.txt; do
    [ -f "$WIN_DIST/$f" ] || fail "the Windows release folder has no $f: $WIN_DIST"
done

# The binary of the kit must say the version of the kit.
got=$("$LINUX_BIN" --version 2>/dev/null | tr -d '\r\n')
[ "$got" = "lolcore $VERSION" ] || fail "the Linux binary reports '$got', the kit is $VERSION: rebuild"

mkdir -p "$OUT" || fail "cannot create $OUT"
OUT_ABS=$(cd "$OUT" && pwd)
LINUX_NAME="lol-$VERSION-linux-x64"
WIN_NAME="lol-$VERSION-windows-x64"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/lol-release.XXXXXX") || fail "cannot make a temp dir"
trap 'rm -rf "$TMP"' EXIT

# The repository tree of the checkout: the tracked files of HEAD only.
echo "=== packing $LINUX_NAME ==="
git archive --format=tar --prefix="$LINUX_NAME/" HEAD | tar -x -C "$TMP" \
    || fail "git archive failed (Linux)"
mkdir -p "$TMP/$LINUX_NAME/build100/bin" || fail "cannot create build100/bin"
cp "$LINUX_BIN" "$TMP/$LINUX_NAME/build100/bin/lolcore" || fail "cannot copy the Linux binary"
chmod 0755 "$TMP/$LINUX_NAME/build100/bin/lolcore"
tar czf "$OUT_ABS/$LINUX_NAME.tar.gz" -C "$TMP" "$LINUX_NAME" || fail "tar failed (Linux)"

echo "=== packing $WIN_NAME ==="
git archive --format=tar --prefix="$WIN_NAME/" HEAD | tar -x -C "$TMP" \
    || fail "git archive failed (Windows)"
for f in lolcore.exe run-lol.bat README-WINDOWS.txt; do
    cp "$WIN_DIST/$f" "$TMP/$WIN_NAME/$f" || fail "cannot copy $f into the Windows kit"
done
( cd "$TMP" && zip -qr "$OUT_ABS/$WIN_NAME.zip" "$WIN_NAME" ) || fail "zip failed (Windows)"

if [ "$DO_SHA" -eq 1 ]; then
    ( cd "$OUT_ABS" && sha256sum "$LINUX_NAME.tar.gz" "$WIN_NAME.zip" > SHA256SUMS ) \
        || fail "sha256sum failed"
fi

echo
echo "the release kits of $VERSION are in $OUT_ABS:"
ls -la "$OUT_ABS"
[ "$DO_SHA" -eq 1 ] && cat "$OUT_ABS/SHA256SUMS"
exit 0
