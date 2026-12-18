#!/usr/bin/env python3
"""The metadata of the movies of the pack: one JSON file for every WSA.

The frames of a movie of the pack are a sequence of the PNGs, and the
sequence is not a video yet: the time between the frames and the sound
that plays with them are in the scripts of the game, not in the files of
the pack.  This tool reads them and writes one JSON file per movie:

    {
      "member": "ACCEPT.WSA",
      "frames": 12,
      "width": 176,
      "height": 96,
      "tick_ms": 16,
      "frame_delay_ticks": 10,
      "duration_ms": 1920,
      "scenes": [
        {"script": "LEVEL1.INF", "background": "PEDESTAL.CPS",
         "palette": "scn.PEDESTAL.CPS", "x": 112, "y": 24,
         "frame_delay_ticks": 10, "duration_ms": 1920}
      ],
      "sounds": [
        {"track": 151, "name": "ACCEPT2", "file": "sfx/voc.pak/ACCEPT2.wav",
         "duration_ms": 1611, "at_frame": 0, "source": "part"}
      ]
    }

The time between the frames is the number of the ticks of the game that
the script names (olol_initAnimStruct), and a tick of the game is 16
milliseconds long (the engine: the tick is a sixtieth of a second,
lolcore/game/engine/kyra_v1.cpp).

The sound of a movie is the sound that plays with it: the sound of a part
of the animation (olol_setupBackgroundAnimationPart, with the frame it
plays at) and the sounds the script plays (olol_playSoundEffect).  The
number of the sound is the number of the track of the table of the sounds
of the game (the table of the static data: kLoLIngameSfxIndex), and the
scripts name the file of every track (olol_assignCustomSfx).  The music
of the game is not a sound effect: it is not in the metadata.

Usage:
    python3 tools/graphics/wsa_metadata.py --pack game/graphics/png \\
        --census docs/port/census/scenes --asm docs/port/census/scenes/asm \\
        --static port/data/static-data-v2.json \\
        --audio-index game/audio/wav/index.tsv --audio-root game/audio/wav \\
        --out game/graphics/wsa
"""

import argparse
import json
import os
import re
import struct
import sys

TOOL_NAME = "tools/graphics/wsa_metadata.py"

# The tick of the game: the engine runs at sixty ticks a second
# (lolcore/game/engine/kyra_v1.cpp: the tick is a sixtieth of a second).
TICK_MS = 16

# The delay of the movies of the cinematics: the command of the engine that
# opens a movie of a TIM gives it ten ticks (TIMInterpreter::cmd_initWSA).
CINEMATIC_DELAY = 10

# The call of a listing: the address, the name of the call and its
# arguments.
CALL_RE = re.compile(r"^([0-9A-F]{4}):.*?;\s*(olol_\w+)\((.*)\)\s*\[the id")
# A string of the arguments: the name of a member of the game.
STRING_RE = re.compile('"b\'(.*?)\'(?=[,")])')


def args_of(text):
    """The arguments of a call: the strings are taken out, the rest are the
    values of the stack, in the order of the engine."""
    clean = STRING_RE.sub(" ", text)
    out = []
    for token in clean.split(","):
        token = token.strip()
        if token:
            out.append(token)
    return out


def number_of(token):
    """The number of an argument of a call: the question mark is a value the
    listing of the script does not know."""
    try:
        return int(token)
    except (TypeError, ValueError):
        return None


def calls_of(path):
    """The calls of a listing of a script, in the order of the addresses."""
    calls = []
    with open(path, errors="replace") as handle:
        for line in handle:
            match = CALL_RE.match(line)
            if not match:
                continue
            calls.append({
                "address": int(match.group(1), 16),
                "call": match.group(2),
                "strings": STRING_RE.findall(match.group(3)),
                "args": args_of(match.group(3)),
            })
    return calls


def sfx_index_of(static):
    """The table of the sounds of the game: the slot of the file of every
    track and the priority of it (the table of the static data of the
    game: kLoLIngameSfxIndex)."""
    document = json.load(open(static))
    table = document.get("tables", {}).get("kLoLIngameSfxIndex")
    if not table:
        return []
    return [record.get("soundIndex", 0) for record in table.get("records", [])]


def sfx_table_of(path):
    """The table of the game: the name of the file of every slot of the
    sounds of the game.

    The table is the static resource of the engine (the file
    port/data/kyra.dat: a list of names, every one of them a NUL
    terminated string, with the count of them in front of it).  The names
    that are masked with XXXXXXXX have no file in this platform, and the
    sentinel EMPTY means "no sound"."""
    try:
        with open(path, "rb") as handle:
            data = handle.read()
    except (IOError, OSError):
        return []

    for offset in range(0, len(data) - 8):
        count = struct.unpack_from(">I", data, offset)[0]
        if not 50 <= count <= 600:
            continue
        pos = offset + 4
        names = []
        ok = True
        for _ in range(count):
            end = data.find(b"\x00", pos)
            if end < 0:
                ok = False
                break
            name = data[pos:end]
            if not 1 <= len(name) <= 16 or any(c < 32 or c > 126 for c in name):
                ok = False
                break
            names.append(name.decode("ascii"))
            pos = end + 1
        if not ok:
            continue
        # the table of the sounds of the game is the one that carries the
        # sentinel EMPTY and the name of the first effect of the game
        if "EMPTY" in names and "1BOLTC" in names:
            return names
    return []


def sfx_names(asm_dir, sfx_index, table_names):
    """The name of the file of every track of the sounds of the game.

    The table of the static data names the slot of the file of every
    track, the table of the game names the file of every slot, and the
    scripts name the file of every slot again (olol_assignCustomSfx)."""
    slot_of = {}
    for track in range(len(sfx_index) // 2):
        slot_of[track] = sfx_index[track * 2]

    names = {}
    for slot, name in enumerate(table_names):
        names[slot] = name

    if os.path.isdir(asm_dir):
        for name in sorted(os.listdir(asm_dir)):
            if not name.endswith(".asm"):
                continue
            for call in calls_of(os.path.join(asm_dir, name)):
                if call["call"] != "olol_assignCustomSfx":
                    continue
                if not call["strings"] or len(call["args"]) < 2:
                    continue
                track = number_of(call["args"][1])
                if track is None:
                    continue
                names[slot_of.get(track, track)] = call["strings"][0].upper()

    out = {}
    for track, slot in slot_of.items():
        name = names.get(slot)
        if not name or name == "XXXXXXXX" or name == "EMPTY":
            continue
        out[track] = name
    return out


def wav_duration_ms(path):
    """The time of a WAV file: the size of the data of it and the rate of
    it."""
    try:
        with open(path, "rb") as handle:
            head = handle.read(12)
            if len(head) < 12 or head[:4] != b"RIFF" or head[8:12] != b"WAVE":
                return None
            byte_rate = None
            data_size = None
            while True:
                chunk = handle.read(8)
                if len(chunk) < 8:
                    break
                tag = chunk[:4]
                length = struct.unpack("<I", chunk[4:8])[0]
                if tag == b"fmt ":
                    body = handle.read(min(length, 16))
                    if len(body) >= 12:
                        byte_rate = struct.unpack("<I", body[8:12])[0]
                elif tag == b"data":
                    data_size = length
                    break
                else:
                    handle.seek(length + (length & 1), os.SEEK_CUR)
            if not byte_rate or data_size is None:
                return None
            return int(round(data_size * 1000.0 / byte_rate))
    except (IOError, OSError):
        return None


def png_size(path):
    """The size of a PNG: its width and its height."""
    try:
        with open(path, "rb") as handle:
            head = handle.read(24)
        if len(head) < 24 or head[:8] != b"\x89PNG\r\n\x1a\n":
            return (0, 0)
        return struct.unpack(">II", head[16:24])
    except (IOError, OSError):
        return (0, 0)


def movies_of_pack(pack):
    """The movies of the pack: the number of the frames of every one of them
    and the size of the frames."""
    out = {}
    folder = os.path.join(pack, "WSA")
    if not os.path.isdir(folder):
        return out
    for member in sorted(os.listdir(folder)):
        path = os.path.join(folder, member)
        if not os.path.isdir(path):
            continue
        frames = sorted(name for name in os.listdir(path)
                        if name.endswith(".png"))
        if not frames:
            continue
        width, height = png_size(os.path.join(path, frames[0]))
        out[member.upper()] = {
            "frames": len(frames),
            "width": width,
            "height": height,
            "folder": os.path.join("WSA", member),
        }
    return out


def scenes_of_census(census):
    """The scenes of the movies: the script, the background of the scene,
    the place of the movie on the screen and the time between its frames."""
    out = {}
    path = os.path.join(census, "animations.tsv")
    if not os.path.exists(path):
        return out
    with open(path) as handle:
        head = handle.readline().rstrip("\n").split("\t")
        index = {name: i for i, name in enumerate(head)}

        def value(row, name, default=""):
            if name not in index or index[name] >= len(row):
                return default
            return row[index[name]]

        for line in handle:
            row = line.rstrip("\n").split("\t")
            member = value(row, "member").upper()
            if not member:
                continue
            delay = number_of(value(row, "delay_ticks", ""))
            source = "the script"
            scene = {
                "script": value(row, "script"),
                "background": value(row, "background"),
                "palette": value(row, "palette_key"),
                "x": number_of(value(row, "x", "")),
                "y": number_of(value(row, "y", "")),
                "frame_delay_ticks": delay,
                "frame_delay_ms": None,
                "duration_ms": None,
                "delay_source": source,
                "tracks": [int(t) for t in value(row, "tracks").split(",")
                           if t.strip().isdigit()],
                "parts": [],
            }
            for part in value(row, "parts").split(","):
                if not part.strip():
                    continue
                sfx, _, frame = part.partition(":")
                scene["parts"].append((int(sfx), int(frame or 0)))
            out.setdefault(member, []).append(scene)
    return out


def cinematic_members(tim_path):
    """The movies of the cinematics: the names of the files of the cinematics.

    The table of the strings of every cinematics names the files of it (the
    movie of the scene, the voice of the line).  The name of a movie is
    written with or without the extension of the file."""
    out = set()
    try:
        document = json.load(open(tim_path))
    except (IOError, OSError, ValueError):
        return out
    for tim in (document.get("tim") or {}).values():
        if not isinstance(tim, dict):
            continue
        for name in tim.get("strings") or []:
            name = str(name).upper()
            out.add(name)
            out.add(name + ".WSA")
    return out


def audio_index_of(path):
    """The index of the sound: the name of a sound and the file of it."""
    out = {}
    if not os.path.exists(path):
        return out
    with open(path) as handle:
        handle.readline()
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < 2 or not row[0]:
                continue
            out[row[0].upper()] = row[1]
    return out


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--pack", default="game/graphics/png",
                        help="the pack of the colours")
    parser.add_argument("--census", default="docs/port/census/scenes",
                        help="the census of the scenes (the table of the "
                             "animations)")
    parser.add_argument("--asm", default="docs/port/census/asm",
                        help="the folder of the listings of the scripts")
    parser.add_argument("--static", default="port/data/static-data-v2.json",
                        help="the tables of the static data of the game")
    parser.add_argument("--static-resource", default="port/data/kyra.dat",
                        help="the static resource of the engine (the table "
                             "of the names of the sounds)")
    parser.add_argument("--tim", default="port/data/tim.json",
                        help="the data of the cinematics (the movies of them)")
    parser.add_argument("--audio-index", default="game/audio/wav/index.tsv",
                        help="the index of the sound")
    parser.add_argument("--audio-root", default="game/audio/wav",
                        help="the tree of the sound")
    parser.add_argument("--out", default="game/graphics/wsa",
                        help="the folder of the metadata of the movies")
    parser.add_argument("--tick-ms", type=int, default=TICK_MS,
                        help="the length of the tick of the game in "
                             "milliseconds")
    args = parser.parse_args(argv)

    movies = movies_of_pack(args.pack)
    scenes = scenes_of_census(args.census)
    cinematics = cinematic_members(args.tim)
    sfx_index = sfx_index_of(args.static)
    names = sfx_names(args.asm, sfx_index,
                      sfx_table_of(args.static_resource))
    audio = audio_index_of(args.audio_index)

    # the voice of the cinematics: the chains of the TIM play a VOC over the
    # movie (the opcode 0x08 loads it, the opcode 0x0A plays it; the tool
    # tim_voices.py walks the chains and attributes the VOC to the movie of
    # the slot); the metadata of the movie holds them as the sounds of the
    # source "tim-voice" (T3 of the tickets of the videos).
    import tim_voices
    tim_voice_entries, tim_sfx_entries, _tim_unattributed, _tim_music = \
        tim_voices.collect(os.path.dirname(os.path.dirname(os.path.dirname(
            os.path.abspath(__file__)))))

    os.makedirs(args.out, exist_ok=True)

    written = 0
    sounds_total = 0
    tim_added = 0
    for member in sorted(movies):
        info = movies[member]
        the_scenes = scenes.get(member, [])
        delay = None
        for scene in the_scenes:
            if scene["frame_delay_ticks"] is not None:
                delay = scene["frame_delay_ticks"]
                break
        if delay is None and member in cinematics:
            # a movie of a cinematics: the engine opens it with the delay of
            # ten ticks
            delay = CINEMATIC_DELAY
            the_scenes = the_scenes + [{
                "script": "the cinematics",
                "background": "",
                "palette": "",
                "x": None,
                "y": None,
                "frame_delay_ticks": delay,
                "frame_delay_ms": delay * TICK_MS,
                "duration_ms": delay * TICK_MS,
                "delay_source": "the engine (the cinematics)",
                "tracks": [],
                "parts": [],
            }]
        for scene in the_scenes:
            ticks = scene["frame_delay_ticks"]
            if ticks is None:
                continue
            # a delay of zero ticks means that the frame of the moment is
            # drawn again on the next turn of the loop of the game: a tick
            ticks = max(ticks, 1)
            scene["frame_delay_ticks"] = ticks
            scene["frame_delay_ms"] = ticks * args.tick_ms
            scene["duration_ms"] = ticks * args.tick_ms

        sounds = []
        seen = set()
        for scene in the_scenes:
            for track, frame, source in (
                    [(t, None, "script") for t in scene["tracks"]] +
                    [(s, f, "part") for s, f in scene["parts"]]):
                if track in seen:
                    continue
                seen.add(track)
                name = names.get(track, "")
                file = audio.get(name, "")
                entry = {
                    "track": track,
                    "name": name,
                    "file": file,
                    "duration_ms": None,
                    "source": source,
                }
                if file:
                    entry["duration_ms"] = wav_duration_ms(
                        os.path.join(args.audio_root, file))
                if frame is not None:
                    entry["at_frame"] = frame
                sounds.append(entry)

        # the voice of the cinematic of the movie (the TIM): the VOC that
        # the chains play over it, and the SFX of the opcode 0x0A with an
        # empty slot (the runtime plays the SFX track of the index there)
        have_names = {s["name"] for s in sounds}
        for entry in tim_voice_entries.get(member, []):
            if not entry["file"] or entry["name"] in have_names:
                continue
            have_names.add(entry["name"])
            full = os.path.join(args.audio_root, entry["file"])
            sounds.append({
                "track": entry["slot"],
                "name": entry["name"],
                "file": entry["file"],
                "duration_ms": (wav_duration_ms(full)
                                if os.path.exists(full) else None),
                "source": "tim-voice",
            })
            tim_added += 1
        for entry in tim_sfx_entries.get(member, []):
            name = names.get(entry["track"], "")
            file = audio.get(name, "") if name else ""
            if not name or name in have_names:
                continue
            have_names.add(name)
            full = os.path.join(args.audio_root, file) if file else ""
            sounds.append({
                "track": entry["track"],
                "name": name,
                "file": file,
                "duration_ms": (wav_duration_ms(full)
                                if full and os.path.exists(full) else None),
                "source": "tim-sfx",
            })
            tim_added += 1

        document = {
            "member": member,
            "frames": info["frames"],
            "width": info["width"],
            "height": info["height"],
            "folder": info["folder"],
            "tick_ms": args.tick_ms,
            "frame_delay_ticks": delay,
            "duration_ms": (info["frames"] * delay * args.tick_ms)
                           if delay is not None else None,
            "delay_source": (the_scenes[0]["delay_source"]
                             if the_scenes else None),
            "scenes": the_scenes,
            "sounds": sounds,
        }

        path = os.path.join(args.out, member + ".json")
        with open(path, "w") as handle:
            json.dump(document, handle, indent=1, sort_keys=True)
            handle.write("\n")
        written += 1
        sounds_total += len(sounds)

    print("the metadata of the movies: %d files in %s" % (written, args.out))
    print("the sounds of the movies: %d" % sounds_total)
    print("the sounds of the cinematics added from the TIM chains: %d" % tim_added)
    print("the tool: %s" % TOOL_NAME)
    return 0


if __name__ == "__main__":
    sys.exit(main())
