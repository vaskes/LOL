#!/usr/bin/env python3
"""Inventory demo archives vs production extracted manifest.

Prints only counters/names/offsets (no pixel bytes).
Rows go to work/demo_inventory.tsv; classes: identical / variant / absent.
"""
import sys, os, json, hashlib, struct, collections, pathlib

sys.path.insert(0, "/opt/lol/tools")
from pak_parse import parse_pak_bytes, PakError

ROOT = "/opt/lol"
WORK = os.path.join(ROOT, "artifact/demos/work")
OUT = os.path.join(WORK, "out")
TSV = os.path.join(WORK, "demo_inventory.tsv")

recs = json.load(open(os.path.join(ROOT, "extracted/manifest.json")))
by_name = collections.defaultdict(list)
by_sha = collections.defaultdict(list)

def add(name, sha, size, src):
    r = {"name": name.upper(), "sha": sha, "size": size, "src": src}
    by_name[name.upper()].append(r)
    by_sha[sha].append(r)

for r in recs:
    add(r["member_name"], r["sha256"], r["size"],
        r["layer"] + ":" + r["source_path"])

# expand production TLKs into their voice members (same parser; TLK is a PAK)
tlk_expand = 0
for r in recs:
    if r["class"] != "TLK":
        continue
    p = os.path.join(ROOT, r["output_path"]) if r.get("output_path") else None
    if not p or not os.path.isfile(p):
        continue
    data = open(p, "rb").read()
    try:
        for m in parse_pak_bytes(data):
            b = data[m["offset"]:m["offset"] + m["size"]]
            add(m["name"], hashlib.sha256(b).hexdigest(), len(b),
                "prod-tlk:" + os.path.basename(r["member_name"]))
            tlk_expand += 1
    except PakError:
        pass

def classify(name, sha):
    if sha in by_sha:
        hits = {h["src"] for h in by_sha[sha]}
        return "identical", ";".join(sorted(hits))[:160]
    if name.upper() in by_name:
        hits = {h["src"] for h in by_name[name.upper()]}
        return "variant", ";".join(sorted(hits))[:160]
    return "absent", ""

DEMOS = {
    "loredemo": os.path.join(WORK, "sfx/loredemo"),
    "cd-demo": os.path.join(WORK, "loldemo-cd/CD.ROM/LOL_CD"),
}
# expand the FTP update exes (zip SFX) for the same pass
import zipfile
pat = os.path.join(WORK, "sfx/patches")
os.makedirs(pat, exist_ok=True)
for exe in sorted(pathlib.Path(WORK).glob("lands1ftp/lands1/updates/*.exe")):
    d = os.path.join(pat, exe.stem)
    os.makedirs(d, exist_ok=True)
    with zipfile.ZipFile(exe) as z:
        z.extractall(d)
DEMOS["ftp-updates"] = pat

rows = []
def scan_file(demo, path, rel):
    ext = os.path.splitext(rel)[1].lower()
    data = open(path, "rb").read()
    sha = hashlib.sha256(data).hexdigest()
    if ext in (".pak", ".tlk"):
        cls, src = classify(os.path.basename(rel), sha)
        rows.append((demo, rel, "<whole-file>", len(data), sha, cls, src))
        try:
            members = parse_pak_bytes(data)
        except PakError as e:
            rows.append((demo, rel, "<PARSE-ERROR>", len(data), sha, "error", str(e)[:80]))
            return
        for m in members:
            b = data[m["offset"]:m["offset"] + m["size"]]
            msha = hashlib.sha256(b).hexdigest()
            cls, src = classify(m["name"], msha)
            rows.append((demo, rel, m["name"], len(b), msha, cls, src))
            if cls != "identical":
                tag = "absent" if cls == "absent" else "variant"
                d = os.path.join(OUT, demo, tag, os.path.splitext(os.path.basename(rel))[0])
                os.makedirs(d, exist_ok=True)
                fp = os.path.join(d, m["name"].replace("/", "_"))
                if not os.path.exists(fp):
                    open(fp, "wb").write(b)
    else:
        cls, src = classify(os.path.basename(rel), sha)
        rows.append((demo, rel, "<file>", len(data), sha, cls, src))
        if cls == "absent" and ext not in (".bat", ".txt"):
            d = os.path.join(OUT, demo, "absent-files")
            os.makedirs(d, exist_ok=True)
            fp = os.path.join(d, os.path.basename(rel))
            if not os.path.exists(fp):
                open(fp, "wb").write(data)

for demo, root in DEMOS.items():
    for dirpath, _, files in os.walk(root):
        for f in sorted(files):
            scan_file(demo, os.path.join(dirpath, f),
                      os.path.relpath(os.path.join(dirpath, f), root))

with open(TSV, "w") as t:
    t.write("demo\tpath\tmember\tsize\tsha256\tclass\tprod_src\n")
    for r in rows:
        t.write("\t".join(str(x) for x in r) + "\n")

c = collections.Counter(r[5] for r in rows)
print("prod records:", len(recs), "| tlk members expanded:", tlk_expand,
      "| prod index names:", len(by_name), "| prod index sha:", len(by_sha))
print("rows:", len(rows), dict(c))
per = collections.Counter((r[0], r[5]) for r in rows)
for k in sorted(per):
    print(k, per[k])
