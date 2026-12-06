#!/usr/bin/env python3
"""Check the palettes of the pack against the pictures of the pack.

The runtime turns the colour of a pixel of a picture of the pack back into
the index of the palette the picture was baked with, and the index is the
first entry of that palette that has the colour.  A picture whose colour is
the colour of an earlier entry is turned into the wrong index, and the
figure is drawn with the colour of another entry of the palette of the
screen: the artefact of a black frame around a figure.

This tool checks every pixel of every picture of the pack:

  * the transparent pixel of a picture is the pixel of the index 0 of the
    figure of 1994, and the opaque pixel is every other one;
  * the colour of the opaque pixel is the colour of the entry of the
    palette of the member that the figure uses, and
  * that entry is the FIRST entry of the palette that has the colour.

Usage:
    python3 tools/graphics/check_pack_palettes.py --pak-dir game/_iso/DATA \\
        --keys docs/port/census/palette-keys.tsv \\
        --palette-dir docs/port/census/palettes --pack game/graphics/png \\
        --palettes port/data/pack-palettes.json
"""

import argparse
import base64
import json
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4  # noqa: E402
from pak_indexer import build_index, merge_layer  # noqa: E402
from shp_renderer import apply_color_table, parse_shp, strip_cps_container  # noqa: E402
from wsa_port import WsaMember, looks_like_wsa  # noqa: E402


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


def decode_member(name, raw):
    """The frames of the member: the indices of 1994 (the colour table of
    the shape is applied, the way the plot of the shape of 1994 does)."""
    if name.endswith('.CPS'):
        return None
    if looks_like_wsa(raw):
        member = WsaMember(raw)
        pictures = member.decode()
        return [(member.width, member.height, pictures[f])
                for f in range(min(member.num_frames, len(pictures)))]
    container, _is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if frames is None:
        return None
    out = []
    for frame in frames:
        if frame is None:
            out.append(None)
            continue
        pixels = apply_color_table(frame['pixels'], frame['color_table'])
        out.append((frame['width'], frame['height'], pixels))
    return out


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--pak-dir', required=True)
    parser.add_argument('--keys')
    parser.add_argument('--palette-dir')
    parser.add_argument('--pack', required=True)
    parser.add_argument('--palettes', required=True)
    parser.add_argument('--extra-pak-dir', action='append', default=[])
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir)
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)

    with open(args.palettes) as handle:
        table = json.load(handle)
    palettes = table['palettes']
    members = table['members']

    # the members of the PAK corpus
    raw_of = {}
    for pak, info in index['pak_files'].items():
        for entry in info['entries']:
            name = entry['name'].upper()
            if not name.endswith('.SHP') and not name.endswith('.WSA'):
                continue
            if name in raw_of:
                continue
            path = entry.get('path') or os.path.join(args.pak_dir, pak)
            with open(path, 'rb') as handle:
                handle.seek(entry['offset'])
                raw_of[name] = handle.read(entry['size'])

    problems = 0
    checked = 0
    for name in sorted(raw_of.keys()):
        key = members.get(name)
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
        frames = decode_member(name, raw_of[name])
        if frames is None:
            print('PROBLEM %s: the member does not decode' % name)
            problems += 1
            continue
        for frame_no, frame in enumerate(frames):
            if frame is None:
                continue
            width, height, pixels = frame
            path = os.path.join(args.pack, 'SHP' if name.endswith('.SHP') else 'WSA',
                               name, 'frame_%03d.png' % frame_no)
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
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())