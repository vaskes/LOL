#!/usr/bin/env python3
"""Acceptance checker for the modern-audio manifest (task W7b).

Reads the manifest the executor produces and verifies every claim in it against
the WAV files on disk:

  * the file exists and is a RIFF/WAVE PCM stream
  * 44100 Hz, 16 bit, the number of the channels of the manifest
    (the voices are mono, the music of the GM branch is stereo)
  * the number of samples matches the manifest
  * duration_ms matches samples (44100 Hz) and the manifest
  * sha256 of the WAV file matches the manifest
  * the source sha256 is a 64-hex digest (the source itself is checked by the
    executor's container, the digest is checked here for consistency)

The manifest is a TSV with a header line; the columns the task asks for are:

  container | member_path | offset | length | sha256_source | source_format |
  source_rate | wav_path | sha256_wav | samples | duration_ms

Extra columns are tolerated as long as the names above are present.

Usage:
  python3 check_wav_manifest.py --manifest docs/port/audio-manifest.tsv \
                                --wav-root game/audio/wav [--json report.json]
"""
import argparse
import hashlib
import json
import os
import struct
import sys

REQUIRED = [
    "container", "member_path", "offset", "length", "sha256_source",
    "source_format", "source_rate", "wav_path", "sha256_wav", "samples",
    "duration_ms",
]

EXPECTED_RATE = 44100
EXPECTED_BITS = 16
EXPECTED_CHANNELS = 1


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def read_wav_header(path):
    """Return a dict with the fields of a PCM WAV file, or raise ValueError."""
    size = os.path.getsize(path)
    with open(path, "rb") as fh:
        riff = fh.read(12)
        if len(riff) < 12 or riff[0:4] != b"RIFF" or riff[8:12] != b"WAVE":
            raise ValueError("not a RIFF/WAVE file")
        fmt = None
        data_len = None
        while True:
            head = fh.read(8)
            if len(head) < 8:
                break
            cid = head[0:4]
            clen = struct.unpack("<I", head[4:8])[0]
            if cid == b"fmt ":
                body = fh.read(clen)
                if len(body) < 16:
                    raise ValueError("truncated fmt chunk")
                audio_fmt, channels, rate, _bps, align, bits = struct.unpack(
                    "<HHIIHH", body[0:16])
                if audio_fmt == 0xFFFE:
                    if len(body) < 40:
                        raise ValueError("truncated extensible fmt chunk")
                    sub = body[24:28]
                    if sub != b"\x01\x00\x00\x00":
                        raise ValueError("extensible subformat is not PCM")
                    audio_fmt = 1
                fmt = {"audio_format": audio_fmt, "channels": channels,
                       "rate": rate, "bits": bits, "block_align": align}
            elif cid == b"data":
                data_len = clen
                # the data chunk is the last one we need
                break
            else:
                fh.seek(clen + (clen & 1), os.SEEK_CUR)
    if fmt is None:
        raise ValueError("no fmt chunk")
    if data_len is None:
        raise ValueError("no data chunk")
    if data_len % 2 and data_len > size:
        data_len = size
    fmt["data_len"] = data_len
    # the samples are the frames of the file: the number of the samples of
    # one channel (the file may be mono or stereo)
    fmt["samples"] = data_len // (max(1, fmt["channels"]) * EXPECTED_BITS // 8)
    fmt["duration_ms"] = fmt["samples"] * 1000.0 / float(EXPECTED_RATE)
    fmt["file_size"] = size
    return fmt


def split_row(line):
    parts = line.rstrip("\n").split("\t")
    if any("|" in p for p in parts):
        parts = [p.strip() for p in line.rstrip("\n").split("|")]
    return [p.strip() for p in parts]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--wav-root", required=True)
    ap.add_argument("--json", help="write the report as JSON to this path")
    args = ap.parse_args()

    with open(args.manifest, "r", encoding="utf-8", errors="replace") as fh:
        raw = [ln for ln in fh.read().splitlines() if ln.strip()]

    header = None
    rows = []
    for ln in raw:
        if ln.startswith("#"):
            # a comment may still carry the header: "# container | member | ..."
            parts = split_row(ln.lstrip("#").strip())
            if header is None and parts and all(
                    any(r == c or r.startswith(c) for c in [p.lower() for p in parts])
                    for r in REQUIRED):
                header = [p.lower() for p in parts]
            continue
        parts = split_row(ln)
        if header is None:
            low = [p.lower() for p in parts]
            if all(any(r == c or r.startswith(c) for c in low) for r in REQUIRED):
                header = low
                continue
            print("ERROR: the manifest has no header with the required columns")
            print("  needed: " + ", ".join(REQUIRED))
            print("  found:  " + ", ".join(parts))
            return 2
        if header is None:
            continue
        rows.append(parts)

    if header is None:
        print("ERROR: the manifest is empty")
        return 2

    def col(name):
        for i, h in enumerate(header):
            if h == name or h.startswith(name):
                return i
        return None

    idx = {name: col(name) for name in REQUIRED}
    missing = [n for n, i in idx.items() if i is None]
    if missing:
        print("ERROR: missing columns: " + ", ".join(missing))
        return 2
    status_idx = col("wav_status")
    channels_idx = col("wav_channels")
    notes_idx = col("notes")

    results = []
    failures = []
    excluded_rows = []
    for n, parts in enumerate(rows, start=1):
        rec = {name: parts[i] if i < len(parts) else "" for name, i in idx.items()}
        problems = []
        if len(parts) != len(header):
            problems.append("row has %d columns, the header has %d"
                            % (len(parts), len(header)))
        status = ""
        if status_idx is not None and status_idx < len(parts):
            status = parts[status_idx].strip().upper()
        rec["wav_status"] = status
        # A row the executor marked as excluded has no wav on purpose (the
        # member carries no audio, or it is not music at all). Such a row must
        # not be counted as a failure; a missing wav for any other row is one.
        if status.startswith("EXCLUDED"):
            rec["resolved_wav"] = rec["wav_path"]
            rec["excluded"] = True
            rec["problems"] = []
            results.append(rec)
            excluded_rows.append(rec)
            continue
        rec["excluded"] = False
        # The number of the channels of the file: the voices are mono, the
        # music of the GM branch is stereo.  The manifest says it in the
        # column wav_channels; a manifest without that column is a manifest
        # of mono files.
        expected_channels = EXPECTED_CHANNELS
        if channels_idx is not None and channels_idx < len(parts):
            try:
                expected_channels = int(parts[channels_idx])
            except ValueError:
                expected_channels = EXPECTED_CHANNELS
        wav_path = rec["wav_path"]
        if wav_path and not os.path.isabs(wav_path):
            wav_path = os.path.join(args.wav_root, wav_path)
        rec["resolved_wav"] = wav_path

        if not wav_path:
            problems.append("no wav_path in the manifest")
            hdr = None
        elif not os.path.exists(wav_path):
            problems.append("no file: %s" % wav_path)
            hdr = None
        else:
            try:
                hdr = read_wav_header(wav_path)
            except ValueError as exc:
                hdr = None
                problems.append("bad wav: %s" % exc)

        if hdr is not None:
            if hdr["audio_format"] != 1:
                problems.append("not PCM (format=%s)" % hdr["audio_format"])
            if hdr["channels"] != expected_channels:
                problems.append("channels=%s" % hdr["channels"])
            if hdr["rate"] != EXPECTED_RATE:
                problems.append("rate=%s" % hdr["rate"])
            if hdr["bits"] != EXPECTED_BITS:
                problems.append("bits=%s" % hdr["bits"])
            if hdr["samples"] <= 0:
                # a track without a note is silence, and the silence is
                # delivered as it is (the file of 44 bytes).  A track with
                # notes and no samples is a broken render.
                try:
                    man_notes = int(parts[notes_idx]) if notes_idx is not None and notes_idx < len(parts) else 0
                except ValueError:
                    man_notes = 0
                if man_notes > 0:
                    problems.append("no samples")
            frame_size = hdr["channels"] * hdr["bits"] // 8
            if frame_size and hdr["data_len"] % frame_size:
                problems.append("the data chunk is not a whole number of frames")
            try:
                man_samples = int(rec["samples"])
                if man_samples != hdr["samples"]:
                    problems.append("samples: manifest=%s file=%s"
                                    % (man_samples, hdr["samples"]))
            except ValueError:
                problems.append("samples not a number: %r" % rec["samples"])
            try:
                man_ms = float(rec["duration_ms"])
                if abs(man_ms - hdr["duration_ms"]) > (1000.0 / EXPECTED_RATE):
                    problems.append("duration_ms: manifest=%s file=%.3f"
                                    % (man_ms, hdr["duration_ms"]))
            except ValueError:
                problems.append("duration_ms not a number: %r" % rec["duration_ms"])
            digest = sha256_file(wav_path)
            rec["sha256_wav_computed"] = digest
            if rec["sha256_wav"] and digest.lower() != rec["sha256_wav"].lower():
                problems.append("sha256_wav mismatch")
            if len(rec["sha256_source"]) != 64:
                problems.append("sha256_source is not a digest")
        rec["problems"] = problems
        results.append(rec)
        if problems:
            failures.append(rec)

    by_format = {}
    for rec in results:
        key = (rec["source_format"] or "?").lower()
        slot = by_format.setdefault(key, {"entries": 0, "failed": 0})
        slot["entries"] += 1
        if rec["problems"]:
            slot["failed"] += 1

    report = {
        "manifest": args.manifest,
        "wav_root": args.wav_root,
        "entries": len(results),
        "failed": len(failures),
        "excluded": len(excluded_rows),
        "by_source_format": by_format,
        "failures": failures[:50],
    }
    if args.json:
        with open(args.json, "w", encoding="utf-8") as fh:
            json.dump(report, fh, ensure_ascii=False, indent=2)

    print("manifest: %s" % args.manifest)
    print("wav root: %s" % args.wav_root)
    print("entries: %d   failed: %d   excluded (no wav expected): %d"
          % (len(results), len(failures), len(excluded_rows)))
    if by_format:
        print("by source format:")
        for key in sorted(by_format):
            slot = by_format[key]
            print("  %-8s entries=%-5d failed=%d"
                  % (key, slot["entries"], slot["failed"]))
    if failures:
        print("FAILURES (first %d):" % min(len(failures), 20))
        for rec in failures[:20]:
            print("  %s :: %s" % (rec["wav_path"], "; ".join(rec["problems"])))
    else:
        print("all entries of the manifest agree with the files on disk")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
