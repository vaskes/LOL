#!/usr/bin/env python3
"""build_segments.py — T2: the real delay and the segments of every movie.

The json metadata (game/graphics/wsa/<MEMBER>.WSA.json) already holds the
real delay of every scene (scenes[].frame_delay_ms = ticks * tick_ms); what
was missing for the assembler is the assembly into segments and a fallback
policy for the members the census does not cover.  This script is the
separate-script option of ticket T2 (the jsons themselves are not rewritten:
T3 regenerates them for the sounds).

Rules:
  - a scene with frame_delay_ms -> fps = 1000 / delay (the real one);
  - a member without scenes but with the top-level frame_delay_ticks ->
    delay = ticks * tick_ms (the cinematics: 10 ticks);
  - a member the census does not cover (no scenes, no ticks) -> fallback
    160 ms (10 ticks, the delay of the cinematics), marked source=fallback;
  - a member with several scenes: every scene is a play of the whole movie
    with its own delay (the census has no split of the frames between the
    scenes), so the segments are alternatives; the assembler takes segment
    0 for the mp4 and the tsv lists them all.

Outputs: run/segments-T2.tsv and run/segments-T2.json.
"""
import csv, glob, json, os

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
FALLBACK_MS = 160
TICK_MS = 16

def main():
    out_tsv = os.path.join(ROOT, "run/segments-T2.tsv")
    out_json = os.path.join(ROOT, "run/segments-T2.json")
    rows = []
    segments = {}
    counts = {"scene": 0, "top_ticks": 0, "fallback": 0}
    diff160 = 0
    for jp in sorted(glob.glob(os.path.join(ROOT, "game/graphics/wsa/*.WSA.json"))):
        member = os.path.basename(jp)[:-len(".WSA.json")]
        d = json.load(open(jp))
        frames = d.get("frames") or 0
        tick = d.get("tick_ms") or TICK_MS
        scenes = d.get("scenes") or []
        segs = []
        source = None
        if scenes:
            source = "scene"
            counts["scene"] += 1
            for s in scenes:
                ms = s.get("frame_delay_ms")
                if not ms:
                    t = s.get("frame_delay_ticks")
                    ms = t * tick if t else None
                if not ms:
                    ms = FALLBACK_MS
                    source = "fallback (scene without ticks)"
                segs.append({"start_ms": 0, "dur_ms": frames * ms,
                             "fps": 1000.0 / ms, "delay_ms": ms,
                             "background": s.get("background") or ""})
        else:
            top = d.get("frame_delay_ticks")
            if top:
                source = "top_ticks"
                counts["top_ticks"] += 1
                ms = top * tick
            else:
                source = "fallback"
                counts["fallback"] += 1
                ms = FALLBACK_MS
            segs.append({"start_ms": 0, "dur_ms": frames * ms,
                         "fps": 1000.0 / ms, "delay_ms": ms,
                         "background": ""})
        used = segs[0]["delay_ms"]
        if used != FALLBACK_MS:
            diff160 += 1
        segments[member + ".WSA"] = segs
        rows.append({
            "member": member + ".WSA", "frames": frames,
            "n_scenes": len(scenes), "delay_ms": used,
            "fps": round(segs[0]["fps"], 4),
            "dur_ms": segs[0]["dur_ms"], "source": source,
            "all_delays_ms": ";".join(str(s["delay_ms"]) for s in segs),
            "differs_from_160": 1 if used != FALLBACK_MS else 0,
        })
    with open(out_tsv, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()), delimiter="\t")
        w.writeheader()
        w.writerows(rows)
    with open(out_json, "w") as f:
        json.dump(segments, f, indent=1, sort_keys=True)
    print("members:", len(rows))
    print("delay source:", counts)
    print("differs from the fallback 160 ms:", diff160)
    print("multi-scene members:", sum(1 for r in rows if r["n_scenes"] > 1))
    print("fallback members:", sum(1 for r in rows if r["source"] == "fallback"))
    print("wrote:", out_tsv, "and", out_json)

if __name__ == "__main__":
    main()