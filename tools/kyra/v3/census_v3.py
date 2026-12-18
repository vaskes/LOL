#!/usr/bin/env python3
"""census_v3.py — M003/T2: re-census of all 296 members on the simulated clock.

For every member of run/audio-v2/MANIFEST.json (296):
  - find its windows in the TIM simulations (op2..op3, member name normalized);
  - class:
      cinematic  — at least one window with a close (op3 / replaced / open-at-tim-end)
                   in a NON-truncated simulation;
      ambient    — windows exist but every one is unclosed in a truncated sim
                   (in-game loop killed by the runaway guard: the scene-length
                   ambient animation, v2 behaviour kept);
      none       — no TIM window at all (script-driven / silent / candidates);
  - for cinematic members build the v3 plan:
      displays: [(t_rel_ms, frame_idx)] from the op6 events (+ the synthetic
                frame0 at window start when initAnimStruct draws it: base
                flags&4 script_tim.cpp:789, LoL flags&7 script_tim.cpp:1258),
                merged, zero-length dropped; the video is the 16 ms grid:
                every display lasts delay/16 grid steps (delays are tick
                multiples, so the grid is exact);
      events:   [(t_rel_ms, wav_rel, volume, kind, evidence)] window-relative;
      video_ms = window duration; clip_ms = max(video_ms, audio_end_ms);
  - for ambient/none members the plan is the v2 passthrough (v2 placements,
    full volume, v2 video delay) — "script-driven: v2 behavior, do not break".

Outputs: run/CENSUS-V3.tsv (one row per member), run/CENSUS-V3-PLAN.json
(the bake plan), run/CENSUS-V3-DIFF.tsv (members where v3 differs from v2).
"""
import json
import os
import struct
import sys
import wave
from collections import OrderedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tim_sim_v3 import ROOT, Sim, WavIndex, load_sfx_pairs, load_tim_data

RUN = os.path.join(ROOT, "run")
TICK = 16


def norm(member):
    return member.upper().replace(".WSA", "")


def wav_dur_ms(rel):
    p = os.path.join(ROOT, "game", "audio", "wav", rel)
    if not os.path.exists(p):
        return None
    with wave.open(p, "rb") as h:
        return int(round(1000.0 * h.getnframes() / h.getframerate()))


def main():
    wavs = WavIndex(ROOT)
    recs, files = load_sfx_pairs(ROOT)
    data = load_tim_data(ROOT)

    manifest = json.load(open(os.path.join(RUN, "audio-v2", "MANIFEST.json")))
    members = sorted(manifest.keys())

    # simulate every TIM once
    sims = OrderedDict()
    for tim in sorted(data):
        s = Sim(tim, data[tim], wavs, recs, files)
        s.run()
        sims[tim] = s
    print("simulated %d TIMs" % len(sims), flush=True)

    # member -> windows (across all TIMs)
    wins_by_member = {}
    for tim, s in sims.items():
        for w in s.windows:
            wins_by_member.setdefault(norm(w["member"]), []).append((tim, s, w))

    plan = OrderedDict()
    rows = []
    diff = []
    for m in members:
        nm = norm(m)
        v2 = manifest[m]
        wins = wins_by_member.get(nm, [])
        # a window with a close is valid even inside a truncated sim: the close
        # (op3 / replacement) happened before the runaway guard; only the
        # close=None windows of truncated sims are the ambient unknowns.
        # Exception: a window that closed only after >20000 loop iterations in
        # a truncated sim is a sim artefact (the random continueLoop factor
        # modelled as 0 turns the scene into an endless loop) — ambient too.
        closed = [(tim, s, w) for (tim, s, w) in wins
                  if w["close"] is not None
                  and not (s.truncated and len(w["frames"]) > 20000)]
        ambient = [(tim, s, w) for (tim, s, w) in wins if (tim, s, w) not in closed]
        entry = {"member": m, "v2_category": v2["category"]}

        if closed:
            # primary window = the longest; the others are documented
            closed.sort(key=lambda tw: (tw[2]["close"] - tw[2]["start"]), reverse=True)
            tim, s, w = closed[0]
            dur = w["close"] - w["start"]
            # displays
            lo_l = (s.cls == "ingame")
            draws_frame0 = (w["flags"] & 7) if lo_l else (w["flags"] & 4)
            disp = []
            if draws_frame0:
                disp.append((0, 0, "initAnimStruct frame0 (script_tim.cpp:%s)"
                             % ("1258" if lo_l else "789")))
            for (t_rel, fidx, ev) in w["frames"]:
                disp.append((t_rel, fidx, ev))
            disp.sort(key=lambda x: x[0])
            # merge: same frame consecutive; duration until next display / window end
            merged = []
            for i, (t_rel, fidx, ev) in enumerate(disp):
                end = disp[i + 1][0] if i + 1 < len(disp) else dur
                if end <= t_rel:
                    continue  # zero-length (killed by op3 at the same ms)
                if merged and merged[-1][1] == fidx:
                    merged[-1] = (merged[-1][0], fidx, merged[-1][2], end)
                else:
                    merged.append((t_rel, fidx, ev, end))
            displays = [{"t_ms": a, "frame": b, "dur_ms": c - a, "evidence": d}
                        for (a, b, d, c) in merged]
            grid = sum(d["dur_ms"] for d in displays) // TICK
            grid_exact = all(d["dur_ms"] % TICK == 0 for d in displays)
            # events
            events = []
            for (t_rel, wav_rel, vol, kind, ev) in w["events"]:
                events.append({"t_ms": t_rel, "wav": wav_rel, "volume": vol,
                               "kind": kind, "evidence": ev})
            audio_end = 0
            missing = []
            for e in events:
                d = wav_dur_ms(e["wav"]) if e["wav"] else None
                if d is None:
                    missing.append(e["wav"] or "?")
                else:
                    audio_end = max(audio_end, e["t_ms"] + d)
            clip = max(dur, audio_end)
            entry.update({
                "v3_class": "cinematic",
                "tim": tim, "window_chain": w["chain"], "window_instr": w["instr"],
                "slot": w["slot"], "window_start_ms": w["start"],
                "window_dur_ms": dur, "video_ms": dur, "clip_ms": clip,
                "audio_end_ms": audio_end, "n_sounds": len(events),
                "n_displays": len(displays), "grid_steps": grid, "grid_exact": grid_exact,
                "end_kind": ("replaced" if w.get("replaced") else
                             "open-at-tim-end" if w.get("open_at_end") else "op3"),
                "n_other_windows": len(closed) - 1,
                "other_windows": ["%s:chain%d:instr%d %d..%d ms"
                                  % (t2, w2["chain"], w2["instr"], w2["start"], w2["close"])
                                  for (t2, s2, w2) in closed[1:]],
                "missing_wav": missing,
                "displays": displays, "events": events,
                "v2_n_sounds": v2["n_sounds"], "v2_clip_ms": v2["clip_ms"],
                "v2_video_ms": v2["video_ms"], "v2_delay_ms": v2["delay_ms"],
            })
            if (v2["category"] != "tim" or v2["n_sounds"] != len(events)
                    or v2["clip_ms"] != clip):
                diff.append((m, "cinematic", v2["category"], v2["n_sounds"],
                             len(events), v2["clip_ms"], clip))
        elif ambient:
            tim, s, w = ambient[0]
            note = ("window open in truncated sim (ambient loop)" if w["close"] is None
                    else "window closed only after >20000 loop iterations in a truncated sim")
            entry.update({
                "v3_class": "ambient", "tim": tim,
                "window_instr": w["instr"], "window_start_ms": w["start"],
                "note": note + "; v2 passthrough",
                "n_other_windows": len(ambient) - 1,
                "v2_n_sounds": v2["n_sounds"], "v2_clip_ms": v2["clip_ms"],
            })
            if v2["category"] != "tim":
                diff.append((m, "ambient-v2kept", v2["category"], v2["n_sounds"],
                             v2["n_sounds"], v2["clip_ms"], v2["clip_ms"]))
        else:
            entry.update({
                "v3_class": "none",
                "note": "no TIM window; v2 passthrough",
                "v2_n_sounds": v2["n_sounds"], "v2_clip_ms": v2["clip_ms"],
            })
        plan[m] = entry
        rows.append({k: v for k, v in entry.items()
                     if k not in ("displays", "events", "other_windows")})

    with open(os.path.join(RUN, "CENSUS-V3-PLAN.json"), "w") as f:
        json.dump(plan, f, indent=1)
    fields = list(rows[0].keys())
    with open(os.path.join(RUN, "CENSUS-V3.tsv"), "w") as f:
        f.write("\t".join(fields) + "\n")
        for r in rows:
            f.write("\t".join(str(r.get(k, "")) for k in fields) + "\n")
    with open(os.path.join(RUN, "CENSUS-V3-DIFF.tsv"), "w") as f:
        f.write("member\tv3_class\tv2_category\tv2_n_sounds\tv3_n_sounds\tv2_clip_ms\tv3_clip_ms\n")
        for d in diff:
            f.write("\t".join(str(x) for x in d) + "\n")

    n_cin = sum(1 for e in plan.values() if e["v3_class"] == "cinematic")
    n_amb = sum(1 for e in plan.values() if e["v3_class"] == "ambient")
    n_none = sum(1 for e in plan.values() if e["v3_class"] == "none")
    n_multi = sum(1 for e in plan.values() if e.get("n_other_windows"))
    n_grid = sum(1 for e in plan.values() if e["v3_class"] == "cinematic" and not e.get("grid_exact", True))
    n_miss = sum(1 for e in plan.values() if e.get("missing_wav"))
    print("members: %d  cinematic: %d  ambient: %d  none: %d" % (len(members), n_cin, n_amb, n_none))
    print("multi-window cinematic: %d  grid-inexact: %d  missing-wav: %d  diffs vs v2: %d"
          % (n_multi, n_grid, n_miss, len(diff)))


if __name__ == "__main__":
    main()
