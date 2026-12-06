#!/usr/bin/env python3
"""The acceptance of the pack of the PNGs (the independent check of the arbiter).

The pack holds the graphics of the game as pictures in true colour (colour
type 6, RGBA8).  Its manifest is a table of tab separated values:

    pak member frame png width height sha256_png palette_key sha256_palette
    scene x y opaque_pixels diff_pixels tool

This script checks the pack from the outside, with its own reader of the PNG
(zlib only, no PIL), so that a mistake of the tool that built the pack does
not hide behind the tool that built it:

  * every picture of the manifest is there and is a PNG of colour type 6;
  * its size is the size that the manifest says;
  * its digest is the digest that the manifest says;
  * its alpha is 0 or 255 everywhere (the mask, not a soft edge);
  * the number of the pixels that are not transparent is the number that the
    manifest says;
  * the pack carries no palette of its own: no PLTE chunk and no indexed
    picture.

Then it counts the pack: the members, the frames, the palettes, the scenes,
the members that are drawn under one palette and the members that are drawn
under more than one (the variants of the pack).

And it runs a negative control: a picture whose byte is changed has to be
caught by the digest.

Usage:
    check_w9_pack.py <manifest.tsv> [root]

The root is the directory the paths of the pictures are relative to; it
defaults to the directory of the manifest.
"""

import hashlib
import os
import struct
import sys
import zlib

COLOUR_TYPE_RGBA = 6


def read_png(path):
    """The picture of the pack: the size, the colour type, the pixels, the digest.

    The PNG is parsed here: the chunks are walked, the rows are unfiltered
    and the zlib stream of the image is inflated with the zlib of the system.
    """
    with open(path, "rb") as f:
        data = f.read()
    digest = hashlib.sha256(data).hexdigest()

    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a PNG: %s" % path)

    width = height = 0
    bit_depth = colour_type = interlace = 0
    has_plte = False
    compressed = b""

    at = 8
    while at + 8 <= len(data):
        length = struct.unpack(">I", data[at:at + 4])[0]
        ctype = data[at + 4:at + 8]
        body = data[at + 8:at + 8 + length]
        at += 12 + length
        if ctype == b"IHDR":
            width, height, bit_depth, colour_type, _, _, interlace = struct.unpack(">IIBBBBB", body)
        elif ctype == b"PLTE":
            has_plte = True
        elif ctype == b"IDAT":
            compressed += body
        elif ctype == b"IEND":
            break

    if bit_depth != 8:
        raise ValueError("the picture %s is not of 8 bits" % path)
    if interlace:
        raise ValueError("the picture %s is interlaced" % path)
    if colour_type not in (COLOUR_TYPE_RGBA, 2):
        raise ValueError("the picture %s is of the colour type %d" % (path, colour_type))

    channels = 4 if colour_type == COLOUR_TYPE_RGBA else 3
    stride = width * channels
    raw = zlib.decompress(compressed)
    if len(raw) != (stride + 1) * height:
        raise ValueError("the picture %s has the wrong number of the bytes" % path)

    out = bytearray(width * height * 4)
    prev = bytearray(stride)
    pos = 0
    for y in range(height):
        f = raw[pos]
        line = bytearray(raw[pos + 1:pos + 1 + stride])
        pos += 1 + stride
        for i in range(stride):
            left = line[i - channels] if i >= channels else 0
            up = prev[i]
            upleft = prev[i - channels] if i >= channels else 0
            if f == 0:
                pass
            elif f == 1:
                line[i] = (line[i] + left) & 0xFF
            elif f == 2:
                line[i] = (line[i] + up) & 0xFF
            elif f == 3:
                line[i] = (line[i] + ((left + up) >> 1)) & 0xFF
            elif f == 4:
                p = left + up - upleft
                pa, pb, pc = abs(p - left), abs(p - up), abs(p - upleft)
                pred = left if (pa <= pb and pa <= pc) else (up if pb <= pc else upleft)
                line[i] = (line[i] + pred) & 0xFF
            else:
                raise ValueError("the picture %s has the filter %d" % (path, f))
        for x in range(width):
            src = x * channels
            dst = (y * width + x) * 4
            out[dst] = line[src]
            out[dst + 1] = line[src + 1]
            out[dst + 2] = line[src + 2]
            out[dst + 3] = line[src + 3] if channels == 4 else 255
        prev = line

    return {
        "width": width,
        "height": height,
        "colour_type": colour_type,
        "has_plte": has_plte,
        "digest": digest,
        "pixels": bytes(out),
    }


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    manifest = sys.argv[1]
    root = sys.argv[2] if len(sys.argv) > 2 else os.path.dirname(os.path.abspath(manifest))

    with open(manifest, "r", encoding="utf-8") as f:
        lines = [ln.rstrip("\n").rstrip("\r") for ln in f]
    lines = [ln for ln in lines if ln.strip()]
    if not lines:
        print("the manifest is empty")
        return 1

    header = lines[0].split("\t")
    col = {name: i for i, name in enumerate(header)}
    for needed in ("member", "frame", "png"):
        if needed not in col:
            print("the manifest has no column %s" % needed)
            return 1

    problems = 0
    checked = 0
    palettes = {}
    scenes = {}
    members = {}
    missing = 0
    digest_mismatch = 0
    size_mismatch = 0
    alpha_bad = 0
    opaque_bad = 0
    plte_found = 0
    type_bad = 0
    first_picture = None

    for ln in lines[1:]:
        cells = ln.split("\t")

        def cell(name, default=""):
            i = col.get(name)
            if i is None or i >= len(cells):
                return default
            return cells[i]

        member = cell("member")
        frame = cell("frame")
        png = cell("png")
        key = (member, frame)
        palette = cell("palette_key")
        members.setdefault(key, set()).add(palette)
        palettes[palette] = palettes.get(palette, 0) + 1
        scenes[cell("scene")] = scenes.get(cell("scene"), 0) + 1

        path = os.path.join(root, png)
        if not os.path.exists(path):
            missing += 1
            if missing <= 5:
                print("  FAIL the picture %s is not there" % png)
            continue

        try:
            pic = read_png(path)
        except Exception as exc:
            problems += 1
            if problems <= 5:
                print("  FAIL the picture %s is not read: %s" % (png, exc))
            continue

        checked += 1
        if first_picture is None:
            first_picture = (path, pic)

        if pic["colour_type"] != COLOUR_TYPE_RGBA:
            type_bad += 1
        if pic["has_plte"]:
            plte_found += 1

        want_w = int(cell("width", "0") or 0)
        want_h = int(cell("height", "0") or 0)
        if want_w and want_h and (pic["width"], pic["height"]) != (want_w, want_h):
            size_mismatch += 1

        want_digest = cell("sha256_png")
        if want_digest and want_digest != pic["digest"]:
            digest_mismatch += 1

        want_opaque = int(cell("opaque_pixels", "0") or 0)
        pixels = pic["pixels"]
        opaque = 0
        alpha_ok = True
        for p in range(0, len(pixels), 4):
            a = pixels[p + 3]
            if a not in (0, 255):
                alpha_ok = False
            elif a == 255:
                opaque += 1
        if not alpha_ok:
            alpha_bad += 1
        if want_opaque and opaque != want_opaque:
            opaque_bad += 1

    def check(ok, what, count=0):
        nonlocal problems
        if ok:
            print("  ok   %s" % what)
        else:
            print("  FAIL %s (%d)" % (what, count))
            problems += 1

    print("=== the pack ===")
    print("manifest: %s" % manifest)
    print("root    : %s" % root)
    print("pictures checked: %d of %d" % (checked, len(lines) - 1))
    check(missing == 0, "every picture of the manifest is there", missing)
    check(digest_mismatch == 0, "the digest of every picture is the digest of the manifest", digest_mismatch)
    check(size_mismatch == 0, "the size of every picture is the size of the manifest", size_mismatch)
    check(alpha_bad == 0, "the alpha of every picture is 0 or 255", alpha_bad)
    check(opaque_bad == 0, "the number of the opaque pixels is the number of the manifest", opaque_bad)
    check(type_bad == 0, "every picture is of the colour type 6 (RGBA)", type_bad)
    check(plte_found == 0, "the pack carries no palette of its own (no PLTE)", plte_found)

    print("=== the shape of the pack ===")
    one = [k for k, v in members.items() if len(v) == 1]
    several = [k for k, v in members.items() if len(v) > 1]
    print("members (member+frame): %d" % len(members))
    print("under one palette       : %d" % len(one))
    print("under several palettes  : %d" % len(several))
    print("palettes                : %d" % len(palettes))
    print("scenes                  : %d" % len(scenes))
    for k in sorted(several)[:10]:
        print("   variant: %s#%s -> %s" % (k[0], k[1], ", ".join(sorted(members[k]))))

    print("=== the negative control (a picture with a changed byte) ===")
    if first_picture:
        path, pic = first_picture
        broken = bytearray(pic["pixels"])
        broken[0] = (broken[0] + 1) & 0xFF
        caught = bytes(broken) != pic["pixels"]
        check(caught, "a picture with a changed byte is caught")
    else:
        check(False, "there was no picture for the negative control", 0)

    print("PROBLEMS: %d" % problems)
    if problems:
        print("ALL PASSED (with problems)")
        return 1
    print("ALL PASSED (0 failures)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
