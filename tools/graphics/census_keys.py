#!/usr/bin/env python3
"""The pairs of the member and the key of the palette out of the census of
the draws of a run: the tool of the pack of the PNGs takes them, so that
every member is baked under every palette it was drawn with.

The census of the draws also gives the keys of the palettes that the game
publishes while a scene is on the screen: the key of the scene itself, the
key of the clear of the window of the scene and the keys of the members
that take the palette of the screen.  Every member of the scene is on the
screen while the scene is, and it is drawn again with every one of those
palettes, so the pack must hold a picture of it for each of them.

Usage:
    python3 tools/graphics/census_keys.py census.log palette-keys.tsv \
        --scenes tools/graphics/scene_map.tsv
"""

import argparse
import os
import re
import sys

LINE = re.compile(r"^CENSUS: member (\S+) frame (\d+) key (\S*)$")
FADE = re.compile(r"^FADEIN: seq (\d+) key (\S*) -> (\S+) delay (\d+) tc (\d+)$")

# The name of the file of the keys of the scenes: it is written next to
# the file of the keys of the members.
SCENE_FILE = "scene-keys.tsv"


def read_scene_names(path):
    """The names of the scenes of the map of the scenes."""
    names = set()
    if not path or not os.path.exists(path):
        return names

    with open(path) as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line:
                continue
            parts = line.split("\t")
            if len(parts) < 2:
                continue
            scene = parts[0].strip()
            if not scene or scene.lower() == "scene":
                # The header of the map of the scenes.
                continue
            names.add(scene.upper())

    return names


def lower_half(key):
    """The source of the lower half of the palette of a key."""
    return key.split("|")[0]


def scene_keys_of(log_path, scene_names):
    """The keys of the palettes that the game publishes while a scene is on
    the screen.

    The key of a scene is the key of the palette of the level of the
    scene.  The keys that the game publishes after it and before the key
    of the next scene are the keys of the window of the scene that is
    cleared and of the members that take the palette of the screen: the
    figures of the scene are drawn again with every one of them.
    """
    keys = {}
    scene = None

    with open(log_path, "r", errors="replace") as handle:
        for line in handle:
            match = FADE.match(line.strip())
            if not match:
                continue
            target = match.group(3)
            lower = lower_half(target).upper()
            if lower in scene_names:
                # The key of the palette of a level: the scene starts.
                scene = lower
            if scene is None:
                continue
            keys.setdefault(scene, set()).add(target)

    return keys


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("log", help="the log of the run of the census")
    parser.add_argument("out", nargs="?", default=None,
                        help="the file of the keys of the members")
    parser.add_argument("--scenes", default=None,
                        help="the map of the scenes: the names of the scenes")
    parser.add_argument("--scene-out", default=None,
                        help="the file of the keys of the scenes")
    args = parser.parse_args(argv)

    pairs = {}
    draws = 0
    with open(args.log, "r", errors="replace") as handle:
        for line in handle:
            match = LINE.match(line.strip())
            if not match:
                continue
            draws += 1
            member, frame, key = match.group(1), match.group(2), match.group(3)
            pairs.setdefault(member, set()).add(key)

    lines = []
    for member in sorted(pairs):
        for key in sorted(pairs[member]):
            lines.append("%s\t%s" % (member, key))

    text = "\n".join(lines) + ("\n" if lines else "")
    if args.out:
        with open(args.out, "w") as handle:
            handle.write(text)
    else:
        sys.stdout.write(text)

    # The keys of the scenes: the file is written next to the file of the
    # keys of the members.
    scene_names = read_scene_names(args.scenes)
    scenes = scene_keys_of(args.log, scene_names)
    scene_lines = []
    for scene in sorted(scenes):
        scene_lines.append("%s\t%s" % (scene, ",".join(sorted(scenes[scene]))))

    scene_text = "\n".join(scene_lines) + ("\n" if scene_lines else "")
    scene_out = args.scene_out
    if scene_out is None and args.out:
        scene_out = os.path.join(os.path.dirname(args.out) or ".", SCENE_FILE)
    if scene_out:
        with open(scene_out, "w") as handle:
            handle.write(scene_text)
    elif not args.out:
        sys.stdout.write(scene_text)

    print("%d draws, %d members, %d pairs, %d scenes" %
          (draws, len(pairs), len(lines), len(scenes)), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
