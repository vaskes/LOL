#!/usr/bin/env python3
"""Frame4 / LCW decoder - the exact algorithm of the port.

Port reference: lolcore/game/graphics/screen.cpp, Screen::decodeFrame4()
(line 2502). The upstream ScummVM original is
engines/kyra/graphics/screen.cpp, Screen::decodeFrame4().

Taken from the reference repository
https://github.com/KForestland/lands-of-lore-1-re (MIT), tools/decode_frame4.py,
commit 3a7b95c19fb71559975c7d609e7f5c5261057bcd; the hard coded paths of that
copy were removed, the decoder itself is unchanged (it matches the port's C++
implementation line by line).

The format has mixed referencing:
  * short back reference (bit 7 clear): RELATIVE to the current output position
  * medium/large copy (0xC0..0xFD, 0xFF): ABSOLUTE offset from the output start
  * RLE fill (0xFE): no referencing
  * literal copy (0x80..0xBF): no referencing
  * 0x80: end marker
"""

import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))


def decode_frame4(src, dst_size):
    """Decode an LCW stream into exactly dst_size bytes (port exact)."""
    dst = bytearray()
    sp = 0

    while len(dst) < dst_size and sp < len(src):
        remaining = dst_size - len(dst)
        code = src[sp]
        sp += 1

        if not (code & 0x80):
            # short back reference: relative to the current position
            length = min(remaining, (code >> 4) + 3)
            if sp >= len(src):
                break
            offs = ((code & 0x0F) << 8) | src[sp]
            sp += 1
            ref_pos = len(dst) - offs
            for i in range(length):
                p = ref_pos + i
                dst.append(dst[p] if 0 <= p < len(dst) else 0)

        elif code & 0x40:
            length = (code & 0x3F) + 3

            if code == 0xFE:
                # RLE fill
                if sp + 2 >= len(src):
                    break
                length = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if length > remaining:
                    length = remaining
                fill = src[sp]
                sp += 1
                dst.extend([fill] * length)

            elif code == 0xFF:
                # large copy: 16 bit length + 16 bit absolute offset
                if sp + 3 >= len(src):
                    break
                length = src[sp] | (src[sp + 1] << 8)
                sp += 2
                offs = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if length > remaining:
                    length = remaining
                for i in range(length):
                    p = offs + i
                    dst.append(dst[p] if 0 <= p < len(dst) else 0)

            else:
                # medium copy: 16 bit absolute offset
                if sp + 1 >= len(src):
                    break
                offs = src[sp] | (src[sp + 1] << 8)
                sp += 2
                if length > remaining:
                    length = remaining
                for i in range(length):
                    p = offs + i
                    dst.append(dst[p] if 0 <= p < len(dst) else 0)

        elif code != 0x80:
            # literal copy
            length = min(remaining, code & 0x3F)
            dst.extend(src[sp:sp + length])
            sp += length

        else:
            # 0x80: end marker
            break

    return bytes(dst)


def decode_cps(data):
    """Decode a complete CPS file into (pixels, palette).

    The CPS header is 10 bytes: uint16 fileSize, uint16 compressionType,
    uint32 imageSize, uint16 paletteSize; the palette follows the header and
    the pixel payload follows the palette.
    """
    if len(data) < 10:
        return None, None

    file_size, comp_type = struct.unpack_from("<HH", data, 0)
    uncomp_size = struct.unpack_from("<I", data, 4)[0]
    pal_size = struct.unpack_from("<H", data, 8)[0]

    palette = None
    if pal_size >= 768:
        palette = read_vga_palette(data, 10)

    payload = data[10 + pal_size:]

    if comp_type == 4:
        pixels = decode_frame4(payload, uncomp_size)
    elif comp_type == 0:
        pixels = payload[:uncomp_size]
    else:
        return None, None

    return pixels, palette


def read_vga_palette(data, offset):
    """Read a 768 byte VGA 6 bit palette and expand it to 8 bit.

    The expansion is the one of the port: the bytes of the file are 6 bit
    (Palette::loadVGAPalette masks them with 0x3F) and the port expands
    them when it hands the palette to the host:
    (v * 0xFF) / 0x3F (Screen::setScreenPalette, screen.cpp:993).
    The expansion * 4 that was used before gives 252 where the port gives
    255, and a difference of one in a channel is enough for the locator,
    which accepts a frame only if every opaque pixel matches, to find
    nothing.
    """
    pal_raw = data[offset:offset + 768]
    if len(pal_raw) < 768:
        return None
    palette = []
    for i in range(256):
        r = (pal_raw[i * 3] & 0x3F) * 0xFF // 0x3F
        g = (pal_raw[i * 3 + 1] & 0x3F) * 0xFF // 0x3F
        b = (pal_raw[i * 3 + 2] & 0x3F) * 0xFF // 0x3F
        palette.append((r, g, b))
    return palette


if __name__ == "__main__":
    print(__doc__)
    sys.exit(0)
