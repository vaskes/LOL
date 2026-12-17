#!/usr/bin/env python3
"""The tests of the LOL-FS pi-fs offset-table assembler (lol-fs/lolfs.py).

Synthetic dictionaries only — no bytes of the game in the repository.  The
dictionaries are splitmix64 streams, the payloads are derived from them the
same way, so every test is deterministic and reproducible.

Run:  python3 lol-fs/tests/test_lolfs.py
"""

import hashlib
import importlib.util
import io
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import zlib
from array import array

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location(
    "lolfs", os.path.join(HERE, os.pardir, "lolfs.py"))
lolfs = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lolfs)

DICT_A_SEED = 0xC0FFEE1234
DICT_B_SEED = 0xBADF00D1
DICT_SIZE = 1 << 20  # 1 MiB synthetic dictionary

# The artifact sha256 for the fixed golden input (key = synth(64 KiB, 0xC0FFEE),
# payload = synth(4096, 0xC0FFEE)) — pins the encoding format across versions:
# if splitmix64, the offset layout, or the header changes, this hash changes.
# (LOLFS2: the 94-byte header with the payload sha256; the LOLFS1 golden was
# 790358f6… before the format change.)
GOLDEN_ARTIFACT_SHA256 = ("8db8b2d59bea205156911795bb4b5b8e"
                          "97aeac51e83cf6d6d226da3ee78cbd3e")


def synth(n, seed):
    """A deterministic pseudo-random byte stream (the synthetic dictionary)."""
    out = bytearray(n)
    x = seed & lolfs.MASK64
    for i in range(n):
        x = lolfs.splitmix64(x ^ (i + 1))
        out[i] = x & 0xFF
    return bytes(out)


class LolfSTestCase(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.mkdtemp(prefix="lolfs-test-")
        cls.dict_a_path = os.path.join(cls.tmp, "dict_a.bin")
        cls.dict_b_path = os.path.join(cls.tmp, "dict_b.bin")
        cls.dict_a = synth(DICT_SIZE, DICT_A_SEED)
        cls.dict_b = synth(DICT_SIZE, DICT_B_SEED)
        with open(cls.dict_a_path, "wb") as f:
            f.write(cls.dict_a)
        with open(cls.dict_b_path, "wb") as f:
            f.write(cls.dict_b)
        cls.dic = lolfs.Dictionary(cls.dict_a, quiet=True)
        cls.sha_a = lolfs.sha256_file(cls.dict_a_path)

    def setUp(self):
        self._err = sys.stderr
        sys.stderr = io.StringIO()  # the progress noise stays out of the test log

    def tearDown(self):
        sys.stderr = self._err

    @classmethod
    def tearDownClass(cls):
        for name in os.listdir(cls.tmp):
            os.unlink(os.path.join(cls.tmp, name))
        os.rmdir(cls.tmp)

    def _roundtrip(self, payload, dic=None, dict_path=None):
        dic = dic or self.dic
        dict_path = dict_path or self.dict_a_path
        offsets = lolfs.encode_payload(payload, dic)
        art = os.path.join(self.tmp, "art.bin")
        lolfs.write_artifact(art, dic.size, lolfs.sha256_file(dict_path),
                             len(payload), zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), offsets)
        keysha, keysize, paylen, crc, paysha, body = lolfs.read_artifact(art)
        out = lolfs.decode_payload(dict_path, keysha, keysize, paylen, crc,
                                   body, paysha)
        self.assertEqual(out, payload)
        return art, offsets

    # ------------------------------------------------------------ census

    def test_census_all_values_present(self):
        c = self.dic.census()
        self.assertEqual(c["values_present"], 256)
        self.assertGreater(c["min_count"], 0)

    def test_index_positions_are_the_real_positions(self):
        # every indexed position really holds its value in the dictionary
        for v in (0, 1, 0x41, 0xFF):
            s0, s1 = self.dic.starts[v], self.dic.starts[v + 1]
            self.assertGreater(s1 - s0, 0)
            for o in self.dic.pv[v][:64]:
                self.assertEqual(self.dict_a[o], v)
            self.assertEqual(self.dict_a[self.dic.pv[v][-1]], v)

    # -------------------------------------------------------- round trips

    def test_roundtrip_empty(self):
        self._roundtrip(b"")

    def test_roundtrip_single_bytes(self):
        self._roundtrip(bytes(range(256)))

    def test_roundtrip_random_64k(self):
        self._roundtrip(synth(1 << 16, DICT_B_SEED ^ 0x5A5A))

    def test_roundtrip_runs(self):
        self._roundtrip(b"\x00" * 4096)
        self._roundtrip(b"\xff" * 4096)
        self._roundtrip(b"\x00" * 100 + synth(1000, 7) + b"\xff" * 100)

    def test_determinism(self):
        payload = synth(4096, 99)
        a = lolfs.encode_payload(payload, self.dic)
        b = lolfs.encode_payload(payload, self.dic)
        self.assertEqual(a.tobytes(), b.tobytes())

    # ------------------------------------- the offsets span the whole body

    def test_offsets_span_the_whole_dictionary(self):
        """The operator's requirement (16.12.2026): the offsets point into
        the WHOLE body of the dictionary, not into its first 1024 bytes."""
        payload = synth(1 << 16, DICT_B_SEED ^ 0xA5A5)
        art, offsets = self._roundtrip(payload)
        self.assertEqual(len(offsets), len(payload))
        self.assertGreaterEqual(max(offsets), DICT_SIZE - 4096,
                                "the offsets must reach the far end of the body")
        below = sum(1 for o in offsets if o < 1024)
        self.assertLess(below / len(offsets), 0.01,
                        "less than 1% of the offsets may fall in the first 1024 bytes")
        for o in offsets:
            self.assertLess(o, DICT_SIZE)
        # every offset of a payload byte of value v is a position of v in the
        # dictionary (the coordinates really are coordinates of that value)
        for v in (0, 0x41, 0xFF):
            positions = set(self.dic.pv[v])
            chosen = [offsets[i] for i in range(len(payload)) if payload[i] == v]
            self.assertTrue(chosen, "value %d must occur in the payload" % v)
            for o in chosen:
                self.assertIn(o, positions)

    def test_offset_stats_coverage(self):
        payload = synth(1 << 16, 0x1234)
        offsets = lolfs.encode_payload(payload, self.dic)
        st = lolfs.offset_stats(offsets, DICT_SIZE, full=True)
        self.assertEqual(st["buckets_covered"], (DICT_SIZE >> 20) + 1 - 1)
        self.assertLess(st["frac_below_1024"], 0.01)
        self.assertGreater(st["mean"], DICT_SIZE // 4)
        self.assertLess(st["mean"], DICT_SIZE * 3 // 4)

    # ------------------------------------------------------- loud failures

    def test_wrong_dictionary_fails_loudly(self):
        payload = synth(1024, 5)
        offsets = lolfs.encode_payload(payload, self.dic)
        art = os.path.join(self.tmp, "art_wrong.bin")
        lolfs.write_artifact(art, DICT_SIZE, self.sha_a, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), offsets)
        keysha, keysize, paylen, crc, _paysha, body = lolfs.read_artifact(art)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.decode_payload(self.dict_b_path, keysha, keysize, paylen,
                                 crc, body)
        self.assertEqual(cm.exception.code, 2)
        self.assertIn("not the pinned copy", str(cm.exception))

    def test_corrupt_dictionary_fails_loudly(self):
        corrupt = bytearray(self.dict_a)
        corrupt[DICT_SIZE // 2] ^= 0x01
        path = os.path.join(self.tmp, "dict_corrupt.bin")
        with open(path, "wb") as f:
            f.write(bytes(corrupt))
        payload = synth(256, 6)
        offsets = lolfs.encode_payload(payload, self.dic)
        art = os.path.join(self.tmp, "art_corrupt.bin")
        lolfs.write_artifact(art, DICT_SIZE, self.sha_a, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), offsets)
        keysha, keysize, paylen, crc, _paysha, body = lolfs.read_artifact(art)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.decode_payload(path, keysha, keysize, paylen, crc, body)
        self.assertEqual(cm.exception.code, 2)

    def test_truncated_artifact_fails_loudly(self):
        payload = synth(1024, 8)
        offsets = lolfs.encode_payload(payload, self.dic)
        art = os.path.join(self.tmp, "art_trunc.bin")
        lolfs.write_artifact(art, DICT_SIZE, self.sha_a, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), offsets)
        with open(art, "rb") as f:
            data = f.read()
        with open(art, "wb") as f:
            f.write(data[:-4])
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.read_artifact(art)
        self.assertEqual(cm.exception.code, 3)

    def test_corrupt_offset_fails_on_crc(self):
        payload = synth(1024, 10)
        offsets = lolfs.encode_payload(payload, self.dic)
        # replace the first offset with a position holding a DIFFERENT value
        v0 = payload[0]
        v1 = (v0 + 1) & 0xFF
        s = self.dic.starts[v1]
        bad = array("I", offsets.tobytes())
        bad[0] = self.dic.pos[s]
        art = os.path.join(self.tmp, "art_badoff.bin")
        lolfs.write_artifact(art, DICT_SIZE, self.sha_a, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), bad)
        keysha, keysize, paylen, crc, _paysha, body = lolfs.read_artifact(art)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.decode_payload(self.dict_a_path, keysha, keysize, paylen,
                                 crc, body)
        self.assertEqual(cm.exception.code, 3)
        self.assertIn("CRC", str(cm.exception))

    def test_out_of_range_offset_fails_loudly(self):
        payload = synth(64, 11)
        offsets = lolfs.encode_payload(payload, self.dic)
        bad = array("I", offsets.tobytes())
        bad[0] = DICT_SIZE  # one past the end of the body
        art = os.path.join(self.tmp, "art_oor.bin")
        lolfs.write_artifact(art, DICT_SIZE, self.sha_a, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), bad)
        keysha, keysize, paylen, crc, _paysha, body = lolfs.read_artifact(art)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.decode_payload(self.dict_a_path, keysha, keysize, paylen,
                                 crc, body)
        self.assertEqual(cm.exception.code, 3)

    def test_absent_value_fails_loudly(self):
        # a dictionary that holds only the values 0..3
        data = bytes((i * 7 + (i >> 3)) & 3 for i in range(1 << 14))
        dic = lolfs.Dictionary(data)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.encode_payload(b"\x41", dic)
        self.assertEqual(cm.exception.code, 2)
        self.assertIn("absent", str(cm.exception))
        # a payload of only the present values still encodes
        good = bytes((i * 13) & 3 for i in range(512))
        offsets = lolfs.encode_payload(good, dic)
        self.assertEqual(len(offsets), len(good))

    # ---------------------------------------------------------------- CLI

    def test_cli_exit_codes(self):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        payload_path = os.path.join(self.tmp, "payload.bin")
        with open(payload_path, "wb") as f:
            f.write(synth(2048, 21))
        art = os.path.join(self.tmp, "art_cli.bin")
        out = os.path.join(self.tmp, "out_cli.bin")
        r = subprocess.run([sys.executable, tool, "encode", "--key",
                            self.dict_a_path, "--in", payload_path, "--out", art],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("coverage", r.stdout)
        r = subprocess.run([sys.executable, tool, "verify", "--key",
                            self.dict_a_path, "--in", art],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("crc32", r.stdout)
        r = subprocess.run([sys.executable, tool, "decode", "--key",
                            self.dict_b_path, "--in", art, "--out", out],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)
        self.assertIn("not the pinned copy", r.stderr)

    # ------------------------------------------------------- progress and JSON

    def test_human_and_eta(self):
        self.assertEqual(lolfs.human(1023), "1023 B")
        self.assertEqual(lolfs.human(1024), "1.0 KiB")
        self.assertEqual(lolfs.human(196353632), "187.3 MiB")
        self.assertEqual(lolfs.fmt_eta(65), "1:05")
        self.assertEqual(lolfs.fmt_eta(3661), "1:01:01")
        self.assertEqual(lolfs.fmt_eta(-3), "0:00")

    def test_progress_bar_stderr_only(self):
        import io
        buf = io.StringIO()
        p = lolfs.Progress(100, "test", stream=buf)  # not a tty: the 10% lines
        for d in (10, 50, 100):
            p.update(d)
        p.finish("done")
        text = buf.getvalue()
        self.assertIn("%", text)
        self.assertIn("ETA", text)
        self.assertIn("test: 100 B of 100 B", text)

    def test_progress_quiet_is_silent(self):
        import io
        buf = io.StringIO()
        p = lolfs.Progress(100, "test", quiet=True, stream=buf)
        p.update(50)
        p.finish()
        self.assertEqual(buf.getvalue(), "")

    def test_cli_json_and_version_and_doctor(self):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        import json as _json
        r = subprocess.run([sys.executable, tool, "--version"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("lolfs " + lolfs.LOLFS_VERSION, r.stdout)
        r = subprocess.run([sys.executable, tool, "doctor"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("[ok] python", r.stdout)
        self.assertIn("[ok] little-endian host", r.stdout)
        payload_path = os.path.join(self.tmp, "payload_j.bin")
        with open(payload_path, "wb") as f:
            f.write(synth(4096, 22))
        art = os.path.join(self.tmp, "art_j.lolfs")
        r = subprocess.run([sys.executable, tool, "encode", "--key",
                            self.dict_a_path, "--in", payload_path,
                            "--out", art, "--json", "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        doc = _json.loads(r.stdout)
        self.assertEqual(doc["command"], "encode")
        self.assertEqual(doc["payload"]["size"], 4096)
        self.assertEqual(doc["artifact"]["size"], lolfs.HEADER_SIZE + 4 * 4096)
        self.assertIn("min", doc["offsets"])
        r = subprocess.run([sys.executable, tool, "decode", "--key",
                            self.dict_a_path, "--in", art,
                            "--out", os.path.join(self.tmp, "out_j.bin"),
                            "--json", "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        doc = _json.loads(r.stdout)
        self.assertEqual(doc["payload"]["size"], 4096)
        self.assertEqual(doc["crc32"], "%08x" % zlib.crc32(synth(4096, 22)))

    def test_container_is_LOLFS2_with_legacy_read(self):
        # LOLFS2: the header carries the payload sha256; the legacy LOLFS1
        # layout stays defined (old artifacts remain readable, CRC-only)
        self.assertEqual(lolfs.HEADER.size, 94)
        self.assertEqual(lolfs.MAGIC, b"LOLFS2\x00\x00")
        self.assertEqual(lolfs.HEADER.format, "<8sH32sQQI32s")
        self.assertEqual(lolfs.HEADER_LEGACY.size, 62)
        self.assertEqual(lolfs.MAGIC_LEGACY, b"LOLFS1\x00\x00")

    def test_legacy_lolfs1_artifact_still_decodes(self):
        # backward compat: a LOLFS1 artifact (62-byte header, no payload
        # sha256) still decodes — the CRC-only integrity path, so any
        # pre-LOLFS2 artifact remains readable
        payload = synth(1024, 21)
        offsets = lolfs.encode_payload(payload, self.dic)
        art = os.path.join(self.tmp, "legacy.lolfs")
        head = lolfs.HEADER_LEGACY.pack(lolfs.MAGIC_LEGACY, lolfs.FORM_OFFSETS,
                                        bytes.fromhex(self.sha_a), DICT_SIZE,
                                        len(payload), zlib.crc32(payload))
        with open(art, "wb") as f:
            f.write(head)
            offsets.tofile(f)
        keysha, keysize, paylen, crc, paysha = lolfs._read_header(art)
        self.assertIsNone(paysha)  # LOLFS1: the header carries no payload sha256
        out = os.path.join(self.tmp, "legacy.out")
        lolfs.decode_stream(self.dict_a_path, keysha, keysize, paylen, crc,
                            art, out, quiet=True, gated=True)
        with open(out, "rb") as f:
            self.assertEqual(f.read(), payload)


def build_synthetic_iso(path, overlap=False, dup=False, ghost_dir=False,
                        big_size=False, nul_name=False):
    """A minimal synthetic ISO 9660 image — no game bytes: PVD at sector 16,
    terminator at 17, root directory at 18, files at 19/20-22/24, the SUBDIR
    at 23, 32 sectors of 2048 bytes.  With overlap=True the TEST1 record is
    moved onto the extent of BIG.BIN (the multi-extent trap).  With dup=True a
    second record with the same name as TEST1 sits on a free extent (the
    duplicate-name trap: a silent overwrite without the guard).  With
    ghost_dir=True the SUBDIR extent lies past the image end; with big_size=True
    its declared size is 0xFFFFFFFF (the corrupt-directory traps); with
    nul_name=True a file identifier carries a NUL byte (the binary-name trap)."""
    SEC = 2048
    sectors = {}

    def put(n, data):
        sectors[n] = (data + bytes(SEC))[:SEC]

    def rec(name, extent, size, flags):
        r = bytearray(33 + len(name))
        r[0] = 33 + len(name)
        struct.pack_into("<I", r, 2, extent)
        struct.pack_into(">I", r, 6, extent)
        struct.pack_into("<I", r, 10, size)
        struct.pack_into(">I", r, 14, size)
        r[18:25] = bytes([94, 12, 16, 0, 0, 0, 0])
        r[25] = flags
        r[28:32] = bytes([1, 0, 0, 1])
        r[32] = len(name)
        r[33:] = name
        return bytes(r)

    pvd = bytearray(SEC)
    pvd[0] = 1
    pvd[1:6] = b"CD001"
    pvd[6] = 1
    pvd[8:40] = b"SYNTH              "
    pvd[40:72] = b"SYNTH_TEST          "
    struct.pack_into("<I", pvd, 80, 32)
    struct.pack_into(">I", pvd, 84, 32)
    # the logical block size at the standard field 128..131 (LE + BE u16); the
    # reserved region at 100..101 stays zero (the operator's review: reading
    # 100 as "standard" could accept a 512-byte image with garbage there)
    struct.pack_into("<H", pvd, 128, SEC)
    struct.pack_into(">H", pvd, 130, SEC)
    rr = bytearray(34)
    rr[0] = 34
    struct.pack_into("<I", rr, 2, 18)
    struct.pack_into(">I", rr, 6, 18)
    struct.pack_into("<I", rr, 10, SEC)
    struct.pack_into(">I", rr, 14, SEC)
    rr[18:25] = bytes([94, 12, 16, 0, 0, 0, 0])
    rr[25] = 0x02
    rr[28:32] = bytes([1, 0, 0, 1])
    rr[32] = 1
    rr[33] = 0x00
    pvd[156:190] = rr
    put(16, bytes(pvd))
    term = bytearray(SEC)
    term[0] = 255
    term[1:6] = b"CD001"
    term[6] = 1
    put(17, bytes(term))
    root_recs = [
        rec(b"\x00", 18, SEC, 0x02),
        rec(b"\x01", 18, SEC, 0x02),
        rec(b"EV\x00IL;1" if nul_name else b"TEST1;1",
            20 if overlap else 19, 11, 0x00),
        rec(b"BIG.BIN;1", 20, 5000, 0x00),
        rec(b"SUBDIR", 9999 if ghost_dir else 23,
            0xFFFFFFFF if big_size else SEC, 0x02),
        rec(b"EMPTY;1", 26, 0, 0x00),
    ]
    if dup:
        root_recs.append(rec(b"TEST1;1", 25, 11, 0x00))
    root = b"".join(root_recs)
    put(18, root)
    subdir = (rec(b"\x00", 23, SEC, 0x02) + rec(b"\x01", 23, SEC, 0x02)
              + rec(b"INNER.TXT;1", 24, 15, 0x00))
    put(23, subdir)
    big = synth(5000, 79)
    put(19, b"HELLO LOLFS")
    put(20, big[0:2048])
    put(21, big[2048:4096])
    put(22, big[4096:5000])
    put(24, b"THE INNER FILE\n")
    put(25, b"HELLO LOLFS")
    with open(path, "wb") as f:
        for n in range(32):
            f.write(sectors.get(n, bytes(SEC)))


class ExtractorTest(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="lolfs-extract-")
        self._err = sys.stderr
        sys.stderr = io.StringIO()  # the progress noise stays out

    def tearDown(self):
        sys.stderr = self._err
        shutil.rmtree(self.tmp, ignore_errors=True)

    def test_extract_synthetic_iso(self):
        iso = os.path.join(self.tmp, "synth.iso")
        build_synthetic_iso(iso)
        out = os.path.join(self.tmp, "iso_out")
        res = lolfs.extract_iso(iso, out, quiet=True)
        self.assertEqual(res["mode"], "iso")
        self.assertEqual(res["volume_id"], "SYNTH_TEST")
        self.assertEqual(res["files"], 4)
        self.assertEqual(res["bytes"], 11 + 5000 + 15)
        with open(os.path.join(out, "TEST1"), "rb") as f:
            self.assertEqual(f.read(), b"HELLO LOLFS")
        with open(os.path.join(out, "BIG.BIN"), "rb") as f:
            self.assertEqual(f.read(), synth(5000, 79))
        with open(os.path.join(out, "SUBDIR", "INNER.TXT"), "rb") as f:
            self.assertEqual(f.read(), b"THE INNER FILE\n")
        self.assertEqual(os.path.getsize(os.path.join(out, "EMPTY")), 0)

    def test_extract_rejects_non_iso(self):
        bad = os.path.join(self.tmp, "bad.iso")
        with open(bad, "wb") as f:
            f.write(synth(64 * 2048, 5))
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.iso_open(bad)
        self.assertEqual(cm.exception.code, 3)
        self.assertIn("not an ISO 9660 image", str(cm.exception))

    def test_extract_rejects_overlapping_records(self):
        iso = os.path.join(self.tmp, "overlap.iso")
        build_synthetic_iso(iso, overlap=True)
        out = os.path.join(self.tmp, "overlap_out")
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.extract_iso(iso, out, quiet=True)
        self.assertEqual(cm.exception.code, 3)
        self.assertIn("multi-extent or overlapping", str(cm.exception))

    def test_extract_dir_mode(self):
        src = os.path.join(self.tmp, "ea_src")
        os.makedirs(os.path.join(src, "sub"))
        with open(os.path.join(src, "A.PAK"), "wb") as f:
            f.write(synth(1000, 3))
        with open(os.path.join(src, "sub", "B.DIP"), "wb") as f:
            f.write(synth(500, 4))
        out = os.path.join(self.tmp, "dir_out")
        res = lolfs.extract_dir(src, out, quiet=True)
        self.assertEqual(res["mode"], "dir")
        self.assertEqual(res["files"], 2)
        self.assertEqual(res["bytes"], 1500)
        with open(os.path.join(out, "A.PAK"), "rb") as f:
            self.assertEqual(f.read(), synth(1000, 3))
        with open(os.path.join(out, "sub", "B.DIP"), "rb") as f:
            self.assertEqual(f.read(), synth(500, 4))

    def test_extract_cli_auto_kind_and_gate(self):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        iso = os.path.join(self.tmp, "cli.iso")
        build_synthetic_iso(iso)
        sha = lolfs.sha256_file(iso)
        out1 = os.path.join(self.tmp, "cli_out1")
        r = subprocess.run([sys.executable, tool, "extract", iso, "--out",
                            out1, "--pin", sha, "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("files:      4", r.stdout)
        self.assertIn("gate:       ok", r.stdout)
        out2 = os.path.join(self.tmp, "cli_out2")
        r = subprocess.run([sys.executable, tool, "extract", iso, "--out",
                            out2, "--pin", "0" * 64, "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)
        self.assertIn("freshness gate", r.stderr)
        # auto: a directory source
        src = os.path.join(self.tmp, "cli_src")
        os.makedirs(src)
        with open(os.path.join(src, "X.PAK"), "wb") as f:
            f.write(synth(10, 6))
        out3 = os.path.join(self.tmp, "cli_out3")
        r = subprocess.run([sys.executable, tool, "extract", src, "--out",
                            out3, "--json", "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        import json as _json
        doc = _json.loads(r.stdout)
        self.assertEqual(doc["mode"], "dir")
        self.assertEqual(doc["gate"], "skipped")
        self.assertEqual(doc["files"], 1)
        # auto: an unknown source fails loudly
        bad = os.path.join(self.tmp, "bad.bin")
        with open(bad, "wb") as f:
            f.write(synth(4096, 7))
        r = subprocess.run([sys.executable, tool, "extract", bad, "--out",
                            os.path.join(self.tmp, "cli_out4"), "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 3)
        self.assertIn("unknown source", r.stderr)

    def test_extract_cli_gog_needs_innoextract_or_pe(self):
        # a non-MZ file forced into the gog kind fails loudly before anything else
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        bad = os.path.join(self.tmp, "notpe.exe")
        with open(bad, "wb") as f:
            f.write(synth(4096, 8))
        r = subprocess.run([sys.executable, tool, "extract", bad, "--out",
                            os.path.join(self.tmp, "gog_out"), "--kind",
                            "gog", "--quiet"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 3)
        self.assertIn("MZ", r.stderr)


class ManifestTest(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="lolfs-manifest-")
        self._err = sys.stderr
        sys.stderr = io.StringIO()
        self.key = os.path.join(self.tmp, "key.bin")
        with open(self.key, "wb") as f:
            f.write(synth(1 << 16, 0xC0FFEE1234))
        self.sha = lolfs.sha256_file(self.key)
        self.tree = os.path.join(self.tmp, "tree")
        os.makedirs(os.path.join(self.tree, "DATA"))
        with open(os.path.join(self.tree, "DATA", "A.PAK"), "wb") as f:
            f.write(synth(2048, 11))
        with open(os.path.join(self.tree, "MAIN.EXE"), "wb") as f:
            f.write(synth(1024, 12))
        payload = synth(4096, 13)
        ppath = os.path.join(self.tmp, "payload.bin")
        with open(ppath, "wb") as f:
            f.write(payload)
        self.art = os.path.join(self.tmp, "art.lolfs")
        with open(self.key, "rb") as f:
            dic = lolfs.Dictionary(f.read(), quiet=True)
        offsets = lolfs.encode_payload(payload, dic, quiet=True)
        lolfs.write_artifact(self.art, 1 << 16, self.sha, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), offsets)
        self.manifest = os.path.join(self.tmp, "manifest.json")

    def tearDown(self):
        sys.stderr = self._err
        shutil.rmtree(self.tmp, ignore_errors=True)

    def _cli(self, *args):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        return subprocess.run([sys.executable, tool] + list(args),
                              capture_output=True, text=True)

    def _build(self):
        r = self._cli("manifest", "build", "--key", self.key, "--out",
                      self.manifest, "--extracted", self.tree,
                      "--artifact", self.art, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)

    def test_build_and_verify_round(self):
        self._build()
        import json as _json
        with open(self.manifest) as f:
            m = _json.load(f)
        self.assertEqual(m["format"], "lolfs-manifest-1")
        self.assertEqual(m["copy"]["sha256"], self.sha)
        self.assertEqual(m["copy"]["size"], 1 << 16)
        self.assertEqual(len(m["assets"]), 2)
        self.assertEqual(len(m["artifacts"]), 1)
        self.assertEqual(m["artifacts"][0]["payload_size"], 4096)
        # N1: the LOLFS2 header payload sha256 is recorded in the manifest
        self.assertEqual(len(m["artifacts"][0]["payload_sha256"]), 64)
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--key", self.key, "--root", self.tree, "--quiet")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("verify:     ok", r.stdout)

    def test_verify_detects_tampered_asset(self):
        self._build()
        with open(os.path.join(self.tree, "MAIN.EXE"), "r+b") as f:
            f.seek(10)
            b = f.read(1)
            f.seek(10)
            f.write(bytes([(b[0] ^ 0x01)]))
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--root", self.tree, "--quiet")
        self.assertEqual(r.returncode, 2)
        self.assertIn("MAIN.EXE", r.stdout)
        self.assertIn("FAILED", r.stdout)

    def test_verify_detects_tampered_artifact(self):
        self._build()
        with open(self.art, "r+b") as f:
            f.seek(lolfs.HEADER_SIZE + 100)
            b = f.read(1)
            f.seek(lolfs.HEADER_SIZE + 100)
            f.write(bytes([(b[0] ^ 0x01)]))
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--root", self.tree, "--quiet")
        self.assertEqual(r.returncode, 2)
        self.assertIn("artifact", r.stdout)

    def test_verify_detects_missing_asset(self):
        self._build()
        os.unlink(os.path.join(self.tree, "DATA", "A.PAK"))
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--root", self.tree, "--quiet")
        self.assertEqual(r.returncode, 2)
        self.assertIn("absent", r.stdout)

    def test_gate_pass_fail_and_needs_pin(self):
        r = self._cli("gate", self.key, "--pin", self.sha, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("gate:       ok", r.stdout)
        r = self._cli("gate", self.key, "--pin", "0" * 64, "--quiet")
        self.assertEqual(r.returncode, 2)
        self.assertIn("freshness gate", r.stderr)
        r = self._cli("gate", self.key, "--quiet")
        self.assertEqual(r.returncode, 1)
        self.assertIn("needs --pin or --manifest", r.stderr)

    def test_gate_via_manifest(self):
        self._build()
        r = self._cli("gate", self.key, "--manifest", self.manifest, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--key", self.key, "--root", self.tree, "--json", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        import json as _json
        doc = _json.loads(r.stdout)
        self.assertEqual(doc["rc"], 0)
        self.assertEqual(doc["assets"]["ok"], 2)


class RebuildTest(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="lolfs-rebuild-")
        self._err = sys.stderr
        sys.stderr = io.StringIO()
        # the old copy and the new copy: two synthetic dictionaries
        self.key_old = os.path.join(self.tmp, "key_old.bin")
        self.key_new = os.path.join(self.tmp, "key_new.bin")
        with open(self.key_old, "wb") as f:
            f.write(synth(1 << 20, 0x10D))
        with open(self.key_new, "wb") as f:
            f.write(synth(1 << 20, 0xBEEF))
        self.sha_old = lolfs.sha256_file(self.key_old)
        self.sha_new = lolfs.sha256_file(self.key_new)
        # the asset tree and the payloads
        self.tree = os.path.join(self.tmp, "tree")
        os.makedirs(os.path.join(self.tree, "DATA"))
        with open(os.path.join(self.tree, "DATA", "A.PAK"), "wb") as f:
            f.write(synth(4096, 21))
        self.payloads = os.path.join(self.tmp, "payloads")
        os.makedirs(self.payloads)
        for name, seed in (("ASSET1.BIN", 31), ("ASSET2.BIN", 32)):
            with open(os.path.join(self.payloads, name), "wb") as f:
                f.write(synth(8192, seed))
        # the old manifest: built against the old copy
        self.old_manifest = os.path.join(self.tmp, "old_manifest.json")
        self.old_arts = os.path.join(self.tmp, "old_arts")
        os.makedirs(self.old_arts)
        old_arts = []
        with open(self.key_old, "rb") as f:
            dic = lolfs.Dictionary(f.read(), quiet=True)
        for name in sorted(os.listdir(self.payloads)):
            payload = synth(8192, 31 if name == "ASSET1.BIN" else 32)
            offsets = lolfs.encode_payload(payload, dic, quiet=True)
            art = os.path.join(self.old_arts, name + ".lolfs")
            lolfs.write_artifact(art, 1 << 20, self.sha_old, len(payload),
                                 zlib.crc32(payload),
                                 hashlib.sha256(payload).digest(), offsets)
            old_arts.append(art)
        r = self._cli("manifest", "build", "--key", self.key_old, "--out",
                      self.old_manifest, "--extracted", self.tree,
                      "--artifact", old_arts[0], "--artifact", old_arts[1],
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)

    def tearDown(self):
        sys.stderr = self._err
        shutil.rmtree(self.tmp, ignore_errors=True)

    def _cli(self, *args):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        return subprocess.run([sys.executable, tool] + list(args),
                              capture_output=True, text=True)

    def test_rebuild_on_a_changed_copy(self):
        out = os.path.join(self.tmp, "new_arts")
        new_manifest = os.path.join(self.tmp, "new_manifest.json")
        tree_out = os.path.join(self.tmp, "tree_new")
        r = self._cli("rebuild", "--key", self.key_new, "--manifest",
                      self.old_manifest, "--payloads", self.payloads,
                      "--out", out, "--manifest-out", new_manifest,
                      "--no-extract", "--tree", self.tree, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("the copy changed", r.stdout)
        self.assertIn("2 payloads -> 2 artifacts", r.stdout)
        # the new manifest pins the new copy and the new artifacts
        import json as _json
        with open(new_manifest) as f:
            m = _json.load(f)
        self.assertEqual(m["copy"]["sha256"], self.sha_new)
        self.assertEqual(len(m["artifacts"]), 2)
        for a in m["artifacts"]:
            self.assertEqual(a["copy_sha256"], self.sha_new)
        # the new artifacts decode with the new copy and give the payloads back
        for name in ("ASSET1.BIN", "ASSET2.BIN"):
            r = self._cli("verify", "--key", self.key_new, "--in",
                          os.path.join(out, name + ".lolfs"), "--quiet")
            self.assertEqual(r.returncode, 0, r.stderr)
        # the gate: the new copy passes, the old copy is stale
        r = self._cli("gate", self.key_new, "--manifest", new_manifest, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        r = self._cli("gate", self.key_old, "--manifest", new_manifest, "--quiet")
        self.assertEqual(r.returncode, 2)
        # a second rebuild on an unchanged copy: nothing to do
        r = self._cli("rebuild", "--key", self.key_new, "--manifest",
                      new_manifest, "--payloads", self.payloads,
                      "--out", out, "--manifest-out", new_manifest,
                      "--no-extract", "--tree", self.tree, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("nothing to rebuild", r.stdout)
        # ... and with --force it proceeds
        r = self._cli("rebuild", "--key", self.key_new, "--manifest",
                      new_manifest, "--payloads", self.payloads,
                      "--out", out, "--manifest-out", new_manifest,
                      "--no-extract", "--tree", self.tree, "--force", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("forced", r.stdout)

    def test_rebuild_needs_tree_with_no_extract(self):
        r = self._cli("rebuild", "--key", self.key_new, "--manifest",
                      self.old_manifest, "--payloads", self.payloads,
                      "--out", os.path.join(self.tmp, "x1"),
                      "--manifest-out", os.path.join(self.tmp, "x2.json"),
                      "--no-extract", "--quiet")
        self.assertEqual(r.returncode, 1)
        self.assertIn("--tree", r.stderr)


class ReviewRegressionTest(unittest.TestCase):
    """The regressions the operator's two reviews found — each one a bug that
    the old 35 green tests did not catch (they only exercised small, correct
    inputs).  These exercise the hostile / real-world paths."""

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="lolfs-review-")
        self._err = sys.stderr
        sys.stderr = io.StringIO()
        self.key = os.path.join(self.tmp, "key.bin")
        with open(self.key, "wb") as f:
            f.write(synth(1 << 16, 0xC0FFEE))

    def tearDown(self):
        sys.stderr = self._err
        shutil.rmtree(self.tmp, ignore_errors=True)

    def _cli(self, *args):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        return subprocess.run([sys.executable, tool] + list(args),
                              capture_output=True, text=True)

    def test_header_bomb_is_rc3_not_traceback(self):
        # a 94-byte LOLFS2 header claiming paylen = 2^40: the size check must
        # fire before any body allocation (the review: MemoryError, rc 1)
        bomb = os.path.join(self.tmp, "bomb.lolfs")
        head = lolfs.HEADER.pack(lolfs.MAGIC, lolfs.FORM_OFFSETS, bytes(32),
                                 1 << 16, 1 << 40, 0, bytes(32))
        with open(bomb, "wb") as f:
            f.write(head)
        r = self._cli("decode", "--key", self.key, "--in", bomb,
                      "--out", os.path.join(self.tmp, "o.bin"), "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertNotIn("Traceback", r.stderr)
        r = self._cli("verify", "--key", self.key, "--in", bomb, "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertNotIn("Traceback", r.stderr)

    def test_iso_duplicate_name_is_rc3(self):
        iso = os.path.join(self.tmp, "dup.iso")
        build_synthetic_iso(iso, dup=True)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.extract_iso(iso, os.path.join(self.tmp, "d"), quiet=True)
        self.assertEqual(cm.exception.code, 3)
        self.assertIn("duplicate ISO name", str(cm.exception))

    def test_iso_name_windows_safety(self):
        for bad in (b"B:C.TXT;1", b"NAME .;1", b"NAME ;1", b"CON;1",
                    b"NUL.txt;1", b"COM1;1", b"LPT9;1", b"a<b;1", b"a|b;1",
                    b"a?b;1", b"a>b;1"):
            with self.assertRaises(lolfs.LolFsError, msg=bad):
                lolfs._iso_name(bad)
        self.assertEqual(lolfs._iso_name(b"GOOD.TXT;1"), "GOOD.TXT")
        self.assertEqual(lolfs._iso_name(b"MAIN.EXE;1"), "MAIN.EXE")

    def test_pvd_512_trap_is_rejected(self):
        # reserved@100..101 = 2048 (garbage), the standard field 128..131 = 512:
        # the old code read 100 as "standard" and accepted a 512-byte image
        iso = os.path.join(self.tmp, "trap.iso")
        build_synthetic_iso(iso)
        with open(iso, "r+b") as f:
            f.seek(16 * 2048 + 100)
            f.write(struct.pack("<H", 2048))
            f.seek(16 * 2048 + 128)
            f.write(struct.pack("<HH", 512, 512))
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.iso_open(iso)
        self.assertEqual(cm.exception.code, 3)
        self.assertIn("logical block size", str(cm.exception))

    def test_rebuild_walks_payload_subdirs(self):
        # the HD pack lives in subfolders: a flat listdir would skip them
        pay = os.path.join(self.tmp, "nested")
        os.makedirs(os.path.join(pay, "sprites"))
        os.makedirs(os.path.join(pay, "audio"))
        for rel, seed in ((os.path.join("sprites", "HERO.BIN"), 41),
                          (os.path.join("audio", "THEME.WAV"), 42),
                          ("TOP.BIN", 43)):
            with open(os.path.join(pay, rel), "wb") as f:
                f.write(synth(4096, seed))
        old_manifest = os.path.join(self.tmp, "old.json")
        with open(old_manifest, "w") as f:
            json.dump({"format": "lolfs-manifest-1",
                       "copy": {"sha256": "0" * 64, "size": 1 << 16}}, f)
        out = os.path.join(self.tmp, "arts")
        nm = os.path.join(self.tmp, "new.json")
        r = self._cli("rebuild", "--key", self.key, "--manifest", old_manifest,
                      "--payloads", pay, "--out", out, "--manifest-out", nm,
                      "--no-extract", "--tree", self.tmp, "--force", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        for rel in ("TOP.BIN.lolfs",
                    os.path.join("sprites", "HERO.BIN.lolfs"),
                    os.path.join("audio", "THEME.WAV.lolfs")):
            self.assertTrue(os.path.exists(os.path.join(out, rel)), rel)
        with open(nm) as f:
            m = json.load(f)
        self.assertEqual(len(m["artifacts"]), 3)

    def test_manifest_is_relocatable(self):
        # build a manifest, then move the tree + the artifact and verify against
        # the new roots: no absolute build-machine path may be embedded
        tree = os.path.join(self.tmp, "tree")
        os.makedirs(os.path.join(tree, "DATA"))
        with open(os.path.join(tree, "DATA", "A.PAK"), "wb") as f:
            f.write(synth(2048, 11))
        with open(self.key, "rb") as f:
            dic = lolfs.Dictionary(f.read(), quiet=True)
        payload = synth(4096, 13)
        ppath = os.path.join(self.tmp, "p.bin")
        with open(ppath, "wb") as f:
            f.write(payload)
        art = os.path.join(self.tmp, "art.lolfs")
        offsets = lolfs.encode_payload(payload, dic, quiet=True)
        lolfs.write_artifact(art, 1 << 16, lolfs.sha256_file(self.key),
                             len(payload), zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), offsets)
        manifest = os.path.join(self.tmp, "m.json")
        r = self._cli("manifest", "build", "--key", self.key, "--out", manifest,
                      "--extracted", tree, "--artifact", art, "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        with open(manifest) as f:
            raw = f.read()
        self.assertNotIn(self.tmp, raw)  # no absolute path leaks
        moved = os.path.join(self.tmp, "moved")
        os.makedirs(moved)
        shutil.copytree(tree, os.path.join(moved, "tree"))
        shutil.copy2(art, os.path.join(moved, "art.lolfs"))
        shutil.copy2(manifest, os.path.join(moved, "m.json"))
        r = self._cli("manifest", "verify", "--manifest",
                      os.path.join(moved, "m.json"),
                      "--root", os.path.join(moved, "tree"),
                      "--artifacts-root", moved, "--quiet")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("verify:     ok", r.stdout)

    def test_broken_manifest_is_rc3_not_keyerror(self):
        bad = os.path.join(self.tmp, "bad.json")
        with open(bad, "w") as f:
            f.write('{"format": "lolfs-manifest-1", "assets": [], '
                    '"artifacts": []}')
        r = self._cli("manifest", "verify", "--manifest", bad, "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertNotIn("Traceback", r.stderr)
        self.assertIn("copy pin", r.stderr)

    def test_argparse_usage_is_rc1_not_2(self):
        # argparse exits 2 by default; the contract says 1 (2 is the gate code)
        r = self._cli("encode", "--in", "x", "--out", "y", "--quiet")
        self.assertEqual(r.returncode, 1)
        r = self._cli("nosuchcommand", "--quiet")
        self.assertEqual(r.returncode, 1)

    def test_gate_pin_manifest_contradiction_is_rc1(self):
        # an explicit --pin and a manifest pin that disagree: a contradiction,
        # not a silent override
        tree = os.path.join(self.tmp, "t")
        os.makedirs(tree)
        manifest = os.path.join(self.tmp, "m.json")
        r = self._cli("manifest", "build", "--key", self.key, "--out", manifest,
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        r = self._cli("gate", self.key, "--pin", "f" * 64, "--manifest",
                      manifest, "--quiet")
        self.assertEqual(r.returncode, 1)
        self.assertIn("contradict", r.stderr)

    @unittest.skipIf(sys.platform == "win32", "ru_maxrss is POSIX-only")
    def test_encode_peak_rss_is_bounded(self):
        # the streaming encode must not materialize the whole payload (the
        # review: ~10x payload peak, OOM on a real asset).  A child forked
        # straight from the suite carries the suite's RSS as its high-water
        # mark at the fork instant, so a freshly exec-ed intermediate spawns
        # the encoder and reports RUSAGE_CHILDREN (the encoder's own peak, from
        # a clean ~15 MiB parent).  Streaming stays near baseline + index + one
        # chunk (~33 MiB); the monolithic path (4x offsets + the payload) would
        # blow far past the bound.
        big_key = os.path.join(self.tmp, "bigkey.bin")
        with open(big_key, "wb") as f:
            f.write(synth(1 << 20, 0x5A5A))
        payload = synth(8 << 20, 99)
        ppath = os.path.join(self.tmp, "bigpay.bin")
        with open(ppath, "wb") as f:
            f.write(payload)
        del payload
        art = os.path.join(self.tmp, "big.lolfs")
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        enc = ("import sys; sys.path.insert(0, %r); import lolfs; "
               "dic,_,_ = lolfs.load_dictionary(%r, quiet=True); "
               "lolfs.encode_stream(%r, dic, %r, quiet=True)"
               % (os.path.dirname(tool), big_key, ppath, art))
        meas = ("import sys, subprocess, resource; "
                "subprocess.run([sys.executable, '-c', %r], check=True); "
                "print(resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss)"
                % enc)
        r = subprocess.run([sys.executable, "-c", meas],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        peak_kb = int(r.stdout.strip().splitlines()[-1])
        # The numpy fast path holds uint64 temporaries (~8x the 1 MiB chunk,
        # several live at once), so its bounded peak is higher than the pure
        # path's (~33 MiB); both are flat in the payload (chunked), which is
        # the promise.  The bound catches a monolithic materialisation (which
        # would be hundreds of MiB for this payload and grow with it), not the
        # pure-vs-numpy difference.
        bound = (200 if lolfs._np is not None else 50) * 1024
        self.assertLess(peak_kb, bound, "encode peak RSS %d KiB" % peak_kb)

    def test_golden_hash_pins_the_format(self):
        # a fixed dictionary + a fixed payload must produce a byte-identical
        # artifact across versions; if the encoding changes, this hash changes
        payload = synth(4096, 0xC0FFEE)
        ppath = os.path.join(self.tmp, "gp.bin")
        with open(ppath, "wb") as f:
            f.write(payload)
        art = os.path.join(self.tmp, "golden.lolfs")
        r = self._cli("encode", "--key", self.key, "--in", ppath, "--out", art,
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(lolfs.sha256_file(art), GOLDEN_ARTIFACT_SHA256)


class IndependentReviewTest(unittest.TestCase):
    """The regressions for the independent reviewer's (the «большой Квен»
    review) findings that survived the 1.0.1 hardening — each verified against
    the current code as a real bug: dir-extract collision data loss, symlink
    following, corrupt ISO directory records, a NUL in an identifier, the
    rebuild --json / --tree / pinless-manifest paths, and a JSON-list manifest."""

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="lolfs-indrev-")
        self._err = sys.stderr
        sys.stderr = io.StringIO()
        self.key = os.path.join(self.tmp, "key.bin")
        with open(self.key, "wb") as f:
            f.write(synth(1 << 16, 0xC0FFEE))
        self.payloads = os.path.join(self.tmp, "payloads")
        os.makedirs(self.payloads)
        with open(os.path.join(self.payloads, "A.BIN"), "wb") as f:
            f.write(synth(4096, 5))

    def tearDown(self):
        sys.stderr = self._err
        shutil.rmtree(self.tmp, ignore_errors=True)

    def _cli(self, *args):
        tool = os.path.join(HERE, os.pardir, "lolfs.py")
        return subprocess.run([sys.executable, tool] + list(args),
                              capture_output=True, text=True)

    def _manifest(self):
        m = os.path.join(self.tmp, "m.json")
        r = self._cli("manifest", "build", "--key", self.key, "--out", m,
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        return m

    def test_extract_dir_out_equals_source_is_refused(self):
        # SEC-1: --out onto the source truncated the source to 0 bytes, rc 0
        src = os.path.join(self.tmp, "src")
        os.makedirs(src)
        with open(os.path.join(src, "A.PAK"), "wb") as f:
            f.write(synth(5000, 3))
        r = self._cli("extract", src, "--out", src, "--kind", "dir", "--quiet")
        self.assertEqual(r.returncode, 1)
        with open(os.path.join(src, "A.PAK"), "rb") as f:
            self.assertEqual(len(f.read()), 5000)  # the source is intact

    def test_extract_dir_skips_symlinks(self):
        # SEC-2: a symlink to a file outside the tree had its target copied in
        src = os.path.join(self.tmp, "src2")
        os.makedirs(src)
        with open(os.path.join(src, "REAL.BIN"), "wb") as f:
            f.write(synth(100, 4))
        outside = os.path.join(self.tmp, "outside.bin")
        with open(outside, "wb") as f:
            f.write(b"SECRET" * 20)
        try:
            os.symlink(outside, os.path.join(src, "LINK.BIN"))
        except OSError:
            self.skipTest("symlinks not supported here")
        out = os.path.join(self.tmp, "out2")
        r = self._cli("extract", src, "--out", out, "--kind", "dir", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.exists(os.path.join(out, "REAL.BIN")))
        self.assertFalse(os.path.exists(os.path.join(out, "LINK.BIN")))

    def test_iso_nul_identifier_is_rc3(self):
        # LOG-3: a NUL in an identifier crashed open() (ValueError, rc 1); now
        # a clean rc 3
        iso = os.path.join(self.tmp, "nul.iso")
        build_synthetic_iso(iso, nul_name=True)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.extract_iso(iso, os.path.join(self.tmp, "o"), quiet=True)
        self.assertEqual(cm.exception.code, 3)
        self.assertIn("non-printable", str(cm.exception))

    def test_iso_corrupt_directory_records_are_rc3(self):
        # LOG-5: a ghost directory (extent past the image) and an oversized size
        # claim were silently accepted (rc 0, subtree lost / truncated)
        for kw in ({"ghost_dir": True}, {"big_size": True}):
            iso = os.path.join(self.tmp, "corrupt_%s.iso" % list(kw)[0])
            build_synthetic_iso(iso, **kw)
            with self.assertRaises(lolfs.LolFsError) as cm:
                lolfs.extract_iso(iso, os.path.join(self.tmp, "o"), quiet=True)
            self.assertEqual(cm.exception.code, 3)

    def test_rebuild_nothing_to_do_is_json(self):
        # LOG-6a: the nothing-to-do path emitted human text under --json
        manifest = self._manifest()
        r = self._cli("rebuild", "--key", self.key, "--manifest", manifest,
                      "--payloads", self.payloads,
                      "--out", os.path.join(self.tmp, "arts"),
                      "--manifest-out", os.path.join(self.tmp, "m2.json"),
                      "--no-extract", "--tree", self.tmp, "--json", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        doc = json.loads(r.stdout)  # must parse as JSON
        self.assertEqual(doc["command"], "rebuild")
        self.assertFalse(doc["rebuilt"])

    def test_rebuild_missing_tree_and_extracted_are_rc1(self):
        # LOG-6b: a typo'd --tree / --extracted yielded an empty manifest rc 0
        manifest = self._manifest()
        r = self._cli("rebuild", "--key", self.key, "--manifest", manifest,
                      "--payloads", self.payloads,
                      "--out", os.path.join(self.tmp, "a"),
                      "--manifest-out", os.path.join(self.tmp, "b.json"),
                      "--no-extract", "--tree", os.path.join(self.tmp, "nope"),
                      "--force", "--quiet")
        self.assertEqual(r.returncode, 1)
        self.assertIn("not a directory", r.stderr)
        r = self._cli("manifest", "build", "--key", self.key,
                      "--out", os.path.join(self.tmp, "c.json"),
                      "--extracted", os.path.join(self.tmp, "nope2"), "--quiet")
        self.assertEqual(r.returncode, 1)
        self.assertIn("not a directory", r.stderr)

    def test_rebuild_without_old_pin_is_rc3(self):
        # LOG-7: an old manifest without copy.sha256 made the trigger vacuous
        old = os.path.join(self.tmp, "old.json")
        with open(old, "w") as f:
            json.dump({"format": "lolfs-manifest-1", "assets": [],
                       "artifacts": []}, f)
        r = self._cli("rebuild", "--key", self.key, "--manifest", old,
                      "--payloads", self.payloads,
                      "--out", os.path.join(self.tmp, "a"),
                      "--manifest-out", os.path.join(self.tmp, "b.json"),
                      "--no-extract", "--tree", self.tmp, "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertIn("no copy sha256", r.stderr)

    def test_json_list_manifest_is_rc3_not_traceback(self):
        # LOG-2c: a manifest that is a JSON list (valid JSON, wrong shape)
        # raised AttributeError (uncaught, rc 1) in gate and rebuild
        lst = os.path.join(self.tmp, "list.json")
        with open(lst, "w") as f:
            f.write("[]")
        r = self._cli("gate", self.key, "--manifest", lst, "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertNotIn("Traceback", r.stderr)
        r = self._cli("rebuild", "--key", self.key, "--manifest", lst,
                      "--payloads", self.payloads,
                      "--out", os.path.join(self.tmp, "a"),
                      "--manifest-out", os.path.join(self.tmp, "b.json"),
                      "--no-extract", "--tree", self.tmp, "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertNotIn("Traceback", r.stderr)

    def test_debug_flag_shows_the_traceback(self):
        # N1 (the independent review): the broad exception net masks an internal
        # error as rc 3 — a tool regression would look like "corrupt input".
        # --debug prints the traceback so the real error stays visible; the
        # default keeps the clean rc 3 for a user with bad input.
        bad = os.path.join(self.tmp, "bad.json")
        with open(bad, "w") as f:
            f.write("{not valid json")
        r = self._cli("manifest", "verify", "--manifest", bad, "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertNotIn("Traceback", r.stderr)  # masked by default
        r = self._cli("manifest", "verify", "--manifest", bad, "--debug",
                      "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertIn("LOLFS DEBUG", r.stderr)
        self.assertIn("Traceback", r.stderr)  # shown with --debug

    def test_absent_value_is_rc2(self):
        # F1: a payload byte value the dictionary does not hold must fail
        # loudly (rc 2), never a silent wrong offset.  An all-zero dictionary
        # holds only value 0; a payload carrying value 1 is absent from it.
        key = os.path.join(self.tmp, "zero_key.bin")
        with open(key, "wb") as f:
            f.write(bytes(1 << 16))  # only the byte value 0
        pay = os.path.join(self.tmp, "absent_pay.bin")
        with open(pay, "wb") as f:
            f.write(bytes([0]) * 500 + bytes([1]) * 500)  # value 1 is absent
        r = self._cli("encode", "--key", key, "--in", pay,
                      "--out", os.path.join(self.tmp, "a.lolfs"), "--quiet")
        self.assertEqual(r.returncode, 2)
        self.assertIn("absent from the dictionary", r.stderr)

    def test_extract_dir_counts_dir_symlinks(self):
        # N2 (the independent review): a symlinked directory is not descended
        # into (os.walk followlinks=False), but the skip note must count it too
        src = os.path.join(self.tmp, "src3")
        os.makedirs(src)
        with open(os.path.join(src, "REAL.BIN"), "wb") as f:
            f.write(synth(100, 6))
        outside_dir = os.path.join(self.tmp, "outside_dir")
        os.makedirs(outside_dir)
        with open(os.path.join(outside_dir, "HIDDEN.BIN"), "wb") as f:
            f.write(b"SECRET")
        try:
            os.symlink(outside_dir, os.path.join(src, "LINKDIR"))
        except OSError:
            self.skipTest("symlinks not supported here")
        out = os.path.join(self.tmp, "out3")
        r = self._cli("extract", src, "--out", out, "--kind", "dir", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.exists(os.path.join(out, "REAL.BIN")))
        self.assertFalse(os.path.exists(os.path.join(out, "LINKDIR")))
        self.assertIn("directory symlink", r.stderr)  # the note counts it

    def test_failed_decode_leaves_no_partial_file(self):
        # F1 (the Gemini review): a decode that fails mid-body (an out-of-bounds
        # offset) used to leave a partial file at --out (decode opened out_path
        # directly).  It now writes to a temp and os.replace only on a full
        # success, so a failed decode leaves --out absent and no temp litter.
        pay = os.path.join(self.tmp, "p.bin")
        with open(pay, "wb") as f:
            f.write(synth(4096, 5))
        art = os.path.join(self.tmp, "art.lolfs")
        r = self._cli("encode", "--key", self.key, "--in", pay, "--out", art,
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        # corrupt the body: every offset becomes 0xFFFFFFFF >= keysize (out of
        # bounds), so the decode fails mid-body, after the temp was opened
        with open(art, "r+b") as f:
            f.seek(lolfs.HEADER_SIZE)
            f.write(b"\xff" * (4096 * 4))
        out = os.path.join(self.tmp, "should_not_exist.bin")
        r = self._cli("decode", "--key", self.key, "--in", art, "--out", out,
                      "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertIn("outside the dictionary", r.stderr)
        self.assertFalse(os.path.exists(out))  # F1: no partial file at --out
        self.assertEqual([n for n in os.listdir(self.tmp) if ".tmp" in n], [])

    def test_crc32_zero_is_a_string_in_json(self):
        # F5.3 (the Gemini review): a payload whose crc32 is 0x00000000 (the
        # empty payload) made the single-file decode --json emit the integer 0
        # instead of the string "00000000" — `crc and "%08x" % crc` short-circuits
        # on the falsy 0.  The crc32 is now always formatted as a string.
        pay = os.path.join(self.tmp, "empty.bin")
        with open(pay, "wb") as f:
            f.write(b"")  # the crc32 of the empty payload is 0
        art = os.path.join(self.tmp, "empty.lolfs")
        r = self._cli("encode", "--key", self.key, "--in", pay, "--out", art,
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        out = os.path.join(self.tmp, "empty.out")
        r = self._cli("decode", "--key", self.key, "--in", art, "--out", out,
                      "--json", "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        doc = json.loads(r.stdout)
        self.assertEqual(doc["crc32"], "00000000")  # a string, not the integer 0
        self.assertIsInstance(doc["crc32"], str)

    def test_corrupt_paysha_in_lolfs2_header_is_rc3(self):
        # LOLFS2 (Gemini's review noted the missing negative test): corrupting
        # the payload-sha256 field in the header is caught even though the body
        # and its CRC32 are intact — the sha256 is the stronger accidental-
        # corruption check, and this is the test that the new field actually
        # fires.  The paysha field is the last 32 bytes of the 94-byte header
        # (offset 62, right after the 4-byte crc32).
        pay = os.path.join(self.tmp, "p.bin")
        with open(pay, "wb") as f:
            f.write(synth(1024, 31))
        art = os.path.join(self.tmp, "art.lolfs")
        r = self._cli("encode", "--key", self.key, "--in", pay, "--out", art,
                      "--quiet")
        self.assertEqual(r.returncode, 0, r.stderr)
        with open(art, "r+b") as f:
            f.seek(62)
            b = f.read(1)
            f.seek(62)
            f.write(bytes([b[0] ^ 0x01]))  # flip one bit of the paysha field
        r = self._cli("decode", "--key", self.key, "--in", art, "--out",
                      os.path.join(self.tmp, "o.bin"), "--quiet")
        self.assertEqual(r.returncode, 3)
        self.assertIn("payload sha256", r.stderr)
        self.assertNotIn("Traceback", r.stderr)


@unittest.skipIf(lolfs._np is None,
                 "numpy not available — the pure-Python path is the reference "
                 "here; the fast path is verified on the stand, which has numpy")
class NumpyEquivalenceTest(unittest.TestCase):
    """The numpy fast path must be byte-identical to the pure-Python one: the
    artifact format, the golden hash and cross-machine reproducibility all
    depend on it.  Skipped where numpy is absent (the pure path is the
    reference there)."""

    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="lolfs-npeq-")
        self._err = sys.stderr
        sys.stderr = io.StringIO()
        self.key = os.path.join(self.tmp, "key.bin")
        with open(self.key, "wb") as f:
            f.write(synth(1 << 20, 0xC0FFEE))

    def tearDown(self):
        sys.stderr = self._err
        shutil.rmtree(self.tmp, ignore_errors=True)

    def test_numpy_encode_is_byte_identical_to_pure_python(self):
        # a multi-chunk payload (> NUMPY_CHUNK) exercises the global index that
        # carries across the numpy chunks; the offsets must equal the pure
        # reference exactly
        dic, _, _ = lolfs.load_dictionary(self.key, quiet=True)
        n = lolfs.NUMPY_CHUNK + (1 << 20)  # 2 MiB -> two numpy chunks, so the
        # global index carries across them (NUMPY_CHUNK is 1 MiB)
        payload = synth(n, 7)
        ppath = os.path.join(self.tmp, "pay.bin")
        with open(ppath, "wb") as f:
            f.write(payload)
        pure = lolfs.encode_payload(payload, dic, quiet=True)
        art = os.path.join(self.tmp, "art.lolfs")
        lolfs.encode_stream(ppath, dic, art, quiet=True)
        with open(art, "rb") as f:
            f.read(lolfs.HEADER_SIZE)
            body = f.read()
        self.assertEqual(body, bytes(pure))

    def test_numpy_decode_roundtrips(self):
        # encode with the pure reference, gather with the numpy path -> the
        # payload comes back byte-identical (the CRC check inside decode_stream
        # would fire on any wrong gather)
        dic, _, sha = lolfs.load_dictionary(self.key, quiet=True)
        payload = synth(3 << 20, 8)
        pure = lolfs.encode_payload(payload, dic, quiet=True)
        art = os.path.join(self.tmp, "art2.lolfs")
        lolfs.write_artifact(art, dic.size, sha, len(payload),
                             zlib.crc32(payload),
                             hashlib.sha256(payload).digest(), pure)
        out = os.path.join(self.tmp, "out.bin")
        lolfs.decode_stream(self.key, sha, dic.size, len(payload),
                            zlib.crc32(payload), art, out, quiet=True,
                            gated=True)
        with open(out, "rb") as f:
            self.assertEqual(f.read(), payload)


if __name__ == "__main__":
    unittest.main(verbosity=2)