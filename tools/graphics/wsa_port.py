#!/usr/bin/env python3
"""WSA (Westwood Screen Animation) reader - an exact copy of the port.

The port is the authority:
  lolcore/game/graphics/wsamovie.cpp, WSAMovie_v2::open (the header, the
  table of the frames, the palette) and WSAMovie_v1::processFrame (the
  frames themselves: decodeFrame4 into the delta buffer, then the delta
  against the picture of the frame before).

The differences against the copy that was in the pack before (the one of
the reference repository KForestland/lands-of-lore-1-re, MIT) that made
the pictures of the animations empty:

  a) the delta buffer of the port is the size that the header names
     (deltaBufferSize), not the size of the picture: the port stops the
     LCW decoder when the buffer is full;
  b) the frames of the table are counted from 1: the first frame of the
     table is the base picture of the member, and it is decoded once when
     the member is opened.  The copy decoded the base picture as the
     first frame and applied the delta of the frame 1 twice - the delta
     is an XOR, so the second application undid the first one and the
     picture stayed empty;
  c) the base picture is applied before the first delta when the member
     carries it (the flag WF_NO_FIRST_FRAME says that it does not).

The picture of the frame 0 of the port is the base picture of the member,
and the empty picture when the member carries none: the port draws the
frame 0 of a member that carries no base picture with the picture that the
deltas of the frames make, and the frame 0 of such a member is empty.
"""

import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4, read_vga_palette  # noqa: E402

WF_HAS_PALETTE = 0x01
WF_XOR = 0x02
WF_NO_FIRST_FRAME = 0x04
WF_OFFSCREEN_DECODE = 0x08


def looks_like_wsa(data):
    """Is this member a WSA?  The member has no magic: the header of the
    WSA is the number of the frames, and the header of a shape is the flags
    of the shape.  The measure of the header tells them apart."""
    if len(data) < 14:
        return False

    num_frames = struct.unpack_from("<H", data, 0)[0]
    width = struct.unpack_from("<H", data, 6)[0]
    height = struct.unpack_from("<H", data, 8)[0]

    if num_frames == 0 or num_frames > 10000:
        return False
    if width == 0 or height == 0 or width > 1024 or height > 1024:
        return False

    return True


class WsaMember(object):
    """One WSA member, read the way the port reads it."""

    def __init__(self, data):
        self.data = data
        self.num_frames = struct.unpack_from("<H", data, 0)[0]
        self.x_add = struct.unpack_from("<h", data, 2)[0]
        self.y_add = struct.unpack_from("<h", data, 4)[0]
        self.width = struct.unpack_from("<H", data, 6)[0]
        self.height = struct.unpack_from("<H", data, 8)[0]
        self.delta_buffer_size = struct.unpack_from("<H", data, 10)[0]
        self.flags = struct.unpack_from("<H", data, 12)[0]

        pos = 14
        frame_data_offs = struct.unpack_from("<I", data, pos)[0]
        pos += 4
        self.first_frame = True
        if frame_data_offs == 0:
            # the upstream does not step over this word: the table of the
            # frames starts at it (WSAMovie_v2::open)
            self.first_frame = False
            frame_data_offs = struct.unpack_from("<I", data, pos)[0]

        self.frame_offsets = [0]
        for _ in range(self.num_frames + 1):
            value = struct.unpack_from("<I", data, pos)[0]
            pos += 4
            self.frame_offsets.append(value - frame_data_offs if value else 0)

        self.palette_offset = 14 + 8 + ((self.num_frames << 2) & 0xFFFF)
        offs_pal = 0x300 if (self.flags & WF_HAS_PALETTE) else 0
        self.frame_data_base = pos + offs_pal
        self.frame_data = data[self.frame_data_base:]

        self.palette = None
        if self.flags & WF_HAS_PALETTE:
            self.palette = read_vga_palette(data, self.palette_offset)

    def has_own_palette(self):
        return bool(self.flags & WF_HAS_PALETTE)

    def decode(self):
        """Return the list of the pictures: the index is the frame number.

        The picture of the frame 0 is the base picture of the member (or
        the empty picture when the member carries none), the picture of
        the frame n is the picture of the frame n-1 with the delta of the
        frame n applied to it.
        """
        size = self.width * self.height
        picture = bytearray(size)
        frames = []

        if self.first_frame:
            delta = decode_frame4(self.frame_data, self.delta_buffer_size)
            apply_delta(picture, delta, no_xor=False)
        frames.append(bytes(picture))

        for frame in range(1, self.num_frames + 1):
            start = self.frame_offsets[frame]
            delta = decode_frame4(self.frame_data[start:], self.delta_buffer_size)
            apply_delta(picture, delta, no_xor=False)
            frames.append(bytes(picture))

        return frames


def apply_delta(dst, src, no_xor=False):
    """Apply a delta to a picture: the port, Screen::wrapped_decodeFrameDelta."""
    sp = 0
    dp = 0
    dst_len = len(dst)

    while sp < len(src):
        code = src[sp]
        sp += 1

        if code == 0:
            if sp + 1 >= len(src):
                break
            length = src[sp]
            sp += 1
            fill = src[sp]
            sp += 1
            for _ in range(length):
                if dp < dst_len:
                    if no_xor:
                        dst[dp] = fill
                    else:
                        dst[dp] ^= fill
                    dp += 1

        elif code & 0x80:
            code -= 0x80
            if code != 0:
                dp += code
            else:
                if sp + 1 >= len(src):
                    break
                subcode = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if subcode == 0:
                    break
                elif subcode & 0x8000:
                    subcode -= 0x8000
                    if subcode & 0x4000:
                        length = subcode - 0x4000
                        if sp >= len(src):
                            break
                        fill = src[sp]
                        sp += 1
                        for _ in range(length):
                            if dp < dst_len:
                                if no_xor:
                                    dst[dp] = fill
                                else:
                                    dst[dp] ^= fill
                                dp += 1
                    else:
                        for _ in range(subcode):
                            if sp >= len(src) or dp >= dst_len:
                                break
                            if no_xor:
                                dst[dp] = src[sp]
                            else:
                                dst[dp] ^= src[sp]
                            sp += 1
                            dp += 1
                else:
                    dp += subcode
        else:
            for _ in range(code):
                if sp >= len(src) or dp >= dst_len:
                    break
                if no_xor:
                    dst[dp] = src[sp]
                else:
                    dst[dp] ^= src[sp]
                sp += 1
                dp += 1
    return dst


def frame_to_rgba(picture, width, height, palette):
    """The RGBA pixels of a picture: the index 0 is transparent."""
    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = picture[i]
        if idx == 0:
            continue
        if palette and idx < len(palette):
            r, g, b = palette[idx]
        else:
            r = g = b = 255
        o = i * 4
        rgba[o] = r
        rgba[o + 1] = g
        rgba[o + 2] = b
        rgba[o + 3] = 255
    return bytes(rgba)
