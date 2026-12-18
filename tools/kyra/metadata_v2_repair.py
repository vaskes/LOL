#!/usr/bin/env python3
"""metadata_v2_repair.py -- the T2 repair of the 41 broken members.

The v1 metadata (game/graphics/wsa/*.WSA.json) holds 41 members with
duration_ms=0 AND frame_delay_ticks=0 at the top level.  The cause is
measured, not guessed:

  * the script data says delay=0 ticks for all 41 (the 5th argument of
    olol_initAnimStruct, script_lol.cpp:634: stackPos(4) is the frame
    delay);
  * the census agrees (animations.tsv delay_ticks=0);
  * a delay of zero ticks is NOT missing data: wsa_metadata.py:431-433
    reads it as "the frame of the moment is drawn again on the next turn
    of the loop of the game: a tick" and clamps it to 1 tick at the scene
    level -- but the top level of the v1 json is written from the RAW
    value read before the clamp (wsa_metadata.py:405-409 vs 427-436), so
    the top level kept 0 and duration_ms=frames*0=0;
  * the runtime confirms 1 tick = 16 ms per frame: with frameDelay=0 the
    animator advances one frame per engine iteration (animator_tim.cpp:
    149 start, 173 gate, 215 nextFrame += frameDelay*tickLength, 224
    nextFrame += now) and the engine loop runs update() then
    delay(_tickLength) of 16 ms per iteration (lol.cpp:1648, 1666, 1902).

So the repair is a RESTORATION, not a fallback: frame_delay_ticks=1
(clamped from the script's 0, the same rule the v1 tool applies at the
scene level), duration_ms = frames * 16, delay_source = "the script".

The tool also records, per member, the runtime driver call sites that
share the animation index (olol_startBackgroundAnimation /
olol_playAnimationPart / olol_stopBackgroundAnimation): when several
members of one script share the index, the sites are marked
shared-index (the attribution of a site to one member is ambiguous
without a window walk -- documented, not guessed).

Deliverable: run/METADATA-V2-REPAIR.json + run/METADATA-V2-REPAIR.tsv.
Nothing outside run/ is written.
"""

import csv
import json
import os
import re
from collections import defaultdict

ROOT = "/home/vaskes/loltest/LOL.new"
ASM_DIR = os.path.join(ROOT, "docs/port/census/asm")
WSA_DIR = os.path.join(ROOT, "game/graphics/wsa")
RUN_DIR = os.path.join(ROOT, "run")

TICK_MS = 16

CALL_RE = re.compile(r"sysCall\s+\d+\s*;\s*(olol_\w+)\(([^)]*)\)")

DRIVERS = ("olol_startBackgroundAnimation", "olol_playAnimationPart",
           "olol_stopBackgroundAnimation")


def calls_of(path):
    out = []
    with open(path, encoding="utf-8", errors="replace") as handle:
        for lineno, line in enumerate(handle, 1):
            match = CALL_RE.search(line)
            if not match:
                continue
            out.append({"line": lineno, "call": match.group(1),
                        "args": [t.strip() for t in match.group(2).split(",")]})
    return out


def broken_members():
    """The set the ticket names: duration_ms==0 AND frame_delay_ticks==0."""
    out = []
    for name in sorted(os.listdir(WSA_DIR)):
        if not name.endswith(".WSA.json"):
            continue
        with open(os.path.join(WSA_DIR, name)) as handle:
            doc = json.load(handle)
        if doc.get("duration_ms") == 0 and doc.get("frame_delay_ticks") == 0:
            out.append(doc)
    return out


def main():
    trace = json.load(open(os.path.join(RUN_DIR, "AUDIO-V2-TRACE.json")))["trace"]
    broken = broken_members()

    # who shares which (script, animation index): the driver sites are only
    # attributable when the index is unique to one member of the script
    index_owners = defaultdict(set)
    init_of = {}
    for member, row in trace.items():
        for site in (row.get("script_init_sites") or []):
            ref = site[0]
            script, _, line_s = ref.rpartition(":")
            if not line_s.isdigit():
                continue
            path = os.path.join(ASM_DIR, script + ".asm")
            if not os.path.exists(path):
                continue
            calls = calls_of(path) if script not in init_of else init_of[script]
            init = next((c for c in calls if c["line"] == int(line_s)), None)
            if init is None or len(init["args"]) < 2:
                continue
            index_owners[(script, init["args"][1])].add(member)
            init_of.setdefault(script, calls)

    listings = {}
    rows = []
    n_restored = 0
    n_video_only = 0
    n_shared = 0
    for doc in broken:
        member = doc["member"]
        frames = doc.get("frames") or 0
        row = trace.get(member) or {}
        sites = row.get("script_init_sites") or []
        if not sites:
            n_video_only += 1
            rows.append({"member": member, "frames": frames,
                         "restored": False, "video_only": True,
                         "reason": "no init site in the scripts",
                         "delay_ticks_script": None, "census_delay_ticks": None,
                         "frame_delay_ticks_v2": None, "duration_ms_v2": None,
                         "delay_source": None, "init_site": None,
                         "anim_index": None, "drivers": "",
                         "shared_index": ""})
            continue

        ref = sites[0][0]
        script, _, line_s = ref.rpartition(":")
        line = int(line_s)
        path = os.path.join(ASM_DIR, script + ".asm")
        calls = listings.get(script)
        if calls is None:
            calls = calls_of(path)
            listings[script] = calls
        init = next((c for c in calls if c["line"] == line), None)
        anim_index = init["args"][1] if init and len(init["args"]) > 1 else None
        delay_script = sites[0][1]

        owners = index_owners.get((script, str(anim_index)), set())
        shared = len(owners) > 1
        if shared:
            n_shared += 1

        drivers = []
        if anim_index is not None:
            for call in calls:
                if call["call"] in DRIVERS and call["args"] \
                        and call["args"][0] == str(anim_index):
                    drivers.append("%s@%d(%s)%s" % (
                        call["call"].replace("olol_", ""), call["line"],
                        ",".join(call["args"][1:5]),
                        "*" if shared else ""))

        restored_ticks = 1  # 0 ticks -> 1 tick (wsa_metadata.py:431-433 rule)
        duration = frames * TICK_MS
        n_restored += 1
        rows.append({
            "member": member, "frames": frames,
            "restored": True, "video_only": False,
            "reason": "",
            "delay_ticks_script": delay_script,
            "census_delay_ticks": row.get("delay_ticks"),
            "frame_delay_ticks_v2": restored_ticks,
            "duration_ms_v2": duration,
            "delay_source": ("the script (0 ticks -> 1 tick: wsa_metadata.py:"
                             "431-433; runtime 16 ms/frame: animator_tim.cpp:"
                             "215,224 + lol.cpp:1666)"),
            "init_site": ref,
            "anim_index": anim_index,
            "drivers": "; ".join(drivers) if drivers else "none-found",
            "shared_index": sorted(owners) if shared else "",
        })

    summary = {"broken": len(broken), "restored": n_restored,
               "video_only": n_video_only, "shared_index_members": n_shared,
               "rule": "0 ticks -> 1 tick (16 ms/frame); duration=frames*16",
               "evidence": ["script_lol.cpp:634", "animator_tim.cpp:149,173,215,224",
                            "lol.cpp:1648,1666,1902", "wsa_metadata.py:405-436"]}
    with open(os.path.join(RUN_DIR, "METADATA-V2-REPAIR.json"), "w") as handle:
        json.dump({"summary": summary, "members": rows}, handle, indent=1)

    with open(os.path.join(RUN_DIR, "METADATA-V2-REPAIR.tsv"), "w",
              newline="") as handle:
        writer = csv.writer(handle, delimiter="\t")
        writer.writerow(["member", "frames", "delay_ticks_script",
                         "census_delay_ticks", "frame_delay_ticks_v2",
                         "duration_ms_v2", "delay_source", "init_site",
                         "anim_index", "video_only", "drivers", "shared_index"])
        for row in rows:
            writer.writerow([row["member"], row["frames"],
                             row["delay_ticks_script"], row["census_delay_ticks"],
                             row["frame_delay_ticks_v2"], row["duration_ms_v2"],
                             row["delay_source"], row["init_site"],
                             row["anim_index"], int(row["video_only"]),
                             row["drivers"],
                             ",".join(row["shared_index"]) if row["shared_index"] else ""])

    print("broken: %d  restored: %d  video-only: %d  shared-index: %d"
          % (len(broken), n_restored, n_video_only, n_shared))
    for row in rows:
        if row["video_only"] or row["restored"]:
            print("%-14s frames=%-3s delay=%s -> %s tick  duration=%sms  drivers=%s%s"
                  % (row["member"], row["frames"], row["delay_ticks_script"],
                     row["frame_delay_ticks_v2"], row["duration_ms_v2"],
                     (row["drivers"][:60] or "none"),
                     "  [shared-index]" if row["shared_index"] else ""))


if __name__ == "__main__":
    main()