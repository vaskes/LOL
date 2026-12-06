#!/bin/bash
# The criterion of the wave W23: the tree of the assets of the port is the
# tree the pipeline makes out of the CD build, and every digest of the assets
# is the one of the manifest.
#
#     bash tools/check_port_assets.sh [the root of the tree]
#
# The script checks the tree of the port against the manifest of the assets,
# and then runs the pipeline into a clean tree and compares the digests of
# the assets it makes with the digests of the manifest.
#
# The script is red when an asset of the manifest is missing, when a digest
# does not match, or when the pipeline from a clean tree makes an asset that
# is not the one of the manifest.

set -u
ROOT="${1:-/opt/lol}"
WORK="${WORK:-/tmp/mavisassets}"
SKIP_VERIFY="${SKIP_VERIFY:-0}"

cd "$ROOT" || {
	echo "the tree of the game is not there: $ROOT" >&2
	exit 1
}

echo "=== the check of the tree of the assets against the manifest"
python3 tools/build_port_assets.py --check
check_rc=$?

verify_rc=0
if [ "$SKIP_VERIFY" -eq 0 ]; then
	echo "=== the pipeline from a clean tree"
	rm -rf "$WORK"
	python3 tools/build_port_assets.py --verify --work "$WORK" --quiet
	verify_rc=$?
else
	echo "=== the pipeline from a clean tree is skipped"
fi

if [ "$check_rc" -eq 0 ] && [ "$verify_rc" -eq 0 ]; then
	echo "the criterion of the wave W23: ok"
	exit 0
fi

echo "the criterion of the wave W23: FAILED" >&2
exit 1
