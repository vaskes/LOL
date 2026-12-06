#!/usr/bin/env python3
"""Build the pack of the PNGs of the game in true colour.

The pack holds one PNG per frame of every member of the PAK corpus (the SHP
and the WSA), baked under the palette that was measured at run time for the
member (the census of the draws, ``tools/graphics/analyze_draw_census.py``).

The shape of the pack follows the measurement:

  * a member that is drawn under one palette keeps one PNG per frame, in
    ``SHP/<MEMBER>/frame_000.png``;
  * a member that is drawn under more than one palette keeps one PNG per
    frame and per palette key, in ``SHP/<MEMBER>/<KEY>/frame_000.png``.

Every PNG is of the colour type 6 (RGBA8): the RGB is the colour of the
entry of the palette that the index of the pixel names, the A is the mask
of the transparency of the figure (the index 0 is transparent, every other
index is opaque).  There is no PLTE, no index plane and no palette file in
the pack.

The manifest of the pack carries one row per PNG:

    pak  member  frame  palette_key  png  width  height
    sha256_png  sha256_palette  opaque_pixels  x_add  y_add
    tool  tool_commit

`x_add` and `y_add` are the offset of the origin of the frame inside the
rectangle of the frame: an animation carries that offset in its header and
the port draws the frame at that offset, so the runtime needs it to put the
picture of the pack where the port puts the frame.

Usage:
    python3 tools/graphics/build_pack.py --pak-dir game/_iso/DATA \\
        --census <dir of the census> --palette-dir <dir of the dumps> \\
        --out <dir of the pack>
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

from pak_indexer import build_index  # noqa: E402
from shp_renderer import (  # noqa: E402
    apply_color_table,
    parse_shp,
    strip_cps_container,
)
from wsa_all_frames_extract import extract_all_frames  # noqa: E402

TOOL_NAME = "tools/graphics/build_pack.py"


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


def read_palette(path):
    """Read a 768 byte host palette dump into a list of 256 (r, g, b)."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        raise ValueError("%s: %d bytes, expected 768" % (path, len(data)))
    return data, [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


def frame_rgba(pixels, width, height, palette):
    """The RGB of every pixel under the palette, the A is the mask."""
    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = pixels[i]
        if idx == 0:
            continue
        r, g, b = palette[idx] if idx < len(palette) else (255, 0, 255)
        o = i * 4
        rgba[o] = r
        rgba[o + 1] = g
        rgba[o + 2] = b
        rgba[o + 3] = 255
    return bytes(rgba)


def decode_member(raw):
    """Decode one member into the list of its frames (the indices).

    Returns (kind, frames) where a frame is (width, height, pixels).  The
    WSA member is tried first: its header is the number of the frames.
    """
    result = extract_all_frames(raw)
    if result is not None:
        header, frames, _palette = result
        out = []
        for frame in frames:
            out.append((header["width"], header["height"], frame))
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
        pixels = apply_color_table(frame["pixels"], frame["color_table"])
        out.append((frame["width"], frame["height"], pixels))
    return "SHP", out


def member_own_palette(raw):
    """The palette of the member itself, if it carries one (a WSA member)."""
    result = extract_all_frames(raw)
    if result is None:
        return None
    _header, _frames, palette = result
    if palette is None:
        return None
    return palette


def member_add(raw):
    """The place of the frame of a member inside the rectangle of the frame.

    An animation carries the offset of its origin in its header
    (``x_add``, ``y_add``), and the port draws the frame of the animation
    at that offset (WSAMovie_v2::displayFrame).  A shape has no such
    offset: the port draws the content of the shape at the place of the
    shape itself.

    The pack holds the whole rectangle of the frame, so the runtime needs
    the offset to put the picture of the pack where the port puts the
    frame.
    """
    from wsa_all_frames_extract import parse_wsa_header

    header = parse_wsa_header(raw)
    if header is None:
        return 0, 0
    return int(header.get("x_add", 0)), int(header.get("y_add", 0))


def member_own_palette(raw):
    """The palette of a WSA member that carries one, in the 8 bit form.

    The palette of the file is 6 bit (the VGA form).  The port expands it
    when it hands it over to the host: (v * 0xFF) / 0x3F (the expansion of
    Screen::setScreenPalette, screen.cpp).  The bytes of the member are
    masked with 0x3F when they are read (Palette::loadVGAPalette).
    """
    from wsa_all_frames_extract import parse_wsa_header

    header = parse_wsa_header(raw)
    if header is None or header["palette_size"] != 0x300:
        return None

    offset = header["palette_offset"]
    pal = raw[offset:offset + 0x300]
    if len(pal) != 0x300:
        return None

    return bytes(((v & 0x3F) * 0xFF) // 0x3F for v in pal)


def read_members(census_dir):
    """The members of the pack and the palette keys of every one of them."""
    path = os.path.join(census_dir, "members.tsv")
    members = []
    with open(path) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        idx = {name: i for i, name in enumerate(head)}
        for line in handle:
            row = line.rstrip("\n").split("\t")
            keys = [k for k in row[idx["keys"]].split(",") if k]
            members.append({
                "member": row[idx["member"]],
                "kind": row[idx["kind"]],
                "frames": int(row[idx["frames"]]),
                "keys": keys,
                "draws": int(row[idx["draws"]]),
                "state": row[idx["state"]],
            })
    return members


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--census", required=True, help="the directory of the census")
    parser.add_argument("--palette-dir", required=True, help="the dumps of the palette")
    parser.add_argument("--out", required=True, help="the directory of the pack")
    parser.add_argument("--index", default=None)
    parser.add_argument("--extra-pak-dir", default=None,
                        help="another layer of the game (the layer of the language)")
    parser.add_argument("--key-prefix", default="pub",
                        help="the prefix of the keys of the palettes of this pack")
    parser.add_argument("--only-drawn", action="store_true",
                        help="to build only the members the census has seen drawn")
    parser.add_argument("--append", action="store_true",
                        help="to add the rows to the manifest of the pack, not to write it")
    parser.add_argument("--skip-existing", action="store_true",
                        help="to build only the members the pack does not have yet")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))
    if args.extra_pak_dir:
        from pak_indexer import merge_layer
        merge_layer(index, args.extra_pak_dir)

    # the palette of every key
    palettes = {}
    for name in sorted(os.listdir(args.palette_dir)):
        if not name.startswith("pal."):
            continue
        path = os.path.join(args.palette_dir, name)
        if os.path.getsize(path) != 768:
            continue
        key = "%s%s" % (args.key_prefix, name[4:])
        data, colors = read_palette(path)
        palettes[key] = {"sha256": sha256_bytes(data), "colors": colors, "path": path}

    # the palettes of the keys that are not the dump of a publication: the
    # palette of the title screen ("title").  The palette of a member that
    # carries one ("own") is read out of the member itself.
    census_pal_dir = os.path.join(args.census, "palettes")
    if os.path.isdir(census_pal_dir):
        for name in sorted(os.listdir(census_pal_dir)):
            if not name.endswith(".pal") or name.startswith("own."):
                continue
            path = os.path.join(census_pal_dir, name)
            if os.path.getsize(path) != 768:
                continue
            key = name[:-4]
            data, colors = read_palette(path)
            palettes[key] = {"sha256": sha256_bytes(data), "colors": colors, "path": path}

    # the members of the PAK corpus.  A member that is in the corpus and
    # in a layer of it is the member of the corpus: the corpus is the game
    # itself, the layer only adds the members the corpus does not have.
    pak_of = {}
    raw_of = {}
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            name = entry["name"].upper()
            if not (name.endswith(".SHP") or name.endswith(".WSA")):
                continue
            if name in raw_of:
                continue
            pak_of[name] = pak
            path = info.get("path") or os.path.join(args.pak_dir, pak)
            with open(path, "rb") as handle:
                handle.seek(entry["offset"])
                raw_of[name] = handle.read(entry["size"])

    members = read_members(args.census)
    if args.only_drawn:
        members = [m for m in members if m["draws"] > 0]
    if args.skip_existing:
        # the members the pack has already are not built again: the pack
        # keeps the pictures it has, and the rows of the manifest that go
        # with them.
        known = set()
        manifest_path = os.path.join(args.out, "manifest.tsv")
        if os.path.exists(manifest_path):
            with open(manifest_path) as handle:
                handle.readline()
                for line in handle:
                    row = line.rstrip("\n").split("\t")
                    if len(row) > 1:
                        known.add(row[1])
        members = [m for m in members if m["member"] not in known]
    os.makedirs(args.out, exist_ok=True)

    tool_commit = subprocess.run(
        ["git", "rev-parse", "HEAD"], stdout=subprocess.PIPE,
        cwd=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    ).stdout.decode().strip()

    rows = []
    errors = 0
    png_count = 0
    bytes_total = 0

    for entry in members:
        member = entry["member"]
        raw = raw_of.get(member)
        if raw is None:
            print("ERROR: %s is not in the corpus" % member, file=sys.stderr)
            errors += 1
            continue

        kind, frames = decode_member(raw)
        if frames is None:
            print("ERROR: %s does not decode" % member, file=sys.stderr)
            errors += 1
            continue

        x_add, y_add = member_add(raw)

        keys = entry["keys"]
        if not keys:
            print("ERROR: %s has no palette key" % member, file=sys.stderr)
            errors += 1
            continue

        for key in keys:
            if key == "own":
                pal_bytes = member_own_palette(raw)
                if pal_bytes is None:
                    print("ERROR: %s carries no palette of its own" % member, file=sys.stderr)
                    errors += 1
                    continue
                colors = [(pal_bytes[i * 3], pal_bytes[i * 3 + 1], pal_bytes[i * 3 + 2])
                          for i in range(256)]
                pal_sha = sha256_bytes(pal_bytes)
            else:
                if key not in palettes:
                    print("ERROR: the palette %s of %s is not known" % (key, member), file=sys.stderr)
                    errors += 1
                    continue
                colors = palettes[key]["colors"]
                pal_sha = palettes[key]["sha256"]

            for frame_no, frame in enumerate(frames):
                if frame is None:
                    continue
                width, height, pixels = frame
                rgba = frame_rgba(pixels, width, height, colors)
                data = png_bytes(width, height, rgba)

                if len(keys) == 1 and not args.append:
                    rel = os.path.join(kind, member, "frame_%03d.png" % frame_no)
                else:
                    # the pack that is appended to keeps the pictures of the
                    # members that are in it: the key is in the path of every
                    # picture that is added.
                    rel = os.path.join(kind, member, key, "frame_%03d.png" % frame_no)
                path = os.path.join(args.out, rel)
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "wb") as handle:
                    handle.write(data)

                opaque = sum(1 for i in range(width * height) if rgba[i * 4 + 3] == 255)
                rows.append([
                    pak_of[member], member, str(frame_no), key, rel,
                    str(width), str(height), sha256_bytes(data), pal_sha,
                    str(opaque), str(x_add), str(y_add), TOOL_NAME, tool_commit,
                ])
                png_count += 1
                bytes_total += len(data)

        print("%-16s %-4s %4d frames  %s" % (member, kind, len(frames), ", ".join(keys)))

    header = ["pak", "member", "frame", "palette_key", "png", "width", "height",
              "sha256_png", "sha256_palette", "opaque_pixels", "x_add", "y_add",
              "tool", "tool_commit"]
    manifest = os.path.join(args.out, "manifest.tsv")
    old_rows = []
    if args.append and os.path.exists(manifest):
        with open(manifest) as handle:
            handle.readline()
            for line in handle:
                line = line.rstrip("\n")
                if line:
                    old_rows.append(line.split("\t"))
    with open(manifest, "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in old_rows:
            handle.write("\t".join(row) + "\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")

    summary = {
        "tool": TOOL_NAME,
        "tool_commit": tool_commit,
        "members": len(members),
        "frames": len({(r[1], r[2]) for r in rows}),
        "pngs": png_count,
        "png_bytes": bytes_total,
        "manifest_rows": len(rows),
        "errors": errors,
        "the_palette_keys": sorted(palettes.keys()),
    }
    with open(os.path.join(args.out, "summary.json"), "w") as handle:
        json.dump(summary, handle, indent=1, sort_keys=True)

    print("the pack: %d members, %d PNGs, %d bytes, %d rows of the manifest, %d errors" %
          (summary["members"], png_count, bytes_total, len(rows), errors))
    print("the manifest: %s" % manifest)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
