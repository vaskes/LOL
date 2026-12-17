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
artifact is 4x the payload plus the 94-byte header.

Container LOLFS2, all integers little-endian (a big-endian host is refused
loudly at startup).  The legacy LOLFS1 — a 62-byte header, no payload sha256 —
is still read; new artifacts are LOLFS2:

  magic   8s   b"LOLFS2\\x00\\x00"  (the ASCII "LOLFS2" then two NUL bytes)
  form    H    1 = offset table (pi-fs), the form of the module.  The
               SHAKE256 full-copy stream form was rejected by the operator
               ruling of 16.12.2026 (lol-fs/README.md, "Encoding"): it looks
               like an ordinary archive, the offset table is the statement.
               Form 2 stays rejected, not reserved.
  keysha  32s  sha256 of the dictionary file
  keysize Q    size of the dictionary file, bytes
  paylen  Q    size of the payload, bytes
  crc32   I    zlib.crc32 of the payload
  paysha  32s  sha256 of the payload (LOLFS2; the legacy LOLFS1 has none)
  body    paylen * 4   the offsets, uint32 LE, every one < keysize

Commands:

  keyinfo  DICTIONARY                    size, sha256, md5, byte-value census
  encode   --key K --in P --out A [--stats-full]
  decode   --key K --in A --out P
  verify   --key K --in A                decode into memory, check pin and CRC
  extract  SOURCE --out DIR [--kind auto|gog|iso|dir] [--pin SHA|--manifest M]
                                         the copy -> the asset tree: a GOG
                                         installer (innoextract -> GAME.DAT ->
                                         ISO 9660), an ISO 9660 image (the
                                         retail CD), or a directory (an EA App
                                         install); the freshness gate runs
                                         first when a pin is given
  manifest build --key K --out M [--extracted DIR] [--artifact A ...]
                                         the copy pin, the per-asset CRC of a
                                         tree, the artifact headers
  manifest verify --manifest M [--key K] [--root DIR] [--artifacts-root DIR]
                                         re-check the copy pin, the assets and
                                         the artifacts; the assets resolve
                                         under --root, the named artifacts under
                                         --artifacts-root (default: the
                                         manifest's directory), so a published
                                         manifest verifies on any machine;
                                         rc 2 with the problems
  gate     KEY --pin SHA|--manifest M   the freshness gate: the copy must be
                                         the pinned current one (the README's
                                         stale-mirror lockout)
  rebuild  --key NEW --manifest OLD --payloads DIR --out DIR --manifest-out M
                                         the maintainer's rebuild on a GOG
                                         installer change: the gate against the
                                         old pin, the fresh extraction, the
                                         re-encode of every payload, the new
                                         manifest; publishing stays external
  doctor                                 the environment self-check

Common flags: --quiet (no progress on stderr), --json (one JSON object on
stdout instead of the human text).  Progress bars with ETA go to stderr —
a tty gets the \r bar, a pipe gets a line every 10% — so stdout stays clean
for data and logs.

Exit codes: 0 ok;  2 the key/gate failed (wrong, corrupt or absent copy);
3 the artifact failed (truncated, corrupt, unknown form, header bomb) or the
host is big-endian;  1 usage (including a --pin / manifest pin contradiction);
130 interrupted (KeyboardInterrupt).
"""

import argparse
import hashlib
import json
import mmap
import os
import re
import shutil
import struct
import subprocess
import sys
import time
import traceback
import zlib
from array import array

LOLFS_VERSION = "1.1.2"

MAGIC = b"LOLFS2\x00\x00"          # the format `encode` writes: the header
                                   # carries the payload sha256 (stronger
                                   # accidental-corruption detection than the
                                   # CRC32 alone; the manifest's file_sha256
                                   # remains the tamper check)
MAGIC_LEGACY = b"LOLFS1\x00\x00"   # the old format, still read (no payload sha256)
FORM_OFFSETS = 1
HEADER = struct.Struct("<8sH32sQQI32s")       # LOLFS2: + the payload sha256 (32s)
HEADER_SIZE = HEADER.size                      # 94
HEADER_LEGACY = struct.Struct("<8sH32sQQI")   # LOLFS1 (62 bytes, no payload sha256)
HEADER_SIZE_LEGACY = HEADER_LEGACY.size        # 62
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


# Optional numpy acceleration.  The module stays stdlib-only: numpy is used
# when it is importable, the pure-Python path is the fallback and the
# reference.  The vectorised splitmix64 below does the exact same mod-2^64
# arithmetic (add / xor / right-shift / multiply), so the offsets come out
# byte-identical — the equivalence test pins it and the golden hash is
# unchanged either way.  Measured on the stand (numpy 2.5.4, the real 196 MB
# copy): encode ~8x faster (2.9 -> 24 MiB/s on a 32 MiB payload), the gather
# and the uint64 modulo are memory-bound, so it is ~one order of magnitude,
# not the two-to-three the early note guessed.
try:
    import numpy as _np
except ImportError:
    _np = None

NUMPY_CHUNK = 1 << 20  # 1 MiB: the uint64 temporaries are ~8x the chunk (and
# there are several live at once), so the chunk is kept at the same 1 MiB as
# the pure path to hold the peak RSS down; numpy is still efficient on 1M-element
# arrays and the per-chunk overhead is negligible against the vectorised work


def _sm64_np(x):
    """splitmix64 vectorised over a uint64 array — bit-identical to the scalar
    splitmix64 (verified against 1M random inputs, 0 mismatches)."""
    x = x + _np.uint64(0x9E3779B97F4A7C15)
    z = x
    z = (z ^ (z >> _np.uint64(30))) * _np.uint64(0xBF58476D1CE4E5B9)
    z = (z ^ (z >> _np.uint64(27))) * _np.uint64(0x94D049BB133111EB)
    return z ^ (z >> _np.uint64(31))


def _np_dict(dic):
    """The numpy views of the dictionary index, built once: starts (u64, 257),
    counts (u64, 256), and pos as a read-only uint32 view of the same buffer
    (no second copy of the 4-bytes-per-byte index)."""
    starts = _np.array(dic.starts, dtype=_np.uint64)
    counts = _np.diff(starts)
    pos = _np.frombuffer(dic.pos, dtype=_np.uint32)
    pos.flags.writeable = False  # F4: a true read-only view of the index buffer
    return starts, counts, pos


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
        self._last = ""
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
            if step > self.last_step:
                # the 100% line is left to finish() — no double line at the end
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
            # clear exactly the last drawn line (a fixed pad left a tail when
            # the bar line was longer than the pad — the operator's review)
            self.stream.write("\r" + " " * (len(self._last) + 1) + "\r")
        self.stream.write(msg + "\n")
        self.stream.flush()

    def _fmt(self, rate, eta):
        pct = (self.done * 100.0 / self.total) if self.total else 100.0
        filled = min(int(pct * self.BAR / 100.0), self.BAR)
        return "%s [%s%s] %5.1f%% %s/%s %s/s ETA %s" % (
            self.label,
            "#" * filled, "." * (self.BAR - filled),
            pct, human(self.done), human(self.total), human(rate), fmt_eta(eta))

    def _draw(self, rate, eta):
        self._last = self._fmt(rate, eta)
        self.stream.write("\r" + self._last)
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
        self.size = len(data)
        self.sha = None  # set by load_dictionary (the pin of the copy)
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
        # no transient bytes(4*acc): the array is allocated zeroed directly
        pos = array("I", [0]) * acc if acc else array("I")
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
    dic.sha = sha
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


def _atomic_write(path, data):
    """Write `path` atomically: a temp file, an fsync, then os.replace — a
    crash mid-write never leaves a half file that passes the header check."""
    d = os.path.dirname(os.path.abspath(path))
    tmp = path + ".tmp%d" % os.getpid()
    try:
        with open(tmp, "wb") as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            try:
                os.unlink(tmp)
            except OSError:
                pass


def write_artifact(path, dic_size, keysha, paylen, crc, paysha, offsets):
    head = HEADER.pack(MAGIC, FORM_OFFSETS, bytes.fromhex(keysha),
                       dic_size, paylen, crc, paysha)
    d = os.path.dirname(os.path.abspath(path))
    tmp = path + ".tmp%d" % os.getpid()
    try:
        with open(tmp, "wb") as f:
            f.write(head)
            offsets.tofile(f)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            try:
                os.unlink(tmp)
            except OSError:
                pass


def _read_header(path):
    """The artifact header and the size sanity that defeats the header bomb:
    the file size is checked against the header's paylen BEFORE any body is
    read, so a tiny file claiming paylen = 2^40 fails loudly (rc 3) with no
    allocation and no traceback.  Handles both LOLFS2 (the header carries the
    payload sha256) and the legacy LOLFS1 (no payload sha256).  Returns
    (keysha_hex, keysize, paylen, crc, paysha_bytes_or_None)."""
    with open(path, "rb") as f:
        probe = f.read(8)
        if len(probe) < 8:
            raise LolFsError(
                "the artifact is truncated: the header holds %d of 8 bytes"
                % len(probe), 3)
        if probe == MAGIC:
            hsize, hdr = HEADER_SIZE, HEADER
        elif probe == MAGIC_LEGACY:
            hsize, hdr = HEADER_SIZE_LEGACY, HEADER_LEGACY
        else:
            raise LolFsError("not a LOL-FS artifact: magic %r" % (probe,), 3)
        f.seek(0)
        head = f.read(hsize)
        if len(head) < hsize:
            raise LolFsError(
                "the artifact is truncated: the header holds %d of %d bytes"
                % (len(head), hsize), 3)
        fields = hdr.unpack(head)
        form, keysha, keysize, paylen, crc = fields[1:6]
        paysha = fields[6] if hdr is HEADER else None
        if form != FORM_OFFSETS:
            raise LolFsError(
                "unknown form %d (only form %d, the offset table, is written)"
                % (form, FORM_OFFSETS), 3)
        expected = hsize + paylen * 4
        actual = os.path.getsize(path)
        if actual != expected:
            raise LolFsError(
                "the artifact is malformed: the header says %d payload bytes "
                "(the body must be %d bytes, the file %d), the file is %d "
                "bytes" % (paylen, paylen * 4, expected, actual), 3)
    return keysha.hex(), keysize, paylen, crc, paysha


def read_artifact(path):
    keysha, keysize, paylen, crc, paysha = _read_header(path)
    hsize = HEADER_SIZE if paysha is not None else HEADER_SIZE_LEGACY
    with open(path, "rb") as f:
        f.seek(hsize)
        body = f.read(paylen * 4)
    if len(body) != paylen * 4:
        raise LolFsError(
            "the artifact is truncated: the body holds %d of %d bytes"
            % (len(body), paylen * 4), 3)
    return keysha, keysize, paylen, crc, paysha, body


def decode_payload(key_path, keysha, keysize, paylen, crc, body, paysha=None,
                   quiet=False, timings=None):
    """Gate on the whole copy first, then read payload[i] = dictionary[offset_i].
    `paysha` (the LOLFS2 header pin) is checked against the decoded payload when
    given, so this path carries the same integrity guarantee as decode_stream."""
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
    if paysha is not None:
        psha = hashlib.sha256(bytes(out)).digest()
        if psha != paysha:
            raise LolFsError(
                "the payload sha256 is %s, the artifact pins %s — the payload "
                "is corrupt (LOLFS2)" % (psha.hex(), paysha.hex()), 3)
    return bytes(out)


def encode_stream(payload_path, dic, out_path, quiet=False, timings=None):
    """Stream-encode one payload file with bounded RAM: the dictionary index
    is built once (4 bytes per byte of the copy — the one large allocation),
    the payload is read and encoded in 1 MiB chunks, the CRC is computed
    inline, the offsets are appended chunk by chunk, and the header is
    reserved and written last.  The artifact goes to a temp file, fsync-ed,
    then os.replace-d into place (atomic).  Returns the offset stats dict
    (min/max/mean, the 1 MiB-bucket histogram, the fraction below 1024),
    computed incrementally in the same pass."""
    t = timings if timings is not None else {}
    size = os.path.getsize(payload_path)
    # fail fast on the values the dictionary does not hold (one cheap pass)
    present = set()
    with open(payload_path, "rb") as f:
        while True:
            chunk = f.read(CHUNK)
            if not chunk:
                break
            present.update(chunk)
    absent = sorted(v for v in present if dic.starts[v + 1] == dic.starts[v])
    if absent:
        raise LolFsError(
            "byte value(s) absent from the dictionary: %s — the payload "
            "cannot be encoded with this copy" % absent, 2)
    starts = dic.starts
    pv = dic.pv
    sm = splitmix64
    keysize = dic.size
    nbuckets = (keysize >> 20) + 1
    use_np = _np is not None
    if use_np:
        starts_np, counts_np, pos_np = _np_dict(dic)
        hist = _np.zeros(nbuckets, dtype=_np.int64)
        rd = NUMPY_CHUNK
    else:
        hist = [0] * nbuckets
        rd = CHUNK
    st_min = None
    st_max = None
    st_sum = 0
    below1024 = 0
    crc = 0
    ph = hashlib.sha256()  # the payload sha256 for the LOLFS2 header
    n = 0
    t0 = time.time()
    tmp = out_path + ".tmp%d" % os.getpid()
    try:
        with open(tmp, "wb") as fo:
            fo.write(b"\x00" * HEADER_SIZE)  # the header is reserved, written last
            with open(payload_path, "rb") as fi:
                p = None if quiet else Progress(size, "encode: one offset per byte", quiet)
                while True:
                    chunk = fi.read(rd)
                    if not chunk:
                        break
                    crc = zlib.crc32(chunk, crc)
                    ph.update(chunk)
                    m = len(chunk)
                    if use_np and m:
                        # vectorised: the same splitmix64((i<<8)|v) % count(v)
                        # selection over the whole chunk at once, byte-identical
                        # to the scalar loop below (the equivalence test pins it)
                        values = _np.frombuffer(chunk, dtype=_np.uint8).astype(_np.uint64)
                        idxs = _np.arange(n, n + m, dtype=_np.uint64)
                        h = _sm64_np((idxs << _np.uint64(8)) | values)
                        with _np.errstate(divide="raise", invalid="raise"):
                            # the absent-value check above guarantees every
                            # count > 0, so this never fires in practice; the
                            # guard is belt-and-braces so a bypassed check
                            # fails loudly (FloatingPointError -> rc 3) instead
                            # of numpy silently yielding offset 0 (F1)
                            sel = h % counts_np[values]
                        offs = pos_np[starts_np[values] + sel]
                        o_min = int(offs.min())
                        o_max = int(offs.max())
                        st_min = o_min if st_min is None else min(st_min, o_min)
                        st_max = o_max if st_max is None else max(st_max, o_max)
                        st_sum += int(offs.sum(dtype=_np.uint64))
                        hist += _np.bincount(
                            (offs >> _np.uint32(20)).astype(_np.int64),
                            minlength=nbuckets)
                        below1024 += int((offs < 1024).sum())
                        fo.write(offs.tobytes())
                    else:
                        offs = array("I", [0]) * m if m else array("I")
                        for j in range(m):
                            v = chunk[j]
                            s0 = starts[v]
                            idx = sm(((n + j) << 8) | v) % (starts[v + 1] - s0)
                            o = pv[v][idx]
                            offs[j] = o
                            if st_min is None or o < st_min:
                                st_min = o
                            if st_max is None or o > st_max:
                                st_max = o
                            st_sum += o
                            hist[o >> 20] += 1
                            if o < 1024:
                                below1024 += 1
                        offs.tofile(fo)
                    n += m
                    if p:
                        p.update(n)
                if p:
                    p.finish()
            fo.seek(0)
            fo.write(HEADER.pack(MAGIC, FORM_OFFSETS, bytes.fromhex(dic.sha),
                                 keysize, n, crc, ph.digest()))
            fo.flush()
            os.fsync(fo.fileno())
        os.replace(tmp, out_path)
    finally:
        if os.path.exists(tmp):
            try:
                os.unlink(tmp)
            except OSError:
                pass
    t["encode_s"] = time.time() - t0
    st = {"count": n, "crc32": "%08x" % crc,
          "payload_sha256": ph.hexdigest()}
    if n:
        st["min"] = st_min
        st["max"] = st_max
        st["mean"] = st_sum / n
        st["mode"] = "full"
        st["buckets_1Mib"] = nbuckets
        st["buckets_covered"] = sum(1 for c in hist if c)
        st["frac_below_1024"] = below1024 / n
    return st


def gate_key(key_path, keysha, keysize, quiet=False):
    """The freshness/integrity gate on the whole copy: a streaming sha256,
    compared against the pin.  Split out so a batch gates once, not per file
    (the operator's review: hashing the 196 MB copy per artifact is O(N·key))."""
    t0 = time.time()
    ksize = os.path.getsize(key_path)
    p = Progress(ksize, "gate: sha256 of the copy", quiet)
    sha = sha256_file(key_path, progress=p)
    p.finish()
    if ksize != keysize or sha != keysha:
        raise LolFsError(
            "the key is not the pinned copy: size %d sha256 %s; the artifact "
            "pins size %d sha256 %s" % (ksize, sha, keysize, keysha), 2)
    return sha


def decode_stream(key_path, keysha, keysize, paylen, crc_expected, art_path,
                  out_path, quiet=False, timings=None, gated=False):
    """Stream-decode one artifact with bounded RAM: the header is checked
    against the file size first (the header bomb), the copy is gated by a
    streaming sha256 (skipped when `gated` — a batch gates once up front),
    then the offsets are read in chunks, gathered from the mmap-ed copy,
    CRC-ed and sha256-ed incrementally, and written in chunks.  `out_path`
    None means verify (decode into memory for the hashes only, no file
    written).  Returns (payload_sha256, payload_crc32)."""
    t = timings if timings is not None else {}
    if sys.byteorder != "little":
        raise LolFsError(
            "big-endian host: the uint32-LE offsets cannot be read here", 3)
    _, _, _, _, paysha_hdr = _read_header(
        art_path)  # magic, form, size sanity; paysha for LOLFS2, None for LOLFS1
    # the body starts after the header — 94 bytes for LOLFS2, 62 for the
    # legacy LOLFS1 (backward compat), so a LOLFS1 artifact is read correctly
    hsize = HEADER_SIZE if paysha_hdr is not None else HEADER_SIZE_LEGACY
    t0 = time.time()
    if not gated:
        gate_key(key_path, keysha, keysize, quiet=quiet)
    t["gate_s"] = time.time() - t0
    crc = 0
    h = hashlib.sha256()
    written = 0
    use_np = _np is not None
    rd = NUMPY_CHUNK if use_np else CHUNK
    t0 = time.time()
    # F1: write to a temp file and os.replace only after the CRC matches — a
    # failed decode (a truncated body, an out-of-bounds offset, a CRC mismatch)
    # never leaves a partial or wrong file at out_path.  The encode path is
    # atomic; the decode path now is too.  A failed batch decode leaves the
    # failed artifact simply absent, not half-written beside the valid ones.
    tmp_out = (out_path + ".tmp%d" % os.getpid()) if out_path else None
    replaced = False
    try:
        with open(art_path, "rb") as fa:
            # the numpy path gathers with a fancy index into the whole copy held as
            # a uint8 array (the gather touches most of it anyway, so this is no
            # worse than the mmap and avoids the per-byte Python loop); the pure
            # path keeps the mmap
            key_np = _np.fromfile(key_path, dtype=_np.uint8) if use_np else None
            kf = None if use_np else open(key_path, "rb")
            mm = None if use_np else mmap.mmap(kf.fileno(), 0, access=mmap.ACCESS_READ)
            try:
                fa.seek(hsize)
                fo = open(tmp_out, "wb") if tmp_out else None
                try:
                    p = None if quiet else Progress(paylen, "decode: copy[offset] per byte", quiet)
                    while written < paylen:
                        want = min(rd, paylen - written)
                        body = fa.read(want * 4)
                        if len(body) != want * 4:
                            raise LolFsError(
                                "the artifact is truncated: the body ended at "
                                "payload byte %d of %d" % (written, paylen), 3)
                        if use_np:
                            offs = _np.frombuffer(body, dtype=_np.uint32)
                            # F2: compare in uint64 — `_np.uint32(keysize)` would
                            # wrap on numpy 1.x for a keysize >= 2^32 (silent wrong
                            # bounds); the uint64 comparison is version-independent
                            bad = offs.astype(_np.uint64) >= _np.uint64(keysize)
                            if bool(bad.any()):
                                k = int(bad.argmax())
                                raise LolFsError(
                                    "offset %d of payload byte %d is outside the "
                                    "dictionary (size %d)" % (int(offs[k]), written + k,
                                                              keysize), 3)
                            ob = key_np[offs].tobytes()
                        else:
                            offs = memoryview(body).cast("I")
                            out = bytearray(want)
                            for j in range(want):
                                o = offs[j]
                                if o >= keysize:
                                    raise LolFsError(
                                        "offset %d of payload byte %d is outside the "
                                        "dictionary (size %d)" % (o, written + j, keysize), 3)
                                out[j] = mm[o]
                            ob = bytes(out)
                        crc = zlib.crc32(ob, crc)
                        h.update(ob)
                        if fo:
                            fo.write(ob)
                        written += want
                        if p:
                            p.update(written)
                    if p:
                        p.finish()
                finally:
                    if fo:
                        fo.close()
            finally:
                if mm is not None:
                    mm.close()
                if kf is not None:
                    kf.close()
        t["gather_s"] = time.time() - t0
        if crc != crc_expected:
            raise LolFsError(
                "CRC mismatch: the payload read is %08x, the artifact pins %08x — "
                "the dictionary is not the copy the encoder used, or the artifact "
                "is corrupt" % (crc, crc_expected), 3)
        if paysha_hdr is not None and h.digest() != paysha_hdr:
            # LOLFS2: the header pins the payload sha256, so a corrupt payload
            # is caught even when its CRC32 happened to collide (the sha256 is
            # the stronger check; the manifest's file_sha256 stays the tamper
            # check against a deliberately substituted artifact)
            raise LolFsError(
                "the payload sha256 is %s, the artifact header pins %s — the "
                "payload is corrupt (LOLFS2)" % (h.hexdigest(),
                                                 paysha_hdr.hex()), 3)
        if tmp_out is not None:
            os.replace(tmp_out, out_path)  # atomic publish, only on full success
            replaced = True
        return h.hexdigest(), crc
    finally:
        # if the replace was not reached (any failure), remove the temp file —
        # out_path is left untouched (absent, or the previous good copy stands)
        if tmp_out is not None and not replaced and os.path.exists(tmp_out):
            try:
                os.unlink(tmp_out)
            except OSError:
                pass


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


# ---------------------------------------------------------------- ISO 9660

SECTOR = 2048
_QNAME = re.compile(r'"([^"]+)"')


def _iso_record(r):
    """One ISO 9660 directory record (the offsets measured on the GOG image,
    16.12.2026): len@0, extent LE u32@2 + BE u32@6, size LE u32@10 + BE
    u32@14, date@18..24, flags@25 (0x02 = directory), unit@26, gap@27,
    volseq@28..29, idlen@32, ident@33."""
    ext = struct.unpack("<I", r[2:6])[0]
    ext_be = struct.unpack(">I", r[6:10])[0]
    size = struct.unpack("<I", r[10:14])[0]
    size_be = struct.unpack(">I", r[14:18])[0]
    flags = r[25]
    idlen = r[32]
    ident = r[33:33 + idlen]
    if len(ident) != idlen:
        raise LolFsError(
            "the ISO record identifier is truncated (idlen %d, the record "
            "holds %d bytes)" % (idlen, len(ident)), 3)
    return ext, ext_be, size, size_be, flags, ident


def iso_open(path):
    """Open an ISO 9660 image and check the primary volume descriptor."""
    f = open(path, "rb")
    f.seek(16 * SECTOR)
    blk = f.read(SECTOR)
    if len(blk) < SECTOR or blk[0] != 1 or blk[1:6] != b"CD001":
        f.close()
        raise LolFsError(
            "%s: not an ISO 9660 image (no primary volume descriptor at "
            "sector 16)" % path, 3)
    # the logical block size: the standard field, measured at 128..131 (LE u16
    # + BE u16) on the GOG image LOL_V102.  Both halves must agree and be 2048,
    # so a 512-byte image is refused; the reserved region at 100..101 (zero on
    # this image) is NOT read — reading it as "standard" could accept a 512-byte
    # image whose reserved bytes happen to hold 2048 (the operator's review)
    bs_lo = struct.unpack("<H", blk[128:130])[0]
    bs_hi = struct.unpack(">H", blk[130:132])[0]
    if bs_lo != SECTOR or bs_hi != SECTOR:
        f.close()
        raise LolFsError(
            "%s: ISO 9660 logical block size %d/%d (128 LE/BE), only %d is "
            "supported" % (path, bs_lo, bs_hi, SECTOR), 3)
    # the volume space size: the LE u32 and the BE u32 must agree (the GOG
    # image stores 149781 sectors at 80..87 as the pair, measured)
    vol_lo = struct.unpack("<I", blk[80:84])[0]
    vol_hi = struct.unpack(">I", blk[84:88])[0]
    if vol_lo != vol_hi:
        f.close()
        raise LolFsError(
            "%s: the volume space halves disagree (LE %d, BE %d)"
            % (path, vol_lo, vol_hi), 3)
    vol_space = vol_lo
    volume_id = blk[40:72].rstrip(b" \x00").decode("ascii", "replace")
    # warn on a Joliet/Rock Ridge supplementary descriptor (the 1994 images
    # of this title are plain ISO 9660: PVD at 16, terminator at 17)
    n = 1
    while n < 32:
        f.seek((16 + n) * SECTOR)
        d = f.read(1)
        if not d:
            break
        t = d[0]
        if t == 255 or t == 0:
            break
        if t == 2:
            sys.stderr.write(
                "LOLFS NOTE: %s carries a Joliet descriptor (sector %d); the "
                "ISO 9660 names are used\n" % (path, 16 + n))
        n += 1
    rr = blk[156:156 + 34]
    if rr[0] < 34:
        f.close()
        raise LolFsError("%s: the root directory record is malformed (len %d)"
                         % (path, rr[0]), 3)
    ext, ext_be, size, size_be, flags, _ = _iso_record(rr)
    if ext_be != ext or size_be != size:
        f.close()
        raise LolFsError(
            "%s: the root record halves disagree (extent %d/%d, size %d/%d)"
            % (path, ext, ext_be, size, size_be), 3)
    if not (flags & 0x02):
        f.close()
        raise LolFsError("%s: the root record is not a directory" % path, 3)
    if vol_space and not (0 < ext < vol_space):
        f.close()
        raise LolFsError("%s: the root extent %d is outside the volume (%d "
                         "sectors)" % (path, ext, vol_space), 3)
    return f, {"volume_id": volume_id, "volume_space": vol_space,
               "root_extent": ext, "root_size": size}


_WIN_RESERVED = ({"CON", "PRN", "AUX", "NUL"}
                 | {"COM%d" % i for i in range(1, 10)}
                 | {"LPT%d" % i for i in range(1, 10)})
_WIN_CHARS = set(':*?"<>|')


def _iso_name(ident):
    """The file identifier to a safe relative name (the ";N" version suffix
    of the 8.3 format is dropped).  The extractor may run on a Windows box, so
    a name that is legal on ISO 9660 but hostile on Windows is refused: the
    reserved characters (an NTFS alternate data stream hides behind a colon),
    a trailing dot or space (Windows drops it silently), and the reserved
    device names."""
    name = ident.decode("ascii", "replace")
    name = re.sub(r";\d*$", "", name)
    if not name or name in (".", "..") or "/" in name or "\\" in name:
        raise LolFsError("unsafe ISO 9660 file identifier %r" % (ident,), 3)
    # a NUL or any other control / non-printable character is not a file name:
    # a NUL would crash the open() with an embedded-null ValueError, the rest
    # are unrepresentable on disk — refuse loudly with a clean message
    if any(not (" " <= c <= "~") for c in name):
        raise LolFsError(
            "ISO 9660 name %r holds a non-printable character" % (name,), 3)
    if any(c in _WIN_CHARS for c in name):
        raise LolFsError(
            "ISO 9660 name %r holds a Windows-reserved character" % (name,), 3)
    if name.endswith(".") or name.endswith(" "):
        raise LolFsError(
            "ISO 9660 name %r ends with a dot or a space" % (name,), 3)
    stem = name.split(".")[0].upper()
    if stem in _WIN_RESERVED or re.match(r"^(COM|LPT)\d", stem):
        raise LolFsError(
            "ISO 9660 name %r is a Windows reserved device name" % (name,), 3)
    return name


def iso_entries(f, extent, size, image_size, prefix="", depth=0, seen=None):
    """Every file of a directory tree: (relpath, extent, size), recursively.
    `image_size` bounds-checks every directory record: a corrupt record whose
    extent lies past the image end, or whose declared size the image cannot
    hold, would otherwise silently lose its whole subtree (the review: a ghost
    directory read as b'' -> zero files, rc 0)."""
    if depth > 16:
        raise LolFsError("the ISO directory tree is deeper than 16", 3)
    seen = seen if seen is not None else set()
    key = (extent, size)
    if key in seen:
        raise LolFsError("the ISO directory tree has a cycle at (%d, %d)"
                         % (extent, size), 3)
    seen.add(key)
    if extent * SECTOR + size > image_size:
        raise LolFsError(
            "the ISO directory record (extent %d, size %d) runs past the end "
            "of the image (%d bytes)" % (extent, size, image_size), 3)
    f.seek(extent * SECTOR)
    data = f.read(size)
    if len(data) != size:
        raise LolFsError(
            "the ISO directory record (extent %d, size %d) holds %d bytes — "
            "the image is truncated or corrupt" % (extent, size, len(data)), 3)
    out = []
    off = 0
    while off < len(data):
        rec = data[off]
        if rec == 0:
            off = (off // SECTOR + 1) * SECTOR
            continue
        if off + rec > len(data) or rec < 33:
            raise LolFsError(
                "the ISO record at %d of the directory (%d, %d) is malformed "
                "(len %d)" % (off, extent, size, rec), 3)
        r = data[off:off + rec]
        ext, ext_be, esize, esize_be, flags, ident = _iso_record(r)
        off += rec
        if ext_be != ext or esize_be != esize:
            raise LolFsError(
                "the ISO record (%d, %d) at %d: the little- and big-endian "
                "halves disagree (extent %d/%d, size %d/%d) — an unexpected "
                "image format" % (extent, size, off, ext, ext_be, esize,
                                  esize_be), 3)
        if ident in (b"\x00", b"\x01"):
            continue
        name = _iso_name(ident)
        if flags & 0x02:
            out.extend(iso_entries(f, ext, esize, image_size,
                                   prefix + name + "/", depth + 1, seen))
        else:
            out.append((prefix + name, ext, esize))
    return out


def _iso_check_contiguous(entries, image_size):
    """The extractor reads contiguous extents only: every file range must fit
    in the image and the file ranges must not overlap (a multi-extent file
    would overlap or repeat another range) — fail loudly, never silently."""
    ranges = []
    for name, ext, size in entries:
        if size == 0:
            continue
        end = ext + (size + SECTOR - 1) // SECTOR
        if end * SECTOR > image_size:
            raise LolFsError(
                "%s: the file extent (%d, %d sectors) runs past the end of "
                "the image (%d sectors)" % (name, ext, end - ext,
                                            image_size // SECTOR), 3)
        ranges.append((ext, end, name))
    ranges.sort()
    prev_end, prev_name = -1, ""
    for ext, end, name in ranges:
        if ext < prev_end:
            raise LolFsError(
                "multi-extent or overlapping ISO records: %s at sector %d "
                "overlaps %s — the extractor reads contiguous extents only"
                % (name, ext, prev_name), 3)
        prev_end, prev_name = end, name


def extract_iso(path, outdir, quiet=False):
    """An ISO 9660 image -> the asset tree of DIR.  Returns the census."""
    t0 = time.time()
    f, pvd = iso_open(path)
    try:
        image_size = os.path.getsize(path)
        entries = iso_entries(f, pvd["root_extent"], pvd["root_size"],
                              image_size)
        _iso_check_contiguous(entries, image_size)
        # duplicate names (case-insensitive, on the full relative path) would
        # silently overwrite on disk: the second record wins and the first is
        # lost — the operator's review reproduced exactly this (two A.TXT;1
        # records, the first gone, rc 0).  Refuse loudly instead.
        seen_names = {}
        for name, ext, size in entries:
            key = name.lower()
            if key in seen_names:
                raise LolFsError(
                    "%s: duplicate ISO name %r and %r — the extraction would "
                    "silently overwrite; a colliding or multi-extent image is "
                    "refused" % (path, seen_names[key], name), 3)
            seen_names[key] = name
        total = sum(s for _, _, s in entries)
        p = Progress(total, "extract: %d files" % len(entries), quiet)
        done = 0
        for name, ext, size in entries:
            target = os.path.join(outdir, name)
            d = os.path.dirname(target)
            if d:
                os.makedirs(d, exist_ok=True)
            f.seek(ext * SECTOR)
            with open(target, "wb") as o:
                remaining = size
                while remaining > 0:
                    chunk = f.read(min(CHUNK, remaining))
                    if not chunk:
                        raise LolFsError(
                            "%s: the file %s ends at sector %d, the image "
                            "does not" % (path, name, ext), 3)
                    o.write(chunk)
                    remaining -= len(chunk)
                    done += len(chunk)
                    p.update(done)
        p.finish("%d files, %s" % (len(entries), human(total)))
    finally:
        f.close()
    return {"mode": "iso", "source": path, "out": outdir,
            "volume_id": pvd["volume_id"], "files": len(entries),
            "bytes": total, "extract_s": round(time.time() - t0, 2)}


# ------------------------------------------------------------- the GOG path

def inno_find(installer, want, innoextract=None):
    """The name of `want` inside the Inno Setup installer, via `innoextract -l`."""
    ix = innoextract or shutil.which("innoextract")
    if not ix:
        raise LolFsError(
            "innoextract is not found — install it (the GOG path needs it), "
            "or unpack GAME.DAT yourself and run `extract --kind iso` on it",
            3)
    r = subprocess.run([ix, "-l", installer], capture_output=True, text=True)
    if r.returncode != 0:
        raise LolFsError("innoextract -l failed (rc %d): %s"
                         % (r.returncode, r.stderr.strip()), 3)
    names = []
    for line in r.stdout.splitlines():
        names.extend(_QNAME.findall(line))
    for n in names:
        if os.path.basename(n).lower() == want.lower():
            # the name from `innoextract -l` is joined onto the workdir and
            # passed to `-I`; refuse anything that is not a safe single basename
            # (a "../" or an absolute path here is a path-traversal hole)
            base = os.path.basename(n)
            if (not base or base in (".", "..") or n != base
                    or "/" in n or "\\" in n):
                raise LolFsError(
                    "innoextract reported an unsafe name for %s: %r" % (want, n), 3)
            return ix, n
    raise LolFsError(
        "the installer holds no %s (%d entries listed)" % (want, len(names)), 3)


def extract_gog(installer, outdir, workdir, innoextract=None, quiet=False,
                keep_work=False):
    """A GOG installer -> GAME.DAT (innoextract) -> the ISO 9660 asset tree."""
    with open(installer, "rb") as f:
        if f.read(2) != b"MZ":
            raise LolFsError(
                "%s: not a Windows executable (no MZ header) — the GOG path "
                "needs the installer itself" % installer, 3)
    ix, dat_name = inno_find(installer, "GAME.DAT", innoextract)
    os.makedirs(workdir, exist_ok=True)
    r = subprocess.run([ix, "-I", dat_name, "-d", workdir, installer],
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise LolFsError("innoextract failed (rc %d): %s"
                         % (r.returncode, (r.stderr or r.stdout).strip()), 3)
    game_dat = os.path.join(workdir, dat_name)
    if not os.path.exists(game_dat):
        raise LolFsError("innoextract reported success but %s is absent"
                         % game_dat, 3)
    res = extract_iso(game_dat, outdir, quiet=quiet)
    res["mode"] = "gog"
    res["installer"] = installer
    res["game_dat"] = game_dat
    if not keep_work:
        # rmtree, not rmdir: innoextract may leave subdirectories under the
        # workdir, and a leftover .gog_work inside outdir would be censused by
        # a later `manifest build --extracted outdir` (the operator's review)
        shutil.rmtree(workdir, ignore_errors=True)
    return res


def extract_dir(src, outdir, quiet=False):
    """A directory (an EA App install) -> a copy of the tree as the assets."""
    t0 = time.time()
    # the output must not be the source or live inside it: copying onto the
    # source truncates the very files being read (the review: A.PAK 5000 -> 0
    # bytes, rc 0 — silent, irreversible data loss).  Refuse loudly.
    src_real = os.path.realpath(src)
    out_real = os.path.realpath(outdir)
    if out_real == src_real or out_real.startswith(src_real + os.sep):
        raise LolFsError(
            "the output directory %s is the source %s or inside it — the copy "
            "would overwrite the source; extract into a separate directory"
            % (outdir, src), 1)
    files = []
    skipped_links = 0
    skipped_dir_links = 0
    for root, dirs, names in os.walk(src):
        # N2 (the independent review): os.walk does not descend into a
        # symlinked directory (followlinks=False), so its target is never
        # copied — but count it, the skip note should be honest about both
        for d in dirs:
            if os.path.islink(os.path.join(root, d)):
                skipped_dir_links += 1
        for n in names:
            p = os.path.join(root, n)
            if os.path.islink(p):
                # a symlink to a file outside the tree would have its target's
                # bytes copied into the published asset tree (the review); skip
                # it loudly rather than follow it into arbitrary readable files
                skipped_links += 1
                continue
            files.append(p)
    files.sort()
    total = sum(os.path.getsize(p) for p in files)
    if skipped_links or skipped_dir_links:
        sys.stderr.write("LOLFS NOTE: %d file symlink(s) and %d directory "
                         "symlink(s) skipped — their targets are not part of "
                         "the asset tree\n" % (skipped_links, skipped_dir_links))
    p = Progress(total, "extract: %d files" % len(files), quiet)
    done = 0
    for srcp in files:
        rel = os.path.relpath(srcp, src)
        target = os.path.join(outdir, rel)
        d = os.path.dirname(target)
        if d:
            os.makedirs(d, exist_ok=True)
        with open(srcp, "rb") as fi, open(target, "wb") as o:
            while True:
                chunk = fi.read(CHUNK)
                if not chunk:
                    break
                o.write(chunk)
                done += len(chunk)
                p.update(done)
    p.finish("%d files, %s" % (len(files), human(total)))
    return {"mode": "dir", "source": src, "out": outdir,
            "files": len(files), "bytes": total,
            "extract_s": round(time.time() - t0, 2)}


def gate_source(path, pin=None, manifest=None, quiet=False):
    """The freshness gate: the copy must be the pinned current one.  A stale
    pirate build does not match the gate; a current download does (README).
    Returns (status, sha256) — the sha is computed once, the callers report it.
    An explicit --pin and a manifest pin that disagree is a contradiction, not
    a silent override (the operator's review: the manifest quietly won)."""
    manifest_pin = None
    if manifest:
        with open(manifest) as f:
            m = json.load(f)
        if not isinstance(m, dict):
            raise LolFsError("%s: the manifest is not a JSON object" % manifest, 3)
        copy = m.get("copy", {})
        manifest_pin = copy.get("sha256")
        if not manifest_pin:
            raise LolFsError("%s: the manifest carries no copy sha256"
                             % manifest, 3)
    if pin and manifest_pin and pin != manifest_pin:
        raise LolFsError(
            "the explicit --pin %s and the manifest pin %s contradict each "
            "other — pass one or the other" % (pin, manifest_pin), 1)
    pin = pin or manifest_pin
    if not pin:
        return "skipped", None
    p = Progress(os.path.getsize(path), "gate: sha256 of the copy", quiet)
    sha = sha256_file(path, progress=p)
    p.finish()
    if sha != pin:
        raise LolFsError(
            "the copy is not the pinned current one: sha256 %s, the pin says "
            "%s — a stale or wrong copy (the freshness gate)" % (sha, pin), 2)
    return "ok", sha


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
    # the byte-value census in bounded RAM: one streaming pass, each chunk
    # counted independently (a byte never spans a chunk boundary, so no carry
    # is needed — the operator's review: reading the whole copy back for counts)
    counts = [0] * 256
    cp = Progress(size, "keyinfo: byte census", quiet)
    with open(path, "rb") as f:
        while True:
            chunk = f.read(CHUNK)
            if not chunk:
                break
            for v in range(256):
                counts[v] += chunk.count(bytes((v,)))
            cp.update(min(f.tell(), size))
    cp.finish()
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


def _batch_jobs(input_path, output_path, mode):
    """(is_dir, [(src, dst), ...]).  A directory input walks recursively and
    the relative structure is preserved under output_path: `encode` appends
    `.lolfs` to every name, `decode` strips a `.lolfs` suffix when present.
    A file input maps the one file to output_path."""
    if os.path.isdir(input_path):
        os.makedirs(output_path, exist_ok=True)
        jobs = []
        for src, rel in _walk_files(input_path):
            if mode == "encode":
                dst = os.path.join(output_path, rel + ".lolfs")
            else:
                base = rel[:-5] if rel.endswith(".lolfs") else rel
                dst = os.path.join(output_path, base)
            d = os.path.dirname(dst)
            if d:
                os.makedirs(d, exist_ok=True)
            jobs.append((src, dst))
        return True, jobs
    d = os.path.dirname(os.path.abspath(output_path))
    if d:
        os.makedirs(d, exist_ok=True)
    return False, [(input_path, output_path)]


def cmd_encode(args):
    quiet, as_json = args.quiet, args.json
    t = {}
    t0 = time.time()
    dic, keysize, keysha = load_dictionary(args.key, quiet=quiet, timings=t)
    is_dir, jobs = _batch_jobs(args.input, args.out, "encode")
    done = []
    for src, dst in jobs:
        st = encode_stream(src, dic, dst, quiet=quiet, timings=t)
        done.append((src, dst, st))
    total = time.time() - t0
    timings = {k: round(v, 2) for k, v in t.items()}
    if as_json:
        if is_dir:
            print(json.dumps({
                "command": "encode", "batch": True, "count": len(jobs),
                "key": {"path": args.key, "size": keysize, "sha256": keysha},
                "items": [{"payload": s, "artifact": d,
                           "size": os.path.getsize(d), "crc32": st["crc32"],
                           "offsets": st} for s, d, st in done],
                "timings_s": timings, "total_s": round(total, 2)}))
        else:
            s, d, st = done[0]
            print(json.dumps({
                "command": "encode",
                "key": {"path": args.key, "size": keysize, "sha256": keysha},
                "payload": {"path": s, "size": st["count"], "crc32": st["crc32"]},
                "artifact": {"path": d, "size": HEADER_SIZE + 4 * st["count"]},
                "offsets": st, "timings_s": timings,
                "total_s": round(total, 2)}))
        return 0
    if is_dir:
        print("key:        %s (%d bytes, sha256 %s)" % (args.key, keysize, keysha))
        print("batch:      %d files (%s -> %s)" % (len(jobs), args.input, args.out))
        for s, d, st in done:
            print("            %s -> %s (%d bytes, crc32 %s)"
                  % (os.path.basename(s), os.path.basename(d), st["count"], st["crc32"]))
        print("total:      %.2f s" % total)
        return 0
    s, d, st = done[0]
    print("key:        %s (%d bytes, sha256 %s)" % (args.key, keysize, keysha))
    print("payload:    %s (%d bytes)" % (s, st["count"]))
    print("artifact:   %s (%d bytes = %d header + 4x payload)"
          % (d, HEADER_SIZE + 4 * st["count"], HEADER_SIZE))
    print("crc32:      %s" % st["crc32"])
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
    is_dir, jobs = _batch_jobs(args.input, args.out, "decode")
    heads = [_read_header(src) for src, _ in jobs]
    pins = set((h[0], h[1]) for h in heads)
    if len(pins) > 1:
        raise LolFsError(
            "the batch holds %d distinct copy pins — decode the artifacts of "
            "one copy at a time" % len(pins), 1)
    keysha, keysize = heads[0][0], heads[0][1]
    gate_key(args.key, keysha, keysize, quiet=quiet)  # once for the batch
    done = []
    for (src, dst), (ks, ksz, paylen, crc, _ps) in zip(jobs, heads):
        psha, _ = decode_stream(args.key, ks, ksz, paylen, crc, src, dst,
                                quiet=quiet, timings=t, gated=True)
        done.append((src, dst, paylen, psha))
    total = time.time() - t0
    timings = {k: round(v, 2) for k, v in t.items()}
    if as_json:
        if is_dir:
            print(json.dumps({
                "command": "decode", "batch": True, "count": len(jobs),
                "pin": {"size": keysize, "sha256": keysha},
                "items": [{"artifact": s, "payload": d, "size": n, "sha256": p}
                          for s, d, n, p in done],
                "timings_s": timings, "total_s": round(total, 2)}))
        else:
            s, d, n, p = done[0]
            print(json.dumps({
                "command": "decode",
                "payload": {"path": d, "size": n, "sha256": p},
                "pin": {"size": keysize, "sha256": keysha},
                "crc32": "%08x" % heads[0][3],
                "timings_s": timings, "total_s": round(total, 2)}))
        return 0
    if is_dir:
        print("pin:        ok (size %d, sha256 %s)" % (keysize, keysha))
        print("batch:      %d artifacts (%s -> %s)" % (len(jobs), args.input, args.out))
        print("total:      %.2f s" % total)
        return 0
    s, d, n, p = done[0]
    print("payload:    %s (%d bytes, sha256 %s)" % (d, n, p))
    print("pin:        ok (size %d, sha256 %s)" % (keysize, keysha))
    print("crc32:      %08x ok" % heads[0][3])
    print("time:       %.2f s" % total)
    return 0


def cmd_verify(args):
    quiet, as_json = args.quiet, args.json
    t = {}
    t0 = time.time()
    # verify writes nothing: walk the input to the artifact sources directly
    if os.path.isdir(args.input):
        srcs = [s for s, _ in _walk_files(args.input)]
    else:
        srcs = [args.input]
    is_dir = os.path.isdir(args.input)
    heads = [_read_header(s) for s in srcs]
    pins = set((h[0], h[1]) for h in heads)
    if len(pins) > 1:
        raise LolFsError(
            "the batch holds %d distinct copy pins — verify the artifacts of "
            "one copy at a time" % len(pins), 1)
    keysha, keysize = heads[0][0], heads[0][1]
    gate_key(args.key, keysha, keysize, quiet=quiet)
    done = []
    for s, (ks, ksz, paylen, crc, _ps) in zip(srcs, heads):
        psha, _ = decode_stream(args.key, ks, ksz, paylen, crc, s, None,
                                quiet=quiet, timings=t, gated=True)
        done.append((s, paylen, psha, crc))
    total = time.time() - t0
    timings = {k: round(v, 2) for k, v in t.items()}
    if as_json:
        if is_dir:
            print(json.dumps({
                "command": "verify", "batch": True, "count": len(srcs),
                "pin": {"size": keysize, "sha256": keysha},
                "items": [{"artifact": s, "size": n, "sha256": p,
                           "crc32": "%08x" % c} for s, n, p, c in done],
                "timings_s": timings, "total_s": round(total, 2)}))
        else:
            s, n, p, c = done[0]
            print(json.dumps({
                "command": "verify", "artifact": s, "form": FORM_OFFSETS,
                "payload": {"size": n, "sha256": p, "crc32": "%08x" % c},
                "pin": {"size": keysize, "sha256": keysha},
                "timings_s": timings, "total_s": round(total, 2)}))
        return 0
    if is_dir:
        print("pin:        ok (size %d, sha256 %s)" % (keysize, keysha))
        print("verified:   %d artifacts, all ok" % len(srcs))
        print("time:       %.2f s" % total)
        return 0
    s, n, p, c = done[0]
    print("artifact:   %s (form %d, payload %d bytes)" % (s, FORM_OFFSETS, n))
    print("pin:        ok (dictionary size %d, sha256 %s)" % (keysize, keysha))
    print("payload:    sha256 %s, crc32 %08x ok" % (p, c))
    print("time:       %.2f s" % total)
    return 0


def _detect_kind(src):
    """auto: a directory, an MZ executable (the GOG installer), or an ISO."""
    if os.path.isdir(src):
        return "dir"
    with open(src, "rb") as f:
        head = f.read(2)
        is_iso = False
        if head != b"MZ":
            f.seek(16 * SECTOR)
            blk = f.read(6)
            is_iso = len(blk) == 6 and blk[0] == 1 and blk[1:6] == b"CD001"
    if head == b"MZ":
        return "gog"
    if is_iso:
        return "iso"
    raise LolFsError(
        "%s: unknown source — not a directory, not an MZ executable, no ISO "
        "9660 descriptor at sector 16" % src, 3)


def _run_extract(src, outdir, kind, quiet=False, workdir=None,
                 keep_work=False, innoextract=None):
    os.makedirs(outdir, exist_ok=True)
    if kind == "gog":
        workdir = workdir or os.path.join(outdir, ".gog_work")
        return extract_gog(src, outdir, workdir, innoextract=innoextract,
                           quiet=quiet, keep_work=keep_work)
    if kind == "iso":
        return extract_iso(src, outdir, quiet=quiet)
    return extract_dir(src, outdir, quiet=quiet)


def cmd_extract(args):
    quiet, as_json = args.quiet, args.json
    t0 = time.time()
    src = args.source
    kind = args.kind
    if kind == "auto":
        kind = _detect_kind(src)
    gate = "skipped"
    if kind in ("gog", "iso"):
        gate, _ = gate_source(src, pin=args.pin, manifest=args.manifest,
                              quiet=quiet)
    elif args.pin or args.manifest:
        sys.stderr.write("LOLFS NOTE: the freshness gate pins a file copy; a "
                         "directory source is not gated\n")
    res = _run_extract(src, args.out, kind, quiet=quiet,
                       workdir=args.workdir, keep_work=args.keep_work,
                       innoextract=args.innoextract)
    res["gate"] = gate
    res["total_s"] = round(time.time() - t0, 2)
    if as_json:
        print(json.dumps(res))
        return 0
    print("source:     %s" % src)
    print("mode:       %s" % res["mode"])
    print("gate:       %s" % res["gate"])
    if "volume_id" in res:
        print("volume id:  %s" % res["volume_id"])
    print("files:      %d" % res["files"])
    print("bytes:      %d (%s)" % (res["bytes"], human(res["bytes"])))
    print("out:        %s" % args.out)
    print("time:       %.2f s" % res["total_s"])
    return 0


def read_artifact_header(path):
    """The artifact header only (the body stays unread — a multi-GB artifact
    must not be pulled into memory for the manifest).  Delegates to
    _read_header, so the dual format (LOLFS2 with the payload sha256, or the
    legacy LOLFS1) and the header-bomb size check live in one place."""
    keysha, keysize, paylen, crc, paysha = _read_header(path)
    return {"path": path, "form": FORM_OFFSETS, "copy_sha256": keysha,
            "copy_size": keysize, "payload_size": paylen,
            "payload_crc32": "%08x" % crc,
            "payload_sha256": paysha.hex() if paysha is not None else None,
            "file_size": os.path.getsize(path)}


def _dual_hash_file(path, progress=None, done=0):
    """size, crc32 and sha256 of one file in a single pass."""
    h = hashlib.sha256()
    crc = 0
    size = 0
    with open(path, "rb") as f:
        while True:
            b = f.read(CHUNK)
            if not b:
                break
            h.update(b)
            crc = zlib.crc32(b, crc)
            size += len(b)
            if progress is not None:
                progress.update(done + size)
    return size, "%08x" % crc, h.hexdigest()


def _walk_files(root):
    # symlinks are skipped — the same policy as extract_dir (F3): a link is
    # never followed into an external file, so a censused or encoded set never
    # depends on a target outside the tree
    out = []
    for dirpath, _dirs, names in os.walk(root):
        for n in names:
            p = os.path.join(dirpath, n)
            if os.path.islink(p):
                continue
            out.append((p, os.path.relpath(p, root).replace(os.sep, "/")))
    out.sort(key=lambda t: t[1])
    return out


def _build_manifest_dict(key_path, extracted=None, artifact_paths=(),
                         quiet=False):
    """The manifest dictionary: the copy pin, the per-asset census of a tree,
    the artifact headers.  Shared by `manifest build` and `rebuild`."""
    t = {}
    copy_name = os.path.basename(key_path)
    t0 = time.time()
    p = Progress(os.path.getsize(key_path), "manifest: sha256 of the copy", quiet)
    sha = sha256_file(key_path, progress=p)
    p.finish()
    t["copy_s"] = round(time.time() - t0, 2)
    t0 = time.time()
    md5 = md5_file(key_path)
    t["copy_md5_s"] = round(time.time() - t0, 2)
    m = {
        "format": "lolfs-manifest-1",
        "tool": "lolfs %s" % LOLFS_VERSION,
        "created_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "copy": {"name": copy_name, "size": os.path.getsize(key_path),
                 "sha256": sha, "md5": md5},
        "assets": [],
        "artifacts": [],
    }
    if extracted:
        files = _walk_files(extracted)
        total = sum(os.path.getsize(pth) for pth, _ in files)
        pr = Progress(total, "manifest: %d assets" % len(files), quiet)
        done = 0
        for pth, rel in files:
            size, crc, psha = _dual_hash_file(pth, progress=pr, done=done)
            done += size
            m["assets"].append({"path": rel, "size": size, "crc32": crc,
                                "sha256": psha})
        pr.finish()
        # the asset paths are relative to the tree root; the root itself is
        # NOT written (the maintainer's absolute path must not leak into a
        # published manifest) — `manifest verify` takes --root
    for a in artifact_paths:
        entry = read_artifact_header(a)
        entry["file_sha256"] = sha256_file(a)
        # the artifact is recorded by its basename, not its build-machine path
        entry["name"] = os.path.basename(entry.pop("path"))
        m["artifacts"].append(entry)
    return m, t


def _validate_manifest(m, path):
    """The required fields, checked on load so a broken manifest fails loudly
    (rc 3) instead of a KeyError traceback deep in the verify."""
    if not isinstance(m, dict):
        raise LolFsError("%s: the manifest is not a JSON object" % path, 3)
    if m.get("format") != "lolfs-manifest-1":
        raise LolFsError("%s: unknown manifest format %r"
                         % (path, m.get("format")), 3)
    copy = m.get("copy")
    if not isinstance(copy, dict) or "sha256" not in copy or "size" not in copy:
        raise LolFsError("%s: the manifest carries no copy pin (sha256, size)"
                         % path, 3)
    for e in m.get("assets", []):
        for k in ("path", "size", "crc32", "sha256"):
            if k not in e:
                raise LolFsError("%s: an asset entry lacks %r" % (path, k), 3)
    for e in m.get("artifacts", []):
        for k in ("name", "copy_sha256", "payload_size", "payload_crc32",
                  "file_sha256"):
            if k not in e:
                raise LolFsError("%s: an artifact entry lacks %r" % (path, k), 3)


def manifest_build(args):
    if args.extracted and not os.path.isdir(args.extracted):
        # a typo'd --extracted would silently yield an empty manifest (the
        # review: _walk_files on a missing root returns [], rc 0, assets 0)
        raise LolFsError("manifest build --extracted %s: not a directory"
                         % args.extracted, 1)
    m, t = _build_manifest_dict(args.key, args.extracted, args.artifact,
                                args.quiet)
    _atomic_write(args.out, (json.dumps(m, indent=1) + "\n").encode())
    result = {"command": "manifest-build", "out": args.out,
              "copy": m["copy"], "assets": len(m["assets"]),
              "artifacts": len(m["artifacts"]), "timings_s": t}
    if args.json:
        print(json.dumps(result))
        return 0
    print("manifest:   %s" % args.out)
    print("copy:       %s (%d bytes, sha256 %s)" % (m["copy"]["name"], m["copy"]["size"], m["copy"]["sha256"]))
    print("assets:     %d" % len(m["assets"]))
    print("artifacts:  %d" % len(m["artifacts"]))
    print("time:       %.2f s (copy hashing)" % (t["copy_s"] + t["copy_md5_s"]))
    return 0


def manifest_verify(args):
    quiet, as_json = args.quiet, args.json
    with open(args.manifest) as f:
        m = json.load(f)
    _validate_manifest(m, args.manifest)
    problems = []
    copy_res = None
    if args.key:
        size = os.path.getsize(args.key)
        sha = sha256_file(args.key)
        ok = (size == m["copy"]["size"] and sha == m["copy"]["sha256"])
        copy_res = {"key": args.key, "size": size, "sha256": sha, "ok": ok}
        if not ok:
            problems.append("copy: size %d sha256 %s; the manifest pins size %d sha256 %s"
                            % (size, sha, m["copy"]["size"], m["copy"]["sha256"]))
    assets_res = {"checked": 0, "ok": 0}
    if m.get("assets"):
        root = args.root
        if not root:
            problems.append("assets: the manifest records %d assets but no "
                            "root was given — pass --root DIR" % len(m["assets"]))
        elif not os.path.isdir(root):
            problems.append("assets: the root %s is absent" % root)
        else:
            on_disk = dict((rel, pth) for pth, rel in _walk_files(root))
            total = sum(e["size"] for e in m["assets"])
            pr = Progress(total, "verify: %d assets" % len(m["assets"]), quiet)
            done = 0
            seen = set()
            for e in m["assets"]:
                pth = on_disk.get(e["path"])
                assets_res["checked"] += 1
                if pth is None:
                    problems.append("asset %s: absent from the tree" % e["path"])
                    continue
                seen.add(e["path"])
                size, crc, psha = _dual_hash_file(pth, progress=pr, done=done)
                done += size
                if size != e["size"] or crc != e["crc32"] or psha != e["sha256"]:
                    problems.append(
                        "asset %s: size %d crc32 %s sha256 %s; the manifest "
                        "pins size %d crc32 %s sha256 %s"
                        % (e["path"], size, crc, psha,
                           e["size"], e["crc32"], e["sha256"]))
                else:
                    assets_res["ok"] += 1
            pr.finish()
            for rel in sorted(set(on_disk) - seen):
                problems.append("asset %s: extra file in the tree, absent "
                                "from the manifest" % rel)
    artifacts_res = {"checked": 0, "ok": 0}
    # the artifacts are recorded by basename and resolved under --artifacts-root
    # (default: the directory of the manifest), so a published manifest verifies
    # on any machine
    aroot = args.artifacts_root or os.path.dirname(os.path.abspath(args.manifest))
    for e in m.get("artifacts", []):
        artifacts_res["checked"] += 1
        pth = os.path.join(aroot, e["name"])
        if not os.path.exists(pth):
            problems.append("artifact %s: absent (looked for %s)" % (e["name"], pth))
            continue
        try:
            cur = read_artifact_header(pth)
            fsha = sha256_file(pth)
        except (OSError, LolFsError) as ex:
            problems.append("artifact %s: %s" % (e["name"], ex))
            continue
        bad = []
        if cur["copy_sha256"] != e["copy_sha256"]:
            bad.append("copy pin %s != %s" % (cur["copy_sha256"], e["copy_sha256"]))
        if cur["payload_size"] != e["payload_size"]:
            bad.append("payload size %d != %d" % (cur["payload_size"], e["payload_size"]))
        if cur["payload_crc32"] != e["payload_crc32"]:
            bad.append("payload crc32 %s != %s" % (cur["payload_crc32"], e["payload_crc32"]))
        # N1: the manifest pins the header payload sha256 (LOLFS2), so verify
        # cross-checks the header field independently — file_sha256 already
        # covers the whole file, this is the explicit header cross-check (a
        # LOLFS1 artifact, or a manifest built before this field, has it None
        # and the check is skipped)
        if e.get("payload_sha256") is not None and \
                cur.get("payload_sha256") != e.get("payload_sha256"):
            bad.append("payload sha256 %s != %s"
                       % (cur.get("payload_sha256"), e.get("payload_sha256")))
        if fsha != e.get("file_sha256"):
            bad.append("file sha256 %s != %s" % (fsha, e.get("file_sha256")))
        if bad:
            problems.append("artifact %s: %s" % (e["name"], "; ".join(bad)))
        else:
            artifacts_res["ok"] += 1
    result = {"command": "manifest-verify", "manifest": args.manifest,
              "copy": copy_res, "assets": assets_res,
              "artifacts": artifacts_res, "problems": problems,
              "rc": 2 if problems else 0}
    if as_json:
        print(json.dumps(result))
        return result["rc"]
    if copy_res:
        print("copy:       %s (%s)" % ("ok" if copy_res["ok"] else "PROBLEM",
                                       copy_res["sha256"]))
    print("assets:     %d of %d ok" % (assets_res["ok"], assets_res["checked"]))
    print("artifacts:  %d of %d ok" % (artifacts_res["ok"], artifacts_res["checked"]))
    for p in problems[:20]:
        print("PROBLEM:    %s" % p)
    if len(problems) > 20:
        print("PROBLEM:    ... %d more" % (len(problems) - 20))
    if problems:
        print("verify:     FAILED (%d problems)" % len(problems))
        return 2
    print("verify:     ok")
    return 0


def cmd_gate(args):
    if not args.pin and not args.manifest:
        raise LolFsError("the gate needs --pin or --manifest (the pin of the "
                         "current copy to check against)", 1)
    status, sha = gate_source(args.key, pin=args.pin, manifest=args.manifest,
                              quiet=args.quiet)
    result = {"command": "gate", "key": args.key, "status": status,
              "sha256": sha}
    if args.json:
        print(json.dumps(result))
        return 0
    print("gate:       %s — the copy is the pinned current one" % status)
    print("key:        %s (sha256 %s)" % (args.key, sha))
    return 0


def cmd_rebuild(args):
    """The maintainer's rebuild when GOG ships a new installer: the gate
    against the old pin, the fresh extraction, the re-encode of every payload
    against the new copy, the new manifest.  Publishing the artifact and the
    manifest externally stays the operator's action (the README)."""
    quiet, as_json = args.quiet, args.json
    t0 = time.time()
    with open(args.manifest) as f:
        old = json.load(f)
    if not isinstance(old, dict):
        raise LolFsError("%s: the old manifest is not a JSON object"
                         % args.manifest, 3)
    old_sha = old.get("copy", {}).get("sha256")
    if not old_sha:
        # the rebuild trigger IS the gate against the old pin; without it the
        # trigger is vacuous (changed would always be True) — refuse loudly
        raise LolFsError(
            "%s: the old manifest carries no copy sha256 — the rebuild trigger "
            "(the gate against the old pin) needs it" % args.manifest, 3)
    p = Progress(os.path.getsize(args.key), "rebuild: sha256 of the new copy", quiet)
    new_sha = sha256_file(args.key, progress=p)
    p.finish()
    changed = new_sha != old_sha
    if not changed and not args.force:
        if as_json:
            print(json.dumps({"command": "rebuild", "rebuilt": False,
                              "changed": False, "forced": False,
                              "old_copy_sha256": old_sha,
                              "new_copy_sha256": new_sha}))
            return 0
        print("rebuild:    the copy is the pinned one (sha256 %s) — GOG has "
              "not changed; nothing to rebuild (--force to redo anyway)"
              % new_sha)
        return 0
    result = {"command": "rebuild", "old_copy_sha256": old_sha,
              "new_copy_sha256": new_sha, "changed": changed,
              "forced": bool(args.force)}
    # 0. fail fast on the payload set BEFORE the expensive extract and the
    #    750 MB index build: an empty or missing --payloads must not cost a
    #    300 MB extraction and a full dictionary load first (F2).  A soft
    #    cross-check against the old manifest warns (never errors — a rebuild
    #    may legitimately change the payload set) if an old artifact is not
    #    covered by the new set, so a lost payload does not vanish from the
    #    new manifest silently.
    payloads = _walk_files(args.payloads)
    if not payloads:
        raise LolFsError("%s: no payload files to encode" % args.payloads, 1)
    old_names = set(a["name"] for a in old.get("artifacts", []) if a.get("name"))
    new_names = set(os.path.basename(rel) + ".lolfs" for _s, rel in payloads)
    uncovered = sorted(old_names - new_names)
    if uncovered:
        result["uncovered_old_artifacts"] = uncovered
        if not quiet:
            sys.stderr.write(
                "rebuild:    WARNING — %d old artifact(s) are not covered by "
                "the new payload set (%s); the new manifest will not carry "
                "them\n" % (len(uncovered),
                            ", ".join(uncovered[:5])
                            + (" ..." if len(uncovered) > 5 else "")))
    # 1. the fresh asset tree
    if args.no_extract:
        if not args.tree:
            raise LolFsError(
                "rebuild --no-extract needs --tree (the asset tree the new "
                "manifest records)", 1)
        if not os.path.isdir(args.tree):
            # a typo'd --tree would silently yield an empty manifest (the
            # review: _walk_files on a missing root returns [], rc 0)
            raise LolFsError("rebuild --tree %s: not a directory" % args.tree, 1)
        tree = args.tree
        result["extracted"] = None
    else:
        tree = args.tree_out or os.path.join(args.out, "tree")
        kind = _detect_kind(args.key)
        res = _run_extract(args.key, tree, kind, quiet=quiet,
                           workdir=args.workdir, keep_work=args.keep_work,
                           innoextract=args.innoextract)
        result["extracted"] = {"files": res["files"], "bytes": res["bytes"],
                               "mode": res["mode"]}
    # 2. the re-encode of every payload against the new copy — the payload
    #    tree is walked recursively (the HD pack lives in subfolders: a flat
    #    listdir would silently skip them), the relative structure is kept in
    #    --out, and every payload is stream-encoded (bounded RAM, one index)
    os.makedirs(args.out, exist_ok=True)
    rt = {}
    dic, keysize, keysha = load_dictionary(args.key, quiet=quiet, timings=rt)
    artifact_paths = []
    encoded = []
    for src, rel in payloads:
        dst = os.path.join(args.out, rel + ".lolfs")
        d = os.path.dirname(dst)
        if d:
            os.makedirs(d, exist_ok=True)
        st = encode_stream(src, dic, dst, quiet=quiet, timings=rt)
        artifact_paths.append(dst)
        encoded.append({"payload": rel, "size": st["count"],
                        "crc32": st["crc32"], "artifact": dst})
    result["encoded"] = encoded
    # 3. the new manifest
    m, mt = _build_manifest_dict(args.key, tree, artifact_paths, quiet)
    _atomic_write(args.manifest_out, (json.dumps(m, indent=1) + "\n").encode())
    result["manifest"] = args.manifest_out
    result["manifest_copy_sha256"] = m["copy"]["sha256"]
    result["timings_s"] = {**rt, **mt}
    result["total_s"] = round(time.time() - t0, 2)
    if as_json:
        print(json.dumps(result))
        return 0
    print("rebuild:    %s" % ("the copy changed (old pin %s, new %s)"
                               % (old_sha, new_sha) if changed else
                               "forced (--force; the copy is the pinned one)"))
    if result["extracted"]:
        print("extracted:  %d files, %d bytes -> %s"
              % (result["extracted"]["files"], result["extracted"]["bytes"], tree))
    print("encoded:    %d payloads -> %d artifacts (%s)"
          % (len(encoded), len(encoded), args.out))
    for e in encoded:
        print("            %s (%d bytes, crc32 %s)"
              % (e["payload"], e["size"], e["crc32"]))
    print("manifest:   %s (new pin %s)" % (args.manifest_out, m["copy"]["sha256"]))
    print("next:       publish the artifacts + the manifest externally; the "
          "repo stays code-only")
    print("time:       %.2f s" % result["total_s"])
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
    row("array('I').itemsize", array("I").itemsize == 4,
        "%d (the uint32-LE offset format needs 4)" % array("I").itemsize)
    ref = 196353632  # the pinned copy's size, for the worked example
    row("index memory", True,
        "4 bytes per byte of the copy (the %d-byte copy -> ~%d MiB)"
        % (ref, 4 * ref // (1 << 20)))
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

class _Parser(argparse.ArgumentParser):
    """argparse exits 2 on a usage error; the contract says 1 (2 is the
    key/gate failure code — a usage error must not collide with it)."""

    def error(self, message):
        self.print_usage(sys.stderr)
        sys.stderr.write("%s: error: %s\n" % (self.prog, message))
        raise SystemExit(1)


def main(argv=None):
    if array("I").itemsize != 4:
        sys.stderr.write("LOLFS FAIL: this Python's array('I') itemsize is %d, "
                         "the format needs 4\n" % array("I").itemsize)
        return 3
    ap = _Parser(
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
    common.add_argument("--debug", action="store_true",
                        help="on a malformed-input error (rc 3), also print "
                             "the full traceback — for debugging the tool "
                             "itself, so an internal bug is not masked as a "
                             "corrupt input")

    p = sub.add_parser("keyinfo", parents=[common],
                       help="the census of the dictionary")
    p.add_argument("key")
    p.set_defaults(fn=cmd_keyinfo)

    p = sub.add_parser("encode", parents=[common],
                       help="payload -> pi-fs offset-table artifact")
    p.add_argument("--key", required=True)
    p.add_argument("--in", dest="input", required=True)
    p.add_argument("--out", required=True)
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

    p = sub.add_parser("extract", parents=[common],
                       help="the copy -> the asset tree (GOG installer, ISO 9660, or a directory)")
    p.add_argument("source")
    p.add_argument("--out", required=True)
    p.add_argument("--kind", choices=["auto", "gog", "iso", "dir"],
                   default="auto")
    p.add_argument("--innoextract", help="the path of innoextract")
    p.add_argument("--workdir", help="where GAME.DAT is unpacked (default <out>/.gog_work)")
    p.add_argument("--keep-work", action="store_true",
                   help="keep the unpacked GAME.DAT after the extraction")
    p.add_argument("--pin", help="the sha256 the copy must match (the freshness gate)")
    p.add_argument("--manifest", help="a manifest whose copy pin gates the extraction")
    p.set_defaults(fn=cmd_extract)

    p = sub.add_parser("manifest", help="the manifest: the copy pin + the per-asset CRC")
    msub = p.add_subparsers(dest="mcmd", required=True)
    mb = msub.add_parser("build", parents=[common],
                         help="the copy pin, the per-asset CRC of a tree, the artifact headers")
    mb.add_argument("--key", required=True)
    mb.add_argument("--out", required=True)
    mb.add_argument("--extracted", help="the asset tree to census")
    mb.add_argument("--artifact", action="append", default=[],
                    help="an artifact to record (repeatable)")
    mb.set_defaults(fn=manifest_build)
    mv = msub.add_parser("verify", parents=[common],
                         help="re-check the copy pin, the assets and the artifacts")
    mv.add_argument("--manifest", required=True)
    mv.add_argument("--key", help="re-gate the copy against the manifest pin")
    mv.add_argument("--root", help="the asset tree root (required when the "
                                   "manifest records assets)")
    mv.add_argument("--artifacts-root", help="where the named artifacts are "
                                             "(default: the manifest's directory)")
    mv.set_defaults(fn=manifest_verify)

    p = sub.add_parser("gate", parents=[common],
                       help="the freshness gate: the copy must be the pinned current one")
    p.add_argument("key")
    p.add_argument("--pin", help="the sha256 of the current copy")
    p.add_argument("--manifest", help="a manifest whose copy pin is checked")
    p.set_defaults(fn=cmd_gate)

    p = sub.add_parser("rebuild", parents=[common],
                       help="the maintainer's rebuild on a GOG installer change")
    p.add_argument("--key", required=True, help="the new copy (the GOG installer)")
    p.add_argument("--manifest", required=True, help="the old manifest (its pin is the trigger)")
    p.add_argument("--payloads", required=True, help="the directory of the payload files to re-encode")
    p.add_argument("--out", required=True, help="where the new artifacts are written")
    p.add_argument("--manifest-out", required=True, help="where the new manifest is written")
    p.add_argument("--tree-out", help="where the fresh asset tree is extracted (default <out>/tree)")
    p.add_argument("--tree", help="with --no-extract: the asset tree the new manifest records")
    p.add_argument("--no-extract", action="store_true",
                   help="skip the extraction (--tree is required then)")
    p.add_argument("--force", action="store_true",
                   help="rebuild even when the copy did not change")
    p.add_argument("--innoextract", help="the path of innoextract")
    p.add_argument("--workdir", help="where GAME.DAT is unpacked")
    p.add_argument("--keep-work", action="store_true")
    p.set_defaults(fn=cmd_rebuild)

    p = sub.add_parser("doctor", help="the environment self-check")
    p.set_defaults(fn=cmd_doctor)

    args = ap.parse_args(argv)
    if sys.byteorder != "little":
        # after the parse, so --help and --version still work on a big-endian
        # host; the offset-reading commands refuse loudly below
        sys.stderr.write("LOLFS NOTE: big-endian host — the uint32-LE offsets "
                         "cannot be read here; the offset commands will refuse\n")
    try:
        return args.fn(args)
    except LolFsError as e:
        sys.stderr.write("LOLFS FAIL (code %d): %s\n" % (e.code, e))
        return e.code
    except KeyboardInterrupt:
        sys.stderr.write("LOLFS FAIL (code 130): interrupted\n")
        return 130
    except (struct.error, json.JSONDecodeError, UnicodeError, KeyError,
            AttributeError, ValueError, TypeError, OverflowError,
            ArithmeticError, MemoryError) as e:
        # a corrupt header, a corrupt manifest (a JSON list, a missing field),
        # a binary name, a hostile input: the loud, typed way — never a bare
        # traceback.  AttributeError covers a manifest that is valid JSON but
        # the wrong shape (a list has no .get); ArithmeticError covers the
        # ZeroDivisionError of the pure encode path and the FloatingPointError
        # of the numpy modulo guard (F1) — a bypassed absent-value check fails
        # loudly instead of tracing back.
        #
        # N1 (the independent review): catching this family masks an INTERNAL
        # bug as "corrupt input" — a regression in the tool would look like a
        # bad manifest.  --debug prints the traceback so the real error is
        # visible; the default stays the clean rc 3 for a user with bad input.
        if getattr(args, "debug", False):
            sys.stderr.write("LOLFS DEBUG: traceback (--debug; the error "
                             "below may be a bug in the tool, not the input):"
                             "\n")
            traceback.print_exc()
        sys.stderr.write("LOLFS FAIL (code 3): malformed input: %s: %s\n"
                         % (type(e).__name__, e))
        return 3
    except OSError as e:
        sys.stderr.write("LOLFS FAIL (code 3): %s\n" % e)
        return 3


if __name__ == "__main__":
    sys.exit(main())