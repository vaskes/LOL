#!/usr/bin/env python3
"""The whole sprites of the monsters of the game (the wave W42.18).

The monsters of 1994 are drawn in two parts: the sixteen shapes of the
monster itself and the shapes of its equipment, which the engine lays over
the shape of the monster.  The port draws the two parts, and the pack holds
the two parts apart.  This module bakes the two parts into one picture: the
picture of every subclass of the monster (the monster and its equipment) and
of every bank of the palette of the monster.

The rules are the rules of the engine of 1994, as the port mirrors them
(lolcore/game/engine/sprites_lol.cpp):

  * the shapes 0..15 of the member are the shapes of the monster (the poses);
  * the shape 16 is the picture of the palette of the monster: its first
    column is the list of the colours of the monster (the slots), and its
    columns 1..8 are the eight banks of the palette (the colour of every
    slot in every bank);
  * the shapes 17.. are the equipment of the monster: every group of
    equipment has sixteen shapes (one per pose), the group g is the shape
    17 + (g - 1) * 16 + pose;
  * the equipment is laid over the shape of the monster, in its left upper
    corner: the shape of the monster and the shape of the equipment have the
    same size, and the engine draws the equipment of every slot at the place
    of the shape of the monster (drawMonster draws the shape of the monster
    and then the equipment of every slot at the place of the shape);
  * the bank of the palette of a monster is the three low bits of its flags
    (drawMonster), and the bank 0 is the shape of the monster with its own
    table of colours.

The table of the colours of the monster is the table of the colours of the
shape of the monster: every colour of the shape is looked up in the slots of
the palette of the monster, and the colour of the bank of that slot is the
colour of the shape in the bank.  A colour that is not in the slots keeps
its own value, and so does a colour whose slot is empty in the bank.
"""

import argparse
import os
import re
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from itertools import combinations, permutations  # noqa: E402
from pak_indexer import build_index, merge_layer  # noqa: E402
from shp_renderer import apply_color_table, parse_shp, strip_cps_container  # noqa: E402

POSE_COUNT = 16
BANK_COUNT = 8
PALETTE_PICTURE_INDEX = 16
EQUIPMENT_FIRST_INDEX = 17
SLOT_COUNT = 64

LOAD_CALL = re.compile(r"loadMonsterShapes\(\d+ \"b'([A-Z0-9_]+\.SHP)'\", (\d+), (\d+)\)")


def member_frames(raw):
    """The frames of a member of the corpus: the list of its shapes."""
    container, _is_cps = strip_cps_container(raw)
    if container is None:
        return None
    frames = parse_shp(container)
    if not frames:
        return None
    return frames


def palette_slots(frame):
    """The slots of the palette of a monster: the colour of every row of the
    picture of the palette.

    The engine draws the picture of the palette over the page of the shapes
    and reads the first column of that page (loadMonsterShapes reads 64 rows
    of the page of 320 pixels).  The rows under the picture are the rows of
    the page the picture does not cover: they hold nothing here.
    """
    width = frame["width"]
    height = frame["height"]
    pixels = frame["pixels"]
    slots = [pixels[row * width] for row in range(height)]
    slots += [0] * (SLOT_COUNT - len(slots))
    return slots[:SLOT_COUNT]


def bank_colours(slots, picture, table, bank):
    """The colours of a shape in one bank of the palette of a monster.

    The bank is the bank of the runtime (0..7): the bank 0 is the shape
    with its own table of colours, and the bank d is the d-th column of the
    picture of the palette.
    """
    colours = []
    for colour in table:
        slot = -1
        for at in range(SLOT_COUNT):
            if slots[at] == colour:
                slot = at
                break
        if slot < 0 or bank == 0:
            colours.append(colour)
            continue
        row = picture[slot] if slot < len(picture) else []
        value = row[bank] if bank < len(row) else 0
        colours.append(value if value else colour)
    return colours


def visual_sequences(groups):
    """The visual keys of the equipment of a monster: the lists of the groups
    of the equipment, in the order they are drawn over the monster.

    The engine draws the equipment of the slots in the order of the slots, and
    the equipment of a slot is drawn over the equipment of the slots before
    it.  The picture of the monster depends on the order of the groups and
    not on the slots: the equipment of a group that is in two slots is drawn
    twice, and the second draw is the one that is seen.  The key of the
    picture is therefore the list of the groups, in the order of their last
    draw.
    """
    sequences = []
    for size in range(groups + 1):
        for subset in combinations(range(groups), size):
            for order in permutations(subset):
                sequences.append([group + 1 for group in order])
    return sequences


def read_spawn_keys(path):
    """The keys of the pictures of every monster: the subclasses of the
    monster that the game really spawns (the census of the spawns, the tool
    tools/graphics/monster_spawns.py).

    The key of a picture is the list of the groups of the equipment of the
    monster, in the order they are drawn over it; the empty list is the
    monster without the equipment.
    """
    keys = {}
    if not path or not os.path.exists(path):
        return keys
    with open(path) as handle:
        handle.readline()
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 2 or not row[0]:
                continue
            member = row[0].upper()
            if row[1] == "-":
                sequence = []
            else:
                sequence = [int(v) for v in row[1].split("-") if v]
            keys.setdefault(member, []).append(sequence)
    return keys


def monster_frames(raw, sequences=None):
    """The whole sprites of a monster: one picture for every subclass of the
    monster (its equipment) and every bank of its palette.

    The keys are the subclasses that the game spawns; without them the whole
    tree of the combinations of the equipment is baked, and it is out of
    measure for the monster of many groups.

    Returns (frames, info).  The frames are the list of the pictures (the
    width, the height and the plane of the colours), the info holds the
    number of the groups of the equipment, the visual keys and the picture of
    the palette.  (None, None) when the member is not a monster.
    """
    frames = member_frames(raw)
    if not frames or len(frames) < POSE_COUNT + 1:
        return None, None
    picture_frame = frames[PALETTE_PICTURE_INDEX]
    if picture_frame is None:
        return None, None
    equipment = frames[EQUIPMENT_FIRST_INDEX:]
    # the groups of the equipment: the group g is the shapes
    # 17 + g * 16 .. 17 + g * 16 + 15.  A monster whose last group is not
    # complete has the shapes that are not there (the engine reads nothing
    # for them).
    groups = (len(equipment) + POSE_COUNT - 1) // POSE_COUNT

    slots = palette_slots(picture_frame)
    width = picture_frame["width"]
    pixels = picture_frame["pixels"]
    picture = [[pixels[row * width + col] for col in range(width)]
               for row in range(picture_frame["height"])]

    # the poses of the monster: the plane of the colours of every pose, in
    # every bank of the palette
    poses = []
    for frame in frames[:POSE_COUNT]:
        if frame is None:
            return None, None
        table = list(frame["color_table"]) if frame["color_table"] else []
        source = np.frombuffer(frame["pixels"], dtype=np.uint8)
        planes = []
        for bank in range(BANK_COUNT):
            colours = bank_colours(slots, picture, table, bank)
            if not colours:
                planes.append(bytes(source))
                continue
            lookup = np.array(colours, dtype=np.uint8)
            inside = source < len(colours)
            plane = np.where(inside, lookup[np.minimum(source, len(colours) - 1)], source)
            planes.append(plane.tobytes())
        poses.append((frame["width"], frame["height"], planes))

    # the equipment of the monster: the plane of the colours of every group,
    # in every pose.  The equipment is drawn with its own table of colours
    # and without the table of the palette of the monster.
    gear = []
    for group in range(groups):
        planes = []
        for pose in range(POSE_COUNT):
            frame = equipment[group * POSE_COUNT + pose] \
                if group * POSE_COUNT + pose < len(equipment) else None
            if frame is None:
                planes.append((0, 0, b""))
                continue
            planes.append((frame["width"], frame["height"],
                           bytes(apply_color_table(frame["pixels"], frame["color_table"]))))
        gear.append(planes)

    if sequences is None:
        sequences = visual_sequences(groups)
    else:
        sequences = [list(sequence) for sequence in sequences]
        for sequence in list(sequences):
            for group in sequence:
                if group < 1 or group > groups:
                    print("WARNING: the key %s is not a group of the monster" %
                          sequence)
                    sequences.remove(sequence)
                    break
    warnings = []
    out = []
    for sequence in sequences:
        for bank in range(BANK_COUNT):
            for pose in range(POSE_COUNT):
                bw, bh, planes = poses[pose]
                cw = bw
                ch = bh
                for group in sequence:
                    gw, gh, _plane = gear[group - 1][pose]
                    cw = max(cw, gw)
                    ch = max(ch, gh)
                canvas = np.zeros(cw * ch, dtype=np.uint8)
                base = np.frombuffer(planes[bank], dtype=np.uint8)
                canvas[:bh * bw].reshape(bh, bw)[:bh, :bw] = base.reshape(bh, bw)
                for group in sequence:
                    gw, gh, plane = gear[group - 1][pose]
                    if not plane:
                        continue
                    if (gw, gh) != (bw, bh):
                        # The equipment of the monster is drawn over the
                        # monster, in its left upper corner: the shape of
                        # the monster and the shape of the equipment have
                        # the same size, and the picture of the whole
                        # sprite has the size of the monster.
                        warnings.append("the equipment of the group %d is "
                                        "%dx%d and the monster is %dx%d" %
                                        (group, gw, gh, bw, bh))
                    piece = np.frombuffer(plane, dtype=np.uint8).reshape(gh, gw)
                    region = canvas[:gh * gw].reshape(gh, gw)
                    mask = piece != 0
                    region[mask] = piece[mask]
                out.append((cw, ch, canvas.tobytes()))

    for warning in sorted(set(warnings)):
        print("WARNING: the member holds a monster whose equipment is not "
              "the size of the monster: %s" % warning)

    info = {"groups": groups, "poses": POSE_COUNT, "banks": BANK_COUNT,
            "sequences": sequences,
            "palette_picture": [picture_frame["width"], picture_frame["height"]]}
    return out, info


def census(args):
    """The table of the monsters of the game: the members the scripts load
    with loadMonsterShapes, and the shape of every one of them."""
    index = build_index(args.pak_dir)
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)

    copies = {}
    for pak, info in sorted(index["pak_files"].items()):
        path = info.get("path") or os.path.join(args.pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not name.endswith(".SHP"):
                    continue
                handle.seek(entry["offset"])
                copies.setdefault(name, []).append((pak, handle.read(entry["size"])))

    calls = []
    if args.asm and os.path.isdir(args.asm):
        for name in sorted(os.listdir(args.asm)):
            if not name.endswith(".asm"):
                continue
            with open(os.path.join(args.asm, name)) as handle:
                for line in handle:
                    for member, index_no, anim in LOAD_CALL.findall(line):
                        calls.append((member, int(index_no), int(anim)))

    rows = []
    seen = {}
    for member, index_no, anim in calls:
        if member not in copies:
            print("ERROR: %s is not in the delivery" % member, file=sys.stderr)
            continue
        raw = copies[member][0][1]
        frames = member_frames(raw)
        if not frames or len(frames) < POSE_COUNT + 1:
            continue
        groups = (len(frames) - EQUIPMENT_FIRST_INDEX + POSE_COUNT - 1) // POSE_COUNT
        picture = frames[PALETTE_PICTURE_INDEX]
        key = (member, index_no, anim)
        if key in seen:
            continue
        seen[key] = True
        rows.append([member, str(index_no), str(anim), str(groups),
                     str(POSE_COUNT), str(BANK_COUNT),
                     "%dx%d" % (picture["width"], picture["height"]),
                     str(len(frames))])

    rows.sort()
    header = ["member", "monster", "anim", "groups", "poses", "banks",
              "palette_picture", "shapes"]
    with open(args.out, "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")

    members = sorted(set(row[0] for row in rows))
    print("the monsters: %d calls, %d members, %d rows" %
          (len(calls), len(members), len(rows)))
    print("the table of the monsters: %s" % args.out)
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--extra-pak-dir", action="append", default=[])
    parser.add_argument("--asm", default="docs/port/census/asm")
    parser.add_argument("--out", default="docs/port/census/monsters.tsv")
    parser.add_argument("--census", action="store_true",
                        help="to write the table of the monsters of the game")
    args = parser.parse_args(argv)

    if args.census:
        return census(args)
    print("nothing to do: the module is used by the builder of the pack")
    return 0


if __name__ == "__main__":
    sys.exit(main())
