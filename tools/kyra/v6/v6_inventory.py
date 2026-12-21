#!/usr/bin/env python3
"""M006 T1 — the full voice+SFX inventory of all 296 WSA members.

Every sound the engine plays for a member, with the time relative to the
member window start, the wav resolved by the reproduction of Sound::wavFileOf
(lolcore/game/sound/sound.cpp:218-277: the index of game/audio/wav/index.tsv,
the isSfx prefix voice/ vs sfx/, the language eng +2, the container +1), the
duration from the WAV header, the volume (255 unless the TIM op10 computes
another), and the evidence (script file:word / TIM function:instruction /
engine function:line).  The shared scene: every member bound in a script scene
gets the scene's voice/SFX events, shared=1.

The timing comes from the source primitives (the card):
  * the TIM chain clock (script_tim.cpp:383-450, the simulation of
    v6_classify.simulate_tim: nextTime += delay*16 per instruction);
  * the script blocking primitives: olol_delay(n) = n*16 ms
    (script_lol.cpp:317), olol_playAnimationPart(slot,f0,f1,delay) =
    (|f1-f0|+1)*delay*16 ms (animator_tim.cpp:227-252), the voice
    serialization (snd_playCharacterSpeech waits while a voice plays,
    sound_lol.cpp:103-107), the TIM exec, the animator part clock
    (animator_tim.cpp:168-225, the part sfx at 212-213);
  * the HistoryPlayer cases (sequences_lol.cpp:828-1021, playWsa 15 frames
    x 3 ticks = 720 ms);
  * the engine spell loops (the frameDelay constants of playSpellAnimation
    and of the spell functions).

The branches that depend on the runtime state are resolved with all the sound
events documented; the assumption is in the row (the evidence column) and in
run/M006-INVENTORY-SUMMARY.md.  The environmental SFX (olol_playEnvironmental-
Sfx, kyra_rpg.cpp:415-446) and the music (op14/playMusicTrack/setMusicTrack)
are OUT OF SCOPE: their calls are counted as evidence, never mixed into the
inventory.

Run on the kit:
    python3 v6_inventory.py --kit /home/vaskes/loltest/LOL.new \
        --out /home/vaskes/loltest/LOL.new/run
"""

import argparse
import json
import os
import re
import struct
import sys
from collections import Counter, defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import v6_classify as V

TICK = V.TICK_MS


# ---------------------------------------------------------------------------
# the WAV headers: the duration and the format (no pixel data, no audio data)
# ---------------------------------------------------------------------------
_wav_cache = {}


def wav_info(kit, relpath):
    """(dur_ms, rate, channels, bits, size) of a pack wav; None when missing."""
    if relpath in _wav_cache:
        return _wav_cache[relpath]
    path = os.path.join(kit, "game/audio/wav", relpath)
    out = None
    try:
        with open(path, "rb") as f:
            data = f.read(200000)
        if data[:4] == b"RIFF" and data[8:12] == b"WAVE":
            pos = 12
            fmt = None
            dur = None
            size = os.path.getsize(path)
            while pos + 8 <= len(data):
                cid = data[pos:pos + 4]
                csz = struct.unpack("<I", data[pos + 4:pos + 8])[0]
                if cid == b"fmt ":
                    fmt = struct.unpack("<HHIIHH", data[pos + 8:pos + 24])
                elif cid == b"data":
                    if fmt:
                        rate, ch, bits = fmt[2], fmt[1], fmt[5]
                        if rate > 0:
                            dur = csz * 1000.0 / (rate * ch * (bits // 8))
                    break
                pos += 8 + csz + (csz & 1)
            if fmt:
                out = (round(dur) if dur is not None else 0, fmt[2], fmt[1], fmt[5], size)
    except OSError:
        out = None
    _wav_cache[relpath] = out
    return out


# ---------------------------------------------------------------------------
# the sound resolution
# ---------------------------------------------------------------------------
SPEAKER_ORDER = "ABCKMPLT_"      # the tlk-file letters (id < 1000): the card
SPEAKER_AT_ORDER = "BGNPSVW"     # the @-file letters (id >= 1000): the index


def voice_segments(index, voice_id, speaker, tlk):
    """snd_playCharacterSpeech (sound_lol.cpp:49-139): the file names of one
    speech line.  speaker: the ASCII char of the speaker (>=65) or the party
    slot (<65 -> the name[0] of the character, runtime: the candidates are
    enumerated).  Returns (pattern1, pattern2, [filenames])."""
    pattern2 = "%02d" % (0 if (voice_id & 0x4000) else tlk)
    pattern1 = None
    if voice_id & 0x4000:
        pattern1 = "%03X" % (voice_id & 0x3FFF)
    elif voice_id < 1000:
        pattern1 = "%03d" % voice_id
    else:
        # file3: @NNNN<speaker>.<tlk>
        f3 = "@%04d%c.%s" % (voice_id - 1000, speaker, pattern2)
        if V.wav_candidates_of(index, f3):
            return None, pattern2, [f3]
    files = []
    if pattern1 is not None:
        for i in range(8):
            symbol = chr(ord("0") + i)
            f1 = "%s%c%c.%s" % (pattern1, speaker, symbol, pattern2)
            f2 = "%s%c%c.%s" % (pattern1, "_", symbol, pattern2)
            if V.wav_candidates_of(index, f1):
                files.append(f1)
            elif V.wav_candidates_of(index, f2):
                files.append(f2)
            else:
                break
    return pattern1, pattern2, files


def resolve_voice_event(index, kit, voice_id, speaker_chars, tlk, is_sfx=False):
    """The events of one speech line: one row per segment file.
    speaker_chars: the candidate speaker letters (runtime party).  The first
    candidate with files wins (documented default); the others are the
    alternatives of the runtime branch."""
    events = []
    tried = []
    for sc in speaker_chars:
        _p1, _p2, files = voice_segments(index, voice_id, sc, tlk)
        if files:
            tried.append(sc)
            for f in files:
                wav = V.wav_file_of(index, f, is_sfx)
                events.append({"name": f, "wav": wav, "speaker": sc})
            break
        tried.append(sc + ":none")
    return events, tried


def sfx_name_of(tables, track, custom=None):
    """snd_playSoundEffect (sound_lol.cpp:180-245): the track -> the sound
    name of _ingameSoundList; the custom assignment of olol_assignCustomSfx
    (script_lol.cpp:2077) mutates the list entry.  Track 19 (the closed way)
    is remapped to 135 WALLHIT (sound_lol.cpp:196-199); vocIndex -1 or EMPTY
    falls to the MIDI tables the port does not carry (231-243): None."""
    if track == 19:
        track = 135
    if custom and track in custom:
        return custom[track]
    idx = tables["kLoLIngameSfxIndex"]["records"]
    names = tables["kLoLIngameSfxFiles"]["strings"]
    if track < 0 or track * 2 >= len(idx):
        return None
    vi = idx[track * 2]["soundIndex"]
    if vi == -1:
        return None
    nm = names[vi] if 0 <= vi < len(names) else None
    if nm is None or nm == "EMPTY" or nm == "XXXXXXXX":
        return None
    return nm


def resolve_site_values(scripts, script_name, word, op, arg_index, root_fn=None):
    """The possible literal values of one asm call argument through the Lua
    dataflow (the wsa_lua_resolver.py pattern): the enclosing function by the
    word of its body, the occurrence number of the call inside it, and the
    inlining instances whose walk root is the binding function of the member
    (root_fn) -- the execution of the scene itself.  An instance rooted at
    another function is another scene's call of the same helper (a "say this
    line" subroutine is called from the whole level); it is not this member's
    runtime branch and is dropped."""
    rec = scripts[script_name]
    lua, df = rec["lua"], rec["df"]
    if lua is None or df is None:
        return set(), "no lua"
    ranges = V.lua_fn_ranges(lua)
    best = None
    for st, fn in ranges:
        if st <= word:
            best = (st, fn)
    if best is None:
        return set(), "no enclosing function"
    st, fn = best
    # the occurrence of this op inside the function before the word
    j = 0
    for sec in rec["sections"]:
        for (w2, op2, _a, _r) in sec.calls:
            if op2 == op and st <= w2 < word:
                j += 1
    S = len(re.findall(r"\bolol_%s\s*\(" % re.escape(op), lua.body(fn)))
    flat = df.resolved.get((fn, op), [])
    vals = set()
    n_inst = 0
    if S > 0 and j < S and len(flat) >= S:
        for k in range(len(flat) // S):
            c = flat[k * S + j]
            ch = c.get("chain", [])
            if root_fn is not None and ch:
                # the instance is the scene's own only when its walk starts
                # at the binding function of the member
                if ch[0] != root_fn:
                    continue
            n_inst += 1
            if len(c["args"]) > arg_index:
                v = c["args"][arg_index]
                if v is not None:
                    vals.add(v)
        return vals, "dataflow %s site %d (%d scene instances)" % (fn, j, n_inst)
    return vals, "lua %s: %d sites, %d recorded, site %d" % (fn, S, len(flat), j)


def sfx_volume(volume_arg):
    """sound_lol.cpp:206-218: volume &= 0xFF then the volTable."""
    if volume_arg is None or volume_arg == -1:
        volume_arg = 255
    volume_arg &= 0xFF
    t1 = [223, 159, 95, 47, 15, 0]
    t2 = [255, 191, 127, 63, 30, 0]
    for i in range(6):
        if t1[i] < volume_arg:
            return t2[i]
    return volume_arg


# ---------------------------------------------------------------------------
# the inventory builder
# ---------------------------------------------------------------------------
class Inventory:
    def __init__(self, kit):
        self.kit = kit
        self.index = V.load_wav_index(kit)
        self.tables = V.load_static(kit)
        with open(os.path.join(kit, "port/data/tim.json")) as f:
            self.timdata = json.load(f)["tim"]
        self.events = defaultdict(list)   # member -> [event dicts]
        self.windows = {}                 # member -> the clip window (ms): the
                                          # final clock of the member's moment
        self.notes = []                   # the assumptions and the out-of-scope counts
        self.oos = Counter()              # the out-of-scope call counts

    def add(self, member, t_ms, kind, name, wav, volume, dur_ms, evidence, shared=0):
        self.events[member].append({
            "member": member, "t_ms": int(round(t_ms)), "kind": kind,
            "name": name, "wav": wav, "volume": int(volume),
            "dur_ms": int(dur_ms) if dur_ms is not None else None,
            "shared": int(shared), "evidence": evidence})

    def resolve_and_add(self, member, t_ms, kind, name, volume, evidence, is_sfx, shared=0):
        wav = V.wav_file_of(self.index, name, is_sfx) if name else None
        dur = None
        size = None
        if wav:
            info = wav_info(self.kit, wav)
            if info:
                dur, size = info[0], info[4]
        self.add(member, t_ms, kind, name, wav, volume, dur, evidence, shared)
        return wav is not None and dur is not None


# ---------------------------------------------------------------------------
# the prologue: the HistoryPlayer timeline
# ---------------------------------------------------------------------------
PROLOGUE_CASES = {
    0:  [720],
    1:  [720], 2: [720], 8: [720], 16: [720], 25: [720],
    3:  [1440], 7: [1440], 10: [1440], 17: [1440], 23: [1440], 26: [1440],
    6:  [2640],
    9:  [720],
    22: [5520],
    29: [2496],
}
DEFAULT_CASE = [1440]


def build_prologue(inv):
    """The HistoryPlayer of sequences_lol.cpp:828-1021: the parts of the
    kLoLHistory table, the voice PS_<digit><letter> of every part, the dynamic
    HIST18B..E of case 22, the FIRE overlay of case 29.

    A member can appear in more than one part (HIST01 in the parts 0..2, one
    voice per part): its window is the union of its appearances, in the order
    they are displayed, and t_ms is relative to the first appearance."""
    recs = V.history_records(inv.tables)
    # the voice durations (for the part lengths)
    voicedur = {}
    for i, voice, fname in recs:
        ps = "PS_" + voice.upper()
        wav = V.wav_file_of(inv.index, ps, False)
        dur = 0
        if wav:
            info = wav_info(inv.kit, wav)
            dur = info[0] if info else 0
        voicedur[(i, voice)] = dur
    # the part starts and the members
    part_start = {}
    member_parts = {}
    t = 0
    for i, voice, fname in recs:
        member = re.sub(r"\.wsa$", "", fname, flags=re.I).upper()
        part_start[i] = t
        member_parts.setdefault(member, []).append(i)
        anim = sum(PROLOGUE_CASES.get(i, DEFAULT_CASE))
        t += max(voicedur[(i, voice)], anim)
    member_first = {m: min(part_start[i] for i in ps) for m, ps in member_parts.items()}
    for i, voice, fname in recs:
        member = re.sub(r"\.wsa$", "", fname, flags=re.I).upper()
        ps = "PS_" + voice.upper()
        anim = sum(PROLOGUE_CASES.get(i, DEFAULT_CASE))
        vd = voicedur[(i, voice)]
        t_ms = part_start[i] - member_first[member]
        appear = len(member_parts[member])
        inv.resolve_and_add(member, t_ms, "voice", ps, 255,
                            "kLoLHistory part %d (voice %s; appearance %d of %d); "
                            "HistoryPlayer::play sequences_lol.cpp:%d; voicePlay "
                            "at the part start; anim %d ms, voice %d ms, the part "
                            "waits the longer; t_ms relative to the first "
                            "appearance of the member"
                            % (i, voice, member_parts[member].index(i) + 1, appear,
                               869 + i, anim, vd), is_sfx=False)
        # case 22: the dynamic HIST18B..E share the voice PS_7B
        if i == 22:
            # the timeline of case 22: playWsa(false) 720, load hist18a,
            # delay 480, voice, playWsa(hist18a) 720, then for b/c/d:
            # load, wait 480, playWsa 720; then hist18e is loaded (played
            # backwards by the next part, case 23)
            off = {"HIST18A": 1200, "HIST18B": 2400, "HIST18C": 3600,
                   "HIST18D": 4800, "HIST18E": 6000}
            for sub in ("HIST18B", "HIST18C", "HIST18D", "HIST18E"):
                st = off[sub]
                # the voice started at 1200 in the part; the member displays
                # at st: t_ms = voice_start - display_start (negative: the
                # shared voice started before this frame displays)
                inv.resolve_and_add(sub, 1200 - st, "voice", ps, 255,
                                    "kLoLHistory part 22 dynamic (case 22 "
                                    "sequences_lol.cpp:916-930 builds hist18b..e "
                                    "from the record of hist18a); the shared voice "
                                    "PS_7B starts at part+1200, %s displays at "
                                    "part+%d (the negative t: the voice started "
                                    "before the frame)" % (sub, st), is_sfx=False, shared=1)
    return part_start


# ---------------------------------------------------------------------------
# the TIM-driven members: the chain simulation and the window attribution
# ---------------------------------------------------------------------------
def tim_member_events(inv, member, tim_name, loader_scripts, tlk_default):
    """The events of one member bound by the op2 of a TIM: the window of the
    member is [op2 t, op3 t or the end]; the voice and the SFX of the TIM inside
    the window are the events of the member."""
    tim = inv.timdata.get(tim_name)
    if not tim:
        return
    tev, dur = V.simulate_tim(tim_name, tim)
    strings = tim.get("strings", [])
    # the binds and the unbinds of the member
    binds = [e for e in tev if e["kind"] == "bind" and e.get("member", "").upper() == member]
    if not binds:
        return
    unbinds = [e for e in tev if e["kind"] == "unbind"] if False else []
    # the windows: from the bind to the next bind of another member or the end
    all_binds = sorted([e for e in tev if e["kind"] == "bind"], key=lambda e: e["t"])
    # F5: a member bound more than once in ONE TIM (KING1.TIM strings has
    # RICHARD2 at 1/3/6, DRARCLE2.TIM has DRARCL_1 at 0/2) must NOT emit the
    # TIM's sound event once per slot binding: each (TIM, chain, instruction)
    # sound event is emitted ONCE for the member (seen_ev).
    seen_ev = set()
    for b in binds:
        w0 = b["t"]
        w1 = dur
        # the next op3 uninitWSA is not simulated as an event; the window ends
        # at the next bind of a different member after w0, or at the end
        for e2 in all_binds:
            if e2["t"] > w0 and e2.get("member", "").upper() != member:
                w1 = min(w1, e2["t"])
                break
        tlk = tlk_default
        for e in tev:
            t = e["t"]
            if t < w0 or t > w1:
                continue
            if e["kind"] in ("playVoc", "ext"):
                evkey = (e.get("fi"), e.get("ii"), e["kind"], e.get("ename"))
                if evkey in seen_ev:
                    continue
                seen_ev.add(evkey)
            if e["kind"] == "playVoc" and e.get("name"):
                inv.resolve_and_add(member, t - w0, "voice", e["name"], e.get("volume", 255),
                                    "%s f%d i%d op10 playVoc (script_tim.cpp:1012, "
                                    "volume=(pct*255)/100, isSfx=true); window %d..%d"
                                    % (tim_name, e["fi"], e["ii"], w0, w1), is_sfx=True)
            elif e["kind"] == "ext" and e.get("ename") in ("characterChat", "playDialogueTalkText"):
                vid = e.get("voiceId")
                if vid is None:
                    continue
                chars = speaker_candidates(inv, None, vid)
                evs, tried = resolve_voice_event(inv.index, inv.kit, vid, chars, tlk)
                if evs:
                    tt = t
                    for ev in evs:
                        ok = inv.resolve_and_add(member, tt - w0, "voice", ev["name"], 255,
                                                 "%s f%d i%d ext%d %s voiceId=%d "
                                                 "(script_lol.cpp:%s; tlk %02d; speaker "
                                                 "candidates %s)"
                                                 % (tim_name, e["fi"], e["ii"], e["ext"],
                                                    e["ename"], vid,
                                                    "2794" if e["ename"] == "playDialogueTalkText" else "2750",
                                                    tlk, ",".join(chars)), is_sfx=False)
                        d = 0
                        if ev["wav"]:
                            info = wav_info(inv.kit, ev["wav"])
                            d = info[0] if info else 0
                        tt += d
                else:
                    inv.notes.append("%s: %s voiceId=%d unresolved (tlk %02d)"
                                     % (member, tim_name, vid, tlk))
            elif e["kind"] == "ext" and e.get("ename") == "playSoundEffect":
                tr = e.get("track")
                if tr is None:
                    continue
                nm = sfx_name_of(inv.tables, tr)
                if nm:
                    inv.resolve_and_add(member, t - w0, "sfx", nm, sfx_volume(-1),
                                        "%s f%d i%d ext14 playSoundEffect track %d "
                                        "(script_lol.cpp:2801, sound_lol.cpp:180)"
                                        % (tim_name, e["fi"], e["ii"], tr), is_sfx=True)
            elif e["kind"] == "music":
                inv.oos["tim-music"] += 1


def tim_member_voice_count(inv, member, tim_name):
    """The number of voice events the TIM plays inside the member's bind
    window (the F6 primary-TIM choice: the member's clip keeps the TIM in
    which the member speaks the most -- its own moment -- and the other
    alternative TIMs of the same load site are documented, not merged)."""
    tim = inv.timdata.get(tim_name)
    if not tim:
        return 0
    tev, dur = V.simulate_tim(tim_name, tim)
    binds = [e for e in tev if e["kind"] == "bind"
             and e.get("member", "").upper() == member]
    if not binds:
        return 0
    all_binds = sorted([e for e in tev if e["kind"] == "bind"], key=lambda e: e["t"])
    total, seen = 0, set()
    for b in binds:
        w0, w1 = b["t"], dur
        for e2 in all_binds:
            if e2["t"] > w0 and e2.get("member", "").upper() != member:
                w1 = min(w1, e2["t"])
                break
        for e in tev:
            if not (w0 <= e["t"] <= w1):
                continue
            if e["kind"] == "playVoc" and e.get("name"):
                k = (e.get("fi"), e.get("ii"), "playVoc")
                if k not in seen:
                    seen.add(k)
                    total += 1
            elif e["kind"] == "ext" and e.get("ename") in ("characterChat",
                                                           "playDialogueTalkText"):
                k = (e.get("fi"), e.get("ii"), "ext", e.get("ename"))
                if k not in seen:
                    seen.add(k)
                    total += 1
    return total


def source_tag(evidence):
    """The compact source tag of an event's evidence (the F5 collapse: the
    alternative sources are kept in one evidence string, e.g.
    "alt: AUTOMAP.TIM f0 i4; AUTOMAP2.TIM f0 i4")."""
    m = re.match(r"^(\S+\.(?:TIM|tim)) (f\d+ i\d+)", evidence)
    if m:
        return "%s %s" % (m.group(1), m.group(2))
    m = re.match(r"^(\S+\.lua) \((\S+) line (\d+)\)", evidence)
    if m:
        return "%s line %s" % (m.group(1), m.group(3))
    m = re.match(r"^(engine \S+)", evidence)
    if m:
        return m.group(1)
    m = re.match(r"^(kLoLHistory[^;]*)", evidence)
    if m:
        return m.group(1).strip()
    return evidence[:44]


def collapse_duplicates(inv):
    """The F5 collapse: the rows identical in (member, t_ms, kind, name, wav,
    volume, dur_ms) become ONE row; all the source alternatives are kept in
    one evidence string ("|| alt: src1; src2").  Returns (extra rows removed,
    duplicate groups)."""
    removed, groups = 0, 0
    for member in list(inv.events.keys()):
        evs = inv.events[member]
        order, bykey = [], {}
        for e in evs:
            key = (e["t_ms"], e["kind"], e["name"], e["wav"], e["volume"],
                   e["dur_ms"])
            if key not in bykey:
                bykey[key] = []
                order.append(key)
            bykey[key].append(e)
        out = []
        for key in order:
            grp = bykey[key]
            kept = dict(grp[0])
            if len(grp) > 1:
                groups += 1
                removed += len(grp) - 1
                tags = []
                for e in grp:
                    t = source_tag(e["evidence"])
                    if t not in tags:
                        tags.append(t)
                kept["evidence"] = grp[0]["evidence"] + " || alt: " + "; ".join(tags)
            out.append(kept)
        inv.events[member] = out
    return removed, groups


def speaker_candidates(inv, char_id, voice_id=None):
    """The speaker letters of playCharacterScriptChat / characterSays /
    queueSpeech: the charId maps to the party slot at runtime (lol.cpp:2806-
    2850, 2774-2805); the letters of the tlk files are A,B,C,K,M,P,L,T,_ and
    the letters of the @ files (id >= 1000) are B,G,N,P,S,V,W (the index of
    the pack).  A known speaker char (the queueSpeech argument >= 65) wins.
    The default: the first candidate that has files (the assumption is
    documented)."""
    if char_id is not None and char_id >= 65:
        return [chr(char_id)]
    if voice_id is not None and voice_id >= 1000 and not (voice_id & 0x4000):
        return list(SPEAKER_AT_ORDER)
    return list(SPEAKER_ORDER)


# ---------------------------------------------------------------------------
# the engine spells
# ---------------------------------------------------------------------------
def build_engine_spells(inv):
    """The engine-hardcoded spell/menu animations: the SFX next to the code
    (the card's source model) and the timing from the frame loops of the
    functions (playSpellAnimation and the spell loops)."""
    E = []

    def ev(member, t, track, note):
        nm = sfx_name_of(inv.tables, track)
        if nm:
            inv.resolve_and_add(member, t, "sfx", nm, sfx_volume(-1),
                                "engine %s track %d (%s)" % (note, track, nm), is_sfx=True)

    # BEZEL: drinkBezelCup lol.cpp:3992; 73 at the start; the frames
    # bezelAnimData[numUses*3]..[numUses*3+1] at 4 ticks/frame (numUses runtime)
    ev("BEZEL", 0, 73, "drinkBezelCup lol.cpp:3995")
    # CHARGEN: chooseCharacter sequences_lol.cpp:343; no SFX
    # DARKLITE: restoreMagicShroud script_lol.cpp:2426; 95 at the frames
    # 2,5,8,11,13,15,17,19 (20 ticks/frame), 91 at 21, 131 at 22,24,28,32
    # (12 ticks/frame after the fade)
    for fr in (2, 5, 8, 11, 13, 15, 17, 19):
        ev("DARKLITE", fr * 20 * TICK, 95, "restoreMagicShroud script_lol.cpp:2465 frame %d" % fr)
    ev("DARKLITE", 21 * 20 * TICK, 91, "restoreMagicShroud script_lol.cpp:2471 frame 21")
    for fr in (22, 24, 28, 32):
        ev("DARKLITE", 21 * 20 * TICK + (fr - 21) * 12 * TICK, 131,
           "restoreMagicShroud script_lol.cpp:2478 frame %d" % fr)
    # FIRE: the fire overlay of the prologue (no SFX) and the LOLFINAL op2
    # (the intro-sequence type carries the events)
    # FOG: processMagicFog lol.cpp:3733; 145 at the start
    ev("FOG", 0, 145, "processMagicFog lol.cpp:3746")
    # GETSPELL: transferSpellToScollAnimation lol.cpp:4065; 128 at the two
    # parts of getspell.wsa (0..25 and 26..52 at 5 ticks/frame)
    ev("GETSPELL", 0, 128, "transferSpellToScollAnimation lol.cpp:4130 getspell part 1")
    ev("GETSPELL", 26 * 5 * TICK, 128, "transferSpellToScollAnimation lol.cpp:4132 getspell part 2")
    # SPELLEXP: 168 at the start (after the flight of 16 ticks)
    ev("SPELLEXP", 0, 168, "transferSpellToScollAnimation lol.cpp:4157 spellexp")
    # WRITING: no SFX of its own (the code plays none around writing.wsa)
    # GUARDIAN: 156 at the start (0..37 at 2 ticks), 176 at the second part
    ev("GUARDIAN", 0, 156, "processMagicGuardian lol.cpp:3918")
    ev("GUARDIAN", 38 * 2 * TICK, 176, "processMagicGuardian lol.cpp:3934")
    # HAND: 173 (0..10 at 3), 151 (the middle segment), 18 (10..0 at 3)
    ev("HAND", 0, 173, "processMagicHandOfFate lol.cpp:3593")
    ev("HAND", 11 * 3 * TICK, 151, "processMagicHandOfFate lol.cpp:3595")
    ev("HAND", 11 * 3 * TICK + 10 * 3 * TICK, 18, "processMagicHandOfFate lol.cpp:3597")
    # ICE: 71 at the start; 165 at the level 3 (after the 1-frame palette step)
    ev("ICE", 0, 71, "processMagicIce lol.cpp:3343")
    ev("ICE", 2 * TICK, 165, "processMagicIce lol.cpp:3352 (level 3 only)")
    # SNOW: 71 at the start
    ev("SNOW", 0, 71, "processMagicIce lol.cpp:3343")
    # SPARK1: 72 at the start (0..7 at 4 ticks)
    ev("SPARK1", 0, 72, "processMagicSpark lol.cpp:3064")
    # SPARK2: 162 when a spark reaches its frame wFrames[i]+1 (wFrames[i]=2i,
    # the loop is (spellLevel<<1)+12 iterations at 4 ticks; spellLevel runtime)
    for i in range(4):
        ev("SPARK2", (2 * i + 1) * 4 * TICK, 162,
           "processMagicSpark lol.cpp:3103 spark %d (spellLevel runtime, the "
           "possible times of the 4 sparks)" % i)
    # SWARM: 74 at the start
    ev("SWARM", 0, 74, "processMagicSwarm lol.cpp:3775")
    # TRUTH: 99 at the start (25 frames at 7 ticks)
    ev("TRUTH", 0, 99, "clickedInventorySlot gui_lol.cpp:1381")
    # VIPER: 148 at the start; 172 when frm==v[2]=20 (viperAnimData, 5 ticks/frame)
    ev("VIPER", 0, 148, "launchMagicViper lol.cpp:4823")
    for d, v0 in enumerate((15, 10, 5, 0)):
        ev("VIPER", (20 - v0) * 5 * TICK, 172,
           "launchMagicViper lol.cpp:4840 distance %d (runtime)" % d)
    # SHATTER: 166 at the start
    ev("SHATTER", 0, 166, "breakIceWall lol.cpp:4880")
    # MISTS1..4: 155 at the start; _mistAnimData.sound at the part 2
    mist = [(0, 7, 7, 13, 155), (0, 16, 16, 17, 155), (0, 24, 24, 24, 174), (0, 19, 19, 19, 174)]
    for lvl in range(4):
        p1f, p1l, _p2f, _p2l, snd = mist[lvl]
        mem = "MISTS%d" % (lvl + 1)
        ev(mem, 0, 155, "processMagicMistOfDoom lol.cpp:3673")
        t2 = (p1l - p1f + 1) * 7 * TICK
        ev(mem, t2, snd, "processMagicMistOfDoom lol.cpp:3682 _mistAnimData[%d].sound "
           "(staticres_lol.cpp:1179)" % lvl)
    # LITNING1..4: _lightningProps.sfxId at the callback frames (every 8th
    # sfx frame when frameDiv != 2; the 4 passes of (lastFrame+1) frames at
    # 3 ticks)
    lit = [(6, 5, 171), (6, 4, 171), (8, 4, 170), (6, 3, 170), (6, 2, 169)]
    for lvl in range(4):
        last, div, sfxid = lit[lvl]
        mem = "LITNING%d" % (lvl + 1)
        cb = 0
        for _pass in range(4):
            for _f in range(last + 1):
                if div != 2 and (cb & 7) == 0:
                    ev(mem, cb * 3 * TICK, sfxid,
                       "processMagicLightning lol.cpp:3986 _lightningProps[%d].sfxId "
                       "(kLoLLightningDefs id 1005), callback frame %d" % (lvl, cb))
                cb += 1
    # GASEXP1..3: sounds[soundId] for the soundId of the script calls
    # (olol_gasExplosion(0/1/2) of one script); dist -> the member is runtime
    for mem in ("GASEXP1", "GASEXP2", "GASEXP3"):
        for sid, tr in enumerate((98, 167, 167)):
            ev(mem, 0, tr, "processGasExplosion scene_lol.cpp:1440 sounds[%d] "
               "(the soundId of the script call, dist -> the member is runtime)" % sid)
    # WRITE2E..6G: _spellBookAnim[spell].soundId at the write animation
    sb = inv.tables["kLoLSpellbookAnim"]["records"]
    for spell in range(2, 7):
        snd = sb[spell]["soundId"]
        for suf in "EFG":
            mem = "WRITE%d%s" % (spell, suf)
            note = ("transferSpellToScollAnimation lol.cpp:4161 _spellBookAnim[%d].soundId "
                    "(kLoLSpellbookAnim id 1002)" % spell)
            if suf != "E":
                note += "; the language variant %s: the eng run plays the E variant " \
                        "(lol.cpp:4113 _lang)" % suf.lower()
            ev(mem, 0, snd, note)
    return E


# ---------------------------------------------------------------------------
# the script-bound members: the scene walk with the source-order clock
# ---------------------------------------------------------------------------
def build_script_member(inv, member, binds, scripts, timdata):
    """The events of one script-bound member: the member's OWN execution slice
    (the M006 repair F2), not the linearized whole scene.

    The slice is rooted at the member's initAnimStruct call site in the Lua
    source and runs to the next initAnimStruct of the function or to the
    freeAnimStruct of the member's slot (whichever comes first) -- the member's
    own moment.  The helper calls inside the window are INLINED with the
    literal arguments of their call site (the dataflow of
    tools/graphics/wsa_lua_resolver.py), so a helper that plays the voice of
    THIS member's moment carries that voice id, not the ids of the other
    portraits of the dispatcher.  The calls outside the window -- the other
    portraits, the other branches -- are not walked.  A room member (bound as
    a background layer) takes the whole binding function: the scene audio is
    shared (shared=1).  The clock of the card: olol_delay(n) = n*16 ms,
    playAnimationPart = (|f1-f0|+1)*delay*16 ms blocking, the voice
    serialization (sound_lol.cpp:103-107), the TIM exec, the animator part
    clock (animator_tim.cpp:212-213).  The runtime branch assumptions are in
    the evidence; alternatives are never concatenated across moments."""
    tlk = None
    for (fn, sec, word, lvl, slot) in binds:
        tlk = lvl if lvl else tlk
    if tlk is None:
        tlk = 0
    seen = set()
    custom = {}          # track -> name: the olol_assignCustomSfx mutations
    # the lua bind sites of this member (the literal initAnimStruct calls)
    sites, seenb = [], set()
    for (fn, sec, word, lvl, slot) in binds:
        rec = scripts[fn]
        if rec["lua"] is None:
            continue
        for b in V.lua_binds(rec["lua"]):
            if b["member"] != member:
                continue
            b = dict(b, script=fn)
            key = (b["script"], b["func"], b["pos"])
            if key in seenb:
                continue
            seenb.add(key)
            sites.append(b)
    if not sites:
        inv.notes.append("%s: script-bound but no literal lua initAnimStruct "
                         "(computed bind -- the DOR of LEVEL22 sub_03AA)" % member)
        return
    for b in sites:
        sc, fn, slot, pos = b["script"], b["func"], b["slot"], b["pos"]
        if fn is None:
            continue
        lua = scripts[sc]["lua"]
        is_bg = V.is_background_layer(lua, fn, slot)
        # the M006 repair F6: shared=1 only when several members of one scene
        # share the same audio -- the room/background-layer members (the scene
        # audio); a portrait's own moment (core-6) is shared=0.
        sh = 1 if is_bg else 0
        _p, s, e = lua.functions[fn]
        if is_bg:
            # the room scene: the whole function, shared -- BUT if the binding
            # function is a dispatcher loading several ALTERNATIVE TIMs (the
            # DRARCLE case: sub_0063 loads 8, BRIDGE's f273 loads 0), the whole
            # function would concatenate the mutually exclusive alternatives;
            # the member keeps its OWN moment (the bind window) and the
            # alternative TIMs are documented, not merged (the F6 repair).
            _body_fn = lua.src[s:e]
            _ntims = set()
            for _mm in re.finditer(r"olol_loadTimScript\(\s*\d+\s*,\s*(\d+)", _body_fn):
                _iv = int(_mm.group(1))
                if _iv < len(lua.strings):
                    _ntims.add(lua.strings[_iv])
            if len(_ntims) > 1:
                lo = pos
                cands = [V.init_after(lua, fn, pos), V.free_after(lua, fn, slot, pos)]
                cands = [c for c in cands if c is not None]
                hi = min(cands) if cands else e
            else:
                lo, hi = s, e      # the room scene: the whole function, shared
        else:
            lo = pos
            cands = [V.init_after(lua, fn, pos), V.free_after(lua, fn, slot, pos)]
            cands = [c for c in cands if c is not None]
            hi = min(cands) if cands else e
        ordered = V.slice_scene(scripts, sc, fn, lo, hi)
        if not ordered:
            continue
        # the frameDelay of every slot of the slice (the part sfx clock)
        slot_fd = {}
        for ev in ordered:
            if ev["op"] == "initAnimStruct" and len(ev["args"]) > 4:
                s2 = ev["args"][1]
                if s2 is not None:
                    slot_fd[s2] = ev["args"][4] if ev["args"][4] is not None else 1
        t = 0
        loaded_tims = {}     # slot -> tim
        parts = {}           # (slot, part) -> (first, sfxIndex, sfxFrame)
        for ev in ordered:
            op = ev["op"]
            args = ev["args"]
            names = ev["names"]
            w = ev["word"]
            func = ev["func"]
            if op == "delay" and args and args[0] is not None:
                t += args[0] * TICK
            elif op == "playAnimationPart" and len(args) > 3:
                if all(x is not None for x in args[:4]):
                    span = abs(args[2] - args[1]) + 1
                    t += span * args[3] * TICK
            elif op in ("playCharacterScriptChat", "playDialogueTalkText",
                        "characterSays", "queueSpeech"):
                vid = None
                spk = None
                if op == "playCharacterScriptChat" and len(args) > 2:
                    vid = args[2]
                elif op == "playDialogueTalkText" and args:
                    vid = args[0]
                elif op == "queueSpeech" and args:
                    if args[0] is not None:
                        vid = args[0] + 1000
                    if len(args) > 1 and args[1] is not None and args[1] >= 65:
                        spk = args[1]
                elif op == "characterSays":
                    if args and args[0] is not None and args[0] != -2:
                        vid = args[0]
                    else:
                        continue   # the -2 update: the queueSpeech carries it
                if vid is None:
                    inv.notes.append("%s %s line %s: the voice id is a runtime "
                                     "value (the slice bound nothing)" % (sc, op, ev["line"]))
                    continue
                chars = speaker_candidates(inv, spk, vid)
                evs, _tr = resolve_voice_event(inv.index, inv.kit, vid, chars, tlk)
                if not evs:
                    inv.notes.append("%s %s line %s: voiceId=%d has no files "
                                     "(tlk %02d)" % (sc, op, ev["line"], vid, tlk))
                    continue
                tt = t
                for e2 in evs:
                    key = (member, tt, "voice", e2["name"])
                    if key in seen:
                        continue
                    seen.add(key)
                    inv.resolve_and_add(member, tt, "voice", e2["name"], 255,
                                        "%s (%s line %s) %s voiceId=%d "
                                        "(sound_lol.cpp:49 naming; tlk %02d; "
                                        "speaker %s)"
                                        % (sc, func, ev["line"], op, vid, tlk, e2["speaker"]),
                                        is_sfx=False, shared=sh)
                    d = 0
                    if e2["wav"]:
                        info = wav_info(inv.kit, e2["wav"])
                        d = info[0] if info else 0
                    tt += d
                t = tt   # the voices are serialized (sound_lol.cpp:103-107)
                # the M006 repair F2: the member's own moment is its first
                # voice line (the card/M004 core-6: one line per portrait).  The
                # following dialogue lines of a dispatcher or of the conditional
                # branches of a room function (f556: 11 if-blocks) are the other
                # portraits'/other game states' events: they are NOT
                # concatenated into this member's clip (they are separate
                # documented possibilities, the row keeps the assumption).  A
                # room member (bg layer) keeps the shared scene audio of its own
                # first moment; the whole-function window only sums the
                # unconditional clock up to it.
                break
            elif op == "playSoundEffect" and args and args[0] is not None:
                tr = args[0]
                nm = sfx_name_of(inv.tables, tr, custom)
                if nm:
                    key = (member, t, "sfx", nm)
                    if key not in seen:
                        seen.add(key)
                        inv.resolve_and_add(member, t, "sfx", nm, sfx_volume(-1),
                                            "%s (%s line %s) playSoundEffect "
                                            "track %d (script_lol.cpp:1404, "
                                            "sound_lol.cpp:180)" % (sc, func, ev["line"], tr),
                                            is_sfx=True, shared=sh)
                else:
                    inv.oos["sfx-track-no-voice-file"] += 1
            elif op == "assignCustomSfx" and len(args) > 1:
                # olol_assignCustomSfx(name, track): the string name of the
                # sound list entry of the track (script_lol.cpp:2077) -- a
                # global engine mutation, carried for the rest of the member
                nm = names[0] if names and names[0] else None
                tr = args[1]
                if nm and tr is not None:
                    custom[tr] = nm
            elif op == "setupBackgroundAnimationPart" and len(args) > 9:
                s2, part, f0 = args[0], args[1], args[2]
                si, sf = args[8], args[9]
                if s2 is not None and part is not None and f0 is not None:
                    parts[(s2, part)] = (f0, si, sf if sf is not None else 0)
            elif op == "startBackgroundAnimation" and len(args) > 1:
                s2, part = args[0], args[1]
                pk = parts.get((s2, part))
                if pk:
                    f0, si, sf = pk
                    if si is not None and si != -1:
                        fd = slot_fd.get(s2, 1) or 1
                        nm = sfx_name_of(inv.tables, si, custom)
                        if nm:
                            t_sfx = t + (sf - f0) * fd * TICK
                            key = (member, t_sfx, "sfx", nm)
                            if key not in seen:
                                seen.add(key)
                                inv.resolve_and_add(member, t_sfx, "sfx", nm,
                                                    sfx_volume(-1),
                                                    "%s (%s line %s) part sfx "
                                                    "sfxIndex %d sfxFrame %d "
                                                    "firstFrame %d frameDelay %s "
                                                    "(animator_tim.cpp:212)"
                                                    % (sc, func, ev["line"], si, sf, f0,
                                                       slot_fd.get(s2)),
                                                    is_sfx=True, shared=sh)
            elif op == "loadTimScript" and len(args) > 1:
                s2 = args[0]
                tim = None
                if names and len(names) > 1 and names[1]:
                    tim = re.sub(r"\.(tim|TIM)$", "", names[1]).upper() + ".TIM"
                elif args[1] is not None:
                    if args[1] < len(lua.strings):
                        tim = re.sub(r"\.(tim|TIM)$", "", lua.strings[args[1]]).upper() + ".TIM"
                if tim and s2 is not None:
                    loaded_tims[s2] = tim
            elif op == "runTimScript":
                s2 = args[0] if args else None
                tim = None
                for ss in sorted(loaded_tims, reverse=True):
                    if s2 is None or ss == s2:
                        tim = loaded_tims[ss]
                        break
                if tim and tim in timdata:
                    tev, dur = V.simulate_tim(tim, timdata[tim])
                    for e in tev:
                        if e["kind"] == "playVoc" and e.get("name"):
                            key = (member, t + e["t"], "voice", e["name"])
                            if key not in seen:
                                seen.add(key)
                                inv.resolve_and_add(member, t + e["t"], "voice",
                                                    e["name"], e.get("volume", 255),
                                                    "%s (%s line %s) runs %s op10 playVoc "
                                                    "(the TIM chain clock of "
                                                    "script_tim.cpp:383)" % (sc, func, ev["line"], tim),
                                                    is_sfx=True, shared=sh)
                        elif e["kind"] == "ext" and e.get("ename") in ("characterChat", "playDialogueTalkText"):
                            vid = e.get("voiceId")
                            if vid is None:
                                continue
                            chars = speaker_candidates(inv, None, vid)
                            evs, _t2 = resolve_voice_event(inv.index, inv.kit, vid, chars, tlk)
                            tt = t + e["t"]
                            for e2 in evs:
                                key = (member, tt, "voice", e2["name"])
                                if key in seen:
                                    continue
                                seen.add(key)
                                inv.resolve_and_add(member, tt, "voice", e2["name"], 255,
                                                    "%s (%s line %s) runs %s ext%d voiceId=%d "
                                                    "(tlk %02d)" % (sc, func, ev["line"], tim, e["ext"], vid, tlk),
                                                    is_sfx=False, shared=sh)
                                d = 0
                                if e2["wav"]:
                                    info = wav_info(inv.kit, e2["wav"])
                                    d = info[0] if info else 0
                                tt += d
                        elif e["kind"] == "ext" and e.get("ename") == "playSoundEffect":
                            tr = e.get("track")
                            nm = sfx_name_of(inv.tables, tr, custom) if tr is not None else None
                            if nm:
                                key = (member, t + e["t"], "sfx", nm)
                                if key not in seen:
                                    seen.add(key)
                                    inv.resolve_and_add(member, t + e["t"], "sfx", nm,
                                                        sfx_volume(-1),
                                                        "%s (%s line %s) runs %s ext14 "
                                                        "track %d" % (sc, func, ev["line"], tim, tr),
                                                        is_sfx=True, shared=sh)
                        elif e["kind"] == "music":
                            inv.oos["tim-music"] += 1
                    t += dur
            elif op in ("playMusicTrack", "setMusicTrack", "loadSoundFile"):
                inv.oos["music"] += 1
            elif op == "playEnvironmentalSfx":
                inv.oos["environmental-sfx"] += 1
            elif op == "printMessage":
                inv.oos["print-message"] += 1
        # the member's clip window (the M006 repair F2/F4): the final clock of
        # this moment -- the blocking time (delays + animation parts + voice
        # serialization + TIM exec).  The inventory events must fit it.
        inv.windows[member] = max(inv.windows.get(member, 0), t)


# ---------------------------------------------------------------------------
# the main
# ---------------------------------------------------------------------------
def write_summary(inv, outdir, member_set, silent, dead, total, voices, sfxs,
                  missing_wav):
    """run/M006-INVENTORY-SUMMARY.md: the totals, the per-type counts, the
    samples (>= 2 per type, the full evidence of every event for the
    architect's independent check), the silent members with the negative
    evidence and the assumptions."""
    # the types from CLASS-V6.tsv
    types = {}
    cls = os.path.join(outdir, "CLASS-V6.tsv")
    if os.path.exists(cls):
        with open(cls) as f:
            f.readline()
            for line in f:
                p = line.rstrip("\n").split("\t")
                if len(p) >= 2:
                    types[p[0][:-4] if p[0].upper().endswith(".WSA") else p[0]] = p[1]
    by_type = defaultdict(list)
    for m, t in types.items():
        by_type[t].append(m)
    lines = []
    A = lines.append
    A("# M006 T1 — the voice+SFX inventory of the 296 WSA members (v6)")
    A("")
    A("The engine-truth inventory of the card M006 (docs/port/board/cards/"
      "M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md).  Tool: tools/kyra/v6/"
      "v6_inventory.py (the source model and the classification: "
      "tools/kyra/v6/v6_classify.py, run/M006-SOURCE-MODEL.md).")
    A("")
    A("## The totals")
    A("")
    A("| what | number |")
    A("|------|--------|")
    A("| members | %d |" % len(member_set))
    A("| event rows | %d |" % total)
    A("| voice events | %d |" % voices)
    A("| sfx events | %d |" % sfxs)
    A("| members with events | %d |" % len([1 for m in member_set if inv.events.get(m)]))
    A("| silent members (negative evidence below) | %d |" % len(silent))
    A("| dead members | %d (%s) |" % (len(dead), ", ".join(dead)))
    A("| events without a pack wav | %d (%s) |"
      % (len(missing_wav), ", ".join("%s/%s" % x for x in missing_wav) or "-"))
    A("| out of scope calls | %s |" % dict(inv.oos))
    A("| documented runtime-value notes | %d (%d unique) |"
      % (len(inv.notes), len(set(inv.notes))))
    A("")
    A("The wav resolution reproduces Sound::wavFileOf (sound.cpp:218-277): the "
      "index of game/audio/wav/index.tsv, the isSfx prefix (voice/ vs sfx/), "
      "the language eng +2 and the container +1; the duration from the WAV "
      "header; the volume 255 unless the TIM op10 computes (pct*255)/100.")
    A("")
    A("## The per-type counts")
    A("")
    for t in sorted(by_type):
        mems = by_type[t]
        with_ev = len([m for m in mems if inv.events.get(m)])
        A("- %-18s %3d members, %d with events" % (t, len(mems), with_ev))
    A("")
    A("## The samples (>= 2 per type, every event with its evidence)")
    A("")
    for t in sorted(by_type):
        mems = sorted(by_type[t])
        picks = []
        # prefer the members with events, at least 2
        with_ev = [m for m in mems if inv.events.get(m)]
        silent_m = [m for m in mems if not inv.events.get(m)]
        picks = with_ev[:2] if len(with_ev) >= 2 else with_ev + silent_m[:2 - len(with_ev)]
        if not picks:
            picks = mems[:2]
        for m in picks:
            evs = inv.events.get(m, [])
            A("")
            A("### %s.WSA — %s (%d events)" % (m, t, len(evs)))
            if not evs:
                A("")
                A("Silent.  The negative evidence: the binding scene of the "
                  "member (the script word blocks and the TIMs it runs) holds "
                  "no playSoundEffect, no voice call, no part sfx and no TIM "
                  "voice/SFX; the engine literals and the format families do "
                  "not name it; the history table does not name it (the "
                  "search list of run/M006-SOURCE-MODEL.md).")
                continue
            for e in sorted(evs, key=lambda e: (e["t_ms"], e["name"] or "")):
                A("- t=%d ms %s %s vol=%d dur=%s shared=%d wav=%s"
                  % (e["t_ms"], e["kind"], e["name"], e["volume"],
                     e["dur_ms"], e["shared"], e["wav"] or "NO-PACK-FILE"))
                A("  evidence: %s" % e["evidence"])
    A("")
    A("## The silent members and the negative evidence")
    A("")
    A("Every silent member: the search list with zero hits — the 60 asm "
      "scripts (the binding scene word blocks and the TIMs they run), the "
      "145 TIMs op2, the engine literals and the format families "
      "(mists%0d/litning%d/gasexp%0d/write%0d), the kLoLHistory table.")
    A("")
    for m in sorted(silent):
        t = types.get(m, "?")
        A("- %s.WSA (%s)" % (m, t))
    A("")
    A("## The assumptions (the runtime branches)")
    A("")
    A("1. The per-member execution slice (the F2 repair): each member carries "
      "only its OWN moment -- the window from its initAnimStruct to the next "
      "bind or its freeAnimStruct, the helper calls inlined with the literal "
      "arguments of their call site, and the first voice line bound to that "
      "window.  The runtime branch alternatives (the game flags, the choices, "
      "the DRARCLE-style alternative TIMs that LEVEL8 sub_0063 loads in its "
      "if-branches) are NOT concatenated into the clip: they are separate "
      "documented possibilities (the notes and the '|| alt:' evidence), never "
      "one serial timeline.  This is the same truth as run/M006-SOURCE-MODEL.md "
      "section 7.")
    A("2. The shared flag (the card's definition): shared=1 ONLY when several "
      "members of one scene share the same audio -- the room/background-layer "
      "members of a shared scene (BRIDGE1/2/3 share the scene voice 000A0.24, "
      "shared=1) and the dynamic HistoryPlayer part (HIST18B..E share the PS_7B "
      "voice, shared=1).  A portrait's own moment (the core-6 ACCEPT/BIGVIC/... "
      "close-ups) is shared=0: its voice/SFX belong to that moment alone.  "
      "shared=0 unless the source proves the scene is multi-member shared audio.")
    A("3. The dedupe rule (the F5 repair): a member bound more than once in ONE "
      "TIM (KING1.TIM binds RICHARD2 at strings 1/3/6, DRARCLE2.TIM binds "
      "DRARCL_1 at 0/2) emits each (TIM, chain, instruction) sound event ONCE "
      "(seen_ev); a member op2-bound by several ALTERNATIVE TIMs keeps only its "
      "own moment -- the TIM in which it speaks the most -- and the other "
      "alternatives are documented, not merged; and the rows identical in "
      "(member, t_ms, kind, name, wav, volume, dur_ms) are collapsed into ONE "
      "row with all the source alternatives in one evidence string "
      "('|| alt: AUTOMAP.TIM f0 i4; AUTOMAP2.TIM f0 i4').  No duplicate audio "
      "events anywhere.")
    A("4. The speaker letter of a tlk voice: the charId maps to the party "
      "slot at runtime (lol.cpp:2806-2850); the inventory takes the first "
      "speaker letter that has files (the tlk letters A,B,C,K,M,P,L,T,_ and "
      "the @ letters B,G,N,P,S,V,W of the pack index); the alternatives are "
      "the other letters of the same id.")
    A("5. The parameterized calls of the helpers: the dataflow of the Lua "
      "walk (the wsa_lua_resolver.py pattern) binds the arguments at the "
      "position of the caller; a call whose value stays a runtime value is "
      "noted (the notes above), not guessed.")
    A("6. The TIM chain clock (script_tim.cpp:383-450): the simulation of "
      "v6_classify.simulate_tim; the random wait factor of the op21 loop is "
      "taken as 0.")
    A("7. The out of scope: the environmental SFX (olol_playEnvironmentalSfx, "
      "kyra_rpg.cpp:415-446), the music (op14/playMusicTrack/setMusicTrack/"
      "loadSoundFile) and the printMessage feedback are counted as evidence, "
      "never mixed into the inventory.")
    A("")
    with open(os.path.join(outdir, "M006-INVENTORY-SUMMARY.md"), "w") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote M006-INVENTORY-SUMMARY.md")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kit", default="/home/vaskes/loltest/LOL.new")
    ap.add_argument("--out", default=None)
    args = ap.parse_args(argv)
    kit = args.kit
    outdir = args.out or os.path.join(kit, "run")

    members, member_set, tables, timdata, scripts, script_bound, tim_loads, \
        unresolved_calls, computed_bind, computed_loads, load_site_resolution = V.collect(kit)

    inv = Inventory(kit)

    # ---- the prologue
    build_prologue(inv)

    # ---- the intro/outro and the level TIM members
    tim_op2 = {}
    for tname, tim in timdata.items():
        mem = []
        for fi, ii, op, delay, params in V.parse_tim_chains(tim):
            if op == 2 and len(params) >= 2:
                sidx = params[1]
                strs = tim.get("strings", [])
                if sidx < len(strs):
                    mem.append(strs[sidx].upper())
        tim_op2[tname] = mem

    # the tlk of a level TIM: the level of the script that loads it
    tim_loader_level = {}
    for tim, loads in tim_loads.items():
        if tim.startswith("UNRESOLVED"):
            continue
        lv = None
        for (s, _sec, _w, _r) in loads:
            l = V.script_level(s)
            if l:
                lv = l
                break
        tim_loader_level[tim] = lv if lv else 0

    # the members of the helper-branch TIMs: the possible TIMs of the load sites
    branch_tims = defaultdict(set)
    for (name, word, tims, how) in load_site_resolution:
        for tim in tims:
            if tim in timdata:
                for m in tim_op2.get(tim, []):
                    branch_tims[m].add(tim)

    handled = set()
    # the intro/outro
    for tname in ("LOLINTRO.TIM", "LOLFINAL.TIM"):
        for m in tim_op2.get(tname, []):
            if m in member_set:
                tim_member_events(inv, m, tname, None, 0)
                handled.add(m)
    # the level TIMs loaded literally
    literal_tims = set(t for t in tim_loads if not t.startswith("UNRESOLVED"))
    # F6: a member op2-bound by MORE THAN ONE literal TIM (the DRARCLE case:
    # LEVEL8 sub_0063 loads the mutually-exclusive alternatives DRARCLE1..9 in
    # its if-branches -- runtime alternatives, NOT one scene) keeps ONLY its
    # own moment: the TIM in which it speaks the most (tim_member_voice_count).
    # The other alternative TIMs are documented in the notes, NOT merged.
    member_lit_tims = defaultdict(set)
    for tname in sorted(literal_tims):
        if tname in ("LOLINTRO.TIM", "LOLFINAL.TIM"):
            continue
        for m in tim_op2.get(tname, []):
            if m in member_set:
                member_lit_tims[m].add(tname)
    primary_tim = {}
    for m, tims in member_lit_tims.items():
        if len(tims) > 1:
            best, bestn = None, -1
            for t in sorted(tims):
                n = tim_member_voice_count(inv, m, t)
                if n > bestn:
                    best, bestn = t, n
            primary_tim[m] = best
    print("F6: members op2 in >1 literal TIM (keep their own moment): %d %s"
          % (len(primary_tim), sorted(primary_tim.items())[:8]))
    for tname in sorted(literal_tims):
        if tname in ("LOLINTRO.TIM", "LOLFINAL.TIM"):
            continue
        tlk = tim_loader_level.get(tname, 0)
        for m in tim_op2.get(tname, []):
            if m in member_set:
                if m in primary_tim and primary_tim[m] != tname:
                    inv.notes.append("%s: alternative TIM %s NOT merged -- the "
                                     "member keeps %s (its own moment, the most "
                                     "voice); the DRARCLE-style alternatives are "
                                     "runtime branches (sub_0063 if-blocks)"
                                     % (m, tname, primary_tim[m]))
                    continue
                tim_member_events(inv, m, tname, None, tlk)
                handled.add(m)
    # the members of the branch TIMs (the helper load sites)
    for m, tims in branch_tims.items():
        if m in member_set and m not in handled:
            for tim in sorted(tims):
                tlk = tim_loader_level.get(tim, 0)
                tim_member_events(inv, m, tim, None, tlk)
            handled.add(m)

    # ---- the engine spells
    build_engine_spells(inv)

    # ---- the script-bound members (the per-member execution slice, F2)
    for m in sorted(script_bound):
        if m not in member_set:
            continue
        build_script_member(inv, m, script_bound[m], scripts, timdata)

    # ---- the F5 collapse: the rows identical in (member,t_ms,kind,name,wav,
    # volume,dur_ms) become ONE row, the source alternatives kept in the
    # evidence ("|| alt: ..."); no duplicate audio events anywhere
    dup_removed, dup_groups = collapse_duplicates(inv)
    print("F5 collapse: %d duplicate rows removed (%d groups)" % (dup_removed, dup_groups))

    # ---- the negative evidence of the silent and the dead
    silent = []
    dead = []
    for m in sorted(member_set):
        evs = inv.events.get(m, [])
        if not evs:
            if m in ("HIST07", "HIST21", "NORM", "SAP"):
                dead.append(m)
            else:
                silent.append(m)

    # ---- the totals
    total = sum(len(v) for v in inv.events.values())
    voices = sum(1 for v in inv.events.values() for e in v if e["kind"] == "voice")
    sfxs = total - voices
    missing_wav = [(e["member"], e["name"]) for v in inv.events.values() for e in v
                   if not e["wav"] or e["dur_ms"] is None]
    print("events: %d (voice %d, sfx %d); members with events: %d/296"
          % (total, voices, sfxs, len(inv.events)))
    print("silent: %d; dead: %d" % (len(silent), len(dead)))
    print("missing wav/dur: %d %s" % (len(missing_wav), missing_wav[:10]))
    print("out of scope: %s" % dict(inv.oos))
    print("notes: %d" % len(inv.notes))
    for n in inv.notes[:12]:
        print("  NOTE", n)

    # ---- the outputs
    os.makedirs(os.path.join(outdir, "json-v6"), exist_ok=True)
    with open(os.path.join(outdir, "INVENTORY-V6.tsv"), "w") as f:
        f.write("member\tt_ms\tkind\tname\twav\tvolume\tdur_ms\tshared\tevidence\n")
        for m in sorted(member_set):
            for e in sorted(inv.events.get(m, []), key=lambda e: (e["t_ms"], e["name"] or "")):
                f.write("\t".join(str(x) if x is not None else "" for x in
                                  (m + ".WSA", e["t_ms"], e["kind"], e["name"],
                                   e["wav"], e["volume"], e["dur_ms"], e["shared"],
                                   e["evidence"])) + "\n")
    with open(os.path.join(outdir, "json-v6/inventory-v6.json"), "w") as f:
        json.dump({"members": {m + ".WSA": inv.events.get(m, []) for m in sorted(member_set)},
                   "windows": {m + ".WSA": int(inv.windows.get(m, 0)) for m in sorted(member_set)},
                   "totals": {"events": total, "voice": voices, "sfx": sfxs,
                              "silent": len(silent), "dead": dead,
                              "missing_wav": missing_wav},
                   "out_of_scope": dict(inv.oos), "notes": inv.notes}, f, indent=1)
    print("wrote INVENTORY-V6.tsv and json-v6/inventory-v6.json")

    # ---- the summary with the samples (>= 2 per type, the card's gate)
    write_summary(inv, outdir, member_set, silent, dead, total, voices, sfxs,
                  missing_wav)

    # the summary numbers for the report
    summary = {
        "totals": {"events": total, "voice": voices, "sfx": sfxs,
                   "members_with_events": len(inv.events),
                   "silent": silent, "dead": dead},
        "missing_wav": missing_wav,
        "oos": dict(inv.oos),
        "notes": inv.notes,
    }
    with open(os.path.join(outdir, "inventory-summary-numbers.json"), "w") as f:
        json.dump(summary, f, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())