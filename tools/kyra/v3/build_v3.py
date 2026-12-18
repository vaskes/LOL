#!/usr/bin/env python3
"""build_v3.py — M003/T3: the rebuild of all 296 movies in the v3 catalogs.

Inputs (read only):
  run/CENSUS-V3-PLAN.json    the v3 plan (T2);
  run/audio-v3/<M>.wav       the v3 audio (T3 bake);
  game/graphics/png/WSA/<M>/frame_NNN.png  the pack frames (the same source
                            the v1/v2 videos used);
  game/graphics/wsa/<M>.json the v1 metadata (the json base);
  run/audio-v2/MANIFEST.json the v2 parameters for the passthrough members.

Outputs:
  run/movies-v3/<M>.mp4   H.264 CRF16 preset slow, yuv420p, native res
                          padded to even, AAC 192k 44.1k mono;
                          length = max(video, audio);
  run/json-v3/<M>.json    the v1 base + the v3 fields;
  export/neural-v3/<M>/{clip.mp4, audio_16k.wav, frames/};
  run/BUILD-V3.tsv.

Video, cinematic members: the op6 display sequence of the simulated window on
the 16 ms tick grid — every display is repeated delay/16 times and the whole
sequence is encoded at a constant 62.5 fps (1000/16), the grid the chain clock
itself runs on (delays are tick multiples, so the grid is exact; the last
display is held until the window closes). The synthetic frame0 at window start
(initAnimStruct, script_tim.cpp:789/1258) is part of the plan (T2).

Video, passthrough members (ambient/none): exactly the v2 build parameters
(unique frames at the v2 delay_ms, tpad clone for the audio tail) — the v2
behaviour, rebuilt into the v3 catalogs; the mp4 of an unchanged member comes
out byte-identical (checked in T4 on a sample).

Usage: python3 tools/kyra/v3/build_v3.py [--member NAME.WSA] [--jobs N]
"""
import argparse
import csv
import glob
import json
import os
import shutil
import struct
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.environ.get("LOLROOT", "/home/vaskes/loltest/LOL.new")
PNG = os.path.join(ROOT, "game", "graphics", "png", "WSA")
WSA_DIR = os.path.join(ROOT, "game", "graphics", "wsa")
RUN = os.path.join(ROOT, "run")
MOVIES = os.path.join(RUN, "movies-v3")
JSON_V3 = os.path.join(RUN, "json-v3")
AUDIO_V3 = os.path.join(RUN, "audio-v3")
EXPORT = os.path.join(ROOT, "export", "neural-v3")
GRID = 16  # ms, the tick


def frame_size(path):
    with open(path, "rb") as h:
        head = h.read(24)
    return struct.unpack(">II", head[16:24])


def build_member(member, plan, manifest, jobs_note=""):
    e = plan[member]
    row = manifest.get(member)
    if row is None:
        return {"member": member, "status": "FAIL_NO_MANIFEST"}
    jp = os.path.join(WSA_DIR, member + ".json")
    with open(jp) as h:
        meta = json.load(h)

    files = sorted(glob.glob(os.path.join(PNG, member, "frame_*.png")))
    if not files:
        return {"member": member, "status": "FAIL_NO_FRAMES"}
    n_png = len(files)
    sizes = {frame_size(p) for p in files}
    if len(sizes) != 1:
        return {"member": member, "status": "FAIL_SIZE_MIX", "detail": str(sorted(sizes))}
    fw, fh = sizes.pop()
    pw, ph = fw + (fw % 2), fh + (fh % 2)

    clip_ms = row["clip_ms"]
    video_ms = row["video_ms"]
    vf_base = "format=rgba,pad=%d:%d:0:0:color=black@0.0,format=yuv420p" % (pw, ph)

    tmp = None
    if e["v3_class"] == "cinematic":
        displays = e.get("_displays")  # filled by the caller from the plan json
        if displays is None:
            return {"member": member, "status": "FAIL_NO_DISPLAYS"}
        idx = [int(os.path.basename(p)[6:-4]) for p in files]
        if idx != list(range(idx[0], idx[0] + len(idx))):
            return {"member": member, "status": "FAIL_FRAME_GAP"}
        # (1) black hold before the first drawn frame: the window is open but
        #     no frame is drawn yet (the first op6/ext12 fires later). The game
        #     shows the previous scene there; a standalone clip has none —
        #     black, documented (the window length stays exact).
        if displays and displays[0]["t_ms"] > 0:
            displays = ([{"t_ms": 0, "frame": -1, "dur_ms": displays[0]["t_ms"],
                          "evidence": "black hold: window open, no frame drawn yet"}]
                        + displays)
        # (2) engine bounds (WSAMovie_v1::displayFrame, wsamovie.cpp:154-157):
        #     a frame >= _numFrames is skipped — the previous frame stays on
        #     screen. Fold an out-of-range display into the previous one; with
        #     nothing before it, hold black instead.
        fixed, oob = [], 0
        for d in displays:
            f = d["frame"]
            if f == -1:
                fixed.append(d)  # black-hold marker
                continue
            if f >= n_png or f < -1:
                oob += 1
                if fixed:
                    prev = dict(fixed[-1])
                    prev["dur_ms"] += d["dur_ms"]
                    fixed[-1] = prev
                else:
                    fixed.append({"t_ms": d["t_ms"], "frame": -1, "dur_ms": d["dur_ms"],
                                  "evidence": "black hold: frame %d out of range" % f})
                continue
            fixed.append(d)
        displays = fixed
        # expand the display sequence on the 16 ms grid
        tmp = tempfile.mkdtemp(prefix="v3build_")
        seq = 0
        black = None
        for d in displays:
            if d["dur_ms"] % GRID or d["dur_ms"] <= 0:
                shutil.rmtree(tmp, ignore_errors=True)
                return {"member": member, "status": "FAIL_GRID",
                        "detail": "display %r not on the 16 ms grid" % d}
            if d["frame"] == -1:
                if black is None:
                    black = os.path.join(tmp, "black.png")
                    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "lavfi",
                                    "-i", "color=c=black:s=%dx%d:d=0.041" % (fw, fh),
                                    "-frames:v", "1", black],
                                   capture_output=True, text=True)
                    if not os.path.exists(black):
                        shutil.rmtree(tmp, ignore_errors=True)
                        return {"member": member, "status": "FAIL_BLACK_PNG"}
                src = black
            else:
                if not (0 <= d["frame"] < n_png):
                    shutil.rmtree(tmp, ignore_errors=True)
                    return {"member": member, "status": "FAIL_FRAME_RANGE",
                            "detail": "frame %d >= %d png" % (d["frame"], n_png)}
                src = files[d["frame"]]
            for _ in range(d["dur_ms"] // GRID):
                os.symlink(src, os.path.join(tmp, "frame_%05d.png" % seq))
                seq += 1
        video_grid_ms = seq * GRID
        if video_grid_ms != video_ms:
            detail = "grid %d != window %d" % (video_grid_ms, video_ms)
            shutil.rmtree(tmp, ignore_errors=True)
            return {"member": member, "status": "FAIL_GRID_LEN", "detail": detail}
        in_pat = os.path.join(tmp, "frame_%05d.png")
        in_args = ["-framerate", "%.6f" % (1000.0 / GRID), "-start_number", "0", "-i", in_pat]
        fps = 1000.0 / GRID
        k_clone = 0
        if clip_ms > video_ms:
            k_clone = -(-(clip_ms - video_ms) // GRID)
    else:
        delay_ms = row["delay_ms"]
        fps = 1000.0 / delay_ms
        idx = [int(os.path.basename(p)[6:-4]) for p in files]
        if idx != list(range(idx[0], idx[0] + len(idx))):
            return {"member": member, "status": "FAIL_FRAME_GAP"}
        in_args = ["-framerate", "%.6f" % fps, "-start_number", str(idx[0]),
                   "-i", os.path.join(PNG, member, "frame_%03d.png")]
        k_clone = 0
        if clip_ms > video_ms:
            k_clone = -(-(clip_ms - video_ms) // delay_ms)

    vf = vf_base
    if k_clone > 0:
        vf += ",tpad=stop_mode=clone:stop_duration=%.3f" % (k_clone * (GRID if e["v3_class"] == "cinematic" else row["delay_ms"]) / 1000.0)

    out = os.path.join(MOVIES, member + ".mp4")
    cmd = (["ffmpeg", "-y", "-v", "error"] + in_args +
           ["-i", os.path.join(AUDIO_V3, member + ".wav"),
            "-vf", vf,
            "-c:v", "libx264", "-crf", "16", "-preset", "slow",
            "-pix_fmt", "yuv420p",
            "-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-ac", "1",
            "-t", "%.3f" % (clip_ms / 1000.0),
            "-movflags", "+faststart", out])
    r = subprocess.run(cmd, capture_output=True, text=True)
    if tmp:
        shutil.rmtree(tmp, ignore_errors=True)
    if r.returncode != 0:
        return {"member": member, "status": "FAIL_FFMPEG",
                "detail": (r.stderr.strip().splitlines() or ["?"])[-1][:200]}

    # ---- json-v3
    v3 = dict(meta)
    v3["v3_class"] = e["v3_class"]
    v3["audio_v3"] = "run/audio-v3/%s.wav" % member
    v3["clip_ms_v3"] = clip_ms
    v3["video_ms_v3"] = video_ms
    v3["n_sounds_v3"] = row["n_sounds"]
    v3["volume_scaled_v3"] = row.get("volume_scaled", 0)
    if e["v3_class"] == "cinematic":
        v3["tim_v3"] = e["tim"]
        v3["window_v3"] = {"chain": e["window_chain"], "instr": e["window_instr"],
                           "slot": e["slot"], "start_ms": e["window_start_ms"],
                           "dur_ms": e["window_dur_ms"], "end_kind": e["end_kind"]}
        v3["displays_v3"] = len(e.get("_displays") or [])
        v3["grid_ms"] = GRID
        v3["events_v3"] = e.get("_events")
    else:
        v3["delay_ms_v2"] = row["delay_ms"]
        v3["video_ms_v2"] = video_ms
        v3["category_v2"] = e["v2_category"]
    with open(os.path.join(JSON_V3, member + ".json"), "w") as h:
        json.dump(v3, h, indent=1)

    # ---- export
    dst = os.path.join(EXPORT, member)
    os.makedirs(os.path.join(dst, "frames"), exist_ok=True)
    shutil.copy2(out, os.path.join(dst, "clip.mp4"))
    for f in files:
        shutil.copy2(f, os.path.join(dst, "frames", os.path.basename(f)))
    subprocess.run(["ffmpeg", "-y", "-v", "error",
                    "-i", os.path.join(AUDIO_V3, member + ".wav"),
                    "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le",
                    os.path.join(dst, "audio_16k.wav")],
                   capture_output=True, text=True)

    # ---- validation
    probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries",
                            "stream=codec_type,codec_name,width,height:format=duration",
                            "-of", "json", out], capture_output=True, text=True)
    try:
        info = json.loads(probe.stdout)
    except ValueError:
        return {"member": member, "status": "FAIL_PROBE"}
    streams = info.get("streams", [])
    v = next((s for s in streams if s.get("codec_type") == "video"), None)
    a = next((s for s in streams if s.get("codec_type") == "audio"), None)
    dur = float(info.get("format", {}).get("duration", 0))
    problems = []
    if not v or v.get("codec_name") != "h264":
        problems.append("no h264")
    if not a:
        problems.append("no audio")
    if v and (v.get("width") != pw or v.get("height") != ph):
        problems.append("size %sx%s != %sx%s" % (v.get("width"), v.get("height"), pw, ph))
    if dur <= 0 or abs(dur * 1000 - clip_ms) > (1000.0 / fps + 40):
        problems.append("duration %.0f != expected %d" % (dur * 1000, clip_ms))
    return {"member": member, "status": "OK" if not problems else "FAIL_VALIDATE",
            "detail": ";".join(problems), "v3_class": e["v3_class"],
            "frames_png": n_png, "size": "%dx%d" % (pw, ph), "fps": round(fps, 3),
            "video_ms": video_ms, "clip_ms": clip_ms, "duration_ms": int(dur * 1000),
            "silent": row["silent"], "n_sounds": row["n_sounds"],
            "bytes": os.path.getsize(out)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--member", default=None)
    ap.add_argument("--jobs", type=int, default=8)
    args = ap.parse_args()
    for d in (MOVIES, JSON_V3, EXPORT):
        os.makedirs(d, exist_ok=True)

    plan = json.load(open(os.path.join(RUN, "CENSUS-V3-PLAN.json")))
    manifest = json.load(open(os.path.join(AUDIO_V3, "MANIFEST-V3.json")))
    # the plan json carries displays/events under _displays/_events when the
    # T2 emitter stored them; census_v3.py writes them as displays/events
    for m, e in plan.items():
        e["_displays"] = e.get("displays") or e.get("_displays")
        e["_events"] = e.get("events") or e.get("_events")

    members = [args.member] if args.member else sorted(manifest.keys())
    results = []
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        futures = [pool.submit(build_member, m, plan, manifest) for m in members]
        for fut in futures:
            r = fut.result()
            results.append(r)
            print("%-18s %s %s %s" % (r["member"], r["status"], r.get("v3_class", ""),
                                      r.get("detail", "")), flush=True)

    fields = ["member", "status", "detail", "v3_class", "frames_png", "size", "fps",
              "video_ms", "clip_ms", "duration_ms", "silent", "n_sounds", "bytes"]
    with open(os.path.join(RUN, "BUILD-V3.tsv"), "w", newline="") as h:
        w = csv.DictWriter(h, fieldnames=fields, delimiter="\t", extrasaction="ignore")
        w.writeheader()
        w.writerows(results)

    ok = sum(1 for r in results if r["status"] == "OK")
    fail = [r for r in results if r["status"] != "OK"]
    total = sum(r.get("clip_ms", 0) for r in results if r["status"] == "OK")
    print("built and validated: %d / %d   failed: %d   sum clip_ms: %d"
          % (ok, len(results), len(fail), total))
    for r in fail:
        print("FAIL:", r["member"], r["status"], r.get("detail", ""))


if __name__ == "__main__":
    main()
