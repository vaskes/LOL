#!/usr/bin/env python3
"""Self-check of the converted MIDI files (task W7b, step Ш1б).

The task asks for a read-back of every MIDI file: the number of tracks, the
number of notes, the duration in milliseconds, the tempo and the program
changes.  The read-back is done with the **ready tool of libADLMIDI** —
`mididump` (the debug song dump of the MIDI sequencer).  Nothing here parses
a MIDI file: the text output of the upstream program is read, so no own
parser of XMI/MIDI is written (that is forbidden by the task).

Usage:
  python3 tools/audio/midi_selfcheck.py --midi-root <dir with .mid> \\
      --tools <libADLMIDI build dir> [--tsv tools/audio/midi-selfcheck.tsv]
"""
import argparse
import glob
import os
import re
import subprocess
import sys

NOTE_ON = re.compile(r"NoteON")
PATCH = re.compile(r"\[0C\] Patch -- ; loc\[1\]:\s+([0-9A-F]{2})")
TEMPO = re.compile(r"FF-Tempo -- ; loc\[3\]:\s+([0-9A-F]{2}) ([0-9A-F]{2}) "
                    r"([0-9A-F]{2})")
DURATION = re.compile(r"Full duration of song:\s+(\d+):(\d+)\.(\d+)")
TRACKS = re.compile(r"Total tracks:\s+(\d+)")
SYS_EX = re.compile(r"SysEx -- ; block\[(\d+)\]")


def parse_dump(text):
    """Pull the numbers out of the text dump of mididump."""
    out = {"tracks": 0, "notes": 0, "programs": [], "tempos": [],
           "duration_ms": 0, "sysex_blocks": 0, "sysex_bytes": 0}
    match = TRACKS.search(text)
    if match:
        out["tracks"] = int(match.group(1))
    match = DURATION.search(text)
    if match:
        minutes, seconds, millis = (int(match.group(i)) for i in (1, 2, 3))
        out["duration_ms"] = minutes * 60000 + seconds * 1000 + millis
    out["notes"] = len(NOTE_ON.findall(text))
    for value in PATCH.findall(text):
        out["programs"].append(int(value, 16))
    for hi, mid, lo in TEMPO.findall(text):
        micros = (int(hi, 16) << 16) | (int(mid, 16) << 8) | int(lo, 16)
        out["tempos"].append(round(60000000.0 / micros, 2) if micros else 0)
    for size in SYS_EX.findall(text):
        out["sysex_blocks"] += 1
        out["sysex_bytes"] += int(size)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--midi-root", required=True)
    ap.add_argument("--tools", required=True)
    ap.add_argument("--tsv", default=None)
    args = ap.parse_args()

    dumper = os.path.join(args.tools, "mididump")
    if not os.path.exists(dumper):
        print("ERROR: %s is missing (build it with -DWITH_MIDIDUMP=ON)" % dumper)
        return 2

    files = sorted(glob.glob(os.path.join(args.midi_root, "*", "*.mid")))
    rows = []
    zero_notes = []
    for path in files:
        proc = subprocess.run([dumper, path], stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT)
        text = proc.stdout.decode("utf-8", "replace")
        info = parse_dump(text)
        rel = os.path.relpath(path, args.midi_root)
        if info["notes"] == 0:
            zero_notes.append(rel)
        rows.append((rel, info))

    print("mididump: %s" % dumper)
    print("midi files checked: %d" % len(rows))
    total_notes = sum(r[1]["notes"] for r in rows)
    print("notes total: %d" % total_notes)
    print("files with notes == 0: %d" % len(zero_notes))
    for rel in zero_notes:
        print("   %s" % rel)

    programs = {}
    for _, info in rows:
        for value in info["programs"]:
            programs[value] = programs.get(value, 0) + 1
    print("distinct program changes: %d" % len(programs))
    print("programs used (number: count):")
    for value in sorted(programs):
        print("   %3d: %d" % (value, programs[value]))

    tempos = {}
    for _, info in rows:
        for value in info["tempos"]:
            tempos[value] = tempos.get(value, 0) + 1
    print("tempo changes (BPM: count):")
    for value in sorted(tempos):
        print("   %8.2f: %d" % (value, tempos[value]))

    if args.tsv:
        with open(args.tsv, "w", encoding="utf-8", newline="\n") as fh:
            fh.write("\t".join(["midi_path", "tracks", "notes", "duration_ms",
                                "tempos_bpm", "programs", "sysex_blocks",
                                "sysex_bytes"]) + "\n")
            for rel, info in rows:
                fh.write("\t".join([
                    rel, str(info["tracks"]), str(info["notes"]),
                    str(info["duration_ms"]),
                    ";".join(str(v) for v in info["tempos"]),
                    ";".join(str(v) for v in sorted(set(info["programs"]))),
                    str(info["sysex_blocks"]), str(info["sysex_bytes"]),
                ]) + "\n")
        print("wrote %s" % args.tsv)
    return 0


if __name__ == "__main__":
    sys.exit(main())
