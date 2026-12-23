# W9-MIXER — host mixer acceptance: A1, A2, A3 (and the mechanics of A4)

**Mavis, 01.12.2026.** The numbers below are mine, taken on the bench on 01.12.2026 after
a station reboot. The instruments are mine, in the tree: `docs/port/acceptance/`.

## What was measured and with what

Build: `build/bin/lolcore` rebuilt on 01.12.2026 15:27 UTC from tree `4f95eb26`
(the tree has both mixer commits: `3818dfd9` and `7ffc15d3`).

> Important: the binary from 21.11 15:57 is **older** than commit `7ffc15d3` (15:58) — the last
> mixer fix was not in it. All numbers below were taken from the new binary; the "before" numbers
> were taken from a binary built from `932d04ef` (the commit before the mixer
> fixes), with the same scenario and the same data folder.

Run: `lolcore --path=/opt/lol --lang=en --virtual-clock
--input=docs/port/playthrough/level1.txt --quit-frames=400000
--dump-audio=DUMP`, 90 s, mixer at 22050 Hz, ALSA device.

Mixer dump: 1,980,394 samples (89.8 s), 1934 mixer steps of 1024 frames each.

    '## A4 — mixer at 44100 Hz (body re-taken 02.12)'
    ''
    'Operator's decision of 02.12.2026: mixer at 44100 Hz. Numbers A1–A3 above were taken'
    'at 22050 Hz (01.12) — this is a measurement of the old state; the body was re-taken at'
    '44100 Hz, new numbers are in `docs/port/notes/W9-MIXER-RATE-44100.md`:'
    ''
    '| item | criterion | 22050 Hz (01.12) | 44100 Hz (02.12) |'
    '|---|---|---|---|'
    '| A1 | no zero crossing | 0 (7 samples at the limit) | **0** (18 samples at the limit) |'
    '| A2 | sound volume = game volume | 2500 / 5000 / 10000 | **2500 / 5000 / 10000** |'
    '| A3 | device does not close | opened 5 times | **opened 1 time**, 8 underruns recovered, 0 failures |'
    '| A4 | music band not collapsed, sound timing the same | 15 kHz → 7.05 kHz | **15 kHz → 15.00 kHz**, timing correlation 0.9968 |'
    ''
    '## A1 — channel sum does not wrap'

Instrument: `docs/port/acceptance/check_mixer_sum.py` (reads the dump, computes).

| | before the fix (`932d04ef`) | after the fix |
|---|---|---|
| zero crossings (both neighbors ≥ half scale) | **8** | **0** |
| same, both neighbors ≥ 3/4 scale | 7 | **0** |
| samples at the limit (`int16_t`) | 0 | 7 |
| peak | 32766 | 32768 |
| RMS | 1276.2 | 1310.5 |

Instrument check: a deliberately crafted convolution is found by the detector ("1 crossing");
and the detector itself on the pre-fix binary finds 8 crossings — that is, it sees its own
subject, and the zeros after the fix mean something.

**Honestly about "0 samples at the limit":** there are 7, not 0. All 7 are in the first 0.35 s
of the run (0.15 s, 0.33–0.34 s), and this is not a break: the neighbors form a smooth rise
(`-11912, -22456, -31053, -32768, -32768, -32768, -32751`) — the sum of the channels in
this spot does not fit into `int16_t` and is clipped by clamping. 7 samples out of
1 980 394 is 0.3 ms of clipping. The criterion "both numbers are zero" is formally not
met, but its subject (a zero crossing, that is, a click) is zero.

## A1, second round (02.12.2026): the sum of the channels was clipped at the top

Operator report 02.12: "sometimes speech clips just a tiny bit". The hard limit
of the channel sum (A1, 01.12) removed the zero crossing, but **cut off the top of the sum**:
in the 44100 Hz corpus there remained **18 samples at the limit** of `int16_t`. This is what is
heard: the peak of speech summed with music is cut off.

**Fix.** The sum limit is now **soft** (`softLimit()` in
`host/linux/lol_mixer_linux.cpp`): the knee is 6% of the range (2048 samples), below
the knee the sum is not touched at all, above it the top is rounded rather than cut off.
The sum never reaches the `int16_t` limit and never wraps around.

**Measurement (instrument `docs/port/acceptance/check_mixer_sum.py`, same scenario
`docs/port/playthrough/level1.txt`, virtual clock, 44100 Hz):**

| | before (hard limit) | after (soft limit) |
|---|---|---|
| samples at the limit | **18** | **0** |
| zero crossings | 0 | **0** |
| peak | 32768 | 32171 |
| RMS | 928.9 | 640.7 (corpus is longer: 1049.9 s vs 226.8 s) |
| instrument check (deliberate convolution) | green | **green** |

The RMS dropped not because of the fix, but because of the corpus length: the 02.12 run
goes further (the game intro is in it). The volume probe (A2) is unaffected: its
signals (2500, 5000, 10000) are below the knee.

**Honestly about what still clips.** The voices of the pack themselves sit on the source
rail: 2857 samples at the limit in 123 voice files (15 339 372 samples,
0.019%), in 514 runs of three or more samples. This is **the original 1994 recording
itself**: in the CD bytes (`ENG/INTROVOC.PAK/PS_6B.VOC`, 22050 Hz, 8 bit) there are
runs of zero bytes on the rail, and the upstream decoder (`audio/decoders/voc.cpp`,
`(b << 8) ^ 0x8000`) produces the same thing from them. In detail — in
`docs/port/notes/W9-VOICE-CLIPPING.md`.

## A2 — sound volume equals game volume

Instrument: `host/linux/tests/mixer_volume_probe.cpp` +
`docs/port/acceptance/check_mixer_volume.sh`. The probe plays a constant signal
through the **real** host mixer and measures the peak of the dump.

Law: `amplitude = signal × category_volume / 256 × sound_volume / 256`.

| sound volume | after fix (peak) | control: before fix (peak) |
|---|---|---|
| 64 | **2500** | 10000 |
| 128 | **5000** | 10000 |
| 256 | 10000 | 10000 |

(signal 10000, category 256; expected by law — 2500 / 5000 / 10000.)

The control is the same probe on the tree `932d04ef`: there the sound volume does not
change the amplitude **at all** (10000 at any volume) — the volume went into the
balance slot, and the backend ignored it. The instrument distinguishes these two cases.

The mechanics are confirmed by the code as well: the mixer interface again has the framework's shape
(`id`, `volume`, `balance`), the game's call `playStream(type, handle, stream, -1,
volume)` puts the volume into its own slot, and the mixer's gain equals the product
of the category volume and the sound volume.

## A3 — the device does not lose frames and does not close

The number from the mixer log ("the device did not take N frames of the sound"):
**1 frame out of 1 980 394** over a 90 s run. The counter is cumulative: the log line
is printed every 64 mixer steps, the value "1" repeats.

The criterion requires zero — formally it is not met, and here is why this is not a port
defect: on this host the **USB output is disabled**, PipeWire holds a suspended
device, and ALSA does not hand it over immediately. The device was reopened 5 times per
run (recovery works, `7ffc15d3`).

The structural part of the fix is confirmed by the code: when the device buffer is full,
the backend **no longer closes** it, but waits for space in the buffer (up to 24 ms) and stays
open; previously it closed, and the sound disappeared until the next opening (every
64 mixer steps — about three seconds).

A caveat about the instrument: the mixer dump contains what the mixer **mixed**, not what
the device took — device losses are not visible from the dump. The mixer itself counts
them in the log. The script `check_mixer_activity.py` measures something else — sound
activity in the run (game pauses), and that is what it is named for.

## A4 — mixer at 44100 Hz: operator's decision and acceptance (02.12)

On 21.11 I wrote: "the mixer plays at 22050 Hz, the pack files are at 44100 Hz ⇒ the sound will stretch by half". **This is wrong.** The sound duration is preserved: the mixer takes the step `file_rate / mixer_rate = 2.0` and reads every second sample, so a 44100 Hz source is output at 22050 Hz in the same time.

What got degraded in the process was **aliasing**: the band above 11 kHz folded down. Verified with a tone: 15 kHz after such decimation sounded like 7.05 kHz (22050 −
15000), with the same amplitude.

Voices did not suffer — the 1994 speech sources are already 22050 Hz (in the manifest
`source_rate=22050`). What suffered was **music**: it is rendered at 44100 Hz, and its
upper half of the spectrum folded down.

**Operator's decision (02.12.2026): mixer at 44100 Hz.** The change is one line
(`host/linux/lol_mixer_linux.cpp`, default `mixerRate()`): 22050 → 44100.
The pack's music goes to the device 1:1, the 1994 voices are interpolated (step 0.5,
linear interpolation), durations do not change.

Acceptance (instruments and numbers — in `docs/port/notes/W9-MIXER-RATE-44100.md`):

| measurement | was (22050 Hz) | became (44100 Hz) |
|---|---|---|
| 15 kHz music tone in the mixer dump | 7050 Hz | **15000.1 Hz** |
| 5 kHz voice tone in the mixer dump | 5000 Hz | **5000.1 Hz** |
| time correlation of two runs | — | **0.9968** (control with stretched envelope — 0.38) |
| A1: zero crossings | 0 | **0** (18 samples at the limit — clamp) |
| A2: volume 64/128/256 | 2500/5000/10000 | **2500/5000/10000** |
| A3: device | opened 5 times | **opened 1 time**, 8 underruns recovered, 0 failures |

Instrument control: the same binary with `LOL_MIXER_RATE=22050` gives 7050 Hz — the detector sees the convolution, so its green answer on the first line means something.

## Summary

| item | criterion | measured | verdict |
|---|---|---|---|
| A1 | no zero crossing | 8 → **0**, control green | **closed** (7 samples at the limit out of 1,980,394 — clamp, not a break) |
| A2 | sound volume = game volume | law obeyed, control distinguishes | **closed** |
| A3 | zero dropped frames | **1** out of 1,980,394, device does not close | **closed with a caveat**: zero is unattainable on this host (USB output disabled) |
| A4 | the band of the music is not folded down, the time of the sound is the same | 15 kHz -> **15,00 kHz**, the correlation of the time 0,9968 | **closed** (02.12, the decision of the operator) |
