#!/usr/bin/env python3
"""tim_sim_v3.py — M003/T1: scheduled simulation of the TIM chain clock.

Reproduces TIMInterpreter::exec() (lolcore game/script/script_tim.cpp:383-450):
  - instruction record: [op, delay, flags, params...] (port/data/tim.json);
  - tick = 16 ms (kyra_v1.cpp:64-67, gameSpeed 60);
  - clock: each instruction carries its scheduled time (nextTime); the engine
    fires it when nextTime <= now and then does  nextTime += delay(word of the
    NEXT instruction) * 16  (script_tim.cpp:440-444: ip advances FIRST, so the
    delay word added is the one of the instruction being advanced to).
    Instruction k therefore fires at  t(k) = T0 + 16*sum(delay(1..k))  on a
    schedule; chains started by op4 keep nextTime=0 and CATCH UP (fire back to
    back at the current now until their accumulated delay passes now);
    op26 initFuncNow re-bases nextTime=now (script_tim.cpp:1139);
  - op2..op3 = the movie window of a WSA member (slot is global state,
    kWSASlots=6, script_tim.h:158); op6 = video frame events (explicit 0-based
    frame numbers, paced by the chain delays — NOT the WSA's own delay);
    op10 = audio (volume = param*255/100, script_tim.cpp:1047) with the op8/op9
    voc-slot lifecycle (_vocFiles[120], script_tim.h:248; op8 strips the last 4
    chars, 1034-1035); op10 with an empty slot falls back to playSoundEffect(slot)
    (1049-1054) — an ingame sfx track, resolved through the PAIRED index
    (vocIndex = kLoLIngameSfxIndex[2*track], sound_lol.cpp:220);
  - op25 execOpcode dispatches the external table (intro/outro/ingame,
    script_lol.cpp:3252-3325); ingame 0x0E tlol_playSoundEffect (2801-2804)
    plays sfx at volume 255; intro 0x04 tlol_processWsaFrame (2621-2647) is video;
  - op20/21/22 loops: full iterations; continueLoop jumps ip to loopIp and the
    engine advances past it (440-444), so the body restarts at loopIp+1;
    the random factor wait (1087-1092) is modelled as 0 (deterministic lower
    bound, noted);
  - op23 resetAllRuntimes re-bases every active function's nextTime to now
    (1102-1108) — a no-op on schedule;
  - op28/29 dialogue: no clock pause (return -3 -> default, 427-430), noted.

TIM classes: LOLINTRO.TIM/LOLFINAL.TIM run on the BASE interpreter
(sequences_lol.cpp:259, 1141) with the intro/outro external tables and op1 =
stopCurFunc; every other TIM runs on TIMInterpreter_LoL (lol.cpp:1154) with the
ingame table (script_lol.cpp:1350) and op1 = stopAllFuncs (1364-1374).

wav resolution follows Sound::wavFileOf (sound.cpp:218-277): directory scan of
game/audio/wav, prefix sfx/ for isSfx=true (op10 and ext-sound both play with
isSfx=true), language eng scored +2, fallback first candidate (271-273).

Outputs: run/TIM-SIM-V3-TRACE.tsv, run/TIM-SIM-V3-WINDOWS.tsv,
run/TIM-SIM-V3-SELFCHECK.txt (written by the caller; this module exposes the
Sim objects).
"""
import json
import os
import sys
from collections import OrderedDict

ROOT = os.environ.get("LOLROOT", "/home/vaskes/loltest/LOL.new")
TICK = 16  # ms, kyra_v1.cpp:67
MAX_INSTR = 400000  # runaway guard

INTRO_TIMS = {"LOLINTRO.TIM"}
OUTRO_TIMS = {"LOLFINAL.TIM"}


def tim_class(name):
    if name.upper() in INTRO_TIMS:
        return "intro"
    if name.upper() in OUTRO_TIMS:
        return "outro"
    return "ingame"


class WavIndex:
    """game/audio/wav directory scan + engine-style scoring (eng first)."""

    def __init__(self, root):
        self.by_stem = {}
        base = os.path.join(root, "game", "audio", "wav")
        for dirpath, _dirs, files in os.walk(base):
            for fn in files:
                if not fn.lower().endswith(".wav"):
                    continue
                stem = fn[:-4].upper()
                rel = os.path.relpath(os.path.join(dirpath, fn), base)
                self.by_stem.setdefault(stem, []).append(rel.replace(os.sep, "/"))

    @staticmethod
    def _score(rel, lang="eng"):
        return 2 if ("/%s/" % lang) in rel.lower() or rel.lower().startswith(lang + "/") else 0

    def resolve(self, name, is_sfx=True, lang="eng"):
        """(relpath_or_None, note). Engine order: prefix match, language best;
        else any candidate (sound.cpp:271-273 'take it anyway')."""
        stem = name.upper()
        for ext in (".VOC", ".WAV"):
            if stem.endswith(ext):
                stem = stem[: -len(ext)]
        cands = self.by_stem.get(stem)
        if not cands:
            return None, "no wav candidate for %r" % name
        prefix = "sfx/" if is_sfx else "voice/"
        pref = [c for c in cands if c.lower().startswith(prefix)]
        pool = pref if pref else cands
        best = max(pool, key=lambda c: (self._score(c, lang), -len(c)))
        return best, "wav %s (prefix %s, lang %s, %d candidate(s))" % (best, prefix, lang, len(cands))


def load_tim_data(root):
    with open(os.path.join(root, "port", "data", "tim.json")) as f:
        return json.load(f)["tim"]


def load_sfx_pairs(root):
    """kLoLIngameSfxIndex records (paired: voc at 2*track, pr at 2*track+1) and
    kLoLIngameSfxFiles strings (sound_lol.cpp:207,220; staticres_lol.cpp:401,466)."""
    with open(os.path.join(root, "port", "data", "static-data-v2.json")) as f:
        tables = json.load(f)["tables"]
    return tables["kLoLIngameSfxIndex"]["records"], tables["kLoLIngameSfxFiles"]["strings"]


class Sim:
    def __init__(self, tim_name, entry, wavs, sfx_recs, sfx_files):
        self.tim = tim_name
        self.cls = tim_class(tim_name)
        self.entry = entry
        self.chains = entry["chains"]
        self.strings = entry.get("strings") or []
        self.wavs = wavs
        self.sfx_recs = sfx_recs
        self.sfx_files = sfx_files
        self.windows = []      # all op2 windows (open or completed)
        self.events = []       # (t, slot, wav_rel, volume, kind, evidence)
        self.frames = []       # (t, slot, frame, evidence)
        self.notes = []        # (t, evidence, text)
        self.truncated = False
        self._voc = {}
        # func[0] auto-starts on first exec (script_tim.cpp:388-391), nextTime=0
        self.funcs = [None] * max(len(self.chains), 1)
        self.funcs[0] = self._newfunc(0, 0, "auto")
        self.now = 0
        self.executed = 0

    def _newfunc(self, chain, next_time, started_by):
        return {"chain": chain, "ip": 0, "nextTime": next_time, "loopIp": None,
                "active": True, "startedBy": started_by}

    # ---- the loop ---------------------------------------------------------
    def run(self):
        while True:
            pend = [f for f in self.funcs if f and f["active"]]
            if not pend:
                break
            pend.sort(key=lambda f: (f["nextTime"], f["chain"]))
            f = pend[0]
            if f["nextTime"] > self.now:
                self.now = f["nextTime"]
            if not self.step(f):
                break
        # windows still open when every function is done: the TIM unloads here
        # (showIntro freeAnimStruct loop, sequences_lol.cpp:316-317) — the slot
        # dies at the end of the simulation. In a truncated (runaway-guard) sim
        # the end time is meaningless: leave close=None, the census flags it.
        if not self.truncated:
            for w in self.windows:
                if w["close"] is None:
                    w["close"] = self.now
                    w["open_at_end"] = True
        else:
            # memory (M003): a truncated sim holds up to MAX_INSTR loop
            # iterations of frame events and the open windows never closed —
            # their frame list is meaningless for the census (ambient members
            # pass through to v2). Keep the count, drop the list, free the
            # global frame log.
            for w in self.windows:
                if w["close"] is None:
                    w["open_frames"] = len(w["frames"])
                    w["frames"] = []
                    w["open_truncated"] = True
            self.frames = []
        return self

    def step(self, f):
        """Execute one instruction of f at its firing time. False = guard tripped."""
        ch = self.chains[f["chain"]]
        k = f["ip"]
        if k < 0 or k >= len(ch):
            f["active"] = False
            return True
        ins = ch[k]
        op, delay = ins[0], ins[1]
        params = ins[3:]
        sched = f["nextTime"]
        t = max(self.now, sched)  # firing time (catch-up bursts share `now`)
        ev = "%s:chain%d:instr%d:op%d" % (self.tim, f["chain"], k, op)
        self.executed += 1
        if self.executed > MAX_INSTR:
            self.truncated = True
            self.notes.append((t, ev, "RUNAWAY GUARD"))
            return False

        jump = False  # set when the instruction reassigns ip (op21)

        if op == 0:    # initFunc0 (864-871): reset func0 (nextTime untouched by engine)
            self.funcs[0] = self._newfunc(0, sched, "op0")
        elif op == 1:  # stopCurFunc (base) / stopAllFuncs (LoL)
            if self.cls == "ingame":
                for g in self.funcs:
                    if g:
                        g["active"] = False
            else:
                f["active"] = False
        elif op == 2:  # initWSA (886-951) — window opens
            slot, si = params[0], params[1]
            name = self.strings[si] if si < len(self.strings) else "?"
            # re-init of an open slot replaces it (TimAnimator::init overwrites
            # anim->wsa, animator_tim.cpp:77-86): the previous window of that
            # slot ends here, replaced=True.
            for w in self.windows:
                if w["slot"] == slot and w["close"] is None:
                    w["close"] = t
                    w["sched_close"] = sched
                    w["close_instr"] = None
                    w["replaced"] = True
                    break
            self.windows.append({
                "slot": slot, "member": name.upper(), "start": t, "sched_start": sched,
                "flags": params[5] if len(params) > 5 else 0, "params": params,
                "chain": f["chain"], "instr": k, "frames": [], "events": [],
                "close": None, "close_instr": None, "replaced": False,
            })
        elif op == 3:  # uninitWSA (953-971) — window closes
            slot = params[0]
            for w in reversed(self.windows):
                if w["slot"] == slot and w["close"] is None:
                    w["close"] = t
                    w["sched_close"] = sched
                    w["close_instr"] = k
                    break
        elif op == 4:  # initFunc (973-981): start chain, nextTime keeps 0 -> catch-up
            fi = params[0]
            while len(self.funcs) <= fi:
                self.funcs.append(None)
            self.funcs[fi] = self._newfunc(fi, 0, "op4")
        elif op == 5:  # stopFunc (983-988)
            fi = params[0]
            if fi < len(self.funcs) and self.funcs[fi]:
                self.funcs[fi]["active"] = False
        elif op == 6:  # wsaDisplayFrame (990-993) — VIDEO
            slot, frame = params[0], params[1]
            self.frames.append((t, slot, frame, ev))
            self._attribute_frame(slot, t, frame, ev)
        elif op == 7:  # displayText (995-1001): voice via $text needs langData
            self.notes.append((t, ev, "displayText textId=%s (voice via $text not modelled)"
                               % (params[0] if params else "?")))
        elif op == 8:  # loadVocFile (1003-1037)
            si, slot = params[0], params[1]
            raw = self.strings[si] if si < len(self.strings) else ""
            self._voc[slot] = raw[: -4] if len(raw) > 4 else raw
        elif op == 9:  # unloadVocFile (1039-1043)
            self._voc[params[0]] = ""
        elif op == 10:  # playVocFile (1045-1057) — AUDIO
            self._play_voc(t, sched, params, ev)
        elif op == 12:
            self.notes.append((t, ev, "loadSoundFile (1059-1067)"))
        elif op == 13:
            self.notes.append((t, ev, "playMusicTrack %s (1069-1072)" % (params[0] if params else "?")))
        elif op == 20:  # setLoopIp (1074-1077)
            f["loopIp"] = k
        elif op == 21:  # continueLoop (1079-1095)
            if f["loopIp"] is None:
                pass  # no loop: ip simply advances past this instruction
            else:
                factor = params[0] if params else 0
                if factor:
                    self.notes.append((t, ev, "continueLoop factor=%d: random wait modelled as 0" % factor))
                f["ip"] = f["loopIp"]  # engine: ip = loopIp, then 440-444 advances past it
                jump = True
        elif op == 22:  # resetLoopIp (1097-1100)
            f["loopIp"] = None
        elif op == 23:  # resetAllRuntimes (1102-1108): re-base actives to now
            for g in self.funcs:
                if g and g["active"]:
                    g["nextTime"] = t
        elif op == 25:  # execOpcode (1110-1133) — external table
            self._exec_opcode(t, params, ev)
        elif op == 26:  # initFuncNow (1135-1141): nextTime = now
            fi = params[0]
            while len(self.funcs) <= fi:
                self.funcs.append(None)
            self.funcs[fi] = self._newfunc(fi, t, "op26")
        elif op == 27:  # stopFuncNow (1143-1149)
            fi = params[0]
            if fi < len(self.funcs) and self.funcs[fi]:
                self.funcs[fi]["active"] = False
        elif op in (28, 29):
            self.notes.append((t, ev, "dialogue op%d: no clock pause (427-430)" % op))
        else:
            self.notes.append((t, ev, "opcode %d not modelled" % op))

        # generic advance (script_tim.cpp:440-444): ip += len; nextTime += delay(NEXT) * tick
        # accumulation is from the SCHEDULED time (catch-up keeps the schedule)
        new_ip = f["ip"] + 1
        nxt_delay = ch[new_ip][1] if new_ip < len(ch) else 0
        f["ip"] = new_ip
        f["nextTime"] = sched + nxt_delay * TICK
        return True

    # ---- audio helpers ----------------------------------------------------
    def sfx_track_to_name(self, track):
        if track is None or track < 0 or track * 2 + 1 >= len(self.sfx_recs):
            return None, "sfx track %s out of range" % track
        voc = self.sfx_recs[track * 2]["soundIndex"]
        if voc is None or voc < 0 or voc >= len(self.sfx_files):
            return None, "sfx track %d: vocIndex %s (no voc; DOS midi/pcspk path, sound_lol.cpp:231-240)" % (track, voc)
        name = self.sfx_files[voc]
        if name.upper() == "EMPTY":
            return None, "sfx track %d: EMPTY" % track
        return name, "sfx track %d -> vocIndex %d -> %s (sound_lol.cpp:207-230)" % (track, voc, name)

    def _emit_audio(self, t, slot, wav, volume, kind, evidence):
        self.events.append((t, slot, wav, volume, kind, evidence))

    def _play_voc(self, t, sched, params, ev):
        slot = params[0]
        vol_pct = params[1] if len(params) > 1 else 100
        volume = (vol_pct * 255) // 100  # script_tim.cpp:1047
        loaded = self._voc.get(slot, "")
        if loaded:
            wav, note = self.wavs.resolve(loaded, is_sfx=True)
            self._emit_audio(t, slot, wav, volume, "voc", "%s slot%d=%r %s" % (ev, slot, loaded, note))
            self._attribute_audio(slot, t, wav, volume, "voc", ev)
        elif slot == 7:
            self.notes.append((t, ev, "playVocFile slot7 -> playTrack(7): music, not member audio"))
        else:
            name, note = self.sfx_track_to_name(slot)
            if name:
                wav, wnote = self.wavs.resolve(name, is_sfx=True)
                self._emit_audio(t, slot, wav, 255, "sfx-fallback",
                                 "%s slot%d empty -> %s; %s" % (ev, slot, note, wnote))
                self._attribute_audio(slot, t, wav, volume, "sfx-fallback", ev)
            else:
                self.notes.append((t, ev, "playVocFile slot%d: %s" % (slot, note)))

    def _attribute_frame(self, slot, t, frame, ev):
        for w in reversed(self.windows):
            if w["slot"] == slot and w["close"] is None:
                w["frames"].append((t - w["start"], frame, ev))
                return

    def _attribute_audio(self, slot, t, wav, volume, kind, ev):
        # Audio events are GLOBAL in the engine (voicePlay/snd_playSoundEffect
        # do not target a WSA slot): a sound belongs to a member's clip when it
        # fires while that member's window is open — time containment, not slot
        # equality (op10's slot is a VOC slot, _vocFiles[120], a different
        # namespace from the WSA slots; BRIDGE's events use voc slots 22..29
        # while its window is WSA slot 1). Overlapping windows each get the
        # sound: per-member clips stay independent.
        for w in self.windows:
            if w["close"] is None:
                w["events"].append((t - w["start"], wav, volume, kind, ev))

    # ---- external opcodes ---------------------------------------------------
    def _exec_opcode(self, t, params, ev):
        if not params:
            return
        opcode, rest = params[0], params[1:]
        tag = "%s:ext%d" % (ev, opcode)
        if self.cls == "intro":
            if opcode == 0x04:  # tlol_processWsaFrame (2621-2647) — VIDEO
                slot = rest[0] if rest else -1
                frame = rest[1] if len(rest) > 1 else -1
                self.frames.append((t, slot, frame, tag))
                self._attribute_frame(slot, t, frame, tag)
            elif opcode == 0x05:
                self.notes.append((t, tag, "displayText: voice via $text not modelled"))
            else:
                self.notes.append((t, tag, "intro ext opcode (palette/text/etc)"))
        elif self.cls == "outro":
            if opcode == 0x0C:  # tlol_displayAnimFrame (2920-2934) — VIDEO
                slot = rest[0] if rest else -1
                frame = rest[1] if len(rest) > 1 else -1
                if frame == 0xFFFF:
                    self.notes.append((t, tag, "displayAnimFrame 0xFFFF: full-screen copyRegion, not a frame"))
                else:
                    self.frames.append((t, slot, frame, tag))
                    self._attribute_frame(slot, t, frame, tag)
            elif opcode == 0x0E:
                self.notes.append((t, tag, "displayText: voice via $text not modelled"))
            elif opcode == 0x0B:
                self.notes.append((t, tag, "fadeOutSound"))
            else:
                self.notes.append((t, tag, "outro ext opcode (no member media)"))
        else:  # ingame
            if opcode == 0x0E:  # tlol_playSoundEffect (2801-2804) — AUDIO vol 255
                track = rest[0] if rest else -1
                name, note = self.sfx_track_to_name(track)
                if name:
                    wav, wnote = self.wavs.resolve(name, is_sfx=True)
                    self._emit_audio(t, -1, wav, 255, "ext-sfx",
                                     "%s %s; %s" % (tag, note, wnote))
                    # global sound: attribute to every open window (per-member clips)
                    for w in self.windows:
                        if w["close"] is None:
                            w["events"].append((t - w["start"], wav, 255, "ext-sfx", tag))
                else:
                    self.notes.append((t, tag, note))
            elif opcode == 0x0C:
                self.notes.append((t, tag, "playMusicTrack"))
            elif opcode == 0x0B:
                self.notes.append((t, tag, "loadSoundFile (preload)"))
            elif opcode == 0x0D:
                self.notes.append((t, tag, "playDialogueTalkText"))
            else:
                self.notes.append((t, tag, "ingame ext opcode (no member media)"))


def simulate_all(root, verbose=False):
    wavs = WavIndex(root)
    sfx_recs, sfx_files = load_sfx_pairs(root)
    data = load_tim_data(root)
    sims = OrderedDict()
    for tim_name in sorted(data.keys()):
        s = Sim(tim_name, data[tim_name], wavs, sfx_recs, sfx_files)
        s.run()
        sims[tim_name] = s
        if verbose:
            closed = sum(1 for w in s.windows if w["close"] is not None)
            print("%-18s %s instr=%d windows=%d/%d closed frames=%d audio=%d notes=%d trunc=%s"
                  % (tim_name, s.cls, s.executed, closed, len(s.windows),
                     len(s.frames), len(s.events), len(s.notes), s.truncated))
    return sims


if __name__ == "__main__":
    sims = simulate_all(ROOT, verbose="-v" in sys.argv)
    tot_w = sum(1 for s in sims.values() for w in s.windows if w["close"] is not None)
    tot_o = sum(len(s.windows) for s in sims.values())
    tot_e = sum(len(s.events) for s in sims.values())
    tot_f = (sum(len(s.frames) for s in sims.values())
             + sum(w.get("open_frames", 0) for s in sims.values() for w in s.windows))
    trunc = [n for n, s in sims.items() if s.truncated]
    print("simulated %d TIMs: windows closed %d/%d, frames %d, audio events %d, truncated %s"
          % (len(sims), tot_w, tot_o, tot_f, tot_e, trunc))
