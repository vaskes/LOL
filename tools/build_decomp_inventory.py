#!/usr/bin/env python3
"""R1.1 — build decomp-inventory.json from measured REA/Ghidra numbers.
Counts (procedure/string/segment) come from binary_overview calls on 2026-11-02;
procedures lists were parsed from list_procedures(detail=complete) spillovers.
Coordinate rule: Ghidra linear addr = file_offset + (0x10000 - header_end)."""
import json, os
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
inv = json.load(open(os.path.join(root, "inventory.json")))
byfile = {it["file"]: it for it in inv["items"]}

MEASURED = {
    "lands-eng.exe":  dict(overlay="lands-eng",  procedure_count=718,  string_count=186, segment_count=165, header_end="0x2800", opened=True),
    "main.exe":       dict(overlay="main",       procedure_count=1056, string_count=312, segment_count=278, header_end="0x3800", opened=True),
    "finale-eng.exe": dict(overlay="finale-eng", procedure_count=697,  string_count=78,  segment_count=161, header_end="0x2200", opened=True),
    "install.exe":    dict(overlay=None, procedure_count=None, string_count=None, segment_count=None, header_end=None, opened=False,
                          reason="REA: unsupported NE executable in MZ image (Ghidra provider opens flat dos-mz only; NE/LE not supported)"),
}

items = []
for f, m in MEASURED.items():
    src = byfile[f]
    item = {
        "file": f,
        "sha256": src["sha256"],
        "objdump_format": src["format"],
        "opened_via_rea": m["opened"],
        "procedure_count": m["procedure_count"],
        "string_count_defined": m["string_count"],
        "segment_count": m["segment_count"],
        "header_end": m["header_end"],
        "addr_delta": None,
        "snapshot": None,
        "procedures_file": None,
    }
    if m["opened"]:
        item["addr_delta"] = hex(0x10000 - int(m["header_end"], 16))
        item["snapshot"] = f"decomp/{m['overlay']}.session.json"
        item["procedures_file"] = f"decomp/{m['overlay']}/procedures.json"
        # sanity: procedures.json entry count must match overview procedure_count
        got = len(json.load(open(os.path.join(root, item["procedures_file"]))))
        assert got == m["procedure_count"], (f, got, m["procedure_count"])
    if m.get("reason"):
        item["reason_not_opened"] = m["reason"]
    items.append(item)

doc = {
    "meta": {
        "generated": "2026-11-02",
        "step": "R1.1",
        "provider": "ghidra 12.1.4 via REA 6.8.0 (language x86:LE:16:Real Mode, MzLoader, load_segment 0x1000, address_coordinates linear-byte-offset)",
        "coordinate_rule": "Ghidra linear addr = file_offset + addr_delta; addr_delta = 0x10000 - header_end",
    },
    "items": items,
}
out = os.path.join(root, "decomp-inventory.json")
json.dump(doc, open(out, "w"), indent=1)
print("wrote", out, "|", len(items), "items; counts verified against procedures.json")
