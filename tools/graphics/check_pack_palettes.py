#!/usr/bin/env python3
"""Check the palettes of the pack against the pictures of the pack.

The runtime turns the colour of a pixel of a picture of the pack back into
the index of the palette the picture was baked with, and the index is the
first entry of that palette that has the colour.  A picture whose colour is
the colour of an earlier entry is turned into the wrong index, and the
figure is drawn with the colour of another entry of the palette of the
screen: the artefact of a black frame around a figure.

The pack holds three kinds of pictures, and every kind has its own rule:

  * a member that is decoded off-screen (a picture of its own size): the
    pack holds the picture of every frame, the transparent pixel of the
    picture is the pixel of the index 0 of the figure of 1994 (the plot
    of 1994 skips the run of it), and the opaque pixel is the colour of
    the entry of the palette of the member;

  * a member that is drawn into the page of the indices: the pack holds
    the delta of every frame, the pixels the program of the frame does not
    write are transparent in the picture of the pack, and the pixel the
    program writes carries the colour of the value of the delta;

  * a movie that is drawn over the background of the full screen (a CPS
    of the same name): the pack holds the whole frame of the screen, and
    every pixel of it is written (the index 0 of a picture of the screen
    is a colour like any other).

The kinds are the kinds of the builder (tools/graphics/build_pack_colours.py):
the data of the cinematics (port/data/tim.json) tells which movie is drawn
into the page and which is drawn over a background of the full screen.

Usage:
    python3 tools/graphics/check_pack_palettes.py --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG --tim port/data/tim.json \\
        --pack game/graphics/png --palettes port/data/pack-palettes.json
"""

import argparse
import base64
import hashlib
import json
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from build_pack_colours import (crop_plane, decode_bitmap, read_monsters,  # noqa: E402
                                member_own_palette, picture_size)
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from shp_renderer import apply_color_table, parse_shp, strip_cps_container  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402
from wsa_composite import composite_planes, is_page_member, kinds_of, place_of  # noqa: E402
from wsa_port import WsaMember, looks_like_wsa  # noqa: E402

SCREEN_W = 320
SCREEN_H = 200

# The kinds of the pictures of the pack.
PICTURE = "picture"    # the picture of a frame of its own size
DELTA = "delta"        # the delta of a frame that is laid over the page
SCREEN = "screen"      # the whole frame of the screen


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def read_png_rgba(path):
    with open(path, 'rb') as handle:
        data = handle.read()
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        raise ValueError('%s: not a PNG' % path)
    pos = 8
    width = height = 0
    idat = bytearray()
    while pos + 8 <= len(data):
        length = struct.unpack_from('>I', data, pos)[0]
        tag = data[pos + 4:pos + 8]
        payload = data[pos + 8:pos + 8 + length]
        if tag == b'IHDR':
            width, height, depth, ctype = struct.unpack_from('>IIBB', payload, 0)
            if depth != 8 or ctype != 6:
                raise ValueError('%s: not an RGBA8 picture' % path)
        elif tag == b'IDAT':
            idat += payload
        elif tag == b'IEND':
            break
        pos += 12 + length
    raw = zlib.decompress(bytes(idat))
    out = bytearray(width * height * 4)
    prev = bytearray(width * 4)
    pos = 0
    for y in range(height):
        filt = raw[pos]
        pos += 1
        line = bytearray(raw[pos:pos + width * 4])
        pos += width * 4
        for i in range(len(line)):
            a = line[i - 4] if i >= 4 else 0
            b = prev[i]
            c = prev[i - 4] if i >= 4 else 0
            x = line[i]
            if filt == 1:
                x = (x + a) & 0xFF
            elif filt == 2:
                x = (x + b) & 0xFF
            elif filt == 3:
                x = (x + ((a + b) >> 1)) & 0xFF
            elif filt == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pred = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                x = (x + pred) & 0xFF
            line[i] = x
        out[y * width * 4:(y + 1) * width * 4] = line
        prev = line
    return width, height, bytes(out)


def read_scenes(path):
    # The table of the scenes: the mode of the draw of every movie and the
    # real size of the picture of every bitmap of the game.
    #
    # The table is made by the tool tools/graphics/wsa_backgrounds.py: it
    # reads the listings of the scripts of the game and tells, for every
    # animation that is played, the background of the scene it is played
    # over and the place of the animation on the screen.
    #
    # The flags of the draw of the script say how the movie is drawn: the
    # movie that is drawn into the page of the indices is a movie whose
    # deltas are laid over the picture of the page, and the pack holds the
    # deltas of its frames.
    page_of = {}
    sizes = {}
    composites = set()
    if not path or not os.path.exists(path):
        return page_of, sizes, composites
    with open(path) as handle:
        header = handle.readline().rstrip("\n").split("\t")
        index = dict((name, number) for number, name in enumerate(header))
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header):
                continue

            def value(name, default=""):
                number = index.get(name)
                if number is None or number >= len(row):
                    return default
                return row[number]

            member = value("member").upper()
            background = value("background").upper()
            if member and value("page") == "True":
                page_of[member] = True
            if background:
                composites.add(member)
                x = int(value("bg_src_x", "0") or 0) + int(value("bg_w", "0") or 0)
                y = int(value("bg_src_y", "0") or 0) + int(value("bg_h", "0") or 0)
                size = sizes.get(background, (0, 0))
                sizes[background] = (max(size[0], x), max(size[1], y))
    return page_of, sizes, composites


def background_bytes(block, paks, copies_of):
    """The bytes of the background of a movie of the first kind.

    The background is the copy of the CPS of the same name that the
    container of the movie holds; the copy of another container is the
    fallback (the builder, tools/graphics/build_pack_colours.py).
    """
    name = block.get("cps")
    if not name:
        return None
    for other_pak, other_raw in copies_of.get(name.upper(), []):
        if other_pak in paks:
            return other_raw
    for other_pak, other_raw in copies_of.get(name.upper(), []):
        return other_raw
    return None


def expected_frames(name, raw, block, kinds, copies_of, paks,
                    page_of=None, sizes=None):
    """The frames the pack holds for this member, and the kind of each.

    The frames are the frames of the builder: the pictures of the member
    of its own size, the deltas of the member that is drawn into the page,
    or the whole frames of the screen of the movie that is drawn over the
    background of the full screen.
    """
    if name.endswith('.CPS'):
        bitmap = decode_bitmap(raw)
        if bitmap is None:
            return None
        # The picture of a bitmap of the game is the picture of the file: it
        # is not the size of the page of the screen, and the pack holds it
        # in its real size.
        width, height, plane = bitmap
        w, h = picture_size(name, plane, width, height, sizes or {})
        return [(SCREEN, w, h, crop_plane(plane, width, height, w, h))]

    if looks_like_wsa(raw):
        member = WsaMember(raw)
        block = block or {}
        if kinds.get(name) == 1 and block.get("cps"):
            background = background_bytes(block, paks, copies_of)
            bitmap = decode_bitmap(background) if background else None
            if bitmap is None:
                return None
            place_x, place_y = place_of(block, member.x_add, member.y_add)
            planes = composite_planes(member, bitmap[2], place_x, place_y)
            return [(SCREEN, SCREEN_W, SCREEN_H, plane.tobytes())
                    for plane in planes]
        # A page member that carries its own first frame holds the whole
        # frames of the reconstruction in the pack (the builder flips it),
        # and the deltas belong to the members that carry none.
        if (block.get("page") or is_page_member(name, page_of)) and not member.first_frame:
            decoded = member.decode_deltas(with_mask=True)
            return [(DELTA, member.width, member.height, picture, mask)
                    for picture, mask in decoded]
        pictures = member.decode()
        return [(PICTURE, member.width, member.height, pictures[f])
                for f in range(min(member.num_frames, len(pictures)))]

    container, _is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if frames is None:
        return None
    out = []
    for frame in frames:
        if frame is None:
            continue
        pixels = apply_color_table(frame['pixels'], frame['color_table'])
        out.append((PICTURE, frame['width'], frame['height'], pixels))
    return out


def directory_of(name, pak, number):
    """The directory of the pack that holds the copy of the member."""
    kind = 'CPS' if name.endswith('.CPS') else ('WSA' if name.endswith('.WSA') else 'SHP')
    if number == 0:
        return os.path.join(kind, name)
    return os.path.join(kind, name, pak.replace('/', '_'))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--pak-dir', required=True,
                        help="the directory of the PAK files of the game")
    parser.add_argument('--extra-pak-dir', action='append', default=[],
                        help="the layer of the language (the PAK files of it)")
    parser.add_argument('--tim', required=True,
                        help="the data of the cinematics (port/data/tim.json)")
    parser.add_argument('--pack', required=True, help="the pack of the colours")
    parser.add_argument('--palettes', required=True,
                        help="the table of the palettes of the pack")
    parser.add_argument('--keys')
    parser.add_argument('--palette-dir')
    parser.add_argument('--backgrounds',
                        help="the table of the scenes: the animations that "
                             "the scripts of the game play over a background")
    parser.add_argument('--monsters', default='docs/port/census/monsters.tsv',
                        help="the table of the monsters of the game")
    args = parser.parse_args(argv)

    # The monsters of the game: the pack holds the whole sprite of every
    # subclass of a monster and not the frames of the monster of 1994, so
    # the comparison against the frames of the game does not hold for them.
    # The gate of the whole sprites (tools/graphics/check_monster_sprites.py)
    # measures the pictures of the monsters.
    monster_members = read_monsters(args.monsters)

    index = build_index(args.pak_dir)
    layer_prefixes = []
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + '/')

    # The members of the corpus, in the order the engine opens the
    # containers: the copy of the member that the engine reads is the copy
    # of the container that is open (the builder).
    copies_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index['pak_files'][pak]
        path = info.get('path') or os.path.join(args.pak_dir, pak)
        with open(path, 'rb') as handle:
            for entry in info['entries']:
                name = entry['name'].upper()
                if not (name.endswith('.SHP') or name.endswith('.WSA')
                        or name.endswith('.CPS')):
                    continue
                handle.seek(entry['offset'])
                copies_of.setdefault(name, []).append((pak, handle.read(entry['size'])))

    corpus = set(copies_of.keys())
    blocks = load_blocks(args.tim)
    kinds = kinds_of(args.tim, corpus)

    # The mode of the draw of the movies of the scripts of the game and the
    # real size of the pictures of the game.
    page_of, sizes, composites = read_scenes(args.backgrounds)

    with open(args.palettes) as handle:
        table = json.load(handle)
    palettes = table['palettes']
    members = table['members']

    problems = 0
    checked = 0
    skipped_composites = 0
    skipped_monsters = 0
    for name in sorted(copies_of.keys()):
        if name.upper() in monster_members:
            # The whole sprites of the monsters: the pack holds the picture
            # of every subclass of the monster (the monster and the
            # equipment of its slots) and not the frames of the monster of
            # 1994, so the comparison against the frames of the game does
            # not hold here.  The gate of the whole sprites
            # (tools/graphics/check_monster_sprites.py) measures them.
            skipped_monsters += 1
            continue
        if name.upper() in composites:
            # The pack holds the composite of the scene for this movie (the
            # background with the movie over it), not the frames of the movie:
            # the gate of the composites (check_scene_composites.py) measures
            # those, and the comparison against the frames of the movie alone
            # does not hold here (the size and the picture are those of the
            # scene, not those of the movie).
            skipped_composites += 1
            continue
        block = blocks.get(name)
        groups = []
        for pak, raw in copies_of[name]:
            digest = sha256_bytes(raw)
            for group in groups:
                if group['digest'] == digest:
                    group['paks'].append(pak)
                    break
            else:
                groups.append({'digest': digest, 'paks': [pak], 'raw': raw})

        for number, group in enumerate(groups):
            pak = group['paks'][0]
            raw = group['raw']
            key = members.get('%s@%s' % (name, pak)) or members.get(name)
            if key is None:
                print('PROBLEM %s: the member has no palette in the table' % name)
                problems += 1
                continue
            palette = base64.b64decode(palettes[key])
            first = {}
            for i in range(256):
                color = (palette[i * 3], palette[i * 3 + 1], palette[i * 3 + 2])
                if color not in first:
                    first[color] = i

            frames = expected_frames(name, raw, block, kinds, copies_of,
                                     group['paks'], page_of, sizes)
            if frames is None:
                print('PROBLEM %s: the member does not decode' % name)
                problems += 1
                continue

            directory = os.path.join(args.pack, directory_of(name, pak, number))
            if not os.path.isdir(directory):
                print('PROBLEM %s: the directory %s of the copy is missing' %
                      (name, directory))
                problems += 1
                continue
            have = sorted(f for f in os.listdir(directory)
                          if f.startswith('frame_') and f.endswith('.png'))
            if len(have) != len(frames):
                print('PROBLEM %s: the copy holds %d pictures, the member has %d frames' %
                      (name, len(have), len(frames)))
                problems += 1

            for frame_no, frame in enumerate(frames):
                mode, width, height, pixels = frame[0], frame[1], frame[2], frame[3]
                mask = frame[4] if mode == DELTA else None
                path = os.path.join(directory, 'frame_%03d.png' % frame_no)
                if not os.path.exists(path):
                    print('PROBLEM %s frame %d: the picture is missing' % (name, frame_no))
                    problems += 1
                    continue
                pw, ph, rgba = read_png_rgba(path)
                if pw != width or ph != height:
                    print('PROBLEM %s frame %d: the size of the picture is not the size of the frame' %
                          (name, frame_no))
                    problems += 1
                    continue

                bad_transparent = 0
                bad_color = 0
                bad_first = 0
                for i in range(width * height):
                    idx = pixels[i]
                    alpha = rgba[i * 4 + 3]
                    color = (rgba[i * 4], rgba[i * 4 + 1], rgba[i * 4 + 2])
                    if mode == SCREEN:
                        # every pixel of the picture of the screen is written
                        if alpha != 255:
                            bad_transparent += 1
                            continue
                    elif mode == DELTA:
                        # the pixels the program of the frame does not
                        # write are transparent in the picture of the pack
                        if mask[i]:
                            if alpha != 255:
                                bad_transparent += 1
                                continue
                        else:
                            if alpha == 255:
                                bad_transparent += 1
                            continue
                    else:
                        # the index 0 of the figure is transparent
                        if alpha != 255:
                            if idx != 0:
                                bad_transparent += 1
                            continue
                        if idx == 0:
                            bad_transparent += 1
                            continue
                    if palette[idx * 3:idx * 3 + 3] != bytes(color):
                        bad_color += 1
                        continue
                    if first[color] != idx:
                        bad_first += 1

                checked += 1
                if bad_transparent or bad_color or bad_first:
                    print('PROBLEM %s frame %d: %d transparent, %d colour, %d first' %
                          (name, frame_no, bad_transparent, bad_color, bad_first))
                    problems += 1

    print('checked %d pictures of the pack, %d problems' % (checked, problems))
    print('the scene composites left to the gate of the composites: %d' % skipped_composites)
    print('the whole sprites of the monsters left to the gate of the monsters: %d' % skipped_monsters)
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
