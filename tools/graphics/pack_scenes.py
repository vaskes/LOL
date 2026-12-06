#!/usr/bin/env python3
"""The table of the scenes of the acceptance (corr41).

The table is the join of the reports of the locator
(``tools/graphics/locate_on_shot.py``) of the corpus of the acceptance: one
row per located frame, with the screen it was found on, the key of the
palette of that screen, the member and the number of the frame.

    scene  palette_key  member  frame

The table is the measurement that the pack is built on: a member that is
visible on a screen has to be in the pack under the key of the palette of
that screen (``tools/graphics/pack_keys.py``).

Usage:
    python3 tools/graphics/pack_scenes.py --out <the table> \\
        --located <the report of the locator> ...
"""

import argparse
import json
import os
import sys

TOOL_NAME = "tools/graphics/pack_scenes.py"


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", required=True, help="the table of the scenes")
    parser.add_argument("--located", action="append", default=[],
                        help="the report of the locator of one screen")
    args = parser.parse_args(argv)

    rows = []
    for path in args.located:
        scene = os.path.splitext(os.path.basename(path))[0]
        with open(path) as handle:
            report = json.load(handle)
        for item in report:
            rows.append((scene, item["palette_key"], item["member"].upper(),
                         str(item["frame"])))

    # The key of a screen is the key of the palette of the screen: it is the
    # key of the frames that do not carry a palette of their own (the frames
    # of the members that carry one are found under the key "own").
    keys_of = {}
    for scene, key, _member, _frame in rows:
        if key == "own":
            continue
        keys_of.setdefault(scene, set()).add(key)
    bad = [s for s, ks in keys_of.items() if len(ks) != 1]
    if bad:
        for scene in sorted(bad):
            print("ERROR: the screen %s has the keys %s" % (scene, sorted(keys_of[scene])),
                  file=sys.stderr)
        return 2

    with open(args.out, "w") as handle:
        handle.write("scene\tpalette_key\tmember\tframe\n")
        for scene, key, member, frame in sorted(rows):
            handle.write("\t".join([scene, key, member, frame]) + "\n")

    scenes = {}
    for scene, key, _member, _frame in rows:
        scenes.setdefault(scene, key)
    print("the table of the scenes: %d rows, %d screens" % (len(rows), len(scenes)))
    for scene in sorted(keys_of):
        print("  %-16s %s" % (scene, sorted(keys_of[scene])[0]))
    print("the tool: %s" % TOOL_NAME)
    return 0


if __name__ == "__main__":
    sys.exit(main())
