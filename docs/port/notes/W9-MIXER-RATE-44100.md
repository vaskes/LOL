# W9-MIXER-RATE — mixer at 44100 Hz (A4)

**Mavis, 02.12.2026.** Operator's decision: "A4 — 44100 of course". This note is the
decision, the fix, and the acceptance. The layer is mine (`host/linux/**`), as was specified
in the defect table.

## What was and what became

The host mixer played at 22050 Hz, while the pack's music is drawn at 44100 Hz: the mixer
read every second sample, and the band above 11 kHz folded down (the 15 kHz tone
sounded like 7.05 kHz).

The fix is one line: the default `mixerRate()` in `host/linux/lol_mixer_linux.cpp`
**22050 → 44100**. `LOL_MIXER_RATE` remains as an environment override
(range 8000…96000).

Why in the mixer and not by re-rendering the pack:

* pack music — 44100 Hz, mixer — 44100 Hz ⇒ 1:1, without interpolation and without
  band loss;
* 1994 voices — 22050 Hz (`source_rate=22050` in the manifest) ⇒ the mixer
  interpolates them (step 0.5, linear interpolation), the pitch is the same;
* durations do not change: the mixer step is `file_rate / mixer_rate`, the sound
  time is the same (measured below);
* we do not touch the pack: 286 music WAVs are in LFS, re-rendering the pack is noise in
  the tree, and the defect is cured in the mixer.

## Instruments (mine, in the tree)

* `host/linux/tests/mixer_tone_probe.cpp` — probe: plays a tone through
  the **real** host mixer and leaves a mixer dump (`--dump-audio`).
  The tone source is set separately from its frequency: `--src-rate` and `--freq`.
* `docs/port/acceptance/check_mixer_rate.py` — spectral peak of the dump (FFT with
  a Hann window, parabolic peak refinement).
* `docs/port/acceptance/check_mixer_rate.sh` — runs three probes (music,
  voice, control) and gives a verdict.
* `docs/port/acceptance/check_mixer_durations.py` — sound timing: envelopes
  of two dumps (20 ms blocks) are matched, a shift and correlation are searched for;
  built-in negative control — an envelope stretched by a factor of two.
* `docs/port/acceptance/check_at_limit.py` — samples at the `int16_t` limit:
  prints their neighbors (whether it is clamping or a discontinuity).

## Measurements (workstation bench, 02.12.2026)

Build: `build/bin/lolcore` from tree `0d0161de` + A4 fix. User
`vaskes`, `XDG_RUNTIME_DIR=/run/user/1000`, the same scenario as in A3 acceptance
(`docs/port/playthrough/level1.txt`, virtual clock).

### Band: music (source 44100 Hz, tone 15 kHz)

| | frequency in the mixer dump | verdict |
||---|---|---|
| default (mixer 44100 Hz) | **15000.1 Hz** | band is intact |
| control: same binary, `LOL_MIXER_RATE=22050` | **7050.0 Hz** | aliasing is visible |

The control is the same binary and the same probe: only the mixer rate differs.
A detector that does not see aliasing cannot say anything about the first
run either.

### Band and pitch: voice (source 22050 Hz, tone 5 kHz)

With a 44100 Hz mixer the tone stays at **5000.1 Hz**: interpolation does not double
the pitch of the voice.

### Sound timing

Two runs of the same scenario: default (44100 Hz) and control
(`LOL_MIXER_RATE=22050`, same binary, same day).

| | 44100 Hz | control 22050 Hz |
||---|---|---|
| dump length | 258.30 s | 259.23 s |
| pauses in sound (≥ 0.3 s) | 47 | 47 |
| first pauses | 4.02 / 8.16 / 10.90 / 18.12 / 24.22 / 29.56 s | 4.06 / 8.18 / 10.90 / 18.14 / 24.24 / 29.62 s |

The envelope correlation of the two dumps is **0.9968**, with a shift of 20 ms (one device
block). Negative control (envelope stretched twofold) — **0.38**:
the device sees the speed change.

Conclusion: changing the mixer frequency does not move game time and does not change the durations
of voice and music.

### Mixer body re-recorded at 44100 Hz (A1, A2, A3)

| item | criterion | measured | verdict |
||---|---|---|---|
| A1 | no zero crossing | **0** crossings out of 8 789 994 samples; at the `int16_t` limit, 18 samples — clamp, not a break | closed (0.4 ms of clipping) |
| A2 | sound volume = game volume | 64 → 2500, 128 → 5000, 256 → 10000 | closed |
| A3 | device does not drop frames and does not close | solo run 199.3 s: device opened **1 time**, 8 underruns recovered in place, 0 failures, 0 blind windows, mixer late 0 times | closed |

Honestly about the 18 samples at the limit: this is the sum of music and voice that did not
fit into `int16_t` (the mixer clips, as upstream does). At 22050 Hz there were 7
out of 1 980 394; at 44100 Hz — 18 out of 8 789 994: music is no longer decimated
and its peaks are not halved, so the sum hits the limit more often. Click
(zero crossing) — **zero**, that is, the subject of defect A1 has not returned.

The neighbors of these samples show that this is a clamp, not a break (smooth rise
and fall): `-14386, -19867, -25550, -31186, -32768 ×5, -29701, -25945,
-20167, -14375`.

## Acceptance boundary

* The measurement is on the mixer dump (what the mixer mixed), not on the device
  recording: on this host the USB output is off, the recording is silent even on
  a test tone (see `docs/port/acceptance/check_audio_playback.sh`).
* The tone was measured at 15 kHz: above half the mixer band at 22050 Hz
  (11.025 kHz) there is nothing to hear by definition, so what is measured is exactly
  what used to be folded down.
* Time advancement was not measured: the game theme did not change.

## What next

A4 is closed. In the defect table the A4 row is «closed (02.12)».
