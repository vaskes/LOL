#!/usr/bin/env python3
"""emit_v3_t1.py — M003/T1: write the simulator artifacts to run/.

  TIM-SIM-V3-WINDOWS.tsv  every op2..op3 window of every TIM
  TIM-SIM-V3-TRACE.tsv    every audio event attributed to a window
  TIM-SIM-V3-SELFCHECK.txt the six self-check members with the architect numbers
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__)))
from tim_sim_v3 import (ROOT, Sim, WavIndex, load_sfx_pairs, load_tim_data)

OUT = os.path.join(ROOT, "run")


def main():
    wavs = WavIndex(ROOT)
    recs, files = load_sfx_pairs(ROOT)
    data = load_tim_data(ROOT)
    sims = {}
    for tim in sorted(data):
        s = Sim(tim, data[tim], wavs, recs, files)
        s.run()
        sims[tim] = s

    # ---- windows ----
    with open(os.path.join(OUT, "TIM-SIM-V3-WINDOWS.tsv"), "w") as f:
        f.write("tim\tclass\tmember\tslot\tchain\topen_instr\tstart_ms\tclose_ms\t"
                "dur_ms\tframes\tn_events\tflags\tend_kind\n")
        for tim, s in sims.items():
            for wi, w in enumerate(s.windows):
                if w["close"] is None:
                    kind = "unclosed-truncated"
                elif w.get("replaced"):
                    kind = "replaced-by-next-op2"
                elif w.get("open_at_end"):
                    kind = "open-at-tim-end"
                else:
                    kind = "op3"
                nf = (w["open_frames"] if w.get("open_truncated")
                      else len(w["frames"]))
                close_s = str(w["close"]) if w["close"] is not None else ""
                dur_s = (str(w["close"] - w["start"])
                         if w["close"] is not None else "")
                f.write("%s\t%s\t%s\t%d\t%d\t%d\t%d\t%s\t%s\t%d\t%d\t%d\t%s\n" % (
                    tim, s.cls, w["member"], w["slot"], w["chain"], w["instr"],
                    w["start"], close_s, dur_s,
                    nf, len(w["events"]), w["flags"], kind))

    # ---- trace: audio events per window ----
    with open(os.path.join(OUT, "TIM-SIM-V3-TRACE.tsv"), "w") as f:
        f.write("tim\tmember\twindow_start_ms\tt_rel_ms\twav\tvolume\tkind\tevidence\n")
        n = 0
        for tim, s in sims.items():
            for w in s.windows:
                for (t_rel, wav, vol, kind, ev) in w["events"]:
                    f.write("%s\t%s\t%d\t%d\t%s\t%d\t%s\t%s\n" % (
                        tim, w["member"], w["start"], t_rel, wav or "?", vol, kind, ev))
                    n += 1
    print("windows+trace written; audio event rows:", n)

    # ---- selfcheck ----
    checks = [
        ("BRIDGE", "LOLINTRO.TIM", 13232, 94, 22, 1088, 11152),
        ("BOAT", "BOAT.TIM", 8320, 65, 1, 0, 0),
        ("SUNRISE", "LOLINTRO.TIM", 27088, 141, 34, 0, 26048),
        ("WESTWOOD", "LOLINTRO.TIM", 3168, 18, 1, 0, 0),
        ("DEATH", "LOLFINAL.TIM", 13072, 55, 1, 960, 960),
        ("PIGGY", "LOLINTRO.TIM", 24640, 242, 20, 960, 22768),
    ]
    lines = []
    lines.append("TIM-SIM-V3 SELFCHECK (M003/T1) — scheduled simulation of exec()")
    lines.append("clock: t(k)=16ms*sum(delay 1..k) per chain (script_tim.cpp:440-444, kyra_v1.cpp:67 tick=16)")
    lines.append("")
    all_ok = True
    for member, tim, exp_dur, exp_frames, exp_ev, exp_first, exp_last in checks:
        s = sims[tim]
        wins = [w for w in s.windows if w["member"] == member]
        assert len(wins) == 1, (member, len(wins))
        w = wins[0]
        dur = w["close"] - w["start"]
        ok = (dur == exp_dur and len(w["frames"]) == exp_frames
              and len(w["events"]) == exp_ev
              and (not w["events"] or (w["events"][0][0] == exp_first and w["events"][-1][0] == exp_last)))
        all_ok = all_ok and ok
        lines.append("=== %s (%s) %s" % (member, tim, "OK" if ok else "FAIL"))
        lines.append("  window: instr%d slot%d start=%d close=%d dur=%d ms (expect %d)"
                     % (w["instr"], w["slot"], w["start"], w["close"], dur, exp_dur))
        ft = [x[0] for x in w["frames"]]
        gaps = sorted(set(round(ft[i + 1] - ft[i]) for i in range(len(ft) - 1))) if len(ft) > 1 else []
        lines.append("  frames: %d (expect %d), rel first=%s last=%s, gap set=%s ms"
                     % (len(ft), exp_frames, ft[0] if ft else "-", ft[-1] if ft else "-", gaps))
        lines.append("  events: %d (expect %d)" % (len(w["events"]), exp_ev))
        for (t_rel, wav, vol, kind, ev) in w["events"]:
            lines.append("    t_rel=%6d ms  vol=%3d  %-12s %-46s %s" % (t_rel, vol, kind, wav or "?", ev))
        lines.append("")
    lines.append("architect defect#1 numbers (one-tick model) vs simulation (real delays):")
    lines.append("  BRIDGE window: architect 1888 ms (118 instr x 16) vs sim 13232 ms (827 ticks x 16)")
    lines.append("  BRIDGE events: architect 64..1840 ms ((instr-234)x16) vs sim 1088..11152 ms")
    lines.append("  BRIDGE frames: architect 16 ms/frame vs sim 48..128 ms/frame (data delays 3..8 ticks) + 1920 ms held last frame")
    lines.append("  v2 artifacts reproduced: clip 15.040 s = 94x160 ms (segments-T2 delay_ms=160);")
    lines.append("    audio at instr*16 absolute: 3808..5584 ms (run/AUDIO-V2-TRACE.tsv BRIDGE row);")
    lines.append("    silence tail 8.61 s (from last event END 5584+845=6429 to 15040); 9.46 s from last event START.")
    lines.append("  BOAT: architect OCEAN2@48 ms = instr3x16 absolute; sim t_rel=0 ms (delays 1..3 = 0).")
    lines.append("  SUNRISE: architect 34 sounds = sim 34 events (LOGO2C@0 + 33 gallop/pick).")
    lines.append("")
    lines.append("SELFCHECK RESULT: %s" % ("ALL OK" if all_ok else "FAILURES PRESENT"))
    with open(os.path.join(OUT, "TIM-SIM-V3-SELFCHECK.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")
    print("selfcheck:", "ALL OK" if all_ok else "FAIL")


if __name__ == "__main__":
    main()
