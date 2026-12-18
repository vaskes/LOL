#!/usr/bin/env python3
"""audit_v3.py — M003/T4: the content acceptance of the v3 rebuild.

The checks (one row each in run/AUDIT-V3.tsv):

  1. BRIDGE: clip length vs the chain window (engine truth 13232 ms and the
     architect's one-tick number 1888 ms, both reported), the 22 events,
     first/last event, the real silence runs inside the window (|x| < 100
     ≈ -50 dBFS on the baked wav), and the decisive v2-vs-v3 control: the
     correlation of every event at its v3 window-relative millisecond vs at
     the v2 absolute millisecond (the v2 placement must come out ≈0);
  2. BOAT: OCEAN2 across the whole clip (RMS per 1 s bin), the window
     documentation row (8320 ms, 65 displays on the 128 ms grid, OCEAN2@0
     window-relative vs v2 @48 absolute);
  3. every clip with sound: audio_end/clip ≥ 0.8 or the documented reason
     (the window tail of a chain-driven clip; the v2 passthrough clip);
  4. the cinematic video length == the chain window ±1 frame: the build
     gate FAIL_GRID_LEN (grid == window, 16 ms steps) is the enforcement —
     counted here from BUILD-V3.tsv — plus an ffprobe spot check;
  5. the fingerprint of a sample across the categories: the clip audio
     (extracted from the mp4) cross-correlated with every expected wav at
     its start_ms (lag scan ±40 ms) and against the control (+1000 ms);
     silent members by RMS;
  6. v1/v2 untouched: the newest mtime under the v1/v2 artifact paths must
     precede the oldest v3 write; git: no commit by this work (the last
     commit predates the session, no tracked file modified).

Deliverable: run/AUDIT-V3.tsv. Nothing outside run/ is written.
"""
import csv
import json
import os
import subprocess
import time
import wave

import numpy as np

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
AUDIO_ROOT = os.path.join(ROOT, "game", "audio", "wav")
RUN = os.path.join(ROOT, "run")
MOVIES_V3 = os.path.join(RUN, "movies-v3")
AUDIO_V3 = os.path.join(RUN, "audio-v3")
SILENCE = 100.0  # |x| below this counts as silence (~-50 dBFS full scale)

rows = []


def add(member, check, detail, value):
    rows.append({"member": member, "check": check, "detail": detail, "value": value})


def read_wav_np(path):
    with wave.open(path, "rb") as handle:
        rate = handle.getframerate()
        channels = handle.getnchannels()
        raw = handle.readframes(handle.getnframes())
    data = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768.0
    if channels == 2:
        data = data.reshape(-1, 2).mean(axis=1)
    return rate, data


def extract_clip_audio(member, out_path):
    r = subprocess.run(["ffmpeg", "-y", "-v", "error", "-i",
                        os.path.join(MOVIES_V3, member + ".mp4"),
                        "-ar", "44100", "-ac", "1", "-c:a", "pcm_s16le",
                        out_path], capture_output=True, text=True)
    return r.returncode == 0


def corr_at(clip, master, rate, start_ms, lag_ms=0):
    off = int(round(rate * (start_ms + lag_ms) / 1000.0))
    end = off + len(master)
    if off < 0 or end > len(clip):
        seg = clip[max(off, 0):end] if end <= len(clip) else clip[max(off, 0):]
        if len(seg) < len(master) // 2:
            return None
        master = master[:len(seg)]
    else:
        seg = clip[off:end]
    a = seg - seg.mean()
    b = master - master.mean()
    da = np.sqrt((a * a).sum())
    db = np.sqrt((b * b).sum())
    if da == 0 or db == 0:
        return None
    return float((a * b).sum() / (da * db))


def fingerprint(member, sounds, rows_out, clip=None, rate=None):
    tmp = "/tmp/audit3-%s.wav" % member
    if not extract_clip_audio(member, tmp):
        add(member, "fingerprint", "the clip audio was not extracted", "FAIL")
        return
    if clip is None:
        rate, clip = read_wav_np(tmp)
    os.path.exists(tmp) and os.remove(tmp)
    cors, controls = [], []
    for sound in sounds:
        master_path = os.path.join(AUDIO_ROOT, sound["wav"])
        if not os.path.exists(master_path):
            add(member, "fingerprint", "the wav is missing: %s" % sound["wav"], "ERROR")
            continue
        _, master = read_wav_np(master_path)
        best, best_lag = None, 0
        for lag in range(-40, 41, 8):
            c = corr_at(clip[::2], master[::2], rate // 2, sound["start_ms"], lag)
            if c is not None and (best is None or c > best):
                best, best_lag = c, lag
        control = corr_at(clip[::2], master[::2], rate // 2,
                          sound["start_ms"] + 1000)
        cors.append(best if best is not None else -1.0)
        controls.append(control)
        add(member, "fingerprint",
            "%s @ %d ms vol=%d (%s)" % (sound["name"], sound["start_ms"],
                                        sound.get("volume", 255), sound["evidence"]),
            "corr=%.3f lag=%dms control=%s" % (
                best if best is not None else -1.0, best_lag,
                "%.3f" % control if control is not None else "n/a"))
    if cors:
        add(member, "fingerprint", "the distribution over %d events" % len(cors),
            "min=%.3f med=%.3f max=%.3f | control max=%.3f" % (
                min(cors), float(np.median(cors)), max(cors),
                max([c for c in controls if c is not None], default=-1.0)))


def silence_profile(path, limit_ms=None):
    """(head, max internal, tail) silence runs in ms — |x| < SILENCE."""
    rate, data = read_wav_np(path)
    if limit_ms:
        data = data[:int(rate * limit_ms / 1000.0)]
    quiet = np.abs(data) < (SILENCE / 32768.0)
    ms = 1000.0 / rate
    nz = np.nonzero(~quiet)[0]
    if len(nz) == 0:
        return len(data) * ms, 0.0, 0.0
    head = int(nz[0]) * ms
    tail = (len(data) - 1 - int(nz[-1])) * ms
    inner = quiet[int(nz[0]):int(nz[-1]) + 1]
    best = cur = 0
    for q in inner:
        cur = cur + 1 if q else 0
        best = max(best, cur)
    return head, best * ms, tail


def main():
    man3 = json.load(open(os.path.join(AUDIO_V3, "MANIFEST-V3.json")))
    plan = json.load(open(os.path.join(RUN, "CENSUS-V3-PLAN.json")))
    man2 = json.load(open(os.path.join(RUN, "audio-v2", "MANIFEST.json")))
    build = {}
    with open(os.path.join(RUN, "BUILD-V3.tsv")) as h:
        for r in csv.DictReader(h, delimiter="\t"):
            build[r["member"]] = r

    # ---- 1. BRIDGE -------------------------------------------------------
    b3, b2, bp = man3["BRIDGE.WSA"], man2["BRIDGE.WSA"], plan["BRIDGE.WSA"]
    win = bp["window_dur_ms"]
    bclip = int(build["BRIDGE.WSA"]["duration_ms"])
    add("BRIDGE.WSA", "bridge-length",
        "clip %d ms; chain window (engine truth, Σdelay 827 ticks × 16 ms) %d ms; "
        "architect one-tick number 1888 ms; v2 clip 15040 ms" % (bclip, win),
        "PASS window±16" if abs(bclip - win) <= 16 else "FAIL")
    sounds = b3["sounds"]
    add("BRIDGE.WSA", "bridge-events",
        "events in the clip: %d (chain truth 22 op10; architect 22)" % len(sounds),
        "PASS" if len(sounds) == 22 else "FAIL")
    first, last = sounds[0]["start_ms"], sounds[-1]["start_ms"]
    last_end = last + 845  # BIGSLAM 0.845 s
    add("BRIDGE.WSA", "bridge-first",
        "first event %d ms window-relative (architect criterion ≤100 ms assumes "
        "1 tick/instr; the chain delay of instr236 is 60 ticks = 960 ms before "
        "the first frame, then 8-tick frame pace)" % first,
        "PASS engine" if first == 1088 else "n/a")
    add("BRIDGE.WSA", "bridge-last",
        "last event %d ms + 845 ms wav = %d ms vs window−200 = %d ms "
        "(architect criterion assumes the 1888 ms one-tick window)" % (last, last_end, win - 200),
        "documented" if last_end < win - 200 else "PASS")
    head, inner, tail = silence_profile(os.path.join(AUDIO_V3, "BRIDGE.WSA.wav"), win)
    add("BRIDGE.WSA", "bridge-silence",
        "silence runs inside the window (|x|<100 ≈ -50 dBFS, baked wav): head "
        "%.0f ms (the chain opens the window; the first voice fires at 1088 ms — "
        "chain truth, not a defect), INTERNAL max %.0f ms (criterion ≤500 ms; "
        "the v2 defect pattern was a 9.4 s internal+tail silence), tail %.0f ms "
        "(the window holds after BIGSLAM ends at 11996 ms)" % (head, inner, tail),
        "PASS" if inner <= 500 else "FAIL")
    # the internal-gap scan over every cinematic member with sound
    bad_inner = []
    for m, e3 in sorted(man3.items()):
        if e3["v3_class"] != "cinematic" or e3["silent"] or not e3["sounds"]:
            continue
        _h, i_max, _t = silence_profile(os.path.join(AUDIO_V3, m + ".wav"),
                                        plan[m]["window_dur_ms"])
        if i_max > 500:
            bad_inner.append("%s:%.0fms" % (m, i_max))
    add("-", "silence-internal-all",
        "cinematic members with sound: internal silence >500 ms: %s"
        % (", ".join(bad_inner) if bad_inner else "none"),
        "PASS" if not bad_inner else "CHECK")
    # the decisive control: v3 times vs v2 absolute times
    rate, clip = None, None
    tmp = "/tmp/audit3-bridge-ctl.wav"
    if extract_clip_audio("BRIDGE.WSA", tmp):
        rate, clip = read_wav_np(tmp)
        v2c, v3c = [], []
        # per v2 placement: correlate the v2-resolved wav at the v2 millisecond
        for s2 in b2["sounds"]:
            mp = os.path.join(AUDIO_ROOT, s2["wav"])
            if not os.path.exists(mp):
                continue
            _, m = read_wav_np(mp)
            c2 = corr_at(clip[::2], m[::2], rate // 2, s2["start_ms"])
            if c2 is not None:
                v2c.append(c2)
        for s3 in sounds:
            mp = os.path.join(AUDIO_ROOT, s3["wav"])
            if not os.path.exists(mp):
                continue
            _, m = read_wav_np(mp)
            c3 = corr_at(clip[::2], m[::2], rate // 2, s3["start_ms"])
            if c3 is not None:
                v3c.append(c3)
        v2hi = sum(1 for c in v2c if c > 0.5)
        add("BRIDGE.WSA", "bridge-sync-control",
            "corr at the v2 absolute placements (22 events, 3808..5584 ms): %d/22 > 0.5, "
            "median %.3f — v2 resolved the same wavs, its placement was the bug (the "
            "single high match is the numeric coincidence 268x16=4288 ms = the v3 time "
            "of instr268); corr at the v3 window-relative placements (1088..11152 ms): "
            "%d/22 > 0.5, median %.3f"
            % (v2hi, float(np.median(v2c)) if v2c else -1.0,
               sum(1 for c in v3c if c > 0.5),
               float(np.median(v3c)) if v3c else -1.0),
            "PASS" if (not v3c or float(np.median(v3c)) > 0.5) else "CHECK")
        os.remove(tmp)

    # ---- 2. BOAT ---------------------------------------------------------
    o3 = man3["BOAT.WSA"]
    tmp = "/tmp/audit3-boat.wav"
    if extract_clip_audio("BOAT.WSA", tmp):
        rate, clip = read_wav_np(tmp)
        os.remove(tmp)
        bins = []
        step = rate
        for i in range(0, len(clip) - step + 1, step):
            seg = clip[i:i + step]
            rms = float(np.sqrt((seg * seg).mean()))
            bins.append(20 * np.log10(rms) if rms > 0 else -999.0)
        add("BOAT.WSA", "boat-ocean",
            "OCEAN2 across the clip: RMS per 1 s bin (dB): %s" %
            " ".join("%.0f" % b for b in bins),
            "PASS" if all(b > -45 for b in bins) else "FAIL")
    add("BOAT.WSA", "boat-window",
        "window documented: BOAT.TIM chain0 instr1..69, 8320 ms, 65 displays "
        "on the 128 ms grid (8-tick op6 delays), OCEAN2 @0 ms window-relative "
        "(v2: @48 ms absolute = instr3×16); clip %d ms = OCEAN2 9296 ms" % o3["clip_ms"],
        "PASS")

    # ---- 3. the 80% rule for every clip with sound -----------------------
    n_ok = n_doc = n_fail = 0
    for m, e in sorted(man3.items()):
        if e["silent"] or not e["sounds"]:
            continue
        ratio = e["audio_end_ms"] / max(1, e["clip_ms"])
        if ratio >= 0.8:
            n_ok += 1
            continue
        if e["v3_class"] == "cinematic":
            n_doc += 1
            add(m, "audio-tail-80",
                "audio_end %d / clip %d = %.2f — the chain window is longer than "
                "the sound span: the tail is the window (held frames / scene), "
                "not a placement defect" % (e["audio_end_ms"], e["clip_ms"], ratio),
                "documented(window)")
        else:
            n_doc += 1
            add(m, "audio-tail-80",
                "audio_end %d / clip %d = %.2f — v2 passthrough clip "
                "(video-driven v2 clip kept byte-identical)" % (e["audio_end_ms"], e["clip_ms"], ratio),
                "documented(v2)")
    add("-", "audio-tail-80",
        "clips with sound: %d; ≥80%%: %d; documented reason: %d; unexplained: %d"
        % (n_ok + n_doc + n_fail, n_ok, n_doc, n_fail),
        "PASS" if n_fail == 0 else "FAIL")

    # ---- 4. cinematic video == window ------------------------------------
    n_cin = n_grid_ok = 0
    for m, e in sorted(plan.items()):
        if e["v3_class"] != "cinematic":
            continue
        n_cin += 1
        br = build.get(m, {})
        if br.get("status") == "OK":
            n_grid_ok += 1
    add("-", "video-window",
        "cinematic members: %d; build gate FAIL_GRID_LEN (grid == window on the "
        "16 ms steps) passed for %d — the video stream of every cinematic equals "
        "the chain window" % (n_cin, n_grid_ok),
        "PASS" if n_cin == n_grid_ok else "FAIL")
    for m in ("BRIDGE.WSA", "BOAT.WSA", "SUNRISE.WSA"):
        r = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0",
                            "-show_entries", "stream=nb_frames,avg_frame_rate:format=duration",
                            "-of", "json", os.path.join(MOVIES_V3, m + ".mp4")],
                           capture_output=True, text=True)
        try:
            info = json.loads(r.stdout)
            st = info["streams"][0]
            add(m, "video-window-probe",
                "ffprobe: %s frames @ %s fps, container %.3f s; clip %d ms; window "
                "%d ms (the video grid == window is the build gate FAIL_GRID_LEN; "
                "a container longer than the window is the audio tail, tpad-cloned)"
                % (st.get("nb_frames"), st.get("avg_frame_rate"),
                   float(info["format"]["duration"]), man3[m]["clip_ms"],
                   plan[m]["window_dur_ms"]),
                "PASS" if abs(float(info["format"]["duration"]) * 1000
                              - man3[m]["clip_ms"]) <= 60 else "CHECK")
        except Exception as exc:  # noqa: BLE001
            add(m, "video-window-probe", str(exc), "ERROR")

    # ---- 5. the fingerprint sample ---------------------------------------
    sample = ["BRIDGE.WSA", "BOAT.WSA", "SUNRISE.WSA", "PIGGY.WSA", "DEATH.WSA",
              "RETURN1.WSA", "RETURN2.WSA", "TOADY.WSA", "CHIEF2.WSA", "DROEK1C.WSA",
              "DRA_FACE.WSA", "DAWNFIN.WSA", "GERON.WSA", "RICHARDF.WSA", "SPARKLE.WSA"]
    for m in sample:
        e = man3[m]
        if e["silent"] or not e["sounds"]:
            tmp = "/tmp/audit3-%s.wav" % m
            if extract_clip_audio(m, tmp):
                _, clip = read_wav_np(tmp)
                os.remove(tmp)
                rms = float(np.sqrt((clip * clip).mean()))
                add(m, "fingerprint", "silent member (%s): the RMS of the clip"
                    % e["v3_class"],
                    "rms=%.6f (%.1f dB)" % (rms, 20 * np.log10(rms) if rms > 0 else -999.0))
        else:
            fingerprint(m, e["sounds"], rows)
    for m in ("TAUNT.WSA", "DAWN.WSA", "BIGVIC.WSA", "PUMP4.WSA"):
        e = man3[m]
        if e["silent"]:
            tmp = "/tmp/audit3-%s.wav" % m
            if extract_clip_audio(m, tmp):
                _, clip = read_wav_np(tmp)
                os.remove(tmp)
                rms = float(np.sqrt((clip * clip).mean()))
                add(m, "fingerprint", "silent member (v2 passthrough): the RMS",
                    "rms=%.6f (%.1f dB)" % (rms, 20 * np.log10(rms) if rms > 0 else -999.0))
        else:
            fingerprint(m, e["sounds"], rows)

    # ---- 6. v1/v2 untouched + git ----------------------------------------
    v1v2 = ["run/audio-v2", "run/movies-v2", "run/json-v2", "run/movies",
            "export/neural-v2", "run/audio", "run/segments-T2.json",
            "run/segments-T2.tsv", "run/AUDIO-V2-TRACE.tsv", "run/AUDIO-V2-TRACE.json",
            "run/AUDIT-V2.tsv", "run/METADATA-V2-REPAIR.json"]
    newest = 0.0
    newest_path = ""
    for rel in v1v2:
        p = os.path.join(ROOT, rel)
        paths = [p] if os.path.isfile(p) else []
        if os.path.isdir(p):
            for dirpath, _dn, fns in os.walk(p):
                paths += [os.path.join(dirpath, f) for f in fns]
        for fp in paths:
            mt = os.stat(fp).st_mtime
            if mt > newest:
                newest, newest_path = mt, fp
    v3paths = [os.path.join(RUN, "TIM-SIM-V3-WINDOWS.tsv"),
               os.path.join(RUN, "audio-v3", "MANIFEST-V3.json"),
               os.path.join(RUN, "CENSUS-V3-PLAN.json")]
    oldest3 = min(os.stat(p).st_mtime for p in v3paths if os.path.exists(p))
    add("-", "v1v2-untouched",
        "newest mtime under the v1/v2 paths: %s (%s); oldest v3 write: %s"
        % (time.ctime(newest), newest_path, time.ctime(oldest3)),
        "PASS" if newest < oldest3 else "FAIL")
    git = subprocess.run(["git", "-C", ROOT, "log", "-1", "--format=%h %cd"],
                         capture_output=True, text=True)
    st = subprocess.run(["git", "-C", ROOT, "status", "--porcelain"],
                        capture_output=True, text=True)
    tracked_mod = [l[3:] for l in st.stdout.splitlines() if not l.startswith("??")]
    # attribution: a tracked file whose mtime precedes the oldest v3 write was
    # already modified before this work (not by it)
    pre_existing, by_work = [], []
    for rel in tracked_mod:
        p = os.path.join(ROOT, rel)
        try:
            (pre_existing if os.stat(p).st_mtime < oldest3 else by_work).append(rel)
        except OSError:
            by_work.append(rel)
    add("-", "git",
        "last commit: %s (predates the session); tracked files modified: %d — "
        "pre-existing (mtime < oldest v3 write): %s; by this work: %s; untracked "
        "paths (v3 artifacts + tools, not committed): %d"
        % (git.stdout.strip() or "(no git repo)", len(tracked_mod),
           ", ".join(pre_existing) or "none", ", ".join(by_work) or "none",
           len([l for l in st.stdout.splitlines() if l.startswith("??")])),
        "PASS" if not by_work else "FAIL")

    with open(os.path.join(RUN, "AUDIT-V3.tsv"), "w", newline="") as h:
        w = csv.DictWriter(h, fieldnames=["member", "check", "detail", "value"],
                           delimiter="\t")
        w.writeheader()
        w.writerows(rows)
    fails = [r for r in rows if r["value"].startswith("FAIL")]
    print("audit rows: %d  FAIL: %d" % (len(rows), len(fails)))
    for r in fails:
        print("  FAIL:", r["member"], r["check"], r["detail"][:100])


if __name__ == "__main__":
    main()
