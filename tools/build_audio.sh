#!/bin/bash
# The sound of the game: the voices, the effects and the music, made out of the
# data of the game (the voices of the three sets of the language, the music of
# the General MIDI branch, the ten tracks of the MT-32 branch and the 4883
# spoken lines of the talk files).
#
#   tools/build_audio.sh [ROOT]
#
# The tree of the sound is always made from scratch: the old one goes away
# (game/audio) and the new one is built out of the files of the disc.
#
# The renderers are not a part of the kit, the player gives them (the README
# says which ones are needed and where they come from):
#
#   AUDIO_TOOLS  the folder with xmi2mid and mididump (libADLMIDI)
#   SF2_BANK     the bank of the General MIDI (FluidR3_GM.sf2)
#   MT32_ROMS    the folder with the ROM images of the MT-32
#   MT32_TOOL    the renderer of them (mt32emu-smf2wav of MUNT)
#
# The work tree of the conversion is not kept (about 1 GB).
set -u

ROOT=${1:-$(cd "$(dirname "$0")/.." && pwd)}
cd "$ROOT" || exit 1

fail() {
    echo "build_audio.sh: $*" >&2
    exit 1
}

AUDIO_TOOLS=${AUDIO_TOOLS:-}
SF2_BANK=${SF2_BANK:-/usr/share/sounds/sf2/FluidR3_GM.sf2}
MT32_ROMS=${MT32_ROMS:-}
MT32_TOOL=${MT32_TOOL:-}
WORK=${AUDIO_WORK:-/tmp/audio-work}

# The two programs of libADLMIDI are looked up in the folder of the player
# first, then in the path of the shell.  They are used from one folder, so
# that the one that is found is the folder of the tools.
if [ -z "$AUDIO_TOOLS" ]; then
    FOUND=$(command -v xmi2mid 2>/dev/null || true)
    [ -n "$FOUND" ] || fail "xmi2mid is not there: give the folder of the tools of libADLMIDI in AUDIO_TOOLS"
    AUDIO_TOOLS=$(dirname "$FOUND")
fi
[ -x "$AUDIO_TOOLS/xmi2mid" ] || fail "there is no xmi2mid in $AUDIO_TOOLS"
[ -x "$AUDIO_TOOLS/mididump" ] || fail "there is no mididump in $AUDIO_TOOLS"
[ -f "$SF2_BANK" ] || fail "the bank of the General MIDI is not there: give it in SF2_BANK"
[ -d "$MT32_ROMS" ] || fail "the ROM images of the MT-32 are not there: give the folder of them in MT32_ROMS"
[ -x "$MT32_TOOL" ] || fail "the renderer of the MT-32 is not there: give it in MT32_TOOL"

# The new tree of the sound is built aside, and it takes the place of the
# old one when it is whole: a build that fails does not leave the tree of the
# player without its sound.
rm -rf game/audio.build
mkdir -p game/audio.build

python3 tools/audio/prepare_audio.py \
    --work "$WORK" \
    --tools "$AUDIO_TOOLS" \
    --bank "$SF2_BANK" \
    --manifest game/audio.build/manifest.tsv \
    --repo-assets game/audio.build \
    --mt32-roms "$MT32_ROMS" \
    --mt32-tool "$MT32_TOOL" \
    --mt32-machine mt32 || fail "the conversion of the music failed"

python3 tools/audio/extract_voice.py \
    --iso game/_iso/DATA \
    --manifest game/audio.build/manifest.tsv \
    --wav-root game/audio.build/wav || fail "the extraction of the voice failed"

python3 tools/audio/make_wav_index.py \
    --manifest game/audio.build/manifest.tsv \
    --wav-root game/audio.build/wav \
    --out game/audio.build/wav/index.tsv || fail "the index of the sound failed"

rm -rf "$WORK"

# the new tree of the sound takes the place of the old one
rm -rf game/audio
mv game/audio.build game/audio

echo "the tree of the sound: $(du -sh game/audio | cut -f1), $(grep -c '' game/audio/wav/index.tsv) rows of the index"
