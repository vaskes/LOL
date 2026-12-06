# W9-SOUND — the holes of the sound (A3)

The report of the operator (02.12.2026, 00:00 MSK): the speech or the music
stops for three or four seconds at an arbitrary moment and goes on; in the
forest the music stops for ten or fifteen seconds and begins again from the
start of the theme.

This note is the localization of the two holes, the measure of them before
the fix and after it, and the proof that the fix does not touch the music.

The layer: the mixer of the host (`host/linux/**`), this note.

## The oracle

The oracle of the sound of the game is the upstream ScummVM 2026.4.0
(`/opt/lol-check/old/scummvm-2026.4.0/`): the theme of the original game is
played by `MixedSoundDriver::playTrack` -> `_music->playTrack`, and it
repeats until another theme is played (`engines/kyra/sound/sound.cpp`,
`engines/kyra/sound/sound_lol.cpp`).  The audit of the music
(`docs/port/XMI-MUSIC-DATA-AUDIT.md`) says that the data of the themes have
no loop and no branch: the theme is the track, and the original game repeats
the theme without a hole in it.

The instrument: the dump of the mixer (`--dump-audio=PATH`), the log of the
mixer (the events of the device are written into it with the time of the
run), and the level of the dump (the silence runs of the dump are the holes
of the sound of the mixer).

## The two mechanisms

### 1. The device of ALSA is lost, and the mixer is blind for three seconds

The backend of the host wrote the mixed sound to the device of ALSA.  When
the write failed, the device was closed, and it was opened again only after
64 steps of the mixer:

    if (!alsaOpen && !pulseOpen && (++tries % 64) == 1) { ... open ... }

One step of the mixer is 1024 frames at 22050 Hz = 46.4 ms, so the blind
time was up to 64 x 46.4 ms = **2.97 seconds** of silence.  This is the
three-four seconds of the report.

The hole is not in the mixer: the mixer goes on mixing while the device is
closed, and the dump of the mixer is continuous.  The hole is on the device.

### 2. The repeat of the music repeats the file, and the file has a tail of silence

The channel of the music repeated the whole file of the pack.  The file is
one pass of the theme **and the silence of the padding** at its end: 199 of
the 286 files of the music have a tail of more than 0.5 s,

    LOREINTR-38.wav   42.90 s      LORE06A-6.wav   41.19 s
    LORE03B-3.wav     15.06 s      LORE02A-7.wav   11.50 s

The theme of the original game never ends on its own and its repeat has no
hole in it, so the silence of the padding was heard as a stop of the music
for the length of the padding and a beginning again from the start of the
theme.  This is the ten-fifteen seconds of the report.

Measured in the run below: the theme `LOREINTR-6.wav` is 32.83 s of music
and 15.63 s of padding, and the dump of the mixer is silent for those
15.63 s - three times in the run, every 48.46 s (the theme and its
padding).

## The fix

1. **The recovery of ALSA is tried before the device is closed**
   (`AlsaOutput::write`): `snd_pcm_recover` prepares the stream again and
   the sound goes on; the hole is the buffer of the device (100 ms) and not
   the blind time of the mixer.  The recovery is made in silence (the
   recovery waits for the device, and a device that is switched off never
   answers), and the drain of the device is skipped when it is broken.

2. **The device that was lost is opened again at once**
   (`LinuxMixer::mixLoop`): the blind time of 64 steps is gone.  The wait
   grows when the device keeps refusing (1, 2, 4, 8 steps - at most
   0.37 s), so that a device that is gone does not cost the game a step
   every 46 ms.

3. **The repeat of the music is the sound of the theme, not the file**
   (`LinuxMixer::playStream` and `mixLoop`): the silence at the ends of the
   file is the padding of the file (the threshold |s| < 8), and the repeat
   goes over the sound of the theme alone.  The file of the pack is not
   changed: the fix is in the mixer, and it works for the pack as it is.

4. **The instrument** (`mixLoop`): the mixer counts the steps that were
   late, and the events of the device are written into the log with the
   time of the run.

## The measurement

The same run for both builds: the playthrough of the first level
(`docs/port/playthrough/level1.txt`), the virtual clock, the same user
(`vaskes`, the session of the desktop), the dump of the mixer
(`--dump-audio`).  149.7 s of the sound in both runs.

**The device** (the log of the mixer):

    the build before (8d9f49b1)   the device opened 5 times: 4 losses of
                                  the device, 4 blind times of up to 2.97 s
    the build after               the device opened ONCE and never closed:
                                  5 underruns of the device recovered in
                                  place, 0 refusals, 0 blind times

The underruns are not the fault of the port: the mixer was late **0 times**
in the run (the instrument of the fix: the longest delay 0 ms).  They come
from the device itself (the session of the desktop).

**The sound** (the silence runs of the dump of the mixer, >= 0.5 s):

    the build before        1.01 s   1.38 s   0.73 s
                           15.63 s   1.01 s   1.38 s   0.73 s
                           15.63 s   1.01 s   1.38 s   0.73 s
                           15.63 s
    the build after         1.01 s   1.38 s   0.73 s
                           1.01 s   1.38 s   0.73 s
                           1.01 s   1.38 s   0.73 s
                           1.01 s   1.38 s

The three rests of 1.01 s, 1.38 s and 0.73 s are at the same places in both
builds (5.46 s, 13.67 s, 20.76 s): they are the rests of the theme itself,
in the data of the theme, and the original game has them too.  The silences
of **15.63 s** - the padding of the file - are not there any more: the
music repeats the sound of the theme without a hole in it.

## What is left

* **A4** - the rate of the mixer: **closed (02.12)**.  The decision of the
  operator is the mixer at 44100 Hz; the music of the pack goes to the device
  1:1 and the voices of 1994 are interpolated.  Measured: the tone of 15 kHz
  stays 15 kHz (the control at `LOL_MIXER_RATE=22050` folds it to 7,05 kHz),
  and the time of the sound does not move
  (`docs/port/notes/W9-MIXER-RATE-44100.md`).
* The underruns of the device (about every 30 s in the session of the
  desktop) are events of the device: after the fix they cost the buffer of
  the device (100 ms), not three seconds.  A device that is switched off
  still costs its share.
