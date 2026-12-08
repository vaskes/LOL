#!/usr/bin/env python3
"""Build the pack of the PNGs of the game in true colour, one picture per
palette (the wave W34).

The port has no palette.  The picture of a member of the pack is the
picture of the member in the colours it had at the moment the game drew
it: the colour of a pixel is the colour of the entry of the palette that
was in force then.  A member that is drawn under more than one palette is
in the pack once per palette, and the column "palette_key" of the manifest
names the palette of every picture.

The keys of the palettes are the names the port knows:

  * the name of the file of the palette of the game (ALTPAL1.PAL, ...);
  * "own:MEMBER" for a member that carries a palette of its own (a bitmap
    of the game, an animation with a palette in it);
  * "boot" for the palette of the screen when the game starts (the black
    one);
  * an empty key for the fallback of the member: the picture that is
    served when the port asks for a palette that the member has no picture
    of.

The table of the colours of the game (the colours the primitives of the
game are drawn with) and the table of the fades (the size of every fade
of the game) are baked too: the file port/data/primitives.json.

Usage:
    python3 tools/graphics/build_pack_keys.py --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG --out game/graphics/png \\
        --primitives-out port/data/primitives.json
"""

import argparse
import hashlib
import json
import os
import re
import struct
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from build_pack_colours import (decode_member, frame_rgba, frame_rgba_full,
                                member_own_palette, palette_bytes)
from pak_indexer import build_index, merge_layer, ordered_paks

TOOL_NAME = "tools/graphics/build_pack_keys.py"

# The palette of the screen when the game starts: the black one.
BOOT_PALETTE = bytes(768)

# The member whose palette is the palette of the fallback of the pack.
DEFAULT_MEMBER = "BACKGRND.CPS"

# The line of the census of the draws that names the key of the palette of
# the screen: the key the fade goes to is the key that is in force after
# the fade.
FADEIN_LINE = re.compile(r"^FADEIN: seq (\d+) key (\S*) -> (\S+) delay (\d+) tc (\d+)$")

PALETTE_SUFFIXES = (".PAL", ".COL")


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def png_bytes(width, height, rgba):
    """Encode an RGBA buffer as a PNG (the colour type 6, 8 bit)."""
    import zlib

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


def palette_of_bytes(data):
    """The colours of a palette of 768 bytes."""
    return [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


def compose_key(lower, upper):
    """The name of the key of a picture of the pack: the source of the
    lower half of the palette of the screen and the source of the upper
    half of it.  The two sources are the same when the whole palette of
    the screen is the palette of one member."""
    if lower == upper:
        return lower

    return lower + "|" + upper


def split_key(key):
    """The two sources of the halves of the palette of a key."""
    parts = key.split("|")
    if len(parts) == 1:
        return parts[0], parts[0]

    return parts[0], parts[1]


def key_palette(palettes, key):
    """The palette of a key: the lower half of the palette of the
    source of the lower half and the upper half of the palette of the
    source of the upper half.  The palette of the screen of the game of
    1994 is made of two halves in this way: the lower half is the
    palette of the scene (the .VCN of the level) or the palette of the
    member that was drawn, and the upper half is the upper half of the
    palette of the last member that was loaded into the palette of the
    game."""
    lower, upper = split_key(key)
    lo = palettes.get(lower, BOOT_PALETTE)
    up = palettes.get(upper, BOOT_PALETTE)
    return lo[:384] + up[384:]


def key_palette6(palettes6, key):
    """The palette of a key in the 6 bit form the game of 1994 counts
    the difference of the colours in."""
    lower, upper = split_key(key)
    lo = palettes6.get(lower, BOOT_PALETTE)
    up = palettes6.get(upper, BOOT_PALETTE)
    return lo[:384] + up[384:]


def scene_palette(maps, scene):
    """The palette of a scene: the 384 bytes of the .VCN of the scene.

    The .VCN of a level of 1994 holds the table of the colours of the
    level, and the palette of the scene is the 384 bytes that follow it.
    """
    entry = maps.get(scene.upper() + ".VCN")
    if not entry:
        return None
    data = bytes.fromhex(entry["data"])
    if len(data) < 4:
        return None
    shift = struct.unpack_from("<H", data, 0)[0]
    offset = 2 + shift + 128
    if offset + 384 > len(data):
        return None
    return data[offset:offset + 384]


def final_key_of_census(path):
    """The key of the palette of the screen at the end of the run.

    The census of the draws writes the key of the palette of the screen
    every time the game publishes it: the last publication of the run is
    the palette of the screen at the frame of the measurement.
    """
    if not path or not os.path.exists(path):
        return ""

    key = ""
    with open(path, "r", errors="replace") as handle:
        for line in handle:
            match = FADEIN_LINE.match(line.strip())
            if match:
                key = match.group(3)
    return key


def used_slots(frames):
    """The slots of the palette that the frames of a member use."""
    used = set()
    for frame in frames:
        if frame is None:
            continue
        used.update(frame[2])
    return set(slot for slot in used if 0 < slot < 256)


def same_colours(pal_a, pal_b, slots):
    """True when the two palettes have the same colours in the slots."""
    for slot in slots:
        if pal_a[slot] != pal_b[slot]:
            return False
    return True


def safe_name(key):
    """The name of a key as the name of a directory."""
    out = []
    for c in key:
        if c.isalnum() or c in "._-":
            out.append(c)
        else:
            out.append("_")
    return "".join(out) or "default"


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--extra-pak-dir", action="append", default=[])
    parser.add_argument("--out", required=True)
    parser.add_argument("--primitives-out", default="port/data/primitives.json")
    parser.add_argument("--index", default=None)
    parser.add_argument("--only", default=None,
                        help="a member to build (the tool of a probe)")
    parser.add_argument("--keys-from", default=None,
                        help="the pairs of the member and the key of the palette that the census of the draws has seen")
    parser.add_argument("--scene-map", default=None,
                        help="the map of the scenes: the member and the scene it belongs to")
    parser.add_argument("--scene-keys-from", default=None,
                        help="the keys of the palettes that the game publishes while a scene is on the screen")
    parser.add_argument("--file-keys", action="store_true",
                        help="bake the member under the palettes of the files of the game too")
    parser.add_argument("--primitives-only", action="store_true",
                        help="write the table of the colours and the table of the fades, and nothing else")
    parser.add_argument("--maps", default="port/data/maps.json",
                        help="the map of the levels: the palettes of the scenes are in it")
    parser.add_argument("--census-log", default=None,
                        help="the log of the census of the draws: the key of the palette that is in force at the end of the run is in it")
    parser.add_argument("--primitives-key", default=None,
                        help="the key of the palette of the table of the colours of the game")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))
    layer_prefixes = []
    for extra in args.extra_pak_dir:
        if not os.path.isdir(extra):
            # A CD without the layer of the language is a CD of another
            # edition: the pack is baked out of the common layer then.
            print("the layer of the language is not there: %s (it is skipped)"
                  % extra)
            continue
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + "/")

    # The members of the PAK corpus and the palette files of the game.
    raw_of = {}
    pak_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        for entry in info["entries"]:
            name = entry["name"].upper()
            if name in raw_of:
                continue
            path = info.get("path") or os.path.join(args.pak_dir, pak)
            with open(path, "rb") as handle:
                handle.seek(entry["offset"])
                raw_of[name] = handle.read(entry["size"])
            pak_of[name] = pak

    graphics = {}
    for name in raw_of:
        if name.endswith((".SHP", ".WSA", ".CPS")):
            graphics[name] = raw_of[name]

    # The palettes of the game: the files of a palette, and the palettes
    # that the members carry themselves.
    palettes = {}
    palettes6 = {}
    for name, raw in raw_of.items():
        if name.endswith(PALETTE_SUFFIXES):
            if len(raw) >= 0x300:
                palettes[name] = bytes(((v & 0x3F) * 0xFF) // 0x3F for v in raw[:0x300])

                # The size of a fade is the size the game of 1994 gives
                # it, and the game of 1994 counts the difference of the
                # colours in 6 bits: the table of the fades holds the
                # difference of the colours of the palettes in 6 bits.
                palettes6[name] = bytes(v & 0x3F for v in raw[:0x300])

    own_of = {}
    for name, raw in graphics.items():
        pal = member_own_palette(raw)
        if pal is not None:
            own_of[name] = pal
            palettes["own:" + name] = pal
            palettes6["own:" + name] = bytes((v * 0x3F + 0x7F) // 0xFF for v in pal)

    palettes["boot"] = BOOT_PALETTE
    palettes6["boot"] = BOOT_PALETTE

    # The wave W34: the state of the palette of the screen when the
    # window of the scene is cleared: the lower half of the palette is the
    # black one, and the upper half of it is the one that is in force.
    palettes["cleared"] = BOOT_PALETTE
    palettes6["cleared"] = BOOT_PALETTE


    # The palette of the fallback of the pack: the palette of the scene of
    # the first level of the game.
    default_pal = own_of.get(DEFAULT_MEMBER)
    if default_pal is None:
        for name, pal in sorted(own_of.items()):
            default_pal = pal
            break
    if default_pal is None:
        print("ERROR: no palette of the game was found", file=sys.stderr)
        return 2

    print("the palettes of the game: %d" % len(palettes))

    # The commit of the tools of the pack.
    tool_commit = subprocess.run(
        ["git", "log", "-1", "--format=%H", "--", "tools/graphics"],
        stdout=subprocess.PIPE,
        cwd=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    ).stdout.decode().strip()

    os.makedirs(args.out, exist_ok=True)

    members = sorted(graphics.keys())
    if args.only:
        members = [m for m in members if m == args.only.upper()]

    rows = []
    errors = 0
    png_count = 0
    bytes_total = 0
    frames_total = 0
    variants_total = 0
    by_hash = {}

    if args.primitives_only:
        members = []

    # The keys every member is baked under: the palettes of the files of
    # the game, the palette of the screen at the start of the game, and the
    # palette of the member itself when it carries one.
    file_keys = sorted(k for k in palettes if k.endswith(PALETTE_SUFFIXES))

    # The keys the census of the draws has seen: the palette that was in
    # force when the member was drawn.  The member is baked under them, or
    # the picture of the member is not the picture the game drew.
    census_keys_of = {}
    if args.keys_from:
        if not os.path.isfile(args.keys_from):
            print("ERROR: the file of the keys of the palettes is not there: %s"
                  % args.keys_from, file=sys.stderr)
            print("       the census of the draws makes it (the recipe is in "
                  "the README of the kit)", file=sys.stderr)
            return 2
        with open(args.keys_from, "r") as handle:
            for line in handle:
                line = line.rstrip("\n")
                if not line:
                    continue
                parts = line.split("	")
                if len(parts) < 2:
                    continue
                member, key = parts[0].upper(), parts[1]
                if not key:
                    continue
                census_keys_of.setdefault(member, set()).add(key)

    # The sources of the upper half of the palette that the census has
    # seen: the members of a scene are drawn under the palette of the
    # scene, and the upper half of the palette of the screen is the upper
    # half of the palette of the last member that was loaded into the
    # palette of the game.
    upper_sources = {}
    for keys in census_keys_of.values():
        for key in keys:
            source = split_key(key)[1]
            upper_sources[source] = upper_sources.get(source, 0) + 1

    default_upper = "boot"
    if upper_sources:
        default_upper = sorted(upper_sources.items(), key=lambda item: (-item[1], item[0]))[0][0]

    # The keys of the scenes: the member of a scene is drawn under the
    # palette of the scene.
    scene_keys_of = {}
    scene_names = set()
    if args.scene_map:
        with open(args.scene_map, "r") as handle:
            for line in handle:
                line = line.rstrip("\n")
                if not line:
                    continue
                parts = line.split("	")
                if len(parts) < 2:
                    continue
                scene, member = parts[0].strip(), parts[1].upper()
                if not scene or not member:
                    continue
                if scene.lower() == "scene" or member.lower() == "member":
                    # The header of the map of the scenes.
                    continue
                scene_keys_of.setdefault(member, set()).add(scene)
                scene_names.add(scene)
    # The keys of the palettes that the game publishes while a scene is on
    # the screen: the key of the scene itself, the key of the clear of the
    # window of the scene and the keys of the members that take the palette
    # of the screen.  Every member of the scene is on the screen while the
    # scene is, and it is drawn again with every one of those palettes, so
    # the pack must hold a picture of it for each of them.
    scene_palette_keys = {}
    if args.scene_keys_from:
        if not os.path.isfile(args.scene_keys_from):
            print("ERROR: the file of the keys of the scenes is not there: %s" %
                  args.scene_keys_from, file=sys.stderr)
            return 2
        with open(args.scene_keys_from, "r") as handle:
            for line in handle:
                line = line.rstrip("\n")
                if not line:
                    continue
                parts = line.split("\t")
                if len(parts) < 2:
                    continue
                scene = parts[0].strip().upper()
                keys_of_scene = [k for k in parts[1].split(",") if k]
                if not scene or not keys_of_scene:
                    continue
                scene_palette_keys.setdefault(scene, set()).update(keys_of_scene)

    # The palettes of the scenes: the palette of the scene is the palette
    # of the .VCN of the scene, and the members of the scene are drawn
    # under it.
    if args.maps and os.path.exists(args.maps):
        maps = json.load(open(args.maps))
        maps = maps.get("maps", maps)
        for scene in sorted(scene_names):
            pal = scene_palette(maps, scene)
            if pal is None:
                print("ERROR: the scene %s has no palette" % scene, file=sys.stderr)
                continue
            six = pal + bytes(768 - len(pal))
            palettes6[scene] = six
            palettes[scene] = bytes(((v & 0x3F) * 0xFF) // 0x3F for v in six)

    for member in members:
        raw = graphics[member]
        try:
            kind, frames = decode_member(member, raw)
        except Exception as error:
            print("ERROR: %s does not decode: %s" % (member, error), file=sys.stderr)
            errors += 1
            continue

        if frames is None:
            print("ERROR: %s does not decode" % member, file=sys.stderr)
            errors += 1
            continue

        x_add, y_add = 0, 0
        if kind == "WSA":
            from wsa_port import WsaMember
            wsa = WsaMember(raw)
            x_add, y_add = wsa.x_add, wsa.y_add

        slots = used_slots(frames)

        # The keys of the member: the palettes of the files of the game
        # (when they are asked for), the palette of the screen at the start
        # of the game (the black one), the palette of the member itself,
        # the palettes of the scenes the member belongs to, and the
        # palettes the census of the draws has seen.
        keys = []
        if args.file_keys:
            keys.extend(file_keys)
        if "own:" + member in palettes:
            keys.append("own:" + member)
        keys.extend(sorted(census_keys_of.get(member, [])))
        for scene in sorted(scene_keys_of.get(member, [])):
            keys.append(compose_key(scene, default_upper))
            keys.extend(sorted(scene_palette_keys.get(scene, [])))
        keys = sorted(set(keys))

        # The picture of the fallback of the member.
        default_colors = palette_of_bytes(default_pal)

        baked = {}
        for key in keys:
            colors = palette_of_bytes(key_palette(palettes, key))
            if key != "boot" and same_colours(colors, default_colors, slots):
                # The picture under this palette is the picture of the
                # fallback: the member does not use a slot that the two
                # palettes tell apart.
                continue
            baked[key] = colors

        variants_total += len(baked)

        for frame_no, frame in enumerate(frames):
            if frame is None:
                continue
            width, height, pixels = frame

            for key in [""] + list(baked.keys()):
                colors = default_colors if key == "" else baked[key]
                if kind == "CPS":
                    rgba = frame_rgba_full(pixels, width, height, colors)
                else:
                    rgba = frame_rgba(pixels, width, height, colors)
                data = png_bytes(width, height, rgba)
                digest = sha256_bytes(data)

                path = by_hash.get(digest)
                if path is None:
                    if key == "":
                        rel = os.path.join(kind, member, "frame_%03d.png" % frame_no)
                    else:
                        rel = os.path.join(kind, member, safe_name(key), "frame_%03d.png" % frame_no)
                    path = os.path.join(args.out, rel)
                    os.makedirs(os.path.dirname(path), exist_ok=True)
                    with open(path, "wb") as handle:
                        handle.write(data)
                    by_hash[digest] = rel
                    png_count += 1
                    bytes_total += len(data)
                else:
                    rel = path

                frames_total += 1
                rows.append([
                    pak_of[member], member, str(frame_no), key, rel,
                    str(width), str(height), digest,
                    sha256_bytes(key_palette(palettes, key)),
                    split_key(key)[0],
                    str(x_add), str(y_add),
                    str(rgba[3::4].count(255)),
                    TOOL_NAME, tool_commit,
                ])

        print("%-16s %-4s %4d frames  %d variants" % (member, kind, len(frames), len(baked)),
              flush=True)

    header = ["pak", "member", "frame", "palette_key", "png", "width", "height",
              "sha256_png", "sha256_palette", "scene", "x_add", "y_add",
              "opaque_pixels", "tool", "tool_commit"]
    manifest = os.path.join(args.out, "manifest.tsv")
    if not args.primitives_only:
        with open(manifest, "w") as handle:
            handle.write("\t".join(header) + "\n")
            for row in rows:
                handle.write("\t".join(row) + "\n")

    # The table of the colours of the game and the table of the fades.
    # The keys the census has seen are the keys the game of 1994 uses.
    census_key_names = set()
    for keys in census_keys_of.values():
        census_key_names.update(keys)

    fades = {}
    key_names = sorted(set(list(palettes.keys()) + list(census_key_names)))
    for a in key_names:
        pa = key_palette6(palettes6, a)
        for b in key_names:
            pb = key_palette6(palettes6, b)
            max_diff = 0
            for i in range(768):
                diff = abs(pa[i] - pb[i])
                if diff > max_diff:
                    max_diff = diff

            # The table of the fades holds the pairs whose difference is
            # not the biggest one a palette of the game can have: the
            # biggest one is the difference of the palettes that are not
            # the same, and the port takes it when the table does not
            # know the pair.
            if max_diff != 63:
                fades[a + "|" + b] = max_diff

    # The table of the colours of the game: the palette of the screen
    # at the frame of the measurement.  The table holds the colours of the
    # palette of the screen, and the game writes the colour of the text
    # and the colour of the dialogue into it.
    final_key = args.primitives_key or final_key_of_census(args.census_log)
    if final_key:
        table_pal = key_palette(palettes, final_key)
    else:
        table_pal = default_pal
        print("WARNING: the key of the palette of the table of the colours is not known",
              file=sys.stderr)

    colours = palette_of_bytes(table_pal)

    # The table of the colours of the game for every key of the palette:
    # the primitives of the game (the text of the dialogue, the logo of
    # the title screen) are drawn with the colours of the palette that is
    # in force, and the palette of the screen changes during the game.
    # The runtime takes the table of the key that is in force.
    colours_by_key = {}
    for key in key_names:
        colours_by_key[key] = [[r, g, b] for r, g, b in
                               palette_of_bytes(key_palette(palettes, key))]

    primitives = {
        "version": 2,
        "tool": TOOL_NAME,
        "tool_commit": tool_commit,
        "colours": [[r, g, b] for r, g, b in colours],
        "colours_by_key": colours_by_key,
        "fades": fades,
    }
    directory = os.path.dirname(args.primitives_out)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(args.primitives_out, "w") as handle:
        json.dump(primitives, handle, indent=1, sort_keys=True)

    summary = {
        "tool": TOOL_NAME,
        "tool_commit": tool_commit,
        "members": len(members),
        "frames": frames_total,
        "variants": variants_total,
        "pngs": png_count,
        "png_bytes": bytes_total,
        "manifest_rows": len(rows),
        "errors": errors,
        "keys": key_names,
        "primitives_key": final_key,
    }
    with open(os.path.join(args.out, "summary.json"), "w") as handle:
        json.dump(summary, handle, indent=1, sort_keys=True)

    print("the pack: %d members, %d variants, %d PNGs, %d bytes, %d rows of the manifest, %d errors" %
          (summary["members"], variants_total, png_count, bytes_total, len(rows), errors))
    print("the manifest: %s" % manifest)
    print("the table of the colours of the game: %s (the key %s)" % (args.primitives_out, final_key))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
