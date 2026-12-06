#!/usr/bin/env python3
"""Self-test for check_midi_manifest.py: synthetic manifests, expected verdicts."""
import os
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CHECKER = os.path.join(HERE, "check_midi_manifest.py")


def smf(path, fmt=2, ntrks=1, division=480, tracks=1):
    data = b"MThd" + struct.pack(">IHHH", 6, fmt, ntrks, division)
    for i in range(tracks):
        payload = b"\x00\x90\x40\x64\x00\x80\x40\x00\x00\xff\x2f\x00"
        data += b"MTrk" + struct.pack(">I", len(payload)) + payload
    with open(path, "wb") as fh:
        fh.write(data)
    return path


def sha(path):
    import hashlib
    h = hashlib.sha256()
    h.update(open(path, "rb").read())
    return h.hexdigest()


def run(manifest, root, extra=()):
    cmd = [sys.executable, CHECKER, "--manifest", manifest, "--midi-root", root]
    cmd.extend(extra)
    p = subprocess.run(cmd, capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


HEADER = "container\tmember_path\toffset\tlength\tsha256_source\tsource_format\t" \
         "midi_path\tsha256_midi\tmidi_format\tntrks\ttrack_index\tsource_xmi"

fails = 0
tmp = tempfile.mkdtemp(prefix="midicheck-")
root = os.path.join(tmp, "midi")
os.makedirs(root)

# --- good: two tracks of one source member ---
m0 = smf(os.path.join(root, "LORE01A-0.mid"))
m1 = smf(os.path.join(root, "LORE01A-1.mid"))
src = "a" * 64
good = os.path.join(tmp, "good.tsv")
with open(good, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("music.pak\tLORE01A.XMI\t0\t11406\t%s\tXMI\tLORE01A-0.mid\t%s\t2\t1\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m0)))
    fh.write("music.pak\tLORE01A.XMI\t0\t11406\t%s\tXMI\tLORE01A-1.mid\t%s\t2\t1\t1\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m1)))
rc, out = run(good, root)
print("good -> rc=%d (want 0)" % rc)
if rc != 0:
    fails += 1
    print(out)

# --- type 1 instead of type 2 must fail ---
bad = os.path.join(tmp, "type1.tsv")
with open(bad, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("music.pak\tLORE01A.XMI\t0\t1\t%s\tXMI\tLORE01A-0.mid\t%s\t1\t1\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m0)))
rc, out = run(bad, root)
print("type1 -> rc=%d (want 1)" % rc)
if rc != 1:
    fails += 1
    print(out)

# --- manifest claims format 2, file is type 2 but ntrks wrong in manifest ---
bad2 = os.path.join(tmp, "ntrks.tsv")
with open(bad2, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("music.pak\tLORE01A.XMI\t0\t1\t%s\tXMI\tLORE01A-0.mid\t%s\t2\t3\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m0)))
rc, out = run(bad2, root)
print("ntrks-mismatch -> rc=%d (want 1)" % rc)
if rc != 1:
    fails += 1
    print(out)

# --- duplicate track_index ---
bad3 = os.path.join(tmp, "dup.tsv")
with open(bad3, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("music.pak\tLORE01A.XMI\t0\t1\t%s\tXMI\tLORE01A-0.mid\t%s\t2\t1\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m0)))
    fh.write("music.pak\tLORE01A.XMI\t0\t1\t%s\tXMI\tLORE01A-1.mid\t%s\t2\t1\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m1)))
rc, out = run(bad3, root)
print("dup-track -> rc=%d (want 1)" % rc)
if rc != 1:
    fails += 1
    print(out)

# --- sha mismatch ---
bad4 = os.path.join(tmp, "sha.tsv")
with open(bad4, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("music.pak\tLORE01A.XMI\t0\t1\t%s\tXMI\tLORE01A-0.mid\t%s\t2\t1\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, "b" * 64))
rc, out = run(bad4, root)
print("sha-mismatch -> rc=%d (want 1)" % rc)
if rc != 1:
    fails += 1
    print(out)

# --- a single-track XMI: the tool emits Type 0, that must pass ---
m0f0 = smf(os.path.join(root, "LOLSYSEX-0.mid"), fmt=0)
good0 = os.path.join(tmp, "good0.tsv")
with open(good0, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("startup.pak\tLOLSYSEX.XMI\t0\t18944\t%s\tXMI\tLOLSYSEX-0.mid\t%s\t0\t1\t0\t"
             "startup.pak/LOLSYSEX.XMI\n" % (src, sha(m0f0)))
rc, out = run(good0, root)
print("type0-single-track -> rc=%d (want 0)" % rc)
if rc != 0:
    fails += 1
    print(out)

# --- counts: one member where 21 are expected ---
rc, out = run(good, root, ("--expect-counts",))
print("counts-short -> rc=%d (want 1)" % rc)
if rc != 1:
    fails += 1
    print(out)

# --- rows without a MIDI output still count as source members (VOC / WSA) ---
mixed = os.path.join(tmp, "mixed.tsv")
with open(mixed, "w") as fh:
    fh.write(HEADER + "\n")
    fh.write("music.pak\tLORE01A.XMI\t0\t11406\t%s\tXMI\tLORE01A-0.mid\t%s\t2\t1\t0\t"
             "music.pak/LORE01A.XMI\n" % (src, sha(m0)))
    fh.write("voc.pak\tSOUND_001.VOC\t4096\t1234\t%s\tVOC\t\t\t\t\t\tvoc.pak/SOUND_001.VOC\n"
             % (src,))
    fh.write("general.pak\tTHUD.WSA\t0\t4096\t%s\tWSA\t\t\t\t\t\tgeneral.pak/THUD.WSA\n"
             % (src,))
rc, out = run(mixed, root)
print("mixed-rows -> rc=%d (want 0)" % rc)
if rc != 0:
    fails += 1
    print(out)
if "VOC          1" not in out and "VOC" not in out:
    fails += 1
    print("the VOC row was not counted as a member")
if "WSA" not in out:
    fails += 1
    print("the WSA row was not counted as a member")

print("FAILURES: %d" % fails)
sys.exit(1 if fails else 0)
