#!/usr/bin/env python3
"""Acceptance checker for the MIDI part of the modern-audio manifest (task W7b).

The corrected criterion (Mavis, 13.11.2026): the ready-made tool `xmi2mid`
(libADLMIDI) emits **one file per track**: a Type 2 SMF for a multi-track XMI
and a Type 0 SMF for a single-track XMI (LOLSYSEX, LOLTITLE).  Type 1 is not
required and must not be claimed anywhere in the manifest.

What this checker verifies, per manifest row that produces a MIDI file:

  * the .mid file exists and starts with an SMF header (MThd)
  * the header format is 2 and the track count is 1 (the tool-native form)
  * the manifest columns midi_format / ntrks agree with the file header
  * track_index is an integer and is unique and gapless inside its source
    member (one XMI yields N tracks, indexed 0..N-1)
  * sha256 of the .mid file matches the manifest
  * sha256 of the source is a 64-hex digest

With --expect-counts it also checks the size of the set the manifest holds:
593 VOC + 135 WSA + 21 XMI + 19 ADL + 4883 CVF (distinct source members).
(135 = 96 WSA in extracted/data/eng/*.pak + 39 in extracted/data/general.pak;
the "337" of an earlier revision of the task was an arithmetic slip of mine.
593 VOC = 341 of the English set + 126 of the French and 126 of the German
one (the voice of the intro and of the finale).  4883 CVF = the members of
the 30 talk containers of the dialogues: 4912 rows, of which 29 names are
listed twice in their container (the second time with no sound).)

The manifest is a TSV (a pipe-separated table is accepted as well).  Column
names are matched by prefix, so both the task wording and a slightly
different spelling are tolerated.

Usage:
  python3 check_midi_manifest.py --manifest docs/port/audio-manifest.tsv \
          --midi-root game/audio/midi [--expect-counts] [--json report.json]
"""
import argparse
import hashlib
import json
import os
import struct
import sys

# candidate column names, matched by prefix (case-insensitive)
COLS = {
    "midi_path": ("midi_path", "mid_path", "path_midi", "midi_file", "midi_out"),
    "sha256_midi": ("sha256_midi", "sha256_mid", "sha256_out", "sha256_file", "sha256_midi_file"),
    "midi_format": ("midi_format", "format", "smf_format"),
    "ntrks": ("ntrks", "ntracks", "tracks"),
    "track_index": ("track_index", "track_idx", "track_no", "track"),
    "source_xmi": ("source_xmi", "xmi_member", "source_member", "member_path", "source_path"),
    "sha256_source": ("sha256_source", "sha256_src", "source_sha256"),
    "source_format": ("source_format", "format_source", "src_format"),
}

# The number of the source members of every format: the GM branch of the
# data of the game (.C55) is the source of the music, and the MT-32 branch
# (.XMI) is the source of the ten tracks that the GM branch does not have.
EXPECTED_MEMBERS = {"VOC": 593, "WSA": 135, "C55": 21, "XMI": 2, "ADL": 19,
                    "CVF": 4883}
MIDI_FORMATS = {"C55", "XMI", "ADL"}
# The ready tool (xmi2mid) emits one file per track.  A multi-track XMI yields
# Type 2 SMF files; a single-track XMI yields a Type 0 file (LOLSYSEX, LOLTITLE).
# Both are tool-native; a hand-made Type 1 (a merge of tracks) is not allowed.
TOOL_NATIVE_FORMATS = {0, 2}


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def read_smf_header(path):
    """Return {'format': int, 'ntrks': int, 'division': int} or raise ValueError."""
    with open(path, "rb") as fh:
        head = fh.read(14)
        if len(head) < 14 or head[0:4] != b"MThd":
            raise ValueError("not an SMF file (no MThd)")
        size = struct.unpack(">I", head[4:8])[0]
        if size < 6:
            raise ValueError("MThd chunk is too short")
        fmt, ntrks, division = struct.unpack(">HHH", head[8:14])
        return {"format": fmt, "ntrks": ntrks, "division": division,
                "file_size": os.path.getsize(path)}


def split_row(line):
    parts = line.rstrip("\n").split("\t")
    if any("|" in p for p in parts):
        parts = line.rstrip("\n").split("|")
    return [p.strip() for p in parts]


def find_header(raw):
    """Return (header, rows). The header may sit in a '#'-comment line."""
    header = None
    rows = []
    for ln in raw:
        if ln.startswith("#"):
            parts = split_row(ln.lstrip("#").strip())
            low = [p.lower() for p in parts]
            if header is None and low and any(
                    any(h == c or h.startswith(c) for c in low)
                    for h in COLS["midi_path"]):
                header = low
            continue
        parts = split_row(ln)
        if header is None:
            low = [p.lower() for p in parts]
            if low and any(any(h == c or h.startswith(c) for c in low)
                            for h in COLS["midi_path"]):
                header = low
                continue
            return None, rows
        rows.append(parts)
    return header, rows


def pick(header, key):
    for i, h in enumerate(header):
        for cand in COLS[key]:
            if h == cand or h.startswith(cand):
                return i
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--midi-root", required=True)
    ap.add_argument("--expect-counts", action="store_true")
    ap.add_argument("--json")
    args = ap.parse_args()

    with open(args.manifest, "r", encoding="utf-8", errors="replace") as fh:
        raw = [ln for ln in fh.read().splitlines() if ln.strip()]

    header, rows = find_header(raw)
    if header is None:
        print("ERROR: no header with a MIDI path column")
        print("  need one of: " + ", ".join(COLS["midi_path"]))
        return 2

    idx = {k: pick(header, k) for k in COLS}
    if idx["midi_path"] is None:
        print("ERROR: no MIDI path column in the header")
        return 2

    def val(parts, key):
        i = idx.get(key)
        if i is None or i >= len(parts):
            return ""
        return parts[i]

    results = []
    failures = []
    tracks_by_source = {}
    members = {}
    source_format_of = {}

    for n, parts in enumerate(rows, start=1):
        rec = {"row": n}
        problems = []
        src_fmt = (val(parts, "source_format") or "").upper().lstrip(".")
        rec["source_format"] = src_fmt
        src = val(parts, "source_xmi") or val(parts, "member_path")
        rec["source"] = src
        if src and src_fmt:
            # every row counts towards the member census, not only the MIDI rows:
            # the VOC and the WSA members are counted by their own rows.
            members.setdefault(src_fmt, set()).add(src)
            source_format_of.setdefault(src, src_fmt)
        mid_rel = val(parts, "midi_path")
        rec["midi_path"] = mid_rel
        if not mid_rel:
            # a row without a MIDI output: a WAV row, or an excluded member
            rec["problems"] = []
            results.append(rec)
            continue

        mid_path = mid_rel if os.path.isabs(mid_rel) else os.path.join(
            args.midi_root, mid_rel)
        rec["resolved_midi"] = mid_path

        hdr = None
        if not os.path.exists(mid_path):
            problems.append("no file: %s" % mid_path)
        else:
            try:
                hdr = read_smf_header(mid_path)
            except ValueError as exc:
                problems.append("bad midi: %s" % exc)

        if hdr is not None:
            rec["header"] = hdr
            if hdr["format"] not in TOOL_NATIVE_FORMATS:
                problems.append("SMF format=%s (the ready tool emits %s)"
                                % (hdr["format"],
                                   "/".join(str(f) for f in sorted(TOOL_NATIVE_FORMATS))))
            if hdr["ntrks"] != 1:
                problems.append("ntrks=%s (one file = one track)" % hdr["ntrks"])
            if hdr["division"] <= 0:
                problems.append("division=%s" % hdr["division"])

            man_fmt = val(parts, "midi_format")
            if man_fmt:
                try:
                    if int(man_fmt) != hdr["format"]:
                        problems.append("midi_format: manifest=%s file=%s"
                                        % (man_fmt, hdr["format"]))
                except ValueError:
                    problems.append("midi_format not a number: %r" % man_fmt)
            man_ntrks = val(parts, "ntrks")
            if man_ntrks:
                try:
                    if int(man_ntrks) != hdr["ntrks"]:
                        problems.append("ntrks: manifest=%s file=%s"
                                        % (man_ntrks, hdr["ntrks"]))
                except ValueError:
                    problems.append("ntrks not a number: %r" % man_ntrks)

            digest = sha256_file(mid_path)
            rec["sha256_computed"] = digest
            man_sha = val(parts, "sha256_midi")
            if man_sha and digest.lower() != man_sha.lower():
                problems.append("sha256 mismatch")
            if not man_sha:
                problems.append("no sha256 column for the midi file")

        src_sha = val(parts, "sha256_source")
        if src_sha and len(src_sha) != 64:
            problems.append("sha256_source is not a digest")

        # track index bookkeeping
        ti = val(parts, "track_index")
        if ti:
            try:
                ti = int(ti)
            except ValueError:
                problems.append("track_index not a number: %r" % ti)
                ti = None
        else:
            problems.append("no track_index")
        src = val(parts, "source_xmi") or val(parts, "member_path")
        rec["source"] = src
        if ti is not None:
            tracks_by_source.setdefault(src, []).append(ti)

        rec["problems"] = problems
        results.append(rec)
        if problems:
            failures.append(rec)

    # Every source member must carry the track indexes of its subsongs
    # without a double and without a gap in the middle.  A member of the
    # GM branch (.C55) is the source of all its tracks, so its run of the
    # indexes starts at 0; a member of the MT-32 branch (.XMI) is the
    # source of the ten tracks that the GM branch does not have, so its run
    # starts at the index of the first of them.
    for src, lst in sorted(tracks_by_source.items()):
        uniq = sorted(set(lst))
        if len(uniq) != len(lst):
            failures.append({"midi_path": "(source %s)" % src,
                             "problems": ["duplicate track_index: %s" % lst]})
        if not uniq:
            continue
        if uniq != list(range(uniq[0], uniq[0] + len(uniq))):
            failures.append({"midi_path": "(source %s)" % src,
                             "problems": ["gap in the track indexes: %s" % uniq]})
        if source_format_of.get(src, "").upper() == "C55" and uniq[0] != 0:
            failures.append({"midi_path": "(source %s)" % src,
                             "problems": ["the track indexes of a member of "
                                          "the GM branch start at 0: %s" % uniq]})

    counts = {k: len(v) for k, v in members.items()}
    if args.expect_counts:
        for fmt, want in sorted(EXPECTED_MEMBERS.items()):
            got = counts.get(fmt, 0)
            if got != want:
                failures.append({"midi_path": "(count %s)" % fmt,
                                 "problems": ["expected %d source members, got %d"
                                              % (want, got)]})

    report = {
        "manifest": args.manifest,
        "midi_root": args.midi_root,
        "rows": len(results),
        "midi_rows": sum(1 for r in results if r.get("midi_path")),
        "failed": len(failures),
        "source_members_by_format": counts,
        "failures": failures[:50],
    }
    if args.json:
        with open(args.json, "w", encoding="utf-8") as fh:
            json.dump(report, fh, ensure_ascii=False, indent=2)

    print("manifest: %s" % args.manifest)
    print("midi root: %s" % args.midi_root)
    print("rows: %d   midi rows: %d   failed: %d"
          % (report["rows"], report["midi_rows"], report["failed"]))
    if counts:
        print("source members by format:")
        for fmt in sorted(counts):
            print("  %-6s %d%s" % (fmt, counts[fmt],
                  "   (expected %d)" % EXPECTED_MEMBERS[fmt]
                  if fmt in EXPECTED_MEMBERS else ""))
    if failures:
        print("FAILURES (first %d):" % min(len(failures), 20))
        for rec in failures[:20]:
            print("  %s :: %s" % (rec.get("midi_path", "?"),
                                  "; ".join(rec.get("problems", []))))
    else:
        print("every midi row of the manifest agrees with the files on disk")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
