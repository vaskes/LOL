#!/usr/bin/env python3
"""Build the data of the port for the graphics: the tables of the shapes and
the tables of the frames of the animations.

The pack of the PNGs carries the pictures of the game (the true colour, the
alpha of the transparency).  It does not carry the geometry: the size of a
figure, the flags of its shape and the number of the frames of an animation
are the numbers that the runtime of the port needs to serve a member of the
game out of the pack, without reading the file of the original game.

This tool writes those numbers into one file of the port data:

    port/data/graphics-index.json

    {
      "version": 1,
      "shapes":     {"GUARD.SHP": [[flags, width, height, size, frame], ...], ...},
      "animations": {"GUARD.WSA": {"frames": 62, "width": 176, "height": 120,
                                   "x_add": 0, "y_add": 0, "flags": 1,
                                   "delta": 4096}, ...},
      "palettes":   {"WESTWOOD.WSA": "<base64 of the 768 bytes of the file>"}
    }

The shapes are read with the reader of the tools (the same reader that the
extraction of the pack uses), so the numbers of the port data are the
numbers of the game.  A member that carries a palette of its own (a WSA with
the flag 1) gives it here as well: the runtime loads that palette when the
animation is opened, exactly as it did when it read the file of the member.

The usage:
    python3 tools/graphics/build_port_data.py --pak-dir game/_iso/DATA \
        --layer-dir game/_iso/DATA/ENG --out port/data/graphics-index.json
"""

import argparse
import base64
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from build_pack_colours import decode_bitmap, picture_box, read_monsters  # noqa: E402
from monster_sprites import monster_frames, read_spawn_keys  # noqa: E402
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402
from shp_renderer import parse_shp, strip_cps_container  # noqa: E402
from wsa_all_frames_extract import parse_wsa_header  # noqa: E402
from wsa_composite import is_page_member  # noqa: E402


def shapes_of(raw):
    """The table of the shapes of a member: the flags, the width, the height,
    the size of the shape and the size of its frame.  None when the member is
    not a container of shapes."""
    container, _is_cps = strip_cps_container(raw)
    if container is None:
        return None

    frames = parse_shp(container)
    if not frames:
        return None

    table = []
    for frame in frames:
        if frame is None:
            return None
        table.append([int(frame["flags"]) & 0xFFFF,
                      int(frame["width"]) & 0xFFFF,
                      int(frame["height"]) & 0xFFFF,
                      int(frame["shape_size"]) & 0xFFFF,
                      int(frame["frame_size"]) & 0xFFFF])
    return table


def animation_of(raw, page_member=False):
    """The table of the frames of an animation: the number of the frames, the
    size of the frame, the offset of the origin of the frame and the flags
    of the member.

    The bit 8 of the flags says that the member is a movie that the scripts
    draw into the page of the indices (the page bit of the draw) and that
    the member carries the first frame of its own: the pack of the PNGs
    holds the whole frames of such a member (the picture of every frame over
    nothing), not the deltas over the page, and the runtime draws the frame
    of the pack as a picture (the report of the operator of the 17th of
    December: the palette of PUMP1.WSA was broken in the pump room of the
    level 12: the whole frames of the pack were XORed over the page as the
    deltas)."""
    header = parse_wsa_header(raw)
    if header is None:
        return None

    flags = int(header["flags"])
    if page_member and header.get("has_first_frame"):
        flags |= 0x08
    # the member that carries no last frame: the table of its frames
    # ends with a zero, and the runtime does not loop the animation
    # over it (the port, WSAMovie_v2::open).  The bit 4 of the flags of
    # the index says it: the runtime needs it to walk the frames of the
    # movie the way of 1994.
    if not header["offsets"][header["num_frames"] + 1]:
        flags |= 0x04

    return {"frames": int(header["num_frames"]),
            "width": int(header["width"]),
            "height": int(header["height"]),
            "x_add": int(header["x_add"]),
            "y_add": int(header["y_add"]),
            "flags": flags,
            "delta": int(header["delta_buf_size"])}


def palette_of(raw):
    """The palette of a member that carries one, in the bytes of the file."""
    header = parse_wsa_header(raw)
    if header is None or header["palette_size"] != 0x300:
        return None

    offset = header["palette_offset"]
    pal = raw[offset:offset + 0x300]
    if len(pal) != 0x300:
        return None

    return base64.b64encode(pal).decode("ascii")


def bitmap_palette_of(raw):
    """The palette of a bitmap of the game (a CPS), in the bytes of the file.

    The head of the file carries the size of the palette: the palette of a
    bitmap is the palette of the screen at the moment the bitmap is drawn,
    and the runtime loads it into the palette of the screen, exactly as it
    did when it read the file of the original game.
    """
    if len(raw) < 10:
        return None

    pal_size = struct.unpack_from("<H", raw, 8)[0]
    if pal_size != 0x300:
        return None

    pal = raw[10:10 + 0x300]
    if len(pal) != 0x300:
        return None

    return base64.b64encode(pal).decode("ascii")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True, help="the directory of the PAK files")
    parser.add_argument("--layer-dir", default=None,
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument("--tim", default="port/data/tim.json",
                        help="the file of the data of the cinematics")
    parser.add_argument("--out", required=True, help="the file of the data of the port")
    parser.add_argument("--monsters", default="docs/port/census/monsters.tsv",
                        help="the table of the monsters of the game")
    parser.add_argument("--monster-keys", default="docs/port/census/monster-keys.tsv",
                        help="the keys of the pictures of the monsters")
    parser.add_argument("--scenes-extra", action="append", default=[],
                        help="the extra table of the scenes: the cinematics of "
                             "the TIM (docs/port/census/scenes/cinematics.tsv)")
    parser.add_argument("--scenes", default=None,
                        help="the table of the scenes: the animations that "
                             "the scripts of the game play over a background")
    args = parser.parse_args(argv)

    # The members that the scripts draw into the page of the indices (the
    # page bit of the draw) and the history menu, the rule of wsa_composite.
    page_of = {}
    if args.scenes and os.path.exists(args.scenes):
        with open(args.scenes) as handle:
            header = handle.readline().rstrip("\n").split("\t")
            column = dict((name, number) for number, name in enumerate(header))
            if "member" in column and "page" in column:
                for line in handle:
                    row = line.rstrip("\n").split("\t")
                    if len(row) < len(header):
                        continue
                    if row[column["page"]] == "True":
                        page_of[row[column["member"]].upper()] = True

    index = build_index(args.pak_dir)
    layer_prefixes = []
    if args.layer_dir:
        merge_layer(index, args.layer_dir)
        layer_prefixes.append(os.path.basename(os.path.normpath(args.layer_dir)).upper() + "/")

    shapes = {}
    animations = {}
    palettes = {}
    monsters = {}
    errors = []

    # The members that are the monsters of the game: the scripts of the
    # game load them with loadMonsterShapes, and the index holds the whole
    # sprite of every subclass of them.
    monster_members = read_monsters(args.monsters)

    # The keys of the pictures of the monsters: the subclasses that the
    # game really spawns.
    monster_sequences = read_spawn_keys(args.monster_keys)
    if not monster_sequences:
        print("ERROR: the table of the keys of the monsters is not there: %s" %
              args.monster_keys, file=sys.stderr)
        return 1

    # The members of the corpus: a member that is in two containers is
    # read by the engine from the container that is open, so the index
    # holds a copy of the member for every container that holds it, and
    # the copy of the container that is open is the copy the engine
    # reads.
    members_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(args.pak_dir, pak)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not (name.endswith(".SHP") or name.endswith(".WSA")
                        or name.endswith(".CPS") or name.endswith(".PAL")
                        or name.endswith(".COL") or name.endswith(".NOL")):
                    continue
                handle.seek(entry["offset"])
                raw = handle.read(entry["size"])
                members_of.setdefault(name, []).append((pak, raw))

    for name in sorted(members_of.keys()):
        for number, copy in enumerate(members_of[name]):
            pak = copy[0]
            raw = copy[1]

            # The copy of the member of the container, and the member
            # itself for the first copy: the runtime asks for the copy of
            # the container that is open, and the member itself is the
            # fallback of the runtime.
            keys = ["%s@%s" % (name, pak)]
            if number == 0:
                keys.append(name)

            # The palette of the game (a PAL, a COL or a NOL file): the
            # runtime loads it into the palette of the screen, exactly as
            # it did when it read the file of the original game.
            if (name.endswith(".PAL") or name.endswith(".COL")
                    or name.endswith(".NOL")):
                if len(raw) == 0x300:
                    for key in keys:
                        palettes[key] = base64.b64encode(raw).decode("ascii")
                continue

            if name.endswith(".CPS"):
                pal = bitmap_palette_of(raw)
                if pal is not None:
                    for key in keys:
                        palettes[key] = pal
                continue

            if name.endswith(".SHP"):
                table = shapes_of(raw)
                if table is None:
                    errors.append(name)
                    continue
                for key in keys:
                    shapes[key] = table

                # The whole sprites of the monster: the picture of every
                # subclass of the monster (the monster and the equipment of
                # its slots) and every bank of the palette of the monster.
                # The keys of the equipment are here: the key of a subclass
                # is the list of the groups of the equipment, in the order
                # they are drawn over the monster.
                #
                # Only the members that the scripts of the game load with
                # loadMonsterShapes are monsters: a member of a scene holds
                # many shapes as well, and the number of the keys of the
                # equipment of such a member is out of measure.
                if name in monster_members:
                    whole, info = monster_frames(raw, monster_sequences.get(name))
                    if info is not None and number == 0:
                        monsters[name] = {
                            "groups": info["groups"],
                            "poses": info["poses"],
                            "banks": info["banks"],
                            "sequences": info["sequences"],
                        }
            else:
                table = animation_of(raw, is_page_member(name, page_of))
                if table is None:
                    errors.append(name)
                    continue
                for key in keys:
                    animations[key] = table
                pal = palette_of(raw)
                if pal is not None:
                    for key in keys:
                        palettes[key] = pal

    # The members that the scripts of the game ask for and that the
    # original delivery does not have: the scripts ask for them, the file
    # of 1994 is not there, and 1994 draws nothing for them.  The index
    # holds them with no frame, so the runtime asks the data of the port
    # and not the registry of the original delivery.
    empty = []
    if args.tim and os.path.exists(args.tim):
        for wsa in sorted(load_blocks(args.tim)):
            name = wsa.upper()
            if name in members_of:
                continue
            animations[name] = {"frames": 0, "width": 0, "height": 0,
                                 "x_add": 0, "y_add": 0, "flags": 0,
                                 "delta": 0}
            empty.append(name)

    # The composites of the scenes: the background of the scene with the
    # animation of it over it.  The index holds the name of the composite
    # of every scene (the background, the movie and the place of it), the
    # place of the animation inside the picture of the background, and the
    # geometry of the composite.
    scenes = {}
    # The geometry of every movie: the size of the frame of the movie and
    # the offset of the header of it.  The composite of a scene does not
    # change it: the movie of the scene is the movie of the file, and the
    # runtime draws its frame out of the composite of the scene (the wave
    # W42.6).  The copy is made before the scenes are read, because the
    # table of the scenes holds a movie twice (the creation of it and the
    # play of it), and the second time the movie must not be the composite.
    movie_geometry = dict((name, (entry["width"], entry["height"],
                                  entry["x_add"], entry["y_add"]))
                          for name, entry in animations.items())
    # The tables of the scenes: the table of the scripts of the game and the
    # table of the cinematics of the TIM (the intro and the prologue).  The
    # two tables are apart: the baker of the pack reads the table of the
    # scripts only (the rows of the cinematics in it are not the scenes of
    # the scripts: the baker took the movies of the cinematics for the
    # composites of a scene).
    scene_tables = []
    if args.scenes:
        scene_tables.append(args.scenes)
    scene_tables.extend(args.scenes_extra or [])
    for scene_table in scene_tables:
        if not scene_table or not os.path.exists(scene_table):
            continue
        with open(scene_table) as handle:
            header = handle.readline().rstrip("\n").split("\t")
            column = dict((name, number) for number, name in enumerate(header))
            for line in handle:
                row = line.rstrip("\n").split("\t")
                if len(row) < len(header):
                    continue

                def value(name, default=""):
                    number = column.get(name)
                    if number is None or number >= len(row):
                        return default
                    return row[number]

                background = value("background").upper()
                member = value("member").upper()
                if not background or not member:
                    continue
                if value("page") == "True":
                    # The movie is drawn into the page of the indices: the
                    # pack holds the deltas of its frames.
                    continue
                x = int(value("x", "0") or 0)
                y = int(value("y", "0") or 0)
                bg_src_x = int(value("bg_src_x", "0") or 0)
                bg_src_y = int(value("bg_src_y", "0") or 0)
                bg_w = int(value("bg_w", "0") or 0)
                bg_h = int(value("bg_h", "0") or 0)
                bg_dst_x = int(value("bg_dst_x", "0") or 0)
                bg_dst_y = int(value("bg_dst_y", "0") or 0)
                ax = int(value("ax", "0") or 0)
                ay = int(value("ay", "0") or 0)
                # De-duplication: the composite of the scene is laid in the
                # folder of the member itself (WSA/<MEMBER>), so the binding
                # gives the movie the name of the member as the name of the
                # composite, not a separate <MEMBER>@<BACKGROUND>@<x>y name.
                # The key of the lookup still carries the background and the
                # place, so the engine finds the scene by (background, member,
                # x, y) and draws the picture of the member over it.
                name = member
                key = "%s|%s|%d|%d" % (background, member, x, y)

                raw = None
                for pak, data in members_of.get(background, []):
                    raw = data
                    break
                if raw is None:
                    continue
                bitmap = decode_bitmap(raw)
                if bitmap is None:
                    continue
                movie = animations.get(member)
                if movie is None:
                    continue
                width, height, _x_add, _y_add = movie_geometry.get(
                    member, (0, 0, 0, 0))
                scenes[key] = {
                    "member": name,
                    "ax": ax - bg_src_x,
                    "ay": ay - bg_src_y,
                    "width": width,
                    "height": height,
                    "canvas_x": bg_dst_x,
                    "canvas_y": bg_dst_y,
                    "canvas_width": bg_w,
                    "canvas_height": bg_h,
                }

    document = {"version": 1, "shapes": shapes, "animations": animations,
                "palettes": palettes, "scenes": scenes, "monsters": monsters}

    directory = os.path.dirname(os.path.abspath(args.out))
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(args.out, "w") as handle:
        json.dump(document, handle, separators=(",", ":"), sort_keys=True)

    total_shapes = sum(len(v) for v in shapes.values())
    print("the shapes: %d members, %d shapes" % (len(shapes), total_shapes))
    print("the animations: %d members, %d frames" %
          (len(animations), sum(v["frames"] for v in animations.values())))
    print("the palettes of the members: %d" % len(palettes))
    print("the whole sprites of the monsters: %d members, %d subclasses" %
          (len(monsters), sum(len(m["sequences"]) for m in monsters.values())))
    print("the composites of the scenes: %d" % len(scenes))
    print("the members that are not read: %d %s" % (len(errors), sorted(errors)[:8]))
    print("the members that the original delivery did not have: %d %s" %
          (len(empty), empty))
    print("the file of the port data: %s" % args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
