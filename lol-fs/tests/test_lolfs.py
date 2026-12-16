#!/usr/bin/env python3
"""The tests of the LOL-FS pi-fs offset-table assembler (lol-fs/lolfs.py).

Synthetic dictionaries only — no bytes of the game in the repository.  The
dictionaries are splitmix64 streams, the payloads are derived from them the
same way, so every test is deterministic and reproducible.

Run:  python3 lol-fs/tests/test_lolfs.py
"""

import importlib.util
import io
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
        lolfs.write_artifact(art, len(dic.data), lolfs.sha256_file(dict_path),
                             len(payload), zlib.crc32(payload), offsets)
        keysha, keysize, paylen, crc, body = lolfs.read_artifact(art)
        out = lolfs.decode_payload(dict_path, keysha, keysize, paylen, crc, body)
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
                             zlib.crc32(payload), offsets)
        keysha, keysize, paylen, crc, body = lolfs.read_artifact(art)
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
                             zlib.crc32(payload), offsets)
        keysha, keysize, paylen, crc, body = lolfs.read_artifact(art)
        with self.assertRaises(lolfs.LolFsError) as cm:
            lolfs.decode_payload(path, keysha, keysize, paylen, crc, body)
        self.assertEqual(cm.exception.code, 2)

    def test_truncated_artifact_fails_loudly(self):
        payload = synth(1024, 8)
        offsets = lolfs.encode_payload(payload, self.dic)
        art = os.path.join(self.tmp, "art_trunc.bin")
        lolfs.write_artifact(art, DICT_SIZE, self.sha_a, len(payload),
                             zlib.crc32(payload), offsets)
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
                             zlib.crc32(payload), bad)
        keysha, keysize, paylen, crc, body = lolfs.read_artifact(art)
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
                             zlib.crc32(payload), bad)
        keysha, keysize, paylen, crc, body = lolfs.read_artifact(art)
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
        art = os.path.join(self.tmp, "art_j.lolfS")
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

    def test_container_is_still_LOLFS1(self):
        # the artifact of W43.1 must stay decodable: the header layout is fixed
        self.assertEqual(lolfs.HEADER.size, 62)
        self.assertEqual(lolfs.MAGIC, b"LOLFS1\x00\x00")
        self.assertEqual(lolfs.HEADER.format, "<8sH32sQQI")


def build_synthetic_iso(path, overlap=False):
    """A minimal synthetic ISO 9660 image — no game bytes: PVD at sector 16,
    terminator at 17, root directory at 18, files at 19/20-22/24, the SUBDIR
    at 23, 32 sectors of 2048 bytes.  With overlap=True the TEST1 record is
    moved onto the extent of BIG.BIN (the multi-extent trap)."""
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
    struct.pack_into("<H", pvd, 100, SEC)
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
    root = b"".join([
        rec(b"\x00", 18, SEC, 0x02),
        rec(b"\x01", 18, SEC, 0x02),
        rec(b"TEST1;1", 20 if overlap else 19, 11, 0x00),
        rec(b"BIG.BIN;1", 20, 5000, 0x00),
        rec(b"SUBDIR", 23, SEC, 0x02),
        rec(b"EMPTY;1", 26, 0, 0x00),
    ])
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
        self.art = os.path.join(self.tmp, "art.lolfS")
        with open(self.key, "rb") as f:
            dic = lolfs.Dictionary(f.read(), quiet=True)
        offsets = lolfs.encode_payload(payload, dic, quiet=True)
        lolfs.write_artifact(self.art, 1 << 16, self.sha, len(payload),
                             zlib.crc32(payload), offsets)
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
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--key", self.key, "--quiet")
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
                      "--quiet")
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
                      "--quiet")
        self.assertEqual(r.returncode, 2)
        self.assertIn("artifact", r.stdout)

    def test_verify_detects_missing_asset(self):
        self._build()
        os.unlink(os.path.join(self.tree, "DATA", "A.PAK"))
        r = self._cli("manifest", "verify", "--manifest", self.manifest,
                      "--quiet")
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
                      "--key", self.key, "--json", "--quiet")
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
            art = os.path.join(self.old_arts, name + ".lolfS")
            lolfs.write_artifact(art, 1 << 20, self.sha_old, len(payload),
                                 zlib.crc32(payload), offsets)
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
                          os.path.join(out, name + ".lolfS"), "--quiet")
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


if __name__ == "__main__":
    unittest.main(verbosity=2)