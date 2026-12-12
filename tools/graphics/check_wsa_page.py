#!/usr/bin/env python3
"""The page of 1994 against the picture of the pack.

The engine of 1994 draws a movie that is not decoded into the buffer of the
offscreen into the page of the indices: the deltas of the movie are laid
over the picture that is already on the page.  The pack of the PNGs holds
the picture of the frame over nothing, so the pack cannot serve such a
movie - unless the page of 1994 and the picture of the pack are the same
picture.

The pack of the colours holds the delta of every frame of such a movie:
the runtime lays the delta over the page the way of 1994 (the values of
the delta are XORed over the page), and the picture of the pack is the
picture of the delta: the values of the delta and the mask of the pixels
the program of the frame writes.  The tool measures that the pack holds
the delta of every frame.

This tool measures that.  It simulates the port exactly (the decoders of
lolcore/game/graphics/screen.cpp: decodeFrame4, wrapped_decodeFrameDeltaPage
and wrapped_decodeFrameDelta) and it compares three pictures:

  * the page of 1994 (the deltas laid over a page of nothing),
  * the picture of the movie (the deltas laid over a picture of nothing,
    the way of the buffer of the offscreen),
  * the picture of the pack (the PNG of the frame of the pack).

The numbers of the measure of a member:

  lost   the picture of the movie draws the pixel, the page of 1994 does
         not write it: the pack would draw more than 1994 draws.
  wrong  both write the pixel, with another value.
  black  the picture of the movie does not draw the pixel (the index 0),
         and the page of 1994 writes black there: the pack leaves the
         background, 1994 paints black.
  other  the picture of the movie does not draw the pixel, and the page of
         1994 writes another colour there.
  stale  the frames of the member whose delta program is shorter than the
         buffer of the deltas: the port keeps the bytes of the frame
         before in the buffer, and the pack does not.

Usage:
    python3 tools/graphics/check_wsa_page.py --root /opt/lol [--member NAME]
"""

import argparse
import base64
import json
import os
import re
import struct
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from build_pack_colours import decode_bitmap, member_own_palette  # noqa: E402
from measure_pack_alpha import read_png_rgba  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402
from wsa_composite import composite_planes, is_page_member, kinds_of, place_of  # noqa: E402
from wsa_port import WsaMember  # noqa: E402

# The width of the page of the port (lolcore/game/graphics/screen.h).
SCREEN_W = 640

# The flags of a WSA member (lolcore/game/graphics/wsamovie.h).
WF_HAS_PALETTE = 0x01
WF_XOR = 0x02
WF_NO_FIRST_FRAME = 0x04


def decode_frame4_into(src, dst):
    """Screen::decodeFrame4 (the port) into a buffer that is not cleared.

    The port decodes the frame into the delta buffer of the movie, and the
    buffer keeps the bytes of the frame before when the decoder stops early.
    Returns the number of bytes written.
    """
    sp = 0
    dst_len = len(dst)
    pos = 0
    while True:
        count = dst_len - pos
        if count == 0:
            break
        if sp >= len(src):
            break
        code = src[sp]
        sp += 1
        if not (code & 0x80):
            length = min(count, (code >> 4) + 3)
            if sp >= len(src):
                break
            offs = ((code & 0x0F) << 8) | src[sp]
            sp += 1
            # the source of the copy is fixed: the port takes the address
            # of the source once and moves it byte by byte
            base = pos - offs
            for i in range(length):
                p = base + i
                dst[pos] = dst[p] if 0 <= p < dst_len else 0
                pos += 1
        elif code & 0x40:
            length = (code & 0x3F) + 3
            if code == 0xFE:
                if sp + 2 > len(src):
                    break
                length = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if length > count:
                    length = count
                if sp >= len(src):
                    break
                fill = src[sp]
                sp += 1
                for _ in range(length):
                    dst[pos] = fill
                    pos += 1
            else:
                if code == 0xFF:
                    if sp + 2 > len(src):
                        break
                    length = src[sp] | (src[sp + 1] << 8)
                    sp += 2
                if sp + 2 > len(src):
                    break
                offs = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if length > count:
                    length = count
                for i in range(length):
                    p = offs + i
                    dst[pos] = dst[p] if 0 <= p < dst_len else 0
                    pos += 1
        elif code != 0x80:
            length = min(count, code & 0x3F)
            for i in range(length):
                dst[pos] = src[sp] if sp < len(src) else 0
                sp += 1
                pos += 1
        else:
            break
    return pos


class Delta(object):
    """The applier of a delta program (the port, Screen::wrapped_decodeDelta).

    The program is walked with the port's opcodes; the destination is a
    numpy array, and the mask tells the pixels the program writes.
    """

    def __init__(self, page, mask, pitch):
        self.page = page
        self.mask = mask
        self.pitch = pitch
        self.height = page.shape[0]
        self.row = 0     # the row of the page
        self.col = 0     # the column inside the row

    def _place(self, length):
        """The (row, col, length) of the run, the rows it spans."""
        rows = []
        left = length
        while left > 0:
            room = self.pitch - self.col
            take = min(room, left)
            rows.append((self.row, self.col, take))
            left -= take
            self.col += take
            if self.col >= self.pitch:
                self.col = 0
                self.row += 1
        return rows

    def write(self, values, no_xor):
        """Write the values of the program (a run or a literal copy)."""
        offset = 0
        for row, col, take in self._place(len(values)):
            # the page of the port is the whole screen: the writes that
            # leave the rectangle of the movie land under it, and the
            # position of the program goes on.
            if row < self.height:
                target = self.page[row, col:col + take]
                if no_xor:
                    target[:] = values[offset:offset + take]
                else:
                    target[:] ^= values[offset:offset + take]
                self.mask[row, col:col + take] = 1
            offset += take

    def skip(self, count):
        """Skip the pixels of the program (the port: the position of the
        program goes over the rows of the page)."""
        self.col += count
        while self.col >= self.pitch:
            self.col -= self.pitch
            self.row += 1


def apply_delta_page(page, mask, pitch, delta, no_xor):
    """Screen::wrapped_decodeFrameDeltaPage (the port) on a page."""
    applier = Delta(page, mask, pitch)
    sp = 0
    size = len(delta)
    while sp < size:
        code = int(delta[sp])
        sp += 1
        if code == 0:
            if sp + 2 > size:
                break
            length = int(delta[sp])
            sp += 1
            fill = int(delta[sp])
            sp += 1
            applier.write(np.full(length, fill, dtype=np.uint8), no_xor)
        elif code & 0x80:
            code -= 0x80
            if code != 0:
                applier.skip(code)
            else:
                if sp + 2 > size:
                    break
                subcode = int(delta[sp]) | (int(delta[sp + 1]) << 8)
                sp += 2
                if subcode == 0:
                    break
                elif subcode & 0x8000:
                    subcode -= 0x8000
                    if subcode & 0x4000:
                        length = subcode - 0x4000
                        if sp >= size:
                            break
                        fill = int(delta[sp])
                        sp += 1
                        applier.write(np.full(length, fill, dtype=np.uint8), no_xor)
                    else:
                        values = delta[sp:sp + subcode]
                        if len(values) < subcode:
                            values = np.concatenate([values, np.zeros(subcode - len(values), dtype=np.uint8)])
                        applier.write(values, no_xor)
                        sp += subcode
                else:
                    applier.skip(subcode)
        else:
            values = delta[sp:sp + code]
            if len(values) < code:
                values = np.concatenate([values, np.zeros(code - len(values), dtype=np.uint8)])
            applier.write(values, no_xor)
            sp += code


def apply_delta_picture(picture, delta, no_xor=False):
    """Screen::wrapped_decodeFrameDelta (the port) on a picture.

    The position of the program goes on even when the picture is full: the
    port writes past the picture and the position of the next opcode is
    the position of the program, not the end of the picture.
    """
    size = len(picture)
    pos = 0
    sp = 0
    dsize = len(delta)

    def put(start, values):
        end = min(size, start + len(values))
        if end > start:
            if no_xor:
                picture[start:end] = values[:end - start]
            else:
                picture[start:end] ^= values[:end - start]

    while sp < dsize:
        code = int(delta[sp])
        sp += 1
        if code == 0:
            if sp + 2 > dsize:
                break
            length = int(delta[sp])
            sp += 1
            fill = int(delta[sp])
            sp += 1
            put(pos, np.full(length, fill, dtype=np.uint8))
            pos += length
        elif code & 0x80:
            code -= 0x80
            if code != 0:
                pos += code
            else:
                if sp + 2 > dsize:
                    break
                subcode = int(delta[sp]) | (int(delta[sp + 1]) << 8)
                sp += 2
                if subcode == 0:
                    break
                elif subcode & 0x8000:
                    subcode -= 0x8000
                    if subcode & 0x4000:
                        length = subcode - 0x4000
                        if sp >= dsize:
                            break
                        fill = int(delta[sp])
                        sp += 1
                        put(pos, np.full(length, fill, dtype=np.uint8))
                        pos += length
                    else:
                        values = delta[sp:sp + subcode]
                        if len(values) < subcode:
                            values = np.concatenate([values, np.zeros(subcode - len(values), dtype=np.uint8)])
                        put(pos, values)
                        pos += len(values)
                        sp += subcode
                else:
                    pos += subcode
        else:
            values = delta[sp:sp + code]
            if len(values) < code:
                values = np.concatenate([values, np.zeros(code - len(values), dtype=np.uint8)])
            put(pos, values)
            pos += len(values)
            sp += code


class Member(object):
    """One WSA member of the corpus of the original game."""

    def __init__(self, data):
        self.data = data
        self.num_frames = struct.unpack_from("<H", data, 0)[0]
        self.x_add = struct.unpack_from("<h", data, 2)[0]
        self.y_add = struct.unpack_from("<h", data, 4)[0]
        self.width = struct.unpack_from("<H", data, 6)[0]
        self.height = struct.unpack_from("<H", data, 8)[0]
        self.delta_size = struct.unpack_from("<H", data, 10)[0]
        self.flags = struct.unpack_from("<H", data, 12)[0]

        pos = 14
        self.frame_data_offs = struct.unpack_from("<I", data, pos)[0]
        pos += 4
        self.first_frame = True
        if self.frame_data_offs == 0:
            self.first_frame = False
            self.flags |= WF_NO_FIRST_FRAME
            self.frame_data_offs = struct.unpack_from("<I", data, pos)[0]

        self.offsets = [0]
        for _ in range(self.num_frames + 1):
            value = struct.unpack_from("<I", data, pos)[0]
            pos += 4
            self.offsets.append(value - self.frame_data_offs if value else 0)

        # The palette of the member lies behind the table of the frames.
        self.palette_offset = 14 + 8 + ((self.num_frames << 2) & 0xFFFF)
        offs_pal = 0x300 if (self.flags & WF_HAS_PALETTE) else 0
        self.frame_data = data[pos + offs_pal:]

    def palette(self):
        """The palette of the member, in the bytes of the file."""
        if not (self.flags & WF_HAS_PALETTE):
            return None
        raw = self.data[self.palette_offset:self.palette_offset + 0x300]
        if len(raw) != 0x300:
            return None
        out = bytearray(768)
        for i in range(256):
            o = i * 3
            out[o] = (raw[o] & 0x3F) * 0xFF // 0x3F
            out[o + 1] = (raw[o + 1] & 0x3F) * 0xFF // 0x3F
            out[o + 2] = (raw[o + 2] & 0x3F) * 0xFF // 0x3F
        return bytes(out)

    def frame_program(self, index):
        """The delta program of a frame, the way the port decodes it."""
        offs = self.offsets[index]
        src = self.frame_data[offs:] if offs < len(self.frame_data) else b""
        delta = np.zeros(self.delta_size, dtype=np.uint8)
        written = decode_frame4_into(src, delta)
        return delta, written


def simulate_page(member):
    """The page of 1994, frame by frame (the way the port draws it).

    The page is a page of nothing; the pictures are the rectangles of the
    movie, the way they are on the page, and the masks tell the pixels the
    page writes.
    """
    width = member.width
    height = member.height
    page = np.zeros((height, SCREEN_W), dtype=np.uint8)
    mask = np.zeros((height, SCREEN_W), dtype=np.uint8)
    delta = np.zeros(member.delta_size, dtype=np.uint8)
    pictures = []
    masks = []
    no_xor_base = not (member.flags & WF_XOR)

    for index in range(member.num_frames):
        # The port draws the base picture of the member when the movie is
        # opened, and the frames after it are the deltas.  A member that
        # carries no base picture is drawn from its first delta: the port
        # draws nothing at all for the frame 0 of such a member.
        if index == 0 and not member.first_frame:
            pictures.append(page[:, :width].copy())
            masks.append(mask[:, :width].copy())
            continue
        offs = member.offsets[index]
        src = member.frame_data[offs:] if offs < len(member.frame_data) else b""
        written = decode_frame4_into(src, delta)
        # the base picture of the member is written as it is; the deltas
        # are laid over the page.
        apply_delta_page(page, mask, width, delta, no_xor_base if index == 0 else False)
        pictures.append(page[:, :width].copy())
        masks.append(mask[:, :width].copy())
    return pictures, masks


def simulate_picture(member, persistent=True):
    """The picture of the movie, frame by frame (the offscreen way).

    With persistent=False the buffer of the deltas is fresh for every
    frame: that is the way the tool of the pack builds the pictures, and
    the port keeps the bytes of the frame before in the buffer.
    """
    picture = np.zeros(member.width * member.height, dtype=np.uint8)
    delta = np.zeros(member.delta_size, dtype=np.uint8)
    pictures = []
    for index in range(member.num_frames):
        # a member that carries no base picture is drawn from its first
        # delta: the port draws nothing at all for the frame 0 of it
        if index == 0 and not member.first_frame:
            pictures.append(picture.copy())
            continue
        offs = member.offsets[index]
        src = member.frame_data[offs:] if offs < len(member.frame_data) else b""
        if not persistent:
            delta[:] = 0
        decode_frame4_into(src, delta)
        apply_delta_picture(picture, delta, False)
        pictures.append(picture.copy())
    return pictures


def simulate_delta(member, with_wrap=False):
    """The delta of every frame of a member (the picture the pack holds).

    The runtime lays the delta of the frame over the page of the indices
    (the runtime, WSAMovie_v1::processFrame): the page is XORed with the
    values of the delta.  The pack holds the delta of every frame of such
    a movie, and the picture of the pack is the delta laid over a picture
    of nothing.

    The mask of a frame tells the pixels the program of the frame writes:
    the pixels the program does not write keep the picture of the page.
    """
    delta = np.zeros(member.delta_size, dtype=np.uint8)
    frames = []

    # the movie that is drawn into the page carries one frame more than
    # the member has frames: the last entry of the table of the frames
    # is the delta that brings the picture of the last frame back to the
    # picture of the frame 0 (the port, WSAMovie_v1::displayFrame).
    count = member.num_frames + (1 if with_wrap else 0)
    for index in range(count):
        page = np.zeros((member.height, SCREEN_W), dtype=np.uint8)
        mask = np.zeros((member.height, SCREEN_W), dtype=np.uint8)
        # a member that carries no base picture is drawn from its first
        # delta: the port draws nothing at all for the frame 0 of it
        if index == 0 and not member.first_frame:
            frames.append((page[:, :member.width].copy(),
                           mask[:, :member.width].copy()))
            continue
        offs = member.offsets[index]
        src = member.frame_data[offs:] if offs < len(member.frame_data) else b""
        decode_frame4_into(src, delta)
        apply_delta_page(page, mask, member.width, delta, False)
        frames.append((page[:, :member.width].copy(), mask[:, :member.width].copy()))
    return frames


def recover_indexes(palette):
    """The index of a colour with the palette the pack was baked with.

    The runtime turns the colour of a pixel back into the index of the
    palette of the screen, and the index of a colour is the first entry of
    the palette that has it.
    """
    pal = np.frombuffer(palette, dtype=np.uint8).reshape(256, 3).astype(np.int64)
    codes = (pal[:, 0] << 16) | (pal[:, 1] << 8) | pal[:, 2]
    uniq, first = np.unique(codes, return_index=True)
    return uniq, first


def recover(pixel_codes, uniq, first):
    """The index of every colour, -1 when the palette has not the colour."""
    pos = np.searchsorted(uniq, pixel_codes)
    pos = np.clip(pos, 0, len(uniq) - 1)
    found = uniq[pos] == pixel_codes
    return np.where(found, first[pos], -1)


def container_members(root):
    """The members of the corpus, out of the index of the containers.

    A member can be in more than one container: the index holds one row
    per copy of the member, and the copy of the container that the engine
    opens is the copy the engine reads.
    """
    path = os.path.join(root, "lolcore", "data", "lol_container_index_data.h")
    found = {}
    pattern = re.compile(r'\{"([^"]+)", "([^"]+)", (\d+), "([0-9a-f]+)"\}')
    with open(path, "r") as handle:
        for line in handle:
            match = pattern.search(line)
            if not match:
                continue
            name = match.group(1)
            found.setdefault(name, []).append(match.group(2))
    return found


def pack_palette(root, member):
    """The palette the picture of the member was baked with.

    The pack moves the slots of the palette that share a colour (the tool
    of the pack, fix_palette), so the colours of the picture of the pack
    are the colours of the moved palette and not the colours of the file
    of the member.  The table of the palettes of the pack holds the moved
    palette of every member.
    """
    path = os.path.join(root, "port", "data", "pack-palettes.json")
    if not os.path.exists(path):
        return None
    with open(path, "r") as handle:
        table = json.load(handle)
    name = table.get("members", {}).get(member)
    if not name:
        return None
    raw = table.get("palettes", {}).get(name)
    if not raw:
        return None
    return base64.b64decode(raw)


def pack_frames(root, member):
    """The pictures of the pack of the member, in the order of the frames.

    The pack holds a copy of the member for every container that holds it,
    and the copy of a container that is not the one of the member is in a
    directory of its own: the frames of the member are the pictures of the
    directory."""
    directory = os.path.join(root, "game", "graphics", "png", "WSA", member)
    if not os.path.isdir(directory):
        return None
    names = sorted(name for name in os.listdir(directory) if name.endswith(".png"))
    frames = []
    for name in names:
        width, height, pixels = read_png_rgba(os.path.join(directory, name))
        frames.append((width, height, pixels))
    return frames


def measure(page, masks, picture):
    """The four numbers of the measure of a member."""
    lost = 0        # the picture draws it, the page does not write it
    wrong = 0       # both write it, with another value
    black = 0       # the picture does not draw it, the page writes black
    other = 0       # the picture does not draw it, the page writes a colour
    for index in range(len(picture)):
        pic = picture[index].ravel()
        pg = page[index].ravel()
        mk = masks[index].ravel()
        drawn = pic != 0
        written = mk != 0
        lost += int(np.count_nonzero(drawn & ~written))
        wrong += int(np.count_nonzero(drawn & written & (pg != pic)))
        black += int(np.count_nonzero(~drawn & written & (pg == 0)))
        other += int(np.count_nonzero(~drawn & written & (pg != 0)))
    return lost, wrong, black, other


def main(argv=None):
    parser = argparse.ArgumentParser(description="The page of 1994 against the picture of the pack")
    parser.add_argument("--root", default=".", help="the root of the tree of the port")
    parser.add_argument("--member", action="append", default=[], help="the member to measure")
    parser.add_argument("--pack", action="store_true", help="compare the picture of the pack too")
    parser.add_argument("--tim", default=os.path.join("port", "data", "tim.json"),
                        help="the blocks of the cinematics: the movies that are drawn into the page")
    parser.add_argument("--scenes", default=None,
                        help="the table of the scenes: the movies that the pack draws over "
                             "the background of a scene are composites, and their frames in "
                             "the pack are not the frames of the movie alone")
    parser.add_argument("--json", default=None, help="the report of the measure")
    args = parser.parse_args(argv)

    members = container_members(args.root)
    names = sorted(n for n in members if n.upper().endswith(".WSA"))

    # the movies that the engine draws into the page of the indices:
    # the pack holds the delta of their frames, and the runtime lays
    # the delta over the page the way of 1994.
    page_mode = set()
    kinds = {}
    blocks = {}
    if os.path.exists(args.tim):
        blocks = load_blocks(args.tim)
        page_mode = set(name for name, block in blocks.items() if block.get("page"))
        # The two kinds of the movies: the movie that is drawn over the
        # background of the full screen (a CPS of the same name) is a
        # full screen animation, and the pack holds the whole frame of
        # the screen for it.
        kinds = kinds_of(args.tim, set(members.keys()))
    else:
        print("WARNING: the blocks of the cinematics are not known: %s" % args.tim,
              file=sys.stderr)
    # The movies that the pack draws over the background of a scene: their
    # frames in the pack are the composite of the scene (the picture of the
    # background with the movie over it), not the frame of the movie alone,
    # so the comparison of the raw frames does not hold for them -- the gate
    # of the composites (check_scene_composites.py) measures them.
    scene_composites = set()
    if args.scenes and os.path.exists(args.scenes):
        with open(args.scenes) as handle:
            head = handle.readline().rstrip("\n").split("\t")
            col = dict((n, i) for i, n in enumerate(head))
            for line in handle:
                row = line.rstrip("\n").split("\t")
                if len(row) < len(head):
                    continue
                member = row[col["member"]].upper() if "member" in col else ""
                background = row[col["background"]].upper() if "background" in col else ""
                if member and background:
                    scene_composites.add(member)
    if args.member:
        names = [n for n in names if n in args.member]

    report = []
    for name in names:
        path = os.path.join(args.root, members[name][0])
        if not os.path.exists(path):
            continue
        with open(path, "rb") as handle:
            data = handle.read()
        member = Member(data)
        # The same flip as the builder: a page member that carries its own
        # first frame holds the whole frames in the pack; the deltas belong
        # to the members that carry none.  The history menu: the engine
        # opens the HIST movies with the page bit and the pack holds their
        # deltas (None as the table: the scene table carries no row of the
        # history).
        in_page = (name in page_mode or is_page_member(name, None)) and not member.first_frame
        composite = kinds.get(name) == 1
        page, masks = simulate_page(member)
        picture = simulate_picture(member)
        delta = simulate_delta(member, with_wrap=in_page)
        lost, wrong, black, other = measure(page, masks, picture)

        # the frames whose delta program is shorter than the buffer: the
        # port keeps the bytes of the frame before in the buffer, and the
        # picture of the pack does not have them.
        stale = 0
        for index in range(len(delta)):
            if index == 0 and not member.first_frame:
                continue
            offs = member.offsets[index]
            src = member.frame_data[offs:] if offs < len(member.frame_data) else b""
            frame_delta = np.zeros(member.delta_size, dtype=np.uint8)
            written = decode_frame4_into(src, frame_delta)
            if written < member.delta_size:
                stale += 1

        entry = {
            "member": name,
            "frames": member.num_frames,
            "width": member.width,
            "height": member.height,
            "delta_size": member.delta_size,
            "first_frame": member.first_frame,
            "flags": member.flags,
            "xor": bool(member.flags & WF_XOR),
            "lost": lost,
            "wrong": wrong,
            "black": black,
            "other": other,
            "stale": stale,
        }

        if args.pack:
            frames = pack_frames(args.root, name)
            palette = pack_palette(args.root, name) or member.palette()
            entry["pack_frames"] = len(frames) if frames else 0
            entry["pack_alpha_diff"] = None
            entry["pack_colour_diff"] = None
            entry["pack_index_diff"] = None
            entry["pack_picture_diff"] = None
            entry["pack_page_mode"] = in_page
            entry["pack_composite"] = composite or (name in scene_composites)
            entry["pack_scene_composite"] = name in scene_composites
            if frames and palette and len(frames) == len(delta) \
                    and name not in scene_composites:
                alpha_diff = 0
                colour_diff = 0
                index_diff = 0
                picture_diff = 0
                uniq, first = recover_indexes(palette)
                pal = np.frombuffer(palette, dtype=np.uint8).reshape(256, 3)
                pictures = simulate_picture(member) if not in_page else None
                planes = None
                if composite:
                    # The pack holds the whole frame of the screen: the
                    # background (the CPS of the same name) with the frame
                    # of the movie over it, at the place of the movie.
                    background_name = blocks.get(name, {}).get("cps")
                    # The background is the copy of the background that the
                    # runtime reads: the copy of the container of the movie
                    # (the movie and its background are read from the
                    # container that is open).
                    background_path = ""
                    if background_name:
                        container = os.path.dirname(members[name][0])
                        for candidate in members.get(background_name, []):
                            if os.path.dirname(candidate) == container:
                                background_path = os.path.join(args.root, candidate)
                                break
                        if not background_path:
                            background_path = os.path.join(args.root, members[background_name][0])
                    background_palette = None
                    if background_name and os.path.exists(background_path):
                        with open(background_path, "rb") as handle:
                            background_data = handle.read()
                        bitmap = decode_bitmap(background_data)
                        if bitmap:
                            place_x, place_y = place_of(blocks[name], member.x_add, member.y_add)
                            planes = composite_planes(WsaMember(data), bitmap[2], place_x, place_y)
                            raw_palette = member_own_palette(background_data)
                            if raw_palette:
                                background_palette = np.frombuffer(raw_palette, dtype=np.uint8).reshape(256, 3)
                for index in range(len(delta)):
                    width, height, pixels = frames[index]
                    raw = np.frombuffer(pixels, dtype=np.uint8).reshape(height, width, 4)
                    transparent = raw[:, :, 3] == 0
                    if composite:
                        # The whole frame of the screen: every pixel of it
                        # is opaque, and the index of every pixel of it is
                        # the index of the picture of 1994.
                        if planes is None:
                            alpha_diff += 1
                            continue
                        alpha_diff += int(np.count_nonzero(transparent))
                        codes = (raw[:, :, 0].astype(np.int64) << 16) |                                 (raw[:, :, 1].astype(np.int64) << 8) |                                 raw[:, :, 2].astype(np.int64)
                        got = recover(codes, uniq, first).ravel()
                        want = planes[index].ravel().astype(np.int64)
                        index_diff += int(np.count_nonzero(got != want))
                        # the colour of the picture of the pack against
                        # the palette the picture was baked with: the
                        # picture of the pack holds the colour of every
                        # value of the picture.
                        mine = raw[:, :, :3].reshape(-1, 3)
                        colour_diff += int(np.count_nonzero(np.any(mine != pal[want], axis=1)))
                        # the picture of 1994: the colour of the value of
                        # the picture under the palette of the background.
                        # The tool of the palette moves the slots that
                        # share their colour, and the picture of the pack
                        # holds the colour of the moved slot there: the
                        # picture of the pack is the picture of 1994
                        # everywhere but in the moved slots.
                        if background_palette is not None:
                            true_colours = background_palette[want]
                            picture_diff += int(np.count_nonzero(np.any(mine != true_colours, axis=1)))
                    elif in_page:
                        # the pack holds the delta of the frame: the values
                        # the program of the frame writes and the mask of
                        # the pixels it writes.
                        pic, mask = delta[index]
                        alpha_diff += int(np.count_nonzero(transparent != (mask == 0)))
                        written = mask != 0
                        if np.any(written):
                            codes = (raw[:, :, 0].astype(np.int64) << 16) |                                     (raw[:, :, 1].astype(np.int64) << 8) |                                     raw[:, :, 2].astype(np.int64)
                            got = recover(codes[written], uniq, first)
                            want = pic[written].astype(np.int64)
                            index_diff += int(np.count_nonzero(got != want))
                    else:
                        # the pack holds the picture of the frame over
                        # nothing: the colour of every pixel is the colour
                        # of the value of the picture.
                        pic, _mask = delta[index]
                        picture = pictures[index].reshape(height, width)
                        alpha_diff += int(np.count_nonzero(transparent != (picture == 0)))
                        opaque = ~transparent & (picture != 0)
                        if np.any(opaque):
                            mine = pal[picture[opaque]]
                            theirs = raw[:, :, :3][opaque]
                            colour_diff += int(np.count_nonzero(np.any(mine != theirs, axis=1)))
                entry["pack_alpha_diff"] = alpha_diff
                entry["pack_colour_diff"] = colour_diff
                entry["pack_index_diff"] = index_diff
                entry["pack_picture_diff"] = picture_diff

        report.append(entry)

    print("the members of the WSA: %d" % len(report))
    servable = [e for e in report if not e["lost"] and not e["wrong"] and not e["other"]]
    print("the members the pack may serve in the page: %d" % len(servable))
    black_only = [e for e in servable if e["black"]]
    print("the members that need the colour of the index 0: %d" % len(black_only))
    stale_members = [e for e in report if e["stale"]]
    print("the members with a frame whose delta program is short: %d" % len(stale_members))

    # The pack serves a movie that is drawn into the page with the deltas
    # of its frames: the picture of the pack must be the delta of the
    # frame, the values the program of the frame writes and the mask of
    # the pixels it writes.
    def pack_differs(entry):
        if not args.pack or entry.get("pack_alpha_diff") is None:
            return False
        return bool(entry["pack_alpha_diff"] or entry["pack_colour_diff"] or
                    entry.get("pack_index_diff"))

    bad = [e for e in report if e["lost"] or e["wrong"] or e["other"] or pack_differs(e)]
    print("the members the pack may not serve: %d" % len(bad))
    for entry in sorted(bad, key=lambda e: -(e["lost"] + e["wrong"] + e["other"]))[:20]:
        print("  %-16s %4d frames %3dx%-3d flags %d xor %d lost %d wrong %d other %d alpha %s colour %s index %s" % (
            entry["member"], entry["frames"], entry["width"], entry["height"],
            entry["flags"], 1 if entry["xor"] else 0,
            entry["lost"], entry["wrong"], entry["other"],
            entry.get("pack_alpha_diff"), entry.get("pack_colour_diff"),
            entry.get("pack_index_diff")))

    if args.pack:
        with_palette = [e for e in report if e.get("pack_alpha_diff") is not None]
        alpha_bad = [e for e in with_palette if e["pack_alpha_diff"]]
        colour_bad = [e for e in with_palette if e["pack_colour_diff"]]
        index_bad = [e for e in with_palette if e.get("pack_index_diff")]
        print("the members compared with the pack: %d, the alpha differs in %d, the colour differs in %d, the index differs in %d" % (
            len(with_palette), len(alpha_bad), len(colour_bad), len(index_bad)))
        scene_skipped = [e for e in report if e.get("pack_scene_composite")]
        if scene_skipped:
            print("the composites of the scenes left to the gate of the composites: %d"
                  % len(scene_skipped))
        for entry in alpha_bad[:10]:
            print("  alpha %-16s %d pixels differ" % (entry["member"], entry["pack_alpha_diff"]))
        for entry in colour_bad[:10]:
            print("  colour %-16s %d pixels differ" % (entry["member"], entry["pack_colour_diff"]))

        # The picture of the pack of a movie that is drawn over a
        # background is the picture of 1994 everywhere but in the slots of
        # the palette that the tool of the palette had to move (the slots
        # that share their colour with another slot that the movie uses).
        # The picture of the game is the same all the same: the runtime
        # finds the index of every pixel of the picture of the pack, and
        # the page holds the value of 1994.
        picture_bad = [e for e in with_palette if e.get("pack_picture_diff")]
        if picture_bad:
            print("the picture of the pack is not the picture of 1994 in %d members:" % len(picture_bad))
            for entry in picture_bad[:10]:
                print("  picture %-16s %d pixels differ" % (entry["member"], entry["pack_picture_diff"]))

    if args.json:
        with open(args.json, "w") as handle:
            json.dump(report, handle, indent=1)

    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
