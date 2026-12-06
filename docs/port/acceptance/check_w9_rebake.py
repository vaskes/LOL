#!/usr/bin/env python3
"""Mavis, independent verification of the W9 re-bake of corr39.

Reads the committed manifest of the executor, checks every PNG of it with a
minimal PNG reader (no PIL), composites every frame onto the screen of the
old port and counts the differing pixels itself.  Then the negative control:
the same frame re-expanded under a different base palette must differ.
"""
import binascii, hashlib, os, struct, sys, zlib

REPO = os.environ.get("LOL_REPO", "/workspace/lol")
RUN = os.environ.get("LOL_RUN", "/workspace/w7b/run/w9")
MANIFEST = os.path.join(REPO, "docs/port/rebake/manifest.tsv")

SHOTS = {
    "chargen":   os.path.join(RUN, "shots/chargen.bmp"),
    "keep":      os.path.join(RUN, "shots/keep.bmp"),
    "scene3":    os.path.join(RUN, "scene3/keep218.bmp"),
    "scene3b":   os.path.join(RUN, "scene3b/keep218.bmp"),
    "sw2_30000": os.environ.get("LOL_SW2", "/workspace/w7b/run/sw2_30000.png"),
}
PAL_DIRS = [os.path.join(RUN, "pal2"), os.path.join(RUN, "scene3/pal"), os.path.join(RUN, "scene3b/pal")]


def read_png_any(path):
    """Minimal reader: 8 bit, colour type 2 (RGB) or 6 (RGBA), non interlaced."""
    w, h, px = read_png_rgba(path, any_type=True)
    return w, h, px


def read_png_rgba(path, any_type=False):
    """Minimal reader: 8 bit, colour type 6 (RGBA), non interlaced."""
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
    if any_type:
        assert depth == 8 and colour in (2, 6) and comp == 0 and filt == 0 and inter == 0, \
            "not RGB/RGBA8 non interlaced: %r" % (hdr,)
    else:
        assert (depth, colour, comp, filt, inter) == (8, 6, 0, 0, 0), "not RGBA8 non interlaced: %r" % (hdr,)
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
                line[i] = (line[i] + line[i - 4]) & 0xFF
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


def load_screen(path):
    """The port writes a BMP; some of the files carry a .png name."""
    with open(path, "rb") as fh:
        magic = fh.read(2)
    if magic == b"BM":
        return read_bmp(path)
    return read_png_any(path)


def read_bmp(path):
    """24 bit BMP, bottom up."""
    raw = open(path, "rb").read()
    (off,) = struct.unpack("<I", raw[10:14])
    w, h = struct.unpack("<ii", raw[18:26])
    bpp, = struct.unpack("<H", raw[28:30])
    assert bpp == 24, "bmp is %d bit" % bpp
    flip = h > 0
    h = abs(h)
    stride = (w * 3 + 3) & ~3
    rows = []
    for y in range(h):
        r = off + (h - 1 - y) * stride if flip else off + y * stride
        row = bytearray()
        for x in range(w):
            b, g, rr = raw[r + x * 3], raw[r + x * 3 + 1], raw[r + x * 3 + 2]
            row += bytes((rr, g, b))
        rows.append(bytes(row))
    return w, h, rows


def palette_by_sha(sha):
    for d in PAL_DIRS:
        if not os.path.isdir(d):
            continue
        for name in sorted(os.listdir(d)):
            p = os.path.join(d, name)
            if os.path.getsize(p) != 768:
                continue
            if hashlib.sha256(open(p, "rb").read()).hexdigest() == sha:
                return p
    return None


def expand(pal_path, rgb=None):
    """The dump of the host palette is already the 8 bit form of the host."""
    pal = open(pal_path, "rb").read()
    return [bytes(pal[i * 3:i * 3 + 3]) for i in range(256)]


def main():
    rows = [l.rstrip("\n").split("\t") for l in open(MANIFEST)]
    head, rows = rows[0], rows[1:]
    idx = {name: i for i, name in enumerate(head)}
    print("manifest: %d rows, columns %d" % (len(rows), len(head)))
    print("columns:", head)

    shots = {}
    for name, path in SHOTS.items():
        if os.path.exists(path):
            shots[name] = load_screen(path)
            print("screen %-8s %dx%d loaded" % (name, shots[name][0], shots[name][1]))

    pals = {}
    total_frames = total_pixels = total_diff = 0
    bad = []
    for r in rows:
        scene = r[idx["scene"]]
        png_rel = os.path.join("docs/port/rebake", r[idx["png"]])
        png_abs = os.path.join(REPO, png_rel)
        if not os.path.exists(png_abs):
            bad.append("no png %s" % png_rel); continue
        data = open(png_abs, "rb").read()
        sha = hashlib.sha256(data).hexdigest()
        if sha != r[idx["sha256_png"]]:
            bad.append("sha mismatch %s" % png_rel); continue
        w, h, px = read_png_rgba(png_abs)
        if (w, h) != (int(r[idx["width"]]), int(r[idx["height"]])):
            bad.append("size mismatch %s" % png_rel); continue
        opq = sum(1 for i in range(w * h) if px[i * 4 + 3] == 255)
        if opq != int(r[idx["opaque_pixels"]]):
            bad.append("opaque %s: %d != %s" % (png_rel, opq, r[idx["opaque_pixels"]]))
        # the colour of every pixel must be a colour of the palette of the scene
        pal_path = pals.get(r[idx["palette_key"]])
        if pal_path is None:
            pal_path = palette_by_sha(r[idx["sha256_palette"]])
            if pal_path is None:
                bad.append("no palette file for %s" % r[idx["palette_key"]]); continue
            pals[r[idx["palette_key"]]] = pal_path
        allowed = set(expand(pal_path, None)[i] for i in range(256))
        bad_rgb = sum(1 for i in range(w * h) if px[i * 4:i * 4 + 3] not in allowed)
        if bad_rgb:
            bad.append("colours outside the palette: %s (%d)" % (png_rel, bad_rgb))
        # composite onto the screen of the old port and count the differences
        if scene not in shots:
            bad.append("no screen for scene %s" % scene); continue
        sw, sh, srows = shots[scene]
        x, y = int(r[idx["x"]]), int(r[idx["y"]])
        diff = 0
        for yy in range(h):
            srow = srows[y + yy]
            for xx in range(w):
                o = (yy * w + xx) * 4
                if px[o + 3] != 255:
                    continue
                s = (x + xx) * 3
                if srow[s:s + 3] != px[o:o + 3]:
                    diff += 1
        total_frames += 1; total_pixels += opq; total_diff += diff
        if diff != int(r[idx["diff_pixels"]]):
            bad.append("diff %s: mine %d != claimed %s" % (png_rel, diff, r[idx["diff_pixels"]]))
        print("  %-8s %-14s f%-4s %3dx%-3d x=%3d y=%3d opaque=%4d diff=%d" %
              (scene, r[idx["member"]], r[idx["frame"]], w, h, x, y, opq, diff))

    print()
    print("MY COUNT: frames=%d pixels_compared=%d differences=%d" % (total_frames, total_pixels, total_diff))
    print("claimed in the manifest: diff_pixels sum = %d" % sum(int(r[idx["diff_pixels"]]) for r in rows))
    print("problems:", len(bad))
    for b in bad[:20]:
        print("   -", b)

    # the negative control: re-expand the frames of the third scene under another
    # base palette and count the differences again.  A comparison that cannot
    # tell the palettes apart proves nothing.
    print()
    print("=== negative control: the same frames under another base palette ===")
    other = None
    for key in ("pub218", "pub23", "pub236"):
        cand = os.path.join(RUN, "pal2", "pal." + key[3:])
        if os.path.exists(cand):
            other = cand; break
    if other is None:
        print("no second palette found"); return 1
    print("second palette:", other)
    pal2 = expand(other, None)
    ctrl = 0
    for r in rows:
        if r[idx["scene"]] not in ("scene3b",):
            continue
        png_abs = os.path.join(REPO, "docs/port/rebake", r[idx["png"]])
        w, h, px = read_png_rgba(png_abs)
        sw, sh, srows = shots[r[idx["scene"]]]
        x, y = int(r[idx["x"]]), int(r[idx["y"]])
        first = expand(pals[r[idx["palette_key"]]], None)
        rev = {}
        for i in range(256):
            rev.setdefault(first[i], i)
        for yy in range(h):
            srow = srows[y + yy]
            for xx in range(w):
                o = (yy * w + xx) * 4
                if px[o + 3] != 255:
                    continue
                j = rev.get(px[o:o + 3])
                if j is None:
                    ctrl += 1; continue
                s = (x + xx) * 3
                if srow[s:s + 3] != pal2[j]:
                    ctrl += 1
    print("frames of the third scene under the second palette: %d differing pixels" % ctrl)
    return 0


if __name__ == "__main__":
    sys.exit(main())
