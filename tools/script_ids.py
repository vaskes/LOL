#!/usr/bin/env python3
"""The dictionaries of the ids of the objects and the subjects of the game.

Every id of the game keeps the number of the original game: the numbers that
the game keeps in hex are written here in dec, and the number of the original
is kept as it is (with its sign and with its value).

The source of the dictionaries is the file of the tables of the engine
(port/data/static-data-v2.json, the build 05010001 of the CD) and the table of
the calls of the engine (setupOpcodeTable() of
lolcore/game/script/script_lol.cpp).  The names of the objects that the
tables name by a number of a string are taken from the strings of the game
(the files LANDS.ENG and LEVELxx.ENG, decoded by tools/decode_text.py).

The tool writes the dictionary (JSON) and classifies the constants of the
scripts of the game against it.

Usage:
  python3 tools/script_ids.py [--repo /opt/lol] [--out docs/port/ids/ids.json]
                               [--scripts ONETIME.INF,ITEM.INF,LEVEL1.INF]
"""
import argparse
import collections
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import script_inventory as inv

HERO_TABLES = ["kLoLCharDefsMan", "kLoLCharDefsWoman",
               "kLoLCharDefsKieran", "kLoLCharDefsAkshel"]
HERO_OF_TABLE = {"kLoLCharDefsMan": "Richard", "kLoLCharDefsWoman": "Akana",
                 "kLoLCharDefsKieran": "Kieran", "kLoLCharDefsAkshel": "Torham"}


class Strings:
    """The strings of the game: the files LANDS.ENG and LEVELxx.ENG."""

    def __init__(self, repo):
        self.repo = repo
        self.cache = {}

    def _load(self, path):
        if path in self.cache:
            return self.cache[path]
        import decode_text
        entries = {}
        if os.path.exists(path):
            with open(path, "rb") as fh:
                kind, obj = decode_text.decode_lang_file(fh.read())
            if kind == "table":
                for entry in obj:
                    entries[entry["id"]] = entry["text"]
        self.cache[path] = entries
        return entries

    def startup(self):
        return self._load(os.path.join(self.repo,
                                        "extracted/data/startup.pak/LANDS.ENG"))

    def level(self, index):
        path = os.path.join(self.repo,
                            "extracted/data/l%02d.pak/LEVEL%02d.ENG" % (index, index))
        return self._load(path)

    def get(self, string_id, level=1):
        """The text of the string: the id keeps its number of the original."""
        if string_id is None:
            return None
        index = string_id & 0x3FFF
        if string_id & 0x4000:
            return self.startup().get(index)
        return self.level(level).get(index)


def sound_pack(repo):
    """The index of the pack of the sounds: the name of a sound and the path
    of its file in the pack."""
    path = os.path.join(repo, "game/audio/wav/index.tsv")
    result = {}
    if not os.path.exists(path):
        return result
    with open(path, "r", encoding="utf-8") as fh:
        for line in fh:
            parts = line.rstrip("\n").split("\t")
            if len(parts) >= 2 and parts[0]:
                result[parts[0]] = parts[1]
    return result


def member_shapes(repo, member):
    """The shapes of a member of the game: the data of the port holds them,
    and the picture of every shape is in the pack of the PNGs."""
    path = os.path.join(repo, "port/data/graphics-index.json")
    if not os.path.exists(path):
        return []
    with open(path, "r", encoding="utf-8") as fh:
        return json.load(fh).get("shapes", {}).get(member, [])


def build_domains(repo):
    """The domains of the ids: every id with its name and its source."""
    with open(os.path.join(repo, "port/data/static-data-v2.json"),
              "r", encoding="utf-8") as fh:
        tables = json.load(fh)["tables"]
    strings = Strings(repo)
    domains = {}

    # the characters: the heroes and the subjects of the game
    chars = []
    table = tables["kLoLCharacterDefs"]
    for slot, record in enumerate(table["records"]):
        chars.append({"slot": slot, "id": record.get("characterId"),
                      "name": record.get("name"),
                      "raceClassSex": record.get("raceClassSex"),
                      "items": record.get("items"),
                      "source": "kLoLCharacterDefs[%d]" % slot})
    domains["characters"] = {"table": "kLoLCharacterDefs",
                             "static_id": table["id"], "ids": chars}

    # the things of every hero
    hero_items = []
    for name in HERO_TABLES:
        table = tables[name]
        for slot, record in enumerate(table["records"]):
            hero_items.append({"hero": HERO_OF_TABLE[name], "slot": slot,
                               "id": record.get("itemId", record.get("itemNumber")),
                               "record": record,
                               "source": "%s[%d]" % (name, slot)})
    domains["hero_items"] = {"table": ", ".join(HERO_TABLES),
                             "static_id": [tables[n]["id"] for n in HERO_TABLES],
                             "ids": hero_items}

    # the things of the game: the prices (the names are the strings of the game)
    table = tables["kLoLItemPrices"]
    items = []
    for ident, record in enumerate(table["records"]):
        items.append({"id": ident, "price": record.get("price"),
                      "name": None, "source": "kLoLItemPrices[%d]" % ident})
    domains["items"] = {"table": "kLoLItemPrices", "static_id": table["id"],
                         "ids": items}

    # the places of the inventory of the hero
    table = tables["kLoLInventoryDesc"]
    slots = []
    for ident, record in enumerate(table["records"]):
        sid = record.get("stringId")
        slots.append({"id": ident, "string_id": sid,
                      "name": strings.get(sid),
                      "source": "kLoLInventoryDesc[%d]" % ident})
    domains["inventory_slots"] = {"table": "kLoLInventoryDesc",
                                  "static_id": table["id"], "ids": slots}

    # the sounds of the game: the index of the file of every sound
    table = tables["kLoLIngameSfxIndex"]
    files = tables["kLoLIngameSfxFiles"].get("strings", [])
    sounds = []
    pack = sound_pack(repo)
    for ident, record in enumerate(table["records"]):
        fidx = record.get("soundIndex")
        name = None
        if isinstance(fidx, int) and 0 <= fidx < len(files):
            name = files[fidx]
        sounds.append({"id": ident, "file_index": fidx, "file": name,
                       "wav": pack.get(name) if name else None,
                       "source": "kLoLIngameSfxIndex[%d]" % ident})
    domains["sounds"] = {"table": "kLoLIngameSfxIndex", "static_id": table["id"],
                         "ids": sounds}

    # the music of the game: the file and the track of every number
    table = tables["kLoLMusicTrackMap"]
    tracks = []
    for ident, record in enumerate(table["records"]):
        letter = (record.get("fileLetter") or "").strip()
        name = None
        if letter:
            name = "LORE%02d%s-%d" % (record.get("fileIndex", 0), letter,
                                      record.get("trackNo", 0))
        tracks.append({"id": ident, "file_index": record.get("fileIndex"),
                       "letter": letter, "track": record.get("trackNo"),
                       "name": name, "source": "kLoLMusicTrackMap[%d]" % ident})
    domains["music"] = {"table": "kLoLMusicTrackMap", "static_id": table["id"],
                        "ids": tracks}

    # the shapes of the scenes: the shape of every piece
    table = tables["kLoLGameShapeMap"]
    # The map does not name the member: the shapes of the map are the shapes
    # of the icons of the items (the runtime takes the shape of the map out
    # of the array of the shapes of the items).
    member = "ITEMICN.SHP"
    table_shapes = member_shapes(repo, member)
    shapes = []
    for ident, record in enumerate(table["records"]):
        index = record.get("shapeIndex")
        width = height = None
        png = None
        if isinstance(index, int) and 0 <= index < len(table_shapes):
            width = table_shapes[index][1]
            height = table_shapes[index][2]
            png = "SHP/%s/frame_%03d.png" % (member, index)
        shapes.append({"id": ident, "shape_index": index,
                       "member": member, "png": png,
                       "width": width, "height": height,
                       "source": "kLoLGameShapeMap[%d]" % ident})
    domains["shapes"] = {"table": "kLoLGameShapeMap", "static_id": table["id"],
                         "ids": shapes}

    # the spells of the game: the number of the string of the name
    table = tables["kLoLSpellProperties"]
    spells = []
    for ident, record in enumerate(table["records"]):
        sid = record.get("spellNameCode")
        spells.append({"id": ident, "string_id": sid, "name": strings.get(sid),
                       "mp_required": record.get("mpRequired"),
                       "hp_required": record.get("hpRequired"),
                       "flags": record.get("spellFlags"),
                       "source": "kLoLSpellProperties[%d]" % ident})
    domains["spells"] = {"table": "kLoLSpellProperties", "static_id": table["id"],
                         "ids": spells}

    # the buttons of the interface
    table = tables["kLoLButtonDefs"]
    buttons = []
    for ident, record in enumerate(table["records"]):
        buttons.append({"id": ident, "key_code": record.get("keyCode"),
                        "arg": record.get("arg"),
                        "x": record.get("x"), "y": record.get("y"),
                        "source": "kLoLButtonDefs[%d]" % ident})
    domains["buttons"] = {"table": "kLoLButtonDefs", "static_id": table["id"],
                          "ids": buttons}

    return domains


def engine_calls(repo):
    """The table of the calls of the engine: the id and the name."""
    import script_api
    path = os.path.join(repo, "lolcore/game/script/script_lol.cpp")
    names = script_api.read_table(path)
    names = names + tim_calls(path)
    return engine_signatures(repo, names)


RE_OPCODE_TIM = re.compile(r"OpcodeTim\((\w+)\);")


def tim_calls(path):
    """The calls of the TIM: the table of the intro, the table of the outro
    and the table of the game.  They follow the table of the engine in the
    dictionary of the ids."""
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        text = fh.read()
    start = text.find("lol::Array<const TIMOpcode *> *timTable")
    if start < 0:
        return []
    return RE_OPCODE_TIM.findall(text[start:])


RE_FUNC = re.compile(r"^int LoLEngine::(olol_[A-Za-z0-9_]+)\(EMCState \*script\)")
# The calls of the engine that read a list of the values of the stack of
# the EMC.  The signature of a call comes out of the body of the call, and
# the body reads such a list with a variable index: the tool sees the
# constant indexes of the body only, and the rest of the list is lost in
# the translation.  The table says how the length of the list is known:
#
#   "marker"  the list ends with the marker of the end of it (-1)
#   "frames"  the length of the list is the fourth argument of the call
CALLS_WITH_A_LIST = {
    "olol_countSpecificMonsters": "marker",
    "olol_updateBlockAnimations2": "frames",
}

RE_STACKPOS = re.compile(r"stackPos\((\d+)\)")
RE_STACKPOSSTR = re.compile(r"stackPosString\((\d+)\)")
RE_SAFESTACKPOS = re.compile(r"safeStackPos\((\d+)\)")
RE_MEMBER = re.compile(r"->([A-Za-z_][A-Za-z0-9_]*)\s*=\s*stackPos\((\d+)\)")
RE_LOCAL = re.compile(r"(?<![>\w])([A-Za-z_][A-Za-z0-9_]*)\s*=\s*stackPos\((\d+)\)")
RE_CALL = re.compile(r"([A-Za-z_][A-Za-z0-9_]*)\s*\([^;]*stackPos\(")

# The call reads a cell of the frame of the caller without naming it: it
# gives the script and the index of the cell to a helper.  The helper reads
# the cell with the script->stack[script->sp + index] of it, so the call
# reads that many cells of the frame (the dialogue of the game takes its
# numbers from them: the price of the shop, for the instance).
RE_FRAME_CELL = re.compile(r"\bscript\s*,\s*-?\d+\s*,\s*(-?\d+)\s*\)")

# the opcodes of the EMC that change the stack
OP_PUSH = (3, 4)
OP_ADDSP = 12
OP_SUBSP = 13
OP_SYSCALL = 14
OP_POP_REG = 9
OP_POP_BPNEG = 10
OP_POP_BPADD = 11

# the role of the argument -> the domain of the ids
ROLE_DOMAIN = [("item", "items"), ("sfx", "sounds"), ("sound", "sounds"),
               ("music", "music"), ("track", "music"), ("shp", "shapes"),
               ("shape", "shapes"), ("string", "strings"), ("char", "characters"),
               ("actor", "characters"), ("spell", "spells"),
               ("button", "buttons"), ("block", "blocks"),
               ("wall", "walls"), ("scene", "scenes")]


def engine_signatures(repo, names):
    """The signatures of the calls of the engine: the arity and the roles.

    The arity is the number of the arguments of the call: the arguments
    are the values of the stack that the body of the call reads (stackPos(0),
    stackPos(1), ... and stackPosString for the names of the files).  The
    line of the trace of the engine names the arguments as well, but it does
    not use them: some calls print a value that they do not read, so the
    arity comes from the body of the call and not from its trace.

    The role of every argument is the name of the local or of the member of
    the engine that takes it.
    """
    path = os.path.join(repo, "lolcore/game/script/script_lol.cpp")
    with open(path, "r", encoding="utf-8", errors="replace") as fh:
        lines = fh.read().splitlines()
    bodies = {}
    current = None
    body = []
    for line in lines:
        m = RE_FUNC.match(line)
        if m:
            current = m.group(1)
            body = []
            continue
        if current is None:
            continue
        if line.startswith("}"):
            bodies[current] = body
            current = None
            body = []
            continue
        body.append(line)
    out = []
    for ident, name in enumerate(names):
        info = {"id": ident, "name": name, "arity": 0, "cells": 0, "args": [],
                "stops": False, "list": CALLS_WITH_A_LIST.get(name)}
        fn = name if name.startswith("olol_") else None
        if fn and fn in bodies:
            roles = {}
            arity = 0
            cells = 0
            stops = False
            for line in bodies[fn]:
                if "->ip = 0" in line:
                    # The call stops the script: it sets the instruction
                    # pointer of the script to zero, and the interpreter of
                    # the EMC stops the script there.
                    stops = True
                # The cells of the stack that the call reads: the trace of
                # the call names them too, and the call reads them even when
                # the trace does not use them.
                for k in RE_STACKPOS.findall(line):
                    cells = max(cells, int(k) + 1)
                for k in RE_STACKPOSSTR.findall(line):
                    cells = max(cells, int(k) + 1)
                for k in RE_SAFESTACKPOS.findall(line):
                    cells = max(cells, int(k) + 1)
                for k in RE_FRAME_CELL.findall(line):
                    cells = max(cells, int(k) + 1)
                if "debugC(" in line:
                    # the trace of the call names the arguments, but the
                    # call does not read all of them
                    continue
                for k in RE_STACKPOS.findall(line):
                    arity = max(arity, int(k) + 1)
                for k in RE_STACKPOSSTR.findall(line):
                    arity = max(arity, int(k) + 1)
                for k in RE_STACKPOS.findall(line):
                    role = None
                    m2 = RE_MEMBER.search(line)
                    if m2 and m2.group(2) == k:
                        role = m2.group(1)
                    if role is None:
                        m3 = RE_LOCAL.search(line)
                        if m3 and m3.group(2) == k:
                            role = m3.group(1)
                    if role is None:
                        m4 = RE_CALL.search(line)
                        if m4:
                            role = "the argument of " + m4.group(1)
                    if role is not None and int(k) not in roles:
                        roles[int(k)] = role
            info["arity"] = arity
            info["cells"] = cells
            info["stops"] = stops
            info["args"] = [{"pos": k, "role": roles.get(k)} for k in range(arity)]
        out.append(info)
    return out


def domain_of_role(role):
    """The domain of the ids of an argument: by the name of its role."""
    if not role:
        return None
    low = role.lower()
    for needle, domain in ROLE_DOMAIN:
        if needle in low:
            return domain
    return None


def classify(domains, calls, scripts):
    """The constants of the scripts against the dictionaries.

    The stack is simulated: the arguments of a call are the values that the
    script has pushed before it (the first argument of the call is the last
    value that was pushed), and the call drops them with op_addSP.
    """
    sets = {}
    for domain, info in domains.items():
        ids = set()
        for entry in info["ids"]:
            for key in ("id", "file_index", "string_id"):
                value = entry.get(key)
                if isinstance(value, int):
                    ids.add(value)
        sets[domain] = ids
    names = dict((c["id"], c["name"]) for c in calls)
    sigs = dict((c["id"], c) for c in calls)
    report = {}
    for script in scripts:
        words = script["words"]
        index = 0
        stack = []
        hist = collections.Counter()
        unknown = collections.Counter()
        sites = []
        while index < len(words):
            opcode, param, size = inv.decode(words, index)
            if opcode in OP_PUSH:
                stack.append(param)
            elif opcode == OP_ADDSP:
                for _ in range(param):
                    if stack:
                        stack.pop()
            elif opcode == OP_SUBSP:
                for _ in range(param):
                    stack.append(0)
            elif opcode == OP_SYSCALL:
                ident = param & 0xFF
                sig = sigs.get(ident)
                arity = sig["arity"] if sig else 0
                args = []
                for pos in range(arity):
                    value = stack[len(stack) - 1 - pos] if len(stack) > pos else None
                    role = None
                    domain = None
                    if sig and pos < len(sig["args"]):
                        role = sig["args"][pos]["role"]
                        domain = domain_of_role(role)
                    resolved = None
                    if domain and value is not None:
                        for entry in domains.get(domain, {}).get("ids", []):
                            if entry.get("id") == value:
                                resolved = entry.get("name")
                                break
                    args.append({"pos": pos, "value": value, "role": role,
                                 "domain": domain, "name": resolved})
                    if value is not None and not domain:
                        unknown[value] += 1
                sites.append({"offset": index * 2, "call": names.get(ident),
                              "id": ident, "args": args})
                hist["calls"] += 1
            index += size
        report[script["name"]] = {"domains": hist, "unknown": unknown,
                                  "sites": sites}
    return report


def definitions_from_scripts(scripts, strings, calls):
    """The definitions that the script makes itself: the things of the game.

    The script of the items (ITEM.INF) defines every thing of the game: the
    call olol_setItemProperty carries the id of the thing, the number of the
    string of its name, its shape and its type.  The name is taken from the
    strings of the game.
    """
    id_of = {}
    for call in calls:
        if call["name"] and call["name"].startswith("olol_"):
            id_of.setdefault(call["name"], call["id"])
    set_item = id_of.get("olol_setItemProperty")
    init_monster = id_of.get("olol_initMonster")
    items = {}
    monsters = []
    for script in scripts:
        words = script["words"]
        index = 0
        stack = []
        while index < len(words):
            opcode, param, size = inv.decode(words, index)
            if opcode in OP_PUSH:
                stack.append(param)
            elif opcode == OP_ADDSP:
                for _ in range(param):
                    if stack:
                        stack.pop()
            elif opcode == OP_SUBSP:
                for _ in range(param):
                    stack.append(0)
            elif opcode == OP_SYSCALL:
                ident = param & 0xFF
                values = []
                for pos in range(12):
                    values.append(stack[len(stack) - 1 - pos] if len(stack) > pos else None)
                if ident == set_item and values[0] is not None:
                    items[values[0]] = {"id": values[0],
                                        "name_string_id": values[1],
                                        "name": strings.get(values[1]),
                                        "shape": values[2], "type": values[3],
                                        "script_func": values[4],
                                        "flags": values[8],
                                        "source": "%s: olol_setItemProperty" % script["name"]}
                elif ident == init_monster and values[0] is not None:
                    monsters.append({"id": len(monsters), "values": values,
                                     "source": "%s: olol_initMonster" % script["name"]})
            index += size
    return items, monsters


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=os.environ.get("LOL_REPO", "/opt/lol"))
    ap.add_argument("--out", default=None)
    ap.add_argument("--scripts", default="ONETIME.INF,ITEM.INF,LEVEL1.INF")
    ap.add_argument("--top", type=int, default=20)
    args = ap.parse_args()

    repo = args.repo
    out = args.out or os.path.join(repo, "docs/port/ids/ids.json")
    domains = build_domains(repo)
    calls = engine_calls(repo)
    domains["engine_calls"] = {"table": "setupOpcodeTable", "static_id": None,
                              "ids": calls}

    # the scripts of the pilot
    wanted = [s.strip().upper() for s in args.scripts.split(",") if s.strip()]
    scripts = []
    for pak in inv.packs_of(repo):
        entries, raw = inv.read_members(pak)
        for entry in entries:
            name = entry["name"]
            if name.upper() not in wanted:
                continue
            data = raw[entry["offset"]:entry["offset"] + entry["size"]]
            _, chunks = inv.read_iff(data)
            scripts.append({"name": name, "pack": os.path.basename(pak),
                            "words": inv.words_of(chunks.get(b"DATA", b"")),
                            "ordr": inv.words_of(chunks.get(b"ORDR", b""))})

    # the things of the game: the script defines them itself
    strings = Strings(repo)
    defined, monsters = definitions_from_scripts(scripts, strings, calls)
    for entry in domains["items"]["ids"]:
        extra = defined.get(entry["id"])
        if extra:
            entry.update(extra)
    for entry in domains["items"]["ids"]:
        if entry.get("name") is None and entry.get("id") in defined:
            entry["name"] = defined[entry["id"]]["name"]

    dictionary = {"format": "lol-ids",
                  "source": "port/data/static-data-v2.json (the build 05010001 of the CD)",
                  "note": "the numbers of the original game: the ids that the game keeps in hex are written in dec here, the sign is kept as it is",
                  "domains": domains}
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(dictionary, fh, ensure_ascii=False, indent=1, sort_keys=True)

    report = classify(domains, calls, scripts)

    print("the dictionary: %s" % out)
    for domain, info in sorted(domains.items()):
        print("  %-16s %4d ids (the table %s)" % (domain, len(info["ids"]), info["table"]))

    print("")
    print("=== the things of the game (the script defines them) ===")
    named = [e for e in domains["items"]["ids"] if e.get("name")]
    print("  the things with a name: %d of %d" % (len(named), len(domains["items"]["ids"])))
    for entry in named[:args.top]:
        print("    %3d  %-24s shape %-4s type %-3s string %s"
              % (entry["id"], entry["name"], entry.get("shape"),
                 entry.get("type"), entry.get("name_string_id")))
    print("")
    print("=== the constants of the scripts of the pilot ===")
    for script in scripts:
        info = report[script["name"]]
        print("  %s (%s): %d words" % (script["name"], script["pack"], len(script["words"])))
        for domain, count in info["domains"].most_common():
            print("      %-16s %5d" % (domain, count))
        print("      the calls: %d" % info["domains"].get("calls", 0))
        print("      the arguments without a domain: %d different, %d times"
              % (len(info["unknown"]), sum(info["unknown"].values())))
        for value, count in info["unknown"].most_common(args.top):
            print("        %6d : %d times" % (value, count))
        print("      the first places of the calls:")
        for site in info["sites"][:args.top]:
            args_text = ", ".join(
                ["%s=%s%s" % (a["role"] or "arg%d" % a["pos"], a["value"],
                              (" (" + str(a["name"]) + ")") if a["name"] else "")
                 for a in site["args"]])
            print("        0x%06X %-34s (%s)" % (site["offset"], site["call"], args_text))


if __name__ == "__main__":
    main()
