#!/usr/bin/env python3
"""SHP (LoL sprite sheet) -> PNG renderer.

Taken from the reference repository
https://github.com/KForestland/lands-of-lore-1-re (MIT), tools/shp_renderer.py,
commit 3a7b95c19fb71559975c7d609e7f5c5261057bcd and repaired against the
port's own drawing code (lolcore/game/graphics/screen.cpp) and the upstream
ScummVM engine.

Defects of the reference copy that are fixed here:

  a) the import `lol1_decode_frame4` (the module is called decode_frame4 here);
  b) the hard coded PAK_DIR / INDEX_FILE / OUTPUT_DIR / sys.path paths;
  c) the own 16 colour table of a shape (shape flags & 0x01) was skipped over
     but never applied to the pixel indices - the table is applied now, exactly
     like the port does it in the plot functions
     (lolcore/game/graphics/screen.cpp: drawShapePlotType20/37/52);
  d) the reference decoded the shape payload with its own "high bit = skip"
     line format. The port (and the upstream ScummVM) use the "0x00 = skip the
     next byte" line format
     (lolcore/game/graphics/screen.cpp: Screen::drawShapeProcessLineNoScaleUpwind,
     line 2113). The port is the authority here, so the port's format is used.
  e) the silent grayscale DEFAULT_PALETTE fallback is gone: the real palette is
     loaded from the CPS files of the corpus and a missing palette is an error.

Format of an SHP member (the port is the authority):

  A member is either a plain shape container or a CPS container whose image is
  a shape container:

    CPS header: uint16 fileSize, uint16 compressionType, uint32 imageSize,
                uint16 paletteSize   (10 bytes)
    payload:   raw (compressionType 0) or LCW compressed (compressionType 4),
               decoded to imageSize bytes

  shape container:
    uint16 frameCount
    uint32 frameOffset[frameCount]      (the start of every shape, relative to
                                         the start of the container)
    the shapes themselves

  shape (the "alt shape header" of ScummVM, the port reads the same fields):
    offset 0: uint16 altPrefix (skipped by the port)
    offset 2: uint16 flags
    offset 4: uint8  height
    offset 5: uint16 width
    offset 7: uint8  heightDup
    offset 8: uint16 shapeSize (the size of the whole shape)
    offset 10: uint16 frameSize (the size of the decoded pixel data)
    offset 12: the optional colour table
               flags & 0x01 and flags & 0x04: uint8 count + count entries
               flags & 0x01 and not flags & 0x04: 16 entries
    then the pixel data:
               flags & 0x02: the raw line encoded data
               otherwise:     the LCW compressed line encoded data

  line encoded data (one stream for the whole shape):
    0x00 count: count transparent pixels are skipped
    any other byte: one pixel of that palette index
"""

import argparse
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decode_frame4 import decode_frame4, read_vga_palette  # noqa: E402


def strip_cps_container(raw):
    """Return the shape container of an SHP member.

    Returns (container, is_cps_container). The container is None when the
    member is neither a CPS container nor a shape container.
    """
    if len(raw) < 10:
        return raw, False

    file_size, comp_type = struct.unpack_from("<HH", raw, 0)
    image_size = struct.unpack_from("<I", raw, 4)[0]
    pal_size = struct.unpack_from("<H", raw, 8)[0]

    # The port reads the CPS header of every bitmap it loads
    # (lolcore/game/graphics/screen.cpp: Screen::loadBitmap). A shape member
    # is recognised by the header being consistent with the member size.
    looks_like_cps = (
        comp_type in (0, 1, 3, 4)
        and file_size in (len(raw) - 2, len(raw))
        and pal_size in (0, 768)
        and 10 + pal_size < len(raw)
    )
    if not looks_like_cps:
        return raw, False

    payload = raw[10 + pal_size:]
    if comp_type == 4:
        container = decode_frame4(payload, image_size)
    elif comp_type == 0:
        container = payload[:image_size]
    else:
        return None, True
    return container, True


def decode_shape_lines(data, width, height):
    """Decode the line encoded pixel data of a shape.

    Port reference: lolcore/game/graphics/screen.cpp,
    Screen::drawShapeProcessLineNoScaleUpwind (line 2113).
    """
    pixels = bytearray(width * height)
    sp = 0
    for y in range(height):
        x = 0
        while x < width and sp < len(data):
            c = data[sp]
            sp += 1
            if c:
                pixels[y * width + x] = c
                x += 1
            else:
                if sp >= len(data):
                    break
                n = data[sp]
                sp += 1
                x += n
    return bytes(pixels)


def parse_shp(data):
    """Parse a shape container into a list of frames.

    Every frame is a dict with the keys width, height, flags, pixels,
    color_table, shape_size and frame_size. A frame that cannot be decoded is
    None (the caller counts it as an error).
    """
    if data is None or len(data) < 6:
        return None

    frame_count = struct.unpack_from("<H", data, 0)[0]
    if frame_count == 0 or frame_count > 100000:
        return None

    offsets = []
    for i in range(frame_count):
        off = 2 + i * 4
        if off + 4 > len(data):
            break
        offsets.append(struct.unpack_from("<I", data, off)[0])
    if not offsets:
        return None

    frames = []
    for i in range(frame_count):
        if i >= len(offsets):
            frames.append(None)
            continue
        start = offsets[i]
        if start + 12 > len(data):
            frames.append(None)
            continue

        shape = data[start:]
        flags = struct.unpack_from("<H", shape, 2)[0]
        height = shape[4]
        width = struct.unpack_from("<H", shape, 5)[0]
        shape_size = struct.unpack_from("<H", shape, 8)[0]
        frame_size = struct.unpack_from("<H", shape, 10)[0]

        if width == 0 or height == 0 or width > 1024 or height > 1024:
            frames.append(None)
            continue

        # The port does not bound the shape payload: it hands the rest of the
        # member to decodeFrame4 and lets the output buffer (frameSize) stop
        # the decoder (lolcore/game/graphics/screen.cpp:1856-1859). The
        # shapeSize field is only used for the copy of the shape
        # (Screen::getShapeSize), not for the decoding, so the payload is
        # taken as it is.
        color_table = None
        data_offset = 12
        if flags & 0x01:
            if flags & 0x04:
                if data_offset >= len(shape):
                    frames.append(None)
                    continue
                count = shape[data_offset]
                color_table = shape[data_offset + 1:data_offset + 1 + count]
                data_offset += 1 + count
            else:
                color_table = shape[data_offset:data_offset + 16]
                data_offset += 16

        payload = shape[data_offset:]
        if flags & 0x02:
            # the data is not compressed: it is the line encoded pixel data
            line_data = payload
        else:
            line_data = decode_frame4(payload, frame_size)

        pixels = decode_shape_lines(line_data, width, height)
        frames.append({
            "width": width,
            "height": height,
            "flags": flags,
            "pixels": pixels,
            "color_table": color_table,
            "shape_size": shape_size,
            "frame_size": frame_size,
        })
    return frames


def apply_color_table(pixels, color_table):
    """Map the pixel indices through the own colour table of the shape.

    The port does that in the plot functions
    (lolcore/game/graphics/screen.cpp: drawShapePlotType20/37/52:
    cmd = _dsColorTable[cmd]).
    """
    if not color_table:
        return pixels
    out = bytearray(len(pixels))
    for i, value in enumerate(pixels):
        if value < len(color_table):
            out[i] = color_table[value]
        else:
            out[i] = value
    return bytes(out)


def frame_to_rgba(frame, palette):
    """Build the RGBA pixel buffer of a frame (index 0 is transparent)."""
    width = frame["width"]
    height = frame["height"]
    pixels = frame["pixels"]
    rgba = bytearray(width * height * 4)
    for i in range(width * height):
        idx = pixels[i]
        if idx == 0:
            continue
        if idx < len(palette):
            r, g, b = palette[idx]
        else:
            r = g = b = 255
        o = i * 4
        rgba[o] = r
        rgba[o + 1] = g
        rgba[o + 2] = b
        rgba[o + 3] = 255
    return bytes(rgba)


def load_palette(index, pak_dir, preferred=("STARTUP.PAK", "GENERAL.PAK")):
    """Load the real game palette from the first CPS member with a palette."""
    order = list(preferred)
    order += [p for p in sorted(index["pak_files"]) if p not in order]
    for pak_name in order:
        info = index["pak_files"].get(pak_name)
        if not info:
            continue
        path = os.path.join(pak_dir, pak_name)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as f:
            for entry in info["entries"]:
                if not entry["name"].upper().endswith(".CPS"):
                    continue
                f.seek(entry["offset"])
                data = f.read(entry["size"])
                if len(data) < 10:
                    continue
                pal_size = struct.unpack_from("<H", data, 8)[0]
                if pal_size >= 768:
                    palette = read_vga_palette(data, 10)
                    if palette:
                        return palette, pak_name, entry["name"]
    return None, None, None


def render_member(raw, palette):
    """Render one SHP member into a list of (width, height, rgba) frames."""
    container, is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if frames is None:
        return None, is_cps
    out = []
    for frame in frames:
        if frame is None:
            out.append(None)
            continue
        frame["pixels"] = apply_color_table(frame["pixels"], frame["color_table"])
        out.append((frame["width"], frame["height"],
                    frame_to_rgba(frame, palette), frame))
    return out, is_cps


def main(argv=None):
    parser = argparse.ArgumentParser(description="Render the SHP members of a LoL PAK corpus")
    parser.add_argument("pak_dir", help="the directory that holds the .PAK files")
    parser.add_argument("out_dir", help="where to write the PNG files")
    parser.add_argument("--index", default=None,
                        help="the PAK index JSON (built on the fly when omitted)")
    args = parser.parse_args(argv)

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from pak_indexer import build_index

    if args.index and os.path.exists(args.index):
        with open(args.index) as f:
            index = json.load(f)
    else:
        index = build_index(args.pak_dir)

    palette, pak_name, member_name = load_palette(index, args.pak_dir)
    if palette is None:
        print("ERROR: no CPS palette found in %s - refusing to render with a fake one"
              % args.pak_dir, file=sys.stderr)
        return 2
    print("palette: %s from %s/%s" % (args.pak_dir, pak_name, member_name))

    from PIL import Image

    total_files = 0
    total_frames = 0
    total_errors = 0
    for pak in sorted(index["pak_files"]):
        pak_path = os.path.join(args.pak_dir, pak)
        if not os.path.exists(pak_path):
            continue
        with open(pak_path, "rb") as f:
            for entry in index["pak_files"][pak]["entries"]:
                if not entry["name"].upper().endswith(".SHP"):
                    continue
                f.seek(entry["offset"])
                raw = f.read(entry["size"])
                frames, _is_cps = render_member(raw, palette)
                total_files += 1
                if frames is None:
                    total_errors += 1
                    continue
                out_dir = os.path.join(args.out_dir, "SHP", entry["name"])
                os.makedirs(out_dir, exist_ok=True)
                for i, item in enumerate(frames):
                    if item is None:
                        total_errors += 1
                        continue
                    w, h, rgba, _frame = item
                    img = Image.frombytes("RGBA", (w, h), rgba)
                    img.save(os.path.join(out_dir, "frame_%03d.png" % i))
                    total_frames += 1
    print("SHP files: %d, frames: %d, errors: %d" % (total_files, total_frames, total_errors))
    return 0 if total_errors == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
