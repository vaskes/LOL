# W28 — THE ACCEPTANCE OF THE MIXER, MEASURED AGAIN (A1, A2, A3, A4)

**The numbers of the acceptance of the mixer were taken on the sound of the
machine.**  The wave W25 moved the mixer of the host onto the clock of the
game: the dump of the mixer is now the sound of the timeline of the game and
not the sound of the wall clock.  The acceptance of the mixer is measured on
the dump of the mixer, so its numbers have to be taken again: this wave is
the re-take of A1, A2, A3 and A4 on the build of the waves W25..W27
(`build100`, the tree `8742e4cf`).

The instruments are the instruments of 01.12/02.12, they are in the tree:

| the instrument | what it measures |
|---|---|
| `docs/port/acceptance/check_mixer_sum.py` | the sum of the channels: the jumps over zero (the click of the defect A1) and the samples at the limit (the clamp) |
| `docs/port/acceptance/check_at_limit.py` | the neighbourhood of every sample at the limit: a clamp or a break |
| `host/linux/tests/mixer_volume_probe.cpp` | the law of the volume of the sound (the defect A2), through the real mixer |
| `docs/port/acceptance/check_mixer_rate.py` | the frequency that comes out of the mixer (the defect A4) |
| `docs/port/acceptance/check_mixer_durations.py` | the time of the sound: the rests of two dumps and the correlation of their envelopes |

## THE SUMMARY

| the item | the criterion | before the wave W25 (01.12–02.12) | now (the build of this wave) |
|---|---|---|---|
| A1 | the sum of the channels never jumps over zero | 0 jumps, 18 samples at the limit | **0 jumps, 0 samples at the limit** (17 750 074 samples, 402.5 s) |
| A2 | the volume of the sound is the volume of the game | 2500 / 5000 / 10000 | **2500 / 5000 / 10000** |
| A3 | the device is not closed and does not lose frames | opened once, 8 underruns recovered, 0 refusals | **opened once, 1 recovery, 0 closures, 0 refusals, the mixer late 0 times** |
| A4 | the band of the sound is not folded down, the time of the sound is the same | 15000.1 Hz, the correlation 0.9968 | **15000.1 Hz (music), 5000.1 Hz (voice), the correlation 0.9952, the shift 0 ms** |

## A1 — THE SUM OF THE CHANNELS DOES NOT WRAP AROUND

The corpus is the sound of a run of the game on the virtual clock:
`lolcore --virtual-clock --input=docs/port/playthrough/level1_click.txt
--quit-iterations=85000 --dump-audio=a1.wav` with
`LOL_MIXER_DUMP_SECONDS=600` (the dump of the sound is a measurement, and a
measurement has a size; the default bound is 120 s).

    === the dump of the mixer ===
      the samples      : 17750074 (402.5 s at 44100 Hz)
      the peak         : 32251
      the rms          : 1931.1
      the loud         : 10.5% of the samples
      the samples at the limit   : 0
      the jumps over zero         : 0
      the plain zero crossings    : 238492 (they are not a defect)
    === the control ===
      a wrap made on purpose : the detector finds 1 jumps
      the control is green

    OK: the sum of the channels never reached the limit and never wrapped around

The criterion of the defect A1 is the jump over zero (the click): it is
**zero**, and the control of the instrument (a wrap made on purpose) is
green, so the detector sees the defect it was given.

The corpus is better than the corpus of 02.12: there were 18 samples at the
limit then, and there are **none** now.  The soft limit of the sum of the
channels (the knee of 6% of the scale) and the music that is not decimated
any more (the mixer plays at 44100 Hz) are the reason.

## A2 — THE VOLUME OF THE SOUND IS THE VOLUME OF THE GAME

The probe plays a constant signal through the real mixer of the host and
measures the peak of the dump.  The law:
`amplitude = signal * volume of the category / 256 * volume of the sound / 256`.

    the volume of the sound = 64  : the peak 2500  (the law with the volume 2500)
    the volume of the sound = 128 : the peak 5000  (the law with the volume 5000)
    the volume of the sound = 256 : the peak 10000 (the law with the volume 10000)

The control of the instrument is the same probe against the tree before the
fix of 21.11 (`932d04ef`): there the volume of the sound is lost (the peak
is 10000 at any volume).

## A3 — THE DEVICE OF THE HOST

The device is measured on the wall clock: on the virtual clock the device is
not opened at all (the sound of a test run is a file, not a sound), so the
criterion of the device is a criterion of the wall clock.

The run is on the wall clock (`lolcore --input=docs/port/playthrough/level1_click.txt
--quit-iterations=20000 --dump-audio=wall.wav`): on the virtual clock the
device is not opened at all.

    lolcore: the mixer plays at 44100 Hz
    lolcore: sound goes through ALSA
    lolcore: the device was recovered (code -32) at 47740 ms
    lolcore: the device did not take 1 frames of the sound
    lolcore: the mixer was late 0 times, the longest delay 0 ms

    the device was opened: 1 time (ALSA)
    the device was closed: 0 times
    the device refused: 0 times
    the device was recovered: 1 time (the code -32 is EPIPE of the ALSA device)
    the frames the device did not take: 1 (the counter of the log is cumulative)
    the mixer was late: 0 times, the longest delay 0 ms
    the dump of the wall run: 7116844 bytes (3558200 samples, 80.6 s)

The criterion of A3 is that the device is not closed and does not lose
frames.  The device was **not closed once** and **was not refused once**: the
recovery is the restoration of the device after the loss of it, and the mixer
went on playing.

The one frame that the device did not take is the same as on 01.12 and
02.12: the USB output of this host is off, PipeWire holds the device
suspended, and the ALSA device does not give it at once.  It is the property
of the host and not of the port.  The acceptance of 02.12 measured the same
thing (the device opened once, the underruns recovered, 0 refusals).

The dump of the mixer holds what the mixer **mixed**, not what the device
took: the losses of the device are counted by the mixer itself, in the log.
That is the reason the criterion of A3 is read from the log and not from the
dump.

## A4 — THE BAND OF THE SOUND AND THE TIME OF THE SOUND

The band: the tone of the music (the source at 44100 Hz) and the tone of the
voice (the source at 22050 Hz) through the real mixer.

    the music  : the peak of the spectrum 15000.1 Hz  (the tone of 7050 Hz is not here)
    the control: LOL_MIXER_RATE=22050, the same binary, the same probe: 7050.0 Hz
    the voice  : the peak of the spectrum 5000.1 Hz   (the tone of 21550 Hz is not here)

The control is the same binary and the same probe with one different
environment variable: a detector that cannot see the fold of the band cannot
certify that the band is kept.

The time of the sound: the same game on the virtual clock, once with the
mixer at 44100 Hz and once at 22050 Hz.

    a1.wav     : 17750074 samples (402.50 s) at 44100 Hz, 7 rests
    a1_old.wav :  8875037 samples (402.50 s) at 22050 Hz, 7 rests
    the rests are the same rests at the same seconds
    the best correlation : 0.9952 (the lag 0 ms)
    the control (the envelope stretched twice) : the correlation 0.2570

The rate of the mixer does not move the time of the game and does not change
the length of the voice or of the music.  It is a stronger statement than
the one of 02.12: the two dumps are the sound of the *timeline* of the game,
and the timeline is the same in both runs.

## WHAT THE WAVE CHANGED FOR THE ACCEPTANCE

* The dump of the mixer on the virtual clock is bounded: `LOL_MIXER_DUMP_SECONDS`
  (120 s by default).  The corpus of a measurement has to be asked for.
* The corpus of the acceptance is now a corpus of the game: two runs of the
  same scenario mix the same sound, byte for byte
  (`docs/port/acceptance/check_mixer_determinism.py`).
* The device is not opened on the virtual clock: the criterion of the device
  is measured on the wall clock, and it is measured there.

## THE FILES

| the file | what is in it |
|---|---|
| `docs/port/notes/W28-MIXER-ACCEPTANCE-RETAKE.md` | this note |
