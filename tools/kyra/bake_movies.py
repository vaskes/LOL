#!/usr/bin/env python3
"""bake_movies.py — T4: the batch assembler of the movies of the WSA.

json (the metadata of the movie) + segments (T2: the real delay) + the
frames of the pack (T1: the composite in the folder of the member) + the
sounds (T3: the audio of the movie) -> run/movies/<MEMBER>.mp4.

The rules (the tickets of the videos, T4):
  - H.264, yuv420p, the native resolution of the frames, the proportions
    without distortion: an odd width or height is padded (not stretched);
  - the video in the maximum quality: CRF 16, preset slow;
  - the audio: AAC 44.1 kHz >= 192k; the master of the audio stays the wav
    of run/audio/<MEMBER>.wav (44100 Hz mono s16le, the masters of the tree
    are not resampled);
  - the length of the clip is the maximum of the video and of the audio,
    with a supplement (the last frame is cloned, the silence is appended);
    -shortest is not used;
  - the fps of the segment 0 of run/segments-T2.json (the real delay).

The audio of a clip (the rules of T3, documented):
  - the sound with at_frame starts at at_frame * delay;
  - the sounds without at_frame (the voices of the TIM in the order of the
    chains) are concatenated one after another from 0;
  - the overlaps are summed (clipped to int16);
  - a member without sounds gets the silence of the length of the video
    (the reason of the silence is in run/AUDIO-T3.tsv).

Usage: python3 tools/kyra/bake_movies.py [--member NAME] [--jobs N]
"""
import argparse, csv, glob, json, os, shutil, struct, subprocess, sys, wave

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
PNG = os.path.join(ROOT, "game/graphics/png/WSA")
AUDIO_ROOT = os.path.join(ROOT, "game/audio/wav")
MOVIES = os.path.join(ROOT, "run/movies")
AUDIOS = os.path.join(ROOT, "run/audio")


def read_wav(path):
    """The samples of a wav: (rate, channels, [int16])."""
    with wave.open(path, "rb") as w:
        return (w.getframerate(), w.getnchannels(),
                list(struct.unpack("<%dh" % (w.getnframes() * w.getnchannels()),
                                   w.readframes(w.getnframes()))))


def build_audio(member, sounds, delay_ms, total_ms):
    """The wav of the clip of a member (the rules above).  Returns the path
    or None when the member is silent."""
    if not sounds:
        return None
    placed = []   # (start_ms, samples, rate)
    seq_cursor = 0
    for s in sounds:
        file = s.get("file")
        if not file:
            continue
        full = os.path.join(AUDIO_ROOT, file)
        if not os.path.exists(full):
            continue
        rate, ch, samples = read_wav(full)
        if ch != 1:
            # the masters of the tree are mono; a stereo master would be
            # mixed down (the only place where a conversion happens, and it
            # is a conversion of the derivative, not of the master)
            samples = samples[::2]
        dur_ms = int(round(1000.0 * len(samples) / rate))
        if s.get("at_frame") is not None:
            start = int(s["at_frame"]) * delay_ms
        else:
            start = seq_cursor
            seq_cursor += dur_ms
        placed.append((start, samples, rate, dur_ms))
    if not placed:
        return None
    rate = placed[0][2]
    length_ms = max(start + dur for start, _, _, dur in placed)
    length_ms = max(length_ms, 0)
    n = max(1, int(round(rate * length_ms / 1000.0)))
    buf = [0] * n
    for start, samples, srate, _ in placed:
        off = int(round(rate * start / 1000.0))
        for i, v in enumerate(samples):
            j = off + i
            if j < n:
                buf[j] += v
    out = [max(-32768, min(32767, v)) for v in buf]
    path = os.path.join(AUDIOS, member + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(struct.pack("<%dh" % len(out), *out))
    return path


def frames_of(member):
    """The frames of the member and the check of the pattern."""
    d = os.path.join(PNG, member)
    files = sorted(glob.glob(os.path.join(d, "frame_*.png")))
    return files


def frame_size(path):
    with open(path, "rb") as f:
        head = f.read(24)
    w, h = struct.unpack(">II", head[16:24])
    return w, h


def bake(member, dry=False):
    jp = os.path.join(ROOT, "game/graphics/wsa", member + ".json")
    with open(jp) as f:
        meta = json.load(f)
    with open(os.path.join(ROOT, "run/segments-T2.json")) as f:
        segments = json.load(f)
    seg = segments.get(member, [{"delay_ms": 160, "fps": 6.25, "dur_ms": 0}])[0]
    delay = seg["delay_ms"]
    fps = seg["fps"]

    files = frames_of(member)
    if not files:
        return {"member": member, "status": "FAIL_NO_FRAMES"}
    # the contiguity of the pattern and the constance of the size
    idx = [int(os.path.basename(p)[6:-4]) for p in files]
    if idx != list(range(idx[0], idx[0] + len(idx))):
        return {"member": member, "status": "FAIL_FRAME_GAP",
                "detail": "the pattern of the frames is not contiguous"}
    sizes = {frame_size(p) for p in files}
    if len(sizes) != 1:
        return {"member": member, "status": "FAIL_SIZE_MIX",
                "detail": "the frames have several sizes: %s" % sorted(sizes)}
    fw, fh = sizes.pop()
    # the frames of the member are the frames of the pack: RGBA or RGB
    # (the png of the pack); the pad to the even sizes, not the stretch
    pw = fw + (fw % 2)
    ph = fh + (fh % 2)

    # the audio
    sounds = meta.get("sounds", [])
    audio_path = build_audio(member, sounds, delay, seg.get("dur_ms", 0))
    audio_ms = 0
    if audio_path:
        with wave.open(audio_path, "rb") as w:
            audio_ms = int(round(1000.0 * w.getnframes() / w.getframerate()))

    video_ms = int(round(1000.0 * len(files) / fps))
    total_ms = max(video_ms, audio_ms)

    out = os.path.join(MOVIES, member + ".mp4")
    if dry:
        return {"member": member, "status": "DRY", "frames": len(files),
                "size": "%dx%d" % (fw, fh), "pad": "%dx%d" % (pw, ph),
                "fps": fps, "video_ms": video_ms, "audio_ms": audio_ms,
                "total_ms": total_ms, "audio": audio_path or ""}

    vf = "format=rgba,pad=%d:%d:0:0:color=black@0.0,format=yuv420p" % (pw, ph)
    if audio_ms > video_ms:
        # the supplement of the length: the last frame is cloned (the
        # ticket: the length is the maximum of the video and of the audio)
        vf += ",tpad=stop_mode=clone:stop_duration=%.3f" % ((audio_ms - video_ms) / 1000.0)
    cmd = ["ffmpeg", "-y", "-v", "error",
           "-framerate", repr(fps), "-start_number", str(idx[0]),
           "-i", os.path.join(PNG, member, "frame_%03d.png")]
    if audio_path:
        cmd += ["-i", audio_path]
    af = None
    if audio_path:
        cmd += ["-fflags", "+genpts"]
        if audio_ms > video_ms:
            af = "apad"
        cmd += ["-t", "%.3f" % (total_ms / 1000.0)]
    else:
        cmd += ["-f", "lavfi", "-i",
                "anullsrc=r=44100:cl=mono"]
        cmd += ["-t", "%.3f" % (total_ms / 1000.0)]
    if audio_ms < video_ms and audio_path:
        af = (af + "," if af else "") + "apad"
    cmd += ["-vf", vf]
    if af:
        cmd += ["-af", af]
    cmd += ["-c:v", "libx264", "-crf", "16", "-preset", "slow",
            "-pix_fmt", "yuv420p",
            "-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-ac", "1",
            "-movflags", "+faststart",
            out]
    # the length: the video is cloned to the total (tpad), the audio is
    # padded; -t cuts both to the total
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        return {"member": member, "status": "FAIL_FFMPEG",
                "detail": r.stderr.strip().splitlines()[-1] if r.stderr else "?"}
    # the validation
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
    if not a or a.get("codec_name") != "aac":
        problems.append("no aac")
    if v and (v.get("width") != pw or v.get("height") != ph):
        problems.append("size %sx%s != %sx%s" % (v.get("width"), v.get("height"), pw, ph))
    if dur <= 0 or abs(dur * 1000 - total_ms) > 0.10 * total_ms:
        problems.append("duration %.0f != expected %d" % (dur * 1000, total_ms))
    size = os.path.getsize(out)
    return {"member": member, "status": "OK" if not problems else "FAIL_VALIDATE",
            "detail": ";".join(problems), "frames": len(files),
            "size": "%dx%d" % (pw, ph), "fps": fps,
            "duration_ms": int(dur * 1000), "expected_ms": total_ms,
            "bytes": size, "audio": os.path.basename(audio_path) if audio_path else "silence"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--member", default=None, help="one member (NAME.WSA)")
    ap.add_argument("--dry", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args()
    os.makedirs(MOVIES, exist_ok=True)
    os.makedirs(AUDIOS, exist_ok=True)
    members = [args.member] if args.member else sorted(
        os.path.basename(p)[:-len(".json")]
        for p in glob.glob(os.path.join(ROOT, "game/graphics/wsa/*.WSA.json")))
    if args.limit:
        members = members[:args.limit]
    results = []
    for m in members:
        r = bake(m, dry=args.dry)
        results.append(r)
        print("%-18s %s %s" % (m, r["status"], r.get("detail", "")), flush=True)
    out = os.path.join(ROOT, "run/BUILD-T4.tsv")
    fields = ["member", "status", "detail", "frames", "size", "fps",
              "duration_ms", "expected_ms", "bytes", "audio"]
    with open(out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, delimiter="\t", extrasaction="ignore")
        w.writeheader()
        w.writerows(results)
    ok = sum(1 for r in results if r["status"] == "OK")
    print("built and validated: %d / %d" % (ok, len(results)))
    print("wrote:", out)


if __name__ == "__main__":
    main()