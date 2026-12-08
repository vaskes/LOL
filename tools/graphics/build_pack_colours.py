#!/usr/bin/env python3
"""Build the pack of the PNGs of the game in true colour.

The pack holds one PNG per frame of every member of the PAK corpus (the
SHP, the WSA and the CPS).  Every PNG is of the colour type 6 (RGBA8): the
RGB is the colour of the pixel, and the A is the mask of the transparency
of the figure (the index 0 is transparent, every other index is opaque).
There is no PLTE, no index plane and no palette file in the pack: the pack
holds no palette, and the picture of a figure does not depend on the
palette of the game.

The colour of a pixel is the colour of the entry of the palette that the
figure was drawn under:

  * a member that carries a palette of its own (a WSA member with the flag
    of the palette, a CPS) is baked with it: the picture of such a member
    is the same under every palette of the game;
  * the other members are baked with the palette of the scene in which the
    run drew them.  The palette is the one that was measured at run time
    (the census of the draws, the key of the palette of every member is in
    the file of the keys).

The manifest of the pack carries one row per PNG:

    pak  member  frame  png  width  height  sha256_png  x_add  y_add
    tool  tool_commit

`x_add` and `y_add` are the offset of the origin of the frame inside the
rectangle of the frame: an animation carries that offset in its header and
the port draws the frame at that offset, so the runtime needs it to put the
picture of the pack where the port puts the frame.

Usage:
    python3 tools/graphics/build_pack_colours.py --pak-dir game/_iso/DATA \\
        --keys docs/port/census/palette-keys.tsv \\
        --palette-dir docs/port/census/palettes \\
        --out game/graphics/png
"""

import argparse
import base64
import hashlib
import json
import os
import struct
import subprocess
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4, read_vga_palette  # noqa: E402
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from shp_renderer import apply_color_table, parse_shp, strip_cps_container  # noqa: E402
from wsa_port import WsaMember, looks_like_wsa  # noqa: E402

TOOL_NAME = "tools/graphics/build_pack_colours.py"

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


def read_palette(path):
    """Read a 768 byte host palette dump into a list of 256 (r, g, b)."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        raise ValueError("%s: %d bytes, expected 768" % (path, len(data)))
    return data, [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


def palette_digest(data):
    """The name of a palette: the digest of its bytes.

    The same digest as the one of the port (Screen::scenePaletteHash):
    the census of the draws names the palette that was in force at a draw
    by that digest, and the name does not depend on the number of the
    publication of the palette (the number lagged behind the draw, and the
    lag baked the figures of the beginning of a scene with the palette of
    the boot, which is empty).
    """
    h = 0x811c9dc5
    for b in data:
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return "%08x" % h


def palette_bytes(colors):
    """The bytes of a palette: 256 entries of three bytes."""
    out = bytearray()
    for r, g, b in colors:
        out += bytes((r & 0xFF, g & 0xFF, b & 0xFF))
    return bytes(out)


def palette_id(colors):
    """The name of a palette: the digest of its bytes."""
    return sha256_bytes(palette_bytes(colors))[:16]


def used_slots(frames):
    """The slots of the palette that the frames of a member use."""
    used = set()
    for frame in frames:
        if frame is None:
            continue
        used.update(frame[2])
    return used


def free_color(color, taken):
    """A colour near the given one that no slot of the palette has.

    The colour that is given to a slot that is moved out of the way must
    be a colour that the palette does not have: the runtime turns the
    colour of a pixel back into the index of the palette, and the index
    of a colour is the FIRST entry of the palette that has it.  A colour
    that the palette has somewhere else would be found there, and the
    figure would be drawn with the colour of another entry of the palette
    of the screen.
    """
    r, g, b = color
    for delta in range(1, 256):
        for candidate in (((r + delta) & 0xFF, g, b),
                          (r, (g + delta) & 0xFF, b),
                          (r, g, (b + delta) & 0xFF),
                          ((r - delta) & 0xFF, g, b),
                          (r, (g - delta) & 0xFF, b),
                          (r, g, (b - delta) & 0xFF)):
            if candidate != color and candidate not in taken:
                return candidate
    for i in range(256):
        candidate = (i, (i * 3) & 0xFF, (i * 7) & 0xFF)
        if candidate not in taken:
            return candidate
    for i in range(1, 256):
        candidate = ((i * 5) & 0xFF, (i * 11) & 0xFF, (i * 23) & 0xFF)
        if candidate not in taken:
            return candidate
    return color

def fix_palette(colors, used):
    """Make the colours of the used slots of a palette tell them apart.

    The runtime turns the colour of a pixel back into the index of the
    palette of the screen, and the index of a colour is the FIRST entry of
    the palette that has it.  A used slot whose colour is also the colour
    of an earlier slot would be found under the wrong index, and the
    figure would be drawn with the colour of another entry of the palette
    of the screen: a black frame around a figure, a figure that is not
    there, an animation that leaves a trail.

    So every slot that has the colour of a used slot and stands before it
    is moved out of the way.  A slot that the member does not use is moved
    and the picture of the member does not change.  A used slot that
    shares its colour with another used slot is moved by one, and the
    picture of the member carries the colour of the slot that was moved.
    """
    out = list(colors)
    used = set(slot for slot in used if 0 <= slot < len(out))
    # Every colour of the palette: the colour of a slot that is moved must
    # be a colour that the palette does not have.
    taken = set(out)
    first = {}
    for index, color in enumerate(out):
        if color not in first:
            first[color] = index

    moved = 0
    for slot in sorted(used):
        color = out[slot]
        earlier = [i for i in range(slot) if out[i] == color]
        if not earlier:
            continue
        if any(i in used for i in earlier):
            # An earlier used slot has the same colour: the slot that is
            # used here is the one that is moved.
            new = free_color(color, taken)
            out[slot] = new
            taken.add(new)
            first[new] = slot
            moved += 1
        else:
            # The earlier slots are not used: they are moved, and the
            # picture of the member does not change.
            for i in earlier:
                new = free_color(color, taken)
                out[i] = new
                taken.add(new)
                first[new] = i
            first[color] = slot
            moved += len(earlier)
    return out, moved

# The key colour of the tools of Westwood: the slots of a palette that the
# picture does not use are filled with it.  A picture of the pack carries it
# where the palette of the picture holds no colour of the pixel, and the
# pixel is not a pixel of the figure there.
KEY_COLOUR = (255, 0, 255)


def drop_key_colour(rgba):
    """The pixels of the key colour become transparent pixels.

    A pixel whose colour is the key colour has no colour in the palette of
    the picture: the palette of the member was not the palette of the draw,
    and the slot of the pixel is a slot that the artists of 1994 left as the
    key colour.  The pixel is dropped: the alpha is 0 and the colour is the
    black of the index 0, so a draw that writes every pixel of a frame
    (the plot 0 and the plot 1) writes the black of the index 0 there, and
    a draw that skips the transparent pixels (the plot 4, the plot 5 and the
    shapes) keeps the picture that was under the pixel.
    """
    out = bytearray(rgba)
    key = bytes(KEY_COLOUR)
    pos = out.find(key)
    while pos != -1:
        if pos % 4 == 0:
            out[pos:pos + 4] = b"\x00\x00\x00\x00"
        pos = out.find(key, pos + 1)
    return bytes(out)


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
    return drop_key_colour(rgba)


def member_own_palette(raw):
    """The palette of a member that carries one, in the 8 bit form.

    The palette of the file is 6 bit (the VGA form).  The port expands it
    when it hands it over to the host: (v * 0xFF) / 0x3F (the expansion of
    Screen::setScreenPalette, screen.cpp).  The bytes of the member are
    masked with 0x3F when they are read (Palette::loadVGAPalette).
    """
    if looks_like_wsa(raw):
        member = WsaMember(raw)
        if not member.has_own_palette():
            return None
        pal = raw[member.palette_offset:member.palette_offset + 0x300]
        if len(pal) != 0x300:
            return None
        return bytes(((v & 0x3F) * 0xFF) // 0x3F for v in pal)

    # A bitmap of the game (a CPS): the palette of the file is the palette
    # of the screen at the moment the bitmap is drawn.
    if len(raw) < 10:
        return None
    _file_size, _comp_type = struct.unpack_from("<HH", raw, 0)
    pal_size = struct.unpack_from("<H", raw, 8)[0]
    if pal_size < 0x300:
        return None
    pal = raw[10:10 + 0x300]
    if len(pal) != 0x300:
        return None
    return bytes(((v & 0x3F) * 0xFF) // 0x3F for v in pal)


def frame_rgba_full(pixels, width, height, palette):
    """The RGB of every pixel under the palette, every pixel is written.

    A bitmap of the game (a CPS) fills the screen: the draw of 1994 writes
    every pixel of it, the index 0 of the palette among them.  The index 0
    of a shape is transparent (the plot of 1994 skips the run of it), but
    the index 0 of a bitmap is a colour like any other.
    """
    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = pixels[i]
        r, g, b = palette[idx] if idx < len(palette) else (255, 0, 255)
        o = i * 4
        rgba[o] = r
        rgba[o + 1] = g
        rgba[o + 2] = b
        rgba[o + 3] = 255
    return drop_key_colour(rgba)


def decode_bitmap(raw):
    """Decode a bitmap of the game (a CPS) into the plane of its indices."""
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

    return SCREEN_W, SCREEN_H, bytes(plane)


def decode_member(name, raw):
    """Decode one member into the list of its frames (the indices).

    Returns (kind, frames) where a frame is (width, height, pixels).  The
    WSA member is tried first: its header is the number of the frames.
    """
    if name.endswith(".CPS"):
        bitmap = decode_bitmap(raw)
        if bitmap is None:
            return None, None
        return "CPS", [bitmap]

    if looks_like_wsa(raw):
        member = WsaMember(raw)
        # The frames of the port: the frame 0 is the base picture of the
        # member (the empty picture when the member carries none), and
        # the frame n is the picture of the frame n-1 with the delta of
        # the frame n applied to it.
        pictures = member.decode()
        frames = [(member.width, member.height, pictures[f])
                  for f in range(min(member.num_frames, len(pictures)))]
        return "WSA", frames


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


def read_keys(path):
    """The key of the palette of every member (the key is the number of the
    publication of the palette, or "own" for a member that carries a
    palette of its own)."""
    keys = {}
    with open(path) as handle:
        handle.readline()
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 2 or not row[0]:
                continue
            keys[row[0].upper()] = row[1]
    return keys


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--keys", required=True,
                        help="the file with the key of the palette of every member")
    parser.add_argument("--palette-dir", required=True,
                        help="the dumps of the palettes of the host")
    parser.add_argument("--out", required=True, help="the directory of the pack")
    parser.add_argument("--palettes-out", default="port/data/pack-palettes.json",
                        help="the file with the palette of every member of the pack")
    parser.add_argument("--index", default=None)
    parser.add_argument("--extra-pak-dir", action="append", default=[],
                        help="a layer of the game (the layer of the language)")
    parser.add_argument("--default-key", default="pub065",
                        help="the key of the palette of the scene when the key of the member is not known")
    parser.add_argument("--only-drawn", action="store_true",
                        help="to build only the members the keys file names")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))
    layer_prefixes = []
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + "/")

    keys = read_keys(args.keys)

    # The palettes of the keys: the dump of the host of every publication
    # of the palette (the file pal.NNN is the palette of the publication
    # NNN).
    palettes = {}
    for name in sorted(os.listdir(args.palette_dir)):
        if not (name.startswith("pal.") or name == "title.pal"):
            continue
        path = os.path.join(args.palette_dir, name)
        if not os.path.isfile(path) or os.path.getsize(path) != 768:
            continue
        data, colors = read_palette(path)
        # The name of a palette is the digest of its bytes: the census of
        # the draws names the palette in force at a draw by that digest.
        key = palette_digest(data)
        palettes.setdefault(key, {"sha256": sha256_bytes(data), "colors": colors,
                                  "path": path})
        if name == "title.pal":
            palettes["title"] = {"sha256": sha256_bytes(data), "colors": colors,
                                 "path": path}

    # The members of the PAK corpus.  The containers are read in the
    # order the engine opens them: a member that is in two containers is
    # the member of the container that is opened first, because the port
    # reads it there.
    pak_of = {}
    raw_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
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

    members = sorted(raw_of.keys())
    if args.only_drawn:
        members = [m for m in members if m in keys]

    # The palettes of the scenes of the game, taken from the files of the
    # original delivery: the bitmap of a scene carries its palette in its
    # own file, and the palette of the scene is the palette of that
    # bitmap (the port says so itself: "the palette of the bitmap is the
    # palette of the screen at the moment the bitmap is drawn").
    for member, raw in raw_of.items():
        if not member.endswith(".CPS") or len(raw) < 10:
            continue
        pal_size = struct.unpack_from("<H", raw, 8)[0]
        if pal_size < 0x300:
            continue
        pal = raw[10:10 + 0x300]
        colors = [((pal[i * 3 + c] & 0x3F) * 0xFF) // 0x3F
                  for i in range(256) for c in range(3)]
        colors = [(colors[i * 3], colors[i * 3 + 1], colors[i * 3 + 2]) for i in range(256)]
        data = palette_bytes(colors)
        key = palette_digest(data)
        palettes.setdefault(key, {"sha256": sha256_bytes(data), "colors": colors,
                                  "path": "the file of %s" % member})

    os.makedirs(args.out, exist_ok=True)

    # The commit of the tools of the pack, not the commit of the head of
    # the tree: the pack is stale when a tool changes, not when the tree
    # changes.  The tools are the whole directory: the pack is made by the
    # builder and by the modules it uses.
    tool_commit = subprocess.run(
        ["git", "log", "-1", "--format=%H", "--", "tools/graphics"],
        stdout=subprocess.PIPE,
        cwd=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    ).stdout.decode().strip()

    rows = []
    errors = 0
    png_count = 0
    bytes_total = 0
    frames_total = 0
    key_of = {}
    palettes_out = {}
    members_out = {}

    for member in members:
        raw = raw_of[member]
        kind, frames = decode_member(member, raw)
        if frames is None:
            print("ERROR: %s does not decode" % member, file=sys.stderr)
            errors += 1
            continue

        x_add, y_add = 0, 0
        if kind == "WSA":
            wsa = WsaMember(raw)
            x_add, y_add = wsa.x_add, wsa.y_add

        # The palette of the member: the one it carries, or the one of the
        # scene in which the run drew it.
        pal_bytes = member_own_palette(raw)
        if pal_bytes is not None:
            key = "own"
            colors = [(pal_bytes[i * 3], pal_bytes[i * 3 + 1], pal_bytes[i * 3 + 2])
                      for i in range(256)]
        else:
            key = keys.get(member, "")
            if not key:
                # The run that measured the palette of the member is gone:
                # the palette of the scene of the level 1 is the palette of
                # the member then.
                print("WARNING: %s has no key of a palette, the palette %s is used" %
                      (member, args.default_key), file=sys.stderr)
                key = args.default_key
                if key not in palettes:
                    print("ERROR: the palette %s is not known" % key, file=sys.stderr)
                    errors += 1
                    continue
            if key not in palettes:
                # The dump of the palette of the key is not known (the run
                # that measured it is gone): the palette of the scene of
                # the level 1 is the palette of the member then.
                print("WARNING: the palette %s of %s is not known, the palette %s is used" %
                      (key, member, args.default_key), file=sys.stderr)
                key = args.default_key
                if key not in palettes:
                    print("ERROR: the palette %s of %s is not known" % (key, member),
                          file=sys.stderr)
                    errors += 1
                    continue
            colors = palettes[key]["colors"]
        key_of[member] = key

        # The palette the picture is baked with: the runtime turns the
        # colour of a pixel back into the index of the palette of the
        # screen with it, so the colours of the slots the member uses must
        # tell them apart.
        colors, moved = fix_palette(colors, used_slots(frames))
        if moved:
            print("NOTE: %s: %d slots of the palette were moved" % (member, moved))
        member_palette = palette_id(colors)
        palettes_out[member_palette] = colors
        members_out[member] = member_palette

        for frame_no, frame in enumerate(frames):
            if frame is None:
                continue
            width, height, pixels = frame
            if kind == "CPS":
                rgba = frame_rgba_full(pixels, width, height, colors)
            else:
                rgba = frame_rgba(pixels, width, height, colors)
            data = png_bytes(width, height, rgba)

            rel = os.path.join(kind, member, "frame_%03d.png" % frame_no)
            path = os.path.join(args.out, rel)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as handle:
                handle.write(data)

            opaque = sum(1 for i in range(width * height) if rgba[i * 4 + 3] == 255)
            rows.append([
                pak_of[member], member, str(frame_no), rel,
                str(width), str(height), sha256_bytes(data),
                str(x_add), str(y_add), TOOL_NAME, tool_commit,
            ])
            png_count += 1
            frames_total += 1
            bytes_total += len(data)

        print("%-16s %-4s %4d frames  %s" % (member, kind, len(frames), key))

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
        "the_palette_keys": sorted(set(key_of.values())),
    }
    with open(os.path.join(args.out, "summary.json"), "w") as handle:
        json.dump(summary, handle, indent=1, sort_keys=True)

    # The table of the palettes the pack was baked with: the runtime
    # turns the colour of a pixel back into the index of the palette of the
    # screen with it.  The table is in the data of the port and not in the
    # pack: the pack holds no palette.
    table = {
        "version": 1,
        "tool": TOOL_NAME,
        "tool_commit": tool_commit,
        "palettes": {name: base64.b64encode(palette_bytes(colors)).decode("ascii")
                     for name, colors in palettes_out.items()},
        "members": members_out,
    }
    directory = os.path.dirname(args.palettes_out)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(args.palettes_out, "w") as handle:
        json.dump(table, handle, indent=1, sort_keys=True)

    print("the palettes of the pack: %d palettes, %d members, %s" %
          (len(palettes_out), len(members_out), args.palettes_out))

    print("the pack: %d members, %d PNGs, %d bytes, %d rows of the manifest, %d errors" %
          (summary["members"], png_count, bytes_total, len(rows), errors))
    print("the manifest: %s" % manifest)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
