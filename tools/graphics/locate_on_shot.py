#!/usr/bin/env python3
"""Locate the assets of the pack that are visible on a screenshot of the port.

The port draws a shape into an indexed page and the palette of the screen is
applied when the page is copied to the surface, so the pixels of a screenshot
are the palette entries of the indices of the shape.

The tool renders every frame of every member of the pack under a palette and
looks for the frames whose pixels are on the screenshot: it takes the rarest
colour of the frame, takes the places of that colour on the screenshot and
checks the whole frame there.

Usage:
    python3 tools/graphics/locate_on_shot.py --pak-dir DIR --shot FILE \\
        --palette DUMP --palette-key KEY [--member M] [--limit N]
"""

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pak_indexer import build_index  # noqa: E402
from shp_renderer import (  # noqa: E402
    apply_color_table,
    parse_shp,
    strip_cps_container,
)
from wsa_all_frames_extract import extract_all_frames  # noqa: E402


def member_frames(raw, palette):
    """Decode a member into a list of (width, height, indices).

    A shape member (SHP) is decoded with the reader of the port
    (tools/graphics/shp_renderer.py), an animation member (WSA) with the
    reader of the port (tools/graphics/wsa_all_frames_extract.py).  The
    animation that carries a palette of its own is drawn with it
    (lolcore/game/graphics/wsamovie.cpp:78 and :403), the other animation
    is drawn with the palette of the screen.

    The third value that is returned says whether the member carries a
    palette of its own: the key of the palette of such a member in the pack
    is "own", not the key of the screen.  The member carries one when its
    header says so (``palette_size``), not when the reader hands over the
    palette of the screen as the default.
    """
    extracted = extract_all_frames(raw, palette)
    if extracted is not None:
        header, frames, own_palette = extracted
        own = header["palette_size"] != 0
        use = own_palette if own else palette
        out = []
        for frame in frames:
            out.append((header["width"], header["height"], frame, use))
        return out, "WSA", own

    container, _is_cps = strip_cps_container(raw)
    parsed = parse_shp(container)
    if not parsed:
        return None, None, False
    out = []
    for frame in parsed:
        if frame is None:
            out.append(None)
            continue
        pixels = apply_color_table(frame["pixels"], frame["color_table"])
        out.append((frame["width"], frame["height"], pixels, palette))
    return out, "SHP", False


def read_palette(path):
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        raise ValueError("%s: %d bytes, expected 768" % (path, len(data)))
    return [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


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
    parser.add_argument("--member", action="append", default=[])
    parser.add_argument("--limit", type=int, default=0)
    parser.add_argument("--out", default=None)
    args = parser.parse_args(argv)

    import numpy as np
    from PIL import Image

    palette = read_palette(args.palette)
    screen = np.array(Image.open(args.shot).convert("RGB"))
    height, width = screen.shape[:2]
    flat = screen.reshape(-1, 3)
    key = flat[:, 0].astype(np.int32) * 65536 + flat[:, 1].astype(np.int32) * 256 + flat[:, 2]
    order = np.argsort(key, kind="stable")
    sorted_key = key[order]

    index = build_index(args.pak_dir)
    if args.member:
        names = args.member
    else:
        names = sorted({entry["name"].upper() for info in index["pak_files"].values()
                        for entry in info["entries"]
                        if entry["name"].upper().endswith((".SHP", ".WSA"))})

    found = []
    for name in names:
        pak, entry, raw = member_bytes(index, args.pak_dir, name)
        if raw is None:
            continue
        frames, kind, own = member_frames(raw, palette)
        if not frames:
            continue
        # the key of the palette of the member: the members that carry a
        # palette of their own are drawn with it, so their key is "own"
        key = "own" if own else args.palette_key
        for frame_no, item in enumerate(frames):
            if item is None:
                continue
            w, h, pixels, pal = item
            if w == 0 or h == 0 or w > width or h > height:
                continue
            opaque = [(i, pixels[i]) for i in range(w * h) if pixels[i] != 0]
            if len(opaque) < 40:
                continue
            rgb = np.array([pal[idx] for _i, idx in opaque], dtype=np.uint8)
            # the anchor: the colour of the frame that is the rarest on the shot
            colours, counts = np.unique(rgb, axis=0, return_counts=True)
            best = None
            for colour in colours:
                ck = int(colour[0]) * 65536 + int(colour[1]) * 256 + int(colour[2])
                lo = np.searchsorted(sorted_key, ck, "left")
                hi = np.searchsorted(sorted_key, ck, "right")
                if hi - lo == 0:
                    continue
                if best is None or (hi - lo) < best[0]:
                    best = (hi - lo, colour)
                    if hi - lo == 1:
                        break
            if best is None:
                continue
            ck = int(best[1][0]) * 65536 + int(best[1][1]) * 256 + int(best[1][2])
            lo = np.searchsorted(sorted_key, ck, "left")
            hi = np.searchsorted(sorted_key, ck, "right")
            positions = order[lo:hi]
            for pos in positions:
                py, px = divmod(int(pos), width)
                # the anchor pixel is the first frame pixel with that colour
                anchor = None
                for i, idx in opaque:
                    if tuple(pal[idx]) == tuple(best[1]):
                        anchor = (i, idx)
                        break
                if anchor is None:
                    continue
                ax, ay = anchor[0] % w, anchor[0] // w
                ox, oy = px - ax, py - ay
                if ox < 0 or oy < 0 or ox + w > width or oy + h > height:
                    continue
                sub = screen[oy:oy + h, ox:ox + w].reshape(-1, 3)
                diff = 0
                for i, idx in opaque:
                    if tuple(sub[i]) != tuple(pal[idx]):
                        diff += 1
                if diff == 0:
                    found.append({"member": entry["name"], "pak": pak, "kind": kind,
                                  "frame": frame_no, "x": ox, "y": oy,
                                  "width": w, "height": h, "opaque": len(opaque),
                                  "palette_key": key})
                    print("MATCH %-14s frame %-4d at %3d,%3d %dx%d opaque=%d %s %s"
                          % (entry["name"], frame_no, ox, oy, w, h, len(opaque), kind, key))
                    break
            if args.limit and len(found) >= args.limit:
                break
        if args.limit and len(found) >= args.limit:
            break

    print("matches: %d" % len(found))
    if args.out:
        with open(args.out, "w") as handle:
            json.dump(found, handle, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
