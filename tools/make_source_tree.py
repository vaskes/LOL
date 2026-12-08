#!/usr/bin/env python3
"""The tree of the source of the game: the files of the CD image, with the
names of the files in lower case.

The manifest of the members (tools/build_manifest.py) reads the layer of a
member out of the path of its file: the layer of the language is the folder
'data/eng', and the engine looks for the layer of the language in the same
way (the containers of the layer are opened under the prefix 'ENG/').  The
names of the files of the disc are in upper case (DATA/ENG, GENERAL.PAK),
so the tree of the source is made with the names in lower case.

The files are hard links: the tree of the source costs no space.

Usage:
    python3 tools/make_source_tree.py --iso-dir game/_iso/DATA --out source/data
"""

import argparse
import os


def make_tree(iso_dir, out_dir):
    count = 0
    for root, dirs, files in os.walk(iso_dir):
        rel = os.path.relpath(root, iso_dir)
        target = os.path.join(out_dir, rel.lower()) if rel != '.' else out_dir
        os.makedirs(target, exist_ok=True)
        for name in files:
            source = os.path.join(root, name)
            link = os.path.join(target, name.lower())
            if os.path.exists(link):
                os.remove(link)
            os.link(source, link)
            count += 1
    return count


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--iso-dir", default="game/_iso/DATA")
    parser.add_argument("--out", default="source/data")
    args = parser.parse_args(argv)
    if not os.path.isdir(args.iso_dir):
        print("no such folder: %s" % args.iso_dir, file=__import__("sys").stderr)
        return 2
    count = make_tree(args.iso_dir, args.out)
    print("the tree of the source: %s (%d files)" % (args.out, count))
    return 0


if __name__ == "__main__":
    import sys
    sys.exit(main())
