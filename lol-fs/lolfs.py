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
  manifest verify --manifest M [--key K] [--root DIR]
                                         re-check the copy pin, the assets and
                                         the artifacts; rc 2 with the problems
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
3 the artifact failed (truncated, corrupt, unknown form) or the host is
big-endian;  1 usage.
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
        filled = min(int(pct * self.BAR / 100.0), self.BAR)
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
    block_size = struct.unpack("<H", blk[100:102])[0]
    if block_size != SECTOR:
        # the GOG image LOL_V102 of this title (measured 16.12.2026) carries
        # the logical block size at 128..131 (LE u16 + BE u16), not at the
        # standard 100..101 — accept both, fail loudly on neither
        alt = struct.unpack("<H", blk[128:130])[0]
        alt_be = struct.unpack(">H", blk[130:132])[0]
        if alt == SECTOR or alt_be == SECTOR:
            block_size = SECTOR
        else:
            f.close()
            raise LolFsError(
                "%s: ISO 9660 logical block size %d (128: %d/%d), only %d is "
                "supported" % (path, block_size, alt, alt_be, SECTOR), 3)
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


def _iso_name(ident):
    """The file identifier to a safe relative name (the ";N" version suffix
    of the 8.3 format is dropped)."""
    name = ident.decode("ascii", "replace")
    name = re.sub(r";\d*$", "", name)
    if not name or name in (".", "..") or "/" in name or "\\" in name:
        raise LolFsError("unsafe ISO 9660 file identifier %r" % (ident,), 3)
    return name


def iso_entries(f, extent, size, prefix="", depth=0, seen=None):
    """Every file of a directory tree: (relpath, extent, size), recursively."""
    if depth > 16:
        raise LolFsError("the ISO directory tree is deeper than 16", 3)
    seen = seen if seen is not None else set()
    key = (extent, size)
    if key in seen:
        raise LolFsError("the ISO directory tree has a cycle at (%d, %d)"
                         % (extent, size), 3)
    seen.add(key)
    f.seek(extent * SECTOR)
    data = f.read(size)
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
            out.extend(iso_entries(f, ext, esize, prefix + name + "/",
                                   depth + 1, seen))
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
        entries = iso_entries(f, pvd["root_extent"], pvd["root_size"])
        _iso_check_contiguous(entries, image_size)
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
        try:
            os.unlink(game_dat)
            os.rmdir(workdir)
        except OSError:
            pass
    return res


def extract_dir(src, outdir, quiet=False):
    """A directory (an EA App install) -> a copy of the tree as the assets."""
    t0 = time.time()
    files = []
    for root, _dirs, names in os.walk(src):
        for n in names:
            files.append(os.path.join(root, n))
    files.sort()
    total = sum(os.path.getsize(p) for p in files)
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
    Returns (status, sha256) — the sha is computed once, the callers report it."""
    if manifest:
        with open(manifest) as f:
            m = json.load(f)
        copy = m.get("copy", {})
        pin = copy.get("sha256") or pin
        if not pin:
            raise LolFsError("%s: the manifest carries no copy sha256"
                             % manifest, 3)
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
    """The LOLFS1 header only (the body stays unread — a multi-GB artifact
    must not be pulled into memory for the manifest)."""
    with open(path, "rb") as f:
        head = f.read(HEADER_SIZE)
        if len(head) < HEADER_SIZE:
            raise LolFsError(
                "%s: the artifact is truncated: the header holds %d of %d bytes"
                % (path, len(head), HEADER_SIZE), 3)
        magic, form, keysha, keysize, paylen, crc = HEADER.unpack(head)
        if magic != MAGIC:
            raise LolFsError("%s: not a LOL-FS artifact: magic %r"
                             % (path, magic), 3)
        if form != FORM_OFFSETS:
            raise LolFsError("%s: unknown form %d" % (path, form), 3)
    return {"path": path, "form": form, "copy_sha256": keysha.hex(),
            "copy_size": keysize, "payload_size": paylen,
            "payload_crc32": "%08x" % crc, "file_size": os.path.getsize(path)}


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
    out = []
    for dirpath, _dirs, names in os.walk(root):
        for n in names:
            p = os.path.join(dirpath, n)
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
        m["assets_root"] = extracted
    for a in artifact_paths:
        entry = read_artifact_header(a)
        entry["file_sha256"] = sha256_file(a)
        m["artifacts"].append(entry)
    return m, t


def manifest_build(args):
    m, t = _build_manifest_dict(args.key, args.extracted, args.artifact,
                                args.quiet)
    with open(args.out, "w") as f:
        json.dump(m, f, indent=1)
        f.write("\n")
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
    if m.get("format") != "lolfs-manifest-1":
        raise LolFsError("%s: unknown manifest format %r"
                         % (args.manifest, m.get("format")), 3)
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
        root = args.root or m.get("assets_root", ".")
        if not os.path.isdir(root):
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
    for e in m.get("artifacts", []):
        artifacts_res["checked"] += 1
        pth = e["path"]
        if not os.path.exists(pth):
            problems.append("artifact %s: absent" % pth)
            continue
        try:
            cur = read_artifact_header(pth)
            fsha = sha256_file(pth)
        except (OSError, LolFsError) as ex:
            problems.append("artifact %s: %s" % (pth, ex))
            continue
        bad = []
        if cur["copy_sha256"] != e["copy_sha256"]:
            bad.append("copy pin %s != %s" % (cur["copy_sha256"], e["copy_sha256"]))
        if cur["payload_size"] != e["payload_size"]:
            bad.append("payload size %d != %d" % (cur["payload_size"], e["payload_size"]))
        if cur["payload_crc32"] != e["payload_crc32"]:
            bad.append("payload crc32 %s != %s" % (cur["payload_crc32"], e["payload_crc32"]))
        if fsha != e.get("file_sha256"):
            bad.append("file sha256 %s != %s" % (fsha, e.get("file_sha256")))
        if bad:
            problems.append("artifact %s: %s" % (pth, "; ".join(bad)))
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
    old_sha = old.get("copy", {}).get("sha256")
    p = Progress(os.path.getsize(args.key), "rebuild: sha256 of the new copy", quiet)
    new_sha = sha256_file(args.key, progress=p)
    p.finish()
    changed = new_sha != old_sha
    if not changed and not args.force:
        print("rebuild:    the copy is the pinned one (sha256 %s) — GOG has "
              "not changed; nothing to rebuild (--force to redo anyway)"
              % new_sha)
        return 0
    result = {"command": "rebuild", "old_copy_sha256": old_sha,
              "new_copy_sha256": new_sha, "changed": changed,
              "forced": bool(args.force)}
    # 1. the fresh asset tree
    if args.no_extract:
        if not args.tree:
            raise LolFsError(
                "rebuild --no-extract needs --tree (the asset tree the new "
                "manifest records)", 1)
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
    # 2. the re-encode of every payload against the new copy
    os.makedirs(args.out, exist_ok=True)
    rt = {}
    dic, keysize, keysha = load_dictionary(args.key, quiet=quiet, timings=rt)
    payload_names = sorted(n for n in os.listdir(args.payloads)
                           if os.path.isfile(os.path.join(args.payloads, n)))
    if not payload_names:
        raise LolFsError("%s: no payload files to encode" % args.payloads, 1)
    artifact_paths = []
    encoded = []
    for name in payload_names:
        src = os.path.join(args.payloads, name)
        with open(src, "rb") as f:
            payload = f.read()
        offsets = encode_payload(payload, dic, quiet=quiet)
        crc = zlib.crc32(payload)
        dst = os.path.join(args.out, name + ".lolfS")
        write_artifact(dst, keysize, keysha, len(payload), crc, offsets)
        artifact_paths.append(dst)
        encoded.append({"payload": name, "size": len(payload),
                        "crc32": "%08x" % crc, "artifact": dst})
    result["encoded"] = encoded
    # 3. the new manifest
    m, mt = _build_manifest_dict(args.key, tree, artifact_paths, quiet)
    with open(args.manifest_out, "w") as f:
        json.dump(m, f, indent=1)
        f.write("\n")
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
    mv.add_argument("--root", help="the asset tree root (default: the recorded one)")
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
    try:
        return args.fn(args)
    except LolFsError as e:
        sys.stderr.write("LOLFS FAIL (code %d): %s\n" % (e.code, e))
        return e.code
    except (struct.error, json.JSONDecodeError, UnicodeError) as e:
        # a corrupt header, a corrupt manifest, a binary name: the loud way
        sys.stderr.write("LOLFS FAIL (code 3): malformed input: %s\n" % e)
        return 3
    except OSError as e:
        sys.stderr.write("LOLFS FAIL (code 3): %s\n" % e)
        return 3


if __name__ == "__main__":
    sys.exit(main())