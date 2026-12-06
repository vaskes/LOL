#!/usr/bin/env python3
"""Wave-R own .INF (FORM EMC2 / AIL) decoder -> natural JSON + asm.

Implemented from docs/AIL-SPEC.md (spec, not from the reference decoder copy):
  FORM <u32 BE size> 'EMC2' | ORDR u16 BE = function table (word offsets, 0xFFFF=absent)
  DATA u16 BE = instruction stream | TEXT absent in LoL
  code = BE16; opcode=(code>>8)&0x1F (19 core ops 0x00..0x12)
  form 0x8000: opcode=0 (jmp), param=code&0x7FFF (abs15)
  form 0x4000: param=int8(code)
  form 0x2000: param=next word's low byte, consumes 1 extra word (u8)
  else: param=0
  function entry ip = DATA[ordr[idx]+1]; syscall op 0x0E -> id=param&0xFF
"""
import json, os, sys

CORE = {0x00:"jmp",0x01:"setRetValue",0x02:"pushRetOrPos",0x03:"push",0x04:"push",
        0x05:"pushReg",0x06:"pushBPNeg",0x07:"pushBPAdd",0x08:"popRetOrPos",
        0x09:"popReg",0x0A:"popBPNeg",0x0B:"popBPAdd",0x0C:"addSP",0x0D:"subSP",
        0x0E:"sysCall",0x0F:"ifNotJmp",0x10:"negate",0x11:"eval",0x12:"setRetAndJmp"}
EVAL = {0:"and",1:"or",2:"eq",3:"ne",4:"gt",5:"ge",6:"lt",7:"le",8:"add",9:"sub",
        10:"mul",11:"div",12:"shr",13:"shl",14:"band",15:"bor",16:"mod",17:"bxor"}
NEG = {0:"logical_not",1:"negate",2:"bitwise_not"}
SYSCALL_OP, BRANCH = 0x0E, {0x00, 0x0F}

def u32be(b): return int.from_bytes(b, "big")

def parse_form(raw):
    if raw[:4] != b"FORM" or raw[8:12] != b"EMC2":
        raise ValueError("not FORM EMC2")
    size = u32be(raw[4:8])
    chunks, off = {}, 12
    while off + 8 <= len(raw):
        tag = raw[off:off+4].decode("latin1")
        csz = u32be(raw[off+4:off+8])
        chunks[tag] = raw[off+8:off+8+csz]
        off += 8 + csz + (csz & 1)
    return size, chunks

def be16s(body): return [(body[i] << 8) | body[i+1] for i in range(0, len(body)-1, 2)]

def decode_instrs(words):
    ins, i, n = [], 0, len(words)
    while i < n:
        w = i
        code = words[i]; i += 1
        op = (code >> 8) & 0x1F
        if code & 0x8000:
            op, param, form = 0, code & 0x7FFF, "abs15"
        elif code & 0x4000:
            p = code & 0xFF
            param, form = (p - 0x100 if p & 0x80 else p), "int8"
        elif code & 0x2000:
            if i >= n: break
            param, form = words[i] & 0xFF, "u8"
            i += 1
        else:
            param, form = 0, "zero"
        rec = {"w": w, "byte_offset": w*2, "op": op,
               "name": CORE.get(op, "op_%02X" % op), "param": param,
               "form": form, "raw": "0x%04X" % code}
        if op in BRANCH:
            rec["target_word"] = param & 0x7FFF
            rec["target_byte_offset"] = (param & 0x7FFF) * 2
        elif op == 0x11:
            rec["eval_op"] = EVAL.get(param, "unknown_%d" % param)
        elif op == 0x10:
            rec["neg_op"] = NEG.get(param, "unknown_%d" % param)
        elif op == 0x12:
            rec["target_kind"] = "stack_popped"
        ins.append(rec)
    return ins

def convert(path, names):
    raw = open(path, "rb").read()
    form_size, chunks = parse_form(raw)
    ordr = be16s(chunks.get("ORDR", b""))
    data = be16s(chunks.get("DATA", b""))
    ins = decode_instrs(data)
    funcs = []
    for idx, off in enumerate(ordr):
        if off == 0xFFFF: continue
        entry = off + 1
        funcs.append({"index": idx, "entry_word": entry,
                      "entry_byte_offset": entry*2, "valid": entry < len(data),
                      "name": None})
    calls = []
    for rec in ins:
        if rec["op"] == SYSCALL_OP:
            sid = rec["param"] & 0xFF
            nm = names[sid] if names and 0 <= sid < len(names) else None
            rec["syscall_id"], rec["syscall_name"] = sid, nm
            calls.append({"w": rec["w"], "id": sid, "name": nm})
    entries = sorted(f["entry_word"] for f in funcs)
    for f in funcs:
        nxt = [e for e in entries if e > f["entry_word"]]
        f["end_word"] = nxt[0] if nxt else len(data)
        f["instr_count"] = sum(1 for rec in ins if f["entry_word"] <= rec["w"] < f["end_word"])
    return {"file": os.path.basename(path), "path": path,
            "container": {"form": "EMC2", "form_size_field": form_size,
                          "file_size": len(raw),
                          "chunks": {k: len(v) for k, v in chunks.items()}},
            "stats": {"function_slots": len(ordr), "functions_present": len(funcs),
                      "data_words": len(data), "instructions": len(ins),
                      "syscalls": len(calls)},
            "functions": funcs, "instructions": ins, "syscalls": calls}

def asm(doc, limit=400):
    out = ["; %s - %d instructions, %d functions" % (doc["file"],
           doc["stats"]["instructions"], doc["stats"]["functions_present"]), ""]
    for rec in doc["instructions"][:limit]:
        extra = "   ; %s(%d)" % (rec["syscall_name"], rec["syscall_id"]) \
            if rec.get("syscall_name") else ""
        out.append("%06X  %-12s %-6d%s" % (rec["byte_offset"], rec["name"], rec["param"], extra))
    if len(doc["instructions"]) > limit:
        out.append("... (%d more)" % (len(doc["instructions"]) - limit))
    return "\n".join(out)

def main():
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--syscalls")
    a = ap.parse_args()
    names = None
    if a.syscalls:
        seed = json.load(open(a.syscalls))
        names = [None]*192
        for e in seed["lol_game_opcodes"]:
            names[e["index"]] = e["name"]
    files = []
    if os.path.isdir(a.input):
        for root, _, ns in os.walk(a.input):
            files += [os.path.join(root, n) for n in ns if n.lower().endswith(".inf")]
    else:
        files = [a.input]
    files.sort()
    os.makedirs(a.out, exist_ok=True)
    total = {"files": 0, "functions": 0, "instructions": 0, "syscalls": 0}
    index = []
    for p in files:
        try:
            doc = convert(p, names)
        except Exception as e:
            print("SKIP %s: %s" % (p, e)); continue
        name = os.path.splitext(doc["file"])[0]
        json.dump(doc, open(os.path.join(a.out, name+".json"), "w"), ensure_ascii=False, indent=1)
        open(os.path.join(a.out, name+".asm"), "w").write(asm(doc) + "\n")
        s = doc["stats"]
        total["files"] += 1
        total["functions"] += s["functions_present"]
        total["instructions"] += s["instructions"]
        total["syscalls"] += s["syscalls"]
        index.append({"file": doc["file"], "stats": s,
                      "functions": [{"index": f["index"], "entry_word": f["entry_word"]} for f in doc["functions"]]})
        print("%-16s slots=%-6d funcs=%-5d words=%-7d instr=%-7d syscalls=%d" % (
            doc["file"], s["function_slots"], s["functions_present"], s["data_words"],
            s["instructions"], s["syscalls"]))
    json.dump({"total": total, "files": index},
              open(os.path.join(a.out, "index.json"), "w"), ensure_ascii=False, indent=1)
    print("\nTOTAL:", total)

if __name__ == "__main__":
    main()
