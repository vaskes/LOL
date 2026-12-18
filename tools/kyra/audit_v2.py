#!/usr/bin/env python3
"""audit_v2.py -- T5: the content self-audit and the regression of the
v2 build.  Structural validation is not acceptance (the rule of the
ticket): this audit measures the CONTENT -- is the right sound at the
right millisecond in the clip, or is the silence really silence.

The checks:

  1. the regression BIGVIC: the v1 clip held 6368 ms of glued audio;
     the v2 clip must be silent (the 16 sounds of the window are
     trigger sounds of the monster functions without a timing -- they
     are candidates, not placements) and 1BOLTC must be RESOLVED (the
     v1 export lost its path: file=""; the wav exists in the tree);
  2. the regression BOAT: the sound of the chain (OCEAN2 at 48 ms,
     TIM:BOAT.TIM:chain0:instr3:op25:ext14:sfx47) must be in the clip
     at its millisecond; ROWBOAT1 must be in the named candidates
     (it belongs to the window of WATER2.WSA, 11 trigger call sites,
     not to BOAT);
  3. the fingerprint of a sample of clips across the categories: the
     audio of the clip (extracted from the mp4, AAC included) is
     cross-correlated with every expected wav at its start_ms (lag
     scan +-40 ms) and against a control offset (+1000 ms); silent
     members are measured by their RMS;
  4. the listening list for the operator (10-15 members across the
     categories).

Deliverable: run/AUDIT-V2.tsv (one row per check) +
run/AUDIT-V2-LISTEN.tsv (the listening list).  Nothing outside run/
is written.
"""

import csv
import json
import os
import subprocess
import wave

import numpy as np

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
AUDIO_ROOT = os.path.join(ROOT, "game/audio/wav")
MOVIES_V2 = os.path.join(ROOT, "run/movies-v2")
AUDIO_V2 = os.path.join(ROOT, "run/audio-v2")
RUN_DIR = os.path.join(ROOT, "run")

SAMPLE = {
    "tim": ["BOAT.WSA", "WESTWOOD.WSA", "SUNRISE.WSA", "PIGGY.WSA",
            "DEATH.WSA", "RETURN1.WSA", "RETURN2.WSA", "TOADY.WSA"],
    "script-parts": ["CHIEF2.WSA", "DROEK1C.WSA", "DRA_FACE.WSA"],
    "E2-candidates": ["BIGVIC.WSA", "PUMP4.WSA", "TAUNT.WSA"],
    "E1-silent": ["DAWN.WSA", "FRANK.WSA", "GERIM1.WSA"],
}

# the listening list for the operator: 15 members across the categories
# (the ticket asks for 10-15; the fingerprint covers the 17 above)
LISTEN = [
    ("tim", "BOAT.WSA"), ("tim", "WESTWOOD.WSA"), ("tim", "SUNRISE.WSA"),
    ("tim", "PIGGY.WSA"), ("tim", "DEATH.WSA"), ("tim", "TOADY.WSA"),
    ("script-parts", "CHIEF2.WSA"), ("script-parts", "DROEK1C.WSA"),
    ("script-parts", "DRA_FACE.WSA"),
    ("E2-candidates", "BIGVIC.WSA"), ("E2-candidates", "PUMP4.WSA"),
    ("E2-candidates", "TAUNT.WSA"),
    ("E1-silent", "DAWN.WSA"), ("E1-silent", "FRANK.WSA"),
    ("E1-silent", "GERIM1.WSA"),
]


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
                        os.path.join(MOVIES_V2, member + ".mp4"),
                        "-ar", "44100", "-ac", "1", "-c:a", "pcm_s16le",
                        out_path], capture_output=True, text=True)
    return r.returncode == 0


def corr_at(clip, master, rate, start_ms, lag_ms=0):
    """the correlation of the master against the clip at start_ms+lag."""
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


def fingerprint(member, manifest_row, trace_row, rows):
    """the cross-correlation of every expected sound of a member."""
    tmp = "/tmp/audit-%s.wav" % member
    if not extract_clip_audio(member, tmp):
        rows.append({"member": member, "check": "fingerprint",
                     "detail": "FAIL: the clip audio was not extracted",
                     "value": ""})
        return
    rate, clip = read_wav_np(tmp)
    os.remove(tmp)
    for sound in manifest_row["sounds"]:
        master_path = os.path.join(AUDIO_ROOT, sound["wav"])
        if not os.path.exists(master_path):
            rows.append({"member": member, "check": "fingerprint",
                         "detail": "ERROR: the wav is missing: %s" % sound["wav"],
                         "value": ""})
            continue
        _, master = read_wav_np(master_path)
        # decimate by 2 (the correlation on 44.1 kHz of long sounds is
        # slow and the AAC does not change the shape at this scale)
        best = None
        best_lag = 0
        for lag in range(-40, 41, 8):
            c = corr_at(clip[::2], master[::2], rate // 2,
                        sound["start_ms"], lag)
            if c is not None and (best is None or c > best):
                best = c
                best_lag = lag
        control = corr_at(clip[::2], master[::2], rate // 2,
                          sound["start_ms"] + 1000)
        rows.append({"member": member, "check": "fingerprint",
                     "detail": "%s @ %d ms (%s)" % (sound["name"], sound["start_ms"],
                                                    sound["evidence"]),
                     "value": "corr=%.3f lag=%dms control=%s" % (
                         best if best is not None else -1.0, best_lag,
                         "%.3f" % control if control is not None else "n/a")})


def main():
    manifest = json.load(open(os.path.join(AUDIO_V2, "MANIFEST.json")))
    trace = json.load(open(os.path.join(RUN_DIR, "AUDIO-V2-TRACE.json")))["trace"]
    with open(os.path.join(RUN_DIR, "AUDIO-V2-CANDIDATES.tsv")) as handle:
        candidates = list(csv.DictReader(handle, delimiter="\t"))
    rows = []

    # ---- 1. the regression BIGVIC
    bigvic = manifest["BIGVIC.WSA"]
    one_bolt = [c for c in trace["BIGVIC.WSA"]["candidates"] if c.get("name") == "1BOLTC"]
    one_bolt_file = os.path.join(AUDIO_ROOT, "sfx/voc.pak/1BOLTC.wav")
    rows.append({"member": "BIGVIC.WSA", "check": "regression",
                 "detail": "the v2 clip is silent (no glue): silent=%d n_sounds=%d clip_ms=%d"
                           % (bigvic["silent"], bigvic["n_sounds"], bigvic["clip_ms"]),
                 "value": "PASS" if bigvic["silent"] and bigvic["n_sounds"] == 0 else "FAIL"})
    rows.append({"member": "BIGVIC.WSA", "check": "regression",
                 "detail": "1BOLTC resolved: candidates=%d wav-exists=%s (%s)"
                           % (len(one_bolt), os.path.exists(one_bolt_file),
                              one_bolt[0]["evidence"] if one_bolt else ""),
                 "value": "PASS" if one_bolt and os.path.exists(one_bolt_file) else "FAIL"})

    # ---- 2. the regression BOAT
    boat = manifest["BOAT.WSA"]
    boat_ocean = [s for s in boat["sounds"] if s["name"] == "OCEAN2"]
    rows.append({"member": "BOAT.WSA", "check": "regression",
                 "detail": "the sound of the chain in the manifest: %s"
                           % (boat_ocean[0] if boat_ocean else "MISSING"),
                 "value": "PASS" if boat_ocean and boat_ocean[0]["start_ms"] == 48 else "FAIL"})
    rowboat = [c for c in candidates if c.get("name") == "ROWBOAT1"]
    rows.append({"member": "BOAT.WSA", "check": "regression",
                 "detail": "ROWBOAT1 in the named candidates: %d site(s), members=%s"
                           % (len(rowboat), sorted({c["member"] for c in rowboat})),
                 "value": "PASS" if rowboat else "FAIL"})

    # ---- 3. the fingerprint of the sample
    for category, members in SAMPLE.items():
        for member in members:
            row = manifest[member]
            if row["silent"]:
                tmp = "/tmp/audit-%s.wav" % member
                if extract_clip_audio(member, tmp):
                    _, clip = read_wav_np(tmp)
                    os.remove(tmp)
                    rms = float(np.sqrt((clip * clip).mean()))
                    db = 20 * np.log10(rms) if rms > 0 else -999.0
                    rows.append({"member": member, "check": "fingerprint",
                                 "detail": "silent member (%s): the RMS of the clip" % category,
                                 "value": "rms=%.6f (%.1f dB)" % (rms, db)})
            else:
                fingerprint(member, row, trace[member], rows)

    with open(os.path.join(RUN_DIR, "AUDIT-V2.tsv"), "w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=["member", "check", "detail", "value"],
                                delimiter="\t")
        writer.writeheader()
        writer.writerows(rows)

    # ---- 4. the listening list
    listen = []
    for category, member in LISTEN:
        listen.append({"category": category, "member": member,
                       "path": os.path.join(MOVIES_V2, member + ".mp4"),
                       "clip_ms": manifest[member]["clip_ms"],
                       "n_sounds": manifest[member]["n_sounds"],
                       "silent": manifest[member]["silent"]})
    with open(os.path.join(RUN_DIR, "AUDIT-V2-LISTEN.tsv"), "w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=["category", "member", "path",
                                                    "clip_ms", "n_sounds", "silent"],
                                delimiter="\t")
        writer.writeheader()
        writer.writerows(listen)

    fails = [r for r in rows if r["value"] == "FAIL" or r["detail"].startswith(("FAIL", "ERROR"))]
    print("audit rows: %d   fails: %d" % (len(rows), len(fails)))
    for r in rows:
        print("%-14s %-12s %-8s %s | %s" % (r["member"], r["check"], r["value"],
                                            r["detail"][:90], r["value"]))
    print("listening list: run/AUDIT-V2-LISTEN.tsv (%d members)" % len(listen))


if __name__ == "__main__":
    main()