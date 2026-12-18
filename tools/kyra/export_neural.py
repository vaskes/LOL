#!/usr/bin/env python3
"""export_neural.py — T5: the export of the clips for the neural processing.

export/neural/<MEMBER>/
  clip.mp4       the copy of the clip of T4 (the maximum quality, as it is);
  audio_16k.wav  16000 Hz mono s16le -- the derivative for the speech models
                 (the master of run/audio stays 44100 Hz and is not touched);
  frames/        the frames of the composite of the pack (the copies of the
                 png of T1, in the native resolution).

The question of the operator (which neural model, which target) is open:
until the answer, all three formats are made (the ticket of T5).

Usage: python3 tools/kyra/export_neural.py [--member NAME] [--limit N]
"""
import argparse, csv, glob, json, os, shutil, subprocess, sys

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
MOVIES = os.path.join(ROOT, "run/movies")
AUDIOS = os.path.join(ROOT, "run/audio")
PNG = os.path.join(ROOT, "game/graphics/png/WSA")
EXPORT = os.path.join(ROOT, "export/neural")


def export_member(member, results):
    mp4 = os.path.join(MOVIES, member + ".mp4")
    if not os.path.exists(mp4):
        return {"member": member, "status": "FAIL_NO_CLIP"}
    row = results.get(member, {})
    if row.get("status") not in ("OK", ""):
        return {"member": member, "status": "FAIL_T4:" + str(row.get("status"))}
    dst = os.path.join(EXPORT, member)
    os.makedirs(os.path.join(dst, "frames"), exist_ok=True)
    shutil.copy2(mp4, os.path.join(dst, "clip.mp4"))
    # the frames of the composite
    src_frames = sorted(glob.glob(os.path.join(PNG, member, "frame_*.png")))
    for f in src_frames:
        shutil.copy2(f, os.path.join(dst, "frames", os.path.basename(f)))
    # the derivative of 16 kHz (the master stays as it is)
    wav_src = os.path.join(AUDIOS, member + ".wav")
    wav_status = "no_audio"
    if os.path.exists(wav_src):
        r = subprocess.run(
            ["ffmpeg", "-y", "-v", "error", "-i", wav_src,
             "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le",
             os.path.join(dst, "audio_16k.wav")],
            capture_output=True, text=True)
        wav_status = "ok" if r.returncode == 0 else "FAIL:" + r.stderr.strip()[:80]
    else:
        # the silent member: the silence of the length of the clip (the
        # reason of the silence is in run/AUDIO-T3.tsv)
        dur = row.get("duration_ms") or "0"
        try:
            seconds = float(dur) / 1000.0
        except ValueError:
            seconds = 0.0
        if seconds > 0:
            r = subprocess.run(
                ["ffmpeg", "-y", "-v", "error", "-f", "lavfi",
                 "-i", "anullsrc=r=44100:cl=mono", "-t", "%.3f" % seconds,
                 "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le",
                 os.path.join(dst, "audio_16k.wav")],
                capture_output=True, text=True)
            wav_status = "silence" if r.returncode == 0 else "FAIL:" + r.stderr.strip()[:80]
    return {"member": member, "status": "OK", "frames": len(src_frames),
            "audio_16k": wav_status}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--member", default=None)
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args()
    os.makedirs(EXPORT, exist_ok=True)
    # the results of T4
    results = {}
    tsv = os.path.join(ROOT, "run/BUILD-T4.tsv")
    if os.path.exists(tsv):
        with open(tsv) as f:
            for r in csv.DictReader(f, delimiter="\t"):
                results[r["member"]] = r
    members = [args.member] if args.member else sorted(
        os.path.basename(p)[:-len(".json")]
        for p in glob.glob(os.path.join(ROOT, "game/graphics/wsa/*.WSA.json")))
    if args.limit:
        members = members[:args.limit]
    rows = []
    for m in members:
        r = export_member(m, results)
        rows.append(r)
        print("%-18s %s %s" % (m, r["status"], r.get("audio_16k", "")), flush=True)
    out = os.path.join(ROOT, "run/EXPORT-T5.tsv")
    fields = ["member", "status", "frames", "audio_16k"]
    with open(out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, delimiter="\t", extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)
    ok = sum(1 for r in rows if r["status"] == "OK")
    print("exported: %d / %d" % (ok, len(rows)))
    print("wrote:", out)


if __name__ == "__main__":
    main()