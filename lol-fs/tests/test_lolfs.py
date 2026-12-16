#!/usr/bin/env python3
"""The tests of the LOL-FS pi-fs offset-table assembler (lol-fs/lolfs.py).

Synthetic dictionaries only — no bytes of the game in the repository.  The
dictionaries are splitmix64 streams, the payloads are derived from them the
same way, so every test is deterministic and reproducible.

Run:  python3 lol-fs/tests/test_lolfs.py
"""

import importlib.util
import os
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
        cls.dic = lolfs.Dictionary(cls.dict_a)
        cls.sha_a = lolfs.sha256_file(cls.dict_a_path)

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


if __name__ == "__main__":
    unittest.main(verbosity=2)