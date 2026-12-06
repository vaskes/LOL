#!/usr/bin/env python3
"""The gate of the wave: the new path against the old path of the same build.

The new port draws the frames of the PNG pack on a 32 bit surface, the old
port drew them on 8 bits.  Outside a fade the two paths must show the same
picture, pixel by pixel.  Inside a fade they must differ: the fade of the
true colour path is a dissolve of the pixels, the fade of 1994 is a ramp of
the palette, and the operator has ordered the first one.

This script is the arbiter's own.  It reads the screens with the reader of
the BMP of check_w9_frames (the rows of a BMP are from the bottom up, they
are turned over there) and it reads the trace of the runs itself.  It does
not use the tools of the executor.

The rules:

  1. FRESHNESS: the screen of every scene must be there.
  2. THE SUBJECT: the screens of the scenes must be different from each
     other; the two paths must present the same number of frames at the same
     iteration and the same fades in the same frames.  A criterion that has
     no subject is red, not green.
  3. THE ZERO: outside a fade the two paths must be the same picture.
  4. THE FADE: inside a fade the two paths must differ.
  5. THE CONTROL: the screen moved by one pixel to the right must differ
     from the screen itself; if that control is zero, the zeros of the
     comparison mean nothing.

The usage: check_w9_wave.py <the run dir>
The run dir holds scenes.tsv (the tag and the iteration of every scene),
new/<tag>.bmp, old/<tag>.bmp and log/<path>_<tag>.log (the trace of the run).
It may also hold corpus.tsv (the tag and the screen of the corpus of 18.11
of that scene): where the corpus has a moment, the new path must be the same
picture as that moment.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_w9_integration import read_screen  # noqa: E402  (the reader of the arbiter)


def read_trace(path):
    """The trace of a run: the number of the pictures and the fades.

    The host writes a line "present: t=...ms frames=N" for every picture it
    shows, a line "FADEIN: seq=S screen=X target=Y" for every fade the game
    asks for and a line "FADEPIX: seq=S step=K of=M" for every step of a
    fade, in the order they happen.

    The FADEPIX lines are the dump of the fade of the TRUE COLOUR path (the
    commit of the per pixel fade): the fade of 1994 is a ramp of the palette
    and it has no per pixel dump, so the old path has the FADEIN lines
    without the FADEPIX ones.  The window of a fade (the range of the
    pictures between its first step and its last one) is therefore known for
    the true colour path only, and it is the true colour path that decides
    whether a scene is inside a fade.
    """
    frames = 0
    fades = {}
    for line in open(path, errors="replace"):
        if line.startswith("present:"):
            frames += 1
        elif line.startswith("FADEIN:"):
            m = re.search(r"seq (\d+) screen (\w+) target (\w+)", line)
            if m:
                fades[int(m.group(1))] = {
                    "screen": m.group(2), "target": m.group(3),
                    "first": None, "last": None, "steps": 0}
        elif line.startswith("FADEPIX:"):
            m = re.search(r"seq=(\d+) step=(\d+) of\s*=?\s*(\d+)", line)
            if not m:
                continue
            seq = int(m.group(1))
            if seq in fades:
                if fades[seq]["first"] is None:
                    fades[seq]["first"] = frames + 1
                fades[seq]["last"] = frames + 1
                fades[seq]["steps"] += 1
    return frames, fades


def fade_signature(fades):
    """The fades of a run as a text, to compare the two paths.

    The signature is the sequence of the fades the game asks for and the
    palettes they go from and to: both paths must ask for the same fades.
    """
    parts = []
    for seq in sorted(fades):
        f = fades[seq]
        parts.append("%d:%s->%s" % (seq, f["screen"], f["target"]))
    return " ".join(parts)


def fade_windows(fades):
    """The windows of the fades as a text (the true colour path only)."""
    parts = []
    for seq in sorted(fades):
        f = fades[seq]
        if f["first"] is None:
            parts.append("%d:none" % seq)
        else:
            parts.append("%d:%d-%d/%d" % (seq, f["first"], f["last"], f["steps"]))
    return " ".join(parts)


def compare(new, old):
    """The different pixels of the two screens and the control of the shift."""
    nw, nh, nrows = new
    ow, oh, orows = old
    if (nw, nh) != (ow, oh):
        return None, None, None
    diff = 0
    shift = 0
    distinct = set()
    for y in range(nh):
        nrow = nrows[y]
        orow = orows[y]
        for x in range(nw):
            j = x * 3
            a = (nrow[j], nrow[j + 1], nrow[j + 2])
            b = (orow[j], orow[j + 1], orow[j + 2])
            distinct.add(a)
            if a != b:
                diff += 1
            if x + 1 < nw:
                j2 = j + 3
                if a != (orow[j2], orow[j2 + 1], orow[j2 + 2]):
                    shift += 1
    return diff, shift, len(distinct)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    run_dir = sys.argv[1]
    scenes_file = os.path.join(run_dir, "scenes.tsv")
    if not os.path.exists(scenes_file):
        print("FAIL there is no %s: the run dir %s is not a run of the gate" % (
            scenes_file, run_dir))
        print("PROBLEMS: 1")
        return 1
    scenes = []
    for line in open(scenes_file):
        line = line.strip()
        if not line:
            continue
        tag, it = line.split(":")
        scenes.append((tag, int(it)))

    problems = 0
    total_pixels = 0
    total_diff = 0
    total_shift = 0
    hashes = {}

    print("=== the gate of the wave: the new path against the old path")
    print("%-11s %-8s %-6s %-6s %-9s %-9s %s" % (
        "scene", "iter", "frames", "pixels", "diff", "control", "the fade"))
    for tag, it in scenes:
        new_bmp = os.path.join(run_dir, "new", "%s.bmp" % tag)
        old_bmp = os.path.join(run_dir, "old", "%s.bmp" % tag)
        new_log = os.path.join(run_dir, "log", "new_%s.log" % tag)
        old_log = os.path.join(run_dir, "log", "old_%s.log" % tag)
        bad = False
        for path in (new_bmp, old_bmp, new_log, old_log):
            if not os.path.exists(path):
                print("  FAIL %s: %s is missing: the run did not write it" % (tag, path))
                problems += 1
                bad = True
        if bad:
            continue

        new_frames, new_fades = read_trace(new_log)
        old_frames, old_fades = read_trace(old_log)

        # the subject: the same number of pictures and the same fades
        if new_frames != old_frames:
            print("  FAIL %s: the new path shows %d pictures at the iteration %d, "
                  "the old one %d" % (tag, new_frames, it, old_frames))
            problems += 1
        if fade_signature(new_fades) != fade_signature(old_fades):
            print("  FAIL %s: the two paths do not ask for the same fades" % tag)
            print("       new: %s" % fade_signature(new_fades))
            print("       old: %s" % fade_signature(old_fades))
            problems += 1

        # the scene is inside a fade or not (the true colour path decides)
        inside = [s for s in sorted(new_fades)
                  if new_fades[s]["first"] is not None
                  and new_fades[s]["first"] <= new_frames <= new_fades[s]["last"]]

        new = read_screen(new_bmp)
        old = read_screen(old_bmp)
        if new is None or old is None:
            print("  FAIL %s: a screen cannot be read" % tag)
            problems += 1
            continue
        diff, shift, distinct = compare(new, old)
        if diff is None:
            print("  FAIL %s: the screens are of different sizes" % tag)
            problems += 1
            continue
        nw, nh, _ = new
        total_pixels += nw * nh
        total_diff += diff
        total_shift += shift
        where = ("in the fade %s" % ",".join(str(s) for s in inside)) if inside else "outside"
        print("%-11s %-8d %-6d %-6d %-9d %-9d %s" % (
            tag, it, new_frames, nw * nh, diff, shift, where))

        if inside:
            # the fade: the two mechanisms must differ
            if diff == 0:
                print("  FAIL %s: the scene is inside the fade %s, but the two paths "
                      "are the same picture: the fade does not happen" % (
                          tag, ",".join(str(s) for s in inside)))
                problems += 1
        else:
            # the zero: outside a fade the two paths must be the same
            if diff:
                print("  FAIL %s: %d different pixels outside a fade" % (tag, diff))
                problems += 1
        if shift == 0:
            print("  FAIL %s: the control of the shift is zero: the comparison "
                  "cannot see a difference" % tag)
            problems += 1
        if distinct < 8:
            print("  FAIL %s: the screen has only %d distinct colours: it is not "
                  "a picture of the game" % (tag, distinct))
            problems += 1

    # the subject of the whole gate: the screens must be different from each other
    seen = {}
    for tag, it in scenes:
        new_bmp = os.path.join(run_dir, "new", "%s.bmp" % tag)
        if not os.path.exists(new_bmp):
            continue
        data = open(new_bmp, "rb").read()
        key = (len(data), data)
        if key in seen:
            print("  FAIL %s: the screen is the same picture as the screen of %s: "
                  "the scenes are not different subjects" % (tag, seen[key]))
            problems += 1
        else:
            seen[key] = tag

    # the corpus of 18.11: where it has a moment, the new path must be the
    # same picture as that moment
    corpus_file = os.path.join(run_dir, "corpus.tsv")
    corpus_checked = 0
    corpus_missing = 0
    if os.path.exists(corpus_file):
        print("=== the corpus of 18.11")
        for line in open(corpus_file):
            line = line.strip()
            if not line:
                continue
            tag, path = line.split(":", 1)
            new_bmp = os.path.join(run_dir, "new", "%s.bmp" % tag)
            if not os.path.exists(path) or not os.path.exists(new_bmp):
                print("  %-11s no oracle: %s is not here" % (tag, path))
                corpus_missing += 1
                continue
            corpus = read_screen(path)
            new = read_screen(new_bmp)
            if corpus is None or new is None:
                print("  FAIL %s: the screen of the corpus cannot be read" % tag)
                problems += 1
                continue
            diff, shift, distinct = compare(new, corpus)
            if diff is None:
                print("  FAIL %s: the screen of the corpus is of another size" % tag)
                problems += 1
                continue
            same_bytes = (open(path, "rb").read() == open(new_bmp, "rb").read())
            print("  %-11s the corpus %s: %d different pixels%s" % (
                tag, os.path.basename(path), diff,
                " (the same bytes)" if same_bytes else ""))
            corpus_checked += 1
            if diff:
                print("  FAIL %s: the new path is not the picture of the corpus" % tag)
                problems += 1

    print("=== the gate of the wave")
    print("the scenes      : %d" % len(scenes))
    print("the pixels      : %d" % total_pixels)
    print("the differences : %d" % total_diff)
    print("the control     : %d differing pixels" % total_shift)
    print("the corpus      : %d checked, %d without an oracle" % (
        corpus_checked, corpus_missing))
    print("PROBLEMS: %d" % problems)
    if problems:
        print("FAILED")
        return 1
    print("ALL PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
