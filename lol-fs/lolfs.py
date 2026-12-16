#!/usr/bin/env python3
"""LOL-FS: the pi-fs offset-table assembler — the whole GOG copy is the dictionary.

The scheme (lol-fs/README.md, "Encoding", the offset-table form, as ordered
by the operator on 16.12.2026):

  the user's own, currently purchased copy of the game (here: the GOG
  installer `setup_lands_of_lore_-_the_throne_of_chaos_1.02d_(28044).exe`)
  is the dictionary.  Every byte of the payload becomes one 4-byte
  little-endian offset into the WHOLE body of the dictionary — uint32
  addresses 196353632 bytes (< 2^28), so the offsets span the entire copy,
  not a prefix of it.  The encoder picks, for every payload byte, one of
  the positions in the dictionary where that byte value occurs, uniformly
  by a deterministic splitmix64 of (payload index, byte value); the decoder
  reads

      payload[i] = dictionary[offset_i]

  The artifact holds pure coordinates — no literals of the payload — and is
  inert without the dictionary: the offsets have no referent anywhere else.
  The sha256 pin of the dictionary in the header is the integrity gate (a
  wrong or corrupt copy fails loudly), never the key itself ("Never key on
  a digest" — the README).

No sequence search: the dictionary is a compressed installer archive of
high entropy — a random 4-byte sequence is expected 196353632 / 256^4 =
0.046 times in it — so multi-byte matching is useless and every byte stands
alone (the operator, 16.12.2026).  Size is a non-goal (the README): the
artifact is 4x the payload plus the 62-byte header.

Container LOLFS1, all integers little-endian (a big-endian host is refused
loudly at startup):

  magic   8s   b"LOLFS1\\0\\0"
  form    H    1 = offset table (pi-fs), the form of the module.  The
               SHAKE256 full-copy stream form was rejected by the operator
               ruling of 16.12.2026 (lol-fs/README.md, "Encoding"): it looks
               like an ordinary archive, the offset table is the statement.
               Form 2 stays rejected, not reserved.
  keysha  32s  sha256 of the dictionary file
  keysize Q    size of the dictionary file, bytes
  paylen  Q    size of the payload, bytes
  crc32   I    zlib.crc32 of the payload
  body    paylen * 4   the offsets, uint32 LE, every one < keysize

Commands:

  keyinfo  DICTIONARY                    size, sha256, md5, byte-value census
  encode   --key K --in P --out A [--stats-full]
  decode   --key K --in A --out P
  verify   --key K --in A                decode into memory, check pin and CRC
  doctor                                 the environment self-check

Common flags: --quiet (no progress on stderr), --json (one JSON object on
stdout instead of the human text).  Progress bars with ETA go to stderr —
a tty gets the \r bar, a pipe gets a line every 10% — so stdout stays clean
for data and logs.

Exit codes: 0 ok;  2 the key/gate failed (wrong, corrupt or absent copy);
3 the artifact failed (truncated, corrupt, unknown form) or the host is
big-endian;  1 usage.
"""

import argparse
import hashlib
import json
import mmap
import os
import shutil
import struct
import sys
import time
import zlib
from array import array

LOLFS_VERSION = "1.0.0"

MAGIC = b"LOLFS1\x00\x00"
FORM_OFFSETS = 1
HEADER = struct.Struct("<8sH32sQQI")
HEADER_SIZE = HEADER.size
MASK64 = (1 << 64) - 1
CHUNK = 1 << 20
FILL_CHUNK = 32 << 20


class LolFsError(Exception):
    """A loud failure: the message says what is wrong and with which numbers."""

    def __init__(self, message, code):
        super().__init__(message)
        self.code = code


def splitmix64(x):
    """The deterministic 64-bit mixer of the offset selection (no state)."""
    x = (x + 0x9E3779B97F4A7C15) & MASK64
    z = x
    z = ((z ^ (z >> 30)) * 0xBF58476D1CE4E5B9) & MASK64
    z = ((z ^ (z >> 27)) * 0x94D049BB133111EB) & MASK64
    return z ^ (z >> 31)


# ------------------------------------------------------------ progress bar

def human(n):
    """Bytes to a short human string."""
    n = float(n)
    for unit in ("B", "KiB", "MiB", "GiB"):
        if n < 1024.0 or unit == "GiB":
            return ("%d B" % n) if unit == "B" else ("%.1f %s" % (n, unit))
        n /= 1024.0


def fmt_eta(sec):
    """Seconds to H:MM:SS or M:SS."""
    sec = int(max(sec, 0))
    h, r = divmod(sec, 3600)
    m, s = divmod(r, 60)
    return "%d:%02d:%02d" % (h, m, s) if h else "%d:%02d" % (m, s)


class Progress:
    """The progress bar with ETA — stderr only, stdout stays clean.

    A tty gets the \r line (bar, percent, done/total, rate, ETA); a pipe
    gets a line every 10% so the logs of the stand keep the progression.
    --quiet disables it; total 0 disables it (nothing to measure).
    """

    BAR = 28

    def __init__(self, total, label, quiet=False, stream=None):
        self.total = max(int(total), 0)
        self.label = label
        self.stream = stream if stream is not None else sys.stderr
        self.tty = self.stream.isatty()
        self.enabled = (not quiet) and self.total > 0
        self.start = time.time()
        self.done = 0
        self.last_step = -1
        if self.enabled and self.tty:
            self._draw(0.0, 0.0)

    def update(self, done):
        if not self.enabled:
            return
        self.done = done
        el = max(time.time() - self.start, 1e-9)
        rate = done / el
        eta = (self.total - done) / rate if rate > 0 else 0.0
        if self.tty:
            self._draw(rate, eta)
        else:
            step = (done * 10) // self.total if self.total else 10
            if step > self.last_step or done >= self.total:
                self.last_step = step
                self._line(rate, eta)

    def finish(self, note=""):
        if not self.enabled:
            return
        el = time.time() - self.start
        rate = self.done / el if el > 0 else 0.0
        msg = "%s: %s of %s in %.2f s (%s/s)" % (
            self.label, human(self.done), human(self.total), el, human(rate))
        if note:
            msg += " — " + note
        if self.tty:
            self.stream.write("\r" + " " * (self.BAR + 80) + "\r")
        self.stream.write(msg + "\n")
        self.stream.flush()

    def _fmt(self, rate, eta):
        pct = (self.done * 100.0 / self.total) if self.total else 100.0
        filled = int(pct * self.BAR / 100.0)
        return "%s [%s%s] %5.1f%% %s/%s %s/s ETA %s" % (
            self.label,
            "#" * filled, "." * (self.BAR - filled),
            pct, human(self.done), human(self.total), human(rate), fmt_eta(eta))

    def _draw(self, rate, eta):
        self.stream.write("\r" + self._fmt(rate, eta))
        self.stream.flush()

    def _line(self, rate, eta):
        self.stream.write(self._fmt(rate, eta) + "\n")
        self.stream.flush()


# ------------------------------------------------------------------- hashing

def _stream_hash(path, algo, progress=None):
    h = algo()
    done = 0
    with open(path, "rb") as f:
        while True:
            b = f.read(CHUNK)
            if not b:
                break
            h.update(b)
            done += len(b)
            if progress is not None:
                progress.update(done)
    return h


def sha256_file(path, progress=None):
    return _stream_hash(path, hashlib.sha256, progress).hexdigest()


def md5_file(path, progress=None):
    return _stream_hash(path, hashlib.md5, progress).hexdigest()


# ---------------------------------------------------------------- dictionary

class Dictionary:
    """The whole copy as the pi-fs dictionary: every position of every byte value.

    The index is one count-sorted pass over the dictionary: `starts[v]` is
    the first slot of value v in `pos`, the positions of value v are
    `pos[starts[v]:starts[v+1]]`, in ascending offset order.  The positions
    of a value span the whole body of the dictionary by construction, so the
    uniform selection over them addresses the whole copy, not a prefix.
    """

    def __init__(self, data, quiet=False, timings=None):
        t = timings if timings is not None else {}
        self.data = data
        n = len(data)
        t0 = time.time()
        counts = [0] * 256
        p = Progress(256, "census: byte values", quiet)
        for v in range(256):
            counts[v] = data.count(bytes((v,)))
            p.update(v + 1)
        p.finish()
        t["census_s"] = time.time() - t0
        starts = [0] * 257
        acc = 0
        for v in range(256):
            starts[v] = acc
            acc += counts[v]
        starts[256] = acc
        t0 = time.time()
        pos = array("I", bytes(4 * acc))
        fills = starts[:256]
        p = Progress(n, "index: positions of every value", quiet)
        if quiet:
            # one pass, no chunk arithmetic when nothing is measured
            for o, v in enumerate(data):
                f = fills[v]
                pos[f] = o
                fills[v] = f + 1
        else:
            mv = memoryview(data)
            for base in range(0, n, FILL_CHUNK):
                end = min(base + FILL_CHUNK, n)
                for o, v in enumerate(mv[base:end]):
                    f = fills[v]
                    pos[f] = base + o
                    fills[v] = f + 1
                p.update(end)
        p.finish("%d positions" % acc)
        t["index_s"] = time.time() - t0
        self.starts = starts
        self.counts = counts
        self.pos = pos
        # zero-copy views per value
        self.pv = [memoryview(pos)[starts[v]:starts[v + 1]] for v in range(256)]

    def census(self):
        present = sum(1 for c in self.counts if c)
        nonzero = [c for c in self.counts if c]
        return {
            "values_present": present,
            "min_count": min(nonzero) if nonzero else 0,
            "max_count": max(self.counts),
        }


def load_dictionary(path, expect_sha=None, expect_size=None, quiet=False,
                    timings=None):
    """Read the copy and gate it against the pin, loudly."""
    t = timings if timings is not None else {}
    size = os.path.getsize(path)
    t0 = time.time()
    p = Progress(size, "pin: sha256 of the copy", quiet)
    sha = sha256_file(path, progress=p)
    p.finish()
    t["hash_s"] = time.time() - t0
    if expect_sha is not None and sha != expect_sha:
        raise LolFsError(
            "the dictionary is not the pinned copy: sha256 %s, the pin says %s"
            % (sha, expect_sha), 2)
    if expect_size is not None and size != expect_size:
        raise LolFsError(
            "the dictionary is not the pinned copy: size %d, the pin says %d"
            % (size, expect_size), 2)
    with open(path, "rb") as f:
        data = f.read()
    t["read_s"] = time.time() - t0 - t["hash_s"]
    dic = Dictionary(data, quiet=quiet, timings=t)
    return dic, size, sha


def encode_payload(payload, dic, quiet=False, timings=None):
    """One uint32 offset per payload byte, uniform over the whole body."""
    t = timings if timings is not None else {}
    n = len(payload)
    absent = sorted(v for v in set(payload)
                    if dic.starts[v + 1] == dic.starts[v])
    if absent:
        raise LolFsError(
            "byte value(s) absent from the dictionary: %s — the payload "
            "cannot be encoded with this copy" % absent, 2)
    out = array("I", bytes(4 * n))
    starts = dic.starts
    pv = dic.pv
    sm = splitmix64
    t0 = time.time()
    if quiet:
        for i in range(n):
            v = payload[i]
            s0 = starts[v]
            idx = sm((i << 8) | v) % (starts[v + 1] - s0)
            out[i] = pv[v][idx]
    else:
        p = Progress(n, "encode: one offset per byte", quiet)
        for base in range(0, n, 1 << 20):
            end = min(base + (1 << 20), n)
            for j in range(base, end):
                v = payload[j]
                s0 = starts[v]
                idx = sm((j << 8) | v) % (starts[v + 1] - s0)
                out[j] = pv[v][idx]
            p.update(end)
        p.finish()
    t["encode_s"] = time.time() - t0
    return out


def write_artifact(path, dic_size, keysha, paylen, crc, offsets):
    with open(path, "wb") as f:
        f.write(HEADER.pack(MAGIC, FORM_OFFSETS, bytes.fromhex(keysha),
                            dic_size, paylen, crc))
        offsets.tofile(f)


def read_artifact(path):
    with open(path, "rb") as f:
        head = f.read(HEADER_SIZE)
        if len(head) < HEADER_SIZE:
            raise LolFsError(
                "the artifact is truncated: the header holds %d of %d bytes"
                % (len(head), HEADER_SIZE), 3)
        magic, form, keysha, keysize, paylen, crc = HEADER.unpack(head)
        if magic != MAGIC:
            raise LolFsError("not a LOL-FS artifact: magic %r" % (magic,), 3)
        if form != FORM_OFFSETS:
            raise LolFsError(
                "unknown form %d (only form %d, the offset table, is written)"
                % (form, FORM_OFFSETS), 3)
        body = f.read(paylen * 4)
        if len(body) != paylen * 4:
            raise LolFsError(
                "the artifact is truncated: the body holds %d of %d bytes"
                % (len(body), paylen * 4), 3)
        if f.read(1):
            raise LolFsError("trailing bytes after the body", 3)
    return keysha.hex(), keysize, paylen, crc, body


def decode_payload(key_path, keysha, keysize, paylen, crc, body,
                   quiet=False, timings=None):
    """Gate on the whole copy first, then read payload[i] = dictionary[offset_i]."""
    t = timings if timings is not None else {}
    if sys.byteorder != "little":
        raise LolFsError(
            "big-endian host: the uint32-LE offsets cannot be read here", 3)
    t0 = time.time()
    size = os.path.getsize(key_path)
    p = Progress(size, "gate: sha256 of the copy", quiet)
    sha = sha256_file(key_path, progress=p)
    p.finish()
    t["gate_s"] = time.time() - t0
    if size != keysize or sha != keysha:
        raise LolFsError(
            "the key is not the pinned copy: size %d sha256 %s; the artifact "
            "pins size %d sha256 %s" % (size, sha, keysize, keysha), 2)
    offs = memoryview(body).cast("I")
    if len(offs) != paylen:
        raise LolFsError(
            "the body holds %d offsets, the header says %d"
            % (len(offs), paylen), 3)
    out = bytearray(paylen)
    t0 = time.time()
    with open(key_path, "rb") as kf:
        mm = mmap.mmap(kf.fileno(), 0, access=mmap.ACCESS_READ)
        try:
            if quiet:
                for i in range(paylen):
                    o = offs[i]
                    if o >= keysize:
                        raise LolFsError(
                            "offset %d of payload byte %d is outside the "
                            "dictionary (size %d)" % (o, i, keysize), 3)
                    out[i] = mm[o]
            else:
                p = Progress(paylen, "decode: copy[offset] per byte", quiet)
                for base in range(0, paylen, 1 << 20):
                    end = min(base + (1 << 20), paylen)
                    for j in range(base, end):
                        o = offs[j]
                        if o >= keysize:
                            raise LolFsError(
                                "offset %d of payload byte %d is outside the "
                                "dictionary (size %d)" % (o, j, keysize), 3)
                        out[j] = mm[o]
                    p.update(end)
                p.finish()
        finally:
            mm.close()
    t["gather_s"] = time.time() - t0
    got = zlib.crc32(bytes(out))
    if got != crc:
        raise LolFsError(
            "CRC mismatch: the payload read is %08x, the artifact pins %08x — "
            "the dictionary is not the copy the encoder used, or the artifact "
            "is corrupt" % (got, crc), 3)
    return bytes(out)


def offset_stats(offsets, keysize, full):
    """min/max/mean of the offsets; with `full` the 1 MiB-bucket histogram
    proving the offsets span the whole body (above 16 MiB offsets the first
    and the last 1 MiB are sampled and the mode is said)."""
    n = len(offsets)
    st = {"count": n}
    if n == 0:
        return st
    st["min"] = min(offsets)
    st["max"] = max(offsets)
    st["mean"] = sum(offsets) / n
    if full or n <= (16 << 20):
        sample, mode = offsets, "full"
    else:
        sample = list(offsets[:1 << 20]) + list(offsets[-(1 << 20):])
        mode = "sample-2MiB"
    buckets = (keysize >> 20) + 1
    hist = [0] * buckets
    below1024 = 0
    for o in sample:
        hist[o >> 20] += 1
        if o < 1024:
            below1024 += 1
    st["mode"] = mode
    st["buckets_1Mib"] = buckets
    st["buckets_covered"] = sum(1 for c in hist if c)
    st["frac_below_1024"] = below1024 / len(sample)
    return st


# ---------------------------------------------------------------- commands

def cmd_keyinfo(args):
    path = args.key
    quiet, as_json = args.quiet, args.json
    size = os.path.getsize(path)
    t = {}
    t0 = time.time()
    p = Progress(size, "keyinfo: sha256", quiet)
    sha = sha256_file(path, progress=p)
    p.finish()
    t["sha256_s"] = time.time() - t0
    t0 = time.time()
    md5 = md5_file(path)
    t["md5_s"] = time.time() - t0
    with open(path, "rb") as f:
        data = f.read()
    counts = [data.count(bytes((v,))) for v in range(256)]
    del data
    present = sum(1 for c in counts if c)
    nonzero = [c for c in counts if c]
    census = {
        "values_present": present,
        "min_count": min(nonzero) if nonzero else 0,
        "max_count": max(counts),
        "mean_count": sum(counts) / 256.0,
    }
    result = {
        "command": "keyinfo",
        "path": path,
        "size": size,
        "sha256": sha,
        "md5": md5,
        "census": census,
        "uint32_covers_body": size < (1 << 32),
        "timings_s": {k: round(v, 2) for k, v in t.items()},
    }
    if as_json:
        print(json.dumps(result))
        return 0
    print("dictionary: %s" % path)
    print("size:       %d bytes" % size)
    print("sha256:     %s" % sha)
    print("md5:        %s" % md5)
    print("hash time:  %.2f s" % (t["sha256_s"] + t["md5_s"]))
    print("byte-value census: %d of 256 values present, min count %d, max count %d, mean %.0f"
          % (present, census["min_count"], census["max_count"],
             census["mean_count"]))
    print("addressing: uint32 covers the whole body: %s (size %d < 2^32)"
          % (size < (1 << 32), size))
    if present != 256:
        missing = [v for v, c in enumerate(counts) if not c]
        print("WARNING: values absent from the dictionary: %s" % missing)
    return 0


def cmd_encode(args):
    quiet, as_json = args.quiet, args.json
    t = {}
    t0 = time.time()
    dic, keysize, keysha = load_dictionary(args.key, quiet=quiet, timings=t)
    with open(args.input, "rb") as f:
        payload = f.read()
    offsets = encode_payload(payload, dic, quiet=quiet, timings=t)
    crc = zlib.crc32(payload)
    t0w = time.time()
    write_artifact(args.out, keysize, keysha, len(payload), crc, offsets)
    t["write_s"] = time.time() - t0w
    total = time.time() - t0
    st = offset_stats(offsets, keysize, args.stats_full)
    result = {
        "command": "encode",
        "key": {"path": args.key, "size": keysize, "sha256": keysha},
        "payload": {"path": args.input, "size": len(payload),
                    "crc32": "%08x" % crc},
        "artifact": {"path": args.out,
                     "size": HEADER_SIZE + 4 * len(payload)},
        "offsets": st,
        "timings_s": {k: round(v, 2) for k, v in t.items() if k != "total_s"},
        "total_s": round(total, 2),
    }
    if as_json:
        print(json.dumps(result))
        return 0
    print("key:        %s (%d bytes, sha256 %s)" % (args.key, keysize, keysha))
    print("payload:    %s (%d bytes)" % (args.input, len(payload)))
    print("artifact:   %s (%d bytes = %d header + 4x payload)"
          % (args.out, HEADER_SIZE + 4 * len(payload), HEADER_SIZE))
    print("crc32:      %08x" % crc)
    print("index:      %.2f s, encode: %.2f s, total: %.2f s"
          % (t.get("census_s", 0) + t.get("index_s", 0),
             t.get("encode_s", 0), total))
    if st["count"]:
        print("offsets:    min %d, max %d, mean %.0f (the body is %d bytes)"
              % (st["min"], st["max"], st["mean"], keysize))
        print("coverage:   %s — %d of %d 1-MiB buckets, frac below 1024: %.6f"
              % (st["mode"], st["buckets_covered"], st["buckets_1Mib"],
                 st["frac_below_1024"]))
    return 0


def cmd_decode(args):
    quiet, as_json = args.quiet, args.json
    t = {}
    t0 = time.time()
    keysha, keysize, paylen, crc, body = read_artifact(args.input)
    payload = decode_payload(args.key, keysha, keysize, paylen, crc, body,
                             quiet=quiet, timings=t)
    with open(args.out, "wb") as f:
        f.write(payload)
    total = time.time() - t0
    psha = hashlib.sha256(payload).hexdigest()
    result = {
        "command": "decode",
        "payload": {"path": args.out, "size": len(payload), "sha256": psha},
        "pin": {"size": keysize, "sha256": keysha},
        "crc32": "%08x" % crc,
        "timings_s": {k: round(v, 2) for k, v in t.items()},
        "total_s": round(total, 2),
    }
    if as_json:
        print(json.dumps(result))
        return 0
    print("payload:    %s (%d bytes, sha256 %s)" % (args.out, len(payload), psha))
    print("pin:        ok (size %d, sha256 %s)" % (keysize, keysha))
    print("crc32:      %08x ok" % crc)
    print("time:       %.2f s" % total)
    return 0


def cmd_verify(args):
    quiet, as_json = args.quiet, args.json
    t = {}
    t0 = time.time()
    keysha, keysize, paylen, crc, body = read_artifact(args.input)
    payload = decode_payload(args.key, keysha, keysize, paylen, crc, body,
                             quiet=quiet, timings=t)
    total = time.time() - t0
    psha = hashlib.sha256(payload).hexdigest()
    result = {
        "command": "verify",
        "artifact": args.input,
        "form": FORM_OFFSETS,
        "payload": {"size": paylen, "sha256": psha, "crc32": "%08x" % crc},
        "pin": {"size": keysize, "sha256": keysha},
        "timings_s": {k: round(v, 2) for k, v in t.items()},
        "total_s": round(total, 2),
    }
    if as_json:
        print(json.dumps(result))
        return 0
    print("artifact:   %s (form %d, payload %d bytes, body %d bytes)"
          % (args.input, FORM_OFFSETS, paylen, len(body)))
    print("pin:        ok (dictionary size %d, sha256 %s)" % (keysize, keysha))
    print("payload:    sha256 %s, crc32 %08x ok" % (psha, crc))
    print("time:       %.2f s" % total)
    return 0


def cmd_doctor(args):
    """The environment self-check: the interpreter, the host, the tools."""
    rows = []

    def row(name, ok, detail, fatal=True):
        rows.append((name, ok, detail, fatal))

    row("python >= 3.8", sys.version_info >= (3, 8), sys.version.split()[0])
    row("little-endian host", sys.byteorder == "little", sys.byteorder)
    for mod in ("hashlib", "mmap", "struct", "zlib", "array", "json"):
        try:
            __import__(mod)
            row("module %s" % mod, True, "ok")
        except ImportError as e:
            row("module %s" % mod, False, str(e))
    ix = shutil.which("innoextract")
    row("innoextract (the GOG extract path)", ix is not None,
        ix or "not on PATH — needed only for `extract` from a GOG installer",
        fatal=False)
    row("index memory", True,
        "4 bytes per byte of the copy (the 196353632-byte copy -> 749 MiB)")
    row("artifact size", True, "4x the payload + %d bytes (a non-goal)"
        % HEADER_SIZE)
    bad = 0
    for name, ok, detail, fatal in rows:
        tag = "ok" if ok else ("FAIL" if fatal else "warn")
        print("[%s] %s: %s" % (tag, name, detail))
        if not ok and fatal:
            bad += 1
    print("doctor: %d fatal problems" % bad)
    return 0 if bad == 0 else 1


# --------------------------------------------------------------------- main

def main(argv=None):
    if sys.byteorder != "little":
        sys.stderr.write("LOLFS FAIL: big-endian host, the uint32-LE offsets "
                         "cannot be read here\n")
        return 3
    ap = argparse.ArgumentParser(
        prog="lolfs.py",
        description=__doc__.splitlines()[0],
        formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--version", action="version",
                    version="lolfs %s" % LOLFS_VERSION)
    sub = ap.add_subparsers(dest="cmd", required=True)

    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("--quiet", action="store_true",
                        help="no progress bar on stderr")
    common.add_argument("--json", action="store_true",
                        help="one JSON object on stdout, no human text")

    p = sub.add_parser("keyinfo", parents=[common],
                       help="the census of the dictionary")
    p.add_argument("key")
    p.set_defaults(fn=cmd_keyinfo)

    p = sub.add_parser("encode", parents=[common],
                       help="payload -> pi-fs offset-table artifact")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--stats-full", action="store_true",
                   help="the whole-body histogram (default above 16 MiB: a 2-MiB sample)")
    p.set_defaults(fn=cmd_encode)

    p = sub.add_parser("decode", parents=[common],
                       help="artifact -> payload (the copy is the key)")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.add_argument("--out", required=True)
    p.set_defaults(fn=cmd_decode)

    p = sub.add_parser("verify", parents=[common],
                       help="decode into memory, check the pin and the CRC")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.set_defaults(fn=cmd_verify)

    p = sub.add_parser("doctor", help="the environment self-check")
    p.set_defaults(fn=cmd_doctor)

    args = ap.parse_args(argv)
    try:
        return args.fn(args)
    except LolFsError as e:
        sys.stderr.write("LOLFS FAIL (code %d): %s\n" % (e.code, e))
        return e.code
    except OSError as e:
        sys.stderr.write("LOLFS FAIL (code 3): %s\n" % e)
        return 3


if __name__ == "__main__":
    sys.exit(main())