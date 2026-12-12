#!/usr/bin/env python3
"""The composites of the scenes of the game.

The movie that the scripts of the game play over the background of the scene
is drawn over it: the pack holds the composite of the scene, the picture of
the background with the frames of the movie over it, in the size of the
picture of the background.

This instrument proves, for every scene of the table of the scenes:

  * the composite is in the pack, and it holds a picture for every frame of
    the movie;
  * the picture of the composite is the size of the picture of the
    background: the region of the picture of the bitmap of the game that the
    script of the game copies into the page of the screen;
  * the pixels of the movie are the pixels of the frame of the movie at the
    place of the movie, and the rest of the picture is the background.

The colours are the colours of the table of the palettes of the pack: the
palette of the composite is the palette of the background of the scene, and
the slots that share their colour are moved by the rule of the palette of
the pack (tools/graphics/build_pack_colours.py).  A movie that carries a
palette of its own is drawn with it: the pixels of the movie are the
colours of that palette.

Usage:
    python3 docs/port/acceptance/check_scene_composites.py --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG \\
        --scenes docs/port/census/scenes/backgrounds.tsv \\
        --pack game/graphics/png \\
        --palettes port/data/pack-palettes.json
"""

import argparse
import base64
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.join(ROOT, "tools", "graphics"))

from build_pack_colours import (apply_overlay, chain_frames,  # noqa: E402
                                decode_bitmap, load_history_chain,
                                load_scene_overlays, member_own_palette,
                                picture_box, read_scenes)

# The pieces of the atlas that the game lays over the animation of a scene.
OVERLAYS = load_scene_overlays(os.path.join(ROOT, "tools", "graphics",
                                          "scene_overlays.tsv"))
from measure_pack_alpha import read_png_rgba  # noqa: E402
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from wsa_port import WsaMember  # noqa: E402


def read_members(pak_dir, extra_dirs):
    """The bytes of every member of the corpus, in the order the engine
    opens the containers."""
    index = build_index(pak_dir)
    layer_prefixes = []
    for extra in extra_dirs:
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + "/")

    copies_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not (name.endswith(".WSA") or name.endswith(".CPS")):
                    continue
                handle.seek(entry["offset"])
                copies_of.setdefault(name, []).append((pak, handle.read(entry["size"])))
    return copies_of


def expected_composite(scene, background_plane, movie_pictures, movie_size):
    """The picture of the composite of the scene: the picture of the
    background with the frames of the movie over it.

    The picture is a picture of colours: the background is under the palette
    of the scene, and the movie under its own palette when it carries one.
    """
    width, height, plane = background_plane
    cx, cy = scene["bg_src_x"], scene["bg_src_y"]
    cw, ch = scene["bg_w"], scene["bg_h"]
    if cw <= 0 or ch <= 0:
        cw, ch = picture_box(plane, width, height)[2:]

    canvas = bytearray()
    for row in range(ch):
        source = (cy + row) * width + cx
        canvas += plane[source:source + cw]

    ax = scene["ax"] - cx
    ay = scene["ay"] - cy
    fw, fh = movie_size

    out = []
    for pixels in movie_pictures:
        frame = bytearray(canvas)
        written = bytearray(cw * ch)
        for row in range(fh):
            # The frame is clipped to the picture, as the builder clips it:
            # a column or a row outside of the picture is not drawn (the
            # window of the scene cuts it), and it does not wrap into the
            # next row of the picture.
            crow = ay + row
            if crow < 0 or crow >= ch:
                continue
            source = pixels[row * fw:(row + 1) * fw]
            base = crow * cw
            for column in range(fw):
                ccol = ax + column
                if ccol < 0 or ccol >= cw:
                    continue
                value = source[column]
                if value:
                    frame[base + ccol] = value
                    written[base + ccol] = value
        overlay = OVERLAYS.get(scene["member"])
        if overlay:
            apply_overlay(frame, plane, width, cw, ch, overlay, written)
        out.append((cw, ch, bytes(frame), bytes(written)))
    return out


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True,
                        help="the directory of the PAK files of the game")
    parser.add_argument("--extra-pak-dir", action="append", default=[],
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument("--scenes", required=True,
                        help="the table of the scenes of the game")
    parser.add_argument("--pack", required=True, help="the pack of the colours")
    parser.add_argument("--palettes", required=True,
                        help="the table of the palettes of the pack")
    args = parser.parse_args(argv)

    scenes = read_scenes(args.scenes)
    if not scenes:
        print("PROBLEM: the table of the scenes is empty")
        return 1

    copies_of = read_members(args.pak_dir, args.extra_pak_dir)
    chain_table, chain_redraw = load_history_chain(
        os.path.join(ROOT, "tools", "graphics", "history_chain.tsv"))

    with open(args.palettes) as handle:
        table = json.load(handle)
    palettes = table["palettes"]
    members = table["members"]

    unique = []
    seen = set()
    for scene in scenes:
        if not scene["background"]:
            continue
        if scene["page"]:
            # The movie is drawn into the page of the indices: the pack
            # holds the deltas of its frames, not a composite.
            continue
        key = (scene["member"], scene["background"], scene["x"], scene["y"])
        if key in seen:
            continue
        seen.add(key)
        unique.append(scene)

    problems = 0
    checked = 0
    for scene in unique:
        member = scene["member"]
        background = scene["background"]
        name = "%s@%s@%dx%d" % (member, background, scene["x"], scene["y"])

        raw = copies_of.get(background, [(None, None)])[0][1]
        if raw is None:
            print("PROBLEM %s: the background %s is not in the delivery" % (name, background))
            problems += 1
            continue
        bitmap = decode_bitmap(raw)
        if bitmap is None:
            print("PROBLEM %s: the background %s does not decode" % (name, background))
            problems += 1
            continue

        raw_movie = copies_of.get(member, [(None, None)])[0][1]
        if raw_movie is None:
            print("PROBLEM %s: the movie is not in the delivery" % name)
            problems += 1
            continue
        movie = WsaMember(raw_movie)
        if movie.first_frame:
            pictures = movie.decode()
        else:
            # A movie without a first frame of its own is a chain of deltas
            # over the page: the fold over the picture of the background is
            # the picture of the page of 1994 (the bake folds it the same
            # way -- the empty-base decode is the garbage of the finale).
            width, height, plane = bitmap
            cx, cy = scene["bg_src_x"], scene["bg_src_y"]
            ax, ay = scene["ax"] - cx, scene["ay"] - cy
            mw, mh = movie.width, movie.height
            underlay = bytearray()
            for row in range(mh):
                crow = ay + row
                for column in range(mw):
                    ccol = ax + column
                    if 0 <= crow < height and 0 <= ccol < width:
                        underlay.append(plane[(cy + crow) * width + cx + ccol])
                    else:
                        underlay.append(0)
            under = bytes(underlay)
            # The same variant rule as the bake: a chain longer than 16
            # frames that is not of the history family lays every delta
            # over the background alone (the cumulative lay drifts to a
            # jumble -- RETURN1, 64 frames); the history family is
            # chain-encoded (HIST01, 61 frames) and the short chains keep
            # the cumulative lay.
            pictures = movie.decode(underlay=under)

        chain = chain_table.get(member)
        if chain is not None:
            # A member of a history of the game: the picture of the page
            # holds the drawing of the members that came before it, and the
            # pack holds the picture of the page.
            width, height, plane = bitmap
            cx, cy = scene["bg_src_x"], scene["bg_src_y"]
            cw, ch = scene["bg_w"], scene["bg_h"]
            ax, ay = scene["ax"] - cx, scene["ay"] - cy
            region = bytearray()
            for row in range(ch):
                source = (cy + row) * width + cx
                region += plane[source:source + cw]

            def raw_of(name):
                copy = copies_of.get(name)
                return copy[0][1] if copy else None

            frames = chain_frames(movie, chain, member in chain_redraw, raw_of,
                                  region, cw, ch, cx, cy, ax, ay)
            expected = [(fw, fh, pixels, bytes(fw * fh))
                        for fw, fh, pixels in frames]
        else:
            expected = expected_composite(scene, bitmap, pictures,
                                          (movie.width, movie.height))

        # De-duplication: the composite of the scene is laid in the folder of
        # the member itself (WSA/<MEMBER>), not in a <MEMBER>@<BACKGROUND>@<x>y
        # folder.  `name` stays the descriptive label of the messages.
        directory = os.path.join(args.pack, "WSA", member)
        if not os.path.isdir(directory):
            print("PROBLEM %s: the composite is not in the pack" % name)
            problems += 1
            continue
        have = sorted(f for f in os.listdir(directory)
                      if f.startswith("frame_") and f.endswith(".png"))
        if len(have) != len(expected):
            print("PROBLEM %s: the composite holds %d pictures, the movie has %d frames" %
                  (name, len(have), len(expected)))
            problems += 1

        # The palette of the composite: the palette of the background of the
        # scene, as the table of the palettes of the pack holds it.  The table
        # is keyed by the name of the member (de-duplication: the composite is
        # in the folder of the member).
        digest = members.get(member)
        palette = base64.b64decode(palettes[digest]) if digest in palettes else None
        if palette is None:
            print("PROBLEM %s: the composite has no palette in the table" % name)
            problems += 1
            continue
        scene_colors = [(palette[i * 3], palette[i * 3 + 1], palette[i * 3 + 2])
                        for i in range(256)]

        # The palette of the movie: a movie that carries a palette of its own
        # (the flag 0x01 of the header) is drawn with the colours of that
        # palette -- the engine loads it into the palette of the screen at the
        # play of the movie; a movie that carries none is drawn with the
        # palette of the scene (the CPS of the background).
        # The indices of a folded movie are the indices of the page: the
        # palette of the background draws them (the bake nulls its movie
        # palette for the same members).
        raw_palette = member_own_palette(raw_movie) if movie.first_frame else None
        if raw_palette is None:
            movie_colors = scene_colors
        else:
            movie_colors = [(raw_palette[i * 3], raw_palette[i * 3 + 1],
                             raw_palette[i * 3 + 2]) for i in range(256)]

        for number, (width, height, pixels, written) in enumerate(expected):
            path = os.path.join(directory, "frame_%03d.png" % number)
            if not os.path.exists(path):
                print("PROBLEM %s frame %d: the picture is missing" % (name, number))
                problems += 1
                continue
            pw, ph, rgba = read_png_rgba(path)
            if pw != width or ph != height:
                print("PROBLEM %s frame %d: the picture is %dx%d, the background is %dx%d" %
                      (name, number, pw, ph, width, height))
                problems += 1
                continue
            bad = 0
            for i in range(width * height):
                # The pixels the movie writes are the colours of the palette
                # of the movie, and the rest of the picture is the
                # background under the palette of the scene.
                idx = written[i]
                if idx:
                    want = movie_colors[idx]
                else:
                    want = scene_colors[pixels[i]]
                got = (rgba[i * 4], rgba[i * 4 + 1], rgba[i * 4 + 2])
                if want != got:
                    bad += 1
            checked += 1
            if bad:
                print("PROBLEM %s frame %d: %d pixels of %d are not the picture of the scene" %
                      (name, number, bad, width * height))
                problems += 1

    print("the composites of the scenes: %d, the pictures checked: %d, the problems: %d" %
          (len(unique), checked, problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
