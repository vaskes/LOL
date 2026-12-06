#!/usr/bin/env python3
"""Check the extracted graphics against the manifest.

For every row of the manifest (one row per PNG) this checks that

  * the PNG exists and its size is the width/height of the shape header;
  * the sha256 of the PNG is the sha256 of the manifest;
  * the PNG is an 8 bit RGBA picture;
  * the palette index 0 is transparent and every other pixel is opaque
    (the picture is rebuilt from the member and compared with the PNG).

Usage:
    python3 tools/graphics/check_graphics.py <dir-with-PAKs> <graphics-dir>
"""

import argparse
import hashlib
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from compare_with_port import read_png_rgba  # noqa: E402
from decode_frame4 import decode_frame4  # noqa: E402
from pak_indexer import build_index  # noqa: E402
from shp_renderer import (  # noqa: E402
    decode_shape_lines,
    load_palette,
    parse_shp,
    strip_cps_container,
)
from wsa_all_frames_extract import extract_all_frames  # noqa: E402


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def png_color_type(path):
    with open(path, "rb") as f:
        head = f.read(26)
    if head[:8] != b"\x89PNG\r\n\x1a\n" or head[12:16] != b"IHDR":
        return None
    return head[25]


def shp_frame_rgba(container, index, palette):
    """Rebuild one SHP frame as RGBA, the way the port draws it."""
    count = struct.unpack_from("<H", container, 0)[0]
    if index >= count:
        return None
    off = 2 + index * 4
    if off + 4 > len(container):
        return None
    start = struct.unpack_from("<I", container, off)[0]
    if start + 12 > len(container):
        return None
    shape = container[start + 2:]
    flags = struct.unpack_from("<H", shape, 0)[0]
    height = shape[2]
    width = struct.unpack_from("<H", shape, 3)[0]
    frame_size = struct.unpack_from("<H", shape, 8)[0]
    data_offset = 10
    color_table = None
    if flags & 0x01:
        if flags & 0x04:
            count_t = shape[data_offset]
            color_table = shape[data_offset + 1:data_offset + 1 + count_t]
            data_offset += 1 + count_t
        else:
            color_table = shape[data_offset:data_offset + 16]
            data_offset += 16
    payload = shape[data_offset:]
    line_data = payload if (flags & 0x02) else decode_frame4(payload, frame_size)
    pixels = decode_shape_lines(line_data, width, height)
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


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Check the extracted graphics against the manifest")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("graphics_dir", help="the directory with the extracted PNG files")
    parser.add_argument("--manifest", default=None,
                        help="the manifest TSV (default: <graphics-dir>/manifest.tsv)")
    args = parser.parse_args(argv)

    manifest_path = args.manifest or os.path.join(args.graphics_dir, "manifest.tsv")
    with open(manifest_path) as f:
        rows = [line.rstrip("\n").split("\t") for line in f if line.strip()]
    header, rows = rows[0], rows[1:]
    col = {name: i for i, name in enumerate(header)}

    index = build_index(args.pak_dir)
    palette, _pak, _member = load_palette(index, args.pak_dir)
    if palette is None:
        print("ERROR: no palette", file=sys.stderr)
        return 2

    members = {}
    for pak in sorted(index["pak_files"]):
        pak_path = os.path.join(args.pak_dir, pak)
        if not os.path.exists(pak_path):
            continue
        with open(pak_path, "rb") as f:
            for entry in index["pak_files"][pak]["entries"]:
                members[(pak, entry["name"])] = (pak_path, entry)

    failures = []
    checked = 0
    rebuilt = 0
    shp_cache = {}
    wsa_cache = {}

    for row in rows:
        pak = row[col["pak"]]
        member = row[col["member"]]
        frame = int(row[col["frame"]])
        png_path = os.path.join(args.graphics_dir, row[col["png"]])
        width = int(row[col["width"]])
        height = int(row[col["height"]])
        checked += 1

        if not os.path.exists(png_path):
            failures.append("%s frame %d: the PNG is missing" % (member, frame))
            continue
        if sha256_file(png_path) != row[col["sha256_png"]]:
            failures.append("%s frame %d: the sha256 does not match the manifest"
                            % (member, frame))
            continue
        if png_color_type(png_path) != 6:
            failures.append("%s frame %d: the PNG is not an 8 bit RGBA picture"
                            % (member, frame))
            continue
        pw, ph, prgba = read_png_rgba(png_path)
        if (pw, ph) != (width, height):
            failures.append("%s frame %d: the PNG is %dx%d, the header says %dx%d"
                            % (member, frame, pw, ph, width, height))
            continue

        key = (pak, member)
        if member.upper().endswith(".SHP"):
            if key not in shp_cache:
                pak_path, entry = members[key]
                with open(pak_path, "rb") as f:
                    f.seek(entry["offset"])
                    raw = f.read(entry["size"])
                container, _is_cps = strip_cps_container(raw)
                shp_cache[key] = container
            container = shp_cache[key]
            built = shp_frame_rgba(container, frame, palette)
            if built is None:
                failures.append("%s frame %d: the shape cannot be rebuilt"
                                % (member, frame))
                continue
            bw, bh, brgba = built
        else:
            if key not in wsa_cache:
                pak_path, entry = members[key]
                with open(pak_path, "rb") as f:
                    f.seek(entry["offset"])
                    raw = f.read(entry["size"])
                wsa_cache[key] = extract_all_frames(raw, palette)
            result = wsa_cache[key]
            if result is None or frame >= len(result[1]):
                failures.append("%s frame %d: the frame cannot be rebuilt"
                                % (member, frame))
                continue
            header_wsa, frames, wsa_palette = result
            from wsa_all_frames_extract import frame_to_rgba
            brgba = frame_to_rgba(frames[frame], header_wsa["width"],
                                  header_wsa["height"], wsa_palette)
            bw, bh = header_wsa["width"], header_wsa["height"]

        if (bw, bh) != (width, height):
            failures.append("%s frame %d: the rebuilt picture is %dx%d, the manifest says %dx%d"
                            % (member, frame, bw, bh, width, height))
            continue
        if brgba != prgba:
            diff = sum(1 for i in range(0, len(brgba), 4)
                       if brgba[i:i + 4] != prgba[i:i + 4])
            failures.append("%s frame %d: %d pixels differ from the member"
                            % (member, frame, diff))
            continue
        rebuilt += 1

    print("manifest rows: %d, checked: %d, rebuilt and identical: %d, failures: %d"
          % (len(rows), checked, rebuilt, len(failures)))
    for line in failures[:20]:
        print("  %s" % line)
    return 0 if not failures else 1


if __name__ == "__main__":
    sys.exit(main())
