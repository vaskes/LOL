#!/usr/bin/env python3
"""The gate of the pack of the tree against the manifest of the reference.

The manifest of the reference is in the repository of the port
(docs/port/acceptance/pack/manifest.tsv): it names every picture of the pack
that the operator accepted, with the sha256 of its bytes.  The gate compares
the pack of the tree with the reference: every picture of the reference must
be there, byte for byte, and the pack must hold no other picture.

    python3 tools/graphics/check_pack_manifest.py \
        --manifest docs/port/acceptance/pack/manifest.tsv \
        --pack game/graphics/png

The gate is red when the pack of the tree is not the pack that was accepted:
that is the diff of a wave of the colours.  The reference is updated with the
pack that the operator accepted.
"""
import argparse
import hashlib
import os
import sys


def sha256_of(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def rows_of(manifest):
    """The (path, sha256) of every picture of the manifest."""
    out = {}
    with open(manifest, "r", encoding="utf-8", errors="replace") as handle:
        header = handle.readline().rstrip("\n").split("\t")
        try:
            c_png = header.index("png")
            c_sha = header.index("sha256_png")
        except ValueError:
            raise SystemExit("the manifest has no png and sha256_png columns: %s"
                             % manifest)
        for line in handle:
            parts = line.rstrip("\n").split("\t")
            if len(parts) <= max(c_png, c_sha):
                continue
            out[parts[c_png]] = parts[c_sha]
    return out


def pictures_of(pack):
    """The (path, file) of every picture of the pack."""
    out = {}
    for root, _dirs, files in os.walk(pack):
        for name in files:
            if not name.lower().endswith(".png"):
                continue
            full = os.path.join(root, name)
            rel = os.path.relpath(full, pack).replace(os.sep, "/")
            out[rel] = full
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--manifest", default="docs/port/acceptance/pack/manifest.tsv")
    ap.add_argument("--pack", default="game/graphics/png")
    ap.add_argument("--quiet", action="store_true")
    args = ap.parse_args()

    if not os.path.isfile(args.manifest):
        print("the manifest of the reference is not there: %s" % args.manifest,
              file=sys.stderr)
        return 1
    reference = rows_of(args.manifest)
    pack = pictures_of(args.pack)

    missing = sorted(set(reference) - set(pack))
    extra = sorted(set(pack) - set(reference))
    changed = []
    for rel in sorted(set(reference) & set(pack)):
        if sha256_of(pack[rel]) != reference[rel]:
            changed.append(rel)

    if not args.quiet:
        print("the reference: %d pictures, the pack: %d pictures"
              % (len(reference), len(pack)))
        print("the missing: %d, the extra: %d, the changed: %d"
              % (len(missing), len(extra), len(changed)))
        for rel in missing[:10]:
            print("  missing: %s" % rel)
        for rel in extra[:10]:
            print("  extra: %s" % rel)
        for rel in changed[:10]:
            print("  changed: %s" % rel)
    if missing or extra or changed:
        print("the pack of the tree is not the pack of the reference",
              file=sys.stderr)
        return 1
    print("the pack of the tree is the pack of the reference: %d pictures, "
          "byte for byte" % len(reference))
    return 0


if __name__ == "__main__":
    sys.exit(main())
