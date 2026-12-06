#!/usr/bin/env python3
"""Extract the first frame of every WSA member (and the WSA inventory).

Taken from the reference repository
https://github.com/KForestland/lands-of-lore-1-re (MIT), tools/wsa_extract.py,
commit 3a7b95c19fb71559975c7d609e7f5c5261057bcd and repaired against the
port's own reader (lolcore/game/graphics/wsamovie.cpp: WSAMovie_v2::open).

Defects of the reference copy that are fixed here:

  a) the import `lol1_decode_frame4` (the module is called decode_frame4 here);
  b) the hard coded PAK_DIR / INDEX_FILE / OUTPUT_DIR / INVENTORY_FILE /
     sys.path paths;
  c) the "absolute or relative offsets" guess of the reference is replaced by
     the port's rule: the frame offsets are relative to the frame data block
     that follows the palette (WSAMovie_v2::open);
  d) the frame is written as RGB without transparency - it is RGBA now and the
     palette index 0 is transparent;
  e) the silent grayscale palette fallback is gone: the palette is either the
     one of the member or the one of a CPS file of the corpus.

Usage:
    python3 tools/graphics/wsa_extract.py <dir-with-PAKs> <out-dir> [-i index.json]
"""

import argparse
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from wsa_all_frames_extract import (  # noqa: E402
    extract_all_frames,
    frame_to_rgba,
)


def load_palette(index, pak_dir, preferred=("STARTUP.PAK", "GENERAL.PAK")):
    """Load the real game palette from the first CPS member with a palette."""
    order = list(preferred)
    order += [p for p in sorted(index["pak_files"]) if p not in order]
    for pak_name in order:
        info = index["pak_files"].get(pak_name)
        if not info:
            continue
        path = os.path.join(pak_dir, pak_name)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as f:
            for entry in info["entries"]:
                if not entry["name"].upper().endswith(".CPS"):
                    continue
                f.seek(entry["offset"])
                data = f.read(entry["size"])
                if len(data) < 10:
                    continue
                pal_size = struct.unpack_from("<H", data, 8)[0]
                if pal_size >= 768:
                    from decode_frame4 import read_vga_palette
                    palette = read_vga_palette(data, 10)
                    if palette:
                        return palette, pak_name, entry["name"]
    return None, None, None


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Extract the first frame of every WSA member of a LoL PAK corpus")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("out_dir", help="where to write the PNG files")
    parser.add_argument("-i", "--index", default=None,
                        help="the PAK index JSON (built on the fly when omitted)")
    parser.add_argument("--inventory", default=None,
                        help="where to write the WSA inventory JSON")
    args = parser.parse_args(argv)

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from pak_indexer import build_index
    from PIL import Image

    if args.index and os.path.exists(args.index):
        with open(args.index) as f:
            index = json.load(f)
    else:
        index = build_index(args.pak_dir)

    default_palette, pak_name, member_name = load_palette(index, args.pak_dir)
    if default_palette is None:
        print("ERROR: no CPS palette found in %s" % args.pak_dir, file=sys.stderr)
        return 2

    inventory = []
    success = 0
    fail = 0
    for pak in sorted(index["pak_files"]):
        pak_path = os.path.join(args.pak_dir, pak)
        if not os.path.exists(pak_path):
            continue
        with open(pak_path, "rb") as f:
            for entry in index["pak_files"][pak]["entries"]:
                if not entry["name"].upper().endswith(".WSA"):
                    continue
                f.seek(entry["offset"])
                data = f.read(entry["size"])
                result = extract_all_frames(data, default_palette)
                if result is None or not result[1]:
                    fail += 1
                    continue
                header, frames, palette = result
                rgba = frame_to_rgba(frames[0], header["width"], header["height"], palette)
                img = Image.frombytes("RGBA", (header["width"], header["height"]), rgba)
                out_dir = os.path.join(args.out_dir, "WSA_first", entry["name"])
                os.makedirs(out_dir, exist_ok=True)
                img.save(os.path.join(out_dir, "frame_000.png"))
                inventory.append({
                    "filename": entry["name"],
                    "pak": pak,
                    "numFrames": header["num_frames"],
                    "width": header["width"],
                    "height": header["height"],
                    "xAdd": header["x_add"],
                    "yAdd": header["y_add"],
                    "fileSize": entry["size"],
                    "hasPalette": bool(header["palette_size"]),
                    "deltaBufSize": header["delta_buf_size"],
                    "flags": header["flags"],
                })
                success += 1

    print("WSA members: %d, decoded: %d, failed: %d"
          % (success + fail, success, fail))
    if args.inventory:
        with open(args.inventory, "w") as f:
            json.dump({
                "description": "WSA file inventory of the LoL DOS PAK corpus",
                "total": success + fail,
                "decoded": success,
                "failed": fail,
                "files": inventory,
            }, f, indent=2)
        print("inventory: %s" % args.inventory)
    return 0 if fail == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
