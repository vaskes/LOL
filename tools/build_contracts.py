#!/usr/bin/env python3
"""R3.3 — file-contract map: every contract string (lands-eng s_* symbols + main.exe
strings) -> reader function (the .c file that references it) + ScummVM equivalent."""
import json, os, re

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
fn = os.path.join(root, "decomp/lands-eng/pseudo/functions")

# lands-eng: s_ symbol -> referencing function files
sym2fn = {}
for f in os.listdir(fn):
    if not f.endswith(".c"): continue
    txt = open(os.path.join(fn, f), encoding="utf8", errors="replace").read()
    for m in set(re.findall(r"s_[A-Za-z0-9_.]*2d16_[0-9a-f]{4}", txt)):
        sym2fn.setdefault(m, []).append(f[:-2])

def val(sym):
    # humanize the symbol name for display
    base = sym.split("_2d16_")[0][2:]
    return base.replace("_", " ").strip()

rows = []
for sym in sorted(sym2fn):
    off = sym.split("_2d16_")[1]
    readers = sorted(set(sym2fn[sym]), key=lambda x: int(x, 16))
    rows.append({"file": "lands-eng.exe", "string": val(sym),
                 "addr": "0x2d160+0x%s = 0x%s" % (off, format(0x2d160 + int(off, 16), "x")),
                 "readers": [r[:-2] for r in readers[:4]]})

# main.exe strings (linear addresses from REA search_strings, 2026-11-03)
MAIN = [
 ("ONETIME.INF", "0x3f3e9", "startup script executed at boot"),
 ("ITEM.INF", "0x3f3f5", "item logic script"),
 ("STARTUP.PAK", "0x3f3fe", "startup PAK archive (ONETIME/ITEM live here)"),
 ("level%d.inf", "0x3f18f", "per-level script (LEVEL1..28)"),
 ("LEVEL%02d.TLC", "0x3f144", "level block/tile data"),
 ("level%d.ini", "0x3f183", "level notes"),
 ("level%d.cmz", "0x3f1f6", "level map/compressed data"),
 ("_LEVEL%d.TMP", "0x3f202", "level temp spool file"),
 ("level%d.xxx", "0x3ea89", "level data file pattern (ext substituted at runtime)"),
 ("_SAVE%03d.DAT", "0x3f4b4", "saved-game slot"),
]
for s, a, purpose in MAIN:
    rows.append({"file": "main.exe", "string": s, "addr": a,
                 "readers": ["not-decompiled: FUN_1d6c_0d2a@0x1e3ea / FUN_1fbe_319d@0x22d7d "
                             "(only cross-segment procedures; data seg 3f3e marshal fails)"],
                 "purpose": purpose})

lines = ["# 04 — File contracts: who opens what (step R3.3)", "",
         "land-eng readers resolved by symbol reference; main.exe readers are the two",
         "cross-segment-failed procedures (evidence: all its contract strings live in data",
         "segment 3f3e, and those are the only procedures failing 3f3e marshalling).",
         "ScummVM equivalents from ail-seed.json `scummvm_entry_points`.", ""]
lines.append("| file | contract string | string address | reader(s) (function@addr) |")
lines.append("|------|-----------------|----------------|------------------------------|")
for r in rows:
    lines.append("| %s | `%s` | %s | %s |" % (
        r["file"], r["string"], r["addr"], ", ".join("`%s`" % x for x in r["readers"])))
lines += ["", "## ScummVM equivalents (entry points)",
          "- `runInitScript(file, optionalFunc)` — ONETIME.INF/ITEM.INF startup scripts",
          "- `runInfScript(file)` — generic .INF loader",
          "- `runLevelScript(block, flags)` — LEVEL*.INF + LEVEL*.TLC/.DAT blocks",
          "- `.ADV` sound-driver scripts → score layer (driver slot switch FUN_196d_0087@0x19757)",
          "- `.TIM` (LOLINTRO.TIM) → Tim/animation load (playAnimation*)",
          "- `.WSA` (fire.wsa) → WSA animation stream (playAnimation*)",
          "- `.voc`/LOREINTR.* → intro voice/audio",
          "- `_SAVE%03d.DAT` → save/load subsystem (ScummVM: LoLEngine::save/loadGame)",
          ""]
open(os.path.join(root, "docs/re/04-file-contracts.md"), "w").write("\n".join(lines) + "\n")
json.dump(rows, open(os.path.join(root, "file-contracts.json"), "w"), ensure_ascii=False, indent=1)
print("rows:", len(rows), "| lands rows:", sum(1 for r in rows if r["file"]=="lands-eng.exe"))
