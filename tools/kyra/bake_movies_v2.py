#!/usr/bin/env python3
"""bake_movies_v2.py -- T3: the audio assembly of the WSA movies, v2.

The v1 assembler (tools/kyra/bake_movies.py, build_audio) glued the
sounds without a frame binding one after another from 0 (seq_cursor,
lines 50-72) and decimated the stereo masters (samples[::2], line 66);
a missing wav was skipped in silence (line 64).  The v2 rules (ticket
T3):

  - the placement is by start_ms of the v2 trace (run/AUDIO-V2-TRACE
    .json): every sound of run/audio-v2/<MEMBER>.wav starts at its own
    millisecond -- there is NO sequential gluing;
  - a missing wav is an ERROR in the report (run/AUDIO-V2-BAKE.tsv and
    the manifest), not a silent skip; the member is baked without that
    sound and the error is listed;
  - a master that is not 44100 Hz mono s16le is an ERROR (the masters
    are not resampled: the rule of the project); a stereo master would
    be mixed down by sum/2 (not by decimation) -- the rule is here so
    the report says if a master ever breaks it;
  - the length of the clip is max(video, audio) with a supplement: the
    wav of the member holds the whole clip (the silence is appended);
  - every member gets a wav (a silent member gets the silence of the
    length of its video, flagged silent=1): T4 then has one uniform
    pipeline (decision documented, ticket T4 allows either and asks for
    the decision here);
  - identical (start_ms, wav) placements are deduplicated and counted
    (the census holds repeated part entries; the game fires each part
    once, the clip plays the sound once at that moment).

The video length of a member: frames * delay_ms, with the delay_ms of
run/segments-T2.json (the delay the v1 video really used: the scene
delay of the census, the 160 ms fallback where the census does not
cover).  For the 41 repaired members segments-T2 already holds 16 ms
(the scene clamp of the 0 ticks of the script = the v2 repair, run/
METADATA-V2-REPAIR.json), so the two sources agree.

Deliverable: tools/kyra/bake_movies_v2.py + run/audio-v2/<MEMBER>.wav
+ run/audio-v2/MANIFEST.json + run/audio-v2/MANIFEST.tsv.  Nothing
outside run/ is written; the masters are read only.

Usage: python3 tools/kyra/bake_movies_v2.py [--member NAME.WSA]
"""

import argparse
import csv
import json
import os
import struct
import wave

ROOT = os.environ.get("LOL_ROOT", "/home/vaskes/loltest/LOL.new")
AUDIO_ROOT = os.path.join(ROOT, "game/audio/wav")
WSA_DIR = os.path.join(ROOT, "game/graphics/wsa")
RUN_DIR = os.path.join(ROOT, "run")
OUT_DIR = os.path.join(RUN_DIR, "audio-v2")

TICK_MS = 16
RATE = 44100


def read_wav(path):
    """(rate, sampwidth, channels, [int16 samples])."""
    with wave.open(path, "rb") as handle:
        return (handle.getframerate(), handle.getsampwidth(),
                handle.getnchannels(),
                list(struct.unpack("<%dh" % (handle.getnframes() * handle.getnchannels()),
                                   handle.readframes(handle.getnframes()))))


def to_mono(samples, channels):
    """sum/2 down-mix (the ticket: not the decimation samples[::2])."""
    if channels == 1:
        return samples
    if channels == 2:
        return [(samples[2 * i] + samples[2 * i + 1]) // 2
                for i in range(len(samples) // 2)]
    # more than two channels: the mean of every frame
    out = []
    for i in range(0, len(samples) - channels + 1, channels):
        out.append(sum(samples[i:i + channels]) // channels)
    return out


def video_ms_of(member, repair, segments):
    """frames * delay * 1 ms.  The delay is the one the v1 video really
    used: run/segments-T2.json (the scene delay of the census, the 160 ms
    fallback where the census does not cover the member).  For the 41
    repaired members segments-T2 already holds 16 ms (the scene clamp of
    the 0 ticks of the script), so the repair and the segments agree; the
    repair is the fallback when a member is missing from segments."""
    with open(os.path.join(WSA_DIR, member + ".json")) as handle:
        meta = json.load(handle)
    frames = meta.get("frames") or 0
    seg = segments.get(member)
    if seg:
        delay_ms = seg[0].get("delay_ms")
        source = "segments-T2 (the v1 video delay)"
    elif member in repair:
        delay_ms = repair[member] * TICK_MS
        source = "the repair (run/METADATA-V2-REPAIR.json)"
    else:
        ticks = meta.get("frame_delay_ticks") or 0
        delay_ms = ticks * TICK_MS
        source = "the v1 json"
    return frames, delay_ms, frames * delay_ms, source


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--member", default=None)
    args = parser.parse_args()
    os.makedirs(OUT_DIR, exist_ok=True)

    trace = json.load(open(os.path.join(RUN_DIR, "AUDIO-V2-TRACE.json")))["trace"]
    repair_doc = json.load(open(os.path.join(RUN_DIR, "METADATA-V2-REPAIR.json")))
    repair = {row["member"]: row["frame_delay_ticks_v2"]
              for row in repair_doc["members"] if row.get("frame_delay_ticks_v2")}
    segments = json.load(open(os.path.join(RUN_DIR, "segments-T2.json")))

    members = [args.member] if args.member else sorted(trace.keys())
    manifest = {}
    rows = []
    errors_total = 0
    for member in members:
        row = trace.get(member)
        if row is None:
            rows.append({"member": member, "status": "ERROR_NOT_IN_TRACE"})
            continue
        frames, delay_ms, v_ms, v_source = video_ms_of(member, repair, segments)

        # the placements of the v2 trace, deduplicated by (start_ms, wav)
        seen = set()
        sounds = []
        deduped = 0
        for item in row["placed"]:
            key = (item["start_ms"], item["wav"])
            if key in seen:
                deduped += 1
                continue
            seen.add(key)
            sounds.append(item)

        errors = []
        # the audio span and the buffer of the clip
        placed = []  # (start_ms, samples, wav, name, evidence)
        audio_end_ms = 0
        for item in sounds:
            rel = item["wav"]
            full = os.path.join(AUDIO_ROOT, rel)
            if not rel or not os.path.exists(full):
                errors.append("missing-wav:%s:%s" % (item["name"], rel or ""))
                continue
            try:
                rate, width, channels, samples = read_wav(full)
            except Exception as exc:  # noqa: BLE001 - reported, not raised
                errors.append("unreadable-wav:%s:%s" % (item["name"], exc))
                continue
            if rate != RATE or width != 2:
                errors.append("master-format:%s:%dHz/%dbit" % (item["name"], rate, width * 8))
                continue
            mono = to_mono(samples, channels)
            if channels != 1:
                errors.append("downmixed:%s:%dch->1" % (item["name"], channels))
            dur_ms = int(round(1000.0 * len(mono) / rate))
            start = int(item["start_ms"])
            placed.append((start, mono, item))
            audio_end_ms = max(audio_end_ms, start + dur_ms)

        clip_ms = max(v_ms, audio_end_ms)
        n = max(1, int(round(RATE * clip_ms / 1000.0)))
        buf = [0] * n
        for start, mono, item in placed:
            off = int(round(RATE * start / 1000.0))
            for i, value in enumerate(mono):
                j = off + i
                if j < n:
                    buf[j] += value
        out = [max(-32768, min(32767, value)) for value in buf]
        wav_path = os.path.join(OUT_DIR, member + ".wav")
        with wave.open(wav_path, "wb") as handle:
            handle.setnchannels(1)
            handle.setsampwidth(2)
            handle.setframerate(RATE)
            handle.writeframes(struct.pack("<%dh" % len(out), *out))

        silent = not placed
        if silent and not errors:
            pass  # the silence of the video length, flagged below
        manifest[member] = {
            "frames": frames, "delay_ms": delay_ms, "video_ms": v_ms,
            "video_delay_source": v_source,
            "clip_ms": clip_ms, "audio_end_ms": audio_end_ms,
            "silent": int(silent), "n_sounds": len(placed),
            "deduped": deduped, "errors": errors,
            "category": row["category"],
            "sounds": [{"start_ms": item["start_ms"], "name": item["name"],
                        "wav": item["wav"], "evidence": item["evidence"],
                        "kind": item.get("kind", "")}
                       for _, _, item in placed],
        }
        errors_total += len(errors)
        rows.append({"member": member, "status": "OK" if not errors else "OK_WITH_ERRORS",
                     "frames": frames, "delay_ms": delay_ms,
                     "video_ms": v_ms, "clip_ms": clip_ms,
                     "n_sounds": len(placed), "deduped": deduped,
                     "silent": int(silent), "errors": len(errors),
                     "error_detail": ";".join(errors)})

    with open(os.path.join(OUT_DIR, "MANIFEST.json"), "w") as handle:
        json.dump(manifest, handle, indent=1)
    with open(os.path.join(OUT_DIR, "MANIFEST.tsv"), "w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0].keys()),
                                delimiter="\t", extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)
    with open(os.path.join(RUN_DIR, "AUDIO-V2-BAKE.tsv"), "w", newline="") as handle:
        writer = csv.writer(handle, delimiter="\t")
        writer.writerow(["member", "status", "n_sounds", "clip_ms", "silent", "errors"])
        for row in rows:
            writer.writerow([row["member"], row["status"], row.get("n_sounds", 0),
                             row.get("clip_ms", 0), row.get("silent", 0),
                             row.get("error_detail", "")])

    ok = sum(1 for r in rows if r["status"].startswith("OK"))
    with_errors = sum(1 for r in rows if r["status"] == "OK_WITH_ERRORS")
    silent = sum(1 for r in rows if r.get("silent"))
    print("members: %d  ok: %d  with-errors: %d  silent: %d  errors: %d"
          % (len(rows), ok, with_errors, silent, errors_total))
    print("wrote: run/audio-v2/ (%d wav + MANIFEST.json + MANIFEST.tsv) + run/AUDIO-V2-BAKE.tsv"
          % len(members))


if __name__ == "__main__":
    main()