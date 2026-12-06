#!/usr/bin/env python3
"""Compare the extracted SHP PNG files with the pixels the port draws.

The port draws a shape in ``Screen::drawShape``
(lolcore/game/graphics/screen.cpp). This tool re-implements that drawing path
as it is written in the port and compares the result with the PNG files that
``extract_graphics.py`` wrote. Every step of the comparison cites the line of
the port it mirrors:

  * the shape header          lolcore/game/graphics/screen.cpp:1823-1846
    (flags, height, width, frameSize; the colour table at screen.cpp:1848-1854)
  * the LCW decompression     lolcore/game/graphics/screen.cpp:1856-1859
    (Screen::decodeFrame4, screen.cpp:2502)
  * the line decoding         lolcore/game/graphics/screen.cpp:2113
    (Screen::drawShapeProcessLineNoScaleUpwind)
  * the colour table          lolcore/game/graphics/screen.cpp:2338
    (drawShapePlotType20: cmd = _dsColorTable[cmd])
  * the transparency          the palette index 0 is not drawn

Usage:
    python3 tools/graphics/compare_with_port.py <dir-with-PAKs> <graphics-dir>
        [--count 20] [--member MEMBER] [--verbose]
"""

import argparse
import hashlib
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4  # noqa: E402
from shp_renderer import strip_cps_container  # noqa: E402


def decode_shape_lines_port(data, width, height):
    """Screen::drawShapeProcessLineNoScaleUpwind (screen.cpp:2113)."""
    pixels = bytearray(width * height)
    sp = 0
    for y in range(height):
        cnt = width
        while cnt > 0 and sp < len(data):
            c = data[sp]
            sp += 1
            if c:
                pixels[y * width + (width - cnt)] = c
                cnt -= 1
            else:
                if sp >= len(data):
                    break
                n = data[sp]
                sp += 1
                cnt -= n
    return bytes(pixels)


def draw_shape_port(shape_data, palette):
    """Screen::drawShape (screen.cpp:1823) for one shape, without scaling.

    shape_data points at the shape itself (the port skips the two bytes of the
    alt shape header before it, screen.cpp:1806).
    """
    src = shape_data
    flags = struct.unpack_from("<H", src, 0)[0]
    height = src[2]
    width = struct.unpack_from("<H", src, 3)[0]
    src = src[5:]
    src = src[3:]
    frame_size = struct.unpack_from("<H", src, 0)[0]
    src = src[2:]

    color_table = None
    if flags & 0x01:
        if flags & 0x04:
            count = src[0]
            color_table = src[1:1 + count]
            src = src[1 + count:]
        else:
            color_table = src[:16]
            src = src[16:]

    payload = src
    if not (flags & 0x02):
        line_data = decode_frame4(payload, frame_size)
    else:
        line_data = payload

    pixels = decode_shape_lines_port(line_data, width, height)
    if color_table:
        mapped = bytearray(len(pixels))
        for i, value in enumerate(pixels):
            mapped[i] = color_table[value] if value < len(color_table) else value
        pixels = bytes(mapped)

    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = pixels[i]
        if idx == 0:
            continue
        r, g, b = palette[idx] if idx < len(palette) else (255, 0, 255)
        o = i * 4
        rgba[o] = r
        rgba[o + 1] = g
        rgba[o + 2] = b
        rgba[o + 3] = 255
    return width, height, bytes(rgba)


def read_png_rgba(path):
    """Read a PNG into (width, height, rgba bytes) without PIL."""
    import zlib

    with open(path, "rb") as f:
        data = f.read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a PNG: %s" % path)
    pos = 8
    width = height = None
    idat = b""
    while pos + 8 <= len(data):
        length = struct.unpack_from(">I", data, pos)[0]
        tag = data[pos + 4:pos + 8]
        payload = data[pos + 8:pos + 8 + length]
        if tag == b"IHDR":
            width, height, depth, color = struct.unpack_from(">IIBB", payload, 0)
            if depth != 8 or color != 6:
                raise ValueError("expected an 8 bit RGBA PNG, got depth=%d color=%d"
                                 % (depth, color))
        elif tag == b"IDAT":
            idat += payload
        elif tag == b"IEND":
            break
        pos += 12 + length
    raw = zlib.decompress(idat)
    rgba = bytearray(width * height * 4)
    prev = bytearray(width * 4)
    pos = 0
    for y in range(height):
        filter_type = raw[pos]
        pos += 1
        line = bytearray(raw[pos:pos + width * 4])
        pos += width * 4
        for x in range(len(line)):
            a = line[x - 4] if x >= 4 else 0
            b = prev[x]
            c = prev[x - 4] if x >= 4 else 0
            if filter_type == 0:
                pass
            elif filter_type == 1:
                line[x] = (line[x] + a) & 0xFF
            elif filter_type == 2:
                line[x] = (line[x] + b) & 0xFF
            elif filter_type == 3:
                line[x] = (line[x] + (a + b) // 2) & 0xFF
            elif filter_type == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[x] = (line[x] + pr) & 0xFF
            else:
                raise ValueError("unknown PNG filter %d" % filter_type)
        rgba[y * width * 4:(y + 1) * width * 4] = line
        prev = line
    return width, height, bytes(rgba)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Compare the extracted SHP PNG files with the pixels the port draws")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("graphics_dir", help="the directory with the extracted PNG files")
    parser.add_argument("--count", type=int, default=20,
                        help="how many members to compare (default: 20)")
    parser.add_argument("--member", default=None,
                        help="compare only this member")
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args(argv)

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from pak_indexer import build_index
    from shp_renderer import load_palette

    if args.member:
        pak_dir = args.pak_dir
        index = build_index(pak_dir)
        palette, _pak, _member = load_palette(index, pak_dir)
        if palette is None:
            print("ERROR: no palette", file=sys.stderr)
            return 2

        members = []
        for pak in sorted(index["pak_files"]):
            pak_path = os.path.join(pak_dir, pak)
            if not os.path.exists(pak_path):
                continue
            with open(pak_path, "rb") as f:
                for entry in index["pak_files"][pak]["entries"]:
                    if entry["name"].upper() == args.member.upper():
                        f.seek(entry["offset"])
                        members.append((pak, entry, f.read(entry["size"])))
    else:
        pak_dir = args.pak_dir
        index = build_index(pak_dir)
        palette, _pak, _member = load_palette(index, pak_dir)
        if palette is None:
            print("ERROR: no palette", file=sys.stderr)
            return 2
        members = []
        for pak in sorted(index["pak_files"]):
            pak_path = os.path.join(pak_dir, pak)
            if not os.path.exists(pak_path):
                continue
            with open(pak_path, "rb") as f:
                for entry in index["pak_files"][pak]["entries"]:
                    if not entry["name"].upper().endswith(".SHP"):
                        continue
                    f.seek(entry["offset"])
                    members.append((pak, entry, f.read(entry["size"])))

    compared = 0
    matched = 0
    mismatched = []
    for pak, entry, raw in members:
        if compared >= args.count:
            break
        container, _is_cps = strip_cps_container(raw)
        if container is None or len(container) < 6:
            continue
        count = struct.unpack_from("<H", container, 0)[0]
        if count == 0 or count > 100000:
            continue

        member_dir = os.path.join(args.graphics_dir, "SHP", entry["name"])
        if not os.path.isdir(member_dir):
            continue

        # pick a frame that the port can draw (a shape with a header)
        picked = None
        for i in range(count):
            off = 2 + i * 4
            if off + 4 > len(container):
                break
            start = struct.unpack_from("<I", container, off)[0]
            if start + 12 > len(container):
                continue
            png_path = os.path.join(member_dir, "frame_%03d.png" % i)
            if not os.path.exists(png_path):
                continue
            picked = (i, start, png_path)
            break
        if picked is None:
            continue

        frame_index, start, png_path = picked
        shape_data = container[start + 2:]   # the port skips the alt prefix
        try:
            width, height, rgba = draw_shape_port(shape_data, palette)
        except Exception as exc:  # pragma: no cover - defensive
            mismatched.append((entry["name"], frame_index, "port draw failed: %s" % exc))
            compared += 1
            continue

        pwidth, pheight, prgba = read_png_rgba(png_path)
        compared += 1
        if (pwidth, pheight) != (width, height):
            mismatched.append((entry["name"], frame_index,
                               "size %dx%d != the port's %dx%d" % (pwidth, pheight, width, height)))
            continue
        if prgba != rgba:
            diff = sum(1 for i in range(0, len(rgba), 4)
                       if prgba[i:i + 4] != rgba[i:i + 4])
            mismatched.append((entry["name"], frame_index, "%d pixels differ" % diff))
            continue
        matched += 1
        if args.verbose:
            print("OK   %-16s frame %-4d %dx%d  %s"
                  % (entry["name"], frame_index, width, height,
                     hashlib.sha256(prgba).hexdigest()[:16]))

    print("compared: %d, identical: %d, different: %d"
          % (compared, matched, len(mismatched)))
    for name, frame, reason in mismatched:
        print("  DIFFERENT %s frame %d: %s" % (name, frame, reason))
    return 0 if compared > 0 and not mismatched else 1


if __name__ == "__main__":
    sys.exit(main())
