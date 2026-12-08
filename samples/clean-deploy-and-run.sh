#!/bin/bash
# A clean deploy of the port of Lands of Lore and the run of the game.
#
# The script builds the port in a fresh clone of the repository, out of the
# data of the game (the CD image of 1994), and runs the game.
#
#   ./samples/clean-deploy-and-run.sh
#
# What it needs on the machine:
#
#   * the data of the game: the tree of the files of the CD image, the
#     default is /opt/lol/game/_iso/DATA (the ISO_DIR variable);
#   * the bank of the instruments of the music: FluidR3 GM, the Debian
#     package fluid-soundfont-gm;
#   * the ROM of the Roland MT-32: the firmware of the synthesizer of 1994
#     is not in the repository and cannot be; the renderer of the ten tracks
#     of that branch stops without it;
#   * the tools of the audio: xmi2mid and mididump of libADLMIDI.
#
# The variables at the top of the script say where everything is taken from.
set -eu
trap 'echo "build.sh: the step failed at line $LINENO" >&2' ERR

LOL_ROOT="${LOL_ROOT:-$HOME/loltest/LOL}"
ISO_DIR="${ISO_DIR:-/opt/lol/game/_iso/DATA}"
TOOLS_DIR="${TOOLS_DIR:-$HOME/lol-tools}"
BANK="${BANK:-/usr/share/sounds/sf2/FluidR3_GM.sf2}"
MT32_ROMS="${MT32_ROMS:-/opt/refs/mt32-roms/versioned}"
MT32_TOOL="${MT32_TOOL:-/opt/refs/mt32-tools/mt32emu-smf2wav}"

# 0. the tools of the audio: xmi2mid and mididump of libADLMIDI (the converter
#    of the Westwood MIDI containers and the reader that counts the notes).
mkdir -p "$TOOLS_DIR"
cp /opt/hermes/sandbox/docker/default/workspace/w7b/libADLMIDI/build/xmi2mid \
   /opt/hermes/sandbox/docker/default/workspace/w7b/libADLMIDI/build/mididump "$TOOLS_DIR/"
# (the same two programs are in /root/lol-tools: sudo cp /root/lol-tools/xmi2mid
#  /root/lol-tools/mididump ~/lol-tools/)

# 1. the tree: the old tree goes away with its .git, the clone comes in its place
rm -rf "$LOL_ROOT"
git clone https://github.com/vaskes/LOL "$LOL_ROOT"
cd "$LOL_ROOT"

# 2. the sound of the game: the voices, the effects and the music, made out of
#    the data of the game (the voices of the English set and the music of the
#    General MIDI branch, the ten tracks of the MT-32 branch, the voices of
#    the three languages and the 4883 spoken lines of the talk files).
#    The pack of the sound comes first: the manifest of the assets lists the
#    tree of the sound, and the pipeline of the assets stops with an error
#    when the tree is not there.
python3 tools/audio/prepare_audio.py \
    --iso "$ISO_DIR" \
    --work /tmp/audio-work \
    --tools "$TOOLS_DIR" \
    --bank "$BANK" \
    --manifest game/audio/manifest.tsv \
    --repo-assets game/audio \
    --mt32-roms "$MT32_ROMS" \
    --mt32-tool "$MT32_TOOL" \
    --mt32-machine mt32

python3 tools/audio/extract_voice.py \
    --iso "$ISO_DIR" \
    --manifest game/audio/manifest.tsv \
    --wav-root game/audio/wav

python3 tools/audio/make_wav_index.py \
    --manifest game/audio/manifest.tsv \
    --wav-root game/audio/wav \
    --out game/audio/wav/index.tsv

# the work tree of the conversion is not needed any more (about 1 GB)
rm -rf /tmp/audio-work

# 3. the graphics: the pack of the PNGs (true colour, the palette is baked
#    into every picture) and the tables of the game
python3 tools/build_port_assets.py --iso-dir "$ISO_DIR"

# 4. the tables of the engine
python3 tools/kyra/make_kyra_json.py --names docs/port/notes/table-names.json \
        --out port/data/static-data-v2.json

# 5. the port
make -f lolcore/Makefile BUILD=build -j8

# 6. the game: the sound and the tempo of 1994 (no --virtual-clock: the flag
#    is the clock of the measurements, and the mixer does not open the device
#    of the sound on it)
./build/bin/lolcore --path=. --lang=en --interactive --window=800x600
