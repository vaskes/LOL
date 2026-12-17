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

The manifest of the pack carries one row per PNG and per container that
holds the member: a member that is in two containers is read by the engine
from the container that is open, so the pack holds a copy of the member for
every container that holds it.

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

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4, read_vga_palette  # noqa: E402
from monster_sprites import monster_frames, read_spawn_keys  # noqa: E402
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from shp_renderer import apply_color_table, parse_shp, strip_cps_container  # noqa: E402
from pack_page import frame_rgba_page, used_slots_page  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402
from wsa_composite import (apply_delta_screen, composite_planes, kinds_of,  # noqa: E402
                         place_of)
from wsa_port import WsaMember, decode_frame4_into, looks_like_wsa  # noqa: E402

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


def load_history_chain(path):
    """The order of the members of the histories of the game.

    The game draws the members of one history one after the other over the
    page of the book, and the page keeps the drawing of the members that
    came before: the deltas of a member are laid over the picture of the
    page, and the picture of the page is the picture of the members before
    it.  The picture of the pack is the picture of the page, so it holds
    the drawing of the whole history up to the member.

    The table is the data of the history of the game (the executable holds
    the parts of the history: the voice and the name of the member of every
    part) and the play of the port (lolcore/game/sequence/sequences_lol.cpp:
    the part 9 plays the member b of the history 6 over the picture of the
    member a, and the part 22 plays the members a, b, c and d of the
    history 18 over the picture of the page).

    The flag of the redraw (the last column of the table): the page is
    restored to the parchment before the member is played, and the member is
    drawn over the parchment and not over the drawing of the members that
    came before.  The game does it for no member of the two histories: the
    part 9 plays the member b of the history 6 over the picture of the
    member a, and the part 23 plays the member e of the history 18 over the
    picture of the members a, b, c and d, and neither of the two parts
    restores the page before them.  So every member of the table is drawn
    over the drawing of the members that came before it.
    """
    groups = {}
    redraw = set()
    with open(path) as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            fields = line.split("\t")
            if len(fields) < 4:
                continue
            group = fields[0]
            order = int(fields[1])
            member = fields[2]
            groups.setdefault(group, []).append((order, member))
            if fields[3].strip() in ("1", "redraw"):
                redraw.add(member)
    for members in groups.values():
        members.sort()
    table = {}
    for group, members in groups.items():
        for order, member in members:
            table[member] = (order, members)
    return table, redraw


def load_scene_overlays(path):
    """The pieces of the atlas of a background that the game lays over the
    animation of the scene.

    The script of the game copies a piece of the atlas of the background
    into the page of the screen over the animated character (the
    copyRegion of the script of the level), so the character is behind the
    piece of the table.  The pack holds the picture of the page, so the
    piece is laid over the frames of the composite.

    The table: the member, the background, the piece of the atlas (the x and
    the y of the source in the picture of the background, the width and the
    height of it) and the place of the piece in the picture of the composite
    (the x and the y of the destination).
    """
    table = {}
    if not path or not os.path.exists(path):
        return table
    with open(path) as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            fields = line.split("\t")
            if len(fields) < 8:
                continue
            member = fields[0].strip()
            try:
                values = tuple(int(field.strip()) for field in fields[2:8])
            except ValueError:
                continue
            table[member] = values
    return table


def apply_overlay(canvas, plane, width, cw, ch, overlay, mask=None):
    """Lay a piece of the atlas of the background over the picture.

    The piece is cut out of the picture of the background and put over the
    picture of the composite; the pixels of the index 0 of the piece are
    transparent and change nothing (the copyRegion of the game copies the
    pixels that are not transparent).
    """
    src_x, src_y, piece_w, piece_h, dst_x, dst_y = overlay
    for row in range(piece_h):
        crow = dst_y + row
        if crow < 0 or crow >= ch:
            continue
        source = (src_y + row) * width + src_x
        base = crow * cw
        for column in range(piece_w):
            value = plane[source + column]
            if not value:
                continue
            ccol = dst_x + column
            if ccol < 0 or ccol >= cw:
                continue
            canvas[base + ccol] = value
            if mask is not None:
                mask[base + ccol] = 0


def chain_frames(wsa, chain, redraw, raw_of, region, cw, ch, cx, cy, ax, ay):
    """The frames of the picture of the page for a member of a history.

    The members of a history of the game are drawn one after the other over
    the page of the book, and the picture of the page keeps the drawing of
    the members that came before: the deltas of a member are laid over the
    picture of the page.  The picture of the pack is the picture of the
    page, so it holds the drawing of the whole history up to the member.

    The flag of the redraw: the page is restored to the parchment before the
    member is played, and the member is drawn over the parchment and not
    over the drawing of the members that came before.  The game does it for
    no member of the two histories (the part 9 plays the member b of the
    history 6 over the member a, and the part 23 plays the member e of the
    history 18 over the members a, b, c and d).

    The region is the picture of the background of the scene (the indices of
    the page), raw_of gives the bytes of the member of a name.
    """
    order, members = chain
    page = np.frombuffer(bytes(region), dtype=np.uint8).reshape(ch, cw).copy()
    if not redraw:
        for prev_order, prev_member in members:
            if prev_order >= order:
                break
            prev_raw = raw_of(prev_member)
            if not prev_raw:
                continue
            prev_wsa = WsaMember(prev_raw)
            prev_delta = bytearray(prev_wsa.delta_buffer_size)
            for number in range(1, prev_wsa.num_frames):
                decode_frame4_into(prev_wsa.frame_program(number), prev_delta)
                apply_delta_screen(page, prev_wsa.x_add - cx,
                                   prev_wsa.y_add - cy, prev_wsa.width,
                                   np.frombuffer(bytes(prev_delta), dtype=np.uint8),
                                   False)

    frames = [(cw, ch, bytes(page.tobytes()))]
    delta = bytearray(wsa.delta_buffer_size)
    for number in range(1, wsa.num_frames):
        decode_frame4_into(wsa.frame_program(number), delta)
        apply_delta_screen(page, ax, ay, wsa.width,
                           np.frombuffer(bytes(delta), dtype=np.uint8), False)
        frames.append((cw, ch, bytes(page.tobytes())))
    return frames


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

# The colour of an empty slot of the palettes of the game (63, 0, 63 in the
# 6 bit form of the files): the palette of a picture of a scene keeps it in
# the slots the picture does not draw.
PLACEHOLDER_MAGENTA = (255, 0, 255)


def general_colour(general, slot):
    """The colour of the half of the general layer for a slot of it.

    The slots 192..195 of the general layer are the four special colours of
    the figure of 1994 (the engine fills them from the palette of the figure
    of the moment, Screen::loadSpecialColors), and the palette of the layer
    keeps the placeholder magenta in them: the nearest real colour of the
    layer is taken for such a slot.
    """
    if not general or not (0 <= slot < len(general)):
        return None
    if general[slot] != PLACEHOLDER_MAGENTA:
        return general[slot]
    for step in range(1, len(general)):
        for candidate in (slot + step, slot - step):
            if 0 <= candidate < len(general) \
                    and general[candidate] != PLACEHOLDER_MAGENTA:
                return general[candidate]
    return None


def resolve_placeholders(colors, used, general):
    """The placeholder magenta of the reserved half is not a colour.

    The upper half of the palette of the screen is the half of the general
    layer (the interface), and the picture of a scene of the cinematics
    carries its own half alone: the reserved half of such a palette keeps the
    placeholder magenta in almost every slot (the palette of PIGGY.CPS of the
    camp holds the magenta in the slots 157..254).  The deltas of the movies
    that the game draws into the page of the indices (the flag of the camp,
    SITEFLAG.WSA, draws the values 172, 195 and 220) reach that half, and the
    picture of the pack came out with magenta pixels: the slot of the
    reserved half takes the colour of the same slot of the palette of the
    general layer (scn.GENERAL).  A slot of the own half of the picture (the
    half of the level) is not touched: it belongs to the palette of the
    scene.
    """
    if not general:
        return colors, 0
    out = list(colors)
    changed = 0
    for slot in sorted(set(slot for slot in used if 0 <= slot < len(out))):
        if out[slot] != PLACEHOLDER_MAGENTA:
            continue
        if slot < len(out) // 2:
            continue
        colour = general_colour(general, slot)
        if colour is None:
            continue
        out[slot] = colour
        changed += 1
    return out, changed


def fix_palette(colors, used, keep=None):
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
            if keep is not None and slot in keep:
                # The picture of the member uses this slot: its colour is the
                # colour of the picture, and moving it would paint the
                # picture with another colour (the confetti of the history:
                # the white of the drawing turned magenta and cyan).  The
                # colour of the slot stays: the runtime turns the colour of a
                # pixel back into the first slot that has it, and that slot
                # has the same colour, so the picture is the same.
                continue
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
    return bytes(rgba)


def palette_is_grey(pal_bytes, slots):
    """The palette of a member is a grey ramp over the slots of its picture.

    The pages of the history (HIST##.CPS) carry the grey ramp of the 32
    tones of the drawing: the collections of 1994 wrote the drawing in the
    grey and the grey ramp went into the file with it.  One page is not a
    grey page: HIST27.CPS carries the colour palette of its painting (100
    colours, the same palette is the DRACPAL.PAL of the history) and its
    picture is a colour painting.
    """
    for slot in slots:
        if slot >= 256:
            continue
        r, g, b = pal_bytes[slot * 3], pal_bytes[slot * 3 + 1], pal_bytes[slot * 3 + 2]
        if not (r == g == b):
            return False
    return True


def sepia_palette(pal_bytes, backgnd_bytes):
    """The sepia of the colour palette of a page of the history.

    The rule of the operator (the 16th of December): the page of the
    history that is painted in colour is to be baked in the sepia of the
    other 27 pages of the book.  The brightness (the luma of the VGA) of
    the colour of every slot goes to the nearest tone of the 32 step sepia
    ramp of BACKGND.CPS -- the ramp is the first 32 slots of the palette of
    BACKGND.CPS (the palette of the history menu: the ramp is written four
    times over the first 128 slots of it).

    The slots of the page are 100 and the tones of the ramp are 32: the
    slots of one tone must tell them apart (the runtime turns the colour of
    a pixel back into the first slot that has it, and the gate of the pack
    measures it).  The first slot of a tone keeps the tone; every slot
    after it that takes a colour the palette already has takes the nearest
    colour that no slot has: the colour differs by a step of one of the
    channels of the sepia, which is the same tone for the eye.
    """
    ramp = [(backgnd_bytes[i * 3], backgnd_bytes[i * 3 + 1], backgnd_bytes[i * 3 + 2])
            for i in range(32)]

    def luma(r, g, b):
        return (r * 299 + g * 587 + b * 114) // 1000

    def free(sepia, taken):
        r, g, b = sepia
        for delta in range(1, 256):
            for candidate in ((r + delta, g, b), (r - delta, g, b),
                              (r, g + delta, b), (r, g - delta, b),
                              (r, g, b + delta), (r, g, b - delta)):
                if all(0 <= v <= 255 for v in candidate) \
                        and candidate != sepia and candidate not in taken:
                    return candidate
        return sepia

    tones = [luma(*tone) for tone in ramp]
    out = []
    taken = set()
    for slot in range(256):
        r, g, b = pal_bytes[slot * 3], pal_bytes[slot * 3 + 1], pal_bytes[slot * 3 + 2]
        l = luma(r, g, b)
        best = min(range(len(ramp)), key=lambda j: (abs(tones[j] - l), j))
        color = ramp[best]
        while color in taken:
            color = free(color, taken)
        taken.add(color)
        out.append(color)
    return bytes(v for color in out for v in color)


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


def read_monsters(path):
    """The members that are the monsters of the game: the scripts of the game
    load them with loadMonsterShapes, and the pack holds the whole sprite of
    every subclass of them (the monster and its equipment) instead of the
    parts of it."""
    members = set()
    if not path or not os.path.exists(path):
        return members

    with open(path) as handle:
        handle.readline()
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 1 or not row[0]:
                continue
            members.add(row[0].upper())
    return members


def read_palette_corrections(path):
    """The corrections of the palette: the member and the donor of its
    palette (the file palette_corrections.tsv next to this tool)."""
    donors = {}
    if not path or not os.path.exists(path):
        return donors
    with open(path) as handle:
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 2 or not row[0] or row[0].startswith("#"):
                continue
            if row[0].lower() == "member":
                continue
            donors[row[0].upper()] = row[1].upper()
    return donors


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



def read_scenes(path):
    """The table of the scenes: the animations that the scripts of the game
    play over a background of the game.

    The table is made by the tool tools/graphics/wsa_backgrounds.py: it
    reads the listings of the scripts of the game and tells, for every
    animation that is played, the background of the scene it is played
    over and the place of the animation on the screen.
    """
    scenes = []
    if not path or not os.path.exists(path):
        return scenes
    with open(path) as handle:
        header = handle.readline().rstrip("\n").split("\t")
        index = dict((name, number) for number, name in enumerate(header))
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header):
                continue

            def value(name, default=""):
                number = index.get(name)
                if number is None or number >= len(row):
                    return default
                return row[number]

            background = value("background").upper()
            member = value("member").upper()
            if not member:
                # A movie that no script plays over a background: the mode of
                # its draw is known all the same (the flags of the script).
                continue
            scenes.append({
                "script": value("script"),
                "member": member,
                "background": background,
                "x": int(value("x", "0") or 0),
                "y": int(value("y", "0") or 0),
                "bg_x": int(value("bg_x", "0") or 0),
                "bg_y": int(value("bg_y", "0") or 0),
                "bg_w": int(value("bg_w", "0") or 0),
                "bg_h": int(value("bg_h", "0") or 0),
                "bg_src_x": int(value("bg_src_x", "0") or 0),
                "bg_src_y": int(value("bg_src_y", "0") or 0),
                "bg_dst_x": int(value("bg_dst_x", "0") or 0),
                "bg_dst_y": int(value("bg_dst_y", "0") or 0),
                "ax": int(value("ax", "0") or 0),
                "ay": int(value("ay", "0") or 0),
                "page": value("page") == "True",
            })
            if not background:
                # The movie is played without a background of the scene: the
                # composite of the scene is not made for it.
                scenes[-1]["background"] = ""
    return scenes


def picture_box(plane, width, height):
    """The box of the picture of a bitmap of the game: the rectangle of the
    pixels that are not the index 0.  The picture of a bitmap of the game
    is in the left upper corner of the page of the screen, and the rest of
    the page is the colour of the index 0."""
    x1, y1, x2, y2 = width, height, -1, -1
    for y in range(height):
        row = plane[y * width:(y + 1) * width]
        for x in range(width):
            if row[x]:
                if x < x1:
                    x1 = x
                if x > x2:
                    x2 = x
                if y < y1:
                    y1 = y
                if y > y2:
                    y2 = y
    if x2 < 0:
        return (0, 0, width, height)
    return (x1, y1, x2 - x1 + 1, y2 - y1 + 1)


def crop_plane(plane, width, height, w, h):
    """The part of the picture of a bitmap of the game that the game shows.

    The picture of a bitmap of the game is in the left upper corner of the
    page of the screen: the pack holds the picture in its real size, and
    the rest of the page of the screen is the colour of the index 0.
    """
    out = bytearray(w * h)
    for row in range(min(h, height)):
        src = row * width
        dst = row * w
        out[dst:dst + min(w, width)] = plane[src:src + min(w, width)]
    return bytes(out)


def picture_size(name, plane, width, height, sizes):
    """The real size of the picture of a bitmap of the game.

    The size is the region that the scripts of the game copy into the page
    of the screen, and the box of the pixels that are not the index 0: the
    picture of the file is never the size of the page of the screen.
    """
    w = h = 0
    if name in sizes:
        w, h = sizes[name]
    bx, by, bw, bh = picture_box(plane, width, height)
    return (max(w, bx + bw), max(h, by + bh))


def scene_name(scene):
    """The name of the composite of a scene in the pack."""
    return "%s@%s@%dx%d" % (scene["member"], scene["background"],
                            scene["x"], scene["y"])


def write_if_changed(path, data):
    """Write the bytes of a file of the bake; True when the write happened.

    The bake is idempotent (the card C015): a file that the pack already
    holds with the same bytes is not written again.  The old bake rewrote
    every picture on every run, so a re-bake left the pictures of the tree
    of the factor 4 older than the pictures of the pack they were made of
    (the proof of the order of the two trees that the adoption of the x4
    pipeline reads -- the card C015) and a second bake was not a no-op.
    """
    if os.path.isfile(path):
        with open(path, "rb") as handle:
            if handle.read() == data:
                return False
    directory = os.path.dirname(path)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(path, "wb") as handle:
        handle.write(data)
    return True


def wipe_old_frames(directory, keep):
    """The pictures of a previous build of the member that this build does
    not write again.  The pack holds one picture per frame of the member in
    the directory of the member, numbered from 0; this build writes keep
    frames, and the files with a larger index are pictures of an older
    layout (the raw frames of a member that became a composite of the scene,
    the extra delta of a switch of the mode) -- not pictures of the member
    any more, that neither the runtime nor the viewer must see."""
    if not os.path.isdir(directory):
        return 0
    removed = 0
    for name in os.listdir(directory):
        if name.startswith("frame_") and name.endswith(".png"):
            try:
                index = int(name[6:-4])
            except ValueError:
                continue
            if index >= keep:
                os.remove(os.path.join(directory, name))
                removed += 1
    return removed


def bake_scenes(args, scenes, copies_of, palettes_out, members_out, rows, tool_commit):
    """The composites of the scenes: the background of the scene with the
    animation of it over it.

    The frame of the composite is the size of the picture of the
    background (the real size of it, not the size of the page of the
    screen), and the animation is drawn over the background at the place
    of the screen that the script of the game gives it.
    """
    if not scenes:
        return 0, 0, 0

    chain_table, chain_redraw = load_history_chain(
        os.path.join(os.path.dirname(os.path.abspath(__file__)), "history_chain.tsv"))

    overlays = load_scene_overlays(
        os.path.join(os.path.dirname(os.path.abspath(__file__)), "scene_overlays.tsv"))

    # One composite for every background, movie and place: the same movie
    # may be played over two backgrounds (the dra of the level 8 is played
    # over the puddle and over the pedestal).
    unique = []
    seen = set()
    for scene in scenes:
        key = (scene["member"], scene["background"], scene["x"], scene["y"])
        if key in seen:
            continue
        seen.add(key)
        unique.append(scene)

    count = 0
    frames_total = 0
    bytes_total = 0
    errors = 0

    for scene in unique:
        member = scene["member"]
        background = scene["background"]
        if not background:
            # The movie is played without a background of the scene: there
            # is no composite of the scene for it.
            continue
        if scene["page"]:
            # The movie is drawn into the page of the indices: the deltas
            # of the frames are laid over the picture of the page, and the
            # pack holds the deltas, not the frames of the screen.
            print("SKIP: %s is drawn into the page, the pack holds its deltas" %
                  member)
            continue
        if background not in copies_of or member not in copies_of:
            print("ERROR: the scene of %s over %s is not in the delivery" %
                  (member, background), file=sys.stderr)
            errors += 1
            continue

        # The copy of the background of the container of the movie itself:
        # a name that lives in two containers (BRIDGE.CPS of the level of
        # the bridge and BRIDGE.CPS of the intro) takes the picture of the
        # container of the scene, not the first copy of the walk of the
        # paks.
        member_pak = copies_of[member][0][0]
        background_raw = None
        for candidate_pak, candidate_raw in copies_of[background]:
            if candidate_pak == member_pak:
                background_raw = candidate_raw
                break
        if background_raw is None:
            background_raw = copies_of[background][0][1]
        member_raw = copies_of[member][0][1]
        bitmap = decode_bitmap(background_raw)
        if bitmap is None:
            print("ERROR: the background %s does not decode" % background,
                  file=sys.stderr)
            errors += 1
            continue
        _kind, frames = decode_member(member, member_raw)
        if not frames:
            print("ERROR: the movie %s does not decode" % member, file=sys.stderr)
            errors += 1
            continue

        palette = member_own_palette(background_raw)
        if palette is None:
            print("ERROR: the background %s has no palette" % background,
                  file=sys.stderr)
            errors += 1
            continue
        colors = [(palette[i * 3], palette[i * 3 + 1], palette[i * 3 + 2])
                  for i in range(256)]

        # The palette of the movie: a member that carries a palette of its own
        # (the flag 0x01 of the header) is drawn with the colours of that
        # palette -- the engine loads it into the palette of the screen at the
        # play of the movie (wsamovie.cpp:85), so the pixels of the member are
        # the colours of that palette, whatever its first frame.  A member
        # that carries no palette of its own keeps the palette of the
        # background of the scene.
        movie_palette = member_own_palette(member_raw)
        if movie_palette is None:
            movie_colors = colors
        else:
            movie_colors = [(movie_palette[i * 3], movie_palette[i * 3 + 1],
                             movie_palette[i * 3 + 2]) for i in range(256)]

        width, height, plane = bitmap
        # The picture of the background: the region of the picture of the
        # bitmap of the game that the script of the game copies into the
        # page of the screen.  The composite is that picture with the
        # animation of the scene over it.
        cx, cy = scene["bg_src_x"], scene["bg_src_y"]
        cw, ch = scene["bg_w"], scene["bg_h"]
        if cw <= 0 or ch <= 0:
            cw, ch = picture_box(plane, width, height)[2:]
        # The place of the animation inside the picture of the background.
        ax = scene["ax"] - cx
        ay = scene["ay"] - cy
        movie_w, movie_h, _pixels = frames[0]

        # A movie that carries no first frame of its own is a chain of
        # deltas over the page: the engine lays them over the picture of
        # the page -- the background of the scene -- and the decode over
        # an empty base is garbage that grows over the frames (the yellow
        # jumble over the faces of the finale).  The fold over the picture
        # of the background is the picture of the page of 1994; its
        # indices are the indices of the page, so the palette of the
        # background draws them (verified by vision over the whole finale
        # class: GERON, DAWNFIN, RICHARDF, GIVE, BLINK -- clean, and the
        # animation real).
        wsa = WsaMember(member_raw)
        if _kind == "WSA" and not wsa.first_frame:
            underlay = bytearray()
            for row in range(movie_h):
                crow = ay + row
                for column in range(movie_w):
                    ccol = ax + column
                    if 0 <= crow < ch and 0 <= ccol < cw:
                        underlay.append(plane[(cy + crow) * width + cx + ccol])
                    else:
                        underlay.append(0)
            under = bytes(underlay)
            # A long chain of deltas laid cumulatively drifts to a jumble
            # when the movie's deltas are base-relative: RETURN1 (64
            # frames) is a clean ship at frame 0 and a blob of yellow
            # noise by frame 63 under the cumulative lay, while every
            # delta laid over the background alone stays clean (the
            # vision verdict).  The history family is chain-encoded --
            # HIST01 (61 frames) is the title of the game under the
            # cumulative lay and a blown-out mask under the base-relative
            # one, and HIST02 and HIST25 agree (the vision verdict) --
            # and every short chain (the accepted finale members of
            # 12-14 frames, RETURN2, TAPPING, NORM, the history of 16
            # frames) is clean under the cumulative lay.
            folded = wsa.decode(underlay=under)
            frames = [(movie_w, movie_h, folded[f])
                      for f in range(len(folded))]
            movie_palette = None
            # The history bakes under the palette of the movie itself
            # (option B of the instruction of 12.12): the parchment of
            # the composite brightens by one step -- the way the screen
            # palette did under the deltas of the runtime of 1994 and
            # the way the operator verified the history in the game.
            hist_pal = member_own_palette(member_raw) if member.startswith("HIST") else None
            if hist_pal is not None:
                colors = [(hist_pal[i * 3], hist_pal[i * 3 + 1], hist_pal[i * 3 + 2])
                          for i in range(256)]

        # The members of a history of the game are drawn one after the other
        # over the page of the book: the deltas of a member are laid over the
        # picture of the page, and the picture of the page keeps the drawing
        # of the members that came before.  The picture of the pack is the
        # picture of the page, so it holds the drawing of the whole history up
        # to the member: the member c of the history 18 alone is a jumble of
        # fragments (its deltas are laid over the picture of the members a
        # and b), and over the picture of the page it is the third figure of
        # the drawing.
        absolute = False
        chain = chain_table.get(member)
        if chain is not None:
            region = bytearray()
            for row in range(ch):
                source = (cy + row) * width + cx
                region += plane[source:source + cw]

            def raw_of(name):
                copy = copies_of.get(name)
                return copy[0][1] if copy else None

            frames = chain_frames(wsa, chain, member in chain_redraw, raw_of,
                                  region, cw, ch, cx, cy, ax, ay)
            absolute = True

        # De-duplication: the composite of a scene is laid in the folder of
        # the member itself (WSA/<MEMBER>), not in a separate
        # <MEMBER>@<BACKGROUND>@<x>y folder.  The raw frames of a scene
        # member are not held apart -- the composite in the member folder is
        # the asset the runtime draws (the binding reads the name of the
        # composite from the scenes section of the index, and it is the name
        # of the member).  This holds while every member is played over one
        # background at one place (the scene table has no member with two
        # backgrounds); a member with two would need two folders, which the
        # rule of one folder per animation does not allow.
        name = member
        directory = os.path.join("WSA", name)
        pak = copies_of[member][0][0]

        # The slots of the palette that the composite uses: the picture of
        # the background and the frames of the movie.  The slots that share
        # their colour are moved by the rule of the palette of the pack, so
        # that the runtime turns every colour of the picture back into the
        # index it was drawn with.
        slots = set()
        for row in range(ch):
            source = (cy + row) * width + cx
            slots.update(plane[source:source + cw])
        for picture in frames:
            slots.update(picture[2])
        colors, moved = fix_palette(colors, slots, keep=slots)
        if moved:
            print("NOTE: %s: %d slots of the palette were moved" % (name, moved))

        # The directory of the member holds the frames of this build only:
        # the pictures of an older layout are removed before the write.
        wiped = wipe_old_frames(os.path.join(args.out, directory), len(frames))
        if wiped:
            print("NOTE: %s: %d old pictures of the member were removed" % (name, wiped))

        for number, frame in enumerate(frames):
            fw, fh, pixels = frame
            if absolute and fw == cw and fh == ch:
                # The picture of the page: the whole region of the background
                # with the drawing of the history over it.
                canvas = bytearray(pixels)
            else:
                canvas = bytearray()
                for row in range(ch):
                    source = (cy + row) * width + cx
                    canvas += plane[source:source + cw]
                for row in range(fh):
                    # The frame is clipped to the picture of the background: a
                    # column or a row outside of the picture is not drawn (the
                    # window of the scene cuts it), and it does not wrap into the
                    # next row of the picture.
                    crow = ay + row
                    if crow < 0 or crow >= ch:
                        continue
                    source = pixels[row * fw:(row + 1) * fw]
                    base = crow * cw
                    for column in range(fw):
                        ccol = ax + column
                        if ccol < 0 or ccol >= cw:
                            continue
                        value = source[column]
                        if value or absolute:
                            canvas[base + ccol] = value
            # The piece of the atlas of the background that the game lays
            # over the animation of the scene: the character is behind it.
            overlay = overlays.get(member)
            if overlay:
                apply_overlay(canvas, plane, width, cw, ch, overlay)

            rgba = bytearray(frame_rgba_full(bytes(canvas), cw, ch, colors))
            if movie_palette is not None:
                # The animation carries a palette of its own: the pixels of
                # the animation are the colours of that palette.
                for row in range(fh):
                    crow = ay + row
                    if crow < 0 or crow >= ch:
                        continue
                    source = pixels[row * fw:(row + 1) * fw]
                    base = crow * cw
                    for column in range(fw):
                        value = source[column]
                        if not value:
                            continue
                        ccol = ax + column
                        if ccol < 0 or ccol >= cw:
                            continue
                        r, g, b = movie_colors[value] if value < len(movie_colors) \
                                  else (255, 0, 255)
                        at = (base + ccol) * 4
                        rgba[at] = r
                        rgba[at + 1] = g
                        rgba[at + 2] = b
                        rgba[at + 3] = 255
            data = png_bytes(cw, ch, bytes(rgba))
            rel = os.path.join(directory, "frame_%03d.png" % number)
            path = os.path.join(args.out, rel)
            write_if_changed(path, data)
            rows.append([
                pak, name, str(number), rel, str(cw), str(ch),
                sha256_bytes(data), "0", "0", TOOL_NAME, tool_commit,
            ])
            count += 1
            frames_total += 1
            bytes_total += len(data)

        # The palette of the composite: the palette of the background of
        # the scene, in the form of the table of the palettes of the pack.
        member_palette = palette_id(colors)
        palettes_out[member_palette] = colors
        members_out[name] = member_palette
        print("SCENE  %-16s %-16s %4d frames  %4dx%-4d at %d,%d" % (
            member, background, len(frames), cw, ch, ax, ay))

    return count, frames_total, bytes_total


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pak-dir", required=True)
    parser.add_argument("--keys", required=True,
                        help="the file with the key of the palette of every member")
    parser.add_argument("--monsters", default="docs/port/census/monsters.tsv",
                        help="the table of the monsters of the game")
    parser.add_argument("--monster-keys", default="docs/port/census/monster-keys.tsv",
                        help="the keys of the pictures of the monsters")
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
    parser.add_argument("--tim", default="port/data/tim.json",
                        help="the file of the data of the cinematics")
    parser.add_argument("--only-drawn", action="store_true",
                        help="to build only the members the keys file names")
    parser.add_argument("--scenes", default=None,
                        help="the table of the scenes (the animations that "
                             "the scripts of the game play over a background)")
    args = parser.parse_args(argv)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))
    layer_prefixes = []
    for extra in args.extra_pak_dir:
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + "/")

    keys = read_keys(args.keys)
    palette_donors = read_palette_corrections(
        os.path.join(os.path.dirname(os.path.abspath(__file__)),
                     "palette_corrections.tsv"))

    # The monsters of the game: the pack holds the whole sprite of every
    # subclass of them (the monster and its equipment) and not the parts.
    monster_members = read_monsters(args.monsters)

    # The keys of the pictures of the monsters: the subclasses that the
    # game really spawns.
    monster_sequences = read_spawn_keys(args.monster_keys)
    if not monster_sequences:
        print("ERROR: the table of the keys of the monsters is not there: %s" %
              args.monster_keys, file=sys.stderr)
        return 1

    # The blocks of the cinematics: the place and the mode of the draw of
    # every movie.
    blocks = load_blocks(args.tim)

    # The mode of the page of the movies that the scripts of the game
    # draw into the page of the indices: the flags of the draw of the
    # script say it (the bit 0x10 of the flags), and the pack holds the
    # deltas of the frames of such a movie.
    scenes = read_scenes(args.scenes)

    page_of = {}
    for scene in scenes:
        if scene["page"]:
            page_of[scene["member"]] = True

    # The real size of the picture of every bitmap of the game: the region
    # that the scripts of the game copy into the page of the screen.
    picture_sizes = {}
    for scene in scenes:
        x = scene["bg_src_x"] + scene["bg_w"]
        y = scene["bg_src_y"] + scene["bg_h"]
        size = picture_sizes.get(scene["background"], (0, 0))
        picture_sizes[scene["background"]] = (max(size[0], x), max(size[1], y))

    # The background of the scene of every animation: the animation is drawn
    # over it, and the palette of the scene is the palette of the background.
    background_of_member = {}
    for scene in scenes:
        if scene["background"]:
            background_of_member.setdefault(scene["member"], scene["background"])

    # The palettes of the keys: the dump of the host of every publication
    # of the palette (the file pal.NNN is the palette of the publication
    # NNN).
    palettes = {}
    for name in sorted(os.listdir(args.palette_dir)):
        path = os.path.join(args.palette_dir, name)
        if not os.path.isfile(path) or os.path.getsize(path) != 768:
            continue
        # The dumps of the host are named pal.NNN and their key is pubNNN;
        # the palettes of the scenes of the game are named after the scene
        # and their key is the name of the file.
        key = "pub%s" % name[4:] if name.startswith("pal.") else name
        data, colors = read_palette(path)
        palettes[key] = {"sha256": sha256_bytes(data), "colors": colors, "path": path}

    # The palette of the general layer: the upper half of the palette of the
    # screen is the half of the interface.  The picture of a scene of the
    # cinematics carries its own half alone and keeps the placeholder
    # magenta in the reserved half, so the members that draw there take the
    # colours of the general layer (resolve_placeholders).
    general_palette = palettes.get("scn.GENERAL", {}).get("colors")

    # The members of the PAK corpus.  A member that is in two containers
    # is read by the engine from the container that is open: the pack
    # holds a copy of the member for every container that holds it, and
    # the copy of the container that is open is the copy the engine
    # reads.
    copies_of = {}
    raw_of = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(args.pak_dir, pak)
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not (name.endswith(".SHP") or name.endswith(".WSA")
                        or name.endswith(".CPS")):
                    continue
                handle.seek(entry["offset"])
                raw = handle.read(entry["size"])
                copies_of.setdefault(name, []).append((pak, raw))
                raw_of[(name, pak)] = raw

    # The history menu: the engine opens every HIST movie with the page
    # bit (open(name, 3, &pal)) and XORs the pictures of the pack into
    # the page of the history (displayPackDeltas, applyPackDelta), so
    # the pack holds the deltas of the frames, not the pictures -- the
    # pictures would be XORed into the page and the animation would be
    # noise over the parchment.  The rule lives in wsa_composite.py; the
    # gates read the same membership through it.  FIRE.WSA keeps its
    # base picture and stays an ordinary member.
    for member in copies_of:
        if member.startswith("HIST") and member.endswith(".WSA"):
            page_of[member] = True

    # The two kinds of the movies: the movie that is drawn over the
    # background of the full screen (a CPS of the same name) is a full
    # screen animation, and the pack holds the whole frame of the screen
    # for it.  The other movies are the animations of their own size.
    # The background of the movie has to be in the delivery of the game.
    kinds = kinds_of(args.tim, set(copies_of.keys()))

    members = sorted(copies_of.keys())
    if args.only_drawn:
        members = [m for m in members if m in keys]

    # De-duplication of the scenes: a member that has a composite of a scene
    # (baked by bake_scenes into the folder of the member itself) does not
    # hold its raw frames apart -- the composite in the folder of the member
    # is the asset that the runtime draws.  A member is skipped only when its
    # composite is really baked: the background and the member are both in
    # the delivery, and the movie is not drawn into the page of the indices.
    scene_composite_members = set()
    for scene in scenes:
        if scene["background"] and not scene["page"] \
                and scene["member"] in copies_of \
                and scene["background"] in copies_of:
            scene_composite_members.add(scene["member"])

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
    pictures_written = 0
    pictures_identical = 0
    key_of = {}
    palettes_out = {}
    members_out = {}

    for member in members:
        if member in scene_composite_members:
            # The composite of the scene of this member (baked by bake_scenes
            # into the folder of the member) is the asset; its raw frames are
            # not stored apart, so that there is one folder per animation.
            continue
        # The copies of the member: the containers that hold it, in the
        # order the engine opens them, and the bytes of every one of
        # them.  The copies whose bytes are the same are one copy: the
        # picture of the member is the same, and the palette of the
        # screen is the same.
        groups = []
        for pak, raw in copies_of[member]:
            digest = sha256_bytes(raw)
            for group in groups:
                if group["digest"] == digest:
                    group["paks"].append(pak)
                    break
            else:
                groups.append({"digest": digest, "paks": [pak], "raw": raw})

        for number, group in enumerate(groups):
            raw = group["raw"]
            kind, frames = decode_member(member, raw)
            if frames is None:
                print("ERROR: %s does not decode" % member, file=sys.stderr)
                errors += 1
                continue

            if member in monster_members:
                # The whole sprites of the monster: the picture of every
                # subclass of the monster (the monster and the equipment of
                # its slots) and every bank of the palette of the monster.
                # The engine of 1994 drew the monster and the equipment of
                # every slot over it; the pack holds the picture of the
                # whole sprite, and the runtime draws it.
                whole, info = monster_frames(raw, monster_sequences.get(member))
                if whole is None:
                    print("ERROR: %s does not decode as a monster" % member,
                          file=sys.stderr)
                    errors += 1
                    continue
                frames = whole

            if kind == "CPS":
                # The picture of a bitmap of the game is the picture of the
                # file: it is not the size of the page of the screen.  The
                # pack holds the picture in its real size.
                fw, fh, plane = frames[0]
                w, h = picture_size(member, plane, fw, fh, picture_sizes)
                frames = [(w, h, crop_plane(plane, fw, fh, w, h))]

            x_add, y_add = 0, 0
            page_mode = False
            composite = False
            background_raw = None
            masks = []
            if kind == "WSA":
                wsa = WsaMember(raw)
                x_add, y_add = wsa.x_add, wsa.y_add
                block = blocks.get(member)
                # A page member that carries the first frame of its own is
                # a self-contained movie: the pack holds the whole frames of
                # the reconstruction (the first frame with the deltas laid
                # over it), not the deltas over an empty background.
                page_mode = (bool(block and block.get("page")) or page_of.get(member, False)) and not wsa.first_frame
                composite = (kinds.get(member) == 1) and bool(block and block.get("cps"))
                if composite:
                    # The movie is drawn over the background of the full
                    # screen (the CPS of the same name): the pack holds
                    # the whole frame of the screen.  The first frame is
                    # the background, and the frames after it are the
                    # background with the frame of the movie over it, at
                    # the place of the movie.
                    #
                    # The background is the copy of the CPS that the
                    # runtime reads: the first copy of the member.
                    background_name = block["cps"]
                    # The background is the copy of the background that the
                    # runtime reads: the movie and its background are read
                    # from the container that is open, and the copy of the
                    # container of the movie is the copy of the background.
                    # The copy of another container is a fallback for the
                    # movie whose container holds no copy of the background
                    # (the corpus of the cinematics has no such movie).
                    background = None
                    for other_pak, other_raw in copies_of.get(background_name, []):
                        if other_pak in group["paks"]:
                            background = other_raw
                            break
                    if background is None:
                        for other_pak, other_raw in copies_of.get(background_name, []):
                            background = other_raw
                            break
                    bitmap = decode_bitmap(background) if background else None
                    if bitmap is None:
                        print("ERROR: the background %s of %s does not decode" %
                              (background_name, member), file=sys.stderr)
                        errors += 1
                        continue
                    background_raw = background
                    place_x, place_y = place_of(block, x_add, y_add)
                    planes = composite_planes(wsa, bitmap[2], place_x, place_y)
                    frames = [(SCREEN_W, SCREEN_H, plane.tobytes())
                              for plane in planes]
                elif page_mode:
                    # A movie that the engine draws into the page of the
                    # indices is a movie whose deltas are laid over the
                    # picture that is already on the page (the runtime,
                    # WSAMovie_v1::processFrame): the page is XORed with the
                    # values of the delta of the frame.  The pack holds the
                    # delta of every frame of such a movie, and the runtime
                    # lays it over the page the way of 1994.
                    #
                    # The delta of a frame carries the mask of the pixels the
                    # program of the frame writes: the pixels that the
                    # program does not write keep the picture of the page,
                    # and they are transparent in the picture of the pack.
                    decoded = wsa.decode_deltas(with_mask=True)
                    frames = [(wsa.width, wsa.height, picture)
                              for picture, _mask in decoded]
                    masks = [_mask for _picture, _mask in decoded]

            # The palette of the member: the one it carries, or the one of
            # the scene in which the run drew it.
            #
            # The palette of a movie that is drawn into the page is the
            # palette of the scene: the picture of the frame holds the
            # indices of the page, and the palette of the screen at the
            # draw of the movie is the palette of the scene.
            pal_bytes = member_own_palette(background_raw if composite else raw)
            # The history menu backgrounds (HIST##.CPS) carry a grey default
            # palette; the true palette of the history menu is the one of
            # BACKGND.CPS (the operator's scheme: the palette of the scene is
            # taken from BACKGND.CPS).  BACKGND.CPS itself keeps its own palette
            # (it is the texture of the menu, not a scene).
            #
            # One page of the history is not a grey page: HIST27.CPS carries
            # the colour palette of its painting (100 colours, the palette of
            # the DRACPAL.PAL of the history) and draws a colour picture,
            # while the other 27 pages are the grey drawings of the book.
            # The operator (the 16th of December) wants the page in the sepia
            # of the rest of the pack: the brightness of the colour of every
            # slot of the palette goes to the nearest tone of the 32 step
            # sepia ramp of BACKGND.CPS (sepia_palette).  The page is the
            # only member of the pack that this rule touches.
            if member.startswith("HIST") and member.endswith(".CPS") \
                    and "BACKGND.CPS" in copies_of:
                history_pal = member_own_palette(copies_of["BACKGND.CPS"][0][1])
                if history_pal is not None:
                    if pal_bytes is not None \
                            and not palette_is_grey(pal_bytes, used_slots(frames)):
                        pal_bytes = sepia_palette(pal_bytes, history_pal)
                    else:
                        pal_bytes = history_pal
            # The corrections of the palette (the operator's table,
            # palette_corrections.tsv next to this tool): the palette of the
            # member is the palette of the donor.  SITEFLAG.WSA is drawn in
            # the scene of the camp (TENT.WSA and TENT2.WSA of the full
            # screen): the census that drew it published another palette
            # (the report of the operator of the 15th of December: the flag
            # of the camp was baked with the wrong palette).
            if pal_bytes is None and member in palette_donors:
                donor = palette_donors[member]
                for other_pak, other_raw in copies_of.get(donor, []):
                    pal_bytes = member_own_palette(other_raw)
                    if pal_bytes is not None:
                        break
            if pal_bytes is None:
                # The key of the table of the census first: the game draws
                # the movie with the palette of the screen, and the key of
                # the member is the palette of the screen of the scene (the
                # picture of the background goes into the slot 3 of the
                # palette, and the movie is drawn over the page of the
                # screen).  The palette of the picture of the background is
                # the fallback of the members the key does not resolve.
                key = keys.get(member, "")
                if key and key in palettes:
                    with open(palettes[key]["path"], "rb") as handle:
                        pal_bytes = handle.read(768)
            if pal_bytes is None and member in background_of_member:
                # The animation is drawn over the background of the scene:
                # the palette of the scene is the palette of the background.
                scene_palette = member_own_palette(
                    copies_of[background_of_member[member]][0][1])
                if scene_palette is not None:
                    pal_bytes = scene_palette
            if pal_bytes is not None:
                key = "own"
                colors = [(pal_bytes[i * 3], pal_bytes[i * 3 + 1], pal_bytes[i * 3 + 2])
                          for i in range(256)]
            else:
                key = keys.get(member, "")
                if not key:
                    # The run that measured the palette of the member is
                    # gone: the palette of the scene of the level 1 is the
                    # palette of the member then.
                    print("WARNING: %s has no key of a palette, the palette %s is used" %
                          (member, args.default_key), file=sys.stderr)
                    key = args.default_key
                    if key not in palettes:
                        print("ERROR: the palette %s is not known" % key, file=sys.stderr)
                        errors += 1
                        continue
                if key not in palettes:
                    # The dump of the palette of the key is not known (the
                    # run that measured it is gone): the palette of the
                    # scene of the level 1 is the palette of the member then.
                    print("WARNING: the palette %s of %s is not known, the palette %s is used" %
                          (key, member, args.default_key), file=sys.stderr)
                    key = args.default_key
                    if key not in palettes:
                        print("ERROR: the palette %s of %s is not known" % (key, member),
                              file=sys.stderr)
                        errors += 1
                        continue
                colors = palettes[key]["colors"]
            if number == 0:
                key_of[member] = key

            # The palette the picture is baked with: the runtime turns the
            # colour of a pixel back into the index of the palette of the
            # screen with it, so the colours of the slots the member uses
            # must tell them apart.
            slots = used_slots_page(frames, masks) if (page_mode and not composite) else used_slots(frames)
            colors, filled = resolve_placeholders(colors, slots, general_palette)
            if filled:
                print("NOTE: %s: %d slots of the reserved half took the colour of the general layer" % (member, filled))
            colors, moved = fix_palette(colors, slots)
            if moved:
                print("NOTE: %s: %d slots of the palette were moved" % (member, moved))
            member_palette = palette_id(colors)
            palettes_out[member_palette] = colors
            if number == 0:
                # The palette of the member is the palette of the copy the
                # pack holds first: it is the fallback of the runtime.
                members_out[member] = member_palette
            for pak in group["paks"]:
                # The palette of the copy of the member of a container is
                # the palette of that copy.
                members_out["%s@%s" % (member, pak)] = member_palette

            # The picture of the copy: the first copy of the member keeps
            # the path it had, the copies that are different from it are
            # baked into the directory of their container.
            if number == 0:
                directory = os.path.join(kind, member)
            else:
                directory = os.path.join(kind, member,
                                         group["paks"][0].replace("/", "_"))

            # The directory of the member holds the frames of this build only:
            # the pictures of an older layout are removed before the write.
            wiped = wipe_old_frames(os.path.join(args.out, directory), len(frames))
            if wiped:
                print("NOTE: %s: %d old pictures of the member were removed" % (member, wiped))

            for frame_no, frame in enumerate(frames):
                if frame is None:
                    continue
                width, height, pixels = frame
                if kind == "CPS" or composite:
                    rgba = frame_rgba_full(pixels, width, height, colors)
                elif page_mode:
                    rgba = frame_rgba_page(pixels, width, height, colors,
                                           masks[frame_no])
                else:
                    rgba = frame_rgba(pixels, width, height, colors)
                data = png_bytes(width, height, rgba)

                rel = os.path.join(directory, "frame_%03d.png" % frame_no)
                path = os.path.join(args.out, rel)
                if write_if_changed(path, data):
                    pictures_written += 1
                else:
                    pictures_identical += 1

                opaque = sum(1 for i in range(width * height) if rgba[i * 4 + 3] == 255)
                for pak in group["paks"]:
                    # The row of the copy of the member of the container:
                    # the runtime asks for the copy of the container that
                    # is open.
                    rows.append([
                        pak, member, str(frame_no), rel,
                        str(width), str(height), sha256_bytes(data),
                        str(x_add), str(y_add), TOOL_NAME, tool_commit,
                    ])
                png_count += 1
                frames_total += 1
                bytes_total += len(data)

            print("%-16s %-4s %4d frames  %-6s %s" % (
                member, kind, len(frames), key, ",".join(group["paks"])))

    # The composites of the scenes: the background of the scene with
    # the animation of it over it.  The frame of a composite is the size
    # of the picture of the background.
    scene_pngs, scene_frames, scene_bytes = bake_scenes(
        args, scenes, copies_of, palettes_out, members_out, rows, tool_commit)
    png_count += scene_pngs
    frames_total += scene_frames
    bytes_total += scene_bytes

    header = ["pak", "member", "frame", "png", "width", "height",
              "sha256_png", "x_add", "y_add", "tool", "tool_commit"]
    manifest = os.path.join(args.out, "manifest.tsv")
    manifest_text = "\t".join(header) + "\n" + "".join(
        "\t".join(row) + "\n" for row in rows)
    write_if_changed(manifest, manifest_text.encode("utf-8"))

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
        "the_composites": scene_pngs,
    }
    summary_text = json.dumps(summary, indent=1, sort_keys=True)
    write_if_changed(os.path.join(args.out, "summary.json"),
                     summary_text.encode("utf-8"))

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
    table_text = json.dumps(table, indent=1, sort_keys=True)
    write_if_changed(args.palettes_out, table_text.encode("utf-8"))

    print("the palettes of the pack: %d palettes, %d members, %s" %
          (len(palettes_out), len(members_out), args.palettes_out))

    print("the pictures: %d written, %d already there with the same bytes "
          "(the bake is idempotent)" % (pictures_written, pictures_identical))

    print("the pack: %d members, %d PNGs, %d bytes, %d rows of the manifest, %d errors" %
          (summary["members"], png_count, bytes_total, len(rows), errors))
    print("the manifest: %s" % manifest)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
