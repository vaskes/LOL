# W9-MIDI-REGENERATION — the music of the tree is regenerated from the CD and committed as ordinary files

Date: 03.12.2026.  The task of the operator: «yes come on let's regenerate the music
from midi and make a commit».

## What was wrong

The tree carried the **pointers of git-lfs** for the MIDI of the music
(`game/audio/midi/**`, 287 files of about 130 bytes each).  The LFS of the
server answers `401` (the endpoint is
`http://192.168.10.6:3000/vaskes/lol.git/info/lfs`, the access is `basic`,
and there is no credential on the machine), so `git lfs fetch` brings
nothing: a clone of `gitea/main` has no MIDI at all.  The port does not
need them at run time (it plays the WAVs of the pack), but the tree was not
self-sufficient: the source of the music was not in it.

## What was done

1. The pipeline of the tree was run against the CD of the tree
   (`game/_iso/DATA`) into a scratch work tree — the same code that made
   the pack, with the same tools:

   ```
   python3 tools/audio/prepare_audio.py \
     --work <work> --tools <the build of libADLMIDI> \
     --manifest <the scratch manifest.tsv> \
     --renderer fluidsynth \
     --renderer-args '-ni -F {wav} -r 44100 -g 0.6 {bank} {midi}' \
     --bank /usr/share/sounds/sf2/FluidR3_GM.sf2 \
     --renderer-name 'fluidsynth 2.4.8 FluidR3_GM.sf2' \
     --mt32-script tools/audio/render_mt32.sh \
     --mt32-roms /opt/refs/mt32-roms/versioned \
     --mt32-tool <mt32emu-smf2wav of MUNT> --mt32-machine mt32 \
     --excluded tools/audio/excluded.tsv
   ```

   The tools of the run: `xmi2mid` and `mididump` of libADLMIDI (the build
   of the lab), `fluidsynth 2.4.8` with the bank `FluidR3_GM.sf2`, and MUNT
   (`mt32emu-smf2wav`) with the ROM of the synthesizer — the set that MUNT
   takes by the SHA-1 of the files of the directory (`mt32_2_07` in the
   versioned directory of the lab, see the section below).

2. Every MIDI of the scratch tree is **byte for byte the file of the
   manifest**: 287 paths, 287 equal, 0 missing, 0 different (the column
   `sha256_midi` of `tools/audio/manifest.tsv`).

3. The music of the pack is rendered **from those MIDI**, and it is byte for
   byte the WAV of the manifest: 287 paths, 287 equal (the column
   `sha256_wav`).  So the music of the tree is reproducible without the CD,
   from the MIDI that are committed.

4. The MIDI are committed as **ordinary files of git**: the rule of
   `.gitattributes` for them is now `*.mid -filter -diff -merge -text`
   instead of `filter=lfs`.  The reason: the LFS of the server answers
   `401`, and the whole set is 324 345 bytes — 287 files, the largest one
   is 30 KB.  The rule of the LFS stays for the `.wav`, the `.pak`, the
   `.tlk` and the `.ISO` (the sound of the pack is 1.9 GB).

5. The instrument of the acceptance is green on the committed state:
   `## Why these ten tracks are rendered with MUNT and not with fluidsynth

The decision of the operator (16.11.2026): the GM branch of the data of the
game (the members `.C55`) is rendered with fluidsynth and the bank FluidR3
GM — it was the “unconditional winner” (the bank FatBoy-v0.786.sf2 is worse
and has no licence).  The MT-32 branch of the data (the members `.XMI`) is
not the source of the music of the port: 123 of its 281 tracks are empty,
and the first render of it (adlmidiplay) was broken — the cacophony of the
timbre and the truncation of the tracks.

But ten tracks **do not exist in the GM branch at all**, and for them the
MT-32 branch is the only source there is: `LOLTITLE-0` (there is no `.C55`
for LOLTITLE — without this track there is no title theme at all) and
`LORESFX-44…52`.  They are rendered with MUNT, the software Roland MT-32.
They are the ten files of the delivery that are not fluidsynth: the set is
287 WAV (277 FluidR3 + 10 MT-32).

The ROM is the firmware of Roland's hardware: it came from the operator (the
archives of MAME and the legacy MT-32 v1.07) and it is **not in the tree**
(the copyright of the owner).  The stereo is the condition of the operator
(the files of MUNT are stereo, the reverb is spread, the correlation of the
channels is 0.92), and the reader of the port takes the mean of the channels.

## The ROM set that reproduces the ten tracks

MUNT takes the ROM by the SHA-1 of the files of the directory and says which
one it took (`Using ROMs for machine …`).  Measured on the track 44 and on
the track 45 of `LORESFX` (against the digests of the manifest):

| the directory | the machine | the ROM set that MUNT took | `LORESFX-44` | `LORESFX-45` |
|---|---|---|---|---|
| `/opt/refs/mt32-roms/versioned` | `mt32` | **mt32_2_07** | **equal to the delivery** | **equal to the delivery** |
| `/opt/refs/mt32-roms/cm32l` | `cm32l` | **cm32l_1_02** | **equal to the delivery** | **equal to the delivery** |
| `/opt/refs/mt32-roms/versioned` | `any`, `cm32l` | cm32ln_1_00 | differs | — |
| `/opt/refs/mt32-roms/mt32` | `mt32` | mt32_1_07 (the merged file, `sha1 b083518f…`) | differs | differs: 834 632 bytes instead of 736 776 |
| `/opt/refs/mt32-roms/mt32-legacy` | `mt32` | mt32_1_07 | differs | — |

The MT-32 v1.07 — both the merged file `mt32_ctrl_1_07.rom` and the pair of
the chips `mt32_ctrl_1_07_a.rom`/`_b.rom` (`sha1 13f06b38…`/`c55e1654…`) —
gives **another render** of the same music: the same length for `LORESFX-44`
(the samples differ from the 165th byte on) and a tail of the reverb 97 856
bytes longer for `LORESFX-45`.  The delivery was made with the **MT-32 v2.07**
(or, byte for byte, with the **CM-32L v1.02**): the difference is the
firmware of the synthesizer, not the source — the MIDI are the same in every
case.

The run that reproduces the delivery byte for byte is the one with the
versioned directory:

```
  --mt32-roms /opt/refs/mt32-roms/versioned --mt32-machine mt32
```

(the first run of this work used `/opt/refs/mt32-roms/mt32`, the merged
v1.07, and nine of the ten tracks came out different — that is how the
difference of the firmware was found).
 97 856 bytes longer).  The MIDI are the same in every case
— the difference is the firmware of the synthesizer, not the source.

## What is not changed

* The WAV of the pack (1.9 GB) stays in the LFS and is not committed here:
  the 286 files of `game/audio/wav/music/**` that differ in the work tree
  are the noise of the LFS.
* The sound is not compressed (the decision of the operator, 03.12.2026): UE
  decompresses any compression back to WAV by itself at the import of the
  asset, so a compressed pack would be unpacked again on the side of the
  engine (`docs/port/DELIVERY-RUNNABLE.md`, §2.3 and §5).
