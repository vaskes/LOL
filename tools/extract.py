#!/usr/bin/env python3
"""Wave 1 extractor: manifest record -> one byte-for-byte file on disk.

Rules (brief §4): one asset = one file, format unchanged, original names,
extracted/<source-relative path>/<member name>. ISO (LFS pointer) is skipped
and stays a documented exception. For text classes (ENG/FRE/GER) the raw
payload is ALSO extracted byte-for-byte, and decoded readable text is
written to extracted/text/<lang>.json (§4.6), one JSON per language,
uniform format, ids/order preserved.
"""
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from decode_text import decode_lang_file  # noqa: E402

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(REPO, "extracted", "manifest.json")
TEXT_CLASSES = ("ENG", "FRE", "GER")


def load_manifest():
    with open(MANIFEST) as f:
        return json.load(f)


def member_bytes(rec, cache={}):
    sp = rec["source_path"]
    if sp.endswith(".pak"):
        if sp not in cache:
            with open(os.path.join(REPO, sp), "rb") as f:
                cache[sp] = f.read()
        data = cache[sp]
        return data[rec["offset"]:rec["offset"] + rec["size"]]
    with open(os.path.join(REPO, sp), "rb") as f:
        return f.read()


def extract_classes(classes):
    recs = load_manifest()
    todo = [r for r in recs if r["class"] in classes]
    done = verified = 0
    skipped = []
    for r in todo:
        if r["class"] == "ISO":
            skipped.append(r["member_name"])
            continue
        out = os.path.join(REPO, r["output_path"])
        data = member_bytes(r)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(out, "wb") as f:
            f.write(data)
        h = hashlib.sha256(data).hexdigest()
        if h == r["sha256"] and len(data) == r["size"]:
            verified += 1
        else:
            raise SystemExit(f"VERIFY FAIL: {r['output_path']}")
        done += 1
    # text JSON for language classes
    for lang in TEXT_CLASSES:
        if lang not in [c.upper() for c in classes]:
            continue
        files = []
        for r in recs:
            if r["class"] == lang:
                kind, obj = decode_lang_file(member_bytes(r))
                files.append({
                    "source_path": r["source_path"],
                    "member_name": r["member_name"],
                    "format": kind,
                    "entries": obj,
                })
        out = os.path.join(REPO, "extracted", "text", lang.lower() + ".json")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(out, "w", encoding="utf-8") as f:
            json.dump({"lang": lang.lower(), "files": files}, f,
                      ensure_ascii=False, indent=1)
            f.write("\n")
        n_str = sum(len(x["entries"]) for x in files if isinstance(x["entries"], list))
        print(f"text json: extracted/text/{lang.lower()}.json files={len(files)} strings={n_str}")
    print(f"class(es) {classes}: extracted {done}, verified {verified}, skipped {skipped}")


if __name__ == "__main__":
    extract_classes(sys.argv[1:])
