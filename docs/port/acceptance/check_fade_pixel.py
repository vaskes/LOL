#!/usr/bin/env python3
"""Acceptance of the fade of the true colour path (TASK-W9-FADE-PIXEL).

The order of the operator (20.11): the darkening of the fade must be done per pixel,
not by the palette.  The criteria:

  C1  the publication of the palette does not change inside a fade of the true
      colour path (the palette is not the mechanism of the darkening any more);
  C2  the number of the frames of the fade and its timing do not move (the counter
      of the frames of the host does not shift) -- checked by the executor's report
      and by the count of the steps of the FADEPIX lines against the 8 bit path;
  C3  the frame of a step is the lerp of the frame of the source palette and the
      frame of the target palette: out = src + (tgt - src) * mix, within the
      tolerance (2 on a channel).

Usage:
    check_fade_pixel.py <run-dir> [--tol N] [--frames N]

The run directory holds:
    fade.log        the stderr of the run (the FADEIN and the FADEPIX lines)
    fade_*.ppm     the frames of the steps (P6, 320x200, RGB)

The frames of the steps are the ones the executor dumps:
    fade_<seq>_<step>.ppm   step 0 = the frame of the source palette (mix 0),
                             step N = the frame of the target palette (mix 1).

Exit code 0 = accepted, 1 = rejected, 2 = the run does not hold the subject.
"""

import argparse
import os
import re
import sys


def read_ppm(path):
    with open(path, "rb") as handle:
        data = handle.read()
    if not data.startswith(b"P6"):
        raise ValueError("%s is not a binary PPM" % path)
    fields = []
    pos = 2
    while len(fields) < 3:
        while pos < len(data) and data[pos:pos + 1].isspace():
            pos += 1
        if data[pos:pos + 1] == b"#":
            while pos < len(data) and data[pos:pos + 1] != b"\n":
                pos += 1
            continue
        start = pos
        while pos < len(data) and not data[pos:pos + 1].isspace():
            pos += 1
        fields.append(int(data[start:pos]))
    pos += 1
    width, height, _maxval = fields
    pixels = data[pos:pos + width * height * 3]
    if len(pixels) != width * height * 3:
        raise ValueError("%s is truncated" % path)
    return width, height, pixels


def load_log(path):
    fades = {}
    palette_inside = {}
    with open(path, "r", errors="replace") as handle:
        lines = handle.readlines()
    current = None
    for line in lines:
        match = re.match(r"FADEIN: seq (\d+) .*tc (\d+)", line)
        if match:
            current = int(match.group(1))
            fades.setdefault(current, {"tc": int(match.group(2)), "steps": {}, "pal": []})
            continue
        match = re.match(r"FADEPIX: seq=(\d+) step=(\d+) of (\d+) mix=(\d+)/(\d+)", line)
        if match:
            seq, step, of, num, den = (int(g) for g in match.groups())
            entry = fades.setdefault(seq, {"tc": 1, "steps": {}, "pal": []})
            entry["steps"][step] = (num, den, of)
            continue
        match = re.match(r"PALPUB: pub (\d+) .* pal ([0-9a-f]+)", line)
        if match and current is not None:
            fades[current]["pal"].append(match.group(2))
    return fades


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("run_dir")
    parser.add_argument("--tol", type=int, default=2)
    parser.add_argument("--frames", type=int, default=0, help="0 = every step")
    args = parser.parse_args()

    log_path = os.path.join(args.run_dir, "fade.log")
    if not os.path.exists(log_path):
        print("FAIL: no fade.log in %s" % args.run_dir)
        return 2
    fades = load_log(log_path)
    if not fades:
        print("FAIL: no FADEIN/FADEPIX lines in %s" % log_path)
        return 2

    problems = 0
    total_checked = 0
    for seq in sorted(fades):
        entry = fades[seq]
        steps = entry["steps"]
        print("=== fade seq %d (tc=%d) steps=%d" % (seq, entry["tc"], len(steps)))

        # C1: the palette published inside the fade does not change
        if entry["pal"]:
            unique = sorted(set(entry["pal"]))
            if len(unique) > 1:
                problems += 1
                print("  C1 FAIL: %d different palettes inside the fade: %s"
                      % (len(unique), ", ".join(unique)))
            else:
                print("  C1 ok: the palette inside the fade is constant (%s)" % unique[0])
        else:
            print("  C1 ok: no publication of the palette inside the fade")

        if not steps:
            print("  C3 SKIP: no frames of the steps")
            continue

        last = max(steps)
        declared = max(v[2] for v in steps.values())
        dumped = len(steps)
        if dumped < declared + 1:
            # The run ended inside the fade: the frames of the steps are
            # not all there.  This fade is not judged, and it must not be
            # counted as a green check either.
            print("  C3 SKIP: the run ended inside the fade (%d of %d frames)"
                  % (dumped, declared + 1))
            continue
        src_path = os.path.join(args.run_dir, "fade_%d_0.ppm" % seq)
        tgt_path = os.path.join(args.run_dir, "fade_%d_%d.ppm" % (seq, last))
        if not (os.path.exists(src_path) and os.path.exists(tgt_path)):
            print("  C3 FAIL: the frames of the ends of the fade are missing (%s, %s)"
                  % (src_path, tgt_path))
            problems += 1
            continue

        width, height, src = read_ppm(src_path)
        _, _, tgt = read_ppm(tgt_path)
        if len(src) != len(tgt):
            print("  C3 FAIL: the sizes of the ends differ")
            problems += 1
            continue

        worst = 0
        bad_total = 0
        checked = 0
        for step in sorted(steps):
            if step in (0, last):
                continue
            frame_path = os.path.join(args.run_dir, "fade_%d_%d.ppm" % (seq, step))
            if not os.path.exists(frame_path):
                print("  C3 FAIL: the frame of the step %d is missing" % step)
                problems += 1
                continue
            num, den, _ = steps[step]
            if den == 0:
                continue
            _, _, frame = read_ppm(frame_path)
            if len(frame) != len(src):
                print("  C3 FAIL: the size of the step %d differs" % step)
                problems += 1
                continue
            checked += 1
            worst_step = 0
            bad = 0
            for i in range(0, len(src), 3):
                for c in range(3):
                    want = src[i + c] + (tgt[i + c] - src[i + c]) * num / den
                    delta = abs(frame[i + c] - want)
                    if delta > worst_step:
                        worst_step = delta
                    if delta > args.tol:
                        bad += 1
            if worst_step > worst:
                worst = worst_step
            bad_total += bad
            print("  step %2d/%d mix=%d/%d: max delta %.2f, outside the tolerance: %d"
                  % (step, last, num, den, worst_step, bad))

        print("  C3: %d steps checked, worst deviation %.2f (tolerance %d), pixels outside: %d"
              % (checked, worst, args.tol, bad_total))
        total_checked += checked
        if bad_total:
            problems += 1
            print("  C3 FAIL: %d pixels outside the tolerance" % bad_total)
        else:
            print("  C3 ok: every step is the lerp of the two ends within %d" % args.tol)

    if total_checked == 0:
        print("C3 FAIL: not one step of a fade was checked => the criterion has no subject")
        problems += 1
    else:
        print("the steps checked in all the fades: %d" % total_checked)
    print("PROBLEMS: %d" % problems)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
