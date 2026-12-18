#!/usr/bin/env python3
"""tim_voices.py — T3: the voice of the cinematics, per movie.

The cinematics play their voice from the TIM chains (the opcode 0x08 loads
a VOC of the string table into a slot, the opcode 0x0A plays the slot; the
runtime, TIMInterpreter::cmd_loadVocFile / cmd_playVocFile,
lolcore/game/script/script_tim.cpp).  The metadata tool did not read the
chains at all: the cinematic members have sounds[] empty although the game
plays a voice over them.

This module walks the chains of every TIM of port/data/tim.json (the same
walk as tools/graphics/tim_blocks.py: the instruction is
[op, flags, delay, param...]) and attributes every played VOC to the movie
of the slot that was initialised last and is still alive (the opcode 0x02
initialises a slot with a movie, the opcode 0x03 frees it).

Simplifications (documented):
  - the loops (the opcode 0x15 continueLoop) are walked once, linearly: a
    VOC of a repeated section is attributed once;
  - a VOC played with no live movie slot is listed unattributed;
  - the opcode 0x0A with an empty slot plays the SFX track of the index
    (the runtime does it): listed as kind "sfx";
  - the index 7 with an empty slot is the music of the outro: kind "music",
    not a sound of the clip.

Outputs: run/tim-voices.json and run/tim-voices.tsv.
"""
import csv, json, os, sys

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
OP_INIT_WSA = 0x02
OP_UNINIT_WSA = 0x03
OP_LOAD_VOC = 0x08
OP_UNLOAD_VOC = 0x09
OP_PLAY_VOC = 0x0A

# the outro special case of the runtime (cmd_loadVocFile, LOLFINAL.TIM):
# the slot 2 of the voice is the congratulations of the character
OUTRO_TIM = "LOLFINAL.TIM"
OUTRO_CHAR = {0: "K", 1: "A", 2: "M", 3: "C"}


def walk(tim_name, tim):
    """The events of one TIM: (kind, movie, detail)."""
    strings = [str(s) for s in (tim.get("strings") or [])]
    live = {}          # slot -> movie name
    last_init = None   # the slot initialised last and still alive
    voc_files = {}     # slot -> VOC name
    events = []
    for chain in tim.get("chains", []):
        for instruction in chain:
            op = instruction[0]
            params = instruction[3:]
            if op == OP_INIT_WSA and len(params) >= 2:
                slot, name = params[0], strings[params[1]] if params[1] < len(strings) else "?"
                name = name.upper()
                live[slot] = name
                last_init = slot
                events.append(("init", name, {"slot": slot, "tim": tim_name}))
            elif op == OP_UNINIT_WSA and params:
                slot = params[0]
                live.pop(slot, None)
                if last_init == slot:
                    last_init = next(iter(live), None)
            elif op == OP_LOAD_VOC and len(params) >= 2:
                string_id, index = params[0], params[1]
                name = strings[string_id].upper() if string_id < len(strings) else ""
                if tim_name == OUTRO_TIM and index == 2 and name:
                    # the runtime replaces the name with the congratulations
                    # of the character (cmd_loadVocFile: "CONGRATA.VOC", the
                    # letter at the place 7 is the character, lolCharacter
                    # is 0 in buildTimFromData -> the letter K); the talkie
                    # flag is on: the wavs CONGRATK/A/M/C are in the tree
                    name = "CONGRAT" + OUTRO_CHAR[0] + ".VOC"
                voc_files[index] = name
            elif op == OP_UNLOAD_VOC and params:
                voc_files[params[0]] = ""
            elif op == OP_PLAY_VOC and params:
                index = params[0]
                movie = live.get(last_init) if last_init is not None else None
                name = voc_files.get(index, "")
                if name:
                    events.append(("voc", movie, {"voc": name, "slot": index, "tim": tim_name}))
                elif index == 7:
                    events.append(("music", movie, {"tim": tim_name}))
                else:
                    events.append(("sfx", movie, {"track": index, "tim": tim_name}))
    return events


def collect(root=ROOT):
    """The voices of the cinematics per movie: (voices, sfx, unattributed,
    music_events).  voices: member -> [{voc, name, file, tim, slot}];
    sfx: member -> [{track, tim}] (the opcode 0x0A with an empty slot plays
    the SFX track of the index)."""
    tim_path = os.path.join(root, "port/data/tim.json")
    document = json.load(open(tim_path))
    audio = {}
    with open(os.path.join(root, "game/audio/wav/index.tsv")) as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 2 or not parts[0]:
                continue
            name, path = parts[0].upper(), parts[1]
            # the game runs in english (--lang=en): the english file of a
            # name that lives in three languages is the one of the clip
            if name not in audio or ("/eng/" in path and "/eng/" not in audio[name]):
                audio[name] = path

    member_voices = {}   # member -> list of {voc, file, tim, slot}
    member_sfx = {}      # member -> list of {track, tim}
    unattributed = []
    music_events = 0
    for tim_name, tim in document.get("tim", {}).items():
        if not isinstance(tim, dict):
            continue
        for kind, movie, detail in walk(tim_name, tim):
            if kind == "music":
                music_events += 1
                continue
            if not movie:
                unattributed.append((tim_name, kind, detail))
                continue
            if not movie.upper().endswith(".WSA"):
                movie = movie.upper() + ".WSA"
            if kind == "voc":
                voc = detail["voc"]
                base = voc[:-4] if voc.endswith(".VOC") else voc
                member_voices.setdefault(movie, []).append({
                    "voc": voc, "name": base,
                    "file": audio.get(base, ""), "tim": tim_name,
                    "slot": detail["slot"],
                })
            elif kind == "sfx":
                member_sfx.setdefault(movie, []).append({
                    "track": detail["track"], "tim": tim_name})

    # de-duplicate, keep the order
    for movie, lst in member_voices.items():
        seen = set()
        out = []
        for e in lst:
            key = (e["voc"], e["tim"])
            if key in seen:
                continue
            seen.add(key)
            out.append(e)
        member_voices[movie] = out
    for movie, lst in member_sfx.items():
        seen = set()
        out = []
        for e in lst:
            key = (e["track"], e["tim"])
            if key in seen:
                continue
            seen.add(key)
            out.append(e)
        member_sfx[movie] = out
    return member_voices, member_sfx, unattributed, music_events


def main():
    member_voices, member_sfx, unattributed, music_events = collect()
    with open(os.path.join(ROOT, "run/tim-voices.json"), "w") as f:
        json.dump({"voices": member_voices, "sfx": member_sfx,
                   "unattributed": [[t, k, d] for t, k, d in unattributed]},
                  f, indent=1, sort_keys=True)
    rows = []
    for movie in sorted(member_voices):
        for e in member_voices[movie]:
            rows.append({"member": movie, "kind": "voc", "name": e["name"],
                         "file": e["file"], "tim": e["tim"], "slot": e["slot"]})
    for movie in sorted(member_sfx):
        for e in member_sfx[movie]:
            rows.append({"member": movie, "kind": "sfx_fallback",
                         "name": "track%d" % e["track"], "file": "",
                         "tim": e["tim"], "slot": e["track"]})
    with open(os.path.join(ROOT, "run/tim-voices.tsv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["member", "kind", "name", "file", "tim", "slot"],
                           delimiter="\t")
        w.writeheader()
        w.writerows(rows)
    voc_total = sum(len(v) for v in member_voices.values())
    voc_resolved = sum(1 for v in member_voices.values() for e in v if e["file"])
    print("movies with TIM voices:", len(member_voices))
    print("voice events (de-duplicated):", voc_total, "resolved to a wav:", voc_resolved)
    print("sfx-fallback events:", sum(len(v) for v in member_sfx.values()))
    print("music events (not clip audio):", music_events)
    print("unattributed events:", len(unattributed))
    print("wrote run/tim-voices.json and run/tim-voices.tsv")


if __name__ == "__main__":
    main()