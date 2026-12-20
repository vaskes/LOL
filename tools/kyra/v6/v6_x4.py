#!/usr/bin/env python3
"""M007 T1 -- the x4-pack variant of the v6 clips.

Card: docs/port/board/cards/M007-THE-X4-PACK-VARIANT-OF-THE-V6-CLIPS.md.

Inputs (kit LOL.new, READ-ONLY):
  AssetsImproved/WSA/<member>.WSA/frame_NNN.png  the *4 upscaled pack frames
  game/graphics/png/WSA/<member>.WSA/frame_NNN.png     the factor-1 frames (header-only
                                                       check: x4 dims == 4 x x1 dims)
  run/audio-v6/<member>.wav                            the v6 44100 mono s16le masters
  run/CLASS-V6.tsv, run/json-v6/inventory-v6.json, run/MANIFEST-V6.tsv (the v6 pacing)
Outputs (NEW, never overwrite v6/v1..v5):
  run/movies-v6-x4/<member>.mp4  296 (H.264 CRF 16 slow yuv420p native 4x, AAC 192k
                                     44.1k mono, clip_ms identical to MANIFEST-V6)
  run/MANIFEST-V6-X4.tsv, run/LISTEN-V6-X4.tsv, run/M006-X4-SUMMARY.md
"""
import argparse
import csv
import glob
import hashlib
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import v6_build as B


def render_member_x4(files, disp, audio_wav, clip_ms, out_mp4):
    """M007 x4 render: same contract as v6_build.render_member, but the RGBA
    frames are premultiplied over black (format=rgba,premultiply=inplace=1)
    and encoded as H.264 High 4:4:4 Predictive (yuv444p, CRF 10) instead of
    yuv420p.  Two measured defects drove this:
      * the x4 upscaled pack carries non-black RGB under the transparent alpha
        (60/296 members sampled; BARRIER frame 18 27 196 hidden pixels; FOG
        green dominant) — dropping alpha exposed red/green squares;
      * yuv420p chroma subsampling smears the hard red/black pixel-art edges
        into 2x2 chroma blocks even at CRF 0 (BARRIER frame 25: yuv420p CRF0
        mean abs diff 2.829/255, 4 260 pixels >40; yuv444p CRF16 1.707 / 5;
        yuv444p CRF10 1.022 / 0; yuv444p CRF0 0.221 / 0).
    Returns (pw, ph, err)."""
    import os, shutil, subprocess, tempfile
    n_png = len(files)
    fw, fh = B.frame_size(files[0])
    pw, ph = fw + (fw % 2), fh + (fh % 2)
    tmp = tempfile.mkdtemp(prefix="m007x4_")
    try:
        seq = 0
        for (f, dur) in disp:
            src = files[f] if 0 <= f < n_png else files[0]
            for _ in range(max(1, int(round(dur / B.GRID)))):
                os.symlink(src, os.path.join(tmp, "frame_%05d.png" % seq))
                seq += 1
        if seq == 0:
            return None, None, "NO_FRAMES"
        vf = ("format=rgba,premultiply=inplace=1,pad=%d:%d:0:0:color=black@0.0,"
              "format=yuv444p" % (pw, ph))
        cmd = ["ffmpeg", "-y", "-v", "error",
               "-fflags", "+bitexact",
               "-framerate", "%.6f" % (1000.0 / B.GRID), "-start_number", "0",
               "-i", os.path.join(tmp, "frame_%05d.png"),
               "-i", audio_wav,
               "-vf", vf,
               "-c:v", "libx264", "-crf", "10", "-preset", "slow",
               "-profile:v", "high444", "-pix_fmt", "yuv444p", "-flags", "+bitexact",
               "-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-ac", "1",
               "-t", "%.3f" % (clip_ms / 1000.0),
               "-movflags", "+faststart",
               out_mp4]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode != 0:
            return (pw, ph), (r.stderr.strip().splitlines() or ["?"])[-1][:200]
        return (pw, ph), None
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def frame_sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def verify_pack_member(kit, member, x1_root, x4_root):
    """Return (ok, x1_count, x4_count, x1_px, x4_px, issues).  Checks every
    x4 file exists for every x1 frame and that x4 dims == 4 x x1 dims."""
    d1 = os.path.join(x1_root, member + ".WSA")
    d4 = os.path.join(x4_root, member + ".WSA")
    f1 = sorted(os.path.basename(p) for p in glob.glob(os.path.join(d1, "frame_*.png")))
    f4 = sorted(os.path.basename(p) for p in glob.glob(os.path.join(d4, "frame_*.png")))
    issues = []
    if not f1:
        issues.append("NO_X1_FRAMES")
    if not f4:
        issues.append("NO_X4_FRAMES")
    if f1 and f4 and f1 != f4:
        miss = sorted(set(f1) - set(f4))
        extra = sorted(set(f4) - set(f1))
        issues.append("X4_NAMES_DIFFER: missing=%d extra=%d" % (len(miss), len(extra)))
    if len(f1) != len(f4):
        issues.append("X4_COUNT=%d X1_COUNT=%d" % (len(f4), len(f1)))
    w1 = h1 = w4 = h4 = 0
    if f1:
        w1, h1 = B.frame_size(os.path.join(d1, f1[0]))
    if f4:
        w4, h4 = B.frame_size(os.path.join(d4, f4[0]))
    if w1 and h1 and w4 and h4 and (w4 != 4 * w1 or h4 != 4 * h1):
        issues.append("X4_DIM=%dx%d != 4*(%dx%d)" % (w4, h4, w1, h1))
    # full header check for every common frame
    bad = 0
    common = sorted(set(f1) & set(f4))
    for name in common:
        a = B.frame_size(os.path.join(d1, name))
        b = B.frame_size(os.path.join(d4, name))
        if b[0] != 4 * a[0] or b[1] != 4 * a[1]:
            bad += 1
    if bad:
        issues.append("X4_DIM_BAD_FRAMES=%d/%d" % (bad, len(common)))
    ok = not issues
    return ok, len(f1), len(f4), "%dx%d" % (w1, h1), "%dx%d" % (w4, h4), issues, len(common)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kit", default="/home/vaskes/loltest/LOL.new")
    ap.add_argument("--x1-root", default="/home/vaskes/loltest/LOL/game/graphics/png/WSA",
                    help="the factor-1 WSA pack root (read-only x4-dim check)")
    ap.add_argument("--x4-root", default="/home/vaskes/loltest/LOL/AssetsImproved/WSA",
                    help="the *4 upscaled WSA pack root (read-only frame source)")
    ap.add_argument("--only", default=None, help="build one member (sample/determinism)")
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args(argv)
    kit = args.kit
    run = os.path.join(kit, "run")
    MOV = os.path.join(run, "movies-v6-x4")
    os.makedirs(MOV, exist_ok=True)
    v6man_path = os.path.join(run, "MANIFEST-V6.tsv")
    if os.path.exists(os.path.join(run, "MANIFEST-V6-X4.tsv")) and not args.only:
        # the full run rewrites its own manifest; never touches v6
        pass

    inv = json.load(open(os.path.join(run, "json-v6/inventory-v6.json")))
    events_by = inv["members"]
    windows = inv.get("windows", {})
    types = {}
    with open(os.path.join(run, "CLASS-V6.tsv")) as f:
        f.readline()
        for line in f:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 2:
                m = p[0][:-4] if p[0].upper().endswith(".WSA") else p[0]
                types[m] = p[1]
    v6man = {}
    with open(v6man_path) as f:
        for r in csv.DictReader(f, delimiter="\t"):
            v6man[r["member"]] = r
    members = sorted(types)
    if args.only:
        members = [args.only]
    elif args.limit:
        members = members[:args.limit]

    manifest = []
    pack_issues = []
    total_frames_x1 = total_frames_x4 = 0
    total_bytes = 0
    rate_exceptions = []
    missing_audio = []
    duration_mismatch = []
    px_mismatch = []
    pack_bad = []
    ok = 0

    for member in members:
        p_ok, n1, n4, px1, px4, issues, ncommon = verify_pack_member(
            kit, member, args.x1_root, args.x4_root)
        total_frames_x1 += n1
        total_frames_x4 += n4
        if not p_ok:
            pack_issues.append((member, ";".join(issues)))
            pack_bad.append(member)
        rec = {"member": member, "type": types.get(member, "?"), "status": "OK",
               "n_frames": n4, "px_x1": px1, "px_x4": px4, "pack": "OK" if p_ok else "BAD"}
        if not p_ok:
            rec["status"] = "FAIL_PACK"
            rec["detail"] = ";".join(issues)
            manifest.append(rec)
            continue
        events = events_by.get(member + ".WSA", [])
        window_ms = windows.get(member + ".WSA", 0)
        files = sorted(glob.glob(os.path.join(args.x4_root, member + ".WSA",
                                              "frame_*.png")))
        meta = B.load_wsa_meta(os.path.join(kit, "game/graphics/wsa"), member)
        video_ms, clip_ms, fdt_ms, note, audio_end, nat = B.pacing(
            member, types.get(member, "?"), window_ms, events, meta, len(files))
        m6 = v6man.get(member, {})
        # the x4 variant must keep the v6 clip/video numbers; v6 is the contract
        v6_clip = int(m6["clip_ms"]) if m6.get("clip_ms") else clip_ms
        v6_video = int(m6["video_ms"]) if m6.get("video_ms") else video_ms
        v6_fdt = int(m6["frame_display_ms"]) if m6.get("frame_display_ms") else fdt_ms
        if m6 and int(m6.get("clip_ms", 0)) != clip_ms:
            duration_mismatch.append((member, "clip", clip_ms, m6.get("clip_ms")))
        rec["video_ms"] = v6_video
        rec["clip_ms"] = v6_clip
        rec["frame_display_ms"] = v6_fdt
        rec["pacing"] = note.replace("native animation window", "native animation window")
        disp = B.display_list(len(files), v6_fdt, v6_video, v6_clip)
        awav = os.path.join(run, "audio-v6", member + ".wav")
        if not os.path.exists(awav):
            missing_audio.append(member)
            rec["status"] = "FAIL_NO_AUDIO"
            rec["detail"] = "audio-v6 missing"
            manifest.append(rec)
            continue
        mp4 = os.path.join(MOV, member + ".mp4")
        size, err = render_member_x4(files, disp, awav, v6_clip, mp4)
        if err or not size:
            rec["status"] = "FAIL_FFMPEG"
            rec["detail"] = str(err)
            manifest.append(rec)
            continue
        rec["px"] = "%dx%d" % size
        rec["bytes"] = os.path.getsize(mp4)
        total_bytes += rec["bytes"]
        pr = B.ffprobe_ok(mp4)
        if not pr or pr[0] != "h264" or pr[1] != "aac" or not pr[2] or pr[2] <= 0:
            rec["status"] = "FAIL_PROBE"
            rec["probe"] = str(pr)
            manifest.append(rec)
            continue
        rec["probe_dur_ms"] = int(round(pr[2] * 1000))
        rec["probe_px"] = "%dx%d" % (pr[3], pr[4])
        # gate: px_x4 == 4 x px_x1 (of the WSA), probe px == padded px_x4
        fw = int(px4.split("x")[0]); fh = int(px4.split("x")[1])
        if rec["probe_px"] != "%dx%d" % (fw + fw % 2, fh + fh % 2):
            px_mismatch.append((member, rec["probe_px"], "%dx%d" % (fw + fw % 2, fh + fh % 2)))
        if abs(rec["probe_dur_ms"] - v6_clip) > 16:
            rec["status"] = "FAIL_DURATION"
            rec["detail"] = "probe %s vs clip %s" % (rec["probe_dur_ms"], v6_clip)
            manifest.append(rec)
            continue
        rec["sha256"] = frame_sha(mp4)
        if rec["status"] == "OK":
            ok += 1
        manifest.append(rec)

    # ---- the manifest / summary / LISTEN only on the full pass
    if not args.only:
        cols = ["member", "type", "status", "video_ms", "clip_ms", "frame_display_ms",
                "n_frames", "px_x1", "px_x4", "probe_dur_ms", "probe_px", "bytes",
                "sha256", "pack", "detail"]
        with open(os.path.join(run, "MANIFEST-V6-X4.tsv"), "w") as f:
            f.write("\t".join(cols) + "\n")
            for r in manifest:
                f.write("\t".join(str(r.get(c, "")) for c in cols) + "\n")
        sum_clip = sum(int(r.get("clip_ms", 0)) for r in manifest if r["status"] == "OK")
        lines = []
        lines.append("# M007 T1 -- the x4-pack variant of the v6 clips (build summary)")
        lines.append("")
        lines.append("Tool tools/kyra/v6/v6_x4.py on the kit LOL.new, 2026-12-20.  Frames = "
                     "AssetsImproved/WSA (the *4 upscaled pack); pacing/clip/audio "
                     "identical to v6; v6 never modified.")
        lines.append("")
        lines.append("| what | number |")
        lines.append("|------|--------|")
        lines.append("| members in manifest | %d |" % len(manifest))
        lines.append("| OK | %d / %d |" % (ok, len(members)))
        lines.append("| FAIL | %d |" % (len(manifest) - ok))
        lines.append("| pack dirs verified | %d / %d |" % (len(members) - len(pack_bad), len(members)))
        lines.append("| x1 frames | %d |" % total_frames_x1)
        lines.append("| x4 frames | %d |" % total_frames_x4)
        lines.append("| sum clip durations (OK) | %d ms |" % sum_clip)
        lines.append("| sum bytes | %d (%.1f MB) |" % (total_bytes, total_bytes / 1048576.0))
        lines.append("| duration mismatch (v6 clip vs pacing) | %d %s |" %
                     (len(duration_mismatch), duration_mismatch[:5]))
        lines.append("| px probe mismatch | %d %s |" % (len(px_mismatch), px_mismatch[:5]))
        lines.append("| missing audio-v6 | %d %s |" % (len(missing_audio), missing_audio[:5]))
        lines.append("| pack bad members | %d %s |" % (len(pack_bad), pack_bad[:10]))
        lines.append("")
        if pack_issues:
            lines.append("## Pack issues")
            for m, s in pack_issues[:40]:
                lines.append("- %s: %s" % (m, s))
            lines.append("")
        fails = [r for r in manifest if r["status"] != "OK"]
        if fails:
            lines.append("## FAIL list")
            for r in fails[:40]:
                lines.append("- %s %s %s" % (r["member"], r["status"], r.get("detail", "")))
            lines.append("")
        from collections import Counter
        tc = Counter(r["type"] for r in manifest)
        lines.append("## Per-type counts")
        for t in sorted(tc):
            lines.append("- %-18s %d" % (t, tc[t]))
        with open(os.path.join(run, "M006-X4-SUMMARY.md"), "w") as f:
            f.write("\n".join(lines) + "\n")
        # LISTEN-V6-X4: the 30 v6 LISTEN members, mp4 -> movies-v6-x4, clip_ms from this manifest
        li = os.path.join(run, "LISTEN-V6.tsv")
        if os.path.exists(li):
            man_by = {r["member"]: r for r in manifest}
            with open(li) as f:
                rows = list(csv.DictReader(f, delimiter="\t"))
            with open(os.path.join(run, "LISTEN-V6-X4.tsv"), "w") as f:
                cols2 = ["member", "type", "clip_ms", "n_events", "expected_sounds",
                         "mp4", "note"]
                f.write("\t".join(cols2) + "\n")
                for r in rows:
                    m = r["member"]
                    f.write("\t".join([
                        m, r["type"], str(man_by.get(m, {}).get("clip_ms", r.get("clip_ms", ""))),
                        r["n_events"], r["expected_sounds"],
                        "run/movies-v6-x4/%s.mp4" % m,
                        r.get("note", "") + (" | x4-pack variant" if r.get("note") else "x4-pack variant")
                    ]) + "\n")
    print("built %d/%d OK; pack_bad %d; frames x1=%d x4=%d; bytes=%d; px_mismatch=%d; "
          "duration_mismatch=%d; missing_audio=%d" % (ok, len(manifest), len(pack_bad),
          total_frames_x1, total_frames_x4, total_bytes, len(px_mismatch),
          len(duration_mismatch), len(missing_audio)))
    for r in manifest:
        if r["status"] != "OK":
            print("  FAIL", r["member"], r["status"], r.get("detail", ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
