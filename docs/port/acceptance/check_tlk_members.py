#!/usr/bin/env python3
"""The check of the voices of the talk files: every member of a `.TLK` container
must carry the bytes the upstream engine gives to that name.

The oracle is the upstream implementation of the container format, ScummVM
2026.4.0 `engines/kyra/resource/resource_intern.cpp`, `ResLoaderPak::load`
(lines 292-355):

    layout:  [u32 first][name0 NUL][u32 e0][name1 NUL][u32 e1] ...
    member(name_i) = [e_{i-1}, e_i)        e_{-1} = the leading u32
    a member with an empty range is not stored
    two members with one name: the LAST one wins (`_files[name] = entry`)

The repository already carries a faithful port of that function:
`tools/pak_parse.py` (`parse_pak_bytes`).  This script uses it as the oracle,
so the check does not depend on the code under test (`tools/audio/
extract_voice.py::talk_members`).

What is checked
    C1  the bytes of every member (by upstream rule) are the bytes the
        manifest names for that member (`sha256_source`)
    C2  the ranges of a container tile its data area exactly: no gap,
        no overlap, no member cut off at the end of the file
    C3  every member starts with the magic of a Creative Voice File
        ("Creative Voice File", 19 bytes)
    C4  the delivered WAV is the file of the manifest row: `sha256_wav` is the
        sha256 of the file on disk, `samples` is the number of its frames
    C5  the index of the pack (`game/audio/wav/index.tsv`) points every name
        of a talk file to the WAV of that name

The exit code is 0 when every check passes, 1 otherwise.  The script prints
the numbers of the failures; a check that has no subject at all is a failure
too (it is reported as "no members").

    usage: python3 docs/port/acceptance/check_tlk_members.py [repo root]
"""
import csv
import hashlib
import os
import struct
import sys
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.abspath(os.path.join(HERE, "..", ".."))

sys.path.insert(0, os.path.join(ROOT, "tools"))
import pak_parse  # noqa: E402  (the upstream port is the oracle)


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def container_path(container):
    """Where the bytes of a talk container are on disk."""
    base = container.rsplit("/", 1)[-1]              # "01.tlk"
    stem = base.split(".")[0]
    for cand in (
        os.path.join(ROOT, "extracted", "data", base, base),
        os.path.join(ROOT, "extracted", "data", base),
        os.path.join(ROOT, "game", "_iso", "DATA", "%s.TLK" % stem),
        os.path.join(ROOT, "game", "_iso", "DATA", base.upper()),
    ):
        if os.path.isfile(cand):
            return cand
    return None


def load_manifest():
    path = os.path.join(ROOT, "tools", "audio", "manifest.tsv")
    rows = []
    with open(path, newline="") as f:
        for row in csv.DictReader(f, delimiter="\t"):
            rows.append(row)
    return rows


def main():
    rows = load_manifest()
    by_container = {}
    for row in rows:
        cont = row["container"]
        if not cont.endswith(".tlk"):
            continue
        name = row["member_path"].rsplit("/", 1)[-1]
        by_container.setdefault(cont, {}).setdefault(name, []).append(row)

    wav_root = os.path.join(ROOT, "game", "audio", "wav")
    index = {}
    index_path = os.path.join(wav_root, "index.tsv")
    if os.path.isfile(index_path):
        with open(index_path) as f:
            for line in f:
                if "\t" in line:
                    name, path = line.rstrip("\n").split("\t", 1)
                    index.setdefault(name.lower(), []).append(path)

    fails = []
    stat = dict(containers=0, members=0, c1=0, c1_bad=0, c2_bad=0, c3_ok=0,
                c3_bad=0, c4_ok=0, c4_bad=0, c5_ok=0, c5_bad=0, empty=0)

    for cont in sorted(by_container):
        members = by_container[cont]
        path = container_path(cont)
        if not path:
            fails.append("%s: the container is not on disk" % cont)
            continue
        data = open(path, "rb").read()
        entries = pak_parse.parse_pak_bytes(data)
        stat["containers"] += 1
        if not entries:
            fails.append("%s: the oracle found no member" % cont)
            continue

        # upstream: the last member with a name wins
        upstream = {}
        for ent in entries:
            upstream[ent["name"]] = ent
        stat["members"] += len(upstream)

        # C2: the ranges tile the data area exactly
        first = struct.unpack_from("<I", data, 0)[0]
        covered = sum(ent["size"] for ent in entries)
        if covered != len(data) - first:
            stat["c2_bad"] += 1
            fails.append("%s: the ranges cover %d bytes, the data area is %d"
                         % (cont, covered, len(data) - first))

        for name, ent in sorted(upstream.items()):
            off, size = ent["offset"], ent["size"]
            if size <= 0:
                stat["empty"] += 1
                continue
            blob = data[off:off + size]

            # C3: the magic of a Creative Voice File
            if blob[:19] == b"Creative Voice File":
                stat["c3_ok"] += 1
            else:
                stat["c3_bad"] += 1
                fails.append("%s/%s: no Creative Voice File magic at the start"
                             % (cont, name))

            rows_named = members.get(name, [])
            if not rows_named:
                stat["c1_bad"] += 1
                fails.append("%s/%s: no row in the manifest" % (cont, name))
                continue

            # C1: the manifest names these bytes
            hit = None
            for row in rows_named:
                if row["sha256_source"] == sha256_bytes(blob):
                    hit = row
                    break
            if hit is None:
                stat["c1_bad"] += 1
                fails.append("%s/%s: the manifest names other bytes "
                             "(%s)" % (cont, name,
                                       ", ".join(r["sha256_source"][:12] for r in rows_named)))
                continue
            stat["c1"] += 1

            # C4: the delivered WAV is the file of that row
            wav = os.path.join(wav_root, hit["wav_path"])
            if not os.path.isfile(wav):
                stat["c4_bad"] += 1
                fails.append("%s/%s: the file %s is not on disk"
                             % (cont, name, hit["wav_path"]))
                continue
            if sha256_file(wav) != hit["sha256_wav"]:
                stat["c4_bad"] += 1
                fails.append("%s/%s: the file on disk is not the file of the manifest"
                             % (cont, name))
                continue
            try:
                with wave.open(wav, "rb") as w:
                    frames = w.getnframes()
            except wave.Error:
                stat["c4_bad"] += 1
                fails.append("%s/%s: the file is not a WAV" % (cont, name))
                continue
            if str(frames) != hit["samples"]:
                stat["c4_bad"] += 1
                fails.append("%s/%s: the file has %d frames, the manifest says %s"
                             % (cont, name, frames, hit["samples"]))
                continue
            stat["c4_ok"] += 1

            # C5: the index points the name to that file
            paths = index.get(name.lower(), [])
            want = hit["wav_path"]
            if any(p == want for p in paths):
                stat["c5_ok"] += 1
            else:
                stat["c5_bad"] += 1
                fails.append("%s/%s: the index points to %s, the manifest to %s"
                             % (cont, name, paths or "nothing", want))

    print("containers=%d  members=%d  empty=%d" %
          (stat["containers"], stat["members"], stat["empty"]))
    print("C1 the manifest names the bytes of the member : %d ok / %d bad"
          % (stat["c1"], stat["c1_bad"]))
    print("C2 the ranges tile the data area                : %d bad" % stat["c2_bad"])
    print("C3 the magic at the start of the member         : %d ok / %d bad"
          % (stat["c3_ok"], stat["c3_bad"]))
    print("C4 the delivered WAV is the file of the manifest: %d ok / %d bad"
          % (stat["c4_ok"], stat["c4_bad"]))
    print("C5 the index points the name to that WAV        : %d ok / %d bad"
          % (stat["c5_ok"], stat["c5_bad"]))

    if stat["members"] == 0:
        print("FAIL: no member was checked - the check has no subject")
        return 1
    if fails:
        print("\nFAIL: %d problems" % len(fails))
        for line in fails[:40]:
            print("  " + line)
        if len(fails) > 40:
            print("  ... and %d more" % (len(fails) - 40))
        return 1
    print("\nOK: every member of every talk file carries the bytes of the upstream engine")
    return 0


if __name__ == "__main__":
    sys.exit(main())
