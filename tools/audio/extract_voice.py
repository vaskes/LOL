#!/usr/bin/env python3
"""The voices of the content pack: the spoken lines of the dialogues and
the voices of the three languages.

The runtime of the port must not decode anything from 1994, and the pack of
the published port must not hold a byte of the original game.  This script
converts the rest of the voice of the game into WAV PCM 44100 Hz / 16 bit /
mono, the format the whole pack uses:

  1. languages - the voice of the intro and of the finale of every language
     lives in the PAKs of the language of the game:
     DATA/{ENG,FRE,GER}/{INTROVOC,FINALE2}.PAK.  The names of the files are
     the same in every language, so the language is a part of the path of
     the file of the pack:
         voice/<lang>/<container>/<name>.wav
         sfx/<lang>/<container>/<name>.wav
     The role (a sound effect or a spoken line) is not guessed from the
     container: the table of the game kLoLIngameSfxFiles (the static
     resource port/data/kyra.dat) names the effects the game plays.

  2. talk      - the spoken lines of the dialogues live in the 30 talk
     containers DATA/00.TLK … 29.TLK.  A container has the layout of a PAK
     and is read by the same parser, tools/pak_parse.py, which is the port
     of the upstream loader ResLoaderPak::load: the uint32 that follows a
     name is the END of the member, and the member starts where the member
     before it ended.  Two records with one name: the last one wins, the
     way the upstream archive keeps it.  The name of a member carries the
     number of the talk file ("019A0.00"), and that is what the game asks
     for, so the name is kept whole:
         voice/tlk/<NN>/<name>.wav

  3. manifest  - the rows of the new content are appended to the manifest,
     and the paths of the English voice are moved under their language.

The decoding of the Creative Voice Files is the one of prepare_audio.py
(the rules of the oracle, scummvm-2026.4.0/audio/decoders/voc.cpp): it is
called, not reimplemented.  The PAKs are read with the parser of the
repository, tools/pak_parse.py.

Usage:
  python3 tools/audio/extract_voice.py --manifest tools/audio/manifest.tsv \\
      --wav-root game/audio/wav [--iso game/_iso/DATA] [--dry-run]
"""

import argparse
import csv
import os
import shutil
import struct
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(REPO, "tools"))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import pak_parse                       # noqa: E402
import prepare_audio as pa             # noqa: E402

TARGET_RATE = pa.TARGET_RATE
LANGS = ("eng", "fre", "ger")
LANG_PAKS = ("INTROVOC.PAK", "FINALE2.PAK")
TALK_FILES = 30


# --------------------------------------------------------------------------
# the talk containers
# --------------------------------------------------------------------------

def talk_members(path):
    """The members of a talk container: (name, offset, length, bytes).

    The container has the layout of a PAK and the upstream engine reads it
    with ResLoaderPak::load, so the parser of the repository is the one to
    use (tools/pak_parse.py is the port of that function).  Two rules of
    the upstream matter here:

      * the uint32 that follows a name is the END of the member, and the
        member starts where the member before it ended;
      * two records with one name: the LAST one wins, the way the upstream
        archive keeps it (_files[name] = entry).

    The members are returned in the order of the records of the container.
    """
    data = open(path, "rb").read()
    records = pak_parse.parse_pak_bytes(data)

    # The upstream archive keeps the last record of a name.
    winners = {}
    for record in records:
        winners[record["name"]] = record

    out = []
    for name, record in winners.items():
        offset = record["offset"]
        length = record["size"]
        out.append((name, offset, length, data[offset:offset + length]))
    return out


# --------------------------------------------------------------------------
# the conversion of one Creative Voice File
# --------------------------------------------------------------------------

def convert(blob, wav_path, mode):
    """The WAV of a Creative Voice File.  Returns (rate, samples).

    The mode "full" writes the file, the mode "manifest-only" leaves the
    files of the pack alone and only measures what is already there, and
    the mode "dry-run" writes nothing at all.
    """
    samples, rate = pa.decode_voc(blob)
    if not samples:
        return None

    if mode == "full":
        pcm = pa.resample(samples, rate, TARGET_RATE)
        pa.write_wav(wav_path, pcm)
    return rate, len(samples)


def frames_of(path, samples, rate):
    """The length of the WAV of a sound: of the file, or of the source."""
    if os.path.exists(path):
        frames, duration, wav_rate, wav_channels = pa.wav_info(path)
        return frames, duration, wav_rate

    wav_rate = TARGET_RATE
    frames = samples * TARGET_RATE // rate
    return frames, "%.6f" % (frames * 1000.0 / wav_rate), wav_rate


def note_of(rate, role, reason):
    return ("Creative Voice File, rate %d -> %d, linear resampling, tempo 1:1; "
            "role %s (%s)" % (rate, TARGET_RATE, role, reason))


# --------------------------------------------------------------------------
# the languages
# --------------------------------------------------------------------------

def build_language(lang, iso, wav_root, sfx_table, mode):
    """Convert the voice of one language.  Returns the manifest rows."""
    rows = []
    for pak in LANG_PAKS:
        path = os.path.join(iso, lang.upper(), pak)
        if not os.path.exists(path):
            print("   %s/%s: no such file" % (lang.upper(), pak))
            continue

        container = pak.lower()
        data = open(path, "rb").read()
        seen = {}
        for entry in pak_parse.parse_pak_bytes(data):
            if not entry["name"].upper().endswith(".VOC"):
                continue

            name = entry["name"]
            stem = os.path.splitext(name)[0]
            blob = data[entry["offset"]:entry["offset"] + entry["size"]]
            if stem in seen:
                # the same name twice in one container: the bytes are the
                # same, the file of the pack is written once
                if seen[stem] != pa.sha256_bytes(blob):
                    print("   %s/%s: %s is in the container twice with "
                          "different bytes" % (lang, container, name))
                continue
            seen[stem] = pa.sha256_bytes(blob)

            role = "sfx" if (stem in sfx_table or container == "voc.pak") \
                else "voice"
            rel = "%s/%s/%s/%s.wav" % (role, lang, container, stem)
            out = os.path.join(wav_root, rel)

            done = convert(blob, out, mode)
            if done is None:
                print("   %s: not a Creative Voice File" % rel)
                continue
            rate, samples = done

            digest = "" if mode == "dry-run" else pa.sha256_file(out)
            frames, duration, wav_rate = frames_of(out, samples, rate)

            rows.append(pa.row(container="%s/%s" % (lang, container),
                               member_path="%s/%s/%s" % (lang, container, name),
                               offset=entry["offset"], length=entry["size"],
                               sha256_source=pa.sha256_bytes(blob),
                               source_format="VOC", source_rate=rate,
                               wav_path=rel, sha256_wav=digest,
                               samples=frames, duration_ms=duration,
                               wav_rate=wav_rate, wav_status="DECODED_VOC",
                               note=note_of(rate, role,
                                            "the voice of the %s language"
                                            % lang),
                               role=role, source_layer=lang))
    return rows


# --------------------------------------------------------------------------
# the talk files
# --------------------------------------------------------------------------

def build_talk(iso, wav_root, mode):
    """Convert the spoken lines of the dialogues.  Returns the manifest rows."""
    rows = []
    for number in range(TALK_FILES):
        path = os.path.join(iso, "%02d.TLK" % number)
        if not os.path.exists(path):
            print("   %02d.TLK: no such file" % number)
            continue

        container = "%02d.tlk" % number
        for name, offset, length, blob in talk_members(path):
            rel = "voice/tlk/%02d/%s.wav" % (number, name)
            out = os.path.join(wav_root, rel)

            done = convert(blob, out, mode)
            if done is None:
                # a member that is not a Creative Voice File: there is
                # nothing to decode, and nothing to play
                rows.append(pa.row(container="common/%s" % container,
                                   member_path="common/%s/%s" % (container, name),
                                   offset=offset, length=length,
                                   sha256_source=pa.sha256_bytes(blob),
                                   source_format="CVF",
                                   wav_status="EXCLUDED_EMPTY",
                                   note="the member is not a Creative Voice "
                                        "File: the talk file %02d holds no "
                                        "sound under this name" % number,
                                   role="voice", source_layer="common"))
                continue
            rate, samples = done

            digest = "" if mode == "dry-run" else pa.sha256_file(out)
            frames, duration, wav_rate = frames_of(out, samples, rate)

            rows.append(pa.row(container="common/%s" % container,
                               member_path="common/%s/%s" % (container, name),
                               offset=offset, length=length,
                               sha256_source=pa.sha256_bytes(blob),
                               source_format="CVF", source_rate=rate,
                               wav_path=rel, sha256_wav=digest,
                               samples=frames, duration_ms=duration,
                               wav_rate=wav_rate, wav_status="DECODED_VOC",
                               note=note_of(rate, "voice",
                                            "the talk file %02d of the game: "
                                            "the name of the member carries "
                                            "the number of the talk file"
                                            % number),
                               role="voice", source_layer="common"))
    return rows


# --------------------------------------------------------------------------
# the English voice moves under its language
# --------------------------------------------------------------------------

def move_english(wav_root, mode):
    moves = (("voice/introvoc.pak", "voice/eng/introvoc.pak"),
             ("voice/finale2.pak", "voice/eng/finale2.pak"),
             ("sfx/introvoc.pak", "sfx/eng/introvoc.pak"))
    for src, dst in moves:
        source = os.path.join(wav_root, src)
        if not os.path.isdir(source):
            continue
        if mode != "full":
            print("   %s -> %s (not moved)" % (src, dst))
            continue
        target = os.path.join(wav_root, dst)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        if os.path.isdir(target):
            shutil.rmtree(target)
        shutil.move(source, target)
        print("   %s -> %s" % (src, dst))


def rewrite_paths(manifest_path):
    """The English voice gets the language in its path."""
    with open(manifest_path, encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh, delimiter="\t")
        fieldnames = reader.fieldnames
        rows = list(reader)

    moved = 0
    for row in rows:
        wav_path = (row.get("wav_path") or "").strip()
        # The path of the voice of a language carries the language:
        # voice/<lang>/<container>/<name>.wav.  The paths of the English
        # game were written before the languages were there, and they are
        # moved under their language once.  A path that already carries a
        # language is left alone.
        parts = wav_path.split("/")
        if len(parts) > 1 and parts[1] in ("eng", "fre", "ger"):
            continue
        if wav_path.startswith("voice/"):
            row["wav_path"] = "voice/eng/" + wav_path[len("voice/"):]
            moved += 1
        elif wav_path.startswith("sfx/introvoc.pak/"):
            row["wav_path"] = "sfx/eng/" + wav_path[len("sfx/"):]
            moved += 1
    return fieldnames, rows, moved


def rewrite_talk_rows(manifest_path, talk_rows):
    """Replace the rows of the talk containers in the manifest.

    The rows of the other containers (the PAKs of the languages, the music)
    are left as they are: the rebuild of the talk files touches nothing but
    the talk containers.
    """
    with open(manifest_path, encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh, delimiter="\t")
        fieldnames = reader.fieldnames
        old = list(reader)

    kept = [row for row in old if not row["container"].endswith(".tlk")]
    dropped = len(old) - len(kept)

    with open(manifest_path, "w", encoding="utf-8", newline="\n") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames, delimiter="\t",
                                lineterminator="\n")
        writer.writeheader()
        for row in kept:
            writer.writerow(row)
        for row in talk_rows:
            # prepare_audio.row() hands the values in the order of the
            # columns, the writer of this script wants them by name
            writer.writerow(dict(zip(fieldnames, row)))
    print("   %d rows of the talk containers replaced by %d rows"
          % (dropped, len(talk_rows)))
    return len(kept) + len(talk_rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", default="tools/audio/manifest.tsv")
    parser.add_argument("--wav-root", default="game/audio/wav")
    parser.add_argument("--iso", default=os.path.join(REPO, "game/_iso/DATA"))
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--manifest-only", action="store_true",
                        help="the files of the pack are not written again, "
                             "only the rows of the manifest are built")
    parser.add_argument("--talk-only", action="store_true",
                        help="only the talk files are rebuilt: the rows of the "
                             "talk containers of the manifest are replaced, "
                             "the other rows are left as they are")
    args = parser.parse_args()

    mode = "dry-run" if args.dry_run else \
        ("manifest-only" if args.manifest_only else "full")
    print("the mode: %s" % mode)

    if args.talk_only:
        print("== the spoken lines of the dialogues ==")
        talk = build_talk(args.iso, args.wav_root, mode)
        print("   %d members of the %d talk files" % (len(talk), TALK_FILES))
        if mode == "dry-run":
            print("dry run: the manifest is not written")
            return 0
        total = rewrite_talk_rows(args.manifest, talk)
        print("   the manifest holds %d rows" % total)
        return 0

    sfx_table = pa.load_sfx_table(os.path.join(REPO, "port/data/kyra.dat"))
    print("the table of the game (kLoLIngameSfxFiles): %d names" % len(sfx_table))

    print("== the voice of the English game moves under its language ==")
    move_english(args.wav_root, mode)

    print("== the voice of the three languages ==")
    rows = []
    for lang in LANGS:
        if lang == "eng":
            # the English voice is already in the pack
            print("   eng: the files are in the pack already")
            continue
        rows.extend(build_language(lang, args.iso, args.wav_root,
                                   sfx_table, mode))
        print("   %s: %d rows" % (lang, len(rows)))

    print("== the spoken lines of the dialogues ==")
    talk = build_talk(args.iso, args.wav_root, mode)
    print("   %d members of the %d talk files" % (len(talk), TALK_FILES))
    rows.extend(talk)

    if mode == "dry-run":
        print("dry run: the manifest is not written")
        return 0

    print("== the manifest ==")
    fieldnames, old, moved = rewrite_paths(args.manifest)
    print("   %d rows of the English voice moved under their language" % moved)
    with open(args.manifest, "w", encoding="utf-8", newline="\n") as fh:
        writer = csv.DictWriter(fh, fieldnames=fieldnames, delimiter="\t",
                                lineterminator="\n")
        writer.writeheader()
        for row in old:
            writer.writerow(row)
        for row in rows:
            # prepare_audio.row() hands the values in the order of the
            # columns, the writer of this script wants them by name
            writer.writerow(dict(zip(fieldnames, row)))
    print("   the manifest holds %d rows" % (len(old) + len(rows)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
