#!/usr/bin/env python3
"""Re-bake the frames of the pack under the palette of a scene and compare
them with the screen of the old port.

The pack of W8 bakes every frame with one palette: the palette of the title
screen (the column `palette_source` of the manifest of the pack names
`STARTUP.PAK/TITLE.CPS` for 7450 of the 7972 rows).  The game does not use
that palette outside the title screen.

This tool

  1. renders the frame of the member under the palette of the scene (the
     768 byte dump of the host palette, the colours the game handed over to
     the host: `Screen::setScreenPalette` expands the 6 bit palette of the
     game with `(v * 0xFF) / 0x3F`, screen.cpp:985),
  2. writes it as a PNG of the color type 6 (RGBA8): the RGB is the colour
     of the palette, the A is the transparency mask of the figure (the index
     0 is transparent, every other index is opaque),
  3. compares the result with the screen of the old port: the pixels of the
     sprite are taken from the screenshot, the rest of the screen is the
     background of the scene, and the difference is the number of the pixels
     that differ.

The frames to bake are the ones that `locate_on_shot.py` found on the
screenshot, with the position where they are.

Usage:
    python3 tools/graphics/compare_rebaked_with_port.py --pak-dir DIR \\
        --shot FILE --palette DUMP --palette-key KEY --located FILE \\
        --out DIR [--manifest FILE]
"""

import argparse
import hashlib
import json
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from locate_on_shot import member_frames, read_palette  # noqa: E402
from pak_indexer import build_index  # noqa: E402

TOOL = "tools/graphics/compare_rebaked_with_port.py"


def png_bytes(width, height, rgba):
    """Encode an RGBA buffer as a PNG (color type 6, 8 bit)."""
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
    parser.add_argument("--shot", required=True)
    parser.add_argument("--palette", required=True)
    parser.add_argument("--palette-key", required=True)
    parser.add_argument("--located", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--manifest", default=None)
    parser.add_argument("--scene", default=None)
    args = parser.parse_args(argv)

    import numpy as np
    from PIL import Image

    palette_bytes = open(args.palette, "rb").read()
    palette = read_palette(args.palette)
    palette_sha = hashlib.sha256(palette_bytes).hexdigest()

    screen = np.array(Image.open(args.shot).convert("RGB"))
    located = json.load(open(args.located))
    index = build_index(args.pak_dir)

    os.makedirs(args.out, exist_ok=True)
    rows = []
    total_diff = 0
    total_pixels = 0
    for item in located:
        name = item["member"]
        frame_no = item["frame"]
        pak, entry, raw = member_bytes(index, args.pak_dir, name)
        if raw is None:
            print("ERROR: %s not found" % name, file=sys.stderr)
            return 2
        frames, kind = member_frames(raw, palette)
        if frames is None or frame_no >= len(frames) or frames[frame_no] is None:
            print("ERROR: %s has no frame %d" % (name, frame_no), file=sys.stderr)
            return 2
        width, height, pixels, pal = frames[frame_no]

        rgba = bytearray(width * height * 4)
        for i in range(width * height):
            idx = pixels[i]
            if idx == 0:
                continue
            r, g, b = pal[idx] if idx < len(pal) else (255, 0, 255)
            o = i * 4
            rgba[o] = r
            rgba[o + 1] = g
            rgba[o + 2] = b
            rgba[o + 3] = 255
        rgba = bytes(rgba)

        rel = os.path.join(kind, name, "frame_%03d.png" % frame_no)
        path = os.path.join(args.out, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        png = png_bytes(width, height, rgba)
        with open(path, "wb") as handle:
            handle.write(png)

        # the comparison: the sprite is laid over the background of the scene
        x, y = item["x"], item["y"]
        region = screen[y:y + height, x:x + width]
        if region.shape[:2] != (height, width):
            print("ERROR: %s frame %d does not fit the screen at %d,%d"
                  % (name, frame_no, x, y), file=sys.stderr)
            return 2
        flat = region.reshape(-1, 3)
        diff = 0
        opaque = 0
        for i in range(width * height):
            if pixels[i] == 0:
                continue
            opaque += 1
            if tuple(flat[i]) != (rgba[i * 4], rgba[i * 4 + 1], rgba[i * 4 + 2]):
                diff += 1
        total_diff += diff
        total_pixels += opaque

        rows.append([
            pak, name, str(frame_no), rel, str(width), str(height),
            hashlib.sha256(png).hexdigest(), args.palette_key, palette_sha,
            args.scene or item.get("palette_key", ""), str(x), str(y),
            str(opaque), str(diff), TOOL,
        ])
        print("%-14s frame %-4d at %3d,%3d %dx%d opaque=%-5d diff=%d"
              % (name, frame_no, x, y, width, height, opaque, diff))

    print("frames: %d, opaque pixels: %d, differing pixels: %d"
          % (len(rows), total_pixels, total_diff))
    if args.manifest:
        header = ["pak", "member", "frame", "png", "width", "height",
                  "sha256_png", "palette_key", "sha256_palette", "scene",
                  "x", "y", "opaque_pixels", "diff_pixels", "tool"]
        with open(args.manifest, "w") as handle:
            handle.write("\t".join(header) + "\n")
            for row in rows:
                handle.write("\t".join(row) + "\n")
        print("manifest: %s" % args.manifest)
    return 0


if __name__ == "__main__":
    sys.exit(main())
