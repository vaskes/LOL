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

The buffer of the deltas is the buffer of the port: the port decodes a
frame over the bytes of the frame before (Screen::decodeFrame4 writes
into the buffer and keeps its tail), and the applier of the delta reads
the whole buffer.  The decoder of this file writes into that buffer too:
a back reference of the LCW stream of a frame may point into the bytes
of the frame before, and a decoder that starts from a clean buffer sees
a zero there and the picture of the frame comes out wrong.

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

    def frame_program(self, index):
        """The bytes of the frame of the table (the program of the delta)."""
        start = self.frame_offsets[index]
        if start < 0 or start >= len(self.frame_data):
            return b""
        return self.frame_data[start:]

    def decode(self, underlay=None, with_mask=False):
        """Return the list of the pictures: the index is the frame number.

        The picture of the frame 0 is the base picture of the member (or
        the empty picture when the member carries none), the picture of the
        frame n is the picture of the frame n-1 with the delta of the
        frame n applied to it.

        The port draws the frames 0..num_frames-1, and the list holds
        exactly those.

        The underlay is the picture of the page under the movie (the
        indices of the page, the size of the picture of the frame) when the
        movie is drawn into the page of the indices, and None when the
        movie is decoded off-screen.

        The runtime XORs the deltas of the frames over the picture (the
        port, WSAMovie_v1::processFrame): a movie that is drawn into the
        page gets its deltas XORed over the page, and a movie that is
        decoded off-screen gets them XORed over the buffer of the offscreen
        (the buffer is empty when the movie is opened).  The picture of a
        frame of a movie that is drawn into the page is therefore the
        picture of the page with the deltas XORed over it.

        The base picture of the member is written over the page (the port,
        WSAMovie_v1::displayFrame), and it is XORed over the buffer of the
        offscreen.
        """
        size = self.width * self.height
        picture = bytearray(underlay) if underlay is not None else bytearray(size)
        frames = []
        masks = []

        # The buffer of the deltas is the buffer of the port: the port
        # decodes the frame into it and keeps the bytes of the frame before
        # when the decoder stops early, and the applier of the delta reads
        # the whole buffer.  The pictures of the pack are the pictures of the
        # port only when the buffer is kept from one frame to the next.
        delta = bytearray(self.delta_buffer_size)

        if self.first_frame:
            decode_frame4_into(self.frame_data, delta)
            mask = bytearray(size)
            if underlay is None:
                # The buffer of the offscreen is empty: the base picture is
                # XORed over it.
                apply_delta(picture, delta, no_xor=False, mask=mask)
            else:
                # The base picture is written over the page, and it is
                # XORed over it for a movie that carries the flag of the
                # XOR.
                apply_delta(picture, delta, no_xor=not (self.flags & WF_XOR),
                            mask=mask)
            masks.append(bytes(mask))
        else:
            masks.append(bytes(size))
        frames.append(bytes(picture))

        for frame in range(1, self.num_frames):
            decode_frame4_into(self.frame_program(frame), delta)
            mask = bytearray(size)
            apply_delta(picture, delta, no_xor=False, mask=mask)
            masks.append(bytes(mask))
            frames.append(bytes(picture))

        if with_mask:
            return list(zip(frames, masks))

        return frames

    def decode_deltas(self, with_mask=False):
        """The deltas of the frames of the member.

        A movie that the engine draws into the page of the indices is a
        movie whose deltas are laid over the picture that is already on the
        page (the runtime, WSAMovie_v1::processFrame): the page is XORed
        with the values of the delta of the frame.  The pack holds the
        delta of every frame of such a movie, and the runtime lays it over
        the page the way of 1994.

        The delta of a frame is the delta laid over a picture of nothing:
        the values of the delta and the mask of the pixels the program of
        the frame writes.  The buffer of the deltas is the buffer of the
        port: it keeps the bytes of the frame before when the decoder
        stops early, and the applier of the delta reads the whole buffer.

        The frame 0 of a member that carries no base picture is empty: the
        port draws nothing at all for it.

        The list holds one frame more than the member has frames: the
        table of the frames of the member has one entry more than the
        number of the frames of the member, and the last entry of the
        table is the delta that brings the picture of the last frame
        back to the picture of the frame 0 (the port, WSAMovie_v1::displayFrame:
        the counter of the frames of the port steps over the number of the
        frames of the member, and the delta of that frame is laid over the
        picture of the page).  The pack holds that delta as the frame number
        of the number of the frames of the member, or the picture of the
        animation is wrong when the animation loops.
        """
        size = self.width * self.height
        delta = bytearray(self.delta_buffer_size)
        frames = []
        masks = []

        for frame in range(self.num_frames + 1):
            picture = bytearray(size)
            mask = bytearray(size)
            if frame == 0:
                if self.first_frame:
                    decode_frame4_into(self.frame_data, delta)
                    apply_delta(picture, delta, no_xor=False, mask=mask)
            else:
                decode_frame4_into(self.frame_program(frame), delta)
                apply_delta(picture, delta, no_xor=False, mask=mask)
            frames.append(bytes(picture))
            masks.append(bytes(mask))

        if with_mask:
            return list(zip(frames, masks))

        return frames


def decode_frame4_into(src, dst):
    """Screen::decodeFrame4: decode a frame over the buffer of the deltas.

    The buffer is not cleared: the port decodes the frame into the buffer
    of the deltas and keeps the bytes of the frame before when the decoder
    stops early.  The back references of the stream read the buffer, so
    they read the bytes of the frame before where the frame has not been
    written yet.

    Returns the number of the bytes written.
    """
    sp = 0
    src_len = len(src)
    dst_len = len(dst)
    pos = 0

    while True:
        count = dst_len - pos
        if count == 0:
            break
        if sp >= src_len:
            break
        code = src[sp]
        sp += 1

        if not (code & 0x80):
            # short back reference: the offset is relative to the position
            length = min(count, (code >> 4) + 3)
            if sp >= src_len:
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
                # a run of one colour
                if sp + 2 > src_len:
                    break
                length = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if length > count:
                    length = count
                if sp >= src_len:
                    break
                fill = src[sp]
                sp += 1
                for _ in range(length):
                    dst[pos] = fill
                    pos += 1
            else:
                if code == 0xFF:
                    if sp + 2 > src_len:
                        break
                    length = src[sp] | (src[sp + 1] << 8)
                    sp += 2
                if sp + 2 > src_len:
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
            # a literal copy
            length = min(count, code & 0x3F)
            for _ in range(length):
                dst[pos] = src[sp] if sp < src_len else 0
                sp += 1
                pos += 1
        else:
            # the end of the stream
            break

    return pos


def apply_delta(dst, src, no_xor=False, mask=None):
    """Apply a delta to a picture: the port, Screen::wrapped_decodeFrameDelta.

    The port does not watch the bounds of the picture: it writes past it
    and the position of the program goes on.  The bytes that fall outside
    of the picture are lost, and the program is not stopped by them.

    The mask is the set of the pixels the program writes: the pixels the
    program does not write keep the picture that was under them.
    """
    sp = 0
    dp = 0
    dst_len = len(dst)
    src_len = len(src)

    while sp < src_len:
        code = src[sp]
        sp += 1

        if code == 0:
            # a run of one colour
            if sp + 2 > src_len:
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
                    if mask is not None:
                        mask[dp] = 1
                dp += 1

        elif code & 0x80:
            code -= 0x80
            if code != 0:
                # the position of the program goes over the pixels
                dp += code
            else:
                if sp + 2 > src_len:
                    break
                subcode = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if subcode == 0:
                    break
                elif subcode & 0x8000:
                    subcode -= 0x8000
                    if subcode & 0x4000:
                        # a run of one colour
                        length = subcode - 0x4000
                        if sp >= src_len:
                            break
                        fill = src[sp]
                        sp += 1
                        for _ in range(length):
                            if dp < dst_len:
                                if no_xor:
                                    dst[dp] = fill
                                else:
                                    dst[dp] ^= fill
                                if mask is not None:
                                    mask[dp] = 1
                            dp += 1
                    else:
                        # a literal copy
                        for _ in range(subcode):
                            if sp < src_len and dp < dst_len:
                                if no_xor:
                                    dst[dp] = src[sp]
                                else:
                                    dst[dp] ^= src[sp]
                                if mask is not None:
                                    mask[dp] = 1
                            sp += 1
                            dp += 1
                else:
                    dp += subcode
        else:
            # a literal copy
            for _ in range(code):
                if sp < src_len and dp < dst_len:
                    if no_xor:
                        dst[dp] = src[sp]
                    else:
                        dst[dp] ^= src[sp]
                    if mask is not None:
                        mask[dp] = 1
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
