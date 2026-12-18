#!/usr/bin/env python3
"""build_movies_v2.py -- T4: the rebuild of all 296 movies in the v2
catalogs.

Inputs (read only): the frames of the pack (game/graphics/png/WSA),
the audio of T3 (run/audio-v2/<MEMBER>.wav, the length of the clip),
the delay of the v1 video (run/segments-T2.json), the trace of T1
(run/AUDIO-V2-TRACE.json), the repair of T2 (run/METADATA-V2-REPAIR
.json), the v1 jsons (game/graphics/wsa/*.WSA.json).

Outputs (never touching run/movies, run/export, the v1 jsons):
  run/json-v2/<MEMBER>.json   the v2 metadata: the v1 base + the
                              repaired top level (the 41 members: 1
                              tick, duration = frames * 16) + the
                              sounds of T3 with their start_ms and
                              evidence;
  run/movies-v2/<MEMBER>.mp4  H.264 CRF 16 preset slow, yuv420p, the
                              native resolution padded to even (not
                              stretched), AAC 192k 44.1 kHz mono; the
                              length of the clip = max(video, audio)
                              with the supplement (the last frame is
                              cloned, -shortest is not used);
  export/neural-v2/<MEMBER>/  clip.mp4 (the copy), audio_16k.wav
                              (16 kHz mono s16le, the derivative for
                              the speech models; the master of
                              run/audio-v2 stays 44.1 kHz), frames/
                              (the copies of the png of the pack);
  run/BUILD-V2.tsv            one row per member + the summary.

The silent members (252) get a silent audio track of the length of
their clip and the flag silent=1 in the tsv (the decision of the
ticket T4: either without a track or with a silent one -- the silent
track keeps one uniform pipeline for T5).

Usage: python3 tools/kyra/build_movies_v2.py [--member NAME] [--jobs N]
"""

import argparse
import csv
import glob
import json
import os
import shutil
import struct
import subprocess
from concurrent.futures import ThreadPoolExecutor

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
PNG = os.path.join(ROOT, "game/graphics/png/WSA")
WSA_DIR = os.path.join(ROOT, "game/graphics/wsa")
RUN_DIR = os.path.join(ROOT, "run")
MOVIES = os.path.join(RUN_DIR, "movies-v2")
JSON_V2 = os.path.join(RUN_DIR, "json-v2")
AUDIO_V2 = os.path.join(RUN_DIR, "audio-v2")
EXPORT = os.path.join(ROOT, "export/neural-v2")


def frame_size(path):
    with open(path, "rb") as handle:
        head = handle.read(24)
    return struct.unpack(">II", head[16:24])


def build_member(member, manifest, segments, repair, jobs_note=""):
    row = manifest.get(member)
    if row is None:
        return {"member": member, "status": "FAIL_NO_MANIFEST"}
    jp = os.path.join(WSA_DIR, member + ".json")
    with open(jp) as handle:
        meta = json.load(handle)

    files = sorted(glob.glob(os.path.join(PNG, member, "frame_*.png")))
    if not files:
        return {"member": member, "status": "FAIL_NO_FRAMES"}
    idx = [int(os.path.basename(p)[6:-4]) for p in files]
    if idx != list(range(idx[0], idx[0] + len(idx))):
        return {"member": member, "status": "FAIL_FRAME_GAP"}
    sizes = {frame_size(p) for p in files}
    if len(sizes) != 1:
        return {"member": member, "status": "FAIL_SIZE_MIX",
                "detail": str(sorted(sizes))}
    fw, fh = sizes.pop()
    pw = fw + (fw % 2)
    ph = fh + (fh % 2)

    delay_ms = row["delay_ms"]
    fps = 1000.0 / delay_ms
    video_ms = row["video_ms"]
    clip_ms = row["clip_ms"]
    # the supplement of the length: the last frame is cloned.  tpad
    # quantizes the clone to whole frames, so the stop is rounded up to
    # whole frames: the clip may end up shorter than one frame of the
    # supplement (documented; the v1 assembler had the same behaviour --
    # PUMP4 in the v1 build: 800 ms for an expected 735 ms).
    k_clone = 0
    if clip_ms > video_ms:
        k_clone = -(-(clip_ms - video_ms) // delay_ms)  # ceil division

    # ---- the json-v2 (the v1 base + the repair + the sounds of T3)
    v2 = dict(meta)
    if member in repair:
        v2["frame_delay_ticks"] = repair[member]
        v2["duration_ms"] = row["video_ms"]
        v2["delay_source"] = ("the repair: 0 ticks of the script -> 1 tick "
                              "(wsa_metadata.py:431-433; runtime 16 ms/frame: "
                              "animator_tim.cpp:215,224 + lol.cpp:1666)")
    v2["delay_ms_v2"] = delay_ms
    v2["video_ms_v2"] = video_ms
    v2["clip_ms_v2"] = clip_ms
    v2["category_v2"] = row["category"]
    v2["silent_v2"] = row["silent"]
    v2["audio_v2"] = "run/audio-v2/%s.wav" % member
    v2["sounds_v2"] = row["sounds"]
    with open(os.path.join(JSON_V2, member + ".json"), "w") as handle:
        json.dump(v2, handle, indent=1)

    # ---- the mp4
    out = os.path.join(MOVIES, member + ".mp4")
    vf = "format=rgba,pad=%d:%d:0:0:color=black@0.0,format=yuv420p" % (pw, ph)
    if k_clone > 0:
        vf += ",tpad=stop_mode=clone:stop_duration=%.3f" % (k_clone * delay_ms / 1000.0)
    cmd = ["ffmpeg", "-y", "-v", "error",
           "-framerate", "%.6f" % fps, "-start_number", str(idx[0]),
           "-i", os.path.join(PNG, member, "frame_%03d.png"),
           "-i", os.path.join(AUDIO_V2, member + ".wav"),
           "-vf", vf,
           "-c:v", "libx264", "-crf", "16", "-preset", "slow",
           "-pix_fmt", "yuv420p",
           "-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-ac", "1",
           "-t", "%.3f" % (clip_ms / 1000.0),
           "-movflags", "+faststart",
           out]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        return {"member": member, "status": "FAIL_FFMPEG",
                "detail": (r.stderr.strip().splitlines() or ["?"])[-1][:200]}

    # ---- the export of the neural pipeline
    dst = os.path.join(EXPORT, member)
    os.makedirs(os.path.join(dst, "frames"), exist_ok=True)
    shutil.copy2(out, os.path.join(dst, "clip.mp4"))
    for f in files:
        shutil.copy2(f, os.path.join(dst, "frames", os.path.basename(f)))
    subprocess.run(["ffmpeg", "-y", "-v", "error",
                    "-i", os.path.join(AUDIO_V2, member + ".wav"),
                    "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le",
                    os.path.join(dst, "audio_16k.wav")],
                   capture_output=True, text=True)

    # ---- the validation
    probe = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries",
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
    if dur <= 0 or abs(dur * 1000 - clip_ms) > max(0.10 * max(clip_ms, 1), delay_ms):
        # the tolerance: 10 % or one frame of the member, whichever is
        # larger (the tpad clone is quantized to whole frames)
        problems.append("duration %.0f != expected %d" % (dur * 1000, clip_ms))
    return {"member": member, "status": "OK" if not problems else "FAIL_VALIDATE",
            "detail": ";".join(problems), "frames": len(files),
            "size": "%dx%d" % (pw, ph), "fps": round(fps, 3),
            "delay_ms": delay_ms, "video_ms": video_ms, "clip_ms": clip_ms,
            "duration_ms": int(dur * 1000), "silent": row["silent"],
            "n_sounds": row["n_sounds"], "bytes": os.path.getsize(out)}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--member", default=None)
    parser.add_argument("--jobs", type=int, default=8)
    args = parser.parse_args()
    for d in (MOVIES, JSON_V2, EXPORT):
        os.makedirs(d, exist_ok=True)

    manifest = json.load(open(os.path.join(AUDIO_V2, "MANIFEST.json")))
    segments = json.load(open(os.path.join(RUN_DIR, "segments-T2.json")))
    repair = {row["member"]: row["frame_delay_ticks_v2"]
              for row in json.load(open(os.path.join(RUN_DIR, "METADATA-V2-REPAIR.json")))["members"]
              if row.get("frame_delay_ticks_v2")}

    members = [args.member] if args.member else sorted(manifest.keys())
    results = []
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        futures = [pool.submit(build_member, m, manifest, segments, repair)
                   for m in members]
        for i, fut in enumerate(futures):
            r = fut.result()
            results.append(r)
            print("%-18s %s %s" % (r["member"], r["status"], r.get("detail", "")),
                  flush=True)

    fields = ["member", "status", "detail", "frames", "size", "fps", "delay_ms",
              "video_ms", "clip_ms", "duration_ms", "silent", "n_sounds", "bytes"]
    with open(os.path.join(RUN_DIR, "BUILD-V2.tsv"), "w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields, delimiter="\t",
                                extrasaction="ignore")
        writer.writeheader()
        writer.writerows(results)

    ok = sum(1 for r in results if r["status"] == "OK")
    fail = [r for r in results if r["status"] != "OK"]
    total = sum(r.get("clip_ms", 0) for r in results if r["status"] == "OK")
    print("built and validated: %d / %d   failed: %d   sum clip_ms: %d"
          % (ok, len(results), len(fail), total))
    for r in fail:
        print("FAIL:", r["member"], r["status"], r.get("detail", ""))


if __name__ == "__main__":
    main()