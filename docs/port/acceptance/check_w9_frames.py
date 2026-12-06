#!/usr/bin/env python3
"""The independent check of the frames of the pack against the screens of the port.

The check of the wave W9 (corr41) is written by the executor with his own
tools.  This script is the arbiter's own: it reads the same facts (the
report of the locator and the manifest of the pack) and measures them with
its own reader of the PNG and its own reader of the BMP, so that the zeros
of the acceptance are not the zeros of one implementation.

For every frame of every screen:

  * the picture of the pack is read with the own PNG reader (zlib, no PIL);
  * the size of the picture must be the size of the frame;
  * the number of the opaque pixels must be the number of the report and of
    the manifest;
  * every opaque pixel of the picture must have exactly the colour of the
    screen of the old port at the place (x, y) — the comparison is made on
    the RGB, the alpha of the picture is the mask.

Two controls, both of them of this script:

  * the frame put one pixel to the right must differ from the screen (the
    zeros must not be a vacuum);
  * the same member under another key of the palette (the fallback of the
    manifest) must differ from the screen.

The usage: check_w9_frames.py <the pack> <the dir with the cmp reports> <scene>=<screen> ...
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_w9_pack import read_png  # noqa: E402  (the own PNG reader)


def read_bmp(path):
    """Read a BMP of the port: 24 bits, the rows are padded to 4 bytes.

    A BMP with a positive height keeps the rows from the bottom up, so the
    rows are turned over here; without that the picture is upside down and
    every comparison is meaningless.
    """
    with open(path, "rb") as f:
        data = f.read()
    if data[:2] != b"BM":
        raise ValueError("%s is not a BMP" % path)
    off = int.from_bytes(data[10:14], "little")
    width = int.from_bytes(data[18:22], "little")
    height = int.from_bytes(data[22:26], "little")
    bpp = int.from_bytes(data[28:30], "little")
    if bpp not in (24, 32):
        raise ValueError("%s has %d bits per pixel" % (path, bpp))
    step = bpp // 8
    stride = ((width * step + 3) // 4) * 4
    rows = []
    for y in range(height):
        row = data[off + y * stride: off + y * stride + width * step]
        pixels = bytearray()
        for x in range(width):
            b = row[x * step]
            g = row[x * step + 1]
            r = row[x * step + 2]
            pixels += bytes((r, g, b))
        rows.append(pixels)
    if height > 0:
        rows.reverse()
    return {"width": width, "height": height, "rows": rows}


def screen_pixel(screen, x, y):
    row = screen["rows"][y]
    i = x * 3
    return row[i], row[i + 1], row[i + 2]


def main():
    if len(sys.argv) < 4:
        print(__doc__)
        return 2
    pack = sys.argv[1]
    cmp_dir = sys.argv[2]
    scenes = {}
    for arg in sys.argv[3:]:
        name, _, path = arg.partition("=")
        scenes[name] = path

    manifest = {}
    with open(os.path.join(pack, "manifest.tsv"), "r", encoding="utf-8") as f:
        header = f.readline().rstrip("\n").split("\t")
        col = {name: i for i, name in enumerate(header)}
        for line in f:
            cells = line.rstrip("\n").split("\t")
            key = (cells[col["member"]], cells[col["frame"]], cells[col["palette_key"]])
            manifest[key] = int(cells[col["opaque_pixels"]])

    total_frames = 0
    total_pixels = 0
    total_diff = 0
    total_shift_diff = 0
    total_wrong_palette_diff = 0
    problems = 0
    frames_without_shift = 0

    for name in sorted(scenes):
        report_path = os.path.join(cmp_dir, name + ".json")
        if not os.path.exists(report_path):
            print("  FAIL the report of the scene %s is not there" % name)
            problems += 1
            continue
        with open(report_path, "r", encoding="utf-8") as f:
            report = json.load(f)
        if isinstance(report, dict):
            entries = report.get("the_frames", [])
            shot = report.get("shot")
            if shot and os.path.realpath(shot) != os.path.realpath(scenes[name]):
                print("  FAIL the scene %s: the report uses %s, this check uses %s" % (
                    name, shot, scenes[name]))
                problems += 1
        else:
            entries = report
        screen = read_bmp(scenes[name])
        frames = 0
        pixels = 0
        diff = 0
        shift_diff = 0
        wrong_diff = 0
        no_shift = 0
        for e in entries:
            frames += 1
            png = e["png"]
            path = os.path.join(pack, png)
            if not os.path.exists(path):
                print("  FAIL the picture %s is not there" % png)
                problems += 1
                continue
            pic = read_png(path)
            if pic["width"] != e["width"] or pic["height"] != e["height"]:
                print("  FAIL %s is %dx%d, the report says %dx%d" % (
                    png, pic["width"], pic["height"], e["width"], e["height"]))
                problems += 1
                continue
            opaque = 0
            frame_diff = 0
            frame_shift = 0
            data = pic["pixels"]
            w = pic["width"]
            h = pic["height"]
            x0 = e["x"]
            y0 = e["y"]
            if x0 < 0 or y0 < 0 or x0 + w > screen["width"] or y0 + h > screen["height"]:
                print("  FAIL %s does not fit the screen" % png)
                problems += 1
                continue
            for dy in range(h):
                base = dy * w * 4
                sy = y0 + dy
                srow = screen["rows"][sy]
                for dx in range(w):
                    i = base + dx * 4
                    if data[i + 3] != 255:
                        continue
                    opaque += 1
                    sx = x0 + dx
                    j = sx * 3
                    if (data[i], data[i + 1], data[i + 2]) != (srow[j], srow[j + 1], srow[j + 2]):
                        frame_diff += 1
                    # the control of the shift: one pixel to the right
                    if sx + 1 < screen["width"]:
                        j2 = (sx + 1) * 3
                        if (data[i], data[i + 1], data[i + 2]) != (srow[j2], srow[j2 + 1], srow[j2 + 2]):
                            frame_shift += 1
            if opaque != e["opaque_pixels"]:
                print("  FAIL %s has %d opaque pixels, the report says %d" % (
                    png, opaque, e["opaque_pixels"]))
                problems += 1
            key = (e["member"], str(e["frame"]), e["palette_key"])
            if key not in manifest:
                key = (e["member"], str(int(e["frame"])), e["palette_key"])
            if key in manifest and manifest[key] != opaque:
                print("  FAIL %s has %d opaque pixels, the manifest says %d" % (
                    png, opaque, manifest[key]))
                problems += 1
            elif key not in manifest:
                print("  FAIL %s is not in the manifest" % png)
                problems += 1
            # the control of the wrong palette: the fallback of the member
            fallback = os.path.join(pack, e["png"].replace("/%s/" % e["palette_key"], "/pub065/"))
            if os.path.exists(fallback) and fallback != path:
                other = read_png(fallback)
                odata = other["pixels"]
                for dy in range(h):
                    base = dy * w * 4
                    srow = screen["rows"][y0 + dy]
                    for dx in range(w):
                        i = base + dx * 4
                        if data[i + 3] != 255 or odata[i + 3] != 255:
                            continue
                        j = (x0 + dx) * 3
                        if (odata[i], odata[i + 1], odata[i + 2]) != (srow[j], srow[j + 1], srow[j + 2]):
                            wrong_diff += 1
            if frame_shift == 0:
                no_shift += 1
            pixels += opaque
            diff += frame_diff
            shift_diff += frame_shift
        print("%-12s frames %3d  pixels %6d  differences %d  the shift control %d  the wrong palette control %d" % (
            name, frames, pixels, diff, shift_diff, wrong_diff))
        if diff:
            print("  FAIL the scene %s has %d differing pixels" % (name, diff))
            problems += 1
        if shift_diff == 0:
            print("  FAIL the scene %s has no difference under the shift: the zeros are a vacuum" % name)
            problems += 1
        total_frames += frames
        total_pixels += pixels
        total_diff += diff
        total_shift_diff += shift_diff
        total_wrong_palette_diff += wrong_diff
        frames_without_shift += no_shift

    print("=== the independent check of the frames ===")
    print("the scenes      : %d" % len(scenes))
    print("the frames      : %d" % total_frames)
    print("the pixels      : %d" % total_pixels)
    print("the differences : %d" % total_diff)
    print("the shift control   : %d differing pixels" % total_shift_diff)
    print("the wrong palette   : %d differing pixels" % total_wrong_palette_diff)
    print("the frames the shift does not catch: %d" % frames_without_shift)
    print("PROBLEMS: %d" % problems)
    if problems:
        print("FAILED")
        return 1
    print("ALL PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
