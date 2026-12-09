#!/usr/bin/env python3
"""The gate of the members of the cinematics.

The cinematics of the game ask the runtime for a movie and for a picture.
The port must serve them out of its own data (the index of the graphics and
the pack of the PNGs): the runtime asks the data of the port and not the
registry of the original delivery, so the port runs without the files of
1994.

This gate checks that every member of the cinematics is served that way:

  * a movie the scripts ask for is in the index of the graphics;
  * a movie with frames is in the pack of the PNGs (the pack holds the
    frames of every movie of the corpus);
  * a movie with no frame is a movie the original delivery did not have:
    the scripts ask for it, the file of 1994 is not there, and 1994 draws
    nothing for it;
  * a picture the scripts ask for is in the pack of the PNGs, if the
    original delivery has it.

The gate is red when a member of the cinematics is not served by the data
of the port: the runtime would read the file of 1994 for it.

Usage:
    python3 tools/graphics/check_cinematic_members.py --root /opt/lol \\
        --pak-dir game/_iso/DATA --layer-dir game/_iso/DATA/ENG
"""

import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from pak_indexer import build_index, merge_layer  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402


def corpus_members(pak_dir, layer_dir):
    """The members of the original delivery: the name of the member and the
    container that holds it."""
    index = build_index(pak_dir)
    if layer_dir:
        merge_layer(index, layer_dir)
    members = {}
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            name = entry["name"].upper()
            members.setdefault(name, pak)
    return members


def pack_manifest(root):
    """The members of the pack of the PNGs and the number of the frames of
    every one of them."""
    path = os.path.join(root, "game", "graphics", "png", "manifest.tsv")
    if not os.path.exists(path):
        return None
    frames = {}
    with open(path) as handle:
        handle.readline()
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 4:
                continue
            frames[row[1]] = frames.get(row[1], 0) + 1
    return frames


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default=".", help="the root of the tree of the port")
    parser.add_argument("--pak-dir", default="game/_iso/DATA",
                        help="the directory of the PAK files of the original delivery")
    parser.add_argument("--layer-dir", default="game/_iso/DATA/ENG",
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument("--tim", default=os.path.join("port", "data", "tim.json"),
                        help="the data of the cinematics")
    args = parser.parse_args(argv)

    root = args.root
    tim = args.tim if os.path.isabs(args.tim) else os.path.join(root, args.tim)
    blocks = load_blocks(tim)
    if not blocks:
        print("ERROR: the blocks of the cinematics are not there: %s" % tim,
              file=sys.stderr)
        return 1

    index_path = os.path.join(root, "port", "data", "graphics-index.json")
    if not os.path.exists(index_path):
        print("ERROR: the index of the graphics is not there: %s" % index_path,
              file=sys.stderr)
        return 1
    with open(index_path) as handle:
        graphics = json.load(handle)
    animations = graphics.get("animations", {})

    frames = pack_manifest(root)
    if frames is None:
        print("ERROR: the manifest of the pack is not there", file=sys.stderr)
        return 1

    pak_dir = args.pak_dir if os.path.isabs(args.pak_dir) else os.path.join(root, args.pak_dir)
    layer_dir = args.layer_dir
    if layer_dir and not os.path.isabs(layer_dir):
        layer_dir = os.path.join(root, layer_dir)
    corpus = corpus_members(pak_dir, layer_dir)

    movies = 0
    empty = []
    pictures = 0
    errors = []

    for name in sorted(blocks):
        block = blocks[name]
        # the runtime asks for the member in the spelling of the upper
        # case: the name of the scripts may be in the spelling of the
        # lower case (the movie "victor"), and the data of the port knows
        # the member in the spelling of the upper case.
        movie = block["wsa"].upper()
        movies += 1
        animation = animations.get(movie)
        if animation is None:
            errors.append("%s: the movie is not in the index of the graphics" % movie)
            continue
        if animation.get("frames", 0) > 0:
            if frames.get(movie, 0) < animation["frames"]:
                errors.append("%s: the pack holds %d frames, the movie has %d" % (
                    movie, frames.get(movie, 0), animation["frames"]))
        else:
            # a movie with no frame is a movie the original delivery did
            # not have: the scripts ask for it and 1994 draws nothing
            if movie in corpus:
                errors.append("%s: the movie has no frame, and the original delivery has it" % movie)
            else:
                empty.append(movie)

        picture = (block.get("cps") or "").upper()
        if not picture:
            continue
        pictures += 1
        if picture in corpus:
            if picture not in frames:
                errors.append("%s: the picture is not in the pack" % picture)

    print("the movies of the cinematics: %d" % movies)
    print("the movies the original delivery did not have: %d %s" % (len(empty), empty))
    print("the pictures of the cinematics: %d" % pictures)
    print("the members that the data of the port does not serve: %d" % len(errors))
    for error in errors:
        print("   %s" % error)

    if errors:
        print("the criterion of the cinematics: FAILED")
        return 1

    print("the criterion of the cinematics: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
