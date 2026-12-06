#!/usr/bin/env python3
"""Build the pack of the index planes of the figures of the game.

The pack holds one PNG per frame of every member of the PAK corpus (the SHP
and the WSA).  A picture is of the colour type 6 (RGBA8): the R is the index
of the pixel in the palette of the screen, the G and the B are zero, and the
A is 255.  The A is zero at the pixels of the index 0 of a shape: the draw
of 1994 skips the run of the index 0 of a shape, so the shape never writes
those pixels.

The colour of a pixel is the entry of the palette of the screen at its
index, and the palette is applied when the frame is shown and not when it
is baked.  A figure of the pack is therefore the same under every palette
of the game, and the pack needs no variant of a figure per palette.

The manifest of the pack carries one row per PNG:

    pak  member  frame  png  width  height  sha256_png  x_add  y_add
    tool  tool_commit

`x_add` and `y_add` are the offset of the origin of the frame inside the
rectangle of the frame: an animation carries that offset in its header and
the port draws the frame at that offset, so the runtime needs it to put the
picture of the pack where the port puts the frame.

Usage:
    python3 tools/graphics/build_pack_indices.py --pak-dir game/_iso/DATA \\
        --out game/graphics/png
"""

import argparse
import hashlib
import json
import os
import struct
import subprocess
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4  # noqa: E402
from pak_indexer import build_index  # noqa: E402
from shp_renderer import parse_shp, strip_cps_container  # noqa: E402
from wsa_all_frames_extract import extract_all_frames, parse_wsa_header  # noqa: E402

TOOL_NAME = "tools/graphics/build_pack_indices.py"

# The size of the screen of the game: a bitmap of the game (a CPS) fills it.
SCREEN_W = 320
SCREEN_H = 200


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def png_bytes(width, height, rgba):
    """Encode an RGBA buffer as a PNG (the colour type 6, 8 bit)."""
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


def plane_of_shape(frame):
    """The plane of the indices of a shape and the mask of its pixels.

    The plane holds the index of the pixel in the palette of the screen:
    the index of the shape is mapped through the table of the colours of
    the shape, the way the plot functions of 1994 do it.  The mask is
    zero at the pixels of the index 0 of the shape: the run of the index
    0 is skipped by the draw of 1994, so the shape writes them never.
    """
    raw = frame["pixels"]
    table = frame["color_table"]
    plane = bytearray(len(raw))
    mask = bytearray(len(raw))
    for i, value in enumerate(raw):
        if value == 0:
            continue
        if table and value < len(table):
            plane[i] = table[value]
        else:
            plane[i] = value
        mask[i] = 255
    return bytes(plane), bytes(mask)


def decode_bitmap(raw):
    """Decode a bitmap of the game (a CPS) into the plane of its indices.

    A bitmap of the game is a picture of the screen: the head of the file
    carries the kind of the compression, the size of the picture and the
    palette of the file.  The pixels are the indices of the palette of the
    screen, and the palette of the file is the palette of the screen at the
    moment the bitmap is drawn.

    Returns (width, height, plane, mask) or None when the member is not a
    bitmap this tool can read.
    """
    if len(raw) < 10:
        return None

    _file_size, comp_type = struct.unpack_from("<HH", raw, 0)
    image_size = struct.unpack_from("<I", raw, 4)[0]
    pal_size = struct.unpack_from("<H", raw, 8)[0]
    if image_size != SCREEN_W * SCREEN_H:
        return None

    payload = raw[10 + pal_size:]
    if comp_type == 0:
        plane = payload[:image_size]
    elif comp_type == 4:
        plane = decode_frame4(payload, image_size)
    else:
        return None

    if len(plane) != image_size:
        return None

    # Every pixel of a bitmap is written: the bitmap fills the screen.
    mask = b"\xff" * image_size
    return SCREEN_W, SCREEN_H, bytes(plane), mask


def decode_member(name, raw):
    """Decode one member into the list of its frames.

    Returns (kind, frames) where a frame is (width, height, plane, mask).
    The WSA member is tried first: its header is the number of the frames.
    """
    if name.endswith(".CPS"):
        bitmap = decode_bitmap(raw)
        if bitmap is None:
            return None, None
        return "CPS", [bitmap]

    result = extract_all_frames(raw)
    if result is not None:
        header, frames, _palette = result
        width = header["width"]
        height = header["height"]
        out = []
        for frame in frames:
            if frame is None:
                out.append(None)
                continue
            # every pixel of a frame of an animation is written by the
            # plot function of the draw: the index 0 of the frame is the
            # index 0 of the palette, and the plot decides what happens
            # to it.  The mask is therefore full here.
            mask = b"\xff" * (width * height)
            out.append((width, height, bytes(frame), mask))
        return "WSA", out

    container, _is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if frames is None:
        return None, None

    out = []
    for frame in frames:
        if frame is None:
            out.append(None)
            continue
        plane, mask = plane_of_shape(frame)
        out.append((frame["width"], frame["height"], plane, mask))
    return "SHP", out


def member_add(raw):
    """The place of the frame of a member inside the rectangle of the frame."""
    header = parse_wsa_header(raw)
    if header is None:
        return 0, 0
    return int(header.get("x_add", 0)), int(header.get("y_add", 0))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--out", required=True, help="the directory of the pack")
    parser.add_argument("--index", default=None, help="the index of the PAK corpus")
    parser.add_argument("--extra-dir", action="append", default=[],
                        help="a directory of a layer of the game: the members that are not in the corpus are looked for there")
    parser.add_argument("--members", default=None, help="a file with the members to build")
    parser.add_argument("--limit", type=int, default=0, help="the number of the members to build")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))

    pak_of = {}
    raw_of = {}
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            name = entry["name"].upper()
            if not (name.endswith(".SHP") or name.endswith(".WSA")
                    or name.endswith(".CPS")):
                continue
            if name in raw_of:
                continue
            pak_of[name] = pak
            path = info.get("path") or os.path.join(args.pak_dir, pak)
            with open(path, "rb") as handle:
                handle.seek(entry["offset"])
                raw_of[name] = handle.read(entry["size"])

    # The layers of the game: the members of a layer are the members the
    # corpus does not have (the intros and the finales of the language).
    for extra in args.extra_dir:
        for root, _dirs, files in os.walk(extra):
            for name in sorted(files):
                member = name.upper()
                if not (member.endswith(".SHP") or member.endswith(".WSA")
                        or member.endswith(".CPS")):
                    continue
                if member in raw_of:
                    continue
                with open(os.path.join(root, name), "rb") as handle:
                    raw_of[member] = handle.read()
                pak_of[member] = os.path.relpath(root, extra).upper()

    members = sorted(raw_of.keys())
    if args.members:
        wanted = set()
        with open(args.members) as handle:
            for line in handle:
                name = line.strip().upper()
                if name:
                    wanted.add(name)
        members = [m for m in members if m in wanted]
    if args.limit:
        members = members[:args.limit]

    os.makedirs(args.out, exist_ok=True)

    tool_commit = subprocess.run(
        ["git", "rev-parse", "HEAD"], stdout=subprocess.PIPE,
        cwd=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    ).stdout.decode().strip()

    rows = []
    errors = 0
    png_count = 0
    bytes_total = 0
    frames_total = 0

    for member in members:
        raw = raw_of[member]
        kind, frames = decode_member(member, raw)
        if frames is None:
            print("ERROR: %s does not decode" % member, file=sys.stderr)
            errors += 1
            continue

        x_add, y_add = member_add(raw)

        for frame_no, frame in enumerate(frames):
            if frame is None:
                continue
            width, height, plane, mask = frame
            rgba = bytearray(width * height * 4)
            for i in range(width * height):
                rgba[i * 4] = plane[i]
                rgba[i * 4 + 1] = 0
                rgba[i * 4 + 2] = 0
                rgba[i * 4 + 3] = mask[i]
            data = png_bytes(width, height, bytes(rgba))

            rel = os.path.join(kind, member, "frame_%03d.png" % frame_no)
            path = os.path.join(args.out, rel)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as handle:
                handle.write(data)

            rows.append([
                pak_of[member], member, str(frame_no), rel,
                str(width), str(height), sha256_bytes(data),
                str(x_add), str(y_add), TOOL_NAME, tool_commit,
            ])
            png_count += 1
            frames_total += 1
            bytes_total += len(data)

        print("%-16s %-4s %4d frames" % (member, kind, len(frames)))

    header = ["pak", "member", "frame", "png", "width", "height",
              "sha256_png", "x_add", "y_add", "tool", "tool_commit"]
    manifest = os.path.join(args.out, "manifest.tsv")
    with open(manifest, "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")

    summary = {
        "tool": TOOL_NAME,
        "tool_commit": tool_commit,
        "members": len(members),
        "frames": frames_total,
        "pngs": png_count,
        "png_bytes": bytes_total,
        "manifest_rows": len(rows),
        "errors": errors,
    }
    with open(os.path.join(args.out, "summary.json"), "w") as handle:
        json.dump(summary, handle, indent=1, sort_keys=True)

    print("the pack: %d members, %d PNGs, %d bytes, %d rows of the manifest, %d errors" %
          (summary["members"], png_count, bytes_total, len(rows), errors))
    print("the manifest: %s" % manifest)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())