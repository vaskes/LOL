#!/usr/bin/env python3
"""Compare the PNGs of the pack with the screen of the port.

The pack holds the pictures of the game in true colour, baked under the
palette that was in effect where the figure is drawn.  This tool puts the
PNG of the pack on the same background (the screen of the port) and counts
the differing pixels, and then does the negative control: the same frame,
re-expanded under another base palette, has to differ from the screen.

The frames that are visible on the screen are found by
``tools/graphics/locate_on_shot.py``; this tool reads its report.

Usage:
    python3 tools/graphics/compare_pack_with_port.py --pack <dir of the pack> \\
        --shot <screenshot of the port> --palette <768 byte dump> \\
        --palette-key <key> --located <the report of the locator> \\
        --pak-dir game/_iso/DATA --out <the report of the comparison> \\
        [--control-palette <768 byte dump> --control-key <key>]
"""

import argparse
import hashlib
import json
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pak_indexer import build_index  # noqa: E402
from shp_renderer import (  # noqa: E402
    apply_color_table,
    parse_shp,
    strip_cps_container,
)
from wsa_all_frames_extract import extract_all_frames  # noqa: E402

TOOL_NAME = "tools/graphics/compare_pack_with_port.py"


def read_png_rgba(path):
    """A minimal reader: 8 bit, the colour type 2 (RGB) or 6 (RGBA)."""
    raw = open(path, "rb").read()
    assert raw[:8] == b"\x89PNG\r\n\x1a\n", "not a png"
    pos, idat, hdr = 8, b"", None
    while pos < len(raw):
        (length,) = struct.unpack(">I", raw[pos:pos + 4])
        ctype = raw[pos + 4:pos + 8]
        body = raw[pos + 8:pos + 8 + length]
        if ctype == b"IHDR":
            hdr = struct.unpack(">IIBBBBB", body)
        elif ctype == b"IDAT":
            idat += body
        pos += 12 + length
    w, h, depth, colour, comp, filt, inter = hdr
    assert depth == 8 and colour in (2, 6) and comp == 0 and filt == 0 and inter == 0, \
        "not RGB/RGBA8 non interlaced: %r" % (hdr,)
    data = zlib.decompress(idat)
    bpp = 4 if colour == 6 else 3
    stride = w * bpp
    out = bytearray(h * stride)
    prev = bytearray(stride)
    p = 0
    for y in range(h):
        ft = data[p]; p += 1
        line = bytearray(data[p:p + stride]); p += stride
        if ft == 1:
            for i in range(bpp, stride):
                line[i] = (line[i] + line[i - bpp]) & 0xFF
        elif ft == 2:
            for i in range(stride):
                line[i] = (line[i] + prev[i]) & 0xFF
        elif ft == 3:
            for i in range(stride):
                left = line[i - bpp] if i >= bpp else 0
                line[i] = (line[i] + ((left + prev[i]) >> 1)) & 0xFF
        elif ft == 4:
            for i in range(stride):
                a = line[i - bpp] if i >= bpp else 0
                b = prev[i]
                c = prev[i - bpp] if i >= bpp else 0
                pp = a + b - c
                pa, pb, pc = abs(pp - a), abs(pp - b), abs(pp - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[i] = (line[i] + pr) & 0xFF
        out[y * stride:(y + 1) * stride] = line
        prev = line
    if colour == 2:
        rgba = bytearray(w * h * 4)
        for i in range(w * h):
            rgba[i * 4:i * 4 + 3] = out[i * 3:i * 3 + 3]
            rgba[i * 4 + 3] = 255
        return w, h, bytes(rgba)
    return w, h, bytes(out)


def read_bmp(path):
    """A 24 bit BMP, bottom up.  The rows are RGBA, as the PNG path."""
    raw = open(path, "rb").read()
    (off,) = struct.unpack("<I", raw[10:14])
    w, h = struct.unpack("<ii", raw[18:26])
    bpp, = struct.unpack("<H", raw[28:30])
    assert bpp == 24, "the bmp is %d bit" % bpp
    flip = h > 0
    h = abs(h)
    stride = (w * 3 + 3) & ~3
    rows = []
    for y in range(h):
        r = off + (h - 1 - y) * stride if flip else off + y * stride
        row = bytearray()
        for x in range(w):
            b, g, rr = raw[r + x * 3], raw[r + x * 3 + 1], raw[r + x * 3 + 2]
            row += bytes((rr, g, b, 255))
        rows.append(bytes(row))
    return w, h, rows


def load_screen(path):
    """The port writes a BMP; some of the files carry a .png name."""
    with open(path, "rb") as handle:
        magic = handle.read(2)
    if magic == b"BM":
        return read_bmp(path)
    w, h, px = read_png_rgba(path)
    rows = []
    for y in range(h):
        rows.append(px[y * w * 4:(y + 1) * w * 4])
    return w, h, rows


def read_palette(path):
    with open(path, "rb") as handle:
        data = handle.read()
    assert len(data) == 768, "%s: %d bytes" % (path, len(data))
    return data, [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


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


def member_frame_indices(raw, frame_no):
    """The indices of one frame of a member (the pixels before the palette)."""
    result = extract_all_frames(raw)
    if result is not None:
        header, frames, _palette = result
        if frame_no >= len(frames):
            return None
        return header["width"], header["height"], frames[frame_no]

    container, _is_cps = strip_cps_container(raw)
    parsed = parse_shp(container)
    if not parsed or frame_no >= len(parsed) or parsed[frame_no] is None:
        return None
    frame = parsed[frame_no]
    return frame["width"], frame["height"], apply_color_table(frame["pixels"], frame["color_table"])


def read_manifest(path):
    rows = []
    with open(path) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        idx = {name: i for i, name in enumerate(head)}
        for line in handle:
            row = line.rstrip("\n").split("\t")
            rows.append(row)
    return idx, rows


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pack", required=True, help="the directory of the pack")
    parser.add_argument("--shot", required=True, help="the screenshot of the port")
    parser.add_argument("--palette", required=True, help="the 768 byte dump of the palette")
    parser.add_argument("--palette-key", required=True)
    parser.add_argument("--located", required=True, help="the report of the locator")
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--control-palette", default=None,
                        help="the dump of the palette of the negative control")
    parser.add_argument("--control-key", default=None)
    parser.add_argument("--scene", default="")
    parser.add_argument("--index", default=None)
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))

    sw, sh, srows = load_screen(args.shot)
    pal_bytes, palette = read_palette(args.palette)

    with open(args.located) as handle:
        located = json.load(handle)

    manifest_path = os.path.join(args.pack, "manifest.tsv")
    idx, rows = read_manifest(manifest_path)
    by_member_frame = {}
    for row in rows:
        key = (row[idx["member"]].upper(), row[idx["frame"]], row[idx["palette_key"]])
        by_member_frame[key] = row

    control_palette = None
    if args.control_palette:
        control_palette, _control_tuples = read_palette(args.control_palette)

    report = []
    total_frames = 0
    total_pixels = 0
    total_diff = 0
    total_control = 0
    missing = []
    fallback_keys = []

    for item in located:
        member = item["member"].upper()
        frame_no = int(item["frame"])
        x, y = int(item["x"]), int(item["y"])
        # the key of the palette of the frame: the report of the locator says
        # which palette the frame was found under ("own" for the members that
        # carry a palette of their own, the key of the screen for the rest)
        frame_key = item.get("palette_key") or args.palette_key
        key = (member, str(frame_no), frame_key)
        row = by_member_frame.get(key)
        fallback = False
        if row is None:
            # the pack holds the member under another key: look for it
            candidates = [r for r in rows
                          if r[idx["member"]].upper() == member and r[idx["frame"]] == str(frame_no)]
            if not candidates:
                missing.append("%s frame %s" % (member, frame_no))
                continue
            row = candidates[0]
            key = (member, str(frame_no), row[idx["palette_key"]])
            fallback = True
            fallback_keys.append("%s frame %s: the pack holds it under %s, not under %s" % (
                member, frame_no, row[idx["palette_key"]], frame_key))

        png_path = os.path.join(args.pack, row[idx["png"]])
        data = open(png_path, "rb").read()
        sha = hashlib.sha256(data).hexdigest()
        w, h, px = read_png_rgba(png_path)
        if (w, h) != (int(row[idx["width"]]), int(row[idx["height"]])):
            print("ERROR: the size of %s is not the size of the manifest" % png_path)
            return 2
        if sha != row[idx["sha256_png"]]:
            print("ERROR: the sha256 of %s is not the one of the manifest" % png_path)
            return 2

        diff = 0
        opaque = 0
        for yy in range(h):
            srow = srows[y + yy]
            for xx in range(w):
                o = (yy * w + xx) * 4
                if px[o + 3] != 255:
                    continue
                opaque += 1
                s = (x + xx) * 4
                if srow[s:s + 3] != px[o:o + 3]:
                    diff += 1

        control = 0
        if control_palette is not None:
            _pak, _entry, raw = member_bytes(index, args.pak_dir, member)
            got = member_frame_indices(raw, frame_no) if raw is not None else None
            if got is not None:
                cw, ch, indices = got
                for yy in range(ch):
                    srow = srows[y + yy]
                    for xx in range(cw):
                        idxpix = indices[yy * cw + xx]
                        if idxpix == 0:
                            continue
                        s = (x + xx) * 4
                        if srow[s:s + 3] != control_palette[idxpix * 3:idxpix * 3 + 3]:
                            control += 1

        total_frames += 1
        total_pixels += opaque
        total_diff += diff
        total_control += control
        report.append({
            "scene": args.scene,
            "member": member,
            "frame": frame_no,
            "palette_key": row[idx["palette_key"]],
            "png": row[idx["png"]],
            "x": x,
            "y": y,
            "width": w,
            "height": h,
            "opaque_pixels": opaque,
            "diff_pixels": diff,
            "control_pixels": control,
            "palette_key_fallback": fallback,
        })
        print("%-10s %-14s frame %-4s %3d,%3d %3dx%-3d opaque=%4d diff=%d control=%d" % (
            args.scene, member, frame_no, x, y, w, h, opaque, diff, control))

    out = {
        "tool": TOOL_NAME,
        "scene": args.scene,
        "shot": os.path.abspath(args.shot),
        "palette_key": args.palette_key,
        "sha256_palette": hashlib.sha256(pal_bytes).hexdigest(),
        "control_key": args.control_key,
        "frames": total_frames,
        "pixels_compared": total_pixels,
        "differing_pixels": total_diff,
        "control_pixels": total_control,
        "missing_from_the_pack": missing,
        "the_palette_key_fallbacks": fallback_keys,
        "the_frames": report,
    }
    with open(args.out, "w") as handle:
        json.dump(out, handle, indent=1)

    print("MY COUNT: frames=%d pixels_compared=%d differences=%d control=%d" % (
        total_frames, total_pixels, total_diff, total_control))
    return 0


if __name__ == "__main__":
    sys.exit(main())
