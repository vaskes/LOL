#!/usr/bin/env python3
"""M006 T2 -- the ONE-PASS rebuild of all 296 WSA members into v6.

The card: docs/port/board/cards/M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md (T2).
Inputs (the kit LOL.new, read-only): the validated T1 inventory
(run/json-v6/inventory-v6.json + run/CLASS-V6.tsv), the pack frames
game/graphics/png/WSA/<member>.WSA/frame_NNN.png (metadata only, never the
pixels into a report), the WSA metadata game/graphics/wsa/<member>.WSA.json
(frame_delay_ticks / tick_ms / duration_ms / frames / width / height -- the
engine truth of the animation pacing) and the source audio
game/audio/wav/<...>.wav (every one verified 44100 Hz, NO resampling).

Outputs (the kit run/, v6 only): run/movies-v6/<member>.mp4 (296),
run/audio-v6/<member>.wav (296, 44100 Hz mono s16le master),
run/json-v6/<member>.json (296 member JSON), run/MANIFEST-V6.tsv,
run/M006-BUILD-SUMMARY.md.

The pacing is the ENGINE TRUTH per member, never reused from v4/v5:
  * native frame delay = frame_delay_ticks * tick_ms (WSA metadata);
  * native animation window = duration_ms, else frames * native delay;
  * portrait-dialogue holds/loops the member over its voice/scene window
    (the T1 window, extended to the last sound);
  * scene-indoor / sfx-scene use the member's own engine animation window
    extended to cover the last sound (BRIDGE1 = the room animation, native
    7936 ms, never cut to a voice length);
  * the other types use the native animation window extended to the last sound;
  * a short animation loops to fill its window; the audio tail beyond the
    window holds the last frame (tpad-equivalent); clip_ms = max(video_ms,
    last audio event end) -- a sound is NEVER truncated.

Audio: every inventory event is placed at its t_ms; the voices of one line are
already serialized back-to-back by the T1 inventory (sound_lol.cpp:103-107),
SFX overlap and SFX-during-voice are mixed by summing; a silent member (the 62
live silent + the 4 dead) gets a silent track of the clip length.

Video: H.264 CRF 16 preset slow yuv420p, native resolution padded even, +
AAC 192k 44.1k mono; the frame sequence is rendered with the bitexact flags so
the rebuild is deterministic (the T2 gate rebuilds one sample per type twice
and compares the sha256).

One pipeline for all 296; no per-member hand polishing; a defect goes on the
list (the manifest carries the status of every member).
"""

import argparse
import array
import glob
import json
import math
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import wave
from collections import Counter, defaultdict

GRID = 16            # ms, the engine tick (kyra_v1.cpp:64-67)
SR = 44100           # the master sample rate (no resampling)
CH = 1               # mono
SW = 2               # s16le


# --------------------------------------------------------------------- wav io
def read_wav_mono(path):
    """Read a WAV as a list of mono s16 samples.  Returns (samples, framerate)
    or (None, None).  Stereo is averaged down; 8/16/32-bit are widened to s16.
    The rate is returned so the caller can verify it is 44100 (never resampled).
    """
    try:
        w = wave.open(path, "rb")
    except Exception:
        return None, None
    try:
        nch = w.getnchannels()
        sw = w.getsampwidth()
        fr = w.getframerate()
        n = w.getnframes()
        data = w.readframes(n)
    finally:
        w.close()
    if sw == 2:
        a = array.array("h")
    elif sw == 1:
        a = array.array("h", [(b - 128) << 8 for b in data])
        data = a.tobytes()
    elif sw == 4:
        b32 = array.array("i")
        b32.frombytes(data)
        a = array.array("h", [max(-32768, min(32767, x >> 16)) for x in b32])
        data = a.tobytes()
    else:
        return None, None
    a = array.array("h")
    a.frombytes(data)
    if nch == 1:
        samples = list(a)
    else:
        samples = [0] * n
        for i in range(n):
            base = i * nch
            s = 0
            for c in range(nch):
                s += a[base + c]
            samples[i] = s // nch
    return samples, fr


def write_wav_s16mono(path, samples, sr=SR):
    w = wave.open(path, "w")
    w.setnchannels(CH)
    w.setsampwidth(SW)
    w.setframerate(sr)
    buf = array.array("h", samples)
    if buf.itemsize != 2:
        buf = buf.tobytes()
        w.writeframes(buf)
    else:
        w.writeframes(buf.tobytes())
    w.close()


# ------------------------------------------------------------------- metadata
def frame_size(path):
    with open(path, "rb") as h:
        head = h.read(24)
    return struct.unpack(">II", head[16:24])


def load_wsa_meta(WSAJ, member):
    p = os.path.join(WSAJ, member + ".WSA.json")
    meta = {"frames": 0, "frame_delay_ticks": None, "tick_ms": GRID,
            "duration_ms": 0, "width": 0, "height": 0, "delay_source": None}
    if os.path.exists(p):
        try:
            d = json.load(open(p))
            meta["frames"] = int(d.get("frames") or 0)
            fdt = d.get("frame_delay_ticks")
            meta["frame_delay_ticks"] = int(fdt) if fdt is not None else None
            meta["tick_ms"] = int(d.get("tick_ms") or GRID)
            meta["duration_ms"] = int(d.get("duration_ms") or 0)
            meta["width"] = int(d.get("width") or 0)
            meta["height"] = int(d.get("height") or 0)
            meta["delay_source"] = d.get("delay_source")
        except Exception:
            pass
    return meta


def native_delay_ms(meta, n_png):
    """The engine frame delay in ms: frame_delay_ticks * tick_ms when the WSA
    metadata carries a usable delay, else the animation spread over its window
    (the script-controlled portraits carry frame_delay_ticks = 0)."""
    fdt = meta.get("frame_delay_ticks")
    tick = meta.get("tick_ms") or GRID
    if fdt is not None and fdt * tick >= GRID:
        return fdt * tick
    return None    # the script/engine controls the pacing: spread over the window


# --------------------------------------------------------------------- pacing
def pacing(member, type_, window_ms, events, meta, n_png):
    """The engine-truth pacing of one member: (video_ms, clip_ms,
    frame_display_ms, pacing_note).  video_ms is the animation window, clip_ms
    = max(video_ms, last audio event end) (a sound is never truncated)."""
    audio_end = 0
    for e in events:
        # a negative t_ms (the HistoryPlayer pre-roll, e.g. the shared PS_7B
        # voice of the dynamic HIST18B..E) is clamped to 0 by mix_audio, so the
        # clip must cover the CLAMPED end -- otherwise the placed sound is cut
        te = max(0, e["t_ms"]) + (e.get("dur_ms") or 0)
        if te > audio_end:
            audio_end = te
    fdt_ms = native_delay_ms(meta, n_png)
    nat = meta.get("duration_ms") or 0
    if nat <= 0 and n_png > 0:
        nat = n_png * (fdt_ms if fdt_ms else GRID)
    if nat < 0:
        nat = 0
    note = ""
    if type_ == "portrait-dialogue":
        # the close-up holds/loops over its voice/scene window (the T1 window)
        win = window_ms if window_ms and window_ms > 0 else nat
        video_ms = max(win, audio_end)
        note = "portrait voice/scene window (T1 %d) extended to the last sound" % (window_ms or 0)
    elif type_ in ("scene-indoor", "sfx-scene"):
        # the member's own engine animation window extended to cover the last sound
        video_ms = max(nat, audio_end)
        note = "engine animation window %d extended to the last sound %d" % (nat, audio_end)
    else:
        # engine-spell / intro / prologue / tim / cinematic / ambient / dead:
        # the native animation window extended to the last sound
        video_ms = max(nat, audio_end)
        note = "native animation window %d extended to the last sound %d" % (nat, audio_end)
    if video_ms < GRID:
        video_ms = GRID
    video_ms = int(math.ceil(video_ms / GRID)) * GRID
    clip_ms = max(video_ms, int(math.ceil(audio_end / GRID)) * GRID)
    # the frame display delay: the engine native delay when the metadata
    # carries it, else the animation spread over the window (the
    # script-controlled portraits and the engine members)
    if fdt_ms:
        frame_display_ms = fdt_ms
    else:
        frame_display_ms = max(GRID, video_ms // max(1, n_png)) if n_png else GRID
    return video_ms, clip_ms, frame_display_ms, note, audio_end, nat


def display_list(n_png, frame_display_ms, video_ms, clip_ms):
    """The frame schedule: the animation loops to fill video_ms at the engine
    frame delay; the audio tail beyond video_ms holds the last frame (the
    tpad-equivalent -- the last frame is cloned, never a black gap)."""
    disp = []
    if n_png <= 0:
        return disp
    fd = max(GRID, frame_display_ms)
    t = 0
    i = 0
    while t < video_ms:
        d = min(fd, video_ms - t)
        disp.append((i % n_png, d))
        t += d
        i += 1
    if clip_ms > video_ms:
        last = disp[-1][0] if disp else 0
        disp.append((last, clip_ms - video_ms))
    return disp


# ----------------------------------------------------------------- audio mix
def mix_audio(events, clip_ms, WAVROOT, rate_exceptions, missing):
    """Mix the inventory events into a 44100 mono s16 buffer of clip_ms.  Every
    event is placed at its t_ms; the voices are already serialized by the T1
    inventory, the SFX overlap and the SFX-during-voice are summed.  A source
    that is not 44100 Hz is recorded as an exception and placed as-is (NO
    resampling); a missing wav is recorded (the D6 GARDIAN1 fact)."""
    n_samp = int(clip_ms * SR / 1000)
    mix = [0] * n_samp
    placed = 0
    for e in events:
        rel = e.get("wav")
        if not rel:
            missing.append((e["member"], e.get("name")))
            continue
        path = os.path.join(WAVROOT, rel)
        if not os.path.exists(path):
            missing.append((e["member"], e.get("name")))
            continue
        samples, fr = read_wav_mono(path)
        if not samples:
            missing.append((e["member"], e.get("name")))
            continue
        if fr != SR:
            rate_exceptions.append((e["member"], e.get("name"), fr))
        vol = e.get("volume", 255)
        scale = vol / 255.0
        off = int(e["t_ms"] * SR / 1000)
        if off < 0:
            off = 0
        if off >= n_samp:
            continue
        for k, s in enumerate(samples):
            j = off + k
            if j >= n_samp:
                break
            v = mix[j] + int(s * scale)
            if v > 32767:
                v = 32767
            elif v < -32768:
                v = -32768
            mix[j] = v
        placed += 1
    return mix, placed


# --------------------------------------------------------------------- render
def render_member(files, disp, audio_wav, clip_ms, out_mp4):
    """Render the frame schedule + mux the audio master into the mp4.  H.264
    CRF 16 preset slow yuv420p, native res padded even, AAC 192k 44.1k mono,
    the bitexact flags for a deterministic rebuild.  Returns (pw, ph, err)."""
    n_png = len(files)
    fw, fh = frame_size(files[0])
    pw, ph = fw + (fw % 2), fh + (fh % 2)
    tmp = tempfile.mkdtemp(prefix="m006build_")
    try:
        seq = 0
        for (f, dur) in disp:
            src = files[f] if 0 <= f < n_png else files[0]
            for _ in range(max(1, int(round(dur / GRID)))):
                os.symlink(src, os.path.join(tmp, "frame_%05d.png" % seq))
                seq += 1
        if seq == 0:
            return None, None, "NO_FRAMES"
        vf = ("format=rgba,pad=%d:%d:0:0:color=black@0.0,format=yuv420p"
              % (pw, ph))
        cmd = ["ffmpeg", "-y", "-v", "error",
               "-fflags", "+bitexact",
               "-framerate", "%.6f" % (1000.0 / GRID), "-start_number", "0",
               "-i", os.path.join(tmp, "frame_%05d.png"),
               "-i", audio_wav,
               "-vf", vf,
               "-c:v", "libx264", "-crf", "16", "-preset", "slow",
               "-pix_fmt", "yuv420p", "-flags", "+bitexact",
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


def ffprobe_ok(mp4):
    """(video codec, audio codec, duration_s, width, height) or None."""
    r = subprocess.run(["ffprobe", "-v", "error",
                        "-show_entries",
                        "stream=codec_type,codec_name,width,height:format=duration",
                        "-of", "json", mp4], capture_output=True, text=True)
    try:
        info = json.loads(r.stdout)
    except ValueError:
        return None
    vc = ac = None
    w = h = 0
    for s in info.get("streams", []):
        if s.get("codec_type") == "video":
            vc = s.get("codec_name")
            w = s.get("width", 0)
            h = s.get("height", 0)
        elif s.get("codec_type") == "audio":
            ac = s.get("codec_name")
    dur = None
    try:
        dur = float(info.get("format", {}).get("duration"))
    except (TypeError, ValueError):
        dur = None
    return (vc, ac, dur, w, h)


# ----------------------------------------------------------------------- main
def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kit", default="/home/vaskes/loltest/LOL.new")
    ap.add_argument("--only", default=None,
                    help="build one member only (the determinism sample)")
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args(argv)
    kit = args.kit
    run = os.path.join(kit, "run")
    MOV = os.path.join(run, "movies-v6")
    AUD = os.path.join(run, "audio-v6")
    JSN = os.path.join(run, "json-v6")
    PNG = os.path.join(kit, "game/graphics/png/WSA")
    WSAJ = os.path.join(kit, "game/graphics/wsa")
    WAVROOT = os.path.join(kit, "game/audio/wav")
    for d in (MOV, AUD, JSN):
        os.makedirs(d, exist_ok=True)

    # the inputs
    inv = json.load(open(os.path.join(JSN, "inventory-v6.json")))
    events_by = inv["members"]          # member.WSA -> [events]
    windows = inv.get("windows", {})
    types = {}
    with open(os.path.join(run, "CLASS-V6.tsv")) as f:
        f.readline()
        for line in f:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 2:
                m = p[0][:-4] if p[0].upper().endswith(".WSA") else p[0]
                types[m] = p[1]

    members = sorted(types)
    if args.only:
        members = [args.only]
    elif args.limit:
        members = members[:args.limit]

    rate_exceptions = []
    missing_wav = []
    manifest = []
    t_stats = Counter()
    total_sounds = 0
    for member in members:
        type_ = types.get(member, "?")
        events = events_by.get(member + ".WSA", [])
        window_ms = windows.get(member + ".WSA", 0)
        files = sorted(glob.glob(os.path.join(PNG, member + ".WSA", "frame_*.png")))
        n_png = len(files)
        meta = load_wsa_meta(WSAJ, member)
        video_ms, clip_ms, frame_display_ms, note, audio_end, nat = pacing(
            member, type_, window_ms, events, meta, n_png)
        rec = {"member": member, "type": type_, "video_ms": video_ms,
               "clip_ms": clip_ms, "frame_display_ms": frame_display_ms,
               "pacing": note, "audio_end_ms": audio_end,
               "native_anim_ms": nat, "n_frames": n_png,
               "n_events": len(events), "status": "OK"}
        if n_png == 0:
            rec["status"] = "FAIL_NO_FRAMES"
            manifest.append(rec)
            continue
        disp = display_list(n_png, frame_display_ms, video_ms, clip_ms)
        # ---- the audio master (44100 mono s16le)
        awav = os.path.join(AUD, member + ".wav")
        mix, placed = mix_audio(events, clip_ms, WAVROOT, rate_exceptions,
                                missing_wav)
        write_wav_s16mono(awav, mix)
        rec["n_placed"] = placed
        total_sounds += placed
        # ---- the video + the mux
        mp4 = os.path.join(MOV, member + ".mp4")
        size, err = render_member(files, disp, awav, clip_ms, mp4)
        if err:
            rec["status"] = "FAIL_FFMPEG"
            rec["detail"] = err
            manifest.append(rec)
            continue
        rec["px"] = "%dx%d" % size
        # ---- the member JSON
        mj = {"member": member + ".WSA", "type": type_,
              "video_ms": video_ms, "clip_ms": clip_ms,
              "frame_display_ms": frame_display_ms, "pacing": note,
              "audio_end_ms": audio_end, "native_anim_ms": nat,
              "n_frames": n_png, "n_events": len(events),
              "events": events, "window_ms": window_ms,
              "audio_v6": "run/audio-v6/%s.wav" % member,
              "movie_v6": "run/movies-v6/%s.mp4" % member}
        with open(os.path.join(JSN, member + ".json"), "w") as h:
            json.dump(mj, h, indent=1)
        # ---- the ffprobe validation
        pr = ffprobe_ok(mp4)
        if not pr or pr[0] != "h264" or pr[1] != "aac" or not pr[2] or pr[2] <= 0:
            rec["status"] = "FAIL_PROBE"
            rec["probe"] = str(pr)
        else:
            rec["probe_dur_ms"] = int(round(pr[2] * 1000))
            rec["probe_px"] = "%dx%d" % (pr[3], pr[4])
        manifest.append(rec)

    # ---- the manifest
    with open(os.path.join(run, "MANIFEST-V6.tsv"), "w") as f:
        f.write("member\ttype\tstatus\tvideo_ms\tclip_ms\tframe_display_ms\t"
                "n_frames\tn_events\tn_placed\tnative_anim_ms\taudio_end_ms\tpx\t"
                "probe_dur_ms\tpacing\n")
        for r in manifest:
            f.write("\t".join(str(r.get(k, "")) for k in
                              ("member", "type", "status", "video_ms", "clip_ms",
                               "frame_display_ms", "n_frames", "n_events",
                               "n_placed", "native_anim_ms", "audio_end_ms",
                               "px", "probe_dur_ms", "pacing")) + "\n")

    # ---- the build summary
    ok = [r for r in manifest if r["status"] == "OK"]
    fail = [r for r in manifest if r["status"] != "OK"]
    sum_dur = sum(r.get("probe_dur_ms", 0) for r in ok)
    lines = []
    lines.append("# M006 T2 -- the one-pass v6 build summary")
    lines.append("")
    lines.append("Built on the kit LOL.new on 2026-12-20 (tool "
                 "tools/kyra/v6/v6_build.py).  One pipeline, all members, the "
                 "engine-truth pacing, no v4/v5 reuse, no per-member polish.")
    lines.append("")
    lines.append("| what | number |")
    lines.append("|------|--------|")
    lines.append("| members built | %d / %d |" % (len(manifest), len(members)))
    lines.append("| OK (ffprobe clean h264+aac, duration>0) | %d |" % len(ok))
    lines.append("| FAIL | %d |" % len(fail))
    lines.append("| sum of clip durations | %d ms (%.1f s) |" % (sum_dur, sum_dur / 1000.0))
    lines.append("| total sounds placed | %d |" % total_sounds)
    lines.append("| source WAVs not 44100 (resampling exceptions) | %d %s |"
                 % (len(rate_exceptions), rate_exceptions[:8]))
    lines.append("| events without a pack wav | %d %s |"
                 % (len(missing_wav), sorted(set(missing_wav))[:8]))
    lines.append("")
    if fail:
        lines.append("## The FAIL list")
        lines.append("")
        for r in fail:
            lines.append("- %s (%s): %s %s" % (r["member"], r["type"],
                                               r["status"], r.get("detail", r.get("probe", ""))))
        lines.append("")
    tc = Counter(r["type"] for r in manifest)
    lines.append("## Per-type counts (built)")
    lines.append("")
    for t in sorted(tc):
        lines.append("- %-18s %d" % (t, tc[t]))
    lines.append("")
    lines.append("The pacing model, the determinism numbers and the defect rate "
                 "are in run/M006-BUILD-SUMMARY.md (T3) and "
                 "docs/port/board/reports/M006-REPORT.md.")
    with open(os.path.join(run, "M006-BUILD-SUMMARY.md"), "w") as f:
        f.write("\n".join(lines) + "\n")

    print("built %d/%d OK, %d FAIL; sum dur %d ms; sounds %d; rate-exc %d; missing %d"
          % (len(ok), len(manifest), len(fail), sum_dur, total_sounds,
             len(rate_exceptions), len(missing_wav)))
    for r in fail[:12]:
        print("  FAIL", r["member"], r["status"], r.get("detail", r.get("probe", "")))
    return 0


if __name__ == "__main__":
    sys.exit(main())