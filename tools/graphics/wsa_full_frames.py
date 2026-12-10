#!/usr/bin/env python3
"""The full frames of the animations of the game.

The pack of the PNGs holds the frames of a movie (a WSA) the way the game
draws them: the pack holds the deltas of the frames, and the runtime lays
them over the page of the screen (the port,
WSAMovie_v1::displayPackDeltas and Screen::wrapped_decodeFrameDeltaPage).
A delta on its own is not a picture: it holds the pixels that the frame
changes and nothing else.  So the frames of the pack of a movie look
empty (a member that carries no base picture) or broken: that is the
reason why every second animation of the pack looks wrong.  It is not the
palette: the palette of a member is the palette of its scene, and the
pack is baked with it.

This tool builds the full frame of the screen for every frame of every
movie of the game: the background of the scene (the bitmap of the scene,
the CPS of the cutscene) with the frames of the movie laid over it, the
way of 1994:

  * the base picture of the member is written over the page (the port,
    WSAMovie_v1::displayFrame: the base picture is applied when the movie
    is drawn for the first time, and it is XORed over the page when the
    member carries the flag of the XOR);
  * the delta of every frame after it is XORed over the page (the port,
    Screen::wrapped_decodeFrameDeltaPage: the program of the frame is
    walked over the picture of the screen, the column of the program goes
    over the width of the movie, and the writes that leave the rectangle
    of the movie land under it);
  * the place of the movie is the place of the script plus the x_add and
    the y_add of the header (the port, WSAMovie_v2::displayFrame).

The colours are the colours of the scene: the composite is built in the
space of the indices of the page, and the palette is the one of the
member when the member carries a palette of its own (the runtime loads
it into the palette of the screen when the movie is played) and the one
of the scene otherwise.  The slots of the palette that the composite
uses are made unique (the rule of fix_palette), so the runtime turns
every colour back into the index it was drawn with.

The tree of the frames is not in the pack: the runtime draws the
background itself, and a full screen PNG in the pack would break the
draw.  The tree is the delivery of the animations for the tools that
bake them (ffmpeg, ComfyUI).

Usage:
    python3 tools/graphics/wsa_full_frames.py --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG \\
        --census docs/port/census/scenes \\
        --palette-dir docs/port/census/scenes/palettes \\
        --palettes docs/port/census/palettes \\
        --out game/graphics/full
"""

import argparse
import collections
import csv
import hashlib
import json
import os
import struct
import sys
import zlib

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4  # noqa: E402
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402
from wsa_composite import apply_delta_screen, place_of  # noqa: E402
from wsa_port import WsaMember, decode_frame4_into, looks_like_wsa  # noqa: E402

TOOL_NAME = "tools/graphics/wsa_full_frames.py"

# The size of the screen of the game.
SCREEN_W = 320
SCREEN_H = 200

# The tick of the game: the engine runs at sixty ticks a second
# (lolcore/game/engine/kyra_v1.cpp).
TICK_MS = 16

# The flag of the XOR of a member (the header of a WSA).
WF_XOR = 0x02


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
    """Read a 768 byte palette dump into a list of 256 (r, g, b)."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) != 768:
        raise ValueError("%s: %d bytes, expected 768" % (path, len(data)))
    return [(data[i * 3], data[i * 3 + 1], data[i * 3 + 2]) for i in range(256)]


def palette_bytes(colors):
    out = bytearray()
    for r, g, b in colors:
        out += bytes((r & 0xFF, g & 0xFF, b & 0xFF))
    return bytes(out)


def free_color(color, taken):
    """A colour near the given one that no slot of the palette has."""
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
    palette of the screen, and the index of a colour is the FIRST entry
    of the palette that has it.  A used slot whose colour is also the
    colour of an earlier slot would be found under the wrong index.

    So every slot that has the colour of a used slot and stands before it
    is moved out of the way.  A slot that the composite does not use is
    moved and the picture does not change.  A used slot that shares its
    colour with another used slot is moved by one, and the picture of the
    member carries the colour of the slot that was moved.
    """
    out = list(colors)
    used = set(slot for slot in used if 0 <= slot < len(out))
    taken = set(out)
    first = {}
    for index, color in enumerate(out):
        if color not in first:
            first[color] = index

    moved = 0
    moved_used = 0
    for slot in sorted(used):
        color = out[slot]
        earlier = [i for i in range(slot) if out[i] == color]
        if not earlier:
            continue
        if any(i in used for i in earlier):
            new = free_color(color, taken)
            out[slot] = new
            taken.add(new)
            first[new] = slot
            moved += 1
            moved_used += 1
        else:
            for i in earlier:
                new = free_color(color, taken)
                out[i] = new
                taken.add(new)
                first[new] = i
            first[color] = slot
            moved += len(earlier)
    return out, moved, moved_used


def decode_bitmap(raw):
    """Decode a bitmap of the game (a CPS) into the plane of its indices."""
    if not raw or len(raw) < 10:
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
    return plane


def own_palette_of_cps(raw):
    """The palette of a bitmap of the game (a CPS), in the 8 bit form.

    The palette of the file is 6 bit (the VGA form): the port expands it
    when it hands it over to the host ((v * 0xFF) / 0x3F).
    """
    if not raw or len(raw) < 10:
        return None
    pal_size = struct.unpack_from("<H", raw, 8)[0]
    if pal_size < 0x300:
        return None
    pal = raw[10:10 + 0x300]
    if len(pal) != 0x300:
        return None
    colors = []
    for i in range(256):
        colors.append(((pal[i * 3] & 0x3F) * 0xFF // 0x3F,
                       (pal[i * 3 + 1] & 0x3F) * 0xFF // 0x3F,
                       (pal[i * 3 + 2] & 0x3F) * 0xFF // 0x3F))
    return colors


def own_palette_of_wsa(wsa, raw):
    """The palette of a member that carries one, in the 8 bit form."""
    if not wsa.has_own_palette():
        return None
    pal = raw[wsa.palette_offset:wsa.palette_offset + 0x300]
    if len(pal) != 0x300:
        return None
    colors = []
    for i in range(256):
        colors.append(((pal[i * 3] & 0x3F) * 0xFF // 0x3F,
                       (pal[i * 3 + 1] & 0x3F) * 0xFF // 0x3F,
                       (pal[i * 3 + 2] & 0x3F) * 0xFF // 0x3F))
    return colors


def composite_frames(wsa, background, x, y):
    """The frames of the screen for every frame of a movie.

    The background is the plane of the indices of the page of the screen
    (the bitmap of the scene, or an empty page), and the frames of the
    movie are laid over it the way of 1994.
    """
    canvas = np.frombuffer(background, dtype=np.uint8).reshape(
        SCREEN_H, SCREEN_W).copy()
    frames = []
    delta = np.zeros(wsa.delta_buffer_size, dtype=np.uint8)

    if wsa.first_frame:
        # The base picture of the member: the port decodes it when the
        # member is opened and writes it over the page on the first draw
        # (it is XORed over the page when the member carries the flag of
        # the XOR).
        decode_frame4_into(wsa.frame_data, delta)
        apply_delta_screen(canvas, x, y, wsa.width, delta,
                           not (wsa.flags & WF_XOR))
    frames.append(canvas.copy())

    for frame in range(1, wsa.num_frames):
        decode_frame4_into(wsa.frame_program(frame), delta)
        apply_delta_screen(canvas, x, y, wsa.width, delta, False)
        frames.append(canvas.copy())

    return frames


def rgba_of(plane, colors):
    """The RGBA of a plane of indices under the palette."""
    rgba = np.zeros((SCREEN_H, SCREEN_W, 4), dtype=np.uint8)
    table = np.array(colors, dtype=np.uint8)
    rgb = table[np.clip(plane, 0, 255)]
    rgba[:, :, 0] = rgb[:, :, 0]
    rgba[:, :, 1] = rgb[:, :, 1]
    rgba[:, :, 2] = rgb[:, :, 2]
    rgba[:, :, 3] = 255
    return rgba.tobytes()


def read_census(census):
    """The scenes of the movies: the script, the background, the place."""
    path = os.path.join(census, "animations.tsv")
    out = {}
    if not os.path.exists(path):
        return out
    with open(path) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        index = {name: i for i, name in enumerate(head)}

        def value(row, name, default=""):
            if name not in index or index[name] >= len(row):
                return default
            return row[index[name]]

        for line in handle:
            row = line.rstrip("\n").split("\t")
            member = value(row, "member").upper()
            if not member:
                continue

            def number(name):
                text = value(row, name, "")
                try:
                    return int(text)
                except ValueError:
                    return None

            out.setdefault(member, []).append({
                "script": value(row, "script"),
                "index": number("anim_index"),
                "x": number("x"),
                "y": number("y"),
                "delay_ticks": number("delay_ticks"),
                "background": value(row, "background").upper(),
                "palette_key": value(row, "palette_key"),
                "tracks": [t for t in value(row, "tracks").split(",") if t.strip()],
            })
    return out


def read_palettes(directory):
    """The palettes of the scenes: the name of the scene and its colours."""
    out = {}
    if not directory or not os.path.isdir(directory):
        return out
    for name in sorted(os.listdir(directory)):
        path = os.path.join(directory, name)
        if not os.path.isfile(path) or os.path.getsize(path) != 768:
            continue
        out[name] = read_palette(path)
    return out


def read_corpus(pak_dir, extra_dirs, index_path=None):
    """The members of the PAK corpus: the name and the bytes of every copy.

    The index of the corpus is the slow part of the tool (every container
    is read to find the members of it), so it is kept in a file: the paths
    of the index are the paths of the machine that built it, and the tool
    opens the containers of the tree it runs in.
    """
    index = None
    if index_path and os.path.exists(index_path):
        with open(index_path) as handle:
            index = json.load(handle)
        for name, info in index["pak_files"].items():
            info["path"] = os.path.join(pak_dir, os.path.basename(name))
    if index is None:
        index = build_index(pak_dir)
        if index_path:
            with open(index_path, "w") as handle:
                json.dump(index, handle)
    layer_prefixes = []
    for extra in extra_dirs:
        merge_layer(index, extra)
        layer_prefixes.append(
            os.path.basename(os.path.normpath(extra)).upper() + "/")

    corpus = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not (name.endswith(".WSA") or name.endswith(".CPS")):
                    continue
                handle.seek(entry["offset"])
                raw = handle.read(entry["size"])
                corpus.setdefault(name, []).append((pak, raw))
    return corpus


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--extra-pak-dir", action="append", default=[])
    parser.add_argument("--census", default="docs/port/census/scenes",
                        help="the census of the scenes (the table of the "
                             "animations)")
    parser.add_argument("--palette-dir",
                        default="docs/port/census/scenes/palettes",
                        help="the palettes of the scenes")
    parser.add_argument("--palettes", default="docs/port/census/palettes",
                        help="the dumps of the palettes of the host")
    parser.add_argument("--tim", default="port/data/tim.json",
                        help="the data of the cinematics")
    parser.add_argument("--out", default="game/graphics/full",
                        help="the tree of the full frames")
    parser.add_argument("--default-key", default="pub065",
                        help="the palette of the scene when the scene of the "
                             "member is not known")
    parser.add_argument("--only", default=None,
                        help="the members to build (a comma separated list)")
    parser.add_argument("--index", default="docs/port/census/pak-index.json",
                        help="the file with the index of the corpus")
    args = parser.parse_args(argv)

    corpus = read_corpus(args.pak_dir, args.extra_pak_dir, args.index)
    census = read_census(args.census)
    palettes = read_palettes(args.palette_dir)
    blocks = load_blocks(args.tim) if args.tim and os.path.exists(args.tim) else {}

    # The palettes of the host: the dumps of the scenes that the census of
    # the draws measured (the file pal.NNN is the palette of the
    # publication NNN).
    pub = {}
    if args.palettes and os.path.isdir(args.palettes):
        for name in sorted(os.listdir(args.palettes)):
            path = os.path.join(args.palettes, name)
            if not os.path.isfile(path) or os.path.getsize(path) != 768:
                continue
            key = "pub%s" % name[4:] if name.startswith("pal.") else name
            pub[key] = read_palette(path)
    palettes.update(pub)

    wanted = None
    if args.only:
        wanted = set(name.strip().upper() for name in args.only.split(",")
                     if name.strip())

    members = sorted(name for name in corpus if name.endswith(".WSA"))
    if wanted is not None:
        members = [name for name in members if name in wanted]

    os.makedirs(args.out, exist_ok=True)

    rows = []
    errors = 0
    png_count = 0
    frames_total = 0
    with_background = 0
    without_background = 0
    moved_total = 0
    moved_used_total = 0
    moved_slots = 0
    moved_pixels = 0
    summaries = []

    for member in members:
        copies = corpus[member]
        # The copy that the engine reads is the copy of the container that
        # is open: the first copy of the member is the one of the container
        # that the engine opens first.
        pak, raw = copies[0]
        if not looks_like_wsa(raw):
            print("ERROR: %s is not a WSA" % member, file=sys.stderr)
            errors += 1
            continue

        wsa = WsaMember(raw)
        scenes = census.get(member, [])
        scene = None
        for candidate in scenes:
            if candidate["background"]:
                scene = candidate
                break
        if scene is None and scenes:
            scene = scenes[0]

        # The background of the scene: the bitmap of the cutscene, or the
        # bitmap of the cinematics (the movie of the cinematics is drawn
        # over the bitmap of the same name).
        background_name = ""
        place_x = wsa.x_add
        place_y = wsa.y_add
        block = blocks.get(member)
        cinematic = bool(block and block.get("cps"))
        if cinematic:
            background_name = block["cps"].upper()
            place_x, place_y = place_of(block, wsa.x_add, wsa.y_add)
        elif scene and scene["background"]:
            background_name = scene["background"]
            if scene["x"] is not None:
                place_x = scene["x"] + wsa.x_add
            if scene["y"] is not None:
                place_y = scene["y"] + wsa.y_add

        background = None
        if background_name and background_name in corpus:
            # The copy of the background that the runtime reads: the movie
            # and its background are read from the container that is open,
            # so the copy of the container of the movie is the copy of the
            # background (the pack of the colours does the same).
            chosen = None
            for other_pak, other_raw in corpus[background_name]:
                if other_pak == pak:
                    chosen = other_raw
                    break
            if chosen is None:
                chosen = corpus[background_name][0][1]
            background = decode_bitmap(chosen)
        if background is None:
            background = bytes(SCREEN_W * SCREEN_H)
            if background_name:
                print("WARNING: %s: the background %s does not decode" % (
                    member, background_name), file=sys.stderr)

        # The palette of the screen: the palette of the file the
        # picture is baked from.  A cinematic is drawn over the bitmap of
        # its scene and the picture of its frame holds the bitmap: the
        # palette is the one of the bitmap.  An animation of a scene is
        # drawn over the picture of the scene: the palette is the one of
        # the member when the member carries one (the runtime loads it into
        # the palette of the screen when the movie is played) and the one of
        # the scene otherwise.
        key = ""
        colors = None
        own = own_palette_of_wsa(wsa, raw)
        if cinematic:
            # A cinematic is drawn over the bitmap of its scene and the
            # picture of its frame holds the bitmap: the palette is the one
            # of the bitmap (the pack of the colours bakes it the same way).
            if background_name in corpus:
                colors = own_palette_of_cps(corpus[background_name][0][1])
                for other_pak, other_raw in corpus[background_name]:
                    if other_pak == pak:
                        colors = own_palette_of_cps(other_raw)
                        break
            if colors is None:
                colors = own
                key = "own"
            else:
                key = "scn." + background_name
        elif own is not None:
            colors = own
            key = "own"
        else:
            candidates = []
            if scene and scene["palette_key"]:
                candidates.append(scene["palette_key"])
            if background_name:
                candidates.append("scn." + background_name)
            if block and block.get("cps"):
                candidates.append("scn." + block["cps"].upper())
            for candidate in candidates:
                if candidate in palettes:
                    colors = palettes[candidate]
                    key = candidate
                    break
            if colors is None and args.default_key in palettes:
                colors = palettes[args.default_key]
                key = args.default_key
            if colors is None:
                print("ERROR: %s: the palette of the scene is not known" % member,
                      file=sys.stderr)
                errors += 1
                continue

        frames = composite_frames(wsa, background, place_x, place_y)

        # The slots of the palette that the composite uses: the whole
        # picture, the background included (the index 0 of a bitmap of the
        # game is a colour like any other).
        used = set()
        for frame in frames:
            used.update(np.unique(frame).tolist())
        original = list(colors)
        colors, moved, moved_used = fix_palette(colors, used)
        moved_total += moved
        moved_used_total += moved_used
        if moved_used:
            # The slots that the picture uses and that the rule moved: the
            # pixels of these slots change their colour.  The rule makes
            # the runtime turn every colour back into the index it was
            # drawn with, and the price is the colour of these pixels.
            changed_slots = [slot for slot in sorted(used)
                             if colors[slot] != original[slot]]
            changed = 0
            for frame in frames:
                changed += int(np.count_nonzero(np.isin(frame, changed_slots)))
            moved_pixels += changed
            moved_slots += moved_used

        directory = os.path.join(args.out, member)
        os.makedirs(directory, exist_ok=True)
        for old in os.listdir(directory):
            if old.endswith(".png"):
                os.remove(os.path.join(directory, old))

        names = []
        for number, frame in enumerate(frames):
            data = png_bytes(SCREEN_W, SCREEN_H, rgba_of(frame, colors))
            name = "frame_%03d.png" % number
            with open(os.path.join(directory, name), "wb") as handle:
                handle.write(data)
            names.append(name)
            png_count += 1
            frames_total += 1
            rows.append([member, name, str(number), "320", "200",
                         hashlib.sha256(data).hexdigest()])

        if background_name:
            with_background += 1
        else:
            without_background += 1

        delay = scene["delay_ticks"] if scene else None
        meta = {
            "member": member,
            "frames": len(frames),
            "width": wsa.width,
            "height": wsa.height,
            "screen": [SCREEN_W, SCREEN_H],
            "x_add": wsa.x_add,
            "y_add": wsa.y_add,
            "x": place_x,
            "y": place_y,
            "background": background_name or None,
            "palette_key": key,
            "palette_moved": moved,
            "frame_delay_ticks": delay,
            "frame_delay_ms": delay * TICK_MS if delay else None,
            "duration_ms": (len(frames) * delay * TICK_MS) if delay else None,
            "scripts": sorted(set(s["script"] for s in scenes if s["script"])),
            "folder": os.path.join(os.path.basename(args.out), member),
            "tool": TOOL_NAME,
        }
        with open(os.path.join(directory, "meta.json"), "w") as handle:
            json.dump(meta, handle, indent=1, sort_keys=True)
            handle.write("\n")
        summaries.append(meta)

        print("%-16s %3d frames  %4dx%-4d at (%4d,%4d)  %-20s %s" % (
            member, len(frames), wsa.width, wsa.height, place_x, place_y,
            background_name or "-", key))

    header = ["member", "png", "frame", "width", "height", "sha256_png"]
    with open(os.path.join(args.out, "manifest.tsv"), "w") as handle:
        handle.write("\t".join(header) + "\n")
        for row in rows:
            handle.write("\t".join(row) + "\n")

    summary = {
        "tool": TOOL_NAME,
        "members": len(members),
        "frames": frames_total,
        "pngs": png_count,
        "with_background": with_background,
        "without_background": without_background,
        "palette_slots_moved": moved_total,
        "palette_slots_moved_used": moved_used_total,
        "palette_pixels_changed": moved_pixels,
        "errors": errors,
    }
    with open(os.path.join(args.out, "summary.json"), "w") as handle:
        json.dump(summary, handle, indent=1, sort_keys=True)

    print("the full frames: %d members, %d frames, %d PNGs" % (
        len(members), frames_total, png_count))
    print("the background of the scene: %d members with it, %d without" % (
        with_background, without_background))
    print("the slots of the palette that were moved: %d (%d of them are in the picture)" % (
        moved_total, moved_used_total))
    print("the pixels that the rule of the palette changes: %d" % moved_pixels)
    print("the tree: %s" % args.out)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
