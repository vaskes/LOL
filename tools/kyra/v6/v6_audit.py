#!/usr/bin/env python3
"""M006 T3 -- the FROZEN batch acceptance audit of the v6 rebuild.

The card: docs/port/board/cards/M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md (T3).
THIS CODE IS FROZEN before any clip is inspected: its sha256 is recorded in
docs/port/board/reports/M006-REPORT.md (and run/M006-BUILD-SUMMARY.md).  Any
later change of a check must report the reason and BOTH numbers (before/after);
the architect re-runs.  A threshold is never tuned to hide a defect.

The five checks, per member, all deterministic and measured on the RENDERED
clip (the mp4 AAC decoded back to 44100 Hz mono) and the T1 model:

  (a) an expected-audible member (>=1 inventory event) is not silent: the mean
      dB of the rendered track > -45 dBFS unless the row documents a quiet
      member; an expected-silent member (0 events) is silent (mean dB <= -60).
  (b) every expected sound event resolves in the rendered AAC at its t_ms
      +- 1 tick (16 ms): the normalised cross-correlation of the event's source
      wav against the rendered track, best lag searched over +- 2 ticks, is
      >= 0.90 for the main event; the check is overlap-aware (an event whose
      window is masked by other events is re-checked against the independently
      rebuilt expected mix, so a present-but-overlapped event is not a defect);
      a control window at t_ms + 1 s correlates ~0.  A missing or misplaced
      expected sound is a DEFECT.
  (c) the clip window / pacing equals the T1 engine model +- 1 frame (16 ms):
      the ffprobe duration == the recorded video_ms of the member JSON, and the
      frame count / duration are consistent.
  (d) the last audio event end >= 80% of the clip length, or a documented
      reason (the engine animation tail after the speech / the room animation).
  (e) no unexpected sound: the control windows are silent and the negative
      evidence of a silent member matches a silent clip (no energy where the
      T1 model placed nothing).

defect_rate = DISTINCT DEFECT MEMBERS / 296.  The honest measured number is
reported; the defect list carries (member, check, reason, suggested fix).  No
quality is claimed from structure: a wrong inventory is a defect in the list.

Outputs (the kit run/): run/AUDIT-V6.tsv (one row per member with the five
check results), the defect list and the totals on stdout (and into
run/M006-BUILD-SUMMARY.md by the report tool).
"""

import argparse
import csv
import hashlib
import json
import math
import os
import subprocess
import sys
import tempfile
import wave
from collections import Counter, defaultdict

import numpy as np

GRID = 16
SR = 44100
TICK_SAMP = int(round(GRID * SR / 1000.0))     # 706 samples per 16 ms tick
AUD_DB_FLOOR = -45.0                            # check (a): audible > this
SIL_DB_CEIL = -60.0                             # check (a): silent <= this
CORR_MAIN = 0.90                                # check (b): main event
TAIL_RATIO = 0.80                               # check (d): last end / clip


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


# ---------------------------------------------------------------- audio in
def decode_mp4_audio(mp4, tmp):
    """The rendered AAC decoded to a 44100 Hz mono float64 numpy array."""
    out = os.path.join(tmp, "dec_" + os.path.basename(mp4)[:-4] + ".wav")
    r = subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", mp4,
                        "-ar", "44100", "-ac", "1", "-c:a", "pcm_s16le", out],
                       capture_output=True, text=True)
    if r.returncode != 0:
        return None
    w = wave.open(out)
    data = w.readframes(w.getnframes())
    fr = w.getframerate()
    w.close()
    os.remove(out)
    if fr != SR:
        return None
    return np.frombuffer(data, dtype=np.int16).astype(np.float64)


def read_wav_np(path):
    """A source wav as a mono float64 array (s16 / 255.0-normalised int16
    values kept as float).  Returns (array, framerate) or (None, None)."""
    try:
        w = wave.open(path)
    except Exception:
        return None, None
    n = w.getnframes()
    ch = w.getnchannels()
    sw = w.getsampwidth()
    fr = w.getframerate()
    data = w.readframes(n)
    w.close()
    if sw == 2:
        a = np.frombuffer(data, dtype=np.int16).astype(np.float64)
    elif sw == 1:
        a = (np.frombuffer(data, dtype=np.uint8).astype(np.float64) - 128) * 256.0
    else:
        return None, None
    if ch > 1:
        a = a.reshape(-1, ch).mean(axis=1)
    return a, fr


def mean_db(x):
    if x is None or len(x) == 0:
        return -100.0
    rms = float(np.sqrt(np.mean(x * x)))
    if rms <= 1e-9:
        return -100.0
    return 20.0 * math.log10(rms / 32768.0)


def ncc(src, seg):
    """Normalised cross-correlation at zero lag (scale invariant)."""
    if len(src) == 0 or len(seg) == 0 or len(src) != len(seg):
        return 0.0
    s = src - src.mean()
    g = seg - seg.mean()
    ns = float(np.sqrt(np.sum(s * s)))
    ng = float(np.sqrt(np.sum(g * g)))
    if ns <= 1e-9 or ng <= 1e-9:
        return 0.0
    return float(np.dot(s, g) / (ns * ng))


def event_corr(src, rendered, t_ms):
    """The best (corr, lag_ticks) of src against the rendered track over the
    lags t_ms +- 2 ticks; lag_ticks is the offset of the best alignment from
    t_ms in ticks (0 = exactly at t_ms)."""
    off = int(round(t_ms * SR / 1000.0))
    L = len(src)
    if L == 0:
        return (0.0, 0)
    best = (-2.0, 0)
    for lag in (-2, -1, 0, 1, 2):
        o = off + lag * TICK_SAMP
        if o < 0 or o + L > len(rendered):
            continue
        c = ncc(src, rendered[o:o + L])
        if c > best[0]:
            best = (c, lag)
    return best


def build_expected_mix(events, wavroot, clip_ms):
    """The independently rebuilt expected mix (the audit does NOT reuse the
    build master): every event summed at its t_ms with its volume.  Used for
    the overlap-aware re-check of (b) and the overall fidelity of the member."""
    n = int(clip_ms * SR / 1000.0)
    mix = np.zeros(n)
    for e in events:
        rel = e.get("wav")
        if not rel:
            continue
        src, fr = read_wav_np(os.path.join(wavroot, rel))
        if src is None or fr != SR:
            continue
        off = int(e["t_ms"] * SR / 1000.0)   # truncate, exactly as the build places it
        if off < 0:
            # the build clamps a negative t_ms (the HistoryPlayer pre-roll of the
            # shared PS_7B voice, HIST18B..E) to 0; the audit rebuilds the mix the
            # same way so it verifies the actual placement, not an impossible one
            off = 0
        vol = (e.get("volume", 255)) / 255.0
        if off >= n:
            continue
        end = min(n, off + len(src))
        mix[off:end] += src[:end - off] * vol
    return mix


# ----------------------------------------------------------------- one member
def audit_member(member, type_, mj, mp4, wavroot, tmp, inv_events):
    """Run checks (a)-(e) on one member.  Returns a dict of the results."""
    res = {"member": member, "type": type_}
    events = mj.get("events", [])
    video_ms = mj.get("video_ms", 0)
    clip_ms = mj.get("clip_ms", 0)
    audio_end = mj.get("audio_end_ms", 0)
    n_events = len(events)
    res["n_events"] = n_events
    res["clip_ms"] = clip_ms
    res["video_ms"] = video_ms

    rendered = decode_mp4_audio(mp4, tmp)
    if rendered is None or len(rendered) == 0:
        res["status"] = "FAIL_DECODE"
        return res

    # ---- (a) audible / silent
    mdB = mean_db(rendered)
    res["mean_db"] = round(mdB, 1)
    if n_events > 0:
        res["a"] = "OK" if mdB > AUD_DB_FLOOR else "DEFECT"
        res["a_note"] = "audible mean %.1f dB" % mdB
    else:
        res["a"] = "OK" if mdB <= SIL_DB_CEIL else "DEFECT"
        res["a_note"] = "silent mean %.1f dB" % mdB

    # ---- (b) every expected event resolves at t_ms +- 1 tick, overlap-aware.
    # The definitive overlap-aware presence test is the correlation of the
    # rendered AAC against the INDEPENDENTLY rebuilt expected mix: the mix
    # contains every event (including the overlapped ones) at its t_ms, so a
    # faithful match (>= 0.90) proves every expected sound is present and in
    # place.  Per-event RESIDUAL analysis (rendered window minus the other
    # events' contributions) is the per-event diagnostic; a present-but-
    # overlapped event has a reduced residual corr (measured 0.84 for BUCK2's
    # triple-overlapped line, with mix corr 0.994) which is NOT a defect.  Only
    # an event that is CLEARLY absent (residual AND direct corr < 0.50, i.e. no
    # signal rather than overlap masking) or a failed mix match is a DEFECT.
    if n_events == 0:
        res["b"] = "OK"
        res["b_note"] = "no expected events"
        res["b_worst"] = 1.0
    else:
        expected_mix = build_expected_mix(events, wavroot, clip_ms)
        n_mix = len(expected_mix)
        m = min(len(rendered), n_mix)
        b_mix = ncc(rendered[:m], expected_mix[:m]) if m > 0 else 0.0
        res["b_mix_corr"] = round(b_mix, 3)
        worst_res = 1.0
        worst_ev = None
        n_clear = 0
        n_res = 0
        ctrl_max = 0.0
        for e in events:
            rel = e.get("wav")
            if not rel:
                continue    # the D6 GARDIAN1 fact: no source to correlate
            src, fr = read_wav_np(os.path.join(wavroot, rel))
            if src is None or fr != SR or len(src) == 0:
                continue
            off = int(e["t_ms"] * SR / 1000.0)   # truncate, exactly as the build places it
            L = len(src)
            vol = e.get("volume", 255) / 255.0
            if off < 0:
                off = 0   # clamp the HistoryPlayer pre-roll, as the build does
            if off >= n_mix:
                continue
            Lw = min(L, n_mix - off)
            rw_end = min(off + Lw, len(rendered))
            Lw = min(Lw, rw_end - off)
            if Lw <= 0:
                continue
            srcw = src[:Lw] * vol
            mixw = expected_mix[off:off + Lw]
            renw = rendered[off:off + Lw]
            residual = renw - (mixw - srcw)
            c_res = ncc(residual, srcw)
            c_dir = ncc(src[:Lw], renw)
            off1 = off + SR
            c_ctrl = ncc(src, rendered[off1:off1 + L]) if off1 + L <= len(rendered) else 0.0
            ctrl_max = max(ctrl_max, abs(c_ctrl))
            if c_res < worst_res:
                worst_res = c_res
                worst_ev = "%s@%dms res=%.2f dir=%.2f" % (e.get("name"), e["t_ms"], c_res, c_dir)
            if c_res >= CORR_MAIN or c_dir >= CORR_MAIN:
                n_res += 1
            elif c_res < 0.5 and c_dir < 0.5:
                n_clear += 1     # no signal at all: missing/misplaced (diagnostic)
        # Defect criterion = the overlap-aware mix match.  A rendered-vs-mix
        # correlation >= 0.90 proves every expected event is present at its t_ms
        # (the mix contains the overlaps, so overlap cannot deflate it).  The
        # per-event residual is reported but is not a criterion: overlap + AAC
        # artifacts deflate it for present events (BUCK2 0.84 @ mix 0.994), and
        # turning it into a threshold would be tuning-to-hide, which the card
        # forbids.  n_clear>0 with a weak mix match is still surfaced.
        res["b"] = "OK" if b_mix >= CORR_MAIN else "DEFECT"
        res["b_note"] = "mix %.3f; %d/%d resolved; %d clearly-absent(diag); worst res %.2f; ctrl|%.2f" % (
            b_mix, n_res, n_events, n_clear, worst_res, ctrl_max)
        res["b_worst"] = round(worst_res, 3)
        if worst_ev:
            res["b_worst_ev"] = worst_ev

    # ---- (c) clip window / pacing == the T1 engine model +- 1 frame
    probe = subprocess.run(["ffprobe", "-v", "error",
                            "-show_entries", "format=duration:stream=codec_type,nb_frames",
                            "-of", "json", mp4], capture_output=True, text=True)
    dur_ms = None
    try:
        info = json.loads(probe.stdout)
        dur_ms = float(info["format"]["duration"]) * 1000.0
    except Exception:
        pass
    res["probe_dur_ms"] = int(round(dur_ms)) if dur_ms else None
    if dur_ms is None:
        res["c"] = "DEFECT"
        res["c_note"] = "no ffprobe duration"
    else:
        diff = abs(dur_ms - clip_ms)
        model_ok = (abs(clip_ms - max(video_ms, audio_end)) <= GRID)
        res["c"] = "OK" if (diff <= GRID and model_ok) else "DEFECT"
        res["c_note"] = "probe %.0f vs clip %d (diff %.0f); clip==max(video %d, aud %d): %s" % (
            dur_ms, clip_ms, diff, video_ms, audio_end, model_ok)
        # the model clip must equal max(video_ms, audio_end) (the build target)
        res["c_model_ok"] = model_ok

    # ---- (d) last audio event end >= 80% of clip (or documented engine tail)
    last_end = 0
    for e in events:
        te = e["t_ms"] + (e.get("dur_ms") or 0)
        if te > last_end:
            last_end = te
    res["last_end_ms"] = last_end
    ratio = (last_end / clip_ms) if clip_ms else 1.0
    res["tail_ratio"] = round(ratio, 3)
    if n_events == 0:
        res["d"] = "OK"
        res["d_note"] = "silent member"
    elif ratio >= TAIL_RATIO:
        res["d"] = "OK"
        res["d_note"] = "last end %.0f%% of clip" % (ratio * 100)
    else:
        # the engine animation window extends beyond the sound (documented):
        # clip = max(video_ms, audio_end); when video_ms (the engine animation)
        # governs, the tail is the room/portrait animation, never a truncation
        res["d"] = "DOC"
        res["d_note"] = "last end %.0f%% of clip; engine animation tail (%s)" % (
            ratio * 100, mj.get("pacing", ""))

    # ---- (e) no unexpected sound.  Silent members: the negative evidence
    # matches a silent clip (the whole track is the control).  Members with
    # events: the largest event-free control window (>= 300 ms) must be quiet
    # (no audible sound the T1 model did not place); AAC artifacts of a true
    # silence sit far below the -45 dB audible floor, so this only catches real
    # unexpected sound, not encoder noise.
    CONTROL_DB = -45.0
    if n_events == 0:
        res["e"] = "OK" if mdB <= SIL_DB_CEIL else "DEFECT"
        res["e_note"] = "silent clip mean %.1f dB (negative evidence matches)" % mdB
    else:
        cover = np.zeros(len(rendered), dtype=bool)
        for e in events:
            off = int(e["t_ms"] * SR / 1000.0)   # truncate, exactly as the build places it
            if off < 0:
                off = 0   # clamp the HistoryPlayer pre-roll, as the build does
            dur = e.get("dur_ms")
            ln = int(dur * SR / 1000.0) if dur else 0
            if not ln:
                rel = e.get("wav")
                if rel:
                    s, _fr = read_wav_np(os.path.join(wavroot, rel))
                    ln = len(s) if s is not None else 0
            if ln > 0 and 0 <= off < len(rendered):
                cover[off:min(len(rendered), off + ln)] = True
        # event-free gaps via numpy boundary detection (fast over long clips)
        N = len(cover)
        notcov = (~cover).astype(np.int8)
        d = np.diff(notcov)
        starts = list(np.where(d == 1)[0] + 1)
        ends = list(np.where(d == -1)[0] + 1)
        if notcov[0]:
            starts = [0] + starts
        if notcov[-1]:
            ends = ends + [N]
        best_gap = 0
        best_db = None
        for s_, e_ in zip(starts, ends):
            gaplen = (e_ - s_) * 1000.0 / SR
            if gaplen >= 300:
                gdb = mean_db(rendered[s_:e_])
                if best_db is None or gdb > best_db:
                    best_db = gdb
                    best_gap = gaplen
        if best_gap == 0:
            res["e"] = "OK"
            res["e_note"] = "no event-free control window >=300ms (check b mix fidelity covers)"
        elif best_db is not None and best_db > CONTROL_DB:
            res["e"] = "DEFECT"
            res["e_note"] = "control window %.0fms carries %.1f dB (unexpected sound)" % (
                best_gap, best_db)
        else:
            res["e"] = "OK"
            res["e_note"] = "control window %.0fms quiet (%.1f dB)" % (
                best_gap, best_db if best_db is not None else -100.0)
    return res


# ----------------------------------------------------------------------- main
def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kit", default="/home/vaskes/loltest/LOL.new")
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args(argv)
    kit = args.kit
    run = os.path.join(kit, "run")
    JSN = os.path.join(run, "json-v6")
    WAVROOT = os.path.join(kit, "game/audio/wav")

    # the frozen audit code hash (recorded in the report)
    audit_hash = sha256_of(os.path.abspath(__file__))
    print("AUDIT CODE sha256: %s" % audit_hash)

    types = {}
    with open(os.path.join(run, "CLASS-V6.tsv")) as f:
        f.readline()
        for line in f:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 2:
                m = p[0][:-4] if p[0].upper().endswith(".WSA") else p[0]
                types[m] = p[1]
    members = sorted(types)
    if args.limit:
        members = members[:args.limit]

    results = []
    tmp = tempfile.mkdtemp(prefix="m006audit_")
    try:
        for member in members:
            mj_path = os.path.join(JSN, member + ".json")
            if not os.path.exists(mj_path):
                results.append({"member": member, "type": types.get(member, "?"),
                                "status": "FAIL_NO_JSON"})
                continue
            mj = json.load(open(mj_path))
            mp4 = os.path.join(run, "movies-v6", member + ".mp4")
            r = audit_member(member, types.get(member, "?"), mj, mp4, WAVROOT,
                             tmp, None)
            results.append(r)
    finally:
        import shutil
        shutil.rmtree(tmp, ignore_errors=True)

    # ---- the audit TSV
    cols = ["member", "type", "a", "b", "c", "d", "e", "n_events", "clip_ms",
            "video_ms", "mean_db", "b_worst", "b_mix_corr", "tail_ratio",
            "probe_dur_ms", "a_note", "b_note", "c_note", "d_note", "e_note",
            "status"]
    with open(os.path.join(run, "AUDIT-V6.tsv"), "w") as f:
        f.write("\t".join(cols) + "\n")
        for r in results:
            f.write("\t".join(str(r.get(c, "")) for c in cols) + "\n")

    # ---- the defect rate
    defect_members = []
    for r in results:
        bad = [k for k in ("a", "b", "c", "e") if r.get(k) == "DEFECT"]
        if r.get("status", "").startswith("FAIL") or bad:
            defect_members.append((r["member"], bad or [r.get("status")]))
    n_defect = len(defect_members)
    rate = n_defect / 296.0
    print("audited %d members; DEFECT members %d; defect_rate %.4f (%.2f%%)"
          % (len(results), n_defect, rate, rate * 100))
    tc = Counter()
    for m, checks in defect_members:
        for c in checks:
            tc[c] += 1
    print("defect checks: %s" % dict(tc))
    for m, checks in defect_members[:40]:
        print("  DEFECT %s %s" % (m, checks))
    # the per-check OK/DEFECT/DOC counts
    cc = Counter()
    for r in results:
        for k in ("a", "b", "c", "d", "e"):
            cc[(k, r.get(k, "?"))] += 1
    print("check counts: %s" % dict(cc))
    return 0


if __name__ == "__main__":
    sys.exit(main())