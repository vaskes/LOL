#!/usr/bin/env python3
"""The gate of the wave, the side of the executor: the new path against the
old path of the SAME build, scene by scene.

The arbiter has her own gate (docs/port/acceptance/accept_wave.sh and
check_w9_wave.py).  This script is the executor's own: it runs the two paths
of the same binary and measures the screens, so that the numbers of the
report come from the tools of the executor and not only from the arbiter's.

THE TWO PATHS OF THE SAME BUILD:
  new = the run WITH the pack of the PNGs (LOL_PACK_MANIFEST is set for that
        run only);
  old = the same run WITHOUT the pack (the 8 bit path of 1994).

THE VARIABLE OF THE PACK IS NEVER INHERITED.  The old path is started with
the variable removed from its environment ("env -u LOL_PACK_MANIFEST"): if
the variable is exported in the shell that starts the gate, the old path
would load the pack as well, the two paths would be the same picture and the
gate would read the fade as "it does not happen" (a false red).  The two
paths are started with their own environment, so the gate is the same in
every shell.

THE RULES OF THE CHECK:
  1. FRESHNESS: the screen of every scene is removed before the run.  A
     screen that the run did not write is MISSING, never green.
  2. THE SUBJECT: the two paths must present the same number of pictures at
     the same iteration, and the fades must be the same.
  3. THE ZERO: outside a fade the two paths must be the same picture, pixel
     by pixel.
  4. THE FADE: inside a fade the two paths MUST differ: the fade of the
     true colour path is a dissolve of the pixels, the fade of 1994 is a
     ramp of the palette, and the operator has ordered the first one.
  5. THE CONTROL: the screen moved by one pixel to the right must differ
     from the screen itself; if the control is zero, the zeros of the
     comparison mean nothing.
  6. THE CORPUS: where the corpus of 18.11 has a moment, the new path is
     compared with it.  The corpus is a reference, not a gate: the corpus
     was taken with the lamp and the old path after the lamp differs.

THE SCENES ARE ITERATIONS.  The game does not draw while it waits for the
player: the counter of the frames stands still and the counter of the
iterations goes on.  A frame limit is therefore a number of pictures and not
a moment of the game, and it moves with every change of the timing of the
engine.  The iteration is the moment of the game.

Usage:
    python3 tools/graphics/gate_wave_paths.py --tree /workspace/lol \
        --scene title:200 --scene chargen:15000 --scene fade:25350 \
        --corpus chargen:/path/to/chargen.bmp \
        --out /workspace/lol/work/gate
"""

import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys

from PIL import Image
import numpy as np

# the lines of the trace of a run
RE_PRESENT = re.compile(r"^present:")
RE_FADEIN = re.compile(r"^FADEIN: seq (\d+) screen (\w+) target (\w+)")
RE_FADEPIX = re.compile(r"^FADEPIX: seq=(\d+) step=(\d+) of\s*=?\s*(\d+)")


def read_screen(path):
    """The screen of a run as an array of RGB (the rows of a BMP are from the
    bottom up; the reader of the image turns them over)."""
    return np.array(Image.open(path).convert("RGB"))


def compare(new, old):
    """The different pixels of the two screens, the control of the shift and
    the number of the distinct colours of the new screen.

    The control is the new pixel against the old pixel one to the right:
    the screens must not be equal when the picture is moved, or the zeros of
    the comparison would mean nothing.
    """
    if new.shape != old.shape:
        return None
    diff = int((new.astype(int) != old.astype(int)).any(axis=2).sum())
    shifted_new = new[:, :-1]
    shifted_old = old[:, 1:]
    shift = int((shifted_new.astype(int) != shifted_old.astype(int)).any(axis=2).sum())
    distinct = len(np.unique(new.reshape(-1, 3), axis=0))
    return diff, shift, distinct


def read_trace(path):
    """The trace of a run: the number of the pictures and the windows of the
    fades (the range of the pictures between the first step of a fade and
    its last one).

    The FADEPIX lines are the dump of the fade of the TRUE COLOUR path; the
    fade of 1994 is a ramp of the palette and it has no per pixel dump, so
    the old path has the FADEIN lines without the FADEPIX ones.  The window
    of a fade is therefore known for the true colour path only, and the
    true colour path is the one that decides whether a scene is inside a
    fade.
    """
    frames = 0
    fades = {}
    for line in open(path, errors="replace"):
        if RE_PRESENT.match(line):
            frames += 1
        elif line.startswith("FADEIN:"):
            m = RE_FADEIN.search(line)
            if m:
                fades[int(m.group(1))] = {"screen": m.group(2),
                                          "target": m.group(3),
                                          "first": None, "last": None,
                                          "steps": 0}
        elif line.startswith("FADEPIX:"):
            m = RE_FADEPIX.search(line)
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
    """The fades of a run as a text, to compare the two paths: the sequence
    of the fades the game asks for and the palettes they go from and to.
    Both paths must ask for the same fades."""
    return " ".join("%d:%s->%s" % (s, fades[s]["screen"], fades[s]["target"])
                    for s in sorted(fades))


def fade_windows(fades):
    """The windows of the fades as a text: the range of the pictures between
    the first step of a fade and its last one.  Only the true colour path
    has them (the fade of 1994 is a ramp of the palette and it has no per
    pixel dump)."""
    parts = []
    for s in sorted(fades):
        if fades[s]["first"] is None:
            parts.append("%d:none" % s)
        else:
            parts.append("%d:%d-%d/%d" % (s, fades[s]["first"],
                                           fades[s]["last"], fades[s]["steps"]))
    return " ".join(parts)


def run_one(tree, path, tag, iteration, frames_limit, manifest, input_script,
            out_dir, timeout):
    """The run of one path of one scene.  The screen is removed before the
    run (the freshness rule) and the variable of the pack is set for the new
    path only."""
    shot = os.path.join(out_dir, path, "%s.bmp" % tag)
    log = os.path.join(out_dir, "log", "%s_%s.log" % (path, tag))
    os.makedirs(os.path.dirname(shot), exist_ok=True)
    os.makedirs(os.path.dirname(log), exist_ok=True)
    if os.path.exists(shot):
        os.remove(shot)
    args = [os.path.join(tree, "build/bin/lolcore"),
            "--path=%s" % tree, "--lang=en", "--virtual-clock",
            "--input=%s" % input_script, "--trace-input",
            "--quit-iterations=%d" % iteration,
            "--screenshot-iteration=%d" % iteration,
            "--screenshot=%s" % shot]
    if frames_limit:
        args.append("--quit-frames=%d" % frames_limit)
    env = dict(os.environ)
    # the variable of the pack is never inherited: the old path is the 8 bit
    # path of 1994, whatever the shell that starts the gate has exported.
    env.pop("LOL_PACK_MANIFEST", None)
    if path == "new" and manifest:
        env["LOL_PACK_MANIFEST"] = manifest
    env["LOL_FADE_DUMP"] = "0"
    raw = log + ".raw"
    with open(raw, "wb") as handle:
        proc = subprocess.run(args, cwd=tree, env=env, stdout=handle,
                              stderr=subprocess.STDOUT, timeout=timeout)
    # THE LOG IS FILTERED: the trace of the input is on (the counter of the
    # pictures and the trace of the fades are only written when it is on),
    # but the log of a run keeps only the lines of the gate, so that it stays
    # small (the raw trace of a full level is a megabyte per run).
    keep = []
    with open(raw, errors="replace") as handle:
        for line in handle:
            if (RE_PRESENT.match(line) or line.startswith("FADEIN:")
                    or line.startswith("FADEPIX:")):
                keep.append(line)
    with open(log, "w") as handle:
        handle.writelines(keep)
    os.remove(raw)
    fresh = os.path.exists(shot)
    pictures = 0
    for line in keep:
        if RE_PRESENT.match(line):
            pictures += 1
    return {"rc": proc.returncode, "fresh": fresh, "shot": shot, "log": log,
            "pictures": pictures}


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="the gate of the wave: the new path against the old path "
                    "of the same build")
    parser.add_argument("--tree", default="/workspace/lol",
                        help="the tree of the port")
    parser.add_argument("--manifest", default=None,
                        help="the manifest of the pack of the PNGs "
                             "(the default: the one of the tree)")
    parser.add_argument("--input", default=None,
                        help="the script of the playthrough "
                             "(the default: docs/port/playthrough/level1.txt)")
    parser.add_argument("--scene", action="append", default=[],
                        help="a scene: the tag and the iteration "
                             "(the tag:the iteration), or the tag, the "
                             "iteration and the limit of the frames")
    parser.add_argument("--corpus", action="append", default=[],
                        help="a moment of the corpus of 18.11: the tag and "
                             "the screen")
    parser.add_argument("--out", required=True, help="the directory of the run")
    parser.add_argument("--timeout", type=int, default=3600,
                        help="the timeout of a run, in seconds")
    parser.add_argument("--max-parallel", type=int, default=12,
                        help="the number of the runs at the same time")
    args = parser.parse_args(argv)

    tree = os.path.abspath(args.tree)
    manifest = args.manifest or os.path.join(
        tree, "game/graphics/png/manifest.tsv")
    input_script = args.input or os.path.join(
        tree, "docs/port/playthrough/level1.txt")
    out_dir = os.path.abspath(args.out)
    if os.path.isdir(out_dir):
        shutil.rmtree(out_dir)
    for sub in ("new", "old", "log"):
        os.makedirs(os.path.join(out_dir, sub), exist_ok=True)

    scenes = []
    for spec in args.scene:
        parts = spec.split(":")
        tag = parts[0]
        iteration = int(parts[1])
        frames_limit = int(parts[2]) if len(parts) > 2 else 0
        scenes.append((tag, iteration, frames_limit))

    # THE RUNS GO IN PARALLEL, but no more than --max-parallel at the time.
    jobs = []
    for tag, iteration, frames_limit in scenes:
        for path in ("old", "new"):
            jobs.append((path, tag, iteration, frames_limit))
    results = {}
    with concurrent.futures.ThreadPoolExecutor(
            max_workers=args.max_parallel) as pool:
        futures = {}
        for path, tag, iteration, frames_limit in jobs:
            future = pool.submit(run_one, tree, path, tag, iteration,
                                 frames_limit, manifest, input_script,
                                 out_dir, args.timeout)
            futures[future] = (path, tag)
        for future in concurrent.futures.as_completed(futures):
            path, tag = futures[future]
            results[(path, tag)] = future.result()
            print("  ran %s/%s" % (path, tag), flush=True)

    problems = 0
    total_pixels = 0
    total_diff = 0
    total_shift = 0

    print("=== the gate of the wave: the new path against the old path "
          "(the executor's own tool)")
    print("%-11s %-8s %-6s %-6s %-9s %-9s %-9s %s" % (
        "scene", "iter", "frames", "pixels", "diff", "control", "distinct",
        "the fade"))
    for tag, iteration, frames_limit in scenes:
        new = results.get(("new", tag))
        old = results.get(("old", tag))
        if new is None or old is None:
            print("  FAIL %s: the run did not happen" % tag)
            problems += 1
            continue
        for path, res in (("new", new), ("old", old)):
            if not res["fresh"]:
                print("  FAIL %s: the screen of the %s path is missing: the "
                      "run did not write it (rc=%s)" % (tag, path, res["rc"]))
                problems += 1
        if not (new["fresh"] and old["fresh"]):
            continue

        new_frames, new_fades = read_trace(new["log"])
        old_frames, old_fades = read_trace(old["log"])
        if new_frames != old_frames:
            print("  FAIL %s: the new path shows %d pictures, the old one %d"
                  % (tag, new_frames, old_frames))
            problems += 1
        if fade_signature(new_fades) != fade_signature(old_fades):
            print("  FAIL %s: the two paths do not have the same fades" % tag)
            print("       new: %s" % fade_signature(new_fades))
            print("       old: %s" % fade_signature(old_fades))
            problems += 1

        # THE LIMIT OF THE FRAMES: a scene that asks for a limit of the
        # frames must reach it.  A run that stops before the limit shows the
        # LAST picture of the level, not the moment of the scene: the screen
        # is there, but it is the wrong picture, and it must not pass as the
        # moment of the scene.
        if frames_limit and new_frames < frames_limit:
            print("  FAIL %s: the limit of the frames (%d) was not reached: "
                  "the run showed %d pictures and stopped at the limit of the "
                  "iterations: the screen is the last picture of the level, "
                  "not the moment of the scene"
                  % (tag, frames_limit, new_frames))
            problems += 1

        inside = [s for s in sorted(new_fades)
                  if new_fades[s]["first"] is not None
                  and new_fades[s]["first"] <= new_frames <= new_fades[s]["last"]]

        new_img = read_screen(new["shot"])
        old_img = read_screen(old["shot"])
        result = compare(new_img, old_img)
        if result is None:
            print("  FAIL %s: the screens are of different sizes" % tag)
            problems += 1
            continue
        diff, shift, distinct = result
        total_pixels += new_img.shape[0] * new_img.shape[1]
        total_diff += diff
        total_shift += shift
        where = ("in the fade %s" % ",".join(str(s) for s in inside)) if inside \
            else "outside"
        print("%-11s %-8d %-6d %-6d %-9d %-9d %-9d %s" % (
            tag, iteration, new_frames, new_img.shape[0] * new_img.shape[1],
            diff, shift, distinct, where))
        print("            the fades of the new path: %s" %
              fade_windows(new_fades))

        if inside:
            # THE FADE: the two mechanisms of the fade must differ.
            if diff == 0:
                print("  FAIL %s: the scene is inside the fade %s, but the two "
                      "paths are the same picture: the fade does not happen"
                      % (tag, ",".join(str(s) for s in inside)))
                problems += 1
        else:
            # THE ZERO: outside a fade the two paths must be the same.
            if diff:
                print("  FAIL %s: %d different pixels outside a fade"
                      % (tag, diff))
                problems += 1
        # THE CONTROL: the zeros of the comparison mean nothing without it.
        if shift == 0:
            print("  FAIL %s: the control of the shift is zero: the "
                  "comparison cannot see a difference" % tag)
            problems += 1
        if distinct < 8:
            print("  FAIL %s: the screen has only %d distinct colours: it is "
                  "not a picture of the game" % (tag, distinct))
            problems += 1

    # the subject of the whole gate: the screens must differ from each other
    seen = {}
    for tag, iteration, frames_limit in scenes:
        shot = os.path.join(out_dir, "new", "%s.bmp" % tag)
        if not os.path.exists(shot):
            continue
        data = open(shot, "rb").read()
        key = (len(data), data)
        if key in seen:
            print("  FAIL %s: the screen is the same picture as the screen of "
                  "%s: the scenes are not different subjects"
                  % (tag, seen[key]))
            problems += 1
        else:
            seen[key] = tag

    # THE CORPUS of 18.11: a reference, not a gate.
    corpus_checked = 0
    print("=== the corpus of 18.11 (a reference)")
    for spec in args.corpus:
        tag, path = spec.split(":", 1)
        shot = os.path.join(out_dir, "new", "%s.bmp" % tag)
        if not os.path.exists(path) or not os.path.exists(shot):
            print("  %-11s no oracle: %s is not here" % (tag, path))
            continue
        result = compare(read_screen(shot), read_screen(path))
        if result is None:
            print("  FAIL %s: the screen of the corpus is of another size"
                  % tag)
            problems += 1
            continue
        diff = result[0]
        same_bytes = open(path, "rb").read() == open(shot, "rb").read()
        print("  %-11s the corpus %s: %d different pixels%s" % (
            tag, os.path.basename(path), diff,
            " (the same bytes)" if same_bytes else ""))
        corpus_checked += 1

    print("=== the gate of the wave (the executor's own tool)")
    print("the scenes      : %d" % len(scenes))
    print("the pixels      : %d" % total_pixels)
    print("the differences : %d" % total_diff)
    print("the control     : %d differing pixels" % total_shift)
    print("the corpus      : %d checked (a reference)" % corpus_checked)
    print("PROBLEMS: %d" % problems)
    if problems:
        print("FAILED")
        return 1
    print("ALL PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
