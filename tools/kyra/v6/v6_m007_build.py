#!/usr/bin/env python3
"""M007 in a clean standalone build: build the x4 clips AND the WSA metadata.

The standalone build no longer pulls the prebuilt clips from Gitea.  This tool
takes the generated build tree and the engine-truth work directory:

  <root>/game/graphics/png/WSA/<member>.WSA/frame_*.png   factor-1 frames
  <root>/AssetsImproved/WSA/<member>.WSA/frame_*.png      factor-4 frames
  <root>/game/graphics/wsa/<member>.WSA.json              pack metadata (input:
                                                           pacing of v6)
  <root>/game/audio/wav/...                               source audio (mix)
  <work>/CLASS-V6.tsv                                     v6_classify.py
  <work>/json-v6/inventory-v6.json                        v6_inventory.py

The tool writes:

  <assets>/movies-v6-x4/<member>.mp4                       296 H.264 High 4:4:4
                                                           yuv444p CRF 10 +
                                                           AAC 192k 44.1k mono
  <root>/game/graphics/wsa/<member>.WSA.json               updated to the clip:
                                                           frames/duration/px
                                                           and the actual v6
                                                           events; the original
                                                           pack metadata is
                                                           kept under "source"
  <work>/audio-v6/<member>.wav                             v6 44100 mono masters
  <work>/MANIFEST-V6.tsv                                   v6 pacing manifest
  <work>/MANIFEST-V6-X4.tsv                                M007 clip manifest

The x4 render contract (premultiply over black, yuv444p CRF 10, 62.5 fps) is
the tested one from tools/kyra/v6/v6_x4.py; no v6 movie is rendered.
"""

import argparse
import csv
import glob
import hashlib
import json
import math
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import v6_build as B
import v6_x4 as X4


def sha256_file(path):
    return X4.frame_sha(path)


def video_frames(path):
    """The video frames of the mp4 from the container header (nb_frames)."""
    r = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0",
                        "-show_entries", "stream=nb_frames",
                        "-of", "default=nw=1:nk=1", path],
                       capture_output=True, text=True)
    try:
        return int(r.stdout.strip().splitlines()[0])
    except (ValueError, IndexError):
        return None


def load_old_meta(meta_dir, member):
    p = os.path.join(meta_dir, member + ".WSA.json")
    if not os.path.exists(p):
        return {}
    d = json.load(open(p))
    if d.get("meta_format") == "m007-x4-clip/1" and isinstance(d.get("source"), dict):
        return d["source"]
    return d


def load_pacing_meta(meta_dir, member):
    """The v6 pacing fields always come from the pack metadata.  A rerun on an
    already-updated metadata file reads the original document kept in
    "source"; the first build reads the pack metadata as it is."""
    p = os.path.join(meta_dir, member + ".WSA.json")
    d = {}
    if os.path.exists(p):
        d = json.load(open(p))
        if d.get("meta_format") == "m007-x4-clip/1" and isinstance(d.get("source"), dict):
            d = d["source"]
    fdt = d.get("frame_delay_ticks")
    return {
        "frames": int(d.get("frames") or 0),
        "frame_delay_ticks": int(fdt) if fdt is not None else None,
        "tick_ms": int(d.get("tick_ms") or B.GRID),
        "duration_ms": int(d.get("duration_ms") or 0),
        "width": int(d.get("width") or 0),
        "height": int(d.get("height") or 0),
        "delay_source": d.get("delay_source"),
    }


def clip_sounds(events):
    out = []
    for e in events:
        out.append({
            "t_ms": e.get("t_ms"),
            "kind": e.get("kind"),
            "name": e.get("name"),
            "file": e.get("wav"),
            "duration_ms": e.get("dur_ms"),
            "volume": e.get("volume"),
            "shared": e.get("shared"),
        })
    return out


def write_clip_meta(meta_dir, member, old, clip_ms, video_ms, frame_display_ms,
                    native_ms, note, events, movie_rel, n_bytes, clip_sha,
                    probe, frames):
    pw, ph = int(probe[3]), int(probe[4])
    doc = {
        "meta_format": "m007-x4-clip/1",
        "member": member + ".WSA",
        "frames": frames,
        "width": pw,
        "height": ph,
        "folder": "AssetsImproved/WSA/%s.WSA" % member,
        "tick_ms": B.GRID,
        "frame_delay_ticks": 1,
        "frame_delay_ms": B.GRID,
        "duration_ms": clip_ms,
        "video_duration_ms": frames * B.GRID,
        "video_ms": video_ms,
        "clip_ms": clip_ms,
        "fps": 1000.0 / B.GRID,
        "source_frames": old.get("frames"),
        "source_width": old.get("width"),
        "source_height": old.get("height"),
        "source_frame_delay_ms": frame_display_ms,
        "pacing": note,
        "delay_source": "the M007 x4 clip (v6 engine truth)",
        "scenes": [],
        "sounds": clip_sounds(events),
        "clip": {
            "file": movie_rel,
            "bytes": n_bytes,
            "sha256": clip_sha,
            "frames": frames,
            "fps": 1000.0 / B.GRID,
            "video_codec": probe[0],
            "video_profile": "High 4:4:4 Predictive",
            "pix_fmt": "yuv444p",
            "audio_codec": probe[1],
            "audio_sample_rate": B.SR,
            "audio_channels": B.CH,
            "audio_bit_rate": 192000,
            "probe_dur_ms": int(round(probe[2] * 1000.0)),
            "probe_px": "%dx%d" % (pw, ph),
            "video_duration_ms": frames * B.GRID,
            "video_ms": video_ms,
            "clip_ms": clip_ms,
            "frame_display_ms": frame_display_ms,
            "native_anim_ms": native_ms,
            "pacing": note,
        },
        "source": old,
    }
    path = os.path.join(meta_dir, member + ".WSA.json")
    tmp = path + ".tmp"
    with open(tmp, "w") as h:
        json.dump(doc, h, indent=1, sort_keys=True)
        h.write("\n")
    os.replace(tmp, path)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=os.getcwd(),
                    help="the clean build tree (has game/ and AssetsImproved/)")
    ap.add_argument("--work", default=None,
                    help="the v6 work directory (CLASS-V6.tsv and json-v6/inventory-v6.json)")
    ap.add_argument("--assets", default=None,
                    help="the AssetsImproved directory (default root/AssetsImproved)")
    ap.add_argument("--x1-root", default=None,
                    help="the factor-1 WSA pack root (default root/game/graphics/png/WSA)")
    ap.add_argument("--meta-dir", default=None,
                    help="the WSA metadata directory (default root/game/graphics/wsa)")
    ap.add_argument("--only", default=None, help="one member (sample/determinism)")
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args(argv)
    root = os.path.abspath(args.root)
    work = os.path.abspath(args.work or os.path.join(root, "run"))
    assets = os.path.abspath(args.assets or os.path.join(root, "AssetsImproved"))
    x1_root = os.path.abspath(args.x1_root or os.path.join(root, "game/graphics/png/WSA"))
    meta_dir = os.path.abspath(args.meta_dir or os.path.join(root, "game/graphics/wsa"))
    x4_root = os.path.join(assets, "WSA")
    mov_dir = os.path.join(assets, "movies-v6-x4")
    audio_dir = os.path.join(work, "audio-v6")
    os.makedirs(mov_dir, exist_ok=True)
    os.makedirs(audio_dir, exist_ok=True)

    inv = json.load(open(os.path.join(work, "json-v6/inventory-v6.json")))
    events_by = inv["members"]
    windows = inv.get("windows", {})
    types = {}
    with open(os.path.join(work, "CLASS-V6.tsv")) as f:
        f.readline()
        for line in f:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 2:
                m = p[0][:-4] if p[0].upper().endswith(".WSA") else p[0]
                types[m] = p[1]
    members = sorted(types)
    full = not args.only and not args.limit
    if args.only:
        members = [args.only]
    elif args.limit:
        members = members[:args.limit]

    wavroot = os.path.join(root, "game/audio/wav")
    manifest6 = []
    manifest = []
    t0 = time.time()
    missing_audio = []
    missing_events = []
    rate_exceptions = []
    pack_bad = []
    ok = 0
    total_bytes = 0
    total_x1 = total_x4 = 0

    for member in members:
        type_ = types.get(member, "?")
        events = events_by.get(member + ".WSA", [])
        window_ms = windows.get(member + ".WSA", 0)
        p_ok, n1, n4, px1, px4, issues, ncommon = X4.verify_pack_member(
            root, member, x1_root, x4_root)
        total_x1 += n1; total_x4 += n4
        files = sorted(glob.glob(os.path.join(x4_root, member + ".WSA",
                                              "frame_*.png")))
        meta = load_pacing_meta(meta_dir, member)
        video_ms, clip_ms, fdt_ms, note, audio_end, nat = B.pacing(
            member, type_, window_ms, events, meta, len(files))

        # ---- the audio master (44100 mono s16le), identical to v6
        awav = os.path.join(audio_dir, member + ".wav")
        mix, placed = B.mix_audio(events, clip_ms, wavroot, rate_exceptions,
                                  missing_events)
        B.write_wav_s16mono(awav, mix)

        # ---- the v6 manifest row (no v6 movie is rendered)
        fw, fh = B.frame_size(os.path.join(x1_root, member + ".WSA",
                                           "frame_000.png")) \
            if os.path.isfile(os.path.join(x1_root, member + ".WSA", "frame_000.png")) \
            else (0, 0)
        px6 = "%dx%d" % (fw + fw % 2, fh + fh % 2) if fw else ""
        rec6 = {"member": member, "type": type_, "status": "OK",
                "video_ms": video_ms, "clip_ms": clip_ms,
                "frame_display_ms": fdt_ms, "n_frames": len(files),
                "n_events": len(events), "n_placed": placed,
                "native_anim_ms": nat, "audio_end_ms": audio_end,
                "px": px6, "probe_dur_ms": "", "pacing": note}
        rec = {"member": member, "type": type_, "status": "OK",
               "video_ms": video_ms, "clip_ms": clip_ms,
               "frame_display_ms": fdt_ms, "n_frames": n4,
               "px_x1": px1, "px_x4": px4, "pack": "OK" if p_ok else "BAD"}
        if not p_ok:
            rec["status"] = "FAIL_PACK"
            rec["detail"] = ";".join(issues)
            pack_bad.append(member)
            manifest.append(rec)
            manifest6.append(rec6)
            continue

        disp = B.display_list(len(files), fdt_ms, video_ms, clip_ms)
        mp4 = os.path.join(mov_dir, member + ".mp4")
        size, err = X4.render_member_x4(files, disp, awav, clip_ms, mp4)
        if err or not size:
            rec["status"] = "FAIL_FFMPEG"
            rec["detail"] = str(err)
            manifest.append(rec)
            manifest6.append(rec6)
            continue
        rec["px"] = "%dx%d" % size
        rec["bytes"] = os.path.getsize(mp4)
        total_bytes += rec["bytes"]
        pr = B.ffprobe_ok(mp4)
        if not pr or pr[0] != "h264" or pr[1] != "aac" or not pr[2] or pr[2] <= 0:
            rec["status"] = "FAIL_PROBE"
            rec["probe"] = str(pr)
            manifest.append(rec)
            manifest6.append(rec6)
            continue
        rec["probe_dur_ms"] = int(round(pr[2] * 1000))
        rec["probe_px"] = "%dx%d" % (pr[3], pr[4])
        probe_dur = rec["probe_dur_ms"]
        rec6["probe_dur_ms"] = probe_dur
        # the probe duration must be the clip duration (16 ms grid tolerance)
        if abs(probe_dur - clip_ms) > 16:
            rec["status"] = "FAIL_DURATION"
            rec["detail"] = "probe %s vs clip %s" % (probe_dur, clip_ms)
            manifest.append(rec)
            manifest6.append(rec6)
            continue
        # px_x4 == 4 * px_x1; the probe px == the padded x4 px
        w1 = int(px1.split("x")[0]); h1 = int(px1.split("x")[1])
        px4_expect = "%dx%d" % (4 * w1 + (4 * w1) % 2, 4 * h1 + (4 * h1) % 2)
        if px4 != "%dx%d" % (4 * w1, 4 * h1) or rec["probe_px"] != px4_expect:
            rec["status"] = "FAIL_PX"
            rec["detail"] = "probe %s x4 %s x1 %s" % (rec["probe_px"], px4, px1)
            manifest.append(rec)
            manifest6.append(rec6)
            continue
        frames = video_frames(mp4)
        if frames is None:
            frames = clip_ms // B.GRID
        rec["frames"] = frames
        rec["sha256"] = sha256_file(mp4)
        # the updated WSA metadata, matched to the generated clip
        old = load_old_meta(meta_dir, member)
        write_clip_meta(meta_dir, member, old, clip_ms, video_ms, fdt_ms, nat,
                        note, events, "AssetsImproved/movies-v6-x4/%s.mp4" % member,
                        rec["bytes"], rec["sha256"], pr, frames)
        rec["status"] = "OK"
        ok += 1
        manifest.append(rec)
        manifest6.append(rec6)
        print("  %-14s %-18s clip=%5d ms frames=%4d px=%s bytes=%d" %
              (member, type_, clip_ms, frames, rec["probe_px"], rec["bytes"]),
              flush=True)

    # ---- the manifests
    cols6 = ["member", "type", "status", "video_ms", "clip_ms", "frame_display_ms",
             "n_frames", "n_events", "n_placed", "native_anim_ms", "audio_end_ms",
             "px", "probe_dur_ms", "pacing"]
    with open(os.path.join(work, "MANIFEST-V6.tsv"), "w") as f:
        f.write("\t".join(cols6) + "\n")
        for r in manifest6:
            f.write("\t".join(str(r.get(c, "")) for c in cols6) + "\n")
    cols = ["member", "type", "status", "video_ms", "clip_ms", "frame_display_ms",
            "n_frames", "px_x1", "px_x4", "probe_dur_ms", "probe_px", "frames",
            "bytes", "sha256", "pack", "detail"]
    with open(os.path.join(work, "MANIFEST-V6-X4.tsv"), "w") as f:
        f.write("\t".join(cols) + "\n")
        for r in manifest:
            f.write("\t".join(str(r.get(c, "")) for c in cols) + "\n")

    fits = [r for r in manifest if r["status"] == "OK"]
    bad = [r for r in manifest if r["status"] != "OK"]
    sum_clip = sum(int(r.get("clip_ms", 0)) for r in manifest if r["status"] == "OK")
    print("M007 built %d/%d OK; FAIL %d; frames x1=%d x4=%d; sum clip=%d ms; "
          "bytes=%d; pack_bad=%d; missing_audio=%d; missing_events=%d; %.1fs" %
          (len(fits), len(manifest), len(bad), total_x1, total_x4,
           sum_clip, total_bytes, len(pack_bad), len(missing_audio),
           len(missing_events), time.time() - t0))
    for r in bad[:20]:
        print("  FAIL", r["member"], r["status"], r.get("detail", ""), flush=True)
    if full and (len(fits) != len(members) or bad):
        return 1
    if args.only and bad:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
