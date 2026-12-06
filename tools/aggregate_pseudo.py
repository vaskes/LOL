#!/usr/bin/env python3
"""R1.2 — aggregate pseudo decompilation stats into decomp-inventory.json.
'junk' = tiny bodies (≤16 bytes: thunks/stubs/data-glue), counted per overlay."""
import json, os
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
inv = json.load(open(os.path.join(root, "decomp-inventory.json")))

for item in inv["items"]:
    if not item["opened_via_rea"]:
        continue
    overlay = item["procedures_file"].split("/")[1]
    idx = os.path.join(root, "decomp", overlay, "pseudo", "decompile-index.json")
    d = json.load(open(idx))
    entries = d.get("functions") or d.get("entries") or d.get("items")
    n_ok = n_fail = n_junk = 0
    fails = []
    for e in entries:
        st = e.get("status")
        if st == "ok" or st == "written" or (st is None and e.get("relative_path")):
            n_ok += 1
            body = e.get("body") or {}
            rngs = body.get("ranges") if isinstance(body, dict) else None
            length = 0
            for r in (rngs or []):
                lo, hi = r.get("start"), r.get("end")
                if lo is not None and hi is not None:
                    length += int(hi, 16) - int(lo, 16) + 1
            if 0 < length <= 16:
                n_junk += 1
        else:
            n_fail += 1
            fails.append({"address": e.get("address"), "name": e.get("name")})
    item["pseudo"] = {
        "index": f"decomp/{overlay}/pseudo/decompile-index.json",
        "functions_with_body_written": n_ok,
        "junk_le16_bytes": n_junk,
        "failed": n_fail,
        "failed_list": fails,
        "total": n_ok + n_fail,
    }
    print(f"{overlay}: ok={n_ok} junk={n_junk} failed={n_fail} total={n_ok + n_fail}")
    assert n_ok + n_fail == item["procedure_count"], (overlay, n_ok + n_fail, item["procedure_count"])

json.dump(inv, open(os.path.join(root, "decomp-inventory.json"), "w"), indent=1)
print("decomp-inventory.json updated")
