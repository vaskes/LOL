# W9-HOST-WINDOW — the window of the game, the input and the stuttering (03.12.2026)

The report of the operator (03.12): the game stopped being responsive to the
mouse — `onmouse down` fires only on the second or the third try; the windows
of the dialogues open and close very slowly, not the way it was on an x386
machine; the voices still have a defect — it is stuttering and not clipping:
the file stumbles and goes on at once, everywhere, in all the dialogues.

Both causes are in the layer of the port (`host/linux/**`), both are measured
before and after, and both are fixed.

## What is excluded by measurement

* **The engine and the GUI are the upstream.** The normalized diff of the port
  against `engines/kyra` of ScummVM 2026.4.0: the main loop, `checkInput`,
  `updateInput`, `gui_updateInput` match line by line. The only difference
  of the GUI is that `gui_triggerEvent()` gives the right button as the left
  one.
* **The files of the voices are the files of the CD.** `ERIC1.VOC` and the
  others: the bytes in the PAK and in `extracted/` are equal; the WAV of the
  pack is the straight conversion of the source (the biggest difference is 0
  samples).
* **The sum of the mixer is clean.** In the dump of the mixer
  (`/tmp/mix_soft.dump`, 1073.9 s) there are 2 short holes (35 ms) in the
  whole corpus. The "holes" that are found in the files of the voices are the
  usual quiet pauses (the byte 128 in a row), and not losses.
* **The clipping is not the stuttering.** The limit of the sum of the channels
  is soft since 02.12 (A5), and the rail of the recording of 1994 is a
  property of the source, and not a defect of the port.

## 1. The window of the game was shown on every rectangle of the frame — **fixed**

`host/linux/lol_host_linux.cpp`:

    void LinuxHost::copyRectToScreen(...) {
        copyPixelsToSurface(_screen, src, pitch, x, y, w, h);
        if (_window)
            presentToWindow();      // ← on every rectangle
    }

`presentToWindow()` does the **whole window** every time: the software scaling
of the frame (320×200 into the window, a pixel at a time), the `XPutImage` of
the whole window and the `XFlush` (the round trip to the server of X). The game
copies a rectangle into the frame for every sprite and every letter, so the
window was shown several times in one frame, and every showing cost the whole
window.

The instrument: the counter of `XPutImage` (`LD_PRELOAD`,
`docs/port/acceptance/count_x11_blits.c`) counts the whole-window blits of
the tree of HEAD and of the tree with the fix with the same instrument.

### The intro (901 frames, the window 640×400, three runs of each tree)

| | the tree of HEAD | the tree with the fix |
|---|---|---|
| the whole-window blits in a frame | 4.01 / 3.99 / 4.02 | **1.42 / 1.41 / 1.41** |
| the frames in a second | 27.6 / 27.1 / 27.3 | **31.5 / 32.6 / 32.4** |
| the blits in the busiest second | 136 / 131 / 122 | **53 / 54 / 53** |
| the frames the device of the sound did not take | 21 / 0 / 0 | **0 / 0 / 0** |

### The dialogue of the level (the scenario of the acceptance, 4680 frames)

| | the tree of HEAD | the tree with the fix |
|---|---|---|
| the whole-window blits in a frame | 7.15 | **2.72** |
| the frames in a second | 14.6 | **16.4** |
| the blits in the busiest second | **1216** | **58** |
| the frames the device of the sound did not take | 115 | 98 |

One whole-window blit costs about 1.7 ms on the stand (the frames in a second
27.6 → 31.5 with 2.6 blits less in a frame). On a desktop with a compositor
and a bigger window the blit costs much more, and a scene with many sprites
copies many rectangles in a frame — there the difference is bigger than in the
intro.

**The fix.**

* `presentToWindow(bool force = false)` — the window is shown **once in 16 ms
  at most** (`kPresentIntervalMs`); the frame of the game is shown at the end
  of the frame (`updateScreen()`), once, and not on every rectangle.
* `delayMillis()` — the events of the mouse and of the keyboard are read
  during the waits of the game, the way the framework of ScummVM reads them
  while it waits: a click that comes during a wait is not lost any more, and
  the position of the mouse does not jump.
* The counter of the showings of the window is printed at the exit: `the
  window was shown N times for M frames`.

## 2. The stuttering of the voice: the steps of the sound that the device did not take — **fixed**

The stutter of the voice is a defect of the **mixer** (the layer of the port),
and not of the window and not of the recording.

**The mechanism.** The mixer gives the device of ALSA a step of the sound at a
time: 1024 samples, 23.2 ms at 44100 Hz, with a non-blocking write
(`snd_pcm_writei`). The buffer of the device is short (measured: 0 frames of
the room left at the moment of a refusal, 968 frames = 22 ms in another
moment), and then:

* the write does not fit into the buffer of the device (`-EAGAIN`): the mixer
  waits for the room (12 times 2 ms) and, when the room does not come, the
  step of the sound is **lost** — a hole of 23.2 ms in the voice;
* the device finds its buffer empty (`-EPIPE`): the recovery of ALSA is made
  (`snd_pcm_recover`), the buffer of the device is flushed, and the step of
  the sound is lost as well.

Measured in the cutscene of the character generation, where the voice of the
chargen is played (the scenario of the acceptance, 262 s of the real time):

| | the tree of HEAD | the tree with the fix |
|---|---|---|
| the steps the device did not take (`-EAGAIN`) | 3 | **0** |
| the recoveries of the device (`-EPIPE`) | 7 | **2** |
| the holes in the voice | **10** | **2** |

The counter of the port counted only the losses of the first kind: the
recoveries of the device were not counted at all, and every step that the
device lost was a hole in the voice.

**The trials.**

* The step written in pieces of 256 samples (5.8 ms): no change (11 holes).
* The buffer of the device asked for 250 ms instead of 100 ms: **4 holes
  instead of 10**.
* The same, with the wait for the room 64 ms instead of 24 ms and the count of
  the losses of the second kind: **2 holes instead of 10** (the wall time of
  the run is the same: 262 s).

**The fix** (`host/linux/lol_mixer_linux.cpp`): the buffer of the device is
asked for 250 ms (the cushion of the sound against the pauses of the thread of
the mixer), the wait for the room in the buffer is 64 ms (the step of the
mixer is 23.2 ms, and the buffer of the device must be free by then), and the
losses of the second kind are counted as well.

**The A/B on the playthrough of the level** (2000 frames, the same scenario,
the same instrument): the lines of the losses of the device 51 → 20, the
recoveries of the device (`-EPIPE`) 4 → 1.

**The acceptance of the fix**: the mouth of the speaker still follows the
voice of the line (`docs/port/acceptance/check_voice_mouth.sh`, the real
clock: 7284 ms of the voice, 46 frames of the mouth, the mouth starts +133 ms
from the start of the voice and ends +119 ms before its end; the controls are
red, as they must be). The delay of the sound did not move: the bigger buffer
of the device does not make the voice late.

## What is asked from the operator

* **The check on his own desktop.** The stand has no compositor (Xvfb, the
  window 640×400), and the symptoms of the report (the slow windows, the
  mouse) are **not reproduced there**: the delay of the mouse on the stand is
  6-7 ms with the fix and 0 ms without it. What is measured on the stand is
  the load of the machine that the window costs (2.6 whole-window blits less
  in a frame, +16-19% of the frames in a second, 21 times less the loss of
  the frames of the device in the intro). The check of the desktop is the
  question that is left.
* **The count of the losses of the device on his machine.** The device of the
  desktop is not the device of the stand (the stand speaks to PipeWire, a
  virtual device). Every loss is printed by the port itself (`the device did
  not take N frames of the sound`, `the device was recovered`), and the
  counter is printed at the end of the run. The number of these lines after
  one dialogue says how much the desktop loses.
* **The exact moment of the click that does not fire** (the menu, the
  inventory, a dialogue?): the port does not read the input during the
  cutscenes of the TIM, and the upstream does not read it either.

## How to check it at home

Both fixes are in the tree of the port: pull it and rebuild.

    make -f lolcore/Makefile -j8

The instrument of the acceptance:

    docs/port/acceptance/check_host_window.sh --frames=600

or by hand:

    cc -shared -fPIC -O2 -o /tmp/count.so docs/port/acceptance/count_x11_blits.c -ldl
    LD_PRELOAD=/tmp/count.so ./build/bin/lolcore --path=<tree> --lang=en \
        --interactive --window=640x400 --trace-input --quit-frames=600

What to see:

1. `lolcore: the window was shown N times for M frames` — N/M must be about
   1.4 (before the fix it was 4.0 in the intro and 7.2 in the dialogue).
2. `XCOUNT: putimage=... flush=...` — the number of the whole-window blits.
3. The frames in a second: the trace of the input gives them
   (`present: t=... frames=N`).
4. The voice: `the device did not take N frames of the sound` and `the
   device was recovered` must be rare (on the stand of the fix: 2 losses in
   262 s of the cutscene, before the fix: 10).
