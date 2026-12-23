# W9-VOICE-CLIPPING — where "speech clips just a tiny bit" comes from (02.12.2026)

Operator report 02.12: "sound is almost perfect, sometimes speech clips just a
tiny bit". There are two sources of clipping, and they are of different kinds.

## 1. The sum of the mixer channels was clipped at the top — **fixed**

Music and voice are summed in the mixer, and their sum does not fit into an
`int16_t` sample. A hard limit clipped the top: **18 samples at the limit** in the
44100 Hz corpus. Now the limit is soft (knee at 6% of the range), the sum does not
reach the limit, and the top is rounded. Instrument: `docs/port/acceptance/check_mixer_sum.py`,
measurement — in `docs/port/notes/W9-MIXER-ACCEPTANCE.md`.

## 2. The 1994 recording itself sits on the rail — **a property of the source, not a port defect**

Measured over the voice pack (`game/audio/wav/voice/eng/**`, 123 files,
15 339 372 samples, 44100 Hz):

| | |
|---|---|
| samples at the limit (`abs(x) >= 32767`) | **2857** (0.019%) |
| runs of three or more samples | 514 |
| longest run | 17 samples (385 µs) |
| files with the highest count | PS_6B (300), PS_9H (223), PS_9F (200) |

**Where this comes from.** The 1994 voices are 8-bit Westwood VOC files (22050 Hz) in
`ENG/INTROVOC.PAK` and `VOC.PAK` on the CD. The decoder `tools/audio/prepare_audio.py`
(`decode_voc`) reads a byte as `(b - 128) << 8` — just as the upstream decoder does
(`audio/decoders/voc.cpp`: `(b << 8) ^ 0x8000`), — and the byte
`0x00` gives exactly −32768, i.e. the scale rail.

In the CD bytes themselves there are runs of zero at the rail. Example (`PS_6B.VOC`, 22050 Hz,
8 bit, bytes around the longest run):

    ... 220, 219, 224, 229, 230, 231, 232, 237, 239, 239, 224, 164, 42,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 66, 116, 153, 206,
        255, 255, 255, 255, 255, 217, 200 ...

The signal goes down into the rail, stays there for nine bytes, and goes up; at the top the
same thing (five bytes of `255`). **The 1994 recording is clipped at the rail** — that is how
it was recorded, and that is how the original game played it on 8-bit sound.

**Why runs in our WAV are always of odd length.** The source is 22050 Hz, the pack
is 44100 Hz, interpolation is linear: a run of k rail bytes gives 2k−1 rail samples
(1, 3, 5, … 17) — this is exactly the observed picture, i.e. the source run is
smeared by resampling, not invented by conversion.

## What was not done and why

The top of the 1994 recordings **is not restored** (declipper): that would be
a change to the game's sound, and the decision on that belongs to the operator. The port plays the
sound that is recorded on the CD, and adds nothing of its own to it.

**Operator's decision (02.12): leave as in the original.** No declipper is
done: the port plays exactly the sound recorded on the CD, and the clipping
of loud syllables from 1994 remains — it is present in the original too. The options that
were proposed (a declipper in the conversion `tools/audio/prepare_audio.py` with
a rebuild of the voice pack, and an on-the-fly declipper in the mixer) were rejected.

**Summary for the operator:** clicks and clipped speech peaks over the music (what
was audible) are gone — the sum limit became soft, and there are now 0 samples at the limit in the corpus. The inherent clipping of loud syllables from 1994 remains
(it is present in the original too) and by the operator's decision stays.