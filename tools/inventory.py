#!/usr/bin/env python3
"""R0.3 — inventory of the 14 executables in targets/.
Per file: sha256, size, signature bytes, format class (plain MZ 16-bit / NE /
LX-LE / PE), e_lfanew, entry-point fields from headers, section info (PE only),
Shannon entropy, ASCII + UTF-16LE string runs (count + samples)."""
import hashlib, json, math, os, struct, sys

TARGETS = os.path.join(os.path.dirname(__file__), "..", "targets")
OUT = os.path.join(os.path.dirname(__file__), "..", "inventory.json")

def shannon(data):
    if not data:
        return 0.0
    freq = [0] * 256
    for b in data:
        freq[b] += 1
    n = len(data)
    return round(-sum((f / n) * math.log2(f / n) for f in freq if f), 4)

def ascii_runs(data, minlen=4):
    out, cur = [], bytearray()
    for b in data:
        if 32 <= b < 127:
            cur.append(b)
        else:
            if len(cur) >= minlen:
                out.append(cur.decode("ascii"))
            cur = bytearray()
    if len(cur) >= minlen:
        out.append(cur.decode("ascii"))
    return out

def utf16_runs(data, minlen=4):
    out, cur = [], bytearray()
    i = 0
    while i < len(data) - 1:
        lo, hi = data[i], data[i + 1]
        if hi == 0 and 32 <= lo < 127:
            cur.append(lo)
            i += 2
        else:
            if len(cur) >= minlen:
                out.append(cur.decode("ascii"))
            cur = bytearray()
            i += 1
    if len(cur) >= minlen:
        out.append(cur.decode("ascii"))
    return out

def hexwords(data, off, n):
    return [hex(struct.unpack_from("<H", data, off + 2 * k)[0]) for k in range(n)
            if off + 2 * k + 2 <= len(data)]

def inventory_one(path):
    data = open(path, "rb").read()
    name = os.path.basename(path)
    e_lfanew = struct.unpack_from("<I", data, 0x3C)[0] if len(data) > 0x40 else None
    mz_sig = data[0:2].decode("latin1")
    inner = None
    if e_lfanew is not None and 0x40 < e_lfanew < len(data) - 2:
        inner = data[e_lfanew:e_lfanew + 2].decode("latin1")
    fmt = "unknown"
    entry = {}
    sections = []
    if mz_sig not in ("MZ", "ZM"):
        fmt = "no-MZ (raw/headerless)"
    elif mz_sig == "MZ" and inner == "PE":
        fmt = "PE (Win32)"
        ep = struct.unpack_from("<I", data, e_lfanew + 40)[0]
        machine = struct.unpack_from("<H", data, e_lfanew + 4 + 4)[0]
        nsec = struct.unpack_from("<H", data, e_lfanew + 4 + 6)[0]
        entry = {"pe_address_of_entrypoint": hex(ep), "machine": hex(machine)}
        so = e_lfanew + 248
        for s in range(nsec):
            rec = data[so + 40 * s: so + 40 * (s + 1)]
            if len(rec) < 40:
                break
            sections.append({
                "name": rec[0:8].rstrip(b"\0").decode("latin1"),
                "vsize": hex(struct.unpack_from("<I", rec, 8)[0]),
                "vaddr": hex(struct.unpack_from("<I", rec, 12)[0]),
                "rawsize": hex(struct.unpack_from("<I", rec, 16)[0]),
                "chars": hex(struct.unpack_from("<I", rec, 36)[0]),
            })
    elif inner == "NE":
        fmt = "NE (Win 3.x 16-bit)"
        et = struct.unpack_from("<H", data, e_lfanew + 0x28)[0]
        entry = {"ne_entry_table_off": hex(et),
                 "ne_autodata": hex(struct.unpack_from("<H", data, e_lfanew + 0x36)[0]),
                 "ne_segtab_off": hex(struct.unpack_from("<H", data, e_lfanew + 0x2A)[0]),
                 "ne_header_words": hexwords(data, e_lfanew, 16)}
    elif inner in ("LX", "LE", "LEv2") :
        fmt = "LX/LE linear executable"
        entry = {"lx_eip": hex(struct.unpack_from("<I", data, e_lfanew + 0x0C)[0]),
                 "lx_esp": hex(struct.unpack_from("<I", data, e_lfanew + 0x10)[0]),
                 "lx_header_words": hexwords(data, e_lfanew, 24)}
    elif mz_sig == "MZ":
        fmt = "plain MZ (16-bit DOS EXE)"
        entry = {
            "ip": hex(struct.unpack_from("<H", data, 0x14)[0]),
            "cs": hex(struct.unpack_from("<H", data, 0x16)[0]),
            "sp": hex(struct.unpack_from("<H", data, 0x0E)[0]),
            "ss": hex(struct.unpack_from("<H", data, 0x10)[0]),
            "last512": hex(data[0x1C]), "pages": hex(struct.unpack_from("<H", data, 0x04)[0]),
            "relocations": hex(struct.unpack_from("<H", data, 0x06)[0]),
        }
    a = ascii_runs(data)
    u = utf16_runs(data)
    return {
        "file": name,
        "size": len(data),
        "sha256": hashlib.sha256(data).hexdigest(),
        "sig0": repr(data[0:2]),
        "e_lfanew": e_lfanew,
        "inner_sig": repr(inner) if inner else None,
        "format": fmt,
        "entry": entry,
        "sections": sections,
        "entropy": shannon(data),
        "ascii_runs_ge4": len(a),
        "utf16_runs_ge4": len(u),
        "ascii_samples": a[:25],
    }

def main():
    items = [inventory_one(os.path.join(TARGETS, f))
             for f in sorted(os.listdir(TARGETS))
             if os.path.isfile(os.path.join(TARGETS, f))]
    meta = {"generated": "2026-11-02", "step": "R0.3", "count": len(items),
            "note": "16-bit flag: plain MZ = flat 16-bit DOS EXE (no PE at e_lfanew)"}
    json.dump({"meta": meta, "items": items}, open(OUT, "w"), indent=1)
    print(f"wrote {OUT}: {len(items)} items")
    for it in items:
        print(f"{it['file']:16s} {it['size']:8d}  {it['format'][:28]:28s} ent={it['entropy']:.3f} ascii={it['ascii_runs_ge4']:5d} utf16={it['utf16_runs_ge4']:4d} sig={it['sig0']} inner={it['inner_sig']}")

if __name__ == "__main__":
    main()
