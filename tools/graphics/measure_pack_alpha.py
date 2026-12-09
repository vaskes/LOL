#!/usr/bin/env python3
"""Measure the transparent pixels of the frames of the pack of the PNGs.

The frames of a WSA member of the pack hold the picture of the frame: the
pixels of the index 0 of the member are transparent (the alpha is zero).
The measure tells how many pixels of the frames the pack does not draw.
"""

import os
import struct
import sys
import zlib


def read_png_rgba(path):
    raw = open(path, "rb").read()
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
    assert depth == 8 and colour in (2, 6), "not RGB/RGBA8: %r" % (hdr,)
    data = zlib.decompress(idat)
    bpp = 4 if colour == 6 else 3
    stride = w * bpp
    out = bytearray(h * stride)
    prev = bytearray(stride)
    p = 0
    for y in range(h):
        ft = data[p]
        p += 1
        line = bytearray(data[p:p + stride])
        p += stride
        if ft == 1:
            for i in range(bpp, stride):
                line[i] = (line[i] + line[i - bpp]) & 0xFF
        elif ft == 2:
            for i in range(stride):
                line[i] = (line[i] + prev[i]) & 0xFF
        elif ft == 3:
            for i in range(stride):
                a = line[i - bpp] if i >= bpp else 0
                line[i] = (line[i] + ((a + prev[i]) >> 1)) & 0xFF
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
    return w, h, bytes(out)


def measure(directory):
    # the copy of a member for another container is in a directory of its
    # own: the frames of the member are the pictures of the directory.
    frames = sorted(name for name in os.listdir(directory) if name.endswith(".png"))
    total = 0
    transparent = 0
    for name in frames:
        w, h, px = read_png_rgba(os.path.join(directory, name))
        for i in range(3, len(px), 4):
            total += 1
            if px[i] == 0:
                transparent += 1
    return len(frames), total, transparent


def main(argv):
    pack = argv[1] if len(argv) > 1 else "game/graphics/png"
    members = argv[2:] if len(argv) > 2 else None
    root = os.path.join(pack, "WSA")
    names = sorted(os.listdir(root)) if os.path.isdir(root) else []
    if members:
        names = [n for n in names if n in members]
    worst = []
    for name in names:
        frames, total, transparent = measure(os.path.join(root, name))
        share = 100.0 * transparent / max(total, 1)
        worst.append((share, name, frames, transparent, total))
    worst.sort(reverse=True)
    print("the members of the WSA: %d" % len(names))
    for share, name, frames, transparent, total in worst[:20]:
        print("  %-16s %4d frames, %8d transparent of %9d pixels (%.3f%%)" %
              (name, frames, transparent, total, share))
    clean = [w for w in worst if w[0] == 0.0]
    print("the members without a transparent pixel: %d of %d" % (len(clean), len(worst)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
