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

Exit codes: 0 ok;  2 the key/gate failed (wrong, corrupt or absent copy);
3 the artifact failed (truncated, corrupt, unknown form) or the host is
big-endian;  1 usage.
"""

import argparse
import hashlib
import mmap
import os
import struct
import sys
import time
import zlib
from array import array

MAGIC = b"LOLFS1\x00\x00"
FORM_OFFSETS = 1
HEADER = struct.Struct("<8sH32sQQI")
HEADER_SIZE = HEADER.size
MASK64 = (1 << 64) - 1
CHUNK = 1 << 20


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


def _stream_hash(path, algo):
    h = algo()
    with open(path, "rb") as f:
        while True:
            b = f.read(CHUNK)
            if not b:
                break
            h.update(b)
    return h


def sha256_file(path):
    return _stream_hash(path, hashlib.sha256).hexdigest()


def md5_file(path):
    return _stream_hash(path, hashlib.md5).hexdigest()


class Dictionary:
    """The whole copy as the pi-fs dictionary: every position of every byte value.

    The index is one count-sorted pass over the dictionary: `starts[v]` is
    the first slot of value v in `pos`, the positions of value v are
    `pos[starts[v]:starts[v+1]]`, in ascending offset order.  The positions
    of a value span the whole body of the dictionary by construction, so the
    uniform selection over them addresses the whole copy, not a prefix.
    """

    def __init__(self, data):
        self.data = data
        counts = [data.count(bytes((v,))) for v in range(256)]
        starts = [0] * 257
        acc = 0
        for v in range(256):
            starts[v] = acc
            acc += counts[v]
        starts[256] = acc
        pos = array("I", bytes(4 * acc))
        fills = starts[:256]
        for o, v in enumerate(data):
            f = fills[v]
            pos[f] = o
            fills[v] = f + 1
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


def load_dictionary(path, expect_sha=None, expect_size=None):
    """Read the copy and gate it against the pin, loudly."""
    size = os.path.getsize(path)
    sha = sha256_file(path)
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
    return Dictionary(data), size, sha


def encode_payload(payload, dic):
    """One uint32 offset per payload byte, uniform over the whole body."""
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
    for i in range(n):
        v = payload[i]
        s0 = starts[v]
        idx = sm((i << 8) | v) % (starts[v + 1] - s0)
        out[i] = pv[v][idx]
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


def decode_payload(key_path, keysha, keysize, paylen, crc, body):
    """Gate on the whole copy first, then read payload[i] = dictionary[offset_i]."""
    if sys.byteorder != "little":
        raise LolFsError(
            "big-endian host: the uint32-LE offsets cannot be read here", 3)
    size = os.path.getsize(key_path)
    sha = sha256_file(key_path)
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
    with open(key_path, "rb") as kf:
        mm = mmap.mmap(kf.fileno(), 0, access=mmap.ACCESS_READ)
        try:
            for i in range(paylen):
                o = offs[i]
                if o >= keysize:
                    raise LolFsError(
                        "offset %d of payload byte %d is outside the "
                        "dictionary (size %d)" % (o, i, keysize), 3)
                out[i] = mm[o]
        finally:
            mm.close()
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
    size = os.path.getsize(path)
    t = time.time()
    sha = sha256_file(path)
    md5 = md5_file(path)
    with open(path, "rb") as f:
        data = f.read()
    counts = [data.count(bytes((v,))) for v in range(256)]
    del data
    present = sum(1 for c in counts if c)
    nonzero = [c for c in counts if c]
    print("dictionary: %s" % path)
    print("size:       %d bytes" % size)
    print("sha256:     %s" % sha)
    print("md5:        %s" % md5)
    print("hash time:  %.2f s" % (time.time() - t))
    print("byte-value census: %d of 256 values present, min count %d, max count %d, mean %.0f"
          % (present, min(nonzero) if nonzero else 0,
             max(counts), sum(counts) / 256.0))
    print("addressing: uint32 covers the whole body: %s (size %d < 2^32)"
          % (size < (1 << 32), size))
    if present != 256:
        missing = [v for v, c in enumerate(counts) if not c]
        print("WARNING: values absent from the dictionary: %s" % missing)
    return 0


def cmd_encode(args):
    t0 = time.time()
    dic, keysize, keysha = load_dictionary(args.key)
    t_idx = time.time()
    with open(args.input, "rb") as f:
        payload = f.read()
    t_read = time.time()
    offsets = encode_payload(payload, dic)
    t_enc = time.time()
    crc = zlib.crc32(payload)
    write_artifact(args.out, keysize, keysha, len(payload), crc, offsets)
    t_done = time.time()
    print("key:        %s (%d bytes, sha256 %s)" % (args.key, keysize, keysha))
    print("payload:    %s (%d bytes)" % (args.input, len(payload)))
    print("artifact:   %s (%d bytes = %d header + 4x payload)"
          % (args.out, HEADER_SIZE + 4 * len(payload), HEADER_SIZE))
    print("crc32:      %08x" % crc)
    print("index:      %.2f s, encode: %.2f s, total: %.2f s"
          % (t_idx - t0, t_enc - t_idx, t_done - t0))
    st = offset_stats(offsets, keysize, args.stats_full)
    if st["count"]:
        print("offsets:    min %d, max %d, mean %.0f (the body is %d bytes)"
              % (st["min"], st["max"], st["mean"], keysize))
        print("coverage:   %s — %d of %d 1-MiB buckets, frac below 1024: %.6f"
              % (st["mode"], st["buckets_covered"], st["buckets_1Mib"],
                 st["frac_below_1024"]))
    return 0


def cmd_decode(args):
    t0 = time.time()
    keysha, keysize, paylen, crc, body = read_artifact(args.input)
    payload = decode_payload(args.key, keysha, keysize, paylen, crc, body)
    with open(args.out, "wb") as f:
        f.write(payload)
    print("payload:    %s (%d bytes, sha256 %s)"
          % (args.out, len(payload), hashlib.sha256(payload).hexdigest()))
    print("pin:        ok (size %d, sha256 %s)" % (keysize, keysha))
    print("crc32:      %08x ok" % crc)
    print("time:       %.2f s" % (time.time() - t0))
    return 0


def cmd_verify(args):
    t0 = time.time()
    keysha, keysize, paylen, crc, body = read_artifact(args.input)
    payload = decode_payload(args.key, keysha, keysize, paylen, crc, body)
    print("artifact:   %s (form %d, payload %d bytes, body %d bytes)"
          % (args.input, FORM_OFFSETS, paylen, len(body)))
    print("pin:        ok (dictionary size %d, sha256 %s)" % (keysize, keysha))
    print("payload:    sha256 %s, crc32 %08x ok"
          % (hashlib.sha256(payload).hexdigest(), crc))
    print("time:       %.2f s" % (time.time() - t0))
    return 0


def main(argv=None):
    if sys.byteorder != "little":
        sys.stderr.write("LOLFS FAIL: big-endian host, the uint32-LE offsets "
                         "cannot be read here\n")
        return 3
    ap = argparse.ArgumentParser(prog="lolfs.py", description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("keyinfo", help="the census of the dictionary")
    p.add_argument("key")
    p.set_defaults(fn=cmd_keyinfo)

    p = sub.add_parser("encode", help="payload -> pi-fs offset-table artifact")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--stats-full", action="store_true",
                   help="the whole-body histogram (default above 16 MiB: a 2-MiB sample)")
    p.set_defaults(fn=cmd_encode)

    p = sub.add_parser("decode", help="artifact -> payload (the copy is the key)")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.add_argument("--out", required=True)
    p.set_defaults(fn=cmd_decode)

    p = sub.add_parser("verify", help="decode into memory, check the pin and the CRC")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.set_defaults(fn=cmd_verify)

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