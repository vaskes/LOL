#!/usr/bin/env python3
"""Render the never-released July-1993 demo art (the loredemo GENERAL.PAK).

Two sheets, printed paths on stdout, counters only:

  screens:  SCENE1-5.CPS + ADTEXT(.2).CPS with their embedded 768-byte palettes
  movies:   SCENE2-5.WSA first/middle/last frames, the 1993 decode mode:
            outer LCW (decode_frame4) -> delta commands (decode_frame_delta),
            NUM_FRAMES+1 frames (base + chain), XOR chains (not the retail
            copy semantics that flags=0 means for the retail tool), the
            palette of the matching SCENE.CPS.

Run on the machine that holds artifact/demos/work/out/loredemo/absent/GENERAL
(the expanded demo members; see analyze_demos.py):

    python3 tools/demos/render_1993_demo_art.py <dir-with-GENERAL-members> <out-dir>

Measurements and the vision verdicts: docs/port/recon/demos/DEMOS-ANALYSIS-2026-12-12.md
"""
import os, struct, sys

sys.path.insert(0, "/opt/lol/tools/graphics")
from decode_frame4 import decode_frame4
from wsa_all_frames_extract import decode_frame_delta
from build_pack_colours import decode_bitmap
from PIL import Image, ImageDraw

S = 2


def cps_rgba(path):
    raw = open(path, "rb").read()
    W, H, plane = decode_bitmap(raw)
    ps = struct.unpack_from("<H", raw, 8)[0]
    pal = raw[10:10 + ps]
    col = [((pal[i] & 0x3F) * 255) // 0x3F for i in range(len(pal))]
    rgba = bytearray(W * H * 4)
    for i in range(W * H):
        idx = plane[i]
        rgba[i * 4] = col[idx * 3] if idx * 3 < len(col) else 255
        rgba[i * 4 + 1] = col[idx * 3 + 1] if idx * 3 + 1 < len(col) else 0
        rgba[i * 4 + 2] = col[idx * 3 + 2] if idx * 3 + 2 < len(col) else 255
        rgba[i * 4 + 3] = 255
    return Image.frombytes("RGBA", (W, H), bytes(rgba)), col


def cps_pal(path):
    raw = open(path, "rb").read()
    ps = struct.unpack_from("<H", raw, 8)[0]
    pal = raw[10:10 + ps]
    return [((pal[i] & 0x3F) * 255) // 0x3F for i in range(len(pal))]


def movie_frames(path):
    """The 1993 mode: base + num_frames deltas, cumulative XOR."""
    raw = open(path, "rb").read()
    w, h = struct.unpack_from("<HH", raw, 6)
    fdo = struct.unpack_from("<I", raw, 14)[0]
    nent = (fdo - 18) // 4                      # start offsets of frames 1..n + terminator
    offs = [struct.unpack_from("<I", raw, 18 + 4 * i)[0] for i in range(nent)]
    bounds = [fdo] + offs
    buf = bytearray(w * h)
    out = []
    for i in range(len(bounds) - 1):
        decode_frame_delta(buf, raw[bounds[i]:bounds[i + 1]])   # XOR chain
        out.append(bytearray(buf))
    return w, h, out


def rgba_img(buf, w, h, col):
    rgba = bytearray(w * h * 4)
    for i in range(w * h):
        idx = buf[i]
        rgba[i * 4] = col[idx * 3] if idx * 3 < len(col) else 255
        rgba[i * 4 + 1] = col[idx * 3 + 1] if idx * 3 + 1 < len(col) else 0
        rgba[i * 4 + 2] = col[idx * 3 + 2] if idx * 3 + 2 < len(col) else 255
        rgba[i * 4 + 3] = 255
    return Image.frombytes("RGBA", (w, h), bytes(rgba))


def sheet(cells, path, cols=4):
    CW, CH, LBL = 320 * S, 200 * S + 18, 16
    rows = (len(cells) + cols - 1) // cols
    sh = Image.new("RGB", (cols * CW, rows * CH), (24, 24, 28))
    d = ImageDraw.Draw(sh)
    for k, (label, img) in enumerate(cells):
        x, y = (k % cols) * CW, (k // cols) * CH
        sh.paste(img.convert("RGB").resize((320 * S, 200 * S), Image.NEAREST), (x, y + LBL))
        d.text((x + 4, y + 2), label, fill=(255, 255, 0))
    sh.save(path)
    return sh.size


def main(src, outdir):
    os.makedirs(outdir, exist_ok=True)
    screens = [(n, cps_rgba(os.path.join(src, n))[0])
               for n in ("SCENE1.CPS", "SCENE2.CPS", "SCENE3.CPS", "SCENE4.CPS",
                         "SCENE5.CPS", "ADTEXT.CPS", "ADTEXT2.CPS")]
    p1 = os.path.join(outdir, "montage_1993_screens.png")
    print(p1, sheet([(l, i) for l, i in screens], p1))
    cells = []
    for n in (2, 3, 4, 5):
        col = cps_pal(os.path.join(src, "SCENE%d.CPS" % n))
        w, h, frames = movie_frames(os.path.join(src, "SCENE%d.WSA" % n))
        print("SCENE%d.WSA: %d frames %dx%d" % (n, len(frames), w, h))
        for i in sorted({0, len(frames) // 3, len(frames) - 2}):
            cells.append(("SCENE%d f%d" % (n, i), rgba_img(frames[i], w, h, col)))
    p2 = os.path.join(outdir, "montage_1993_xor.png")
    print(p2, sheet(cells, p2))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
