#!/usr/bin/env python3
"""T1 (M002 v2): the audio trace of all 296 WSA members, full semantics.

Ground truth (see run/T0-TIM-SEMANTICS.md for the opcode tables):
  - TIM chains: lolcore/game/script/script_tim.cpp (LoL table 1161-1201,
    dispatch 414-416, timing 440-444), external tables script_lol.cpp
    3252-3325, sound paths sound_lol.cpp:180-245 (SFX), 49-139 (voice),
    287-317 (music); parts: animator_tim.cpp:212-213.
  - Scripts: docs/port/census/asm/*.asm call sites, regions main /
    trigger:N; census docs/port/census/scenes/animations.tsv.

Timing model:
  - tick = 16 ms (kyra_v1.cpp:64-67, PC gameSpeed 60).
  - an instruction's delay word is the wait BEFORE it (script_tim.cpp
    440-444): t_i = (d_1+...+d_i)*16 inside a chain, chain 0 starts at 0.
  - loops (op 20/21) replay the body; the random factor of continueLoop
    is taken as 0 (documented); a chain is simulated up to 64 loop passes
    and 200000 instruction executions (capped, flagged).
  - op 28/29 (dialogue) stop the chain simulation: the events after a
    dialogue are player-dependent (flagged, not timed).
  - op 1 / op 30 end the TIM.

Sound placement rule (v2, the operator's rule "structure != content"):
  - PLACED: events with a computed start_ms: TIM chain events; parts[]
    events (animator_tim.cpp:212-213, sfx plays at sfxFrame of the part:
    start_ms = (sfxFrame - firstFrame) * delay_ticks * 16).
  - CANDIDATE: playSoundEffect call sites from tracks[]: trigger-region
    sites are event sounds (no timeline), main-region sites have no ms
    base. Listed with file:line, never glued.
  - NEGATIVE: no event found; what was checked is recorded.

Outputs: run/AUDIO-V2-TRACE.json, run/AUDIO-V2-TRACE.tsv,
run/AUDIO-V2-CANDIDATES.tsv.
"""
import json
import os
import re
import struct
import sys
from collections import Counter, defaultdict

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
TICK_MS = 16
LOOP_PASS_CAP = 64
EXEC_CAP = 200000

# ---------------------------------------------------------------- tables

INTRO_EXT = {0: "tlol_setupPaletteFade", 2: "tlol_loadPalette",
             3: "tlol_setupPaletteFadeEx", 4: "tlol_processWsaFrame",
             5: "tlol_displayText"}
OUTRO_EXT = {0: "tlol_setupPaletteFade", 2: "tlol_loadPalette",
             3: "tlol_setupPaletteFadeEx", 5: "tlol_fadeInScene",
             6: "tlol_unusedResourceFunc", 7: "tlol_unusedResourceFunc",
             8: "tlol_fadeInPalette", 11: "tlol_fadeOutSound",
             12: "tlol_displayAnimFrame", 13: "tlol_delayForChat",
             14: "tlol_displayText"}
INGAME_EXT = {0: "tlol_initSceneWindowDialogue", 1: "tlol_restoreAfterSceneWindowDialogue",
              3: "tlol_giveItem", 4: "tlol_setPartyPosition", 5: "tlol_fadeClearWindow",
              6: "tlol_copyRegion", 7: "tlol_characterChat", 8: "tlol_drawScene",
              9: "tlol_update", 10: "tlol_clearTextField", 11: "tlol_loadSoundFile",
              12: "tlol_playMusicTrack", 13: "tlol_playDialogueTalkText",
              14: "tlol_playSoundEffect", 15: "tlol_startBackgroundAnimation",
              16: "tlol_stopBackgroundAnimation"}
EXT_TABLE = {"intro": INTRO_EXT, "outro": OUTRO_EXT, "ingame": INGAME_EXT}


def context_of(name):
    if name == "LOLINTRO.TIM":
        return "intro"
    if name == "LOLFINAL.TIM":
        return "outro"
    return "ingame"


# ---------------------------------------------------------------- resolvers

class Resolver:
    def __init__(self):
        sd = json.load(open(os.path.join(ROOT, "port/data/static-data-v2.json")))["tables"]
        self.track_slot = [r["soundIndex"] for r in sd["kLoLIngameSfxIndex"]["records"]]
        self.slot_names = sd["kLoLIngameSfxFiles"]["strings"]
        self.index = {}
        with open(os.path.join(ROOT, "game/audio/wav/index.tsv")) as handle:
            handle.readline()
            for line in handle:
                row = line.rstrip("\n").split("\t")
                if len(row) < 2 or not row[0]:
                    continue
                key = row[0].upper()
                path = row[1]
                # the index holds one name in three languages (eng, fre, ger);
                # the port runs the English delivery (the v1 report: the
                # English files; wavFileOf scores the language, sound.cpp:246)
                if key in self.index and "/eng/" not in self.index[key] and "/eng/" in path:
                    self.index[key] = path
                elif key not in self.index:
                    self.index[key] = path
        # the directory scan: the names the index does not know (the v1 bug:
        # 1BOLTC is in sfx/voc.pak/ but not in index.tsv)
        self.scan = {}
        audio_root = os.path.join(ROOT, "game/audio/wav")
        for dirpath, _dirnames, filenames in os.walk(audio_root):
            for name in filenames:
                if name.lower().endswith(".wav"):
                    rel = os.path.relpath(os.path.join(dirpath, name), audio_root)
                    self.scan.setdefault(name[:-4].upper(), rel)
        self._track_cache = {}

    def track_name(self, track):
        """SFX track id -> the game name (sound_lol.cpp:180-245)."""
        if track is None:
            return None
        if track == 19:                      # the redirect, sound_lol.cpp:196-199
            track = 135
        if track < 0 or track * 2 >= len(self.track_slot):
            return None
        slot = self.track_slot[track * 2]
        if slot == -1 or not (0 <= slot < len(self.slot_names)):
            return None
        name = self.slot_names[slot]
        if name.upper() in ("EMPTY", "XXXXXXXX"):
            return None
        return name

    def name_file(self, name):
        """The game name -> the wav path relative to game/audio/wav."""
        if not name:
            return None
        key = name.upper()
        for suffix in ("", ".WAV", ".VOC"):
            if key + suffix in self.index:
                return self.index[key + suffix]
        if key in self.scan:
            return self.scan[key]
        return None

    def voice_candidates(self, speech_id):
        """snd_playCharacterSpeech (sound_lol.cpp:49-139): the id -> the
        files <pattern><speaker><digit>.00 of every speaker."""
        if speech_id is None:
            return []
        if speech_id & 0x4000:
            pattern = "%03X" % (speech_id & 0x3FFF)
        elif speech_id < 1000:
            pattern = "%03d" % speech_id
        else:
            pattern = None
        out = []
        if pattern:
            for speaker in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_":
                for digit in "0123456789":
                    key = "%s%s%s.00" % (pattern, speaker, digit)
                    if key in self.index:
                        out.append((key, self.index[key]))
        if speech_id >= 1000:
            # the @-pattern of the talkie files (sound_lol.cpp:81):
            # "@%04d%c.%s" % (id-1000, speaker, tlk file); the tlk files of
            # the tree run 00..39
            for speaker in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_":
                for tlk in range(40):
                    key = "@%04d%s.%02d" % (speech_id - 1000, speaker, tlk)
                    if key in self.index:
                        out.append((key, self.index[key]))
        return out


# ---------------------------------------------------------------- asm parsing

CALL_RE = re.compile(r"^([0-9A-F]{4}):.*?;\s*(olol_\w+)\((.*)\)")
STRING_RE = re.compile('"b\'(.*?)\'(?=[,\")])')
FUNC_RE = re.compile(r"^=== the function (\d+): the descriptor (0x[0-9A-F]+)")
WANT = {"olol_playSoundEffect", "olol_initAnimStruct",
        "olol_setupBackgroundAnimationPart", "olol_assignCustomSfx",
        "olol_loadTimScript", "olol_runTimScript"}


def args_of(text):
    clean = STRING_RE.sub(" ", text)
    return [t.strip() for t in clean.split(",") if t.strip()]


def parse_asm(path):
    functions = []
    calls = []
    cur = None
    with open(path, errors="replace") as handle:
        for lineno, line in enumerate(handle, 1):
            m = FUNC_RE.match(line)
            if m:
                if cur is not None:
                    functions[-1]["last_line"] = lineno - 1
                cur = int(m.group(1))
                functions.append({"number": cur, "mask": m.group(2),
                                  "first_line": lineno, "last_line": None})
                continue
            m = CALL_RE.match(line)
            if not m or m.group(2) not in WANT:
                continue
            calls.append({
                "line": lineno, "address": int(m.group(1), 16),
                "call": m.group(2), "args": args_of(m.group(3)),
                "strings": STRING_RE.findall(m.group(3)),
                "region": ("trigger:%s" % cur) if cur is not None else "main",
            })
    if cur is not None and functions:
        functions[-1]["last_line"] = lineno
    return {"functions": functions, "calls": calls}


def load_asm():
    out = {}
    asm_dir = os.path.join(ROOT, "docs/port/census/asm")
    for name in sorted(os.listdir(asm_dir)):
        if name.endswith(".asm"):
            out[name[:-4]] = parse_asm(os.path.join(asm_dir, name))
    return out


# ---------------------------------------------------------------- TIM sim

def simulate_tim(name, tim, resolver, dip_en):
    """The audio events of one TIM with their start_ms. See the docstring."""
    ctx = context_of(name)
    ext_table = EXT_TABLE[ctx]
    strings = [str(s) for s in (tim.get("strings") or [])]
    chains = tim.get("chains") or []
    nchain = len(chains)

    ip = [0 if i == 0 else None for i in range(nchain)]
    next_t = [0] * nchain
    loop_ip = [None] * nchain
    live = {}            # wsa slot -> member
    last_init = None
    last_display = None  # the slot of the last displayed frame (op 6 / ext 4 / ext 12):
                         # the movie on the screen at the moment of the sound
    voc = {}             # voc slot -> name
    events = []
    flags = {"loops": 0, "cap": False, "dialogue": 0, "music": 0}
    passes = defaultdict(int)
    executed = 0

    SOUND_KINDS = ("voc", "sfx", "voice", "text", "fadeout")

    def emit(kind, t, **kw):
        # the member is taken AT THE MOMENT of the event (the state of the
        # slots at that time), never after the simulation is over
        if kind in SOUND_KINDS and "member" not in kw:
            kw["member"] = member_of()
        ev = {"tim": name, "kind": kind, "start_ms": t * TICK_MS, **kw}
        events.append(ev)

    def member_of():
        # the movie on the screen: the slot of the last displayed frame,
        # falling back to the slot initialised last (the runtime draws the
        # frame with op 6 / tlol_processWsaFrame / tlol_displayAnimFrame)
        if last_display is not None and last_display in live:
            return live[last_display]
        if last_init is None:
            return None
        return live.get(last_init)

    def play_voc(index, t):
        nm = voc.get(index)
        if nm:
            emit("voc", t, slot=index, name=nm.upper(),
                 evidence="TIM:%s:op10:vocslot%d" % (name, index))
        elif index == 7:
            # talkie port: the runtime plays the SFX track 7 (the music
            # branch needs !isTalkie, script_tim.cpp:1051-1052)
            nm2 = resolver.track_name(7)
            emit("sfx", t, track=7, name=nm2,
                 evidence="TIM:%s:op10:emptyslot7->sfx7" % name)
        else:
            nm2 = resolver.track_name(index)
            emit("sfx", t, track=index, name=nm2,
                 evidence="TIM:%s:op10:emptyslot->sfx%d" % (name, index))

    while True:
        alive = [c for c in range(nchain) if ip[c] is not None]
        if not alive:
            break
        c = min(alive, key=lambda i: (next_t[i], i))
        if executed >= EXEC_CAP:
            flags["cap"] = True
            break
        chain = chains[c]
        i = ip[c]
        if i >= len(chain):
            ip[c] = None
            continue
        ins = chain[i]
        op = ins[0]
        params = ins[3:] if len(ins) > 3 else []
        t = next_t[c]
        executed += 1
        ev_base = {"chain": c, "instr": i, "op": op,
                   "evidence": "TIM:%s:chain%d:instr%d:op%d" % (name, c, i, op)}

        if op == 2 and len(params) >= 2:                      # initWSA
            slot = params[0]
            sid = params[1]
            member = strings[sid].upper() if sid < len(strings) else "?"
            member = member if member.endswith(".WSA") else member + ".WSA"
            live[slot] = member
            last_init = slot
        elif op == 6 and params:                              # wsaDisplayFrame: the movie on the screen
            last_display = params[0]
        elif op == 3 and params:                               # uninitWSA
            live.pop(params[0], None)
            if last_init == params[0]:
                last_init = next(iter(live), None)
        elif op in (4, 26) and params:                         # initFunc(Now)
            f = params[0]
            if f < nchain:
                ip[f] = 0
                next_t[f] = t
                if op == 26:
                    loop_ip[f] = None
        elif op in (5, 27) and params:                         # stopFunc(Now)
            f = params[0]
            if f < nchain:
                ip[f] = None
        elif op == 8 and len(params) >= 2:                     # loadVocFile
            sid, slot = params[0], params[1]
            nm = strings[sid].upper() if sid < len(strings) else ""
            nm = nm[:-4] if nm.endswith(".VOC") else nm        # the runtime strips 4 chars
            voc[slot] = nm
            emit("voc-load", t, slot=slot, name=nm, **{k: v for k, v in ev_base.items() if k != "evidence"},
                 evidence=ev_base["evidence"] + ":vocload")
        elif op == 9 and params:                               # unloadVocFile
            voc[params[0]] = ""
        elif op == 10 and params:                              # playVocFile
            play_voc(params[0], t)
            events[-1].update({k: v for k, v in ev_base.items() if k not in ("evidence",)})
            events[-1]["evidence"] = ev_base["evidence"] + ":" + events[-1]["evidence"]
        elif op in (12, 14):                                   # music (base)
            flags["music"] += 1
            emit("music", t, track=params[0] if params else None,
                 evidence=ev_base["evidence"] + ":music")
        elif op == 20:                                         # setLoopIp
            loop_ip[c] = i
        elif op == 21:                                         # continueLoop
            if loop_ip[c] is None:
                ip[c] = None
            else:
                passes[c] += 1
                flags["loops"] += 1
                if passes[c] > LOOP_PASS_CAP:
                    ip[c] = None
                    flags["cap"] = True
                else:
                    ip[c] = loop_ip[c]
                    next_t[c] = t          # the random factor is taken as 0
        elif op == 25 and params:                              # execOpcode
            ext = params[0]
            ename = ext_table.get(ext)
            ev = dict(ev_base)
            ev["ext"] = ename or ("unimpl:%d" % ext)
            if (ctx, ext) == ("ingame", 14) and len(params) > 1:
                track = params[1]
                nm = resolver.track_name(track)
                emit("sfx", t, track=track, name=nm, member=member_of(), **{k: v for k, v in ev.items() if k != "evidence"},
                     evidence=ev["evidence"] + ":ext14:sfx%d->%s" % (track, nm))
            elif (ctx, ext) == ("ingame", 13) and len(params) > 1:
                emit("voice", t, speech_id=params[1], speaker=0,
                     evidence=ev["evidence"] + ":ext13:speech%d" % params[1])
            elif (ctx, ext) == ("ingame", 7) and len(params) > 3:
                emit("voice", t, speech_id=params[3], speaker=None,
                     evidence=ev["evidence"] + ":ext7:speech%d" % params[3])
            elif (ctx, ext) == ("ingame", 12) and len(params) > 1:
                flags["music"] += 1
                emit("music", t, track=params[1],
                     evidence=ev["evidence"] + ":ext12:music")
            elif (ctx, ext) == ("ingame", 11) and len(params) > 1:
                flags["music"] += 1
                emit("music", t, track=params[1],
                     evidence=ev["evidence"] + ":ext11:musicload")
            elif (ctx, ext) == ("outro", 11):
                emit("fadeout", t, evidence=ev["evidence"] + ":ext11:fadeOutSound")
            elif ename == "tlol_displayText" and len(params) > 1:
                text_id = params[1]
                text = dip_en[text_id] if dip_en and text_id < len(dip_en) else None
                voice = None
                if text and text.startswith("$"):
                    end = text.find("$", 1)
                    if end > 1:
                        voice = text[1:end].upper()
                emit("text", t, text_id=text_id, text=(text or "")[:48],
                     voice=voice,
                     evidence=ev["evidence"] + ":displayText:%d" % text_id)
            elif ename in ("tlol_processWsaFrame", "tlol_displayAnimFrame") and len(params) > 1:
                last_display = params[1]   # the frame of slot params[1] is drawn
            else:
                pass    # non-sound external opcode
        elif op in (1, 30):                                    # stopAll / return(-1)
            break
        elif op in (28, 29):                                   # dialogue
            # dialogueBox (op 29) returns -3: the runtime sets procFunc and
            # the chain CONTINUES on its own schedule (script_tim.cpp:427-430
            # case -3 falls through to default; op 28 never occurs in a chain
            # — measured: 0 occurrences). The dialogue runs in parallel; the
            # timeline of the chain is not gated by it.
            flags["dialogue"] += 1
            emit("dialogue-open", t, evidence=ev_base["evidence"] + ":dialogue")
        # advance: the delay word of the NEXT instruction (script_tim.cpp 440-444);
        # the layout of an instruction is [op, flags, delay, params...]
        ip[c] = i + 1
        if ip[c] < len(chain):
            next_t[c] = t + chain[ip[c]][2]
        else:
            ip[c] = None

    # member was taken at the moment of every event (emit); nothing to fix here
    return events, flags


# ---------------------------------------------------------------- main

def main():
    resolver = Resolver()
    tim_doc = json.load(open(os.path.join(ROOT, "port/data/tim.json")))["tim"]
    dip = json.load(open(os.path.join(ROOT, "port/data/dip.json")))["dip"]
    dip_en = {}
    for tim_name, langs in dip.items():
        if isinstance(langs, dict) and "en" in langs:
            dip_en[tim_name] = langs["en"]

    members = sorted(f[:-5] for f in os.listdir(os.path.join(ROOT, "game/graphics/wsa"))
                     if f.endswith(".WSA.json"))
    print("members:", len(members))

    # ---- TIM simulation of every TIM, attribution to members
    tim_events = defaultdict(list)     # member -> events
    tim_flags = {}
    unattributed = []                  # events with no live movie at their time
    dip_by_tim = {}
    for name in sorted(tim_doc):
        t = tim_doc[name]
        dip_key = name.replace(".TIM", ".DIP")
        events, flags = simulate_tim(name, t, resolver, dip_en.get(dip_key))
        tim_flags[name] = flags
        for ev in events:
            m = ev.get("member")
            if m:
                tim_events[m.upper()].append(ev)
            elif ev["kind"] in ("voc", "sfx", "voice", "text", "fadeout"):
                unattributed.append(ev)
    member_set = set(members)
    outside = defaultdict(list)   # events attributed to a member outside the 296
    for m, evs in tim_events.items():
        if m not in member_set:
            outside[m] = evs

    # ---- asm call sites
    asm = load_asm()

    # ---- census
    census = defaultdict(list)
    with open(os.path.join(ROOT, "docs/port/census/scenes/animations.tsv")) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        ix = {n: i for i, n in enumerate(head)}
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(head):
                continue
            member = row[ix["member"]].upper()
            if not member:
                continue
            def val(col):
                i = ix.get(col)
                return row[i] if i is not None and i < len(row) else ""
            def num(col):
                try:
                    return int(val(col))
                except ValueError:
                    return None
            census[member].append({
                "script": val("script"), "delay_ticks": num("delay_ticks"),
                "tracks": [int(x) for x in val("tracks").split(",") if x.strip().lstrip("-").isdigit()],
                "parts": [tuple(int(y) for y in p.split(":")) for p in val("parts").split(",") if p.strip()],
            })

    # ---- init sites of every member in every listing
    init_sites = defaultdict(list)     # member -> [(listing, call)]
    for listing, data in asm.items():
        for call in data["calls"]:
            if call["call"] == "olol_initAnimStruct" and call["strings"]:
                init_sites[call["strings"][0].upper() + ".WSA"].append((listing, call))

    # ---- members referenced by any TIM op-2 (the TIM-driven set)
    tim_referenced = set()
    for name, t in tim_doc.items():
        strings = [str(s).upper() for s in (t.get("strings") or [])]
        for ch in t.get("chains", []):
            for ins in ch:
                if ins[0] == 2 and len(ins) > 4 and ins[4] < len(strings):
                    m = strings[ins[4]]
                    tim_referenced.add(m if m.endswith(".WSA") else m + ".WSA")

    trace = {}
    for member in members:
        ev_tim = tim_events.get(member, [])
        placed = []
        candidates = []
        negative = []

        # TIM events -> placed (sfx/voc with a resolvable file; voice with
        # exactly one candidate; text with a $-voice)
        for ev in ev_tim:
            kind = ev["kind"]
            if kind == "music":
                continue
            if kind in ("sfx", "voc"):
                nm = ev.get("name")
                f = resolver.name_file(nm) if nm else None
                if f:
                    placed.append({"name": nm, "wav": f, "start_ms": ev["start_ms"],
                                   "source": "tim", "kind": kind,
                                   "evidence": ev["evidence"]})
                else:
                    candidates.append({"name": nm, "wav": None, "start_ms": ev["start_ms"],
                                       "reason": "name-unresolved" if nm else "empty-name",
                                       "evidence": ev["evidence"]})
            elif kind == "voice":
                cands = resolver.voice_candidates(ev.get("speech_id"))
                if len(cands) == 1:
                    placed.append({"name": cands[0][0], "wav": cands[0][1],
                                   "start_ms": ev["start_ms"], "source": "tim",
                                   "kind": "voice", "evidence": ev["evidence"]})
                elif len(cands) > 1:
                    candidates.append({"name": cands[0][0] + "(+%d more speakers)" % (len(cands) - 1),
                                       "wav": None, "start_ms": ev["start_ms"],
                                       "reason": "voice-multi-candidate",
                                       "evidence": ev["evidence"]})
                else:
                    candidates.append({"name": "speech%d" % (ev.get("speech_id") or -1),
                                       "wav": None, "start_ms": ev["start_ms"],
                                       "reason": "voice-no-file",
                                       "evidence": ev["evidence"]})
            elif kind == "text" and ev.get("voice"):
                nm = ev["voice"]
                f = resolver.name_file(nm)
                if f:
                    placed.append({"name": nm, "wav": f, "start_ms": ev["start_ms"],
                                   "source": "tim", "kind": "text-voice",
                                   "evidence": ev["evidence"]})
                else:
                    candidates.append({"name": nm, "wav": None, "start_ms": ev["start_ms"],
                                       "reason": "name-unresolved",
                                       "evidence": ev["evidence"]})

        # scripted scenes
        scenes = census.get(member, [])
        delay_ticks = None
        delay_source = None
        for scene in scenes:
            if scene["delay_ticks"] is not None:
                delay_ticks = scene["delay_ticks"]
                delay_source = "the script (%s)" % scene["script"]
                break
        n_tracks = n_parts = 0
        for scene in scenes:
            script_key = scene["script"].replace(".asm", "")
            listing = asm.get(script_key)
            delay = scene["delay_ticks"]
            eff_delay = delay if delay else 1     # delay 0 -> every tick (16 ms)
            # the window: from this member's init in this script to the next init
            sites = [c for (l, c) in init_sites.get(member, []) if l == script_key]
            window_calls = []
            if listing and sites:
                start = sites[0]["line"]
                nxt = min([c["line"] for c in listing["calls"]
                           if c["call"] == "olol_initAnimStruct" and c["line"] > start],
                          default=10 ** 9)
                window_calls = [c for c in listing["calls"]
                                if start <= c["line"] < nxt and c["call"] == "olol_playSoundEffect"]
            # tracks -> call sites (address order), candidates
            mismatch = ""
            if len(window_calls) != len(scene["tracks"]):
                mismatch = " (window-mismatch: %d calls vs %d tracks)" % (len(window_calls), len(scene["tracks"]))
            for j, track in enumerate(scene["tracks"]):
                n_tracks += 1
                nm = resolver.track_name(track)
                call = window_calls[j] if j < len(window_calls) else None
                ev = ("asm:%s:%s" % (scene["script"], call["line"])) if call else "census:tracks[%d]" % j
                region = call["region"] if call else "?"
                if nm:
                    f = resolver.name_file(nm)
                    candidates.append({"name": nm, "wav": f, "start_ms": None,
                                       "reason": "event-%s%s" % ("trigger" if region.startswith("trigger") else "main-flow", mismatch),
                                       "track": track, "region": region, "evidence": ev})
                else:
                    candidates.append({"name": None, "wav": None, "start_ms": None,
                                       "reason": "track%d-unresolved" % track,
                                       "track": track, "region": region, "evidence": ev})
            # parts -> placed with frame timing.  The attribution follows
            # scene_census.py:325-336 exactly: a setupBackgroundAnimationPart
            # call belongs to the FIRST animation of the script (address
            # order) whose index equals args[0]; the sound plays at sfxFrame
            # (animator_tim.cpp:212-213): start_ms = (sfxFrame-firstFrame)
            # * delay * tick.
            setup_calls = []
            all_inits = []
            if listing:
                all_inits = [c for c in listing["calls"] if c["call"] == "olol_initAnimStruct"]
                setup_calls = [c for c in listing["calls"]
                               if c["call"] == "olol_setupBackgroundAnimationPart"
                               and len(c["args"]) > 9]
            anim_index = None
            member_init_line = None
            if sites:
                member_init_line = sites[0]["line"]
                try:
                    anim_index = int(sites[0]["args"][1])
                except (TypeError, ValueError, IndexError):
                    pass
            used_setup = set()
            for (sfx, frame) in scene["parts"]:
                n_parts += 1
                nm = resolver.track_name(sfx)
                first = None
                call = None
                for ci, c in enumerate(setup_calls):
                    if ci in used_setup:
                        continue
                    a = c["args"]
                    try:
                        if int(a[8]) != sfx or int(a[9]) != frame:
                            continue
                        if anim_index is not None and a[0] != str(anim_index):
                            continue
                        # the owner of the call (scene_census model): the
                        # FIRST init of the script with the same index before
                        # the call; it must be the animation of this member
                        owner = None
                        for ic in all_inits:
                            if ic["line"] < c["line"] and len(ic["args"]) > 1 \
                                    and ic["args"][1] == a[0]:
                                owner = ic
                                break
                        if owner is None:
                            continue
                        if not (owner["strings"] and
                                owner["strings"][0].upper() + ".WSA" == member):
                            continue
                        first = int(a[2])
                        call = c
                        used_setup.add(ci)
                        break
                    except ValueError:
                        continue
                if nm:
                    f = resolver.name_file(nm)
                    if f:
                        start_ms = (frame - (first if first is not None else frame)) * eff_delay * TICK_MS
                        if start_ms < 0:
                            # sfxFrame before firstFrame of the part (the part
                            # runs backwards, animator_tim.cpp:180-188): the
                            # sound does not fire on the forward timeline —
                            # a candidate, not a placement
                            candidates.append({"name": nm, "wav": f, "start_ms": None,
                                               "reason": "part-sfx-before-first-frame",
                                               "track": sfx,
                                               "evidence": ("asm:%s:%d" % (scene["script"], call["line"])) if call
                                               else "census:parts[%d:%d]" % (sfx, frame)})
                            continue
                        note = "" if delay else (" (delay-%s->1tick)" % ("none" if delay is None else "0"))
                        placed.append({"name": nm, "wav": f, "start_ms": start_ms,
                                       "source": "script-part", "kind": "part",
                                       "evidence": (("asm:%s:%d" % (scene["script"], call["line"])) if call
                                                    else "census:parts[%d:%d]" % (sfx, frame)) + note})
                    else:
                        candidates.append({"name": nm, "wav": None, "start_ms": None,
                                           "reason": "name-unresolved", "track": sfx,
                                           "evidence": "census:parts[%d:%d]" % (sfx, frame)})
                else:
                    candidates.append({"name": None, "wav": None, "start_ms": None,
                                       "reason": "track%d-unresolved" % sfx, "track": sfx,
                                       "evidence": "census:parts[%d:%d]" % (sfx, frame)})

        # category
        if placed and any(e["source"] == "tim" for e in placed):
            category = "tim"
        elif placed:
            category = "script-parts"
        elif candidates:
            category = "E2-candidates"
        else:
            category = "E1-silent"
            negative.append("no TIM op-2 reference with a live slot at any sound event; "
                            "no census tracks/parts; no asm playSoundEffect in the window")
        if not scenes and not ev_tim:
            negative.append("member not in census animations.tsv and no TIM event attributed")

        trace[member] = {
            "member": member, "category": category,
            "n_placed": len(placed), "n_candidates": len(candidates),
            "placed": placed, "candidates": candidates,
            "negative": negative,
            "delay_ticks": delay_ticks, "delay_source": delay_source or ("the cinematics" if ev_tim else None),
            "n_scenes": len(scenes), "n_tracks": n_tracks, "n_parts": n_parts,
            "tim_events_total": len(ev_tim),
            "tim_referenced": member in tim_referenced,
            "script_init_sites": [["%s:%d" % (l, c["line"]),
                                   (c["args"][4] if len(c["args"]) > 4 else None),
                                   c["region"]]
                                  for (l, c) in init_sites.get(member, [])],
            "tim_flags": tim_flags.get(next((n for n in tim_doc
                                             if any(e["tim"] == n for e in ev_tim)), ""), {}),
        }

    # ---- named candidates: every track referenced anywhere with its sites
    named = defaultdict(list)
    for member, row in trace.items():
        for c in row["candidates"]:
            if c.get("name") and c.get("track") is not None:
                named[c["name"]].append((member, c["track"], c["reason"], c["evidence"]))
    # also: which members place which sound
    placed_by_name = defaultdict(set)
    for member, row in trace.items():
        for p in row["placed"]:
            placed_by_name[p["name"]].add(member)

    with open(os.path.join(ROOT, "run/AUDIO-V2-TRACE.json"), "w") as handle:
        json.dump({"trace": trace, "tim_flags": tim_flags,
                   "unattributed": unattributed,
                   "outside_296": {k: [{"kind": e["kind"], "name": e.get("name") or e.get("voice"),
                                        "start_ms": e["start_ms"], "evidence": e["evidence"]}
                                       for e in v]
                                   for k, v in outside.items()},
                   "tim_referenced": sorted(tim_referenced)}, handle, indent=1)

    with open(os.path.join(ROOT, "run/AUDIO-V2-TRACE.tsv"), "w") as handle:
        handle.write("member\tcategory\tn_placed\tn_candidates\tnegative\tdelay_ticks\tdelay_source\ttim_referenced\tplaced\tcandidates\n")
        for member in members:
            row = trace[member]
            placed_s = ";".join("%s@%d" % (p["name"], p["start_ms"]) for p in row["placed"])
            cand_s = ";".join("%s(%s)" % (c.get("name") or "noname", c["reason"]) for c in row["candidates"])
            handle.write("\t".join([
                member, row["category"], str(row["n_placed"]), str(row["n_candidates"]),
                ";".join(row["negative"]), str(row["delay_ticks"]),
                str(row["delay_source"]), str(row["tim_referenced"]), placed_s, cand_s]) + "\n")

    with open(os.path.join(ROOT, "run/AUDIO-V2-CANDIDATES.tsv"), "w") as handle:
        handle.write("name\tmember\ttrack\treason\tevidence\n")
        for nm in sorted(named):
            for (member, track, reason, ev) in named[nm]:
                handle.write("\t".join([nm, member, str(track), reason, ev]) + "\n")

    # ---- summary
    cats = Counter(row["category"] for row in trace.values())
    print("categories:", dict(cats))
    print("placed sounds:", sum(row["n_placed"] for row in trace.values()))
    print("candidates:", sum(row["n_candidates"] for row in trace.values()))
    print("unattributed TIM sound events:", len(unattributed))
    ua_names = Counter(e.get("name") or e.get("voice") or e["kind"] for e in unattributed)
    print("unattributed by name:", dict(ua_names.most_common(12)))
    print("events attributed outside the 296:",
          sum(len(v) for v in outside.values()), "members:", dict((k, len(v)) for k, v in sorted(outside.items())))
    boat = trace.get("BOAT.WSA")
    bigvic = trace.get("BIGVIC.WSA")
    for tag, row in (("BOAT", boat), ("BIGVIC", bigvic)):
        if row:
            print(tag, row["category"], "placed:", row["n_placed"], "cand:", row["n_candidates"])
            for p in row["placed"]:
                print("  placed:", p["name"], p["start_ms"], p["wav"], p["evidence"])
            for c in row["candidates"][:20]:
                print("  cand:", c.get("name"), c["reason"], c["evidence"])


if __name__ == "__main__":
    main()