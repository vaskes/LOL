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
the cells of the primitive, the transparency of every tile of it and the
palette of the map.  This tool makes the picture of the factor of 1 out of
the dumps, the model of the upscale makes the picture of the factor of 4 out
of it, and the manifest of the art is a manifest of a pack: the key of the
primitive is the member, and the picture of the factor of 4 of the primitive
is the picture of the member.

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

    python3 tools/graphics/esrgan_batch.py --path=game/graphics/maps_x4/x1 \\
        --model=... --output=game/graphics/maps_x4/x4 --batch=1

    python3 tools/graphics/build_map_art.py --out=game/graphics/maps_x4 \\
        --manifest-only
"""
import argparse
import hashlib
import os
import struct
import subprocess
import sys

MAGIC = b"MAPPRIM2"
PALETTE = 128

HEADER = ["pak", "member", "frame", "png", "width", "height", "sha256_png",
          "png_x4", "width_x4", "height_x4"]


def read_dump(path):
    """The primitive of the map of the location: the indices of the palette
    of the cells, the transparency of the tiles and the palette."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) < 16 or data[:8] != MAGIC:
        return None
    width, height, tiles_x, tiles_y = struct.unpack("<4H", data[8:16])
    at = 16
    palette = data[at:at + PALETTE * 3]
    at += PALETTE * 3
    transparent = data[at:at + tiles_x * tiles_y]
    at += tiles_x * tiles_y
    empty = data[at:at + width * height]
    at += width * height
    cells = data[at:at + width * height]
    if len(cells) != width * height:
        return None
    return width, height, tiles_x, tiles_y, palette, transparent, empty, cells


def write_picture(dump, path):
    """The picture of the factor of 1 of the primitive."""
    from PIL import Image

    width, height, tiles_x, tiles_y, palette, transparent, empty, cells = dump

    pixels = bytearray()
    for row in range(height):
        for col in range(width):
            index = cells[row * width + col]
            # The tile that is laid over the ground of the location is
            # transparent where its index is the index of 0, and the
            # tile that holds no block of a wall is transparent as a
            # whole: the game lays the ground of the location over it.
            # The cell of a block of a wall whose colour is the index
            # of 0 is a black cell and not a hole.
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

    # The name of the picture is the digest of the picture: the server of
    # the upscale keeps the answer of a workflow under the name of its
    # input, and the answer of a picture that has changed must be made
    # again.
    with open(path, "rb") as handle:
        digest = hashlib.sha256(handle.read()).hexdigest()[:16]
    named = os.path.join(os.path.dirname(path), "%s.png" % digest)
    if named != path:
        os.replace(path, named)
    return named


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


def write_index(out, pairs):
    """The index of the pictures: the key of the primitive and the name of
    the picture of the factor of 1."""
    path = os.path.join(out, "x1", "index.tsv")
    lines = ["\t".join([key, name]) for key, name in sorted(pairs)]
    with open(path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    return path


def read_index(out):
    """The index of the pictures of the factor of 1."""
    path = os.path.join(out, "x1", "index.tsv")
    pairs = []
    with open(path, "r", encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if not line:
                continue
            key, name = line.split("\t")
            pairs.append((key, name))
    return pairs


def write_manifest(out, pairs):
    """The manifest of the art of the maps: a manifest of a pack."""
    lines = ["\t".join(HEADER)]
    have_x4 = 0
    for key, name in sorted(pairs):
        png = "x1/%s.png" % name
        row = ["MAP", key, "0", png, "", ""]
        path = os.path.join(out, png)
        if os.path.exists(path):
            with open(path, "rb") as handle:
                data = handle.read()
            row[4] = str(struct.unpack(">I", data[16:20])[0])
            row[5] = str(struct.unpack(">I", data[20:24])[0])
            row.append(hashlib.sha256(data).hexdigest())
        else:
            row.append("")
        if os.path.exists(os.path.join(out, "x4", "%s.png" % name)):
            have_x4 += 1
            row += ["x4/%s.png" % name, str(int(row[4]) * 4), str(int(row[5]) * 4)]
        else:
            row += ["", "", ""]
        lines.append("\t".join(row))
    path = os.path.join(out, "manifest.tsv")
    with open(path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    print("the manifest of the art of the maps: %s (%d primitives, %d of the factor of 4)"
          % (path, len(pairs), have_x4))
    return path


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--dumps", default="",
                        help="the folder of the dumps of the primitives")
    parser.add_argument("--out", required=True,
                        help="the folder of the art of the maps")
    parser.add_argument("--esrgan", action="store_true",
                        help="the pass of the model of the upscale")
    parser.add_argument("--manifest-only", action="store_true",
                        help="only the manifest of the art that is there")
    parser.add_argument("--esrgan-tool",
                        default="AssetsImprovementPipelines/ESRGAN/upscale_gfx.py",
                        help="the tool of the pass of the upscale")
    parser.add_argument("--model", default="4x-PocketMonsters-Alpha.pth",
                        help="the file of the model")
    parser.add_argument("--workflow",
                        default="AssetsImprovementPipelines/ESRGAN/esrgan_pocketmonsters.json",
                        help="the file of the workflow")
    parser.add_argument("--server", default="http://127.0.0.1:8188",
                        help="the server of the upscale")
    args = parser.parse_args()

    x1 = os.path.join(args.out, "x1")
    x4 = os.path.join(args.out, "x4")

    if args.manifest_only:
        pairs = read_index(args.out)
        print("the primitives of the maps: %d" % len(pairs))
        write_manifest(args.out, pairs)
        return 0

    if not args.dumps:
        print("the folder of the dumps is not named", file=sys.stderr)
        return 1
    if not os.path.isdir(args.dumps):
        print("there is no such folder: %s" % args.dumps, file=sys.stderr)
        return 1

    dumps = sorted(name for name in os.listdir(args.dumps) if name.endswith(".bin"))
    pairs = []
    for name in dumps:
        key = name[:-4]
        dump = read_dump(os.path.join(args.dumps, name))
        if not dump:
            print("the dump %s is not a primitive of a map" % name, file=sys.stderr)
            continue
        path = write_picture(dump, os.path.join(x1, "%s.png" % key))
        pairs.append((key, os.path.splitext(os.path.basename(path))[0]))
    print("the primitives of the maps: %d" % len(pairs))
    write_index(args.out, pairs)

    if args.esrgan:
        rc = run_esrgan(args, x1, x4)
        if rc != 0:
            print("the pass of the upscale failed (%d)" % rc, file=sys.stderr)
            return rc

    write_manifest(args.out, pairs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
