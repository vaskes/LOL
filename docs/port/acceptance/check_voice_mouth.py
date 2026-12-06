#!/usr/bin/env python3
"""The mouth of the speaker follows the voice of the line (the defect B3).

The criterion of the upstream (the oracle): the animation of the mouth lasts
as long as the voice of the line, and it stops when the voice stops.

The mouth is not a WSA of its own: it is the frames 7..12 of the face of the
character (FACE%02d.SHP), and the port draws them from the code of the
upstream (the diff of the engine: 0 lines).

WHAT IS MEASURED:

  * the trace of the port is stamped with the time of every line (the
    wrapper stamp_log.py), so the moment of a voice and the moment of a
    frame of the mouth are known in the time of the machine;
  * the length of every voice is the length of its own WAV file of the pack
    of the sound (the number of the samples and the rate of the file);
  * the speech of a speaker is the run of the lines that follow each other
    (the engine waits for the voice of a line and starts the next one);
  * the mouth of a speaker is the run of the draws of the frames 7..12 of a
    face.

THE CHECKS (a line of a speech with the portrait of the speaker on the
screen; the lines of a speaker whose portrait is not on the screen have no
mouth to judge and are only reported):

  1. the mouth is alive when the voice starts;
  2. the mouth is alive when the voice ends;
  3. the mouth is alive when every line of the speech ends;
  4. the mouth does not break inside the voice (the pause of the refresh of
     the portrait is a pause of the animation, not a break of it);
  5. the mouth does not move in the silence.

WHAT IT IS NOT: it does not count the frames of the mouth against the
samples of the voice, as the table of the defects says.  The frames of the
mouth are chosen at random (rollDice), so their number is not a criterion;
the criterion is the length of the animation against the length of the voice.

The clock is the real one.  The voice is played by the mixer of the host in
the real time (the mixer eats the samples of the sound by itself), while
the virtual clock of the acceptance runs the time of the game faster than
the voice: on the virtual clock the length of the animation of the mouth (in
the time of the game) is not comparable with the length of the voice.

The controls, both of them of this script: the animation of the mouth cut in
half (the speech is cut by the space, the way the corpus of the acceptance
cuts it) and the animation of the mouth moved by 400 ms must be seen as a
break of the sync.  A detector that cannot see the break cannot certify
that the sync is there.

The usage:
    check_voice_mouth.py --path=<the tree of the port> --log=<the stamped
    trace> [--tol-ms N] [--gap-ms N] [--merge-ms N]
"""
import argparse
import os
import re
import statistics
import sys
import wave

VOICE_RE = re.compile(r'^VOICE: the name (\S+) -> the path (\S+)$')
DRAW_RE = re.compile(r'^DRAW: member (\S+) frame (\d+) out of the pack of the PNGs$')

MOUTH_FROM = 7
MOUTH_TO = 12


def read_stamped(path):
    """The lines of the stamped trace: (the time in ms, the text)."""
    events = []
    with open(path, "r", encoding="utf-8", errors="replace") as handle:
        for raw in handle:
            head, sep, text = raw.partition(" ")
            if not sep:
                continue
            try:
                stamp = int(head)
            except ValueError:
                continue
            events.append((stamp, text.rstrip("\n")))
    return events


def wav_length(path):
    """The length of a WAV file: (the ms, the samples, the rate)."""
    try:
        handle = wave.open(path, "rb")
    except (IOError, OSError, EOFError, wave.Error):
        return None
    try:
        frames = handle.getnframes()
        rate = handle.getframerate()
    finally:
        handle.close()
    if not rate or frames <= 0:
        return None
    return int(round(1000.0 * frames / float(rate))), frames, rate


def collect(events, wav_root):
    """The voices of the trace and the draws of the faces."""
    voices = []
    faces = []
    for stamp, text in events:
        match = VOICE_RE.match(text)
        if match:
            name = match.group(1)
            given = match.group(2)
            full = given if os.path.isabs(given) else os.path.join(wav_root, given)
            info = wav_length(full)
            voice = {"t": stamp, "name": name, "wav": given, "ms": 0,
                     "frames": 0, "rate": 0, "file": full, "run": None}
            if info is None:
                voice["ms"] = None
            else:
                voice["ms"], voice["frames"], voice["rate"] = info
            voices.append(voice)
            continue
        match = DRAW_RE.match(text)
        if match:
            member = match.group(1)
            if member.upper().startswith("FACE"):
                faces.append((stamp, member, int(match.group(2))))
    return voices, faces


def make_sequences(voices, merge_ms):
    """The speech of a speaker: the lines that follow each other."""
    seqs = []
    for voice in voices:
        if voice["ms"] is None:
            continue
        end = voice["t"] + voice["ms"]
        if seqs and voice["t"] - seqs[-1]["end"] <= merge_ms:
            seqs[-1]["end"] = max(seqs[-1]["end"], end)
            seqs[-1]["lines"].append(voice)
        else:
            seqs.append({"start": voice["t"], "end": end, "lines": [voice]})
    return seqs


def mouth_frames(faces):
    """The frames of the mouth: the frames 7..12 of a face."""
    return [(t, member, frame) for t, member, frame in faces
            if MOUTH_FROM <= frame <= MOUTH_TO]


def nearest(frames, moment, tol):
    """The frame of the mouth that is the closest to the moment."""
    best = None
    for stamp, member, frame in frames:
        distance = abs(stamp - moment)
        if distance > tol:
            continue
        if best is None or distance < best[0]:
            best = (distance, stamp, member, frame)
    return best


def analyse(voices, faces, tol, gap_tol, merge_ms):
    """The verdict of the sync: (the report, the failures)."""
    seqs = make_sequences(voices, merge_ms)
    mouths = mouth_frames(faces)
    report = []
    failures = []

    for seq in seqs:
        portrait = [f for f in faces if seq["start"] <= f[0] <= seq["end"]]
        seq["portrait"] = bool(portrait)
        entry = {"seq": seq, "problems": [], "frames": []}
        if not portrait:
            entry["problems"].append("the portrait of the speaker is not on the screen")
            report.append(entry)
            continue

        inside = [m for m in mouths if seq["start"] <= m[0] <= seq["end"]]
        entry["frames"] = inside
        if not inside:
            text = ("the mouth of the speaker did not move while the voice played "
                    "(%d ms of the voice)" % (seq["end"] - seq["start"]))
            entry["problems"].append(text)
            failures.append((seq, text))
            report.append(entry)
            continue

        first = nearest(mouths, seq["start"], tol)
        last = nearest(mouths, seq["end"], tol)
        entry["first"] = first
        entry["last"] = last
        if first is None:
            text = ("the mouth is not alive when the voice starts (%d ms from the start "
                    "of the voice, the tolerance is %d ms)" % (tol + 1, tol))
            entry["problems"].append(text)
            failures.append((seq, text))
        if last is None:
            text = ("the mouth is not alive when the voice ends (%d ms of the voice, "
                    "the tolerance is %d ms)" % (seq["end"] - seq["start"], tol))
            entry["problems"].append(text)
            failures.append((seq, text))

        for voice in seq["lines"]:
            end = voice["t"] + voice["ms"]
            if nearest(mouths, end, tol) is None:
                text = ("the mouth is not alive when the line %s ends (%d ms of the voice, "
                        "the tolerance is %d ms)" % (voice["name"], voice["ms"], tol))
                entry["problems"].append(text)
                failures.append((seq, text))

        gaps = [b[0] - a[0] for a, b in zip(inside, inside[1:])]
        entry["max_gap"] = max(gaps) if gaps else 0
        if entry["max_gap"] > gap_tol:
            text = ("the mouth breaks inside the voice: the pause of the animation is "
                    "%d ms (the tolerance is %d ms)" % (entry["max_gap"], gap_tol))
            entry["problems"].append(text)
            failures.append((seq, text))
        report.append(entry)

    judged = [e for e in report if e["seq"]["portrait"]]
    seen = [e for e in judged if e["frames"]]
    if not seen:
        failures.append((None, "no mouth was seen at all: the run proves nothing"))
        return report, failures

    # The mouth must not move in the silence: every frame of the mouth must
    # belong to the speech of a speaker whose portrait is on the screen.
    windows = [(e["seq"]["start"] - tol, e["seq"]["end"] + tol) for e in seen]
    for stamp, member, frame in mouth_frames(faces):
        if not any(lo <= stamp <= hi for lo, hi in windows):
            text = ("the mouth moves in the silence (%d ms after the end of the speech)"
                    % min(abs(stamp - hi) for lo, hi in windows))
            failures.append((None, text))
            break
    return report, failures


def cut_the_mouth_in_half(faces, report):
    """The speech is cut: the animation of the mouth is half of it."""
    halves = []
    for entry in report:
        frames = entry.get("frames") or []
        if not frames:
            continue
        middle = (frames[0][0] + frames[-1][0]) // 2
        halves.append((frames[0][0], middle))
    cut = []
    for stamp, member, frame in faces:
        if MOUTH_FROM <= frame <= MOUTH_TO:
            inside = [h for h in halves if h[0] <= stamp <= h[1]]
            if inside:
                continue
        cut.append((stamp, member, frame))
    return cut


def move_the_mouth(faces, shift_ms):
    """The animation of the mouth does not follow the voice."""
    moved = []
    for stamp, member, frame in faces:
        if MOUTH_FROM <= frame <= MOUTH_TO:
            moved.append((stamp + shift_ms, member, frame))
        else:
            moved.append((stamp, member, frame))
    return moved


def print_report(report, voices, failures, tag):
    print("=== the voices of the run ===")
    for voice in voices:
        if voice["ms"] is None:
            print("  %-8s the file of the voice is missing: %s" % (voice["name"], voice["file"]))
        else:
            print("  %-8s %s: %d samples at %d Hz = %d ms"
                  % (voice["name"], voice["wav"], voice["frames"], voice["rate"], voice["ms"]))
    print("=== the mouth of the speakers (%s) ===" % tag)
    for entry in report:
        seq = entry["seq"]
        lines = ", ".join(v["name"] for v in seq["lines"])
        if not entry["seq"]["portrait"]:
            print("  %s: the portrait of the speaker is not on the screen: no mouth to judge"
                  % lines)
            continue
        frames = entry.get("frames") or []
        if not frames:
            print("  %s: %d ms of the voice, the mouth: no animation at all"
                  % (lines, seq["end"] - seq["start"]))
            for problem in entry["problems"]:
                print("      %s" % problem)
            continue
        gaps = [b[0] - a[0] for a, b in zip(frames, frames[1:])]
        period = statistics.median(gaps) if gaps else 0
        print("  %s: %d ms of the voice, %d frames of the mouth" %
              (lines, seq["end"] - seq["start"], len(frames)))
        print("      the mouth starts %+d ms from the start of the voice"
              % (frames[0][0] - seq["start"]))
        print("      the mouth ends %+d ms from the end of the voice"
              % (seq["end"] - frames[-1][0]))
        print("      the period of the mouth: %d ms, the longest pause: %d ms"
              % (period, max(gaps) if gaps else 0))
        for problem in entry["problems"]:
            print("      %s" % problem)
    if failures:
        print("=== the failures (%s) ===" % tag)
        for seq, text in failures:
            print("  %s: %s" % (", ".join(v["name"] for v in seq["lines"]) if seq else "the run",
                                text))
    else:
        print("=== the failures (%s): none ===" % tag)


def main(argv):
    parser = argparse.ArgumentParser(description="The mouth of the speaker follows the voice")
    parser.add_argument("--path", required=True, help="the tree of the port")
    parser.add_argument("--log", required=True, help="the stamped trace of the port")
    parser.add_argument("--tol-ms", type=int, default=300,
                        help="the tolerance of the sync (the start, the end, the stop)")
    parser.add_argument("--gap-ms", type=int, default=600,
                        help="the longest pause of the animation that is not a break")
    parser.add_argument("--merge-ms", type=int, default=2000,
                        help="the gap that makes two lines one speech")
    parser.add_argument("--wav-root", default=None,
                        help="the root of the pack of the sound (default <path>/game/audio/wav)")
    args = parser.parse_args(argv[1:])

    wav_root = args.wav_root or os.path.join(args.path, "game", "audio", "wav")
    events = read_stamped(args.log)
    voices, faces = collect(events, wav_root)

    if not voices:
        print("FAIL: no voice was heard in the run: %s" % args.log)
        return 1

    report, failures = analyse(voices, faces, args.tol_ms, args.gap_ms, args.merge_ms)
    print_report(report, voices, failures, "the run")

    print("=== the controls ===")
    rc = 1 if failures else 0

    cut = cut_the_mouth_in_half(faces, report)
    _, control_failures = analyse(voices, cut, args.tol_ms, args.gap_ms, args.merge_ms)
    if control_failures:
        print("  the control of the cut speech: the detector sees it (%d failures)"
              % len(control_failures))
    else:
        print("  THE CONTROL OF THE CUT SPEECH IS RED: the detector cannot see the mouth "
              "that stops in the middle of the voice")
        rc = 1

    moved = move_the_mouth(faces, args.tol_ms + 100)
    _, control_failures = analyse(voices, moved, args.tol_ms, args.gap_ms, args.merge_ms)
    if control_failures:
        print("  the control of the mouth that does not follow the voice: the detector sees it "
              "(%d failures)" % len(control_failures))
    else:
        print("  THE CONTROL OF THE MOUTH IS RED: the detector cannot see the mouth that "
              "does not follow the voice")
        rc = 1

    if rc:
        print("\nFAIL: the mouth of the speaker does not follow the voice of the line")
        return 1
    print("\nOK: the mouth of the speaker follows the voice of the line")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
