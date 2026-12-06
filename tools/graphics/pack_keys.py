#!/usr/bin/env python3
"""The palette keys of the members of the pack: the census and the scenes.

The census of the draws (``docs/port/census``) names the key of the palette
under which every member of the pack was *drawn*.  A member that is visible
on a screen but that the census never saw drawn (the figures that the game
puts into a page and copies out of it) keeps only the fallback key of the
census, and the comparison of the pack with the screen of the port then
finds it under the wrong key.

The rule of the pack follows from the measurement of the acceptance: **a
member that is visible on a screen has to be in the pack under the key of
the palette of that screen**, whether the census saw it drawn there or not.

This tool therefore joins the two measurements:

  * the census of the draws (the keys that were measured at draw time);
  * the table of the scenes (the keys of the palettes of the screens where
    the members were located).

and writes the census of the pack: the same table as the census of the
draws, with the keys of every member extended by the keys of the scenes in
which the member is visible.  The fallback key of the census is kept: a
member that is visible nowhere is baked under it, and a member that is
visible somewhere keeps it as well (the base variant).

Usage:
    python3 tools/graphics/pack_keys.py --census docs/port/census \\
        --scenes tools/graphics/pack_scenes.tsv --out <dir of the census>
"""

import argparse
import os
import shutil
import sys

TOOL_NAME = "tools/graphics/pack_keys.py"


def read_census(path):
    """The members of the census: the name, the kind, the frames, the keys."""
    members = []
    with open(path) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        idx = {name: i for i, name in enumerate(head)}
        for line in handle:
            row = line.rstrip("\n").split("\t")
            members.append({
                "member": row[idx["member"]],
                "kind": row[idx["kind"]],
                "frames": int(row[idx["frames"]]),
                "keys": [k for k in row[idx["keys"]].split(",") if k],
                "draws": int(row[idx["draws"]]),
                "state": row[idx["state"]],
            })
    return head, members


def read_scenes(path):
    """The table of the scenes: the screen, its key, the member and the frame.

    The key of a screen is the key of the palette of the screen: it is the
    key of the frames that do not carry a palette of their own (the frames
    of the members that carry one are found under the key "own").
    """
    scenes = {}
    with open(path) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        idx = {name: i for i, name in enumerate(head)}
        for line in handle:
            row = line.rstrip("\n").split("\t")
            scene = row[idx["scene"]]
            key = row[idx["palette_key"]]
            member = row[idx["member"]].upper()
            frame = int(row[idx["frame"]])
            scenes.setdefault(scene, {"key": key, "members": {}})
            scenes[scene]["members"].setdefault(member, set()).add(frame)
            if key != "own":
                scenes[scene].setdefault("screen_keys", set()).add(key)

    for scene in scenes:
        keys = scenes[scene].get("screen_keys", set())
        if len(keys) != 1:
            raise ValueError("the screen %s has the keys %s" % (scene, sorted(keys)))
        scenes[scene]["key"] = sorted(keys)[0]
        del scenes[scene]["screen_keys"]
    return scenes


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--census", required=True, help="the census of the draws")
    parser.add_argument("--scenes", required=True, help="the table of the scenes")
    parser.add_argument("--out", required=True, help="the census of the pack")
    args = parser.parse_args(argv)

    head, members = read_census(os.path.join(args.census, "members.tsv"))
    scenes = read_scenes(args.scenes)

    # the keys of every member: the keys of the census and the keys of the
    # scenes in which the member is visible.
    #
    # A member that carries a palette of its own is an exception: it is drawn
    # with its own palette (the port loads the palette of the member into the
    # screen when the animation is drawn, wsamovie.cpp:78), so its
    # appearance does not depend on the scene.  Such a member keeps the key
    # "own" alone: the keys of the screen that the census saw at the draw
    # are dropped, because the pictures under them are never on the screen.
    keys_of = {}
    dropped = []
    for m in members:
        if "own" in m["keys"]:
            keys_of[m["member"]] = ["own"]
            for key in m["keys"]:
                if key != "own":
                    dropped.append("%s: %s" % (m["member"], key))
        else:
            keys_of[m["member"]] = list(m["keys"])

    added = []
    for scene in sorted(scenes):
        key = scenes[scene]["key"]
        for member in sorted(scenes[scene]["members"]):
            if member not in keys_of:
                print("ERROR: %s is not a member of the census" % member, file=sys.stderr)
                return 2
            if "own" in keys_of[member]:
                # the member is drawn with its own palette: the key of the
                # scene is not a key of it
                continue
            if key not in keys_of[member]:
                keys_of[member].append(key)
                added.append("%s: %s" % (member, key))

    os.makedirs(args.out, exist_ok=True)
    with open(os.path.join(args.out, "members.tsv"), "w") as handle:
        handle.write("\t".join(head) + "\n")
        for m in members:
            keys = ",".join(keys_of[m["member"]])
            handle.write("\t".join([m["member"], m["kind"], str(m["frames"]),
                                    keys, str(m["draws"]), m["state"]]) + "\n")

    # the palettes of the members that carry one of their own
    src = os.path.join(args.census, "palettes")
    dst = os.path.join(args.out, "palettes")
    if os.path.isdir(src):
        if os.path.isdir(dst):
            shutil.rmtree(dst)
        shutil.copytree(src, dst)

    rows = 0
    variants = 0
    for m in members:
        rows += m["frames"] * len(keys_of[m["member"]])
        if len(keys_of[m["member"]]) > 1:
            variants += 1

    print("the census of the pack: %d members, %d rows of the manifest, %d members with more than one key" %
          (len(members), rows, variants))
    print("the scenes: %s" % ", ".join("%s=%s" % (s, scenes[s]["key"]) for s in sorted(scenes)))
    print("the keys that the scenes added: %d" % len(added))
    for line in added:
        print("  %s" % line)
    print("the keys of the screen that were dropped (the member carries a palette of its own): %d" %
          len(dropped))
    for line in dropped:
        print("  %s" % line)
    print("the tool: %s" % TOOL_NAME)
    return 0


if __name__ == "__main__":
    sys.exit(main())
