#!/usr/bin/env python3
"""The audit of the members of the pack: the state of every animation.

The pack holds the members of the game (the movies, the pictures of the
scenes, the sounds).  The table of the scenes (wsa_backgrounds.py) names the
background of the movies that the scripts play over one.  This tool reads the
manifest of the pack and the table, and tells the state of every member:

  * COMPOSITE -- the table gives it a background of the scene (the pack bakes
    the movie over that picture);
  * RAW -- the table gives it no background: the movie is drawn alone (the
    interface, the effects, the movies of a scene the scripts do not set up
    over a picture).

For a RAW movie the tool names the candidate pictures: the .CPS of the same
pack whose name is the base of the movie (CHIEF1 over CHIEF.CPS, WDRHUT2 over
WDRHUT.CPS).  A candidate is a picture of the scene that the movie belongs
to; whether the movie is played over it is the ruling of the game (the
corrections and the computed loads of the table say it).

The audit is the map of the whole mass of the animations: it does not leave a
member unseen, and it names the ones that a person has to rule over.
"""
import argparse
import collections
import os
import re
import sys

TOOL_NAME = "tools/graphics/audit_scene_members.py"


def read_manifest(path):
    """The members of the pack: member -> (pak, width, height, kind)."""
    members = collections.OrderedDict()
    if not path or not os.path.exists(path):
        return members
    with open(path) as handle:
        header = handle.readline().rstrip("\n").split("\t")
        col = dict((name, n) for n, name in enumerate(header))
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header):
                continue

            def value(name):
                n = col.get(name)
                return row[n] if n is not None and n < len(row) else ""
            member = value("member").upper()
            if not member:
                continue
            pak = value("pak").upper()
            kind = os.path.splitext(member)[1].lstrip(".").upper()
            try:
                width = int(value("width") or 0)
                height = int(value("height") or 0)
            except ValueError:
                width = height = 0
            prev = members.get(member)
            if prev is None:
                members[member] = (pak, width, height, kind)
    return members


def read_scenes(path):
    """The background of every movie of the table: member -> background."""
    scenes = {}
    if not path or not os.path.exists(path):
        return scenes
    with open(path) as handle:
        header = handle.readline().rstrip("\n").split("\t")
        col = dict((name, n) for n, name in enumerate(header))
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header):
                continue
            member = row[col["member"]].upper() if "member" in col else ""
            background = row[col["background"]].upper() if "background" in col else ""
            if member and background:
                scenes.setdefault(member, background)
    return scenes


def candidates_of(member, pictures_of_pak):
    """The pictures of the pak of the movie whose name is the base of it."""
    base_member = member[:-4] if member.upper().endswith(".WSA") else member
    found = []
    for picture in pictures_of_pak:
        base = picture[:-4]
        if not base_member.upper().startswith(base):
            continue
        tail = base_member[len(base):]
        if re.fullmatch(r"[0-9]*[A-Za-z]?", tail):
            found.append(picture)
    return sorted(found)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--manifest", required=True,
                        help="the manifest of the pack (game/graphics/png/manifest.tsv)")
    parser.add_argument("--scenes", required=True,
                        help="the table of the scenes (backgrounds.tsv)")
    parser.add_argument("--out", required=True, help="the file of the audit")
    args = parser.parse_args(argv)

    members = read_manifest(args.manifest)
    scenes = read_scenes(args.scenes)

    # The pictures of the scene of every pak: the candidates of the movies.
    pictures_of = collections.defaultdict(list)
    for member, (pak, _w, _h, kind) in members.items():
        if kind == "CPS":
            pictures_of[pak].append(member)

    rows = []
    counts = collections.Counter()
    for member, (pak, width, height, kind) in members.items():
        background = scenes.get(member, "")
        if background:
            status = "COMPOSITE"
            cand = ""
        else:
            status = "RAW"
            cand = ",".join(candidates_of(member, pictures_of.get(pak, [])))
        counts[status] += 1
        counts["kind:" + kind] += 1
        if status == "RAW" and cand:
            counts["RAW_with_candidate"] += 1
        rows.append((member, pak, status, background, cand,
                     "%dx%d" % (width, height), kind))

    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    with open(args.out, "w") as handle:
        handle.write("member\tpak\tstatus\tbackground\tcandidates\tsize\tkind\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")

    print("the members of the pack: %d" % len(members))
    print("the composites (over a background): %d" % counts["COMPOSITE"])
    print("the raw (drawn alone): %d" % counts["RAW"])
    print("the raw with a candidate picture of the pak: %d" % counts["RAW_with_candidate"])
    kinds = sorted(k[5:] for k in counts if k.startswith("kind:"))
    print("the kinds: %s" % ", ".join("%s=%d" % (k, counts["kind:" + k]) for k in kinds))
    print("the audit: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())