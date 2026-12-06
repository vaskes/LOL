#!/usr/bin/env python3
"""R0.3 — render docs/re/01-inventory.md from inventory.json."""
import json, os

root = os.path.join(os.path.dirname(__file__), "..")
d = json.load(open(os.path.join(root, "inventory.json")))
lines = [
    "# 01 — Inventory of the 14 executables (step R0.3)",
    "",
    f"Source: `/workspace/lol/extracted/` (read-only foreign tree). Tool: `tools/inventory.py`",
    f"(stdlib; MZ/NE/LE/PE header parsing + Shannon entropy + string runs). Data file: `inventory.json`.",
    "",
    "16-bit flag: `plain MZ (16-bit DOS EXE)` = flat 16-bit image, no PE header at e_lfanew.",
    "",
    "| # | file | size | format | entry (from header) | entropy | ASCII runs | UTF-16 runs | sha256 (first 16) |",
    "|---|------|-----:|--------|---------------------|--------:|-----------:|------------:|--------------------|",
]
for i, it in enumerate(d["items"], 1):
    e = it["entry"]
    if "pe_address_of_entrypoint" in e:
        ent = f"PE EP {e['pe_address_of_entrypoint']}"
    elif "ne_entry_table_off" in e:
        ent = f"NE entry-table @ {e['ne_entry_table_off']}"
    elif "lx_eip" in e:
        ent = f"EIP={e['lx_eip']} ESP={e['lx_esp']}"
    elif "ip" in e:
        ent = f"CS:IP={e['cs']}:{e['ip']} SS:SP={e['ss']}:{e['sp']}"
    else:
        ent = "—"
    lines.append(
        f"| {i} | `{it['file']}` | {it['size']:,} | {it['format']} | {ent} | "
        f"{it['entropy']:.3f} | {it['ascii_runs_ge4']} | {it['utf16_runs_ge4']} | `{it['sha256'][:16]}…` |"
    )
lines += [
    "",
    "## Per-file detail",
    "",
]
for it in d["items"]:
    lines.append(f"### `{it['file']}` — {it['size']:,} bytes")
    lines.append(f"- sha256: `{it['sha256']}`")
    lines.append(f"- signature: {it['sig0']}, e_lfanew={it['e_lfanew']}, inner={it['inner_sig']} → **{it['format']}**")
    lines.append(f"- entry/header: `{json.dumps(it['entry'])}`")
    lines.append(f"- entropy {it['entropy']:.3f}; strings: {it['ascii_runs_ge4']} ASCII, {it['utf16_runs_ge4']} UTF-16LE (runs ≥4)")
    if it["sections"]:
        for s in it["sections"]:
            lines.append(f"- section `{s['name']}` vaddr={s['vaddr']} vsize={s['vsize']} raw={s['rawsize']} chars={s['chars']}")
    lines.append(f"- samples: " + "; ".join(f"`{x[:60]}`" for x in it["ascii_samples"][:10]))
    lines.append("")
open(os.path.join(root, "docs", "re", "01-inventory.md"), "w").write("\n".join(lines) + "\n")
print("wrote docs/re/01-inventory.md,", len(d["items"]), "items")
