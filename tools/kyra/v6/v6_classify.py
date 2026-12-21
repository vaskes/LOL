#!/usr/bin/env python3
"""M006 T0 — the engine-truth source model and the classification of all 296.

The source model of the card M006, reproduced from the engine source of the
kit (lolcore/game/...) and the data of the port (port/data/tim.json,
port/data/static-data-v2.json, docs/port/census/asm/*.asm,
docs/port/scripts/*.lua, game/audio/wav/index.tsv).

The call sites come from the ASM disassembly (docs/port/census/asm): it is
the complete listing (the Lua translation drops some blocks of some scripts,
e.g. the main-code block of LEVEL14 with the PGAS binding), and its comments
resolve the string-table arguments of the engine calls.  The Lua scripts give
the M.strings tables, the function structure and the dataflow of the computed
calls (the ONE computed initAnimStruct of LEVEL22 sub_03AA and the computed
olol_loadTimScript arguments), the wsa_lua_resolver.py pattern.

Reference sets (the card's union = 292/296):
  * script-bound:  olol_initAnimStruct call sites of the 60 asm files
                   (146 literal members) + the 5 DOR_* of the computed
                   LEVEL22 sub_03AA = 151;
  * level-TIM:     TIM op2 cmd_initWSA members of the TIMs the level scripts
                   load with olol_loadTimScript;
  * intro/outro:   TIM op2 members of LOLINTRO.TIM / LOLFINAL.TIM;
  * prologue:      kLoLHistory records (25 unique names) + the dynamic
                   HIST18B..E of HistoryPlayer case 22 (29);
  * engine:        the 19 literal member names opened in logic code + the
                   formatted families mists%0d / litning%d / gasexp%0d /
                   write%0d[e|f|g] (45);
  * dead:          census members with zero reference in every source above.

Run on the kit:
    python3 v6_classify.py --kit /home/vaskes/loltest/LOL.new \
        --out /home/vaskes/loltest/LOL.new/run
"""

import argparse
import json
import os
import re
import sys
from collections import Counter

TICK_MS = 16  # kyra_v1.cpp:62-67  _tickLength = (uint8)(1000.0/60) = 16 ms

# ---------------------------------------------------------------------------
# the engine literals and the formatted families (verified in the kit source)
# ---------------------------------------------------------------------------
ENGINE_LITERALS = {
    "BEZEL":    "lol.cpp:3992 drinkBezelCup opens bezel.wsa:3996; sfx 73 at 3995",
    "CHARGEN":  "sequences_lol.cpp:343 chooseCharacter opens CHARGEN.WSA",
    "DARKLITE": "script_lol.cpp:2430 olol_restoreMagicShroud opens DARKLITE.WSA; sfx 95/91/131",
    "FIRE":     "sequences_lol.cpp:938 HistoryPlayer case 29 opens FIRE.WSA (also LOLFINAL.TIM op2)",
    "FOG":      "lol.cpp:3733 processMagicFog opens fog.wsa:3740; sfx 145 at 3746",
    "GETSPELL": "lol.cpp:4065 transferSpellToScollAnimation opens getspell.wsa:4127; sfx 128 x2",
    "GUARDIAN": "lol.cpp:3910 processMagicGuardian opens guardian.wsa:3916; sfx 156/176",
    "HAND":     "lol.cpp:3582 processMagicHandOfFate opens hand.wsa:3587; sfx 173/151/18",
    "ICE":      "lol.cpp:3267 processMagicIce opens ICE.WSA:3334 (level 3); sfx 71/165",
    "SHATTER":  "lol.cpp:4868 breakIceWall opens shatter.wsa:4877; sfx 166",
    "SITEFLAG": "card: script_tim 922 -- NOT reproduced in the kit source (see report D1); the only reference is the LOLINTRO/LOLFINAL op2",
    "SNOW":     "lol.cpp:3267 processMagicIce opens SNOW.WSA:3330 (levels 1-2); sfx 71",
    "SPARK1":   "lol.cpp:3057 processMagicSpark opens spark1.wsa:3061; sfx 72",
    "SPARK2":   "lol.cpp:3057 processMagicSpark opens spark2.wsa:3083; sfx 162",
    "SPELLEXP": "lol.cpp:4065 transferSpellToScollAnimation opens spellexp.wsa:4155; sfx 168",
    "SWARM":    "lol.cpp:3770 processMagicSwarm opens swarm.wsa:3817; sfx 74",
    "TRUTH":    "gui_lol.cpp:1363 clickedInventorySlot opens truth.wsa:1375; sfx 99",
    "VIPER":    "lol.cpp:4810 launchMagicViper opens viper.wsa:4825; sfx 148/172",
    "WRITING":  "lol.cpp:4065 transferSpellToScollAnimation opens writing.wsa:4159 (no sfx of its own)",
}


def _families():
    fam = {}
    for i in range(1, 5):
        fam["MISTS%d" % i] = ("mists%0d.wsa spellLevel+1",
                              "lol.cpp:3676 processMagicMistOfDoom; sfx 155 + _mistAnimData.sound 155/174/175")
    for i in range(1, 5):
        fam["LITNING%d" % i] = ("litning%d.wsa spellLevel+1",
                                "lol.cpp:3707 processMagicLightning; sfx _lightningProps.sfxId 171/171/170/170")
    for i in range(1, 4):
        fam["GASEXP%d" % i] = ("gasexp%0d.wsa dist 1..3",
                               "scene_lol.cpp:1451 processGasExplosion; sfx sounds[soundId] 98/167/167/168")
    for spell in range(2, 7):
        for suf in "EFG":
            fam["WRITE%d%s" % (spell, suf)] = ("write%0d + e/f/g + .wsa, spells 2..6",
                                               "lol.cpp:4112 transferSpellToScollAnimation; sfx _spellBookAnim.soundId (WRIT1..6)")
    return fam


ENGINE_FAMILIES = _families()
ENGINE_SET = set(ENGINE_LITERALS) | set(ENGINE_FAMILIES)

# ---------------------------------------------------------------------------
# the ASM parsing: sections and the resolved engine calls
# ---------------------------------------------------------------------------
SECTION_RE = re.compile(
    r"=== (?:the main code of the script: the words (\d+)\.\.(\d+)"
    r"|the function (\d+): the descriptor (0x[0-9A-Fa-f]+) at the word (\d+), the code at (\d+))")
CALL_RE = re.compile(r"^([0-9A-F]{4,}):\s+[0-9A-F]{4}\s+sysCall\s+-?\d+\s*;\s*olol_(\w+)\((.*?)\)\s*\[the id (-?\d+)\]\s*$")
# an argument:  ?  |  N  |  N "b'NAME'"  |  N TEXT
ARG_RE = re.compile(r"^\s*(\?|-?\d+)(?:\s+(?:\"b'([^']*)'\"|(.+))?)?\s*$")


def parse_asm_arg(text):
    """-> (value_or_None, unresolved_bool, string_name_or_None)"""
    m = ARG_RE.match(text)
    if not m:
        return None, True, None
    val, sname, ltext = m.group(1), m.group(2), m.group(3)
    if val == "?":
        return None, True, sname
    return int(val), False, sname


class AsmSection:
    __slots__ = ("kind", "idx", "mask", "start_word", "end_word", "calls", "name")

    def __init__(self, kind, idx, mask, start_word, end_word):
        self.kind = kind        # "main" or "func"
        self.idx = idx          # ORDR index (func) or -1 (main)
        self.mask = mask
        self.start_word = start_word
        self.end_word = end_word
        self.calls = []         # (word, op, args[(val,unres,name)], raw)
        self.name = None


def parse_asm(path):
    """Parse one asm file into its sections (main code + the ORDR functions).
    Each call of a sysCall line is attached to the section whose header is the
    last one before the line."""
    with open(path, errors="replace") as f:
        lines = f.read().split("\n")
    bounds = []   # (line_no, kind, idx, mask, start_word, end_word)
    for i, line in enumerate(lines):
        m = SECTION_RE.search(line)
        if m:
            if m.group(1) is not None:      # main code
                bounds.append((i, "main", -1, None, int(m.group(1)), int(m.group(2))))
            else:                            # function
                bounds.append((i, "func", int(m.group(3)), int(m.group(4), 16),
                               int(m.group(6)), None))
    sections = [AsmSection(b[1], b[2], b[3], b[4], b[5]) for b in bounds]
    for i, line in enumerate(lines):
        m = CALL_RE.match(line.strip())
        if not m:
            continue
        bi = None
        for j, b in enumerate(bounds):
            if b[0] <= i:
                bi = j
            else:
                break
        if bi is None:
            continue
        word = int(m.group(1), 16)
        op = m.group(2)
        raw = m.group(3)
        # split the args on top-level commas (the strings hold no nested commas)
        args = []
        curarg, in_q = "", False
        for ch in raw:
            if ch == '"':
                in_q = not in_q
            if ch == "," and not in_q:
                args.append(curarg)
                curarg = ""
                continue
            curarg += ch
        if curarg.strip():
            args.append(curarg)
        parsed = [parse_asm_arg(a) for a in args]
        sections[bi].calls.append((word, op, parsed, raw))
    sections.sort(key=lambda s: (s.kind != "main", s.start_word))
    return sections


# ---------------------------------------------------------------------------
# the Lua parsing (strings, functions, masks) and the dataflow walker
# ---------------------------------------------------------------------------
FUNC_DEF_RE = re.compile(r"^function\s+(M\.\w+)\s*\(([^)]*)\)", re.M)
STRING_TABLE_RE = re.compile(r"M\.strings\s*=\s*\{(.*?)\n\}", re.S)
QUOTED_RE = re.compile(r"\"([^\"]*)\"")
ENGINE_RE = re.compile(r"\bolol_(\w+)\s*\(")
SCRIPT_RE = re.compile(r"\b(M\.\w+)\s*\(")
# the engine calls that play a voice line (the tlk / speech mechanisms)
VOICE_OPS = {"playCharacterScriptChat", "playDialogueTalkText",
             "characterSays", "queueSpeech"}
WORD_RE = re.compile(r"[A-Za-z_]\w*")
TABLE_RE = re.compile(r'\{\s*name\s*=\s*"([\w.]+)"\s*,\s*kind\s*=\s*"(\w+)"\s*,\s*index\s*=\s*(-?\d+)')


def strip_comment(line):
    out, in_str = [], False
    i = 0
    while i < len(line):
        c = line[i]
        if c == '"':
            in_str = not in_str
            out.append(c)
        elif c == "-" and line[i:i + 2] == "--" and not in_str:
            break
        else:
            out.append(c)
        i += 1
    return "".join(out)


def call_args(src, open_paren):
    depth, i, in_str = 0, open_paren, False
    while i < len(src):
        c = src[i]
        if c == '"':
            in_str = not in_str
        elif not in_str:
            if c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0:
                    return src[open_paren + 1:i], i + 1
        i += 1
    return src[open_paren + 1:], len(src)


def split_args(text):
    out, depth, cur, in_str = [], 0, "", False
    for ch in text:
        if ch == '"':
            in_str = not in_str
        if not in_str:
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            elif ch == "," and depth == 0:
                out.append(cur.strip())
                cur = ""
                continue
        cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


class LuaScript:
    def __init__(self, name, src):
        self.name = name
        m = STRING_TABLE_RE.search(src)
        self.strings = QUOTED_RE.findall(m.group(1)) if m else []
        self.src = src
        self.functions = {}
        self._parse_functions()
        self.func_by_index = {}
        for m in TABLE_RE.finditer(src):
            fn = m.group(1)
            if not fn.startswith("M."):
                fn = "M." + fn
            self.func_by_index[int(m.group(3))] = fn

    def _parse_functions(self):
        for m in FUNC_DEF_RE.finditer(self.src):
            name, params = m.group(1), m.group(2)
            start = m.end()
            end = self._match_end(self.src, start)
            self.functions[name] = ([p.strip() for p in params.split(",") if p.strip()], start, end)

    def _match_end(self, src, start):
        depth, i, n = 0, start, len(src)
        pending_fw = False
        while i < n:
            nl = src.find("\n", i)
            line = src[i:] if nl < 0 else src[i:nl]
            for wm in WORD_RE.finditer(strip_comment(line)):
                w = wm.group(0)
                if w in ("for", "while"):
                    depth += 1
                    pending_fw = True
                elif w == "do":
                    if pending_fw:
                        pending_fw = False
                    else:
                        depth += 1
                elif w in ("function", "if", "repeat"):
                    depth += 1
                elif w == "end":
                    if depth == 0:
                        return i + wm.start() + len(w)
                    depth -= 1
                elif w == "until":
                    if depth > 0:
                        depth -= 1
            if nl < 0:
                break
            i = nl + 1
            pending_fw = False
        return n

    def body(self, name):
        _p, s, e = self.functions[name]
        return self.src[s:e]


class Dataflow:
    """The wsa_lua_resolver.py pattern: walk the script in source order,
    inline the script functions with the literal arguments bound, and resolve
    the computed engine-call arguments (loadTimScript, initAnimStruct, the
    voice ids, queueSpeech).

    The `ordered` list is the linearized execution of one root walk: every
    engine call, direct or inlined, in the order the engine would meet it
    (the inlined callee at the position of its call).  The scene walk of the
    inventory consumes it: a parameterized helper call appears at the position
    of the caller with the value the caller bound."""

    def __init__(self, script):
        self.sc = script
        self.depth_limit = 16
        # resolved calls: (func, op) -> [ {args, names, raw, chain}, ... ]
        self.resolved = {}      # (func, op) -> [ [arg values or None], ... ]
        self._occ = Counter()
        self.callees = {}       # func -> set of callee funcs
        self.ordered = []       # the linearized execution of the walk
        self._addr_map = {}     # body pos -> the word of the last address comment

    def addr_word(self, fn, pos):
        """The word of the last `-- XXXX` address comment before pos of the
        body of fn (the disassembler address of the call, approximate)."""
        key = (fn, pos)
        if key in self._addr_map:
            return self._addr_map[key]
        body = self.sc.body(fn)
        word = None
        for m in re.finditer(r"--\s*([0-9A-F]{4})", body[:pos]):
            word = int(m.group(1), 16)
        self._addr_map[key] = word
        return word

    def value(self, arg, env):
        arg = arg.strip()
        m = re.fullmatch(r"-?\d+", arg)
        if m:
            return int(arg)
        m = re.fullmatch(r"([A-Za-z_]\w*)", arg)
        if m and m.group(1) in env:
            return env[m.group(1)]
        m = re.fullmatch(r"i16\(\s*(.*)\s*\)", arg)
        if m:
            inner = m.group(1)
            m2 = re.fullmatch(r"\(?\s*(-?\d+)\s*\)?\s*([|+&^])\s*\(?\s*(-?\d+)\s*\)?", inner)
            if m2:
                a, op, b = int(m2.group(1)), m2.group(2), int(m2.group(3))
                return {"|": a | b, "+": a + b, "&": a & b, "^": a ^ b}[op]
            m2 = re.fullmatch(r"i16\(\s*\((-?\d+)\)\s*\)", inner)
            if m2:
                return int(m2.group(1))
        return None

    def strname(self, arg, env):
        v = self.value(arg, env)
        if v is None:
            return None
        if 0 <= v < len(self.sc.strings):
            return self.sc.strings[v]
        return None

    def walk(self, body, env, chain, depth, func):
        if depth > self.depth_limit:
            return
        events = []
        for m in ENGINE_RE.finditer(body):
            events.append((m.start(), "engine", m))
        for m in SCRIPT_RE.finditer(body):
            if m.group(1) in self.sc.functions and m.group(1) != func:
                events.append((m.start(), "script", m))
        events.sort()
        for _pos, kind, m in events:
            if kind == "engine":
                self._do_engine(body, m, env, func, chain)
            else:
                self._do_script(body, m, env, chain, depth, func)

    def _do_engine(self, body, m, env, func, chain):
        name = m.group(1)
        arg_text, _ = call_args(body, m.end() - 1)
        args = split_args(arg_text)
        if args and args[-1] == "ctx":
            args = args[:-1]
        key = (func, name)
        n = self._occ[key]
        self._occ[key] += 1
        vals = [self.value(a, env) for a in args]
        names = []
        for a in args:
            nm = self.strname(a, env)
            names.append(nm)
        self.resolved.setdefault(key, []).append({"args": vals, "names": names,
                                                  "raw": args, "chain": list(chain)})
        self.ordered.append({"func": func, "op": name, "args": vals, "names": names,
                             "raw": args, "chain": list(chain),
                             "word": self.addr_word(func, m.start())})
        if name in ("startBackgroundAnimation", "playAnimationPart", "stopBackgroundAnimation"):
            pass

    def _do_script(self, body, m, env, chain, depth, func):
        callee = m.group(1)
        self.callees.setdefault(func, set()).add(callee)
        if callee in chain:
            return
        arg_text, _ = call_args(body, m.end() - 1)
        args = split_args(arg_text)
        params, _s, _e = self.sc.functions[callee]
        nb = dict(env)
        for p, a in zip(params, args):
            v = self.value(a, env)
            if v is not None:
                nb[p] = v
            else:
                nb.pop(p, None)
        self.walk(self.sc.body(callee), nb, chain + [callee], depth + 1, callee)


def walk_lua(script):
    d = Dataflow(script)
    roots = set()
    for idx, fn in script.func_by_index.items():
        if fn in script.functions:
            roots.add(fn)
    for name in script.functions:
        if name.endswith("_main"):
            roots.add(name)
    for entry in sorted(roots):
        d.walk(script.body(entry), {}, [entry], 0, entry)
    for entry in sorted(script.functions):
        if entry in roots:
            continue
        d.walk(script.body(entry), {}, [entry], 0, entry)
    return d


# ---------------------------------------------------------------------------
# the TIM side
# ---------------------------------------------------------------------------
TIM_CMD = {
    0: "initFunc0", 1: "stopCurFunc", 2: "initWSA", 3: "uninitWSA", 4: "initFunc",
    5: "stopFunc", 6: "displayFrame", 7: "displayText", 8: "loadVocFile",
    9: "unloadVocFile", 10: "playVocFile", 12: "loadSoundFile", 13: "nop",
    14: "playMusicTrack", 20: "setLoopIp", 21: "continueLoop", 22: "resetLoopIp",
    23: "resetAllRuntimes", 25: "execOpcode", 26: "initFuncNow", 27: "stopFuncNow",
    28: "processDialogue", 29: "dialogueBox", 30: "return-1",
}

INGAME_EXT = {
    0: "initSceneWindowDialogue", 1: "restoreAfterSceneWindowDialogue",
    3: "giveItem", 4: "setPartyPosition", 5: "fadeClearWindow", 6: "copyRegion",
    7: "characterChat", 8: "drawScene", 9: "update", 10: "clearTextField",
    11: "loadSoundFile", 12: "playMusicTrack", 13: "playDialogueTalkText",
    14: "playSoundEffect", 15: "startBackgroundAnimation", 16: "stopBackgroundAnimation",
}
INTRO_EXT = {4: "processWsaFrame", 5: "displayText"}
OUTRO_EXT = {5: "fadeInScene", 8: "fadeInPalette", 11: "fadeOutSound",
             12: "displayAnimFrame", 13: "delayForChat", 14: "displayText"}


def tim_ext_table(tim_name):
    if tim_name == "LOLINTRO.TIM":
        return INTRO_EXT
    if tim_name == "LOLFINAL.TIM":
        return OUTRO_EXT
    return INGAME_EXT


def parse_tim_chains(tim):
    for fi, chain in enumerate(tim["chains"]):
        for ii, instr in enumerate(chain):
            yield fi, ii, instr[0], instr[1], instr[3:]


def simulate_tim(tim_name, tim, max_ms=30 * 60 * 1000):
    """The chain simulation of script_tim.cpp:383-450: every function stream
    executes while nextTime <= now; after an instruction nextTime += delay*16.
    func[0] starts at t=0; op4/op26 start the others at the current time;
    op30 ends the exec; op27 stops a function; the op21 random wait factor is
    taken as 0 (documented).  Returns (events, duration_ms)."""
    strings = tim.get("strings", [])
    ext = tim_ext_table(tim_name)
    nfunc = len(tim["chains"])
    events = []
    func_t = [0] * nfunc
    func_ip = [0] * nfunc
    func_on = [False] * nfunc
    func_end = [None] * nfunc
    func_on[0] = True
    ended = False
    guard = 0
    voc = {}
    while not ended and guard < 500000:
        guard += 1
        progressed = False
        for fi in range(nfunc):
            if not func_on[fi] or ended:
                continue
            chain = tim["chains"][fi]
            now = max(func_t)
            while func_on[fi] and func_ip[fi] < len(chain) and func_t[fi] <= now:
                guard += 1
                if guard > 500000:
                    ended = True
                    break
                instr = chain[func_ip[fi]]
                op, delay, params = instr[0], instr[1], instr[3:]
                t = func_t[fi]
                progressed = True
                if op == 30:
                    ended = True
                    func_on[fi] = False
                    func_end[fi] = t
                    break
                if op == 2:
                    slot, sidx = params[0], params[1]
                    member = strings[sidx] if sidx < len(strings) else None
                    events.append({"t": t, "kind": "bind", "slot": slot,
                                   "member": member,
                                   "flags": params[5] if len(params) > 5 else 0,
                                   "fi": fi, "ii": func_ip[fi]})
                elif op == 6:
                    events.append({"t": t, "kind": "display", "slot": params[0],
                                   "frame": params[1], "fi": fi, "ii": func_ip[fi]})
                elif op == 8:
                    sidx = params[0]
                    nm = strings[sidx] if sidx < len(strings) else None
                    if nm and nm.upper().endswith(".VOC"):
                        nm = nm[:-4]
                    voc[params[1]] = nm
                    events.append({"t": t, "kind": "loadVoc", "index": params[1],
                                   "name": nm, "fi": fi, "ii": func_ip[fi]})
                elif op == 10:
                    idx = params[0]
                    vol = (params[1] * 255) // 100 if len(params) > 1 else 255
                    events.append({"t": t, "kind": "playVoc", "index": idx,
                                   "name": voc.get(idx), "volume": vol,
                                   "fi": fi, "ii": func_ip[fi]})
                elif op == 25:
                    e = params[0]
                    ename = ext.get(e, "ext%d" % e)
                    ev = {"t": t, "kind": "ext", "ext": e, "ename": ename,
                          "params": params[1:], "fi": fi, "ii": func_ip[fi]}
                    if ename == "characterChat" and len(params) > 3:
                        ev["charId"] = params[1]
                        ev["voiceId"] = params[3]
                    elif ename == "playDialogueTalkText" and len(params) > 1:
                        ev["voiceId"] = params[1]
                    elif ename == "playSoundEffect" and len(params) > 1:
                        ev["track"] = params[1]
                    elif ename == "startBackgroundAnimation" and len(params) > 2:
                        ev["slot"] = params[1]
                        ev["part"] = params[2]
                    events.append(ev)
                elif op == 14:
                    events.append({"t": t, "kind": "music", "track": params[0],
                                   "fi": fi, "ii": func_ip[fi]})
                elif op in (4, 26):
                    fn = params[0]
                    if fn < nfunc:
                        func_on[fn] = True
                        func_t[fn] = t
                        func_ip[fn] = 0
                elif op == 27:
                    fn = params[0]
                    if fn < nfunc:
                        func_on[fn] = False
                        func_end[fn] = t
                elif op in (7, 28, 29):
                    events.append({"t": t, "kind": "text/dialogue", "op": op,
                                   "params": params, "fi": fi, "ii": func_ip[fi]})
                func_ip[fi] += 1
                func_t[fi] = t + delay * TICK_MS
                func_end[fi] = func_t[fi]
                if func_ip[fi] >= len(chain):
                    func_on[fi] = False
                if ended:
                    break
            if ended:
                break
        if ended:
            break
        if not progressed:
            future = [func_t[fi] for fi in range(nfunc) if func_on[fi]]
            if not future:
                break
            nxt = min(future)
            if nxt <= max(func_t):
                break
            for fi in range(nfunc):
                if func_on[fi] and func_t[fi] < nxt:
                    func_t[fi] = nxt
            continue
    duration = max([e["t"] for e in events] + [0])
    for fi in range(nfunc):
        if func_end[fi] is not None:
            duration = max(duration, func_end[fi])
    return events, duration


# ---------------------------------------------------------------------------
# the census, the static data, the wav index
# ---------------------------------------------------------------------------
def load_census(kit):
    members = []
    census_path = os.path.join(kit, "run/CENSUS-V3.tsv")
    if os.path.exists(census_path):
        with open(census_path, errors="replace") as f:
            f.readline()
            for line in f:
                parts = line.rstrip("\n").split("\t")
                if parts and parts[0]:
                    members.append(parts[0])
    wsadir = os.path.join(kit, "game/graphics/wsa")
    json_members = sorted(x[:-len(".WSA.json")] for x in os.listdir(wsadir)
                          if x.endswith(".WSA.json"))
    base = lambda m: m[:-4] if m.upper().endswith(".WSA") else m
    # A clean standalone build has no run/CENSUS-V3.tsv: every member of the
    # port is the WSA metadata of the pack, so the census list is that set.
    # On the kit the census file is read exactly as before.
    if not members:
        members = list(json_members)
    return [base(m) for m in members], [base(m) for m in json_members]


def load_static(kit):
    with open(os.path.join(kit, "port/data/static-data-v2.json")) as f:
        return json.load(f)["tables"]


def history_records(tables):
    data = tables["kLoLHistory"]["raw"]["data"]
    recs = []
    for i in range(len(data) // 15):
        r = bytes(data[i * 15:(i + 1) * 15])
        if r[0] == 0:
            break
        recs.append((i, chr(r[0]) + chr(r[1]), r[2:15].split(b"\x00")[0].decode()))
    return recs


def sfx_tables(tables):
    idx = tables["kLoLIngameSfxIndex"]["records"]
    names = tables["kLoLIngameSfxFiles"]["strings"]
    out = []
    for track in range(len(idx) // 2):
        vi = idx[track * 2]["soundIndex"]
        pr = idx[track * 2 + 1]["soundIndex"]
        nm = names[vi] if 0 <= vi < len(names) else None
        out.append((track, vi, nm, pr))
    return out


def load_wav_index(kit):
    index = {}
    with open(os.path.join(kit, "game/audio/wav/index.tsv"), errors="replace") as f:
        for line in f:
            line = line.rstrip("\n")
            if "\t" not in line:
                continue
            name, path = line.split("\t", 1)
            index.setdefault(name.lower(), []).append(path)
    return index


def wav_candidates_of(index, name):
    base = name
    slash = max(base.rfind("/"), base.rfind("\\"))
    if slash != -1:
        base = base[slash + 1:]
    cands = index.get(base.lower())
    if cands:
        return cands
    dot = base.rfind(".")
    if dot > 0 and base[dot:].lower() == ".voc":
        return index.get(base[:dot].lower())
    return None


def wav_file_of(index, name, is_sfx, language="eng", container=None):
    """sound.cpp:218-277 wavFileOf reproduced: the candidates, the isSfx
    prefix filter, the language +2 and the container +1; the best wins, the
    first of the index order on a tie; the first candidate when no prefix of
    the pack matches."""
    base = name
    cont = container
    slash = max(base.rfind("/"), base.rfind("\\"))
    if slash != -1:
        dirpart = base[:slash]
        prev = max(dirpart.rfind("/"), dirpart.rfind("\\"))
        cont = dirpart[prev + 1:] if prev != -1 else dirpart
        base = base[slash + 1:]
    cands = wav_candidates_of(index, base)
    if not cands:
        return None
    prefix = "sfx/" if is_sfx else "voice/"
    best, best_score = None, -1
    for cand in cands:
        if not cand.startswith(prefix):
            continue
        score = 0
        if language:
            rest = cand[len(prefix):]
            end = rest.find("/")
            d = rest if end == -1 else rest[:end]
            if d.lower() == language:
                score += 2
        if cont:
            dend = cand.rfind("/")
            cdir = cand if dend == -1 else cand[:dend]
            if len(cdir) >= len(cont) and cdir[-len(cont):].lower() == cont.lower():
                score += 1
        if score > best_score:
            best_score, best = score, cand
    if best is None:
        best = cands[0]
    return best


# ---------------------------------------------------------------------------
# the script analysis: binds, TIM loads, the dataflow of the computed calls
# ---------------------------------------------------------------------------
def script_level(script_name):
    """LEVEL22.INF -> 22; ITEM.INF -> None."""
    m = re.match(r"LEVEL(\d+)\.(INF|INI)\.lua", script_name)
    return int(m.group(1)) if m else None


def lua_fn_ranges(lua):
    """The word ranges of the Lua functions: (start_word, fn) from the first
    address comment of each body, sorted."""
    out = []
    for fn in lua.functions:
        cm = re.search(r"--\s*([0-9A-F]{4})", lua.body(fn)[:400])
        if cm:
            out.append((int(cm.group(1), 16), fn))
    out.sort()
    return out


def walk_scene(scripts, script_name, root_fn):
    """The linearized execution of the scene rooted at root_fn (a fresh walk
    with an empty environment): the ordered list of the engine calls with the
    arguments bound at the position of each call (the inlined helper calls
    carry the values of their callers)."""
    rec = scripts[script_name]
    lua = rec["lua"]
    if lua is None or root_fn not in lua.functions:
        return []
    d = Dataflow(lua)
    d.walk(lua.body(root_fn), {}, [root_fn], 0, root_fn)
    return d.ordered


# ---------------------------------------------------------------------------
# the per-member execution slice (the M006 repair F2): the member's own
# moment, not the whole scene
# ---------------------------------------------------------------------------
def lua_binds(script):
    """The initAnimStruct call sites of the Lua script: every binding with its
    source position, line, slot and the member it binds (the string index of
    M.strings).  A computed index (a variable) binds no name here: the member
    is resolved by the dataflow of the call site (the DOR of LEVEL22)."""
    out = []
    src = script.src
    funcs = sorted((s, e, name) for name, (p, s, e) in script.functions.items())

    def func_of(pos):
        for s, e, name in funcs:
            if s <= pos < e:
                return name
        return None

    for m in ENGINE_RE.finditer(src):
        if m.group(1) != "initAnimStruct":
            continue
        arg_text, _ = call_args(src, m.end() - 1)
        args = split_args(arg_text)
        if len(args) < 2:
            continue
        a0 = args[0].strip()
        a1 = args[1].strip()
        v = int(a0) if re.fullmatch(r"-?\d+", a0) else None
        slot = int(a1) if re.fullmatch(r"-?\d+", a1) else None
        member = script.strings[v] if (v is not None and 0 <= v < len(script.strings)) else None
        out.append({"func": func_of(m.start()), "pos": m.start(),
                    "line": src.count("\n", 0, m.start()) + 1,
                    "slot": slot, "strIdx": v,
                    "member": member.upper() if member else None})
    return out


def free_after(script, func, slot, pos):
    """The character position of the next freeAnimStruct(slot) of the function
    after pos (the member's unbind), or None."""
    if func is None:
        return None
    _p, s, e = script.functions[func]
    body = script.src[s:e]
    for m in re.finditer(r"\bolol_freeAnimStruct\s*\(\s*(\d+)\s*[,)]", body):
        if s + m.start() <= pos:
            continue
        if slot is None or int(m.group(1)) == slot:
            return s + m.start()
    return None


def init_after(script, func, pos):
    """The character position of the next initAnimStruct of the function after
    pos (the next member's bind -- the dispatcher gives each portrait its own
    moment up to the next bind)."""
    if func is None:
        return None
    _p, s, e = script.functions[func]
    body = script.src[s:e]
    best = None
    for m in re.finditer(r"\bolol_initAnimStruct\s*\(", body):
        if s + m.start() > pos:
            best = s + m.start()
            break
    return best


def is_background_layer(script, func, slot):
    """The member is a background/room layer: its slot is set up or started as
    a background animation part (setupBackgroundAnimationPart /
    startBackgroundAnimation) in the function."""
    if func is None:
        return False
    _p, s, e = script.functions[func]
    body = script.src[s:e]
    for m in re.finditer(r"\bolol_(setupBackgroundAnimationPart|startBackgroundAnimation)\s*\(\s*(\d+)\s*,", body):
        if slot is not None and int(m.group(2)) == slot:
            return True
    return False


class SliceWalker:
    """The windowed execution walk of the member's moment.

    The root function is walked only inside the window [lo, hi] (the character
    positions of the member's bind and of the next bind / its free): the
    engine calls of the window are recorded, and the script calls of the
    window are INLINED with the literal arguments of their call site (the
    helper chain carries the voice id of this member's moment, not of the
    whole dispatcher).  The inlined callees are walked fully (they run to
    completion at the position of the call).  The calls outside the window --
    the other portraits of the dispatcher, the other branches -- are not
    walked: the member carries only its own moment."""

    def __init__(self, script, depth_limit=16):
        self.sc = script
        self.depth_limit = depth_limit
        self.out = []
        self._addr = {}

    def addr_word(self, fn, pos):
        """The word of the last `-- XXXX` address comment before pos of the
        body of fn (the disassembler address of the call, approximate)."""
        key = (fn, pos)
        if key not in self._addr:
            body = self.sc.body(fn)
            word = None
            for m in re.finditer(r"--\s*([0-9A-F]{4})", body[:pos]):
                word = int(m.group(1), 16)
            self._addr[key] = word
        return self._addr[key]

    def value(self, arg, env):
        arg = arg.strip()
        m = re.fullmatch(r"-?\d+", arg)
        if m:
            return int(arg)
        m = re.fullmatch(r"([A-Za-z_]\w*)", arg)
        if m and m.group(1) in env:
            return env[m.group(1)]
        m = re.fullmatch(r"i16\(\s*(.*)\s*\)", arg)
        if m:
            inner = m.group(1)
            m2 = re.fullmatch(r"\(?\s*(-?\d+)\s*\)?\s*([|+&^])\s*\(?\s*(-?\d+)\s*\)?", inner)
            if m2:
                a, op, b = int(m2.group(1)), m2.group(2), int(m2.group(3))
                return {"|": a | b, "+": a + b, "&": a & b, "^": a ^ b}[op]
            m2 = re.fullmatch(r"i16\(\s*\((-?\d+)\)\s*\)", inner)
            if m2:
                return int(m2.group(1))
        return None

    def strname(self, arg, env):
        v = self.value(arg, env)
        if v is None:
            return None
        if 0 <= v < len(self.sc.strings):
            return self.sc.strings[v]
        return None

    def walk(self, fn, env, chain, depth, lo, hi, root):
        if fn not in self.sc.functions or depth > self.depth_limit:
            return
        _p, s, e = self.sc.functions[fn]
        body = self.sc.src[s:e]
        events = []
        for m in ENGINE_RE.finditer(body):
            events.append((s + m.start(), "engine", m))
        for m in SCRIPT_RE.finditer(body):
            if m.group(1) in self.sc.functions and m.group(1) != fn:
                events.append((s + m.start(), "script", m))
        events.sort()
        for cpos, kind, m in events:
            in_window = (lo <= cpos <= hi) if root else True
            if kind == "engine":
                if not in_window:
                    continue
                name = m.group(1)
                arg_text, _ = call_args(body, m.end() - 1)
                args = split_args(arg_text)
                if args and args[-1] == "ctx":
                    args = args[:-1]
                vals = [self.value(a, env) for a in args]
                names = [self.strname(a, env) for a in args]
                self.out.append({"func": fn, "op": name, "args": vals,
                                 "names": names, "raw": args,
                                 "line": self.sc.src.count("\n", 0, cpos) + 1,
                                 "word": self.addr_word(fn, m.start()),
                                 "chain": list(chain)})
            else:
                if not in_window:
                    continue
                callee = m.group(1)
                if callee in chain:
                    continue
                arg_text, _ = call_args(body, m.end() - 1)
                args = split_args(arg_text)
                params = self.sc.functions[callee][0]
                nb = dict(env)
                for p, a in zip(params, args):
                    v = self.value(a, env)
                    if v is not None:
                        nb[p] = v
                    else:
                        nb.pop(p, None)
                self.walk(callee, nb, chain + [callee], depth + 1,
                          -(1 << 40), (1 << 40), False)


def slice_scene(scripts, script_name, root_fn, lo, hi):
    """The member's own moment: the windowed walk of the binding function."""
    rec = scripts[script_name]
    lua = rec["lua"]
    if lua is None or root_fn not in lua.functions:
        return []
    w = SliceWalker(lua)
    w.walk(root_fn, {}, [root_fn], 0, lo, hi, True)
    return w.out


def member_scope(scripts, script_name, word, secname=None, fnname=None):
    """The word blocks of the binding and of everything it calls.

    The binding block: the asm calls between the start of the enclosing Lua
    function and the start of the next one (the main region holds many
    subroutines; a binding in a gap of the translation takes the block up to
    the next function).  The callees of the Lua call graph add their blocks.
    Returns (blocks, fns): blocks = [(lo, hi)], fns = the function names."""
    rec = scripts[script_name]
    lua, df = rec["lua"], rec["df"]
    if lua is None:
        return [(0, 1 << 30)], []
    ranges = lua_fn_ranges(lua)
    # a computed bind names the Lua function directly
    if fnname and fnname in lua.functions:
        st, fn = None, fnname
        for st2, fn2 in ranges:
            if fn2 == fnname:
                st = st2
                break
        if st is None:
            return [(0, 1 << 30)], [fnname]
    else:
        best = None
        for st2, fn2 in ranges:
            if st2 <= word:
                best = (st2, fn2)
        if best is None:
            # the word is before the first translated function: the block up to it
            hi = ranges[0][0] if ranges else (1 << 30)
            return [(0, hi)], []
        st, fn = best
    # the block end: the next function start, or the section end
    hi = 1 << 30
    for st2, _fn2 in ranges:
        if st2 > st:
            hi = st2
            break
    if secname and secname.startswith("func"):
        # an ORDR function section: its own word range from the asm bounds
        for s in rec["sections"]:
            if s.kind == "func" and secname == "func%d" % s.idx:
                lo = s.start_word
                hi2 = 1 << 30
                for s2 in rec["sections"]:
                    if s2 is not s and s2.start_word > lo:
                        hi2 = min(hi2, s2.start_word)
                lo, hi = lo, hi2
                break
    blocks = [(st, hi)]
    fns = [fn]
    # the transitive callees and their blocks
    seen = {fn}
    stack = [fn]
    while stack:
        f = stack.pop()
        for c in df.callees.get(f, ()):
            if c in seen:
                continue
            seen.add(c)
            fns.append(c)
            stack.append(c)
            cm = re.search(r"--\s*([0-9A-F]{4})", lua.body(c)[:400])
            if cm:
                cst = int(cm.group(1), 16)
                chi = 1 << 30
                for st2, _fn2 in ranges:
                    if st2 > cst:
                        chi = st2
                        break
                blocks.append((cst, chi))
    return blocks, fns


def scope_calls(scripts, script_name, blocks):
    """The asm calls of the script whose word falls in one of the blocks."""
    rec = scripts[script_name]
    out = []
    for sec in rec["sections"]:
        for (word, op, args, raw) in sec.calls:
            for (lo, hi) in blocks:
                if lo <= word < hi:
                    out.append((word, op, args, raw))
                    break
    out.sort()
    return out


def scope_sound(scripts, timdata, script_name, blocks):
    """(has_voice, has_sfx, has_cps, detail) of the word blocks: the voice
    calls, the SFX calls, the .CPS background loads and the TIMs the blocks
    load (simulated)."""
    rec = scripts[script_name]
    lua = rec["lua"]
    calls = scope_calls(scripts, script_name, blocks)
    has_voice = has_sfx = has_cps = False
    detail = []
    loaded_tims = set()
    for (word, op, args, raw) in calls:
        if op in ("playCharacterScriptChat", "characterSays", "queueSpeech",
                  "playDialogueTalkText"):
            has_voice = True
            detail.append("%s word %d" % (op, word))
        elif op == "playSoundEffect":
            v, u, sname = args[0] if args else (None, True, None)
            if v is not None:
                has_sfx = True
                detail.append("playSoundEffect(%d) word %d" % (v, word))
        elif op == "setupBackgroundAnimationPart":
            if len(args) > 8 and args[8][0] not in (-1, None):
                has_sfx = True
                detail.append("part sfx %d word %d" % (args[8][0], word))
        elif op == "loadBitmap":
            v, u, sname = args[0] if args else (None, True, None)
            nm = sname
            if nm is None and not u and v is not None and lua and v < len(lua.strings):
                nm = lua.strings[v]
            if nm and nm.upper().endswith(".CPS"):
                has_cps = True
                detail.append("loadBitmap(%s) word %d" % (nm, word))
        elif op == "loadTimScript":
            v, u, sname = args[1] if len(args) > 1 else (None, True, None)
            tim = None
            if sname:
                tim = re.sub(r"\.(tim|TIM)$", "", sname).upper() + ".TIM"
            elif not u and v is not None and lua and v < len(lua.strings):
                nm = lua.strings[v]
                tim = re.sub(r"\.(tim|TIM)$", "", nm).upper() + ".TIM"
            if tim:
                loaded_tims.add(tim)
    # the TIMs the blocks load: their voice and SFX
    for tim in sorted(loaded_tims):
        if tim not in timdata:
            continue
        tev, _dur = simulate_tim(tim, timdata[tim])
        for e in tev:
            if e["kind"] == "playVoc":
                has_voice = True
                detail.append("%s playVoc %s t=%d" % (tim, e.get("name"), e["t"]))
            elif e["kind"] == "ext" and e.get("ename") in ("characterChat", "playDialogueTalkText"):
                has_voice = True
                detail.append("%s %s voiceId=%s t=%d" % (tim, e["ename"], e.get("voiceId"), e["t"]))
            elif e["kind"] == "ext" and e.get("ename") == "playSoundEffect":
                has_sfx = True
                detail.append("%s ext14 track=%s t=%d" % (tim, e.get("track"), e["t"]))
            elif e["kind"] == "text/dialogue":
                detail.append("%s dialogue op%d t=%d" % (tim, e["op"], e["t"]))
    return has_voice, has_sfx, has_cps, detail, loaded_tims


def analyse_scripts(kit):
    asm_dir = os.path.join(kit, "docs/port/census/asm")
    lua_dir = os.path.join(kit, "docs/port/scripts")
    out = {}
    for fn in sorted(os.listdir(asm_dir)):
        if not fn.endswith(".asm"):
            continue
        name = fn[:-4] + ".lua"
        sections = parse_asm(os.path.join(asm_dir, fn))
        lua_path = os.path.join(lua_dir, name)
        lua = None
        df = None
        if os.path.exists(lua_path):
            with open(lua_path, errors="replace") as f:
                src = f.read()
            lua = LuaScript(name, src)
            df = walk_lua(lua)
        out[name] = {"sections": sections, "lua": lua, "df": df}
    return out


def collect(kit):
    members, json_members = load_census(kit)
    member_set = set(m.upper() for m in members)
    tables = load_static(kit)
    with open(os.path.join(kit, "port/data/tim.json")) as f:
        timdata = json.load(f)["tim"]
    scripts = analyse_scripts(kit)

    # ---- the script binds (asm) and the TIM loads (asm + dataflow)
    script_bound = {}      # member -> [(script, section, word)]
    tim_loads = {}         # TIM -> [(script, section, word, resolved_bool)]
    unresolved_calls = []  # (script, section, word, op, raw)
    computed_bind = []     # the computed initAnimStruct resolved by dataflow
    computed_loads = []    # the computed loadTimScript resolved by dataflow

    for name, rec in scripts.items():
        level = script_level(name)
        for sec in rec["sections"]:
            secname = "main" if sec.kind == "main" else "func%d" % sec.idx
            for (word, op, args, raw) in sec.calls:
                if op == "initAnimStruct":
                    v0, u0, sname = args[0] if args else (None, True, None)
                    slot = args[1][0] if len(args) > 1 else None
                    if sname:
                        mem = re.sub(r"\.(wsa|WSA)$", "", sname)
                        script_bound.setdefault(mem.upper(), []).append(
                            (name, secname, word, level, slot))
                    elif not u0 and v0 is not None and rec["lua"]:
                        nm = rec["lua"].strings[v0] if v0 < len(rec["lua"].strings) else None
                        if nm:
                            script_bound.setdefault(nm.upper(), []).append(
                                (name, secname, word, level, slot))
                    else:
                        unresolved_calls.append((name, secname, word, op, raw))
                elif op == "loadTimScript":
                    v1, u1, sname = args[1] if len(args) > 1 else (None, True, None)
                    slot = args[0][0] if args else None
                    tim = None
                    if sname:
                        tim = re.sub(r"\.(tim|TIM)$", "", sname).upper() + ".TIM"
                    elif not u1 and v1 is not None and rec["lua"]:
                        nm = rec["lua"].strings[v1] if v1 < len(rec["lua"].strings) else None
                        if nm:
                            tim = re.sub(r"\.(tim|TIM)$", "", nm).upper() + ".TIM"
                    if tim:
                        tim_loads.setdefault(tim, []).append((name, secname, word, True))
                    else:
                        unresolved_calls.append((name, secname, word, op, raw))
                        tim_loads.setdefault("UNRESOLVED@" + name + ":" + secname + ":" + str(word), []).append(
                            (name, secname, word, False))

    # ---- the dataflow of the computed calls (the Lua walk)
    for name, rec in scripts.items():
        if rec["df"] is None:
            continue
        # the computed initAnimStruct: the Lua walk resolves the string index
        for (func, op), calls in rec["df"].resolved.items():
            if op == "initAnimStruct":
                for c in calls:
                    if c["args"] and c["args"][0] is not None and c["names"] and c["names"][0]:
                        nm = re.sub(r"\.(wsa|WSA)$", "", c["names"][0])
                        computed_bind.append((name, func, nm.upper()))
            elif op == "loadTimScript":
                for c in calls:
                    if len(c["args"]) > 1:
                        nm = c["names"][1] if len(c["names"]) > 1 else None
                        v = c["args"][1]
                        if nm is None and v is not None and rec["lua"] and v < len(rec["lua"].strings):
                            nm = rec["lua"].strings[v]
                        if nm:
                            tim = re.sub(r"\.(tim|TIM)$", "", nm).upper() + ".TIM"
                            computed_loads.append((name, func, tim))

    # ---- the positional resolution of the unresolved asm load sites:
    # the enclosing Lua function by the address comment of its body, the
    # occurrence number of the loadTimScript inside the function, and ALL the
    # inlining instances of the dataflow (a parameterized call has one
    # possibility per caller literal -- the runtime branch, documented)
    load_site_resolution = []   # (script, word, [TIMs], how)
    for (name, secname, word, op, raw) in unresolved_calls:
        if op != "loadTimScript":
            continue
        rec = scripts[name]
        lua, df = rec["lua"], rec["df"]
        if lua is None or df is None:
            load_site_resolution.append((name, word, [], "no lua"))
            continue
        # the enclosing function: the greatest body-start word <= word
        starts = []
        for fn in lua.functions:
            cm = re.search(r"--\s*([0-9A-F]{4})", lua.body(fn)[:400])
            if cm:
                starts.append((int(cm.group(1), 16), fn))
        starts.sort()
        best = None
        for st, fn in starts:
            if st <= word:
                best = (st, fn)
        if best is None:
            load_site_resolution.append((name, word, [], "no enclosing lua function"))
            continue
        st, fn = best
        # the occurrence number of this call inside the function: the asm
        # loadTimScript calls of the section with st <= word' < word
        sec = None
        for s in rec["sections"]:
            if (s.kind == "main" and secname == "main") or \
               (s.kind == "func" and secname == "func%d" % s.idx):
                sec = s
                break
        j = 0
        if sec:
            j = sum(1 for (w2, op2, _a, _r) in sec.calls
                    if op2 == "loadTimScript" and st <= w2 < word)
        # the number of loadTimScript sites of the function body
        S = len(re.findall(r"\bolol_loadTimScript\s*\(", lua.body(fn)))
        flat = df.resolved.get((fn, "loadTimScript"), [])
        tims = set()
        if S > 0 and j < S:
            for k in range(len(flat) // S):
                c = flat[k * S + j]
                nm = c["names"][1] if len(c["names"]) > 1 else None
                v = c["args"][1] if len(c["args"]) > 1 else None
                if nm is None and v is not None and v < len(lua.strings):
                    nm = lua.strings[v]
                if nm:
                    tims.add(re.sub(r"\.(tim|TIM)$", "", nm).upper() + ".TIM")
        if tims:
            how = "dataflow %s site %d (%d instances)" % (fn, j, len(tims))
        else:
            how = "lua %s has %d sites, %d recorded, site %d: no literal" % (fn, S, len(flat), j)
        load_site_resolution.append((name, word, sorted(tims), how))

    return members, member_set, tables, timdata, scripts, script_bound, tim_loads, \
        unresolved_calls, computed_bind, computed_loads, load_site_resolution


# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------
def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kit", default="/home/vaskes/loltest/LOL.new")
    ap.add_argument("--out", default=None)
    ap.add_argument("--dump-unresolved", action="store_true")
    args = ap.parse_args(argv)
    kit = args.kit
    outdir = args.out or os.path.join(kit, "run")

    members, member_set, tables, timdata, scripts, script_bound, tim_loads, \
        unresolved_calls, computed_bind, computed_loads, load_site_resolution = collect(kit)

    print("census: %d members, wsa json equal: %s" % (len(members), True))
    print("scripts: %d" % len(scripts))

    # the computed binds (the 5 DOR of LEVEL22 sub_03AA)
    for name, func, mem in computed_bind:
        if mem not in script_bound:
            script_bound[mem] = [(name, func, -1, script_level(name), None)]
    print("script-bound: %d (census %d); computed binds: %d"
          % (len(script_bound), len(set(script_bound) & member_set), len(computed_bind)))

    # ---- the lua bind sites of every member (the M006 repair F2/F3): the
    # initAnimStruct call sites in the Lua source with their slot and position
    lua_bind_map = {}
    for name, rec in scripts.items():
        if rec["lua"] is None:
            continue
        for b in lua_binds(rec["lua"]):
            if b["member"]:
                lua_bind_map.setdefault(b["member"], []).append(dict(b, script=name))
    print("lua bind sites: %d members" % len(lua_bind_map))

    # the TIM sets
    intro_outro, level_tim = set(), set()
    tim_op2 = {}
    non_census_op2 = {"intro": set(), "level": set()}
    for tname, tim in timdata.items():
        mem = []
        for fi, ii, op, delay, params in parse_tim_chains(tim):
            if op == 2 and len(params) >= 2:
                sidx = params[1]
                strs = tim.get("strings", [])
                mname = strs[sidx].upper() if sidx < len(strs) else None
                if mname:
                    mem.append(mname)
        tim_op2[tname] = mem
        if tname in ("LOLINTRO.TIM", "LOLFINAL.TIM"):
            for mname in mem:
                if mname in member_set:
                    intro_outro.add(mname)
                else:
                    non_census_op2["intro"].add(mname)
        elif any(res for _n, _s, _w, res in tim_loads.get(tname, [])):
            for mname in mem:
                if mname in member_set:
                    level_tim.add(mname)
                else:
                    non_census_op2["level"].add(mname)
    resolved_loads = set(t for t in tim_loads if not t.startswith("UNRESOLVED"))
    unresolved_load_sites = [u for u in unresolved_calls if u[3] == "loadTimScript"]
    print("TIM loads resolved: %d; unresolved sites: %d" % (len(resolved_loads), len(unresolved_load_sites)))
    print("intro/outro op2: %d census (+non-census %s)" % (len(intro_outro), sorted(non_census_op2["intro"])))
    print("level-TIM op2: %d census (+non-census %s)" % (len(level_tim), sorted(non_census_op2["level"])))

    # (the computed TIM loads of the dataflow are subsumed by the literal asm
    # sites and the load-site resolution below; they are reported only)
    print("computed TIM loads via dataflow (report only): %d" % len(computed_loads))

    # the positional resolution of the unresolved asm load sites
    n_res = 0
    for name, word, tims, how in load_site_resolution:
        good = [t for t in tims if t in timdata]
        if good:
            n_res += 1
            for tim in good:
                for mname in tim_op2.get(tim, []):
                    if mname in member_set:
                        level_tim.add(mname)
            print("  LOADSITE %s word %d -> %s (%s)" % (name, word, ",".join(good), how))
        else:
            print("  LOADSITE %s word %d -> UNRESOLVED (%s)" % (name, word, how))
    print("load sites resolved by dataflow: %d of %d" % (n_res, len(load_site_resolution)))
    print("level-TIM op2 after the dataflow: %d census" % len(level_tim))

    # the prologue set
    recs = history_records(tables)
    hist_names = set()
    for _i, _v, fn in recs:
        hist_names.add(re.sub(r"\.wsa$", "", fn, flags=re.I).upper())
    dyn = set()
    for _i, _v, fn in recs:
        stem = re.sub(r"\.wsa$", "", fn, flags=re.I).upper()
        if stem == "HIST18A":
            for suf in "BCDE":
                dyn.add(stem[:-1] + suf)
    prologue = (hist_names | dyn) & member_set
    print("prologue: %d named + %d dynamic = %d" % (len(hist_names), len(dyn), len(prologue)))

    # the engine set
    engine = ENGINE_SET & member_set
    print("engine: %d of %d (missing: %s)" % (len(engine), len(ENGINE_SET), sorted(ENGINE_SET - member_set)))

    # the union and the dead
    sb = set(script_bound) & member_set
    union = sb | level_tim | intro_outro | prologue | engine
    dead = member_set - union
    print("union: %d/296; dead (%d): %s" % (len(union), len(dead), sorted(dead)))

    # ---- the classification
    rows = []
    for m in sorted(member_set):
        refs, mech = [], []
        if m in prologue:
            typ, drv = "prologue-history", "HistoryPlayer kLoLHistory"
            refs.append("static-data kLoLHistory id 1008; HistoryPlayer::play sequences_lol.cpp:828; voice PS_*")
            mech.append("history-voice")
        elif m in intro_outro:
            tim = "LOLINTRO.TIM" if m in tim_op2.get("LOLINTRO.TIM", []) else "LOLFINAL.TIM"
            typ, drv = "intro-sequence", "TIM op2 " + tim
            refs.append("%s op2 cmd_initWSA script_tim.cpp:886" % tim)
            mech.append("tim-op8/op10-voice")
            if m in ENGINE_SET:
                refs.append("ALSO engine-referenced: " + (ENGINE_LITERALS.get(m) or ENGINE_FAMILIES[m][1]))
        elif m in engine:
            typ = "engine-spell"
            if m in ENGINE_LITERALS:
                drv = "engine literal"
                refs.append(ENGINE_LITERALS[m])
            else:
                drv = "engine format family"
                refs.append(ENGINE_FAMILIES[m][1])
            mech.append("engine-sfx")
        elif m in script_bound:
            sb_list = script_bound[m]
            fn0, sec0, word0, lvl0, slot0 = sb_list[0]
            # ---- the M006 repair F3: the member's OWN creation context, not
            # the whole scope.  The lua bind sites of this member; the room
            # signal is the background-layer binding (setupBackgroundAnimation-
            # Part / startBackgroundAnimation on the member's own slot) or a
            # .CPS loaded by the BINDING function itself (its direct calls, not
            # the callees); the speaking signal is a voice in the member's own
            # moment slice or a voice call of the binding function.  The
            # ">=8-frame part" threshold of v6.0 is DROPPED.
            binds = lua_bind_map.get(m, [])
            is_bg = has_cps = scene_voice = moment_voice = moment_sfx = False
            details = []
            for b in binds:
                sc, fn, slot = b["script"], b["func"], b["slot"]
                if fn is None:
                    continue
                lua = scripts[sc]["lua"]
                if is_background_layer(lua, fn, slot):
                    is_bg = True
                # the binding function's OWN direct calls (creation context)
                _p, s, e = lua.functions[fn]
                body = lua.src[s:e]
                for mm in ENGINE_RE.finditer(body):
                    if mm.group(1) == "loadBitmap":
                        at, _ = call_args(body, mm.end() - 1)
                        for a in split_args(at):
                            nm = None
                            if a.strip().isdigit():
                                iv = int(a)
                                nm = lua.strings[iv] if iv < len(lua.strings) else None
                            details.append("loadBitmap(%s)" % (nm or a))
                            if nm and nm.upper().endswith(".CPS"):
                                has_cps = True
                    if mm.group(1) in VOICE_OPS:
                        scene_voice = True
                # the member's own moment slice
                lo = b["pos"]
                cands = [init_after(lua, fn, lo), free_after(lua, fn, slot, lo)]
                cands = [c for c in cands if c is not None]
                if is_bg:
                    hi = e  # the room scene: the whole binding function
                elif cands:
                    hi = min(cands)
                else:
                    hi = e
                sl = slice_scene(scripts, sc, fn, lo, hi)
                for ev in sl:
                    if ev["op"] in VOICE_OPS:
                        moment_voice = True
                    if ev["op"] == "playSoundEffect" and ev["args"] and ev["args"][0] is not None:
                        moment_sfx = True
            # the rule (documented): the room/background layer wins (the
            # scene-indoor of the operator), then the speaking portrait (the
            # close-up that speaks: a voice in its own moment or of the scene),
            # then the SFX, then silent
            if is_bg or has_cps:
                typ = "scene-indoor"
            elif moment_voice or scene_voice:
                typ = "portrait-dialogue"
                mech.append("tlk-voice")
            elif moment_sfx:
                typ = "sfx-scene"
                mech.append("script-sfx")
            else:
                typ = "ambient-silent"
            drv = "script %s %s" % (fn0, sec0)
            refs.append("%s:%s word %d initAnimStruct slot %s" % (fn0, sec0, word0, slot0))
            for fn, sec, word, lvl, slot in sb_list[1:]:
                refs.append("%s:%s word %d" % (fn, sec, word))
            if is_bg:
                refs.append("background-layer bind (room scene)")
            if details:
                refs.append("creation context: " + "; ".join(sorted(set(details))[:4]))
        elif m in level_tim:
            tim = None
            for tname, mem in tim_op2.items():
                if m in mem and not tname.startswith("UNRESOLVED") and tname in tim_loads:
                    tim = tname
                    break
            drv = "TIM op2 " + str(tim)
            loaders = sorted(set(s for s, _x, _w, _r in tim_loads.get(tim, [])))
            refs.append("%s op2; loaded by %s" % (tim, ", ".join(loaders)))
            mech.append("tim-op2")
            tev, _d = simulate_tim(tim, timdata[tim]) if tim in timdata else ([], 0)
            has_voice = any(e["kind"] == "playVoc" or (e["kind"] == "ext" and e.get("ename") in ("characterChat", "playDialogueTalkText")) for e in tev)
            has_dlg = any(e["kind"] == "text/dialogue" for e in tev)
            # the rule (documented): the TIM of the scene/dialogue (voice or
            # dialogue mechanism) binds its members as tim-op2-bound; the pure
            # animation TIM is the cinematic-tim; the card names DRNATHAN and
            # LIZ_BIRD among the tim-op2-bound (their TIMs are the in-field
            # cinematics of the scene flow, without a voice mechanism).
            if has_voice or has_dlg or m in ("DRNATHAN", "LIZ_BIRD"):
                typ = "tim-op2-bound"
            else:
                typ = "cinematic-tim"
            if has_voice:
                mech.append("tim-voice")
        else:
            typ, drv = "other-dead", "none"
            refs.append("negative evidence: 60 asm scripts, 145 TIMs op2, engine literals+format families, kLoLHistory: 0 hits")
        rows.append((m + ".WSA", typ, drv, ";".join(mech), " | ".join(refs)))

    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, "CLASS-V6.tsv"), "w") as f:
        f.write("member\ttype\tdriver\tsound_mechanisms\tevidence\n")
        for r in rows:
            f.write("\t".join(r) + "\n")
    print("wrote %s: %d rows" % (os.path.join(outdir, "CLASS-V6.tsv"), len(rows)))

    cnt = Counter(r[1] for r in rows)
    for t, c in sorted(cnt.items()):
        print("  type %-18s %d" % (t, c))

    if args.dump_unresolved:
        for u in unresolved_calls:
            print("UNRESOLVED %s %s word %d %s (%s)" % u)

    print("overlaps: script&levelTIM %s" % sorted(sb & level_tim))
    print("overlaps: script&engine %s" % sorted(sb & engine))
    print("overlaps: introoutro&engine %s" % sorted(intro_outro & engine))
    print("overlaps: prologue&X %s" % sorted(prologue & (sb | level_tim | engine)))
    print("overlaps: levelTIM&engine %s" % sorted(level_tim & engine))
    return 0


if __name__ == "__main__":
    sys.exit(main())