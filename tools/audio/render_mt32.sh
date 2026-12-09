#!/bin/sh
# Render the music of the game with MUNT, the software Roland MT-32.
#
# The music of the game was written for the Roland MT-32: the branch .XMI is
# the MT-32 branch of the data of the game, and its MIDI files carry the
# choice of the instrument as a program change whose number is the patch of
# the MT-32 (2 541 program changes, 94 different patches, the drums on the
# channel 10).  MUNT plays the same MIDI files as they are, because the
# numbers of the program changes are the patches of the MT-32 and MUNT is
# the synthesizer of those patches.
#
# The music of the port is the GM branch of the data of the game (the members
# .C55), rendered with fluidsynth and the bank FluidR3 GM: there the
# program changes are the instruments of General MIDI.  MUNT renders the ten
# tracks that the GM branch does not have (the title screen and the last
# nine of the sound effects), and for them the MT-32 branch of the data is
# the only source there is.
#
# The ROM of the synthesizer is not in the tree and cannot be: it is the
# firmware of Roland's hardware.  The renderer identifies the files by their
# SHA-1, so the names do not matter:
#
#   CM-32L / LAPC-I   control 64 536 B  73683d585cd6948cc19547942ca0e14a0319456d
#                     PCM  1 048 576 B  289cc298ad532b702461bfc738009d9ebe8025ea
#   MT-32            control 32 768 B  13f06b38f0d9e0fc050b6503ab777bb938603260
#                     PCM    524 288 B  f6b1eebc4b2d200ec6d3d21d51325d5b48c60252
#
# The usage:
#
#   sh tools/audio/render_mt32.sh <dir with the ROMs> [tool] [midi dir] [out dir] [machine]
#
# The machine is the key of the machine of MUNT (mt32, cm32l, ...): with the
# key `mt32` the tool takes the ROM of the MT-32 v1.07 (the control
# mt32_ctrl_1_07_a.rom and mt32_ctrl_1_07_b.rom and the PCM of the MT-32).
# The default is `any`: the tool takes the first machine whose ROM files are
# in the directory.
#
# The tool (mt32emu-smf2wav of MUNT, LGPL-2.1-or-later) is built out of the
# tree: https://github.com/munt/munt (see PROVENANCE.md).

set -eu

rom_dir=${1:?the directory with the ROM of the MT-32}
tool=${2:-}
midi_dir=${3:-game/audio/midi}
out_dir=${4:-game/audio/wav/music}
machine=${5:-any}

if [ -z "$tool" ]; then
	echo "the renderer of the MT-32 (mt32emu-smf2wav of MUNT) is not given:" >&2
	echo "it is the second argument of the script" >&2
	exit 1
fi
if [ ! -x "$tool" ]; then
	echo "the renderer $tool does not exist" >&2
	exit 1
fi
if [ ! -d "$rom_dir" ]; then
	echo "the directory with the ROMs $rom_dir does not exist" >&2
	exit 1
fi

# without the ROM the tool answers "ROMs not found for machine
# configuration." and writes no WAV, so the directory is checked first
if ! ls "$rom_dir"/* >/dev/null 2>&1; then
	echo "the directory with the ROMs $rom_dir is empty" >&2
	exit 1
fi

# the files of the delivery are SMF of the type 2 (one sequence in the file);
# the reader of the renderer (libsmf) knows only the types 0 and 1 and says
# "SMF file uses format #2, no support for that yet."  The track itself is
# the same, so the header is rewritten before the render.
smf_type1() {
	python3 - "$1" "$2" <<'PYEOF'
import struct, sys
data = bytearray(open(sys.argv[1], "rb").read())
if data[:4] == b"MThd" and struct.unpack(">H", data[8:10])[0] == 2:
    struct.pack_into(">H", data, 8, 1)
open(sys.argv[2], "wb").write(bytes(data))
PYEOF
}

made=0
failed=0
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for midi in "$midi_dir"/*/*.mid; do
	[ -f "$midi" ] || continue
	stem_dir=$(dirname "$midi")
	stem=$(basename "$stem_dir")
	name=$(basename "$midi" .mid)
	out="$out_dir/$stem/$name.wav"
	mkdir -p "$(dirname "$out")"
	smf="$work/$name.mid"
	smf_type1 "$midi" "$smf"
	if "$tool" -m "$rom_dir" -i "$machine" -p 44100 -o "$out" "$smf" >/dev/null 2>&1 \
	   && [ -s "$out" ]; then
		made=$((made + 1))
	else
		failed=$((failed + 1))
		echo "FAILED: $midi"
		rm -f "$out"
	fi
done

echo "render_mt32: $made rendered, $failed failed"
[ "$failed" -eq 0 ]
