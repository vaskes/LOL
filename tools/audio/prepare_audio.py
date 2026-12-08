#!/usr/bin/env python3
"""Prepare the modern audio assets of the English set (task W7b, task W7b-M).

The runtime of the port must not decode anything from 1994: every sound of
the game is converted here, offline, into WAV PCM 44100 Hz / 16 bit.

What this script does, in this order:

  1. inventory   - walk the ISO (game/_iso/DATA/**), read the PAK containers
                   with the repository's own parser (tools/pak_parse.py) and
                   list the members of the English set: VOC, WSA, C55, XMI,
                   ADL.
  2. voices      - decode the Creative Voice Files the way the oracle does
                   (scummvm-2026.4.0/audio/decoders/voc.cpp) and resample them
                   to 44100 Hz, keeping the tempo 1:1: the duration of the
                   result is the duration of the source, to within one sample
                   of the resampling.
  3. animations  - the .WSA members of the English set are Westwood shape
                   animations (WSAMovie), not sound: they carry frames and a
                   palette, and no audio payload at all. They are classified
                   here with the header algorithm of the oracle
                   (scummvm-2026.4.0/engines/kyra/graphics/wsamovie.cpp) and
                   they are listed as excluded, with the evidence.
  4. music       - the music comes from the GM branch of the data of the
                   game: the members .C55.  Every member is converted to MIDI
                   with the ready tool of libADLMIDI (xmi2mid), the header of
                   the SMF is rewritten from the type 2 to the type 1 (the
                   renderers read only the types 0 and 1) and every track is
                   rendered to a WAV by the renderer of the parameters (the
                   default is fluidsynth with the bank FluidR3_GM).  The
                   tracks that the GM branch does not have (the title screen
                   and the last nine of the sound effects) are rendered with
                   MUNT, the software Roland MT-32, from the MIDI of the
                   MT-32 branch (the members .XMI).
  5. manifest    - one row per asset of the English set, machine readable
                   (TSV), with the digests, the sizes, the durations, the
                   number of the channels and the name of the renderer.

The unit of the sound is the pair (file, track index): the game plays one
track of a file, not the whole file.  Every track is rendered to its own
WAV, there is no concatenation.

The ADL members are the same music as their same-named sibling (the .C55 of
the GM branch, the .XMI of the MT-32 branch), so their row points at the WAV
of that sibling; the reason is written in its own column.

The renderer and the bank are parameters: the set of the music can be
rendered again with any other renderer and any other bank without a change
in this script.  The bank itself is not a part of the tree.

Everything here is stdlib-only.  The external programs (xmi2mid, fluidsynth,
MUNT) are called, never reimplemented.  See tools/audio/PROVENANCE.md for
the exact pins.

Usage:
  python3 tools/audio/prepare_audio.py --work /workspace/w7b/work \\
      --tools /workspace/w7b/libADLMIDI/build \\
      --bank /usr/share/sounds/sf2/FluidR3_GM.sf2 \\
      --manifest tools/audio/manifest.tsv
"""
import argparse
import hashlib
import json
import os
import shlex
import shutil
import struct
import subprocess
import sys
from array import array

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(REPO, "tools"))
import pak_parse  # noqa: E402  (the repository's own clean-room PAK parser)

ISO = os.path.join(REPO, "game/_iso/DATA")

# The PAKs of the English set. The "eng" layer is DATA/ENG/*.PAK, the common
# layer is DATA/{VOC,GENERAL,MUSIC,STARTUP}.PAK.
ENG_PAKS = ["FINALE1.PAK", "FINALE2.PAK", "GENERAL.PAK", "HISTORY.PAK",
            "INTRO1.PAK", "INTRO2.PAK", "INTRO3.PAK", "INTRO4.PAK",
            "INTRO5.PAK", "INTRO6.PAK", "INTRO7.PAK", "INTRO8.PAK",
            "INTRO9.PAK", "INTROVOC.PAK", "STARTUP.PAK", "DRIVERS.PAK",
            "FINALE.PAK"]
COMMON_PAKS = ["VOC.PAK", "GENERAL.PAK", "MUSIC.PAK", "STARTUP.PAK"]

WANT_EXT = (".VOC", ".WSA", ".C55", ".XMI", ".ADL")

TARGET_RATE = 44100
TARGET_BITS = 16
# The voices are mono (the mixer of the game is a mono one), the music of
# the GM branch is stereo (the renderer spreads the reverb over the two
# channels).  The number of the channels of every WAV is written in the
# column `wav_channels` of the manifest.
TARGET_CHANNELS_VOICE = 1
TARGET_CHANNELS_MUSIC = 2

# The number of distinct members of the English set (measured, see
# /workspace/play/mavis-w7b-corr1.txt and the report of this wave).
EXPECTED_MEMBERS = {"VOC": 341, "WSA": 135, "C55": 21, "XMI": 21, "ADL": 19}

COLUMNS = ["container", "member_path", "offset", "length", "sha256_source",
           "source_format", "source_rate", "wav_path", "sha256_wav",
           "samples", "duration_ms", "wav_rate", "wav_channels", "midi_path",
           "sha256_midi", "midi_format", "ntrks", "track_index",
           "source_member", "sibling_path", "sibling_sha256", "adl_path",
           "adl_sha256", "renderer", "wav_status", "note", "notes", "role",
           "source_layer"]


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


# --------------------------------------------------------------------------
# 1. the inventory of the English set
# --------------------------------------------------------------------------

def inventory(iso=ISO):
    """List the members of the English set, with their bytes and digests."""
    members = []
    for layer, paks, base in (("eng", ENG_PAKS, os.path.join(iso, "ENG")),
                              ("common", COMMON_PAKS, iso)):
        for pak in paks:
            path = os.path.join(base, pak)
            if not os.path.exists(path):
                continue
            data = open(path, "rb").read()
            for entry in pak_parse.parse_pak_bytes(data):
                ext = os.path.splitext(entry["name"])[1].upper()
                if ext not in WANT_EXT:
                    continue
                blob = data[entry["offset"]:entry["offset"] + entry["size"]]
                members.append({
                    "layer": layer,
                    "container": pak.lower(),
                    "member": entry["name"],
                    "member_path": "%s/%s/%s" % (layer, pak.lower(), entry["name"]),
                    "offset": entry["offset"],
                    "length": entry["size"],
                    "ext": ext,
                    "sha256": sha256_bytes(blob),
                    "data": blob,
                })
    return members


# --------------------------------------------------------------------------
# 1b. the table of the game: which names are sound effects
# --------------------------------------------------------------------------

def load_sfx_table(path):
    """The table of in-game sound effects of the game.

    The oracle loads it from the static resource of the engine:
    engines/kyra/resource/staticres_lol.cpp:307 reads the list
    kLoLIngameSfxFiles, and engines/kyra/sound/sound_lol.cpp:184 uses a name
    of that list as the name of a VOC file.  The static resource is the file
    port/data/kyra.dat: a list of names, each of them a NUL terminated
    string, with the count in front of it (staticres.cpp:451).

    The names that are masked with XXXXXXXX have no file in this platform;
    the sentinel EMPTY means "no sound".
    """
    with open(path, "rb") as fh:
        data = fh.read()
    names = set()
    for offset in range(0, len(data) - 8):
        count = struct.unpack_from(">I", data, offset)[0]
        if not 50 <= count <= 600:
            continue
        pos = offset + 4
        list_names = []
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
            list_names.append(name.decode("ascii"))
            pos = end + 1
        if not ok:
            continue
        # the list of the in-game sound effects is the one that names the
        # effects of the game and carries the sentinel EMPTY
        if "EMPTY" in list_names and "1BOLTC" in list_names:
            names = set(list_names)
            break
    return names


# --------------------------------------------------------------------------
# 2. the Creative Voice File decoder (the oracle's rules)
# --------------------------------------------------------------------------

def voc_rate(time_constant):
    """scummvm-2026.4.0/audio/decoders/voc.cpp: getSampleRateFromVOCRate."""
    if time_constant in (0xa5, 0xa6):
        return 11025
    if time_constant in (0xd2, 0xd3):
        return 22050
    return 1000000 // (256 - time_constant)


def decode_voc(data):
    """Decode a Creative Voice File.

    Returns (samples, rate), where the samples are the signed 16 bit ones of
    the oracle: the byte of the file is unsigned, and the middle of its range
    is the middle of the signal, so a byte becomes (b - 128) << 8.

    The blocks are read the way the oracle reads them: a type 1 block carries
    8 bit samples at the rate of its time constant, a type 2 block continues
    them, a type 9 block starts a new sample block with its own rate, a type
    3 block is silence and a type 8 block gives the rate of the block that
    follows. The other block types carry no samples, and the rate of the
    stream is the highest rate of its sample blocks.
    """
    if len(data) < 26 or data[:19] != b"Creative Voice File":
        return None, 0
    data_offset = struct.unpack_from("<H", data, 20)[0]
    if data_offset < 26 or data_offset > len(data):
        return None, 0

    samples = bytearray()
    rate = 0
    last_rate = 0
    extra_rate = 0
    prev_code = 0
    pos = data_offset
    while pos < len(data):
        code = data[pos]
        pos += 1
        if code == 0 or code > 9:
            break
        if pos + 3 > len(data):
            break
        length = data[pos] | (data[pos + 1] << 8) | (data[pos + 2] << 16)
        pos += 3
        if pos + length > len(data):
            break

        if code == 1:
            if length < 2:
                break
            block_rate = voc_rate(data[pos])
            if prev_code == 8:
                # the oracle takes the rate of the block 8 that precedes
                block_rate = extra_rate
            if data[pos + 1] != 0:
                break  # a compressed block: the game ships none
            samples += data[pos + 2:pos + length]
            last_rate = block_rate
            rate = max(rate, block_rate)
        elif code == 2:
            if last_rate == 0:
                pos += length
                continue
            samples += data[pos:pos + length]
        elif code == 3:
            pass  # silence: the oracle plays no samples for it
        elif code == 8:
            if length == 4:
                extra_rate = 256000000 // (65536 - struct.unpack_from("<H", data, pos)[0])
        elif code == 9:
            if length < 12:
                break
            block_rate = struct.unpack_from("<I", data, pos)[0]
            samples += data[pos + 12:pos + length]
            last_rate = block_rate
            rate = max(rate, block_rate)
        prev_code = code
        pos += length

    if not samples:
        return None, rate
    return samples, rate


def resample(samples, src_rate, dst_rate):
    """Resample 8 bit unsigned samples to 16 bit signed at dst_rate.

    The tempo is kept 1:1: the result has the duration of the source, to
    within half a sample of the resampling. The samples are interpolated
    linearly, so the pitch does not move either.
    """
    count = int(round(len(samples) * float(dst_rate) / src_rate))
    out = array("h", bytes(2 * count))
    step = float(src_rate) / dst_rate
    last = len(samples) - 1
    for i in range(count):
        pos = i * step
        left = int(pos)
        frac = pos - left
        a = samples[left] if left <= last else samples[last]
        b = samples[left + 1] if left + 1 <= last else a
        value = a + (b - a) * frac
        out[i] = int(round((value - 128.0) * 256.0))
    return out.tobytes()


def write_wav(path, pcm, rate=TARGET_RATE):
    """Write a RIFF/WAVE file: PCM, 16 bit, mono."""
    data_size = len(pcm)
    header = b"RIFF" + struct.pack("<I", 36 + data_size) + b"WAVE"
    header += b"fmt " + struct.pack("<IHHIIHH", 16, 1, TARGET_CHANNELS_VOICE,
                                    rate,
                                    rate * TARGET_CHANNELS_VOICE * TARGET_BITS // 8,
                                    TARGET_CHANNELS_VOICE * TARGET_BITS // 8,
                                    TARGET_BITS)
    header += b"data" + struct.pack("<I", data_size)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as fh:
        fh.write(header)
        fh.write(pcm)


def wav_info(path):
    """Return (samples, duration_ms, rate, channels) of a WAV file.

    The samples are the frames of the file: the number of the samples of
    one channel.  The channels are the number of the channels of the file
    (the voices are mono, the music of the GM branch is stereo).
    """
    with open(path, "rb") as fh:
        riff = fh.read(12)
        if riff[:4] != b"RIFF" or riff[8:12] != b"WAVE":
            raise ValueError("%s: not a RIFF/WAVE file" % path)
        fmt = None
        data_len = 0
        while True:
            head = fh.read(8)
            if len(head) < 8:
                break
            cid = head[:4]
            size = struct.unpack("<I", head[4:8])[0]
            if cid == b"fmt ":
                body = fh.read(size)
                fmt = struct.unpack_from("<HHIIHH", body, 0)
            elif cid == b"data":
                data_len = size
                break
            else:
                fh.seek(size + (size & 1), os.SEEK_CUR)
    if fmt is None:
        raise ValueError("%s: no fmt chunk" % path)
    frames = data_len // (fmt[1] * fmt[5] // 8)
    return frames, frames * 1000.0 / fmt[2], fmt[2], fmt[1]


# --------------------------------------------------------------------------
# 3b. the helpers of the music: the header of the SMF and the render
# --------------------------------------------------------------------------

def smf_type1(src, dst):
    """Copy an SMF with its header rewritten from the type 2 to the type 1.

    Neither libsmf nor fluidsynth read a file of the type 2: the render of
    such a file is an empty WAV.  The header of the type 2 is the same as
    the header of the type 1, only the byte 8 of the file differs (the
    number of the format: 1 for the type 1, 2 for the type 2).  The file
    of the type 1 keeps the division of the tempo and the tracks of the
    file of the type 2 (the type 2 is the type 1 with the tracks in
    another order).
    """
    with open(src, "rb") as fh:
        data = bytearray(fh.read())
    if len(data) < 14 or data[:4] != b"MThd":
        raise ValueError("%s: not an SMF" % src)
    # the number of the format is a big endian 16 bit number at the bytes
    # 8 and 9 of the file
    if struct.unpack(">H", data[8:10])[0] == 2:
        struct.pack_into(">H", data, 8, 1)
    with open(dst, "wb") as fh:
        fh.write(data)
    return dst


def render_smf(renderer, renderer_args, bank, midi_path, wav_path):
    """Render one MIDI file to a WAV with the renderer of the parameters.

    The arguments of the renderer are a template: {midi} is the MIDI file,
    {wav} is the WAV and {bank} is the bank of the instrument.  The
    renderer does not write over an existing file (it fails with
    "Destination file exists"), so the file is removed before the render.
    """
    if os.path.exists(wav_path):
        os.remove(wav_path)
    os.makedirs(os.path.dirname(wav_path), exist_ok=True)
    args = [part.format(midi=midi_path, wav=wav_path, bank=bank)
            for part in shlex.split(renderer_args)]
    rc, log = run_tool([renderer] + args)
    if rc != 0 or not os.path.exists(wav_path):
        raise RuntimeError("%s failed (%d)\n%s" % (renderer, rc, log))
    return wav_path


# --------------------------------------------------------------------------
# 3. the WSAMovie classifier (the .WSA members are animations)
# --------------------------------------------------------------------------

def classify_wsa(data):
    """Classify a .WSA member the way the oracle opens it.

    scummvm-2026.4.0/engines/kyra/graphics/wsamovie.cpp reads a header of
    frames, size and offsets, then a palette, then the frames themselves.
    There is no audio chunk in that format, and the oracle never opens a .WSA
    member in its sound path.

    Returns a dict with the fields that were read, or None when the member is
    not an animation of that shape.
    """
    if len(data) < 14:
        return None
    frames = struct.unpack_from("<H", data, 0)[0]
    if frames == 0 or frames & 0x8000:
        return None
    size = len(data)
    for variant in ("v2", "v1"):
        pos = 2
        try:
            if variant == "v2":
                x_add, y_add = struct.unpack_from("<hh", data, pos)
                pos += 4
            else:
                x_add = y_add = 0
            width = struct.unpack_from("<H", data, pos)[0]
            pos += 2
            height = struct.unpack_from("<H", data, pos)[0]
            pos += 2
            delta = struct.unpack_from("<H", data, pos)[0]
            pos += 2
            flags = 0
            if variant == "v2":
                flags = struct.unpack_from("<H", data, pos)[0]
                pos += 2
            frame_data_off = struct.unpack_from("<I", data, pos)[0]
            pos += 4
            if frame_data_off == 0:
                frame_data_off = struct.unpack_from("<I", data, pos)[0]
                pos += 4
            if frame_data_off > size:
                continue
            offsets = []
            for _ in range(frames + 2):
                value = struct.unpack_from("<I", data, pos)[0]
                pos += 4
                offsets.append(value - frame_data_off if value else 0)
            palette = 0x300 if (flags & 1) else 0
            data_start = pos + palette
            if data_start > size:
                continue
            if not width or not height:
                continue
            return {"variant": variant, "frames": frames, "width": width,
                    "height": height, "delta_buffer": delta, "flags": flags,
                    "frame_data_bytes": size - data_start,
                    "offsets_monotonic": all(offsets[i] <= offsets[i + 1]
                                             for i in range(len(offsets) - 1))}
        except Exception:
            continue
    return None


# --------------------------------------------------------------------------
# 4. the music: XMI -> MIDI -> WAV, with the ready tools of libADLMIDI
# --------------------------------------------------------------------------

def run_tool(cmd, cwd=None):
    proc = subprocess.run(cmd, cwd=cwd, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT)
    return proc.returncode, proc.stdout.decode("utf-8", "replace")


def read_smf_header(path):
    with open(path, "rb") as fh:
        head = fh.read(14)
    if head[:4] != b"MThd":
        return None, None
    fmt, ntrks = struct.unpack(">HH", head[8:12])
    return fmt, ntrks


def midi_files_of(directory):
    """The MIDI files of a directory, in track order."""
    out = []
    for name in sorted(os.listdir(directory)):
        if not name.lower().endswith(".mid"):
            continue
        index = name[:-4].rsplit("-", 1)[-1]
        try:
            out.append((int(index), os.path.join(directory, name)))
        except ValueError:
            out.append((10 ** 6, os.path.join(directory, name)))
    out.sort(key=lambda item: item[0])
    return out


def wav_peak(path):
    """Return the peak amplitude of a WAV file, 0 for a digital silence."""
    with open(path, "rb") as fh:
        riff = fh.read(12)
        if riff[:4] != b"RIFF" or riff[8:12] != b"WAVE":
            raise ValueError("%s: not a RIFF/WAVE file" % path)
        data = b""
        while True:
            head = fh.read(8)
            if len(head) < 8:
                break
            cid = head[:4]
            size = struct.unpack("<I", head[4:8])[0]
            if cid == b"data":
                data = fh.read(size)
                break
            fh.seek(size + (size & 1), os.SEEK_CUR)
    samples = array("h")
    samples.frombytes(data[:len(data) & ~1])
    if sys.byteorder == "big":
        samples.byteswap()
    if not samples:
        return 0
    return max(max(samples), -min(samples))


def smf_read_back(path, dumper):
    """Return the (notes, markers) of a Standard MIDI File.

    The file is read back with the ready tool of libADLMIDI, `mididump`
    (the debug song dump of the MIDI sequencer): the text it prints is
    read, so no own parser of the MIDI format is written here.

    A note_on with the velocity 0 is a note_off, and the tool prints it as
    such, so the count is the count of the notes that sound.

    The markers (the meta event `FF 06`) are the labels that the author of
    the music left in the file.  The tool prints their payload as hex
    bytes, after the ':' of the line:

        -CH=00 [FF] FF-Marker -- ; block[14]:  48 4F ... 52 4F 4C 00 00

    The block holds the payload and the two null bytes that the tool
    appends to it, so the trailing nulls are dropped and the rest is the
    text of the label.
    """
    proc = subprocess.run([dumper, path], stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT)
    text = proc.stdout.decode("utf-8", "replace")
    notes = text.count("NoteON")
    markers = []
    for line in text.split("\n"):
        if "FF-Marker" not in line:
            continue
        payload = line.rsplit(":", 1)[1] if ":" in line else ""
        data = bytearray()
        for token in payload.split():
            if len(token) == 2 and all(c in "0123456789abcdefABCDEF"
                                       for c in token):
                data.append(int(token, 16))
        if not data:
            continue
        markers.append(bytes(data).rstrip(b"\x00").decode("latin-1"))
    return notes, markers


def smf_note_count(path, dumper):
    """Return the number of note_on events of a Standard MIDI File.

    The file is read back with the ready tool of libADLMIDI, `mididump`
    (the debug song dump of the MIDI sequencer): the text it prints is
    counted, so no own parser of the MIDI format is written here.

    A note_on with the velocity 0 is a note_off, and the tool prints it as
    such, so the count is the count of the notes that sound.
    """
    return smf_read_back(path, dumper)[0]


# --------------------------------------------------------------------------
# the manifest
# --------------------------------------------------------------------------

def row(**kwargs):
    values = {name: "" for name in COLUMNS}
    values.update(kwargs)
    return [str(values[name]) for name in COLUMNS]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--iso", default=ISO,
                        help="the directory of the data of the game (the tree of "
                             "the CD image: the default is game/_iso/DATA of the "
                             "repository)")
    parser.add_argument("--work", required=True,
                        help="work tree of the conversion")
    parser.add_argument("--tools", required=True,
                        help="directory with xmi2mid and mididump")
    parser.add_argument("--manifest", required=True,
                        help="TSV to write")
    parser.add_argument("--renderer", default="fluidsynth",
                        help="the program that renders a MIDI file into a "
                             "WAV (the default is fluidsynth)")
    parser.add_argument("--renderer-args",
                        default="-ni -F {wav} -r 44100 -g 0.6 {bank} {midi}",
                        help="the arguments of the renderer: a template with "
                             "{midi} (the MIDI file), {wav} (the WAV) and "
                             "{bank} (the bank of the instrument)")
    parser.add_argument("--bank", default="",
                        help="the bank of the instrument of the renderer (the "
                             "default is the bank of the system: the bank is "
                             "not a part of the tree)")
    parser.add_argument("--renderer-name", default="",
                        help="the name of the renderer for the manifest (the "
                             "default is the name of the program)")
    parser.add_argument("--mt32-script", default="",
                        help="the script that renders the music with MUNT "
                             "(the default is tools/audio/render_mt32.sh)")
    parser.add_argument("--mt32-roms", default="",
                        help="the directory of the ROM files of MUNT (the "
                             "MT-32 v1.07)")
    parser.add_argument("--mt32-tool", default="",
                        help="the program of MUNT (mt32emu-smf2wav)")
    parser.add_argument("--mt32-machine", default="mt32",
                        help="the machine of MUNT (mt32, cm32l, ...)")
    parser.add_argument("--excluded", default=None,
                        help="TSV of the excluded members (default: next "
                             "to the manifest)")
    parser.add_argument("--repo-assets", default=None,
                        help="copy of the prepared tree for the runtime "
                             "(default: none)")
    parser.add_argument("--wsa-mode", choices=("exclude",),
                        default="exclude",
                        help="the .WSA members carry no audio: they get no "
                             "WAV at all (a file of silence would look like "
                             "'there is a sound here', corr4 п.1)")
    args = parser.parse_args()

    work = os.path.abspath(args.work)
    wav_root = os.path.join(work, "wav")
    midi_root = os.path.join(work, "midi")
    src_root = os.path.join(work, "src")
    for path in (wav_root, midi_root, src_root):
        os.makedirs(path, exist_ok=True)

    xmi2mid = os.path.join(args.tools, "xmi2mid")
    mididump = os.path.join(args.tools, "mididump")
    for tool in (xmi2mid, mididump):
        if not os.path.exists(tool):
            print("ERROR: %s is missing" % tool)
            return 2

    # The renderer of the GM branch and its bank: both are parameters, so
    # the set of the music can be rendered again with any other renderer
    # and any other bank without a change in this script.  The bank is not
    # a part of the tree.
    renderer = args.renderer
    renderer_args = args.renderer_args
    bank = args.bank
    renderer_name = args.renderer_name or os.path.basename(renderer)
    if not bank:
        for candidate in ("/usr/share/sounds/sf2/FluidR3_GM.sf2",
                          "/usr/share/sounds/sf2/FluidR3_GM.mt3"):
            if os.path.exists(candidate):
                bank = candidate
                break
    if "{bank}" in renderer_args and not bank:
        print("ERROR: the renderer needs a bank: give it with --bank")
        return 2
    if os.path.sep in renderer and not os.path.exists(renderer):
        print("ERROR: the renderer %s is missing" % renderer)
        return 2
    if bank:
        if not os.path.exists(bank):
            print("ERROR: the bank %s is missing" % bank)
            return 2
        print("== the renderer of the GM branch: %s, the bank %s =="
              % (renderer_name, bank))

    # The renderer of the MT-32 branch (the tracks that the GM branch does
    # not have): MUNT, the software Roland MT-32.
    mt32_script = args.mt32_script or os.path.join(
        REPO, "tools", "audio", "render_mt32.sh")
    mt32_roms = args.mt32_roms
    mt32_tool = args.mt32_tool
    mt32_machine = args.mt32_machine
    if mt32_roms and mt32_tool:
        if not os.path.exists(mt32_script):
            print("ERROR: the script %s is missing" % mt32_script)
            return 2
        if not os.path.isdir(mt32_roms):
            print("ERROR: the directory of the ROM files %s is missing"
                  % mt32_roms)
            return 2
        if not os.path.exists(mt32_tool):
            print("ERROR: the program of MUNT %s is missing" % mt32_tool)
            return 2
        print("== the renderer of the MT-32 branch: MUNT, the machine %s =="
              % mt32_machine)
    else:
        mt32_script = mt32_roms = mt32_tool = ""
        print("== the MT-32 branch: no renderer (the tracks that the GM "
              "branch does not have are not rendered) ==")

    print("== 1. the inventory of the English set ==")
    members = inventory(args.iso)
    records = {}
    for member in members:
        records.setdefault(member["ext"], []).append(member)
    # a member is a name in a container: the same name twice in one container
    # is one member (the PAK lists it twice, with the same bytes)
    unique = {}
    duplicates = []
    for member in members:
        key = member["member_path"]
        if key in unique:
            duplicates.append(member)
            continue
        unique[key] = member
    members = list(unique.values())
    by_ext = {}
    for member in members:
        by_ext.setdefault(member["ext"], []).append(member)
    for ext in sorted(by_ext):
        print("   %-5s %3d records, %3d distinct members"
              % (ext, len(records.get(ext, [])), len(by_ext[ext])))
    for ext, want in sorted(EXPECTED_MEMBERS.items()):
        got = len(by_ext.get("." + ext, []))
        print("   expected %-5s %3d  %s" % (ext, want,
                                          "OK" if got == want else "MISMATCH"))
    if duplicates:
        print("   %d repeated member names in one container (same bytes): %s"
              % (len(duplicates),
                 ", ".join(sorted(set(d["member_path"] for d in duplicates)))))

    # the bytes of every member, so the tools can work on real files
    for member in members:
        path = os.path.join(src_root, member["member_path"])
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as fh:
            fh.write(member["data"])

    sfx_table = load_sfx_table(os.path.join(REPO, "port/data/kyra.dat"))
    print("   the table of the game (kLoLIngameSfxFiles): %d names"
          % len(sfx_table))

    rows = []
    excluded = []
    counters = {"voc": 0, "wsa": 0, "c55": 0, "xmi": 0, "adl": 0}

    # -- the voices and the sound effects ---------------------------------
    print("== 2. the Creative Voice Files -> WAV ==")
    tempo_deltas = []
    for member in by_ext.get(".VOC", []):
        samples, rate = decode_voc(member["data"])
        if not samples:
            print("   %s: not a Creative Voice File" % member["member_path"])
            continue
        pcm = resample(samples, rate, TARGET_RATE)
        stem = os.path.splitext(member["member"])[0]
        # The role is not guessed from the layer of the PAK.  Two facts of the
        # game decide it:
        #   * the table of the game kLoLIngameSfxFiles (the static resource
        #     port/data/kyra.dat, loaded by the oracle in
        #     engines/kyra/resource/staticres_lol.cpp:307) names the effects
        #     that snd_playSoundEffect() plays (engines/kyra/sound/
        #     sound_lol.cpp:184);
        #   * the effects live in the container VOC.PAK (the names of the
        #     table that are not in it, the 76 of them, are named by the
        #     levels: l02.pak/LEVEL2.INI names BOARMOVE, BOARATAK, BOARHIT).
        # The rest are the spoken lines of the intro and of the finale.
        role = "sfx" if (stem in sfx_table or member["container"] == "voc.pak") \
            else "voice"
        rel = "%s/%s/%s.wav" % (role, member["container"], stem)
        path = os.path.join(wav_root, rel)
        write_wav(path, pcm)
        frames, duration, wav_rate, wav_channels = wav_info(path)
        # the tempo must be kept 1:1: the duration of the result is the
        # duration of the source, to within one sample of the resampling
        source_ms = len(samples) * 1000.0 / rate
        tempo_deltas.append(abs(duration - source_ms) * TARGET_RATE / 1000.0)
        rows.append(row(container="%s/%s" % (member["layer"], member["container"]),
                         member_path=member["member_path"],
                         offset=member["offset"], length=member["length"],
                         sha256_source=member["sha256"], source_format="VOC",
                         source_rate=rate, wav_path=rel,
                         sha256_wav=sha256_file(path), samples=frames,
                         duration_ms="%.6f" % duration, wav_rate=wav_rate,
                         wav_channels=wav_channels,
                         wav_status="DECODED_VOC",
                         notes="",
                         role=role,
                         source_layer=member["layer"],
                         note="Creative Voice File, rate %d -> 44100, linear "
                              "resampling, tempo 1:1; role %s (the effect "
                              "table of the game kLoLIngameSfxFiles and the "
                              "container voc.pak)" % (rate, role)))
        counters["voc"] += 1
    print("   %d VOC members converted" % counters["voc"])
    if tempo_deltas:
        print("   tempo 1:1: the duration of the result differs from the "
              "source by at most %.3f samples of the resampling"
              % max(tempo_deltas))

    # -- the animations ----------------------------------------------------
    print("== 3. the .WSA members (WSAMovie animations) ==")
    for member in by_ext.get(".WSA", []):
        info = classify_wsa(member["data"])
        if info is None:
            note = "WSA: the header is not the shape of a WSAMovie animation"
            excluded.append((member, note, {}))
            continue
        note = ("WSAMovie animation (%s, %d frames, %dx%d, %d bytes of frame "
                "data), the header of the oracle "
                "scummvm-2026.4.0/engines/kyra/graphics/wsamovie.cpp: no "
                "audio payload, and no WSA audio decoder in scummvm-2026.4.0 "
                "nor in upstream master (the only WSA in the tree is "
                "engines/kyra/graphics/wsamovie.cpp)"
                % (info["variant"], info["frames"], info["width"], info["height"],
                   info["frame_data_bytes"]))
        excluded.append((member, note, info))
        # No WAV for an animation: the port never plays a .WSA, and a file of
        # silence would look like "there is a sound here" (corr4 п.1).
        rows.append(row(container="%s/%s" % (member["layer"], member["container"]),
                         member_path=member["member_path"],
                         offset=member["offset"], length=member["length"],
                         sha256_source=member["sha256"], source_format="WSA",
                         source_rate="", wav_path="", sha256_wav="",
                         samples="", duration_ms="", wav_rate="",
                         wav_status="EXCLUDED_NO_AUDIO", notes="",
                         role="animation", source_layer=member["layer"],
                         note=note))
        counters["wsa"] += 1
    print("   %d WSA members classified as animations" % counters["wsa"])

    # -- the music ----------------------------------------------------------
    # The music comes from the GM branch of the data of the game: the
    # members .C55.  The branch .XMI is the MT-32 branch of the data: it
    # is the source of the tracks that the GM branch does not have (the
    # title screen and the last nine of the sound effects), and those
    # tracks are rendered with MUNT, the software Roland MT-32.
    #
    # The unit of the sound is the pair (file, track index): the game plays
    # one track of the file, not the whole file (the oracle:
    # engines/kyra/sound/sound_lol.cpp:247-270 - loadSoundFile() and then
    # playTrack() with the index inside the file).  So every subsong of
    # every member is rendered to its own WAV, and there is no
    # concatenation of the subsongs.
    print("== 4. the music: the GM branch (.C55) -> MIDI -> WAV, and the "
          "tracks of the MT-32 branch (.XMI) that the GM branch does not "
          "have ==")
    midi_index = {}   # member_path -> [(track_index, midi_path)]
    songs = {}        # member_path -> [subsong]
    tracks_of = {}    # stem -> {track_index: subsong}
    seen_bytes = {}

    def convert_member(member, subdir):
        """Convert one member to MIDI and return its tracks.

        The tracks are the pairs (the index of the track, the path of the
        MIDI file of the scratch tree).  The MIDI files are the ones of the
        converter: the header of the SMF is the type 2 (the type of the
        files of the delivery).
        """
        stem = os.path.splitext(member["member"])[0]
        out_dir = os.path.join(work, subdir, stem)
        if os.path.isdir(out_dir):
            shutil.rmtree(out_dir)
        os.makedirs(out_dir)
        rc, log = run_tool([xmi2mid, os.path.join(src_root, member["member_path"]),
                            "--all", out_dir])
        if rc != 0:
            print("   %s: xmi2mid failed (%d)\n%s"
                  % (member["member_path"], rc, log))
            return None
        return list(midi_files_of(out_dir))

    def deliver_midi(path, stem, index):
        """Copy the MIDI file of the converter into the delivery.

        The name of the file of the delivery is the name of the member and
        the index of the track: <STEM>/<STEM>-<N>.mid.
        """
        dest = os.path.join(midi_root, stem, "%s-%d.mid" % (stem, index))
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copyfile(path, dest)
        return dest

    def read_back(midi_path):
        """Return the notes and the markers of a MIDI file."""
        return smf_read_back(midi_path, mididump)

    def row_of(member, subsong, renderer_label, source_format, note):
        """The row of the manifest of one track of the music."""
        wav_path = os.path.join(wav_root, subsong["wav_rel"])
        midi_abs = os.path.join(midi_root, subsong["midi_rel"])
        return row(container="%s/%s" % (member["layer"], member["container"]),
                   member_path=member["member_path"],
                   offset=member["offset"], length=member["length"],
                   sha256_source=member["sha256"], source_format=source_format,
                   source_rate="", wav_path=subsong["wav_rel"],
                   sha256_wav=sha256_file(wav_path),
                   samples=subsong["frames"],
                   duration_ms="%.6f" % subsong["duration"],
                   wav_rate=subsong["rate"], wav_channels=subsong["channels"],
                   midi_path=subsong["midi_rel"],
                   sha256_midi=sha256_file(midi_abs),
                   midi_format=subsong["fmt"], ntrks=subsong["ntrks"],
                   track_index=subsong["index"],
                   source_member=member["member_path"],
                   renderer=renderer_label, wav_status=subsong["status"],
                   note=note, notes=subsong["notes"], role="music",
                   source_layer=member["layer"])

    # -- the GM branch: every member .C55
    gm_label = ("%s %s" % (renderer_name, os.path.basename(bank))
                if bank else renderer_name)
    for member in by_ext.get(".C55", []):
        stem = os.path.splitext(member["member"])[0]
        duplicate_of = seen_bytes.get(member["sha256"])
        if duplicate_of:
            # the same bytes in another layer: the same music.  The WAVs are
            # delivered once, the rows of this member point at them and the
            # note names the other member.
            note_duplicate = ("the same bytes as %s (sha256 %s): the same "
                              "music, the WAVs are delivered once"
                              % (duplicate_of, member["sha256"][:16]))
            print("   %-32s the same bytes as %s"
                  % (member["member_path"], duplicate_of))
        else:
            seen_bytes[member["sha256"]] = member["member_path"]
            note_duplicate = ""

        if duplicate_of:
            # the same bytes as a member that was rendered already: the WAVs
            # are the same files, the rows of this member point at them.
            subsongs = songs.get(duplicate_of, [])
            songs[member["member_path"]] = subsongs
            print("   %-32s %2d subsongs (the WAVs of %s)"
                  % (member["member_path"], len(subsongs), duplicate_of))
        else:
            tracks = convert_member(member, "c55_build")
            if tracks is None:
                return 1
            midi_index[member["member_path"]] = tracks

            subsongs = []
            for index, path in tracks:
                midi_path = deliver_midi(path, stem, index)
                fmt, ntrks = read_smf_header(midi_path)
                # The header of the SMF is rewritten from the type 2 to the
                # type 1: neither libsmf nor fluidsynth read a file of the
                # type 2, the render of such a file is an empty WAV.
                smf = os.path.join(work, "smf1", stem,
                                   "%s-%d.mid" % (stem, index))
                os.makedirs(os.path.dirname(smf), exist_ok=True)
                smf_type1(midi_path, smf)
                wav_rel = "music/%s/%s-%d.wav" % (stem, stem, index)
                wav_path = os.path.join(wav_root, wav_rel)
                render_smf(renderer, renderer_args, bank, smf, wav_path)
                frames, duration, rate, channels = wav_info(wav_path)
                notes, markers = read_back(midi_path)
                peak = wav_peak(wav_path)
                subsong = {
                    "index": index, "wav_rel": wav_rel,
                    "midi_rel": "%s/%s-%d.mid" % (stem, stem, index),
                    "frames": frames, "duration": duration, "rate": rate,
                    "channels": channels, "notes": notes, "peak": peak,
                    "fmt": fmt, "ntrks": ntrks, "markers": markers,
                    "status": "RENDERED_MIDI" if notes
                              else "RENDERED_MIDI_EMPTY",
                    "source": member["member_path"], "source_format": "C55",
                    "renderer": gm_label,
                }
                subsongs.append(subsong)
                tracks_of.setdefault(stem, {})[index] = subsong
                counters["c55"] += 1
            songs[member["member_path"]] = subsongs

        for subsong in subsongs:
            if subsong["notes"] == 0:
                note = ("xmi2mid (libADLMIDI) -> %s; the subsong has no note "
                        "(the SMF is %d bytes), the render is %d ms of digital "
                        "silence: peak %d"
                        % (renderer_name,
                           os.path.getsize(os.path.join(midi_root,
                                                       subsong["midi_rel"])),
                           subsong["duration"], subsong["peak"]))
            else:
                note = ("xmi2mid (libADLMIDI) -> %s; the unit of the sound is "
                        "(file, track index), the subsong has %d notes, peak %d"
                        % (renderer_name, subsong["notes"], subsong["peak"]))
            if note_duplicate:
                note += "; " + note_duplicate
            if subsong["markers"]:
                note += ("; the MIDI carries the marker FF 06 \"%s\"; it is "
                         "a vestigial authoring label, neither the oracle "
                         "nor the port reads it"
                         % ", ".join(subsong["markers"]))
            rows.append(row_of(member, subsong, gm_label, "C55", note))
        total_ms = sum(item["duration"] for item in subsongs)
        longest = max((item["duration"] for item in subsongs), default=0.0)
        print("   %-32s %2d subsongs, longest %.1f ms, sum %.1f ms, notes %d"
              % (member["member_path"], len(subsongs), longest, total_ms,
                 sum(item["notes"] for item in subsongs)))

    # -- the MT-32 branch: the tracks that the GM branch does not have
    mt32_label = "MUNT %s" % mt32_machine
    mt32_stems = []
    claimed = set()     # (stem, index) of the tracks that are rendered
    for member in by_ext.get(".XMI", []):
        stem = os.path.splitext(member["member"])[0]
        have = tracks_of.get(stem, {})
        # The index of a track of the MT-32 branch is the index of the track
        # of the GM branch: the two branches are the same music (the file of
        # the finale of the GM branch has even more tracks than the file of
        # the MT-32 branch).
        tracks = convert_member(member, "xmi_build")
        if tracks is None:
            return 1
        missing = [(index, path) for index, path in tracks
                   if index not in have and (stem, index) not in claimed]
        if not missing:
            print("   %-32s the GM branch has all its tracks: it is not "
                  "rendered with MUNT" % member["member_path"])
            continue
        for index, _ in missing:
            claimed.add((stem, index))
        mt32_stems.append((member, missing))
        print("   %-32s %d tracks that the GM branch does not have: %s"
              % (member["member_path"], len(missing),
                 ", ".join(str(index) for index, _ in missing)))

    if mt32_stems:
        # The MIDI of the tracks that the GM branch does not have is the
        # source of the render with MUNT: it is staged alone (the script
        # renders every MIDI file of the directory) and it is a part of the
        # delivery.
        stage = os.path.join(work, "mt32_midi")
        if os.path.isdir(stage):
            shutil.rmtree(stage)
        os.makedirs(stage)
        out_dir = os.path.join(work, "mt32_wav")
        if os.path.isdir(out_dir):
            shutil.rmtree(out_dir)
        os.makedirs(out_dir)
        for member, missing in mt32_stems:
            stem = os.path.splitext(member["member"])[0]
            for index, path in missing:
                name = "%s-%d.mid" % (stem, index)
                dest = os.path.join(stage, stem, name)
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                shutil.copyfile(path, dest)
                # the MIDI of the delivery is the file of the renderer
                delivered = os.path.join(midi_root, stem, name)
                os.makedirs(os.path.dirname(delivered), exist_ok=True)
                shutil.copyfile(path, delivered)
        if not mt32_roms:
            print("ERROR: the MT-32 branch has tracks that the GM branch "
                  "does not have, but no renderer for them was given")
            return 1
        rc, log = run_tool(["sh", mt32_script, mt32_roms, mt32_tool, stage,
                            out_dir, mt32_machine])
        print("   %s" % log.strip())
        if rc != 0:
            print("   the render with MUNT failed (%d)" % rc)
            return 1

        for member, missing in mt32_stems:
            stem = os.path.splitext(member["member"])[0]
            subsongs = []
            for index, path in missing:
                midi_rel = "%s/%s-%d.mid" % (stem, stem, index)
                wav_rel = "music/%s/%s-%d.wav" % (stem, stem, index)
                produced = os.path.join(out_dir, stem,
                                        "%s-%d.wav" % (stem, index))
                if not os.path.exists(produced):
                    print("   %s: MUNT rendered nothing" % wav_rel)
                    return 1
                wav_path = os.path.join(wav_root, wav_rel)
                os.makedirs(os.path.dirname(wav_path), exist_ok=True)
                shutil.copyfile(produced, wav_path)
                frames, duration, rate, channels = wav_info(wav_path)
                midi_path = os.path.join(midi_root, midi_rel)
                fmt, ntrks = read_smf_header(midi_path)
                notes, markers = read_back(midi_path)
                peak = wav_peak(wav_path)
                subsong = {
                    "index": index, "wav_rel": wav_rel, "midi_rel": midi_rel,
                    "frames": frames, "duration": duration, "rate": rate,
                    "channels": channels, "notes": notes, "peak": peak,
                    "fmt": fmt, "ntrks": ntrks, "markers": markers,
                    "status": "RENDERED_MIDI" if notes
                              else "RENDERED_MIDI_EMPTY",
                    "source": member["member_path"], "source_format": "XMI",
                    "renderer": mt32_label,
                }
                subsongs.append(subsong)
                tracks_of.setdefault(stem, {})[index] = subsong
                counters["xmi"] += 1
            songs[member["member_path"]] = subsongs
            for subsong in subsongs:
                if subsong["notes"] == 0:
                    note = ("xmi2mid (libADLMIDI) -> MUNT (the machine %s) "
                            "-> the subsong has no note, the render is %d ms "
                            "of digital silence: peak %d"
                            % (mt32_machine, subsong["duration"],
                               subsong["peak"]))
                else:
                    note = ("xmi2mid (libADLMIDI) -> MUNT (the machine %s); "
                            "the GM branch of the data has no such track, so "
                            "the render is the one of the MT-32 branch; the "
                            "subsong has %d notes, peak %d"
                            % (mt32_machine, subsong["notes"],
                               subsong["peak"]))
                if subsong["markers"]:
                    note += ("; the MIDI carries the marker FF 06 \"%s\"; it "
                             "is a vestigial authoring label, neither the "
                             "oracle nor the port reads it"
                             % ", ".join(subsong["markers"]))
                rows.append(row_of(member, subsong, mt32_label, "XMI", note))
            total_ms = sum(item["duration"] for item in subsongs)
            print("   %-32s %2d tracks rendered with MUNT, sum %.1f ms, "
                  "notes %d"
                  % (member["member_path"], len(subsongs), total_ms,
                     sum(item["notes"] for item in subsongs)))

    # -- the ADL members ----------------------------------------------------
    # The ADL member is the same music as its same-named sibling: the .C55
    # of the GM branch, or the .XMI of the MT-32 branch for the tracks that
    # the GM branch does not have.
    print("== 5. the ADL members (covered by their sibling) ==")
    sibling_of = {}
    for ext in (".C55", ".XMI"):
        for member in by_ext.get(ext, []):
            stem = os.path.splitext(member["member"])[0]
            key = (member["layer"], member["container"], stem)
            if ext == ".C55" or key not in sibling_of:
                sibling_of[key] = member
    for member in by_ext.get(".ADL", []):
        stem = os.path.splitext(member["member"])[0]
        sibling = sibling_of.get((member["layer"], member["container"], stem))
        if sibling is None:
            print("   %s: no sibling" % member["member_path"])
            continue
        subsongs = songs.get(sibling["member_path"], [])
        if not subsongs:
            print("   %s: the sibling has no subsongs" % member["member_path"])
            continue
        # The ADL member is the same music as its sibling.  The unit of
        # the sound is (file, track index), so the ADL member has one row per
        # subsong of the sibling, and the row names the subsong.
        for subsong in subsongs:
            wav_path = os.path.join(wav_root, subsong["wav_rel"])
            rows.append(row(container="%s/%s" % (member["layer"], member["container"]),
                             member_path=member["member_path"],
                             offset=member["offset"], length=member["length"],
                             sha256_source=member["sha256"], source_format="ADL",
                             source_rate="", wav_path=subsong["wav_rel"],
                             sha256_wav=sha256_file(wav_path),
                             samples=subsong["frames"],
                             duration_ms="%.6f" % subsong["duration"],
                             wav_rate=subsong["rate"],
                             wav_channels=subsong["channels"],
                             midi_path="", track_index=subsong["index"],
                             sibling_path=sibling["member_path"],
                             sibling_sha256=sibling["sha256"],
                             adl_path=member["member_path"],
                             adl_sha256=member["sha256"],
                             renderer=subsong["renderer"],
                             wav_status="SIBLING_SUBSONG",
                             note="ADL is not readable by the converter "
                                  "of this build (libADLMIDI: unknown or "
                                  "unsupported file format); covered by the "
                                  "same-named sibling %s, which was "
                                  "converted into %d subsongs; this is the "
                                  "subsong %d of them; the track_index of "
                                  "the row is the index of the subsong of "
                                  "the sibling (the ADL has a track table "
                                  "of its own, which is not parsed: no own "
                                  "ADL parser)"
                                  % (sibling["member_path"], len(subsongs),
                                     subsong["index"]),
                             notes=subsong["notes"], role="music",
                             source_layer=member["layer"]))
        counters["adl"] += 1
    print("   %d ADL members covered" % counters["adl"])

    # -- the manifest -------------------------------------------------------
    print("== 6. the manifest ==")
    order = {"VOC": 0, "WSA": 1, "C55": 2, "XMI": 3, "ADL": 4}
    fmt_index = COLUMNS.index("source_format")
    path_index = COLUMNS.index("member_path")
    track_index_col = COLUMNS.index("track_index")
    rows.sort(key=lambda r: (order.get(r[fmt_index], 9), r[path_index],
                              int(r[track_index_col] or 0)))
    os.makedirs(os.path.dirname(os.path.abspath(args.manifest)), exist_ok=True)
    with open(args.manifest, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\t".join(COLUMNS) + "\n")
        for r in rows:
            fh.write("\t".join(r) + "\n")
    print("   %s: %d rows" % (args.manifest, len(rows)))

    excluded_path = args.excluded or os.path.join(
        os.path.dirname(os.path.abspath(args.manifest)), "excluded.tsv")
    with open(excluded_path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\t".join(["container", "member_path", "offset", "length",
                             "sha256_source", "source_format", "reason",
                             "frames", "width", "height", "frame_data_bytes",
                             "notes"])
                 + "\n")
        for member, note, info in sorted(excluded, key=lambda item: item[0]["member_path"]):
            fh.write("\t".join([
                "%s/%s" % (member["layer"], member["container"]),
                member["member_path"], str(member["offset"]), str(member["length"]),
                member["sha256"], member.get("ext", "WSA").lstrip("."), note,
                str(info.get("frames", "")), str(info.get("width", "")),
                str(info.get("height", "")), str(info.get("frame_data_bytes", "")),
                str(info.get("notes", "")),
            ]) + "\n")
    print("   %s: %d rows" % (excluded_path, len(excluded)))

    if args.repo_assets:
        target = os.path.abspath(args.repo_assets)
        # the WAV tree goes as it is
        dst = os.path.join(target, "wav")
        if os.path.isdir(dst):
            shutil.rmtree(dst)
        shutil.copytree(os.path.join(work, "wav"), dst)
        # the MIDI tree: only the .mid files, the WAV sidecars of the
        # renderer stay in the work tree
        dst = os.path.join(target, "midi")
        if os.path.isdir(dst):
            shutil.rmtree(dst)
        for stem in sorted(os.listdir(midi_root)):
            src_dir = os.path.join(midi_root, stem)
            if not os.path.isdir(src_dir):
                continue
            out_dir = os.path.join(dst, stem)
            os.makedirs(out_dir, exist_ok=True)
            for name in sorted(os.listdir(src_dir)):
                if name.lower().endswith(".mid"):
                    shutil.copyfile(os.path.join(src_dir, name),
                                    os.path.join(out_dir, name))
        print("   prepared tree copied to %s" % target)

    summary = {
        "rows": len(rows),
        "counters": counters,
        "members": {ext: len(rows) for ext, rows in by_ext.items()},
        "expected_members": EXPECTED_MEMBERS,
        "manifest_sha256": sha256_file(args.manifest),
        "excluded_sha256": sha256_file(excluded_path),
    }
    with open(os.path.join(work, "prepare_summary.json"), "w") as fh:
        json.dump(summary, fh, indent=1)
    print(json.dumps(summary, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
