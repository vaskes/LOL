#!/usr/bin/env python3
"""Extract the LoL graphics (SHP sprites and WSA animations) into PNG files.

One PNG per sprite/frame - never a sprite sheet. The runtime of the port keeps
reading the original .SHP/.TIM/.CPS members: nothing in the port is touched by
this tool.

Usage:
    python3 tools/graphics/extract_graphics.py <dir-with-PAKs> <out-dir>

The manifest (TSV) has one row per PNG:

    pak  member  frame  png  width  height  sha256_png  sha256_palette
    palette_source  member_offset  member_size  flags  tool  tool_commit

The member names are the names the game uses (GUARD.SHP, BEZEL.WSA, ...); they
are the provenance of the PNG, no synthetic ids are generated.
"""

import argparse
import hashlib
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import read_vga_palette  # noqa: E402
from shp_renderer import (  # noqa: E402
    frame_to_rgba,
    load_palette,
    parse_shp,
    strip_cps_container,
)
from wsa_all_frames_extract import (  # noqa: E402
    extract_all_frames,
    frame_to_rgba as wsa_frame_to_rgba,
)

TOOL_NAME = "tools/graphics/extract_graphics.py"
TOOL_COMMIT = "3a7b95c19fb71559975c7d609e7f5c5261057bcd"


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def png_bytes(width, height, rgba):
    """Encode an RGBA buffer as a PNG (no PIL dependency for the manifest)."""
    import struct as _struct
    import zlib

    raw = bytearray()
    for y in range(height):
        raw.append(0)
        raw += rgba[y * width * 4:(y + 1) * width * 4]

    def chunk(tag, payload):
        return (_struct.pack(">I", len(payload)) + tag + payload
                + _struct.pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF))

    ihdr = _struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def write_png(path, width, height, rgba):
    with open(path, "wb") as f:
        f.write(png_bytes(width, height, rgba))


def render_shp_member(raw, palette):
    """Return (frames, is_cps_container).

    frames is a list of dicts: width, height, flags, pixels, color_table or
    None when the frame cannot be decoded.
    """
    container, is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if frames is None:
        return None, is_cps
    return frames, is_cps


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Extract the LoL DOS SHP/WSA graphics into PNG files")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("out_dir", help="where to write the PNG files and the manifest")
    parser.add_argument("--index", default=None,
                        help="the PAK index JSON (built on the fly when omitted)")
    parser.add_argument("--manifest", default=None,
                        help="the manifest TSV (default: <out-dir>/manifest.tsv)")
    parser.add_argument("--summary", default=None,
                        help="the summary JSON (default: <out-dir>/summary.json)")
    parser.add_argument("--only", choices=("shp", "wsa", "both"), default="both")
    args = parser.parse_args(argv)

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from pak_indexer import build_index

    if args.index and os.path.exists(args.index):
        with open(args.index) as f:
            index = json.load(f)
    else:
        index = build_index(args.pak_dir)

    palette, pal_pak, pal_member = load_palette(index, args.pak_dir)
    if palette is None:
        print("ERROR: no CPS palette found in %s - refusing to render with a fake one"
              % args.pak_dir, file=sys.stderr)
        return 2

    # the sha256 of the palette the members are rendered with
    pal_bytes = None
    pal_path = os.path.join(args.pak_dir, pal_pak)
    with open(pal_path, "rb") as f:
        for entry in index["pak_files"][pal_pak]["entries"]:
            if entry["name"] == pal_member:
                f.seek(entry["offset"])
                raw = f.read(entry["size"])
                pal_size = struct.unpack_from("<H", raw, 8)[0]
                pal_bytes = raw[10:10 + pal_size]
                break
    general_palette_sha = sha256_bytes(pal_bytes) if pal_bytes else ""

    os.makedirs(args.out_dir, exist_ok=True)
    manifest_path = args.manifest or os.path.join(args.out_dir, "manifest.tsv")
    summary_path = args.summary or os.path.join(args.out_dir, "summary.json")

    rows = []
    stats = {
        "shp_files": 0, "shp_frames": 0, "shp_errors": 0,
        "wsa_files": 0, "wsa_frames": 0, "wsa_errors": 0,
        "shp_frames_with_own_color_table": 0,
        "shp_frames_flags_0x02_uncompressed_line_data": 0,
        "shp_frames_flags_0x04_counted_color_table": 0,
    }

    for pak in sorted(index["pak_files"]):
        pak_path = os.path.join(args.pak_dir, pak)
        if not os.path.exists(pak_path):
            continue
        with open(pak_path, "rb") as f:
            for entry in index["pak_files"][pak]["entries"]:
                name = entry["name"]
                upper = name.upper()

                if args.only in ("shp", "both") and upper.endswith(".SHP"):
                    f.seek(entry["offset"])
                    raw = f.read(entry["size"])
                    frames, _is_cps = render_shp_member(raw, palette)
                    stats["shp_files"] += 1
                    if frames is None:
                        stats["shp_errors"] += 1
                        continue
                    out_dir = os.path.join(args.out_dir, "SHP", name)
                    os.makedirs(out_dir, exist_ok=True)
                    for i, frame in enumerate(frames):
                        if frame is None:
                            stats["shp_errors"] += 1
                            continue
                        flags = frame["flags"]
                        if flags & 0x01:
                            stats["shp_frames_with_own_color_table"] += 1
                        if flags & 0x02:
                            # the port: the payload is not LCW compressed, it is
                            # the line encoded pixel data as it is
                            stats["shp_frames_flags_0x02_uncompressed_line_data"] += 1
                        if flags & 0x04:
                            # the port: the colour table is a counted table
                            stats["shp_frames_flags_0x04_counted_color_table"] += 1
                        pixels = frame["pixels"]
                        color_table = frame["color_table"]
                        if color_table:
                            mapped = bytearray(len(pixels))
                            for k, value in enumerate(pixels):
                                mapped[k] = color_table[value] if value < len(color_table) else value
                            pixels = bytes(mapped)
                        rgba = frame_to_rgba({"width": frame["width"],
                                              "height": frame["height"],
                                              "pixels": pixels}, palette)
                        png_path = os.path.join(out_dir, "frame_%03d.png" % i)
                        write_png(png_path, frame["width"], frame["height"], rgba)
                        stats["shp_frames"] += 1
                        rows.append([
                            pak, name, str(i),
                            os.path.relpath(png_path, args.out_dir),
                            str(frame["width"]), str(frame["height"]),
                            sha256_file(png_path), general_palette_sha,
                            "%s/%s" % (pal_pak, pal_member),
                            str(entry["offset"]), str(entry["size"]),
                            "0x%04x" % flags, TOOL_NAME, TOOL_COMMIT,
                        ])

                elif args.only in ("wsa", "both") and upper.endswith(".WSA"):
                    f.seek(entry["offset"])
                    raw = f.read(entry["size"])
                    result = extract_all_frames(raw, palette)
                    stats["wsa_files"] += 1
                    if result is None:
                        stats["wsa_errors"] += 1
                        continue
                    header, frames, wsa_palette = result
                    if header["palette_size"]:
                        pal_start = header["palette_offset"]
                        member_pal = raw[pal_start:pal_start + header["palette_size"]]
                        palette_sha = sha256_bytes(member_pal)
                        palette_source = "%s (member)" % name
                    else:
                        palette_sha = general_palette_sha
                        palette_source = "%s/%s" % (pal_pak, pal_member)
                    out_dir = os.path.join(args.out_dir, "WSA", name)
                    os.makedirs(out_dir, exist_ok=True)
                    if len(frames) != header["num_frames"]:
                        stats["wsa_errors"] += 1
                    for i, frame in enumerate(frames):
                        rgba = wsa_frame_to_rgba(frame, header["width"], header["height"],
                                                 wsa_palette)
                        png_path = os.path.join(out_dir, "frame_%03d.png" % i)
                        write_png(png_path, header["width"], header["height"], rgba)
                        stats["wsa_frames"] += 1
                        rows.append([
                            pak, name, str(i),
                            os.path.relpath(png_path, args.out_dir),
                            str(header["width"]), str(header["height"]),
                            sha256_file(png_path), palette_sha, palette_source,
                            str(entry["offset"]), str(entry["size"]),
                            "0x%04x" % header["flags"], TOOL_NAME, TOOL_COMMIT,
                        ])

    header = ["pak", "member", "frame", "png", "width", "height",
              "sha256_png", "sha256_palette", "palette_source",
              "member_offset", "member_size", "flags", "tool", "tool_commit"]
    with open(manifest_path, "w") as f:
        f.write("\t".join(header) + "\n")
        for row in rows:
            f.write("\t".join(row) + "\n")

    total_png_bytes = 0
    total_png = 0
    for root, _dirs, files in os.walk(args.out_dir):
        for name in files:
            if name.endswith(".png"):
                total_png += 1
                total_png_bytes += os.path.getsize(os.path.join(root, name))

    summary = dict(stats)
    summary["paks"] = index["total_paks"]
    summary["members_in_index"] = index["total_entries"]
    summary["png_files"] = total_png
    summary["png_bytes"] = total_png_bytes
    summary["manifest_rows"] = len(rows)
    summary["manifest"] = manifest_path
    with open(summary_path, "w") as f:
        json.dump(summary, f, indent=2)

    print("SHP: %d files, %d frames, %d errors" %
          (stats["shp_files"], stats["shp_frames"], stats["shp_errors"]))
    print("WSA: %d files, %d frames, %d errors" %
          (stats["wsa_files"], stats["wsa_frames"], stats["wsa_errors"]))
    print("PNG: %d files, %d bytes" % (total_png, total_png_bytes))
    print("manifest: %s (%d rows)" % (manifest_path, len(rows)))
    return 0 if (stats["shp_errors"] == 0 and stats["wsa_errors"] == 0) else 1


if __name__ == "__main__":
    sys.exit(main())
