#!/usr/bin/env python3
"""The art of the maps of the levels: the picture of the factor of 4 of the
primitives of the locations.

The background of a location (the wall, the floor and the ceiling of the
room) is made of the primitives of the map of the location: the ground of
the location and the panels of the walls.  The game lays the panels of the
walls over the ground of the location, and the level is built out of them.
The pack of the PNGs holds no picture of them, so the runtime draws them
out of the page of the indices of 8 bits, and the frame of the host gets
blocks of 4x4 pixels of one colour (the walls of the level were not
upscaled, the report of the operator of the 14th of December).

The runtime dumps the primitives of the map of the location (the environment
LOL_MAP_DUMP names the folder of the dump): the indices of the palette of
the cells of the primitive, the transparency of every tile of it, the
palette of the map, the name of the picture and the key of the primitive.
This tool makes the picture of the factor of 1 out of the dumps, the model
of the upscale makes the picture of the factor of 4 out of it, and the
manifest of the art is a manifest of a pack: the key of the primitive is the
member, and the picture of the factor of 4 of the primitive is the picture of
the member.

The pictures have the name of the place they belong to (the report of the
operator of the 15th of December: the pictures of the primitives of the maps
had the digest of the picture as their name, and the work with them was
hard).  The name is the level, the location of the level and the kind of
the primitive:

    LEVEL01/KEEP_ground.png           the ground of the location
    LEVEL01/KEEP_wall_1_128x96.png    the panel of a wall: the map of the
                                      location, the shape of the panel and
                                      the size of it in the pixels of 1994

The pack of the maps is the folder of the pictures of the factor of 1, and
the folder of the pictures of the factor of 4 is next to it (the folder of
the upscale of the pack of the game is next to the pack too):

    game/graphics/maps_x4/LEVEL01/KEEP_ground.png
    game/graphics/maps_x4_x4/LEVEL01/KEEP_ground.png

    python3 tools/graphics/build_map_art.py --dumps=/tmp/mapdump \\
        --out=game/graphics/maps_x4

    python3 tools/graphics/build_map_art.py --dumps=/tmp/mapdump \\
        --out=game/graphics/maps_x4 --esrgan

The pass of the upscale can be made apart (the pass of the model on the
host of the kit, tools/graphics/esrgan_batch.py, is much faster than the
pass through the server of ComfyUI): the tool makes the pictures of the
factor of 1 and the index of them, the pass of the upscale makes the
pictures of the factor of 4, and the manifest is written at the end:

    python3 tools/graphics/build_map_art.py --dumps=/tmp/mapdump \\
        --out=game/graphics/maps_x4

    python3 tools/graphics/esrgan_batch.py --path=game/graphics/maps_x4 \\
        --model=... --output=game/graphics/maps_x4_x4 --batch=1

    python3 tools/graphics/build_map_art.py --out=game/graphics/maps_x4 \\
        --manifest-only
"""
import argparse
import hashlib
import os
import struct
import subprocess
import sys

MAGIC = b"MAPPRIM3"
PALETTE = 128

HEADER = ["pak", "member", "frame", "png", "width", "height", "sha256_png",
          "png_x4", "width_x4", "height_x4"]

INDEX_HEADER = ["key", "level", "name", "png", "sha256_png"]


def read_dump(path):
    """The primitive of the map of the location: the indices of the palette
    of the cells, the transparency of the tiles, the palette, the name of
    the picture and the key of the primitive."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) < 16 or data[:8] != MAGIC:
        return None
    width, height, tiles_x, tiles_y = struct.unpack("<4H", data[8:16])
    at = 16
    if at + 2 > len(data):
        return None
    name_len = struct.unpack("<H", data[at:at + 2])[0]
    at += 2
    name = data[at:at + name_len].decode("utf-8", "replace")
    at += name_len
    key_len = struct.unpack("<H", data[at:at + 2])[0]
    at += 2
    key = data[at:at + key_len].decode("utf-8", "replace")
    at += key_len
    palette = data[at:at + PALETTE * 3]
    at += PALETTE * 3
    transparent = data[at:at + tiles_x * tiles_y]
    at += tiles_x * tiles_y
    empty = data[at:at + width * height]
    at += width * height
    cells = data[at:at + width * height]
    if len(cells) != width * height:
        return None
    return width, height, tiles_x, tiles_y, palette, transparent, empty, cells, name, key


def write_picture(dump, path):
    """The picture of the factor of 1 of the primitive."""
    from PIL import Image

    width, height, tiles_x, tiles_y, palette, transparent, empty, cells = dump[:8]

    pixels = bytearray()
    for row in range(height):
        for col in range(width):
            index = cells[row * width + col]
            # The tile that is laid over the ground of the location is
            # transparent where its index is the index of 0, and the
            # tile that holds no block of a wall is transparent as a
            # whole: the game lays the ground of the location over it.
            # The cell of a block of a wall whose colour is the index of
            # 0 is a black cell and not a hole.
            tile = (row // 8) * tiles_x + (col // 8)
            alpha = 0 if (empty[row * width + col] or
                          (transparent[tile] and index == 0)) else 255
            for channel in range(3):
                value = palette[index * 3 + channel]
                # The palette of the file of 1994 is a palette of 6 bits,
                # and the port expands it to 8 bits: the picture of the
                # factor of 1 holds the colours of the frame of the host,
                # not the colours of the file.
                pixels.append(((value & 0x3F) * 255) // 0x3F)
            pixels.append(alpha)
    image = Image.frombytes("RGBA", (width, height), bytes(pixels))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    image.save(path)
    return path


def digest_of(path):
    with open(path, "rb") as handle:
        return hashlib.sha256(handle.read()).hexdigest()


def run_esrgan(args, x1, x4):
    """The pass of the model of the upscale over the pictures of the factor
    of 1."""
    tool = args.esrgan_tool
    cmd = [sys.executable, "-u", tool,
           "--path=%s" % x1,
           "--model=%s" % args.model,
           "--workflow=%s" % args.workflow,
           "--output=%s" % x4,
           "--server=%s" % args.server,
           "--skip_existing"]
    print("the pass of the upscale: %s" % " ".join(cmd))
    return subprocess.call(cmd)


def write_index(out, rows):
    """The index of the pictures: the key of the primitive, the level, the
    name of the picture and the file of it."""
    path = os.path.join(out, "index.tsv")
    lines = ["\t".join(INDEX_HEADER)]
    for row in rows:
        lines.append("\t".join(row))
    with open(path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    return path


def read_index(out):
    """The index of the pictures of the factor of 1."""
    path = os.path.join(out, "index.tsv")
    rows = []
    with open(path, "r", encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if not line or line.startswith("key\t"):
                continue
            rows.append(line.split("\t"))
    return rows


def write_manifest(out, rows, x4):
    """The manifest of the art of the maps: a manifest of a pack.  The paths
    of the pictures are relative to the folder of the manifest (the pack of
    the maps), and the pictures of the factor of 4 are in the folder of the
    upscale next to it."""
    relative_x4 = os.path.join("..", os.path.basename(os.path.normpath(x4)))
    lines = ["\t".join(HEADER)]
    have_x4 = 0
    members = {}
    for row in rows:
        key = row[0]
        if key in members:
            # The levels that share the location share the primitive: the
            # member of the pack is one picture, and the lowest level is
            # the one that holds it.
            continue
        members[key] = row
    for key, row in sorted(members.items()):
        name = row[2]
        png = "%s.png" % name
        path = os.path.join(out, png)
        width = ""
        height = ""
        sha = ""
        if os.path.exists(path):
            with open(path, "rb") as handle:
                data = handle.read()
            width = str(struct.unpack(">I", data[16:20])[0])
            height = str(struct.unpack(">I", data[20:24])[0])
            sha = hashlib.sha256(data).hexdigest()
        line = ["MAP", key, "0", png, width, height, sha]
        path_x4 = os.path.join(x4, png)
        if os.path.exists(path_x4):
            with open(path_x4, "rb") as handle:
                data = handle.read()
            line += [os.path.join(relative_x4, png),
                     str(int(width) * 4), str(int(height) * 4)]
            have_x4 += 1
        else:
            line += ["", "", ""]
        lines.append("\t".join(line))
    path = os.path.join(out, "manifest.tsv")
    with open(path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    print("the manifest of the art of the maps: %s (%d primitives, %d of the factor of 4)"
          % (path, len(members), have_x4))
    return path


def clean_pictures(out, keep):
    """The pictures of the pack that the index does not name are removed: the
    pack holds the pictures of the index and nothing else."""
    removed = 0
    for base, dirs, names in os.walk(out):
        dirs.sort()
        for name in sorted(names):
            if not name.lower().endswith(".png"):
                continue
            path = os.path.join(base, name)
            relative = os.path.relpath(path, out)
            if relative in keep:
                continue
            os.remove(path)
            removed += 1
    return removed


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--dumps", default="",
                        help="the folder of the dumps of the primitives")
    parser.add_argument("--out", required=True,
                        help="the folder of the pack of the art of the maps")
    parser.add_argument("--x4", default="",
                        help="the folder of the pictures of the factor of 4 "
                             "(the folder of the upscale is next to the pack)")
    parser.add_argument("--esrgan", action="store_true",
                        help="the pass of the model of the upscale")
    parser.add_argument("--manifest-only", action="store_true",
                        help="only the manifest of the art that is there")
    parser.add_argument("--clean", action="store_true",
                        help="the pictures that the index does not name are removed")
    parser.add_argument("--esrgan-tool",
                        default="AssetsImprovementPipelines/ComfyUI/ESRGAN/upscale_gfx.py",
                        help="the tool of the pass of the upscale")
    parser.add_argument("--model", default="4x-PocketMonsters-Alpha.pth",
                        help="the file of the model")
    parser.add_argument("--workflow",
                        default="AssetsImprovementPipelines/ComfyUI/ESRGAN/esrgan_pocketmonsters.json",
                        help="the file of the workflow")
    parser.add_argument("--server", default="http://127.0.0.1:8188",
                        help="the server of the upscale")
    args = parser.parse_args()

    out = os.path.abspath(args.out)
    x4 = os.path.abspath(args.x4) if args.x4 else out + "_x4"

    if args.manifest_only:
        rows = read_index(out)
        print("the primitives of the maps: %d" % len(rows))
        write_manifest(out, rows, x4)
        return 0

    if not args.dumps:
        print("the folder of the dumps is not named", file=sys.stderr)
        return 1
    if not os.path.isdir(args.dumps):
        print("there is no such folder: %s" % args.dumps, file=sys.stderr)
        return 1

    dumps = sorted(name for name in os.listdir(args.dumps) if name.endswith(".bin"))
    rows = []
    for name in dumps:
        dump = read_dump(os.path.join(args.dumps, name))
        if not dump:
            print("the dump %s is not a primitive of a map" % name, file=sys.stderr)
            continue
        picture = dump[8]
        key = dump[9]
        path = write_picture(dump, os.path.join(out, "%s.png" % picture))
        level = picture.split("/")[0] if "/" in picture else ""
        rows.append([key, level, picture, os.path.relpath(path, out), digest_of(path)])
    print("the dumps of the primitives: %d, the primitives: %d "
          "(the levels that share the location share the primitives)"
          % (len(rows), len(set(row[0] for row in rows))))
    write_index(out, rows)

    if args.clean:
        keep = set(row[3] for row in rows)
        print("the pictures that are removed: %d" % clean_pictures(out, keep))

    if args.esrgan:
        rc = run_esrgan(args, out, x4)
        if rc != 0:
            print("the pass of the upscale failed (%d)" % rc, file=sys.stderr)
            return rc

    write_manifest(out, rows, x4)
    return 0


if __name__ == "__main__":
    sys.exit(main())
