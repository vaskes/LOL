#!/usr/bin/env python3
"""Re-bake the frames of the PNG pack under the palette of the scene.

The pack of W8 bakes every frame of every member with one palette: the
palette of the title screen (STARTUP.PAK/TITLE.CPS, see the column
``palette_source`` of the manifest).  The game does not use that palette
outside the title screen: the screen palette (slot 0) is replaced by the
palette of the scene that is on the screen, and the WSA members that carry
their own palette use it.

This tool re-bakes a frame under a palette that was measured at run time:

    RGB = the colour of the palette entry the frame's pixel index names
    A   = the transparency mask of the figure (index 0 is transparent)

The palette is given as the 768 byte dump of the host palette (the colours
the game handed over to the host, already in the 8 bit form the host uses:
``Screen::setScreenPalette`` expands the 6 bit palette of the game with
``(v * 0xFF) / 0x3F``, screen.cpp:985).

Usage:
    python3 tools/graphics/rebake_scene_palette.py --pak-dir game/_iso/DATA \\
        --palette <768 byte dump> --palette-key <key> \\
        --member MEMBER:FRAME[:X:Y] ... --out <dir>

The manifest of the run is written to <out>/manifest.tsv.
"""

import argparse
import hashlib
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4  # noqa: E402
from pak_indexer import build_index  # noqa: E402
from shp_renderer import (  # noqa: E402
    apply_color_table,
    parse_shp,
    strip_cps_container,
)
from wsa_all_frames_extract import extract_all_frames  # noqa: E402

TOOL_NAME = "tools/graphics/rebake_scene_palette.py"


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def png_bytes(width, height, rgba):
    """Encode an RGBA buffer as a PNG (color type 6, 8 bit)."""
    import zlib

    raw = bytearray()
    for y in range(height):
        raw.append(0)
        raw += rgba[y * width * 4:(y + 1) * width * 4]

    def chunk(tag, payload):
        return (struct.pack(">I", len(payload)) + tag + payload
                + struct.pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def read_palette(path):
    """Read a 768 byte host palette dump into a list of 256 (r, g, b)."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        raise ValueError("%s: %d bytes, expected 768" % (path, len(data)))
    return [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


def frame_rgba(pixels, width, height, palette):
    """RGB of every pixel under the palette, A = the mask of the figure."""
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
    return bytes(rgba)


def decode_member(raw, palette):
    """Decode one member into a list of (width, height, rgba).

    An SHP member is a shape container, a WSA member an animation; both are
    decoded with the code of the port (the shape reader of
    tools/graphics/shp_renderer.py, the animation reader of
    tools/graphics/wsa_all_frames_extract.py).
    """
    upper_name = None
    if raw[:2] == b"WS" or raw[:2] == b"\x00\x00":
        pass
    # the WSA header is tried first: its first field is the number of frames
    result = extract_all_frames(raw, palette)
    if result is not None:
        header, frames, wsa_palette = result
        out = []
        for frame in frames:
            out.append((header["width"], header["height"],
                        frame_rgba(frame, header["width"], header["height"], palette)))
        return out, "WSA", header
    container, _is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if frames is None:
        return None, None, None
    out = []
    for frame in frames:
        if frame is None:
            out.append(None)
            continue
        pixels = apply_color_table(frame["pixels"], frame["color_table"])
        out.append((frame["width"], frame["height"],
                    frame_rgba(pixels, frame["width"], frame["height"], palette)))
    return out, "SHP", None


def member_bytes(index, pak_dir, name):
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            if entry["name"].upper() == name.upper():
                path = os.path.join(pak_dir, pak)
                if not os.path.exists(path):
                    continue
                with open(path, "rb") as handle:
                    handle.seek(entry["offset"])
                    return pak, entry, handle.read(entry["size"])
    return None, None, None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--palette", required=True,
                        help="the 768 byte dump of the host palette")
    parser.add_argument("--palette-key", required=True,
                        help="the key of the palette in the manifest")
    parser.add_argument("--palette-source", default=None,
                        help="where the palette comes from (a file of the game)")
    parser.add_argument("--scene", default=None, help="the name of the scene")
    parser.add_argument("--member", action="append", required=True,
                        help="MEMBER:FRAME[:X:Y] (the position is optional)")
    parser.add_argument("--out", required=True)
    parser.add_argument("--index", default=None)
    args = parser.parse_args(argv)

    palette_bytes = open(args.palette, "rb").read()
    palette = read_palette(args.palette)
    palette_sha = sha256_bytes(palette_bytes)
    source = args.palette_source or os.path.basename(args.palette)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))

    os.makedirs(args.out, exist_ok=True)
    rows = []
    for spec in args.member:
        parts = spec.split(":")
        name = parts[0]
        frame_no = int(parts[1])
        x = int(parts[2]) if len(parts) > 2 and parts[2] else ""
        y = int(parts[3]) if len(parts) > 3 and parts[3] else ""

        pak, entry, raw = member_bytes(index, args.pak_dir, name)
        if raw is None:
            print("ERROR: %s not found in the PAK corpus" % name, file=sys.stderr)
            return 2
        frames, kind, _header = decode_member(raw, palette)
        if frames is None:
            print("ERROR: %s does not decode" % name, file=sys.stderr)
            return 2
        if frame_no >= len(frames) or frames[frame_no] is None:
            print("ERROR: %s has no frame %d" % (name, frame_no), file=sys.stderr)
            return 2
        width, height, rgba = frames[frame_no]

        rel = os.path.join(kind, name, "frame_%03d.png" % frame_no)
        path = os.path.join(args.out, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        data = png_bytes(width, height, rgba)
        with open(path, "wb") as handle:
            handle.write(data)

        rows.append([
            pak, name, str(frame_no), rel, str(width), str(height),
            sha256_bytes(data), args.palette_key, palette_sha, source,
            args.scene or "", str(x), str(y), TOOL_NAME,
        ])
        print("%-18s frame %3d  %3dx%-3d  %s  -> %s" %
              (name, frame_no, width, height, args.palette_key, rel))

    header = ["pak", "member", "frame", "png", "width", "height", "sha256_png",
              "palette_key", "sha256_palette", "palette_source", "scene",
              "x", "y", "tool"]
    manifest = os.path.join(args.out, "manifest.tsv")
    with open(manifest, "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")
    print("manifest: %s (%d rows)" % (manifest, len(rows)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
