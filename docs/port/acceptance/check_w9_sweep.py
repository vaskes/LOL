#!/usr/bin/env python3
"""The comparison of the sweep: the two paths at every iteration.

The screen of every iteration is compared with the screen of the old path.
A difference inside a fade is the fade itself (the fade of the true colour
path is a dissolve of the pixels, the fade of 1994 is a ramp of the
palette).  A difference outside a fade is an artefact.

Usage: check_w9_sweep.py <the run dir>
"""
import os
import re
import struct
import sys


def read_screen(path):
    """The rows of a 24 bit BMP, from the top down."""
    with open(path, "rb") as handle:
        data = handle.read()
    if len(data) < 54 or data[:2] != b"BM":
        return None
    offset = struct.unpack_from("<I", data, 10)[0]
    width, height = struct.unpack_from("<ii", data, 18)
    bpp = struct.unpack_from("<H", data, 28)[0]
    if bpp not in (24, 32):
        return None
    step = bpp // 8
    stride = (width * step + 3) // 4 * 4
    height = abs(height)
    rows = []
    for y in range(height):
        base = offset + y * stride
        rows.append(data[base:base + width * step])
    if struct.unpack_from("<ii", data, 18)[1] > 0:
        rows.reverse()
    return width, height, rows, step


def read_trace(path):
    frames = 0
    fades = {}
    if not os.path.exists(path):
        return frames, fades
    for line in open(path, errors="replace"):
        if line.startswith("present:"):
            frames += 1
        elif line.startswith("FADEIN:"):
            m = re.search(r"seq (\d+) screen (\w+) target (\w+)", line)
            if m:
                # The fade starts here: the frame of the fade is the counter
                # of the frames as it stands.
                fades[int(m.group(1))] = {"first": frames, "last": frames,
                                          "total": None, "step": None}
        elif line.startswith("FADEPIX:"):
            m = re.search(r"seq=(\d+) step=(\d+) of (\d+)", line)
            if m and int(m.group(1)) in fades:
                seq = int(m.group(1))
                # The line of the step of the fade comes after the line of
                # the frame it belongs to: the frame of the step is the
                # counter of the frames as it stands.
                if fades[seq]["first"] is None:
                    fades[seq]["first"] = frames
                fades[seq]["last"] = frames
                fades[seq]["step"] = int(m.group(2))
                fades[seq]["total"] = int(m.group(3))
    return frames, fades


def inside_a_fade(frames, fades):
    """Is the frame of the moment inside a fade?

    A fade that has begun and has not reached its last step is still running:
    the screen of the frame is the screen of the fade, and the fade of the
    true colour path is a dissolve of the pixels while the fade of 1994 is a
    ramp of the palette: the two differ by their nature, and the difference
    is not an artefact of the port.
    """
    for fade in fades.values():
        if fade["first"] is None or frames < fade["first"]:
            continue
        if frames <= fade["last"]:
            return True
        # The fade has not reached its last step: it runs on.
        if fade["step"] is None or fade["total"] is None or fade["step"] < fade["total"]:
            return True
    return False


def compare(new, old):
    if new[0] != old[0] or new[1] != old[1]:
        return None, None
    width, height, nrows, step = new
    _, _, orows, _ = old
    diff = 0
    box = None
    for y in range(height):
        nrow = nrows[y]
        orow = orows[y]
        for x in range(width):
            j = x * step
            if nrow[j:j + 3] != orow[j:j + 3]:
                diff += 1
                if box is None:
                    box = [x, y, x, y]
                else:
                    box[0] = min(box[0], x)
                    box[1] = min(box[1], y)
                    box[2] = max(box[2], x)
                    box[3] = max(box[3], y)
    return diff, box


def main():
    run = sys.argv[1]
    iterations = sorted(int(n[:-4]) for n in os.listdir(os.path.join(run, "new"))
                        if n.endswith(".bmp"))
    artefacts = 0
    in_fade = 0
    same = 0
    missing = 0
    for it in iterations:
        newp = os.path.join(run, "new", "%d.bmp" % it)
        oldp = os.path.join(run, "old", "%d.bmp" % it)
        if not os.path.exists(oldp):
            missing += 1
            print("MISSING the old screen of the iteration %d" % it)
            continue
        frames, fades = read_trace(os.path.join(run, "log", "new_%d.log" % it))
        inside = inside_a_fade(frames, fades)
        new = read_screen(newp)
        old = read_screen(oldp)
        if new is None or old is None:
            missing += 1
            print("MISSING a screen of the iteration %d" % it)
            continue
        diff, box = compare(new, old)
        if diff is None:
            print("FAIL the iteration %d: the screens are of different sizes" % it)
            artefacts += 1
            continue
        if diff == 0:
            same += 1
            continue
        if inside:
            in_fade += 1
            continue
        artefacts += 1
        print("ARTEFACT the iteration %d (frame %d): %d different pixels, the box %s" %
              (it, frames, diff, box))
    print("the iterations   : %d" % len(iterations))
    print("the same screens : %d" % same)
    print("inside a fade    : %d" % in_fade)
    print("the artefacts    : %d" % artefacts)
    print("the missing      : %d" % missing)
    print("PROBLEMS: %d" % (artefacts + missing))
    print("ALL PASSED" if artefacts == 0 and missing == 0 else "FAILED")


if __name__ == "__main__":
    main()
