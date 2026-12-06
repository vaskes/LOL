#!/usr/bin/env python3
"""Build the index of the names of the content pack.

The port plays the sound effects and the spoken lines by name: the game
knows the name of an effect ("CROWCAW"), the pack knows the file
("sfx/voc.pak/CROWCAW.wav").  The index is the bridge between the two:

    <NAME><TAB><path relative to game/audio/wav>

The rows of the manifest that carry a role of `sfx` or `voice` give the
name (the name of the file of the pack, without its extension) and the
path (the column `wav_path`).  When two members carry the same name, both
are written: the same sound lives in two containers of the game (the intro
and the game), and the port plays the one of the container that is loaded.
The list of the duplicates is printed.

The index is a part of the content pack (game/audio/wav/index.tsv), not of
the source tree: the pack is built by this script and delivered as it is.

Usage: python3 tools/audio/make_wav_index.py [--manifest PATH] [--wav-root PATH]
"""

import argparse
import csv
import os
import sys


def build(manifest_path, wav_root):
    """Return (entries, duplicates) or 1 when the pack is incomplete."""
    with open(manifest_path, encoding="utf-8", newline="") as fh:
        rows = list(csv.DictReader(fh, delimiter="\t"))

    entries = []          # (name, path, sha256)
    seen = {}             # name -> (path, sha256) of the first occurrence
    duplicates = []

    for row in rows:
        role = (row.get("role") or "").strip()
        wav_path = (row.get("wav_path") or "").strip()
        member = (row.get("member_path") or "").strip()
        if role not in ("sfx", "voice") or not wav_path or not member:
            continue

        # The name of a sound is the name of its file in the pack, without
        # the extension of the file: "CROWCAW.wav" is the name "CROWCAW",
        # and "019A0.00.wav" is the name "019A0.00" - the extension of a
        # spoken line of a talk file is the number of the talk file, and the
        # same name is in several of them.
        base = os.path.basename(wav_path)
        if not base.lower().endswith(".wav"):
            continue
        name = base[:-len(".wav")]
        if not name:
            continue

        sha = (row.get("sha256_wav") or "").strip()
        if name in seen:
            duplicates.append((name, seen[name][0], wav_path, seen[name][1], sha))

        seen.setdefault(name, (wav_path, sha))
        entries.append((name, wav_path, sha))

    # the index may not point at a missing sound
    missing = [(n, p) for (n, p, _) in entries
               if wav_root and not os.path.exists(os.path.join(wav_root, p))]
    if missing:
        for (n, p) in missing[:10]:
            print("missing in the pack: %s -> %s" % (n, p), file=sys.stderr)
        print("the index is not written: %d files are missing" % len(missing),
              file=sys.stderr)
        return 1

    return entries, duplicates


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", default="tools/audio/manifest.tsv")
    parser.add_argument("--wav-root", default="game/audio/wav")
    parser.add_argument("--out", default="")
    args = parser.parse_args()

    built = build(args.manifest, args.wav_root)
    if built == 1:
        return 1
    entries, duplicates = built

    out_path = args.out or os.path.join(args.wav_root, "index.tsv")
    parent = os.path.dirname(out_path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    with open(out_path, "w", encoding="utf-8", newline="\n") as fh:
        for (name, path, _sha) in entries:
            fh.write("%s\t%s\n" % (name, path))

    print("the index holds %d names -> %s" % (len(entries), out_path))
    if duplicates:
        print("the duplicated names (%d):" % len(duplicates))
        for (name, first, second, first_sha, second_sha) in duplicates:
            same = ("the same bytes"
                    if first_sha and first_sha == second_sha
                    else "different bytes")
            print("  %-10s %-28s %-28s %s" % (name, first, second, same))
    return 0


if __name__ == "__main__":
    sys.exit(main())
