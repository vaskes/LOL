#!/usr/bin/env python3
"""WSA (Westwood Screen Animation) -> PNG extractor, all frames of a member.

Taken from the reference repository
https://github.com/KForestland/lands-of-lore-1-re (MIT),
tools/wsa_all_frames_extract.py,
commit 3a7b95c19fb71559975c7d609e7f5c5261057bcd and repaired against the
port's own reader (lolcore/game/graphics/wsamovie.cpp: WSAMovie_v2::open and
WSAMovie_v1::processFrame).

Defects of the reference copy that are fixed here:

  a) the import `lol1_decode_frame4` (the module is called decode_frame4 here);
  b) the hard coded PAK_DIR / INDEX_FILE / INVENTORY_FILE / OUTPUT_BASE /
     sys.path paths;
  c) the frame offsets were used as absolute file positions. The port reads
     them relative to the frame data block (the frame offsets table holds the
     offset of every frame counted from the block that follows the palette),
     see WSAMovie_v2::open: _frameOffsTable[i] = READ_LE_UINT32(...) - frameDataOffs.
     With a palette in the member every frame therefore starts 768 bytes
     later than the raw offset says;
  d) the frames were written as RGB without transparency - they are RGBA now
     and the palette index 0 is transparent.

Format of a WSA member (the port is the authority, WSAMovie_v2::open):

  uint16 numFrames
  int16  xAdd
  int16  yAdd
  uint16 width
  uint16 height
  uint16 deltaBufferSize
  uint16 flags            (bit 0: the member carries a 768 byte palette,
                           bit 1: the member carries a 48 byte palette)
  uint32 frameDataOffset  (the offset of the frame data block; 0 means that
                           the first frame is missing and the real value is
                           in the next dword)
  uint32 frameOffset[numFrames + 1]   (relative to the frame data block)
  [the palette: 768 bytes (flags & 1) or 48 bytes (flags & 2)]
  the frame data block: every frame is LCW compressed and holds a delta
  against the previous frame (the delta is XORed into the frame buffer)
"""

import argparse
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4, read_vga_palette  # noqa: E402


def decode_frame_delta(dst, src, no_xor=False):
    """Apply a frame delta.

    Port reference: lolcore/game/graphics/screen.cpp,
    Screen::wrapped_decodeFrameDelta (line 2559).
    """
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


def parse_wsa_header(data):
    """Parse the header and the frame offset table of a WSA member."""
    if len(data) < 14:
        return None

    num_frames = struct.unpack_from("<H", data, 0)[0]
    x_add = struct.unpack_from("<h", data, 2)[0]
    y_add = struct.unpack_from("<h", data, 4)[0]
    width = struct.unpack_from("<H", data, 6)[0]
    height = struct.unpack_from("<H", data, 8)[0]
    delta_buf_size = struct.unpack_from("<H", data, 10)[0]
    flags = struct.unpack_from("<H", data, 12)[0]

    if num_frames == 0 or num_frames > 10000:
        return None
    if width == 0 or height == 0 or width > 1024 or height > 1024:
        return None

    pos = 14
    if pos + 4 > len(data):
        return None
    frame_data_offs = struct.unpack_from("<I", data, pos)[0]
    pos += 4
    has_first_frame = True
    if frame_data_offs == 0:
        has_first_frame = False
        if pos + 4 > len(data):
            return None
        # the upstream does not step over this word: the table of the frames
        # starts at it (WSAMovie_v2::open, engines/kyra/graphics/wsamovie.cpp)
        frame_data_offs = struct.unpack_from("<I", data, pos)[0]

    table = [0]
    for _ in range(num_frames + 1):
        if pos + 4 > len(data):
            return None
        value = struct.unpack_from("<I", data, pos)[0]
        pos += 4
        table.append(value - frame_data_offs if value else 0)

    palette_size = 0
    if flags & 0x01:
        palette_size = 0x300
    elif flags & 0x02:
        palette_size = 0x30

    palette_offset = pos
    frame_data_base = pos + palette_size

    return {
        "num_frames": num_frames,
        "x_add": x_add,
        "y_add": y_add,
        "width": width,
        "height": height,
        "delta_buf_size": delta_buf_size,
        "flags": flags,
        "has_first_frame": has_first_frame,
        "offsets": table,
        "palette_size": palette_size,
        "palette_offset": palette_offset,
        "frame_data_base": frame_data_base,
    }


def extract_all_frames(data, default_palette=None):
    """Decode every frame of a WSA member.

    Returns (header, frames, palette) where frames is a list of bytearrays
    with width * height palette indices.
    """
    header = parse_wsa_header(data)
    if header is None:
        return None

    width = header["width"]
    height = header["height"]
    pixel_count = width * height

    palette = None
    palette_bytes = None
    if header["palette_size"]:
        palette_bytes = data[header["palette_offset"]:
                             header["palette_offset"] + header["palette_size"]]
        if len(palette_bytes) == 0x300:
            palette = read_vga_palette(data, header["palette_offset"])
        elif len(palette_bytes) == 0x30:
            # the 16 colour palette: 16 entries of 3 bytes
            # (the expansion of the port: (v * 0xFF) / 0x3F)
            palette = []
            for i in range(16):
                o = i * 3
                r = (palette_bytes[o] & 0x3F) * 0xFF // 0x3F
                g = (palette_bytes[o + 1] & 0x3F) * 0xFF // 0x3F
                b = (palette_bytes[o + 2] & 0x3F) * 0xFF // 0x3F
                palette.append((r, g, b))
            palette = palette + [(0, 0, 0)] * (256 - len(palette))
    if palette is None:
        palette = default_palette

    base = header["frame_data_base"]
    offsets = header["offsets"]
    file_size = len(data)

    frame_buffer = bytearray(pixel_count)
    frames = []
    for i in range(header["num_frames"]):
        start = base + offsets[i]
        # the upstream decodes the frame from its offset until the picture is
        # full: the next offset is not the end of the frame
        end = file_size
        if start >= file_size:
            break
        compressed = data[start:end]
        delta_buffer = decode_frame4(compressed, max(header["delta_buf_size"], pixel_count * 2))
        if len(delta_buffer) == 0:
            delta_buffer = compressed
        # The delta of a member that is not an XOR movie is the picture of
        # the frame: it is written over the picture of the frame before.
        # The delta of an XOR movie (the flag 2 of the header) is the
        # difference between the two pictures.
        no_xor = not (header["flags"] & 0x02)
        decode_frame_delta(frame_buffer, delta_buffer, no_xor=no_xor)
        frames.append(bytes(frame_buffer))

    return header, frames, palette


def frame_to_rgba(frame_buffer, width, height, palette):
    """Build the RGBA pixel buffer of a frame (index 0 is transparent)."""
    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = frame_buffer[i]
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


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Render every frame of every WSA member of a LoL PAK corpus")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("out_dir", help="where to write the PNG files")
    parser.add_argument("--index", default=None,
                        help="the PAK index JSON (built on the fly when omitted)")
    args = parser.parse_args(argv)

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from pak_indexer import build_index
    from PIL import Image

    if args.index and os.path.exists(args.index):
        with open(args.index) as f:
            index = json.load(f)
    else:
        index = build_index(args.pak_dir)

    total_files = 0
    total_frames = 0
    total_errors = 0
    for pak in sorted(index["pak_files"]):
        pak_path = os.path.join(args.pak_dir, pak)
        if not os.path.exists(pak_path):
            continue
        with open(pak_path, "rb") as f:
            for entry in index["pak_files"][pak]["entries"]:
                if not entry["name"].upper().endswith(".WSA"):
                    continue
                f.seek(entry["offset"])
                data = f.read(entry["size"])
                result = extract_all_frames(data)
                total_files += 1
                if result is None:
                    total_errors += 1
                    continue
                header, frames, palette = result
                out_dir = os.path.join(args.out_dir, "WSA", entry["name"])
                os.makedirs(out_dir, exist_ok=True)
                for i, frame in enumerate(frames):
                    rgba = frame_to_rgba(frame, header["width"], header["height"], palette)
                    img = Image.frombytes("RGBA", (header["width"], header["height"]), rgba)
                    img.save(os.path.join(out_dir, "frame_%03d.png" % i))
                    total_frames += 1
                if len(frames) != header["num_frames"]:
                    total_errors += 1
    print("WSA files: %d, frames: %d, errors: %d" % (total_files, total_frames, total_errors))
    return 0 if total_errors == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
