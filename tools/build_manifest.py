#!/usr/bin/env python3
"""Wave 0: build extracted/manifest.json over all game assets.

Rules (brief §2/§4):
 - every .pak under source/ (excluding source/demos/**) is parsed and each
   member becomes one manifest record;
 - every other game file (tlk/adv/exe/tab/dip/tds/lm/fnt/bat/... and the ISO
   via its LFS pointer) becomes one record with offset=0, size=file size;
 - source/demos/** is NEVER enumerated;
 - sha256 is computed over the exact bytes of the block (member) or file.
"""
import hashlib
import json
import os
import sys
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pak_parse import parse_pak_file, PakError  # noqa: E402

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(REPO, "source")
ISO_PATH = os.path.join(REPO, "artifact", "LANDS_OF_LORE_THRONE_OF_CHAOS.ISO")
OUT = os.path.join(REPO, "extracted", "manifest.json")


def out_path(rel, base):
    """extraction target path: 'extracted/' + source-relative path
    (brief §4.4: extracted/data/<pak>/<member>, no 'source/' prefix)."""
    rel = rel[len("source/"):] if rel.startswith("source/") else rel
    return os.path.join("extracted", rel, base)


def layer_for(rel):
    """layer from repo-relative path."""
    parts = rel.split("/")
    if len(parts) >= 4 and parts[2] in ("eng", "fre", "ger"):
        return parts[2]
    base = parts[-1].lower()
    if "eng" in base:
        return "eng"
    if "fre" in base:
        return "fre"
    if "ger" in base:
        return "ger"
    return "common"


def cls_for(name):
    base = os.path.basename(name)
    return base.rsplit(".", 1)[1].upper() if "." in base else ""


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def iso_record():
    """ISO: whole disk image. LFS-smudged to real bytes; extraction is
    in-place (a disk image is not an archive to unpack; one asset = one file
    = the .ISO itself, living at its source path).

    The copy of the game may be given unpacked (the folder DATA/ of the disc
    is enough for the pipeline): the record of the image of the disc is then
    not a part of the manifest."""
    path = ISO_PATH
    if not os.path.exists(path):
        return None
    size = os.path.getsize(path)
    return {
        "source_path": os.path.relpath(ISO_PATH, REPO).replace(os.sep, "/"),
        "member_name": os.path.basename(ISO_PATH),
        "class": "ISO",
        "layer": "common",
        "offset": 0,
        "size": size,
        "sha256": sha256_file(path),
        "output_path": os.path.relpath(ISO_PATH, REPO).replace(os.sep, "/"),
        "note": "whole disc image; extracted in place (not an archive to unpack); "
                "LFS-smudged, sha256 computed over the real bytes",
    }


def main():
    records = []
    pak_count = 0
    pak_member_count = 0
    file_count = 0
    errors = []

    for dirpath, dirnames, filenames in os.walk(SOURCE):
        dirnames[:] = [d for d in dirnames
                       if os.path.relpath(os.path.join(dirpath, d), REPO) != "source/demos"]
        for fn in sorted(filenames):
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, REPO).replace(os.sep, "/")
            base = os.path.basename(fn)
            layer = layer_for(rel)
            if base.lower().endswith(".pak"):
                pak_count += 1
                try:
                    entries = parse_pak_file(full)
                except PakError as e:
                    errors.append({"file": rel, "error": str(e)})
                    continue
                for ent in entries:
                    pak_member_count += 1
                    rec = {
                        "source_path": rel,
                        "member_name": ent["name"],
                        "class": cls_for(ent["name"]),
                        "layer": layer,
                        "offset": ent["offset"],
                        "size": ent["size"],
                        "sha256": None,  # filled in pass 2 (needs block bytes)
                        "output_path": out_path(rel, ent["name"]),
                        "_block": True,
                    }
                    if rec["class"] in ("ENG", "FRE", "GER"):
                        rec["text_output_path"] = f"extracted/text/{layer}.json"
                    records.append(rec)
            else:
                file_count += 1
                rec = {
                    "source_path": rel,
                    "member_name": base,
                    "class": cls_for(base),
                    "layer": layer,
                    "offset": 0,
                    "size": os.path.getsize(full),
                    "sha256": sha256_file(full),
                    "output_path": out_path(rel, base),
                }
                if rec["class"] in ("ENG", "FRE", "GER"):
                    rec["text_output_path"] = f"extracted/text/{layer}.json"
                records.append(rec)

    record = iso_record()
    if record is not None:
        records.append(record)

    # pass 2: hash pak member blocks
    by_pak = {}
    for r in records:
        if r.get("_block"):
            by_pak.setdefault(r["source_path"], []).append(r)
    for pak, rs in by_pak.items():
        with open(os.path.join(REPO, pak), "rb") as f:
            data = f.read()
        for r in rs:
            r["sha256"] = hashlib.sha256(data[r["offset"]:r["offset"] + r["size"]]).hexdigest()
            del r["_block"]

    records.sort(key=lambda r: (r["source_path"], r["member_name"]))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(records, f, indent=1, ensure_ascii=False)
        f.write("\n")

    by_class = Counter(r["class"] for r in records)
    by_layer = Counter(r["layer"] for r in records)
    print(json.dumps({
        "records_total": len(records),
        "pak_files_parsed": pak_count,
        "pak_members": pak_member_count,
        "standalone_files": file_count,
        "iso": 1,
        "parse_errors": errors,
        "by_class": dict(sorted(by_class.items(), key=lambda kv: -kv[1])),
        "by_layer": dict(by_layer),
    }, indent=1))


if __name__ == "__main__":
    main()
