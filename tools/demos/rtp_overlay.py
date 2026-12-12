import struct, os, re, math, collections

WORK = "/opt/lol/artifact/demos/work"

# ---------- RTP record table ----------
NAMES = [b"LANDS.EXE", b"MAIN.EXE", b"GENERAL.PAK"]

def probe(path):
    raw = open(path, "rb").read()
    print("==", os.path.basename(os.path.dirname(path)), len(raw), "hdr:", raw[:16].hex())
    recs = []
    for nm in NAMES:
        i = raw.find(nm)
        if i < 0:
            continue
        pre = raw[max(0, i - 24):i]
        post = raw[i + 16:i + 40]
        print("   name", nm.decode(), "@", i, "pre:", pre.hex(), "post:", post.hex())
    # try schema: u32 sizeNew, u32 compSize, name[16], u16 ?, u32 ?, then payload
    results = []
    pos = raw.find(b"\x00\x00", 8)
    # scan every offset where 8.3-name regex matches at aligned record start guess
    for m in re.finditer(rb"([A-Z0-9_~][A-Z0-9_~-]{0,7}\.[A-Z]{2,4})\x00", raw):
        i = m.start()
        u_new, u_comp = struct.unpack_from("<II", raw, i - 8)
        if 0 < u_comp <= len(raw) - i and 0 < u_new <= 8 << 20:
            results.append((i - 8, m.group(1).decode(), u_new, u_comp))
    seen = set()
    uniq = []
    for off, nm, a, b in results:
        if nm in seen:
            continue
        seen.add(nm)
        uniq.append((off, nm, a, b))
    print("   candidate records:", len(uniq))
    for off, nm, a, b in uniq:
        print("     @%-8d %-16s newSize=%-9d compSize=%-9d" % (off, nm, a, b))

for d in ("lolus123", "lolen123", "lolfr123", "lolgr123", "lolcdpch"):
    p = os.path.join(WORK, "sfx/patches", d, "PATCH.RTP")
    if os.path.exists(p):
        probe(p)

# ---------- overlay entropy profile ----------
def entropy(block):
    if not block:
        return 0
    c = collections.Counter(block)
    n = len(block)
    return -sum((v / n) * math.log2(v / n) for v in c.values())

def profile(path, label):
    raw = open(path, "rb").read()
    blocks = struct.unpack_from("<HH", raw, 2)
    exp = (blocks[0] << 9) - (512 - blocks[1] if blocks[1] else 0)
    KB = 4096
    ents = [entropy(raw[i:i + KB]) for i in range(0, len(raw), KB)]
    hi = sum(1 for e in ents if e > 7.4)
    print("%s: size=%d mz=%d blocks=%d ent>7.4: %d/%d last4=%s" %
          (label, len(raw), exp, len(ents), hi, len(ents), ["%.2f" % e for e in ents[-4:]]))
    for sig in (b"FORM", b"Creative", b".WSA", b".CPS", b".SHP", b"PAK!"):
        offs = [m.start() for m in re.finditer(re.escape(sig), raw)]
        if offs:
            print("   sig %r x%d first=%s" % (sig, len(offs), offs[:5]))

print()
profile(os.path.join(WORK, "sfx/loredemo/LANDS.EXE"), "1993 LANDS.EXE")
profile(os.path.join(WORK, "loldemo-cd/CD.ROM/LOL_CD/LANDS.EXE"), "cd LANDS.EXE")
profile("/opt/lol/source/data/eng/lands.exe", "prod lands.exe")
