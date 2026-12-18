#!/usr/bin/env python3
"""bake_v3.py — M003/T3: the audio of all 296 members, v3.

Sources (read only):
  run/CENSUS-V3-PLAN.json   the v3 plan (T2): cinematic members carry the
                            window-relative events (t_ms, wav, volume, kind,
                            evidence) from the simulated chain clock; ambient
                            and none members are the v2 passthrough;
  run/audio-v2/MANIFEST.json the v2 placements for the passthrough members
                            (start_ms, wav — baked at full volume exactly as
                            v2 baked them: "script-driven: v2 behavior, do not
                            break");
  game/audio/wav/**          the masters (44100 Hz s16le; stereo sum/2).

v3 rules:
  - cinematic: every event starts at its window-relative millisecond; the
    volume parameter is applied as a linear scale volume/255 (the engine
    plays op10 at param*255/100, script_tim.cpp:1047, and ext-sound at 255,
    sound_lol.cpp:207-230 — v2 mixed everything at full volume);
  - passthrough: identical placements and full volume as v2 (the output must
    be byte-identical to run/audio-v2/<M>.wav — checked in T4);
  - identical (start_ms, wav) placements are deduplicated and counted (v2 rule);
  - a missing wav is an ERROR in the manifest, not a silent skip (v2 rule);
  - clip length = max(video, audio_end); the wav holds the whole clip.

Deliverable: run/audio-v3/<MEMBER>.wav + run/audio-v3/MANIFEST-V3.json/.tsv.
"""
import csv
import json
import os
import struct
import wave

ROOT = os.environ.get("LOLROOT", "/home/vaskes/loltest/LOL.new")
AUDIO_ROOT = os.path.join(ROOT, "game", "audio", "wav")
RUN = os.path.join(ROOT, "run")
OUT = os.path.join(RUN, "audio-v3")
RATE = 44100


def read_wav(path):
    with wave.open(path, "rb") as h:
        return (h.getframerate(), h.getsampwidth(), h.getnchannels(),
                list(struct.unpack("<%dh" % (h.getnframes() * h.getnchannels()),
                                   h.readframes(h.getnframes()))))


def to_mono(samples, channels):
    if channels == 1:
        return samples
    if channels == 2:
        return [(samples[2 * i] + samples[2 * i + 1]) // 2 for i in range(len(samples) // 2)]
    out = []
    for i in range(0, len(samples) - channels + 1, channels):
        out.append(sum(samples[i:i + channels]) // channels)
    return out


def scale(samples, volume):
    if volume >= 255:
        return samples
    k = volume / 255.0
    return [int(round(v * k)) for v in samples]


def main():
    os.makedirs(OUT, exist_ok=True)
    plan = json.load(open(os.path.join(RUN, "CENSUS-V3-PLAN.json")))
    v2man = json.load(open(os.path.join(RUN, "audio-v2", "MANIFEST.json")))

    manifest = {}
    rows = []
    errors_total = 0
    for member in sorted(plan.keys()):
        e = plan[member]
        v2 = v2man[member]
        errors = []
        if e["v3_class"] == "cinematic":
            video_ms = e["video_ms"]
            items = [{"start_ms": ev["t_ms"], "wav": ev["wav"], "volume": ev["volume"],
                      "name": os.path.basename(ev["wav"] or "?")[:-4],
                      "evidence": ev["evidence"], "kind": ev["kind"]}
                     for ev in e["events"]]
        else:
            video_ms = v2["video_ms"]
            items = [{"start_ms": s["start_ms"], "wav": s["wav"], "volume": 255,
                      "name": s["name"], "evidence": s["evidence"],
                      "kind": s.get("kind", "")}
                     for s in v2["sounds"]]

        seen = set()
        placed = []
        deduped = 0
        skipped = []
        for it in items:
            key = (it["start_ms"], it["wav"])
            if key in seen:
                deduped += 1
                continue
            seen.add(key)
            rel = it["wav"]
            if not rel:
                # negative evidence: the event resolved to no wav (sfx track
                # without a voc file — the DOS midi/pcspk path, sound_lol.cpp:
                # 231-240 — or an EMPTY entry). Documented, not an error.
                skipped.append({"start_ms": it["start_ms"], "name": it["name"],
                                "evidence": it["evidence"]})
                continue
            full = os.path.join(AUDIO_ROOT, rel)
            if not os.path.exists(full):
                errors.append("missing-wav:%s:%s" % (it["name"], rel))
                continue
            try:
                rate, width, channels, samples = read_wav(full)
            except Exception as exc:  # noqa: BLE001
                errors.append("unreadable-wav:%s:%s" % (it["name"], exc))
                continue
            if rate != RATE or width != 2:
                errors.append("master-format:%s:%dHz/%dbit" % (it["name"], rate, width * 8))
                continue
            mono = to_mono(samples, channels)
            if channels != 1:
                errors.append("downmixed:%s:%dch->1" % (it["name"], channels))
            mono = scale(mono, it["volume"])
            dur_ms = int(round(1000.0 * len(mono) / rate))
            placed.append((it["start_ms"], mono, it, dur_ms))

        audio_end = max([s + d for (s, _m, _i, d) in placed], default=0)
        clip_ms = max(video_ms, audio_end)
        n = max(1, int(round(RATE * clip_ms / 1000.0)))
        buf = [0] * n
        for start, mono, it, dur in placed:
            off = int(round(RATE * start / 1000.0))
            for i, value in enumerate(mono):
                j = off + i
                if j < n:
                    buf[j] += value
        out = [max(-32768, min(32767, v)) for v in buf]
        with wave.open(os.path.join(OUT, member + ".wav"), "wb") as h:
            h.setnchannels(1)
            h.setsampwidth(2)
            h.setframerate(RATE)
            h.writeframes(struct.pack("<%dh" % len(out), *out))

        silent = not placed
        manifest[member] = {
            "v3_class": e["v3_class"],
            "category_v2": v2["category"],
            "frames": v2["frames"], "delay_ms": v2["delay_ms"],
            "video_ms": video_ms, "clip_ms": clip_ms, "audio_end_ms": audio_end,
            "silent": int(silent), "n_sounds": len(placed), "deduped": deduped,
            "skipped_no_wav": skipped,
            "errors": errors,
            "volume_scaled": int(e["v3_class"] == "cinematic"
                                 and any(it["volume"] < 255 for (_s, _m, it, _d) in placed)),
            "sounds": [{"start_ms": it["start_ms"], "name": it["name"], "wav": it["wav"],
                        "volume": it["volume"], "evidence": it["evidence"],
                        "kind": it["kind"]} for (_s, _m, it, _d) in placed],
        }
        errors_total += len(errors)
        rows.append({"member": member, "status": "OK" if not errors else "OK_WITH_ERRORS",
                     "v3_class": e["v3_class"], "video_ms": video_ms, "clip_ms": clip_ms,
                     "n_sounds": len(placed), "deduped": deduped, "silent": int(silent),
                     "errors": len(errors), "error_detail": ";".join(errors)})

    with open(os.path.join(OUT, "MANIFEST-V3.json"), "w") as h:
        json.dump(manifest, h, indent=1)
    with open(os.path.join(OUT, "MANIFEST-V3.tsv"), "w", newline="") as h:
        w = csv.DictWriter(h, fieldnames=list(rows[0].keys()), delimiter="\t",
                           extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)

    ok = sum(1 for r in rows if r["status"].startswith("OK"))
    silent = sum(1 for r in rows if r["silent"])
    cin = sum(1 for r in rows if r["v3_class"] == "cinematic")
    print("members: %d ok: %d cinematic: %d silent: %d errors: %d"
          % (len(rows), ok, cin, silent, errors_total))
    print("wrote run/audio-v3/ (%d wav + MANIFEST-V3.json/.tsv)" % len(rows))


if __name__ == "__main__":
    main()
