#!/usr/bin/env python3
"""The copies of the members of the corpus.

A member that is in two containers is read by the engine from the container
that is open, and the copies of a member in two containers may have
different bytes: the pack holds a copy of the member for every container
that holds it (the bake of the pack, tools/graphics/build_pack_colours.py).

This tool measures the copies of every member of the corpus: the
containers that hold it, and whether the bytes of the copies are the same.

Usage:
    python3 tools/graphics/measure_copies.py --pak-dir game/_iso/DATA \\
        --layer-dir game/_iso/DATA/ENG
"""

import argparse
import hashlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pak_indexer import build_index, merge_layer  # noqa: E402

KINDS = (".SHP", ".WSA", ".CPS")


def copies_of(index, pak_dir):
    """The copies of every member: the member, the container that holds it
    and the digest of the bytes of the copy."""
    copies = {}
    for pak in sorted(index["pak_files"]):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not name.endswith(KINDS):
                    continue
                handle.seek(entry["offset"])
                raw = handle.read(entry["size"])
                digest = hashlib.sha256(raw).hexdigest()
                copies.setdefault(name, []).append((pak, digest))
    return copies


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True,
                        help="the directory of the PAK files")
    parser.add_argument("--layer-dir", default=None,
                        help="the layer of the language (the PAK files of it)")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir)
    if args.layer_dir:
        merge_layer(index, args.layer_dir)

    copies = copies_of(index, args.pak_dir)

    multi = {}
    for name, pairs in copies.items():
        if len(pairs) > 1:
            multi[name] = pairs

    differ = {}
    same = {}
    for name, pairs in multi.items():
        digests = set(digest for _pak, digest in pairs)
        if len(digests) > 1:
            differ[name] = pairs
        else:
            same[name] = pairs

    print("the members of the corpus: %d" % len(copies))
    print("the pairs (a member, a container): %d" % sum(len(p) for p in copies.values()))
    print("the members in more than one container: %d" % len(multi))
    print("the members whose copies differ: %d" % len(differ))
    print("the members whose copies are the same: %d" % len(same))
    print("")
    for name in sorted(differ):
        print("%-16s %s" % (name, " ".join(
            "%s=%s" % (pak, digest[:12]) for pak, digest in differ[name])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
