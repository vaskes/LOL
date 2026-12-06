#!/usr/bin/env python3
"""R2.3 — semantics table for the 192 game opcodes.
ail-opcodes.json: id -> name -> args -> ScummVM implementation ref (file:lines).
docs/re/03-opcode-semantics.md: human table. 'summary' is mechanically derived
from the ScummVM name (camelCase split) — the debug format string is authoritative."""
import json, os, re
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
seed = json.load(open("/workspace/ail-seed/ail-seed.json"))
ops = seed["lol_game_opcodes"]

def summary(name):
    base = name[5:] if name.startswith("olol_") else name
    words = re.findall(r"[A-Z][a-z0-9]*|[a-z0-9]+", base)
    return " ".join(w.lower() for w in words)

def source_for(e):
    if e.get("source_lines"):
        return f"{e.get('source_file','scummvm-ref/script_lol.cpp')}:{e['source_lines']}"
    if e["name"] == "o1_hideMouse":
        return "scummvm-ref/script_v1.cpp:[53,56] (registered at script_lol.cpp:2744)"
    if e["name"] == "o1_showMouse":
        return "scummvm-ref/script_v1.cpp:[59,62] (registered at script_lol.cpp:2745)"
    return "scummvm-ref/script_lol.cpp:[2676] OpcodeUnImpl() macro (unimplemented slot)"

items = []
for e in ops:
    items.append({
        "id": e["index"], "hex": e["hex"], "name": e["name"],
        "implemented": e["implemented"],
        "args": e.get("args") if e.get("args") is not None
                else (0 if e["name"] in ("o1_hideMouse", "o1_showMouse") else None),
        "debug": e.get("debug") or (
            ("KyraEngine_v1::o1_hideMouse(%p) ()" if e["name"] == "o1_hideMouse"
             else "KyraEngine_v1::o1_showMouse(%p) ()") if e["implemented"]
            else "OpcodeUnImpl()"),
        "source": source_for(e),
        "summary": None if not e["implemented"] else summary(e["name"]),
    })
json.dump({"source": "/workspace/ail-seed/ail-seed.json (ScummVM 2026.4.0 engines/kyra)",
           "count": len(items), "implemented": sum(1 for i in items if i["implemented"]),
           "opcodes": items},
          open(os.path.join(root, "ail-opcodes.json"), "w"), ensure_ascii=False, indent=1)

lines = ["# 03 — AIL game-opcode semantics (192 sysCall ids) — step R2.3",
         "",
         "Authoritative semantics: ScummVM `scummvm-ref/script_lol.cpp` (independent reimplementation",
         "of the same 1994 engine). `summary` is mechanically derived from the ScummVM name",
         "(camelCase split); the ScummVM debug format string is the ground-truth signature.",
         "`sysCall(id)` in .INF stream selects `sysFuncs[id]`; args pushed right-to-left.",
         "",
         "| id | hex | name | args | what it does (summary / ScummVM debug) | implementation |",
         "|----|-----|------|-----:|----------------------------------|----------------|"]
for i in items:
    if i["implemented"]:
        what = i["summary"] + (" — " + i["debug"] if i["debug"] else "")
    else:
        what = "not implemented (OpcodeUnImpl stub)"
    lines.append(f"| {i['id']} | {i['hex']} | `{i['name']}` | {i['args'] if i['args'] is not None else '—'} | {what} | `{i['source']}` |")
open(os.path.join(root, "docs", "re", "03-opcode-semantics.md"), "w").write("\n".join(lines) + "\n")
print("ail-opcodes.json + docs/re/03-opcode-semantics.md:", len(items), "rows,",
      sum(1 for i in items if i["implemented"]), "implemented")
