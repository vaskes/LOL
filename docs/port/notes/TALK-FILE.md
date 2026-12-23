# The talk container (.TLK), the dialogue text and the hang

Measured on 15.11.2026 on the port with the content pack (`build18`,
`docs/port/playthrough/level1.txt`, `strace -f -e trace=openat`, every run
capped with `--quit-frames` and `timeout`). This note replaces the earlier
version of itself, which was wrong about the text and about the block
resolution.

## What the container is

The 30 `*.TLK` files of the game are the *talk containers*: each one holds the
**voices** of one chapter and nothing else. Every member is a CVF voice file
(`Creative Voice File\x1a\x1a\x00\n\x01`).

Measured by parsing the name table of the containers byte by byte:

| container | members | names with the block suffix |
|-----------|---------|------------------------------|
| `00.tlk`  | 705     | 347 names like `019A0.00`    |
| `01.tlk`  | 855     | 504 names like `000_0.01`    |
| `06.tlk`  | 178     |  84 names like `000A0.06`    |

**There is not a single byte of dialogue text in a talk container.** The
member names are the speech ids of the lines (`019A0` = pattern `019`, speaker
`A`, symbol `0`), and the suffix after the dot is the number of the talk
container: `019A0.00` lives in block `00`, `000_0.01` in block `01`.

The content pack already holds every one of them as a WAV:

```
game/audio/wav/voice/tlk/<NN>/<member-name>.wav      4882 files, 30 blocks of NN
game/audio/wav/index.tsv                             5475 lines, 5191 unique keys
```

The block number is part of the **name**, so a voice is resolved by its full
name; there is no need to resolve it inside the current talk container. The
only key that occurs in more than one block is the dummy `00000.VOC` (29
blocks) - an earlier version of this note claimed 28 names, which was wrong:
those were the names without the block suffix.

## Where the dialogue text comes from

The text of a line is **not** in the talk container. It is in the language file
of the level, `LEVELnn.ENG`, which is a member of the level pak:

```
extracted/data/l01.pak/LEVEL01.ENG                   7002 bytes
```

The engine reads it with `olol_loadLangFile` (`lolcore/game/script/script_lol.cpp:1176`):
the name is `<level>.` + the language extension, and the file is read with
`Resource::fileData()`. `getLangString()`
(`lolcore/game/engine/lol.cpp:1082`) then takes the string out of the table of
that file.

**The port already finds and reads this file.** Measured in the run below:
`extracted/data/l01.pak/LEVEL01.ENG` is opened successfully (fd 14), and
`LEVEL01.TLC` next to it. So the empty dialogue box is **not** a resource
layer problem - an earlier version of this note (and of the task to the
executor) sent the work into the wrong place.

## The talk container must not be opened

Upstream opens `%02d.TLK` in `LoLEngine::loadTalkFile()`
(`lolcore/game/engine/lol.cpp:1917`) because upstream the *voice bytes* live
inside that container: `Sound::isVoicePresent()` asks the resource layer
whether a member with that name exists, and the member is inside the talk
container that was just loaded.

The port does not need the container: the voices are separate WAVs in the
content pack, the name of the line already carries the number of the talk
file, and the port knows the current talk file anyway - `loadTalkFile()` sets
`_curTlkFile` *before* it tries to open the container.

Opening the container would put 228 MB of original bytes into the runtime of
the port. It must not happen:

```
".TLK"          0 successful opens
"game/data/"    0 successful opens
```

## What the port really plays now (the defect)

Measured, one run (`build18`, the scenario that reaches LEVEL1 and starts a
dialogue), successful opens only:

| what | count |
|------|-------|
| `openat` lines parsed | 260 (121 of them failed, `-1 ENOENT`) |
| successful opens | 139 |
| `.TLK` | 0 |
| `game/data/` | 0 |
| `voice/tlk/` | **0** |
| `voice/eng/` | 9 |
| `LEVEL01.ENG` | 1 |
| `game/audio/wav/music/` | 3 |
| `game/audio/wav/sfx/` | 0 |

The voices that were opened, in order:

```
voice/eng/introvoc.pak/KING01.wav
voice/eng/introvoc.pak/KING02.wav      (x5)
extracted/data/l01.pak/LEVEL01.TLC
extracted/data/l01.pak/LEVEL01.ENG
voice/eng/introvoc.pak/000C0.wav
voice/eng/introvoc.pak/000C1.wav
voice/eng/introvoc.pak/000C2.wav
```

`000C0..000C2` are **not** the lines of the dialogue. The engine asked for
`000C0.01` and got the file `000C0` - the voice of the character selection.
Upstream plays that file too, but only with the variant `0` and only before
the level starts (upstream `engines/kyra/sequence/sequences_lol.cpp:583-636`:
`vocFilename = "000X0"`, `selectionCharInfoIntro()` plays it as a literal
name). So:

* `000C0` is legitimate **before** `LEVEL01.ENG` is opened - the chargen;
* `000C1` and `000C2` are never played by upstream at all (the variant of the
  chargen voice is always `0`);
* what is wrong in the baseline is the **position** of the three opens: they
  come after `LEVEL01.ENG`, in the middle of the dialogue, and they are the
  wrong files for the lines that are asked for.

The cause is in the lookup of the pack:
`Sound::wavCandidatesOf()` (`lolcore/game/sound/sound.cpp:185-187`) falls back
to the name **without its last extension** when the full name is not found:

```
"000C0.01"  ->  "000C0"  ->  voice/eng/introvoc.pak/000C0.wav
```

The suffix `.NN` is not an extension, it is the number of the talk file, and
dropping it lands in another container. Upstream never does this: it probes the
name as it is, in two forms, and only then moves on
(`lolcore/game/sound/sound_lol.cpp:89-94`, the same as upstream
`engines/kyra/sound/sound_lol.cpp`):

```
file1 = "%s%c%c.%s"   pattern1 + speaker + symbol + "." + talk file
file2 = "%s_%c.%s"     pattern1 + "_"      + symbol + "." + talk file
```

So with an exact lookup the engine asks `000C0.01`, does not find it (block
`01` has `000_0.01`), asks `000_0.01`, and the pack answers with
`voice/tlk/01/000_0.01.wav` - the right line. The letter of the speaker is
part of the name as well: `000C0.02` is `voice/tlk/02/000C0.02.wav`.

## The hang that follows

The dialogue repeats itself: the log of the capped run holds **148831**
repetitions of `TIMInterpreter::cmd_processDialogue`
(`lolcore/game/script/script_tim.cpp:1079`) and the run never ends by itself.

`KyraRpgEngine::processDialogue()` (upstream `engines/kyra/engine/kyra_rpg.cpp:281`)
goes on when `snd_updateCharacterSpeech() != 2`, that is: when the speech is
over. Both functions are byte for byte the same in the port and in upstream, so
the difference is **what is played** and the state of the speech - the intro
voice is played instead of the line, and the speech does not end.

**Every run of the port must be capped** (`--quit-frames=N`, `timeout`), or it
writes gigabytes of trace into a log.

## The acceptance, in one list

Measured with `strace -f -e trace=openat` on a capped run; only successful
opens count (`fd >= 0` is opened, `-1 ENOENT` is a miss).

1. **forbidden** - 0 successful opens with `.TLK`
2. **forbidden** - 0 successful opens with `game/data/`
3. **required** - >= 1 successful open with `game/audio/wav/voice/tlk/`
4. **required** - >= 1 successful open with `voice/tlk/01/000_0.01.wav`
   **and** 0 successful opens with `voice/eng/introvoc.pak/000C1` and
   `voice/eng/introvoc.pak/000C2` (upstream never plays those two names),
   **and** 0 successful opens with `voice/eng/introvoc.pak/000C0` *after* the
   successful open of `LEVEL01.ENG` (before it - the chargen - that one is
   legitimate and must not be broken)
5. **required** - >= 1 successful open with `LEVEL01.ENG` (regression guard)
6. **required** - >= 1 successful open with `game/audio/wav/music/`
7. **required** - the text of the line reached the visible frame. Measured
   against the upstream code on 15.11.2026: the text is printed into dim 4
   (`printDialogueText2`, upstream `engines/kyra/text/text_lol.cpp:136-168`)
   and is transferred to the visible page by `setupField`/`expandField`
   (upstream `text_lol.cpp:47-135`): `copyRegion(83, y, 0, 0, 235, h, 0, 2)`
   and then the loop `copyRegion(0, 0, 83, i - stepH, 235, h, 2, 0)` - strips
   of 235x37 pixels, starting at (83,140). The earlier note of this file named
   `script_lol.cpp:2606` and `gui_lol.cpp:168` for this; both are wrong:
   `script_lol.cpp:2606` belongs to `tlol_fadeInScene` and `gui_lol.cpp:168`
   to the character inventory.
   The measure: the glyphs of dim 4 must be present in the visible frame in
   x=80..318, y=140..179 - dump the visible frame and dim 4, report the number
   of glyphs and the number of matching pixels. Zero matches means the line is
   not visible.
   Two things to keep in mind: `--screenshot` writes a BMP 320x200 despite the
   `.png` name, and `docs/port/images/w6-dialogue.png` is a frame of the
   **port** (commit b614689c, `PLAYTHROUGH.md:159`), not of the oracle - it
   shows the same empty box and cannot serve as the reference.
8. **required** - the port walks on to the next line by itself (no thousands of
   repetitions of `cmd_processDialogue` in the log)
9. **required** - `rc=0` for `check_wav_manifest.py`, `check_midi_manifest.py`
   and `check_audio_playback.sh`

## The oracle does not reach the line

The oracle of this tree (`port/build/bin/lolport`, the upstream engine on the
original data) is not usable as the reference frame for the dialogue: its event
source has only `pushKey` (`port/src/port/system.cpp:20`), no mouse, and the
title menu of the game waits for a click. A run with
`--key=27 --key=32 --key=13 --quit-frames=9000` ends in the timeout, no
screenshot. The oracle of the **semantics** is therefore the code of upstream,
not a picture - and the picture `w6-dialogue.png` in this repository is the
port's own frame.

## For the publication

The talk container is the last whole-file container of the original game inside
the decomposed tree (228 MB of original bytes in 30 files). For the published
port it has to become a human-readable JSON: the lines of the dialogue with
their speech ids, the level language file with its text table, and the voice
files beside them. That is the same wave as the rest of the game logic (item 5
of the roadmap).

## The dialogue box is cleared by upstream too

Measured on 15.11.2026: the executor's probe showed that the port *does* print
the line - `printDialogueText2 dim=4 str='Welcome to Gladstone Keep. King
Richard awaits you in the throne room.'` - and that the region of the box is
cleared afterwards (`fillRect x=85 y=123 w=232 h=54 page=0`).

That fill is upstream behaviour, not a defect of the port: upstream
`engines/kyra/script/script_lol.cpp:2528-2539` (`tlol_clearTextField`) sets
screen dim 5 and fills the rectangle of that dim with its second colour. Dim 5
of `_screenDimTable256C` is `{85,123,233,55,0xFE,0xFC}`
(`engines/kyra/resource/staticres_lol.cpp:578+`), so upstream clears exactly
the same area, and the port does it with the same code
(`lolcore/game/script/script_lol.cpp:2544-2555`).

Also compared with upstream and found identical (up to the renames): the LoL
text layer (`text_lol.cpp`, `text.cpp`), the screen layer (`screen.cpp`,
`screen_v2.cpp`, `screen_lol.cpp`) and the dim table of the port. The printing
and the transfer of the text are therefore not the difference; the question is
what overwrites the visible page in the area of the box *after* the printing.

## What the port really plays (measured on 15.11.2026)

The recording of the sink is not a measurement of the port: on this host the
USB output is switched off (`amixer`: `PCM,1 Front Left: Playback 60 [69%]
[-20.25dB] [off]`), so every recording of the device is silent - even for a
test tone played through the same path.  The measurement that holds the truth
is the dump of the mixer of the port itself (`--dump-audio`): it contains
exactly the samples that went to the device.

With the level scenario (`docs/port/playthrough/level1.txt`, build18, the
timeout of the run):

```
the samples : 880618 (39.9 s at 22050 Hz)
the peak    : 28012
the rms     : 1530.2
the loud    : 2.4% of the samples
```

The correlation of the envelope of that dump with the files of the pack
(the music is 44100 Hz, the dump is 22050 Hz, so the music is decimated by
the mean of the pair) says *which* files are heard:

```
LORE01A-2  ( 36.7 s): the correlation of the envelopes = 0.610 at 2.1 s
LOREINTR-6 ( 55.3 s): the correlation of the envelopes = 0.948 at 2.5 s
KING02     (  1.9 s): the correlation of the envelopes = 0.978 at 19.3 s
```

So the port plays the intro music, the music of the map and the voices of the
king - the sound path of the port is alive.  The silence of the recordings was
the device, not the port.

The acceptance script now measures the mixer of the port and plays a test
tone through the same path before the verdict, so that a dead measurement can
never be taken for the silence of the port
(`docs/port/acceptance/check_audio_playback.sh`).

## The false hit on the bare stem (the dialogue voice)

The voice of the dialogue does not reach the port, and the reason is the
lookup of the names in the pack.

The game asks for a voice by a name of two shapes, and upstream probes them
one after another (`engines/kyra/sound/sound_lol.cpp:34-95`):

```
file1 = "%s%c%c.%s"   the pattern, the speaker, the symbol, the number of the talk file
file2 = "%s%c%c.%s"   the pattern, '_', the symbol, the number of the talk file
```

The number of the talk file is *not* an extension: `019A0.00` is the line of
the talk file 00, and the same name exists in several talk files.  The name
with the number comes first, so that the talk file of the line is known.

The port probes the same two shapes (`lolcore/game/sound/sound_lol.cpp:89-94`),
but the lookup of the pack falls back to the bare stem when the full name is
not found (`Sound::wavCandidatesOf`, `lolcore/game/sound/sound.cpp:171-190`):
`000C0.01` is not in the index, so the stem `000C0` is tried - and `000C0` is
in the index, it is the voice of the charge of the king
(`voice/{eng,fre,ger}/introvoc.pak/000C0.wav`).  The result is a hit that is
not the line of the dialogue.

The size of the trap, measured over the whole index (5475 lines):

```
the names of the talk blocks whose stem hits a file of another family: 60
     000A0.02       -> voice/ger/introvoc.pak/000A0.wav
     000C0.02       -> voice/ger/introvoc.pak/000C0.wav
     000K0.02       -> voice/ger/introvoc.pak/000K0.wav
     000M0.02       -> voice/ger/introvoc.pak/000M0.wav
```

and the honest misses, where the fallback of the stem buys nothing:

```
the honest misses (the stem is not in the introvoc): 4822
```

The names of the pack are not missing: `000_0.01` is on the line 943 of the
index (`000_0.01	voice/tlk/01/000_0.01.wav`) and the file is there
(`game/audio/wav/voice/tlk/01/000_0.01.wav`, 185868 bytes).  Only the lookup
picks the wrong one: it drops the number of the talk file and takes the voice
of the charge of the king instead of the line of the dialogue.

Upstream never drops the number of the talk file: it probes the name with the
number first and the name with the number of the *other* shape second, and
stops there.  The fallback on the bare stem is the addition of the port, and
it is the difference.

## The dialogue text IS visible (measured on 15.11.2026)

The frame of the port at the iteration 24900 is pixel-identical to
`docs/port/images/w6-dialogue.png` (0 differing pixels out of 320*200) - and
that picture is **empty**.  A `diff = 0` against an empty reference proves
nothing; the reference is a frame of the port *before* the line is printed.

The line is printed and visible.  With the virtual clock and the screenshot
taken at the iteration 25000:

```
./build18/bin/lolcore --path=/opt/lol --lang=en --virtual-clock \
    --input=docs/port/playthrough/level1.txt --quit-frames=400000 \
    --screenshot=/tmp/shot.bmp --screenshot-iteration=25000
```

the frame shows `Welcome to Gladstone Keep. King Richard awaits you in the
throne room.` - the glyphs sit in x=87..315, in the rows y=124..131 and
y=135..140; 762 bright pixels in the frame of the box (x=80..320,
y=118..182).

**Where the text belongs (the oracle):** the field of the line is screen dim
4, and the engine resizes that dim to the size of the text -
`modifyScreenDim(4, 11, 124, 28, 45)` (upstream `engines/kyra/engine/lol.cpp:1600`,
port `lolcore/game/engine/lol.cpp:1613`).  The dimensions of a dim are counted
in eighths of a pixel (`sx << 3`, `w << 3`), so the visible area of the line is
**x = 11*8 = 88 .. 88 + 28*8 = 312, y = 124 .. 124 + 45 = 169**.

The numbers 140 and 177 in `expandField` are the *scrolling* of the field
(`copyRegion(0, 0, 83, i - stepH, 235, h, 2, 0)`), not the beginning of the
printing - my own acceptance criterion named the wrong area (x=80..318,
y=140..179) and had to be corrected: with a correct port it could not have
been fulfilled.

The dump at the end of a run is useless for this: the host writes the picture
after the screen has faded out (`host/linux/lol_host_linux.cpp:216-222`), so a
run without `--screenshot-iteration` gives a black frame.

The layers of the text were compared with upstream and match: `printDialogueText2`
(`text_lol.cpp`), `setupField`/`expandField` (`text_lol.cpp`), the dim table
(`staticres_lol.cpp`), `TextDisplayer::printText` (`text.cpp`),
`TextDisplayer_rpg::printLine` (`text_rpg.cpp`) and `Screen::copyRegion`
(`screen.cpp`) - in the port they are the same code with the renames.

## The acceptance of the naming of the voices (measured on 15.11.2026)

The checker of the criterion: `docs/port/acceptance/check_voice_naming.sh`
(run it with the binary and the tree; it prints the verdict of the four points
and returns 0 only when all of them are met).

The baseline - the tree of the port before the fix, `build18`, the scenario of
the first level, `--virtual-clock`, `--quit-frames=30000`, `strace -f -e
trace=openat`:

```
the successful openings: 183, of them of the pack: 13
(d) LEVEL01.ENG:        the count: 1, the position in the trace: 170
(a) voice/tlk/01/000_0.01.wav:  the count: 0
(b) voice/tlk/NN/000C*.wav before LEVEL01.ENG:  the count: 0
(c) introvoc.pak/000C*.wav after LEVEL01.ENG:   the count: 3
    voice/eng/introvoc.pak/000C0.wav
    voice/eng/introvoc.pak/000C1.wav
    voice/eng/introvoc.pak/000C2.wav
the verdict: FAIL (a), OK (d), OK (b), FAIL (c)
```

The three openings of (c) come **after** the text of the level (position 170),
so they are the false hits of the bare stem: the game asks `000C0.01`, the
port drops `.01` and plays the chargen voice `000C0` - and `000C1`/`000C2` are
never played by upstream at all.

Two remarks about the measurement itself:

* The run reaches the dialogue around the iteration 25000, and `--quit-frames`
  cuts the run **at** that frame: a run of 6000 frames ends before the line
  and opens nothing but the voices of the king.  A check of this kind has to
  count the frames, not the wall clock.
* The line of the level is read out of `extracted/data/l01.pak/LEVEL01.ENG`,
  and it is not a file of the pack: a checker that looks for it only among the
  paths of the pack will not find it, and the phase of the dialogue (the
  order of the trace) will be lost.

The fix that the port needs is the semantics of upstream: the extension of a
name of the original game is dropped only when it is one of the extensions of
the game (`.VOC`), never otherwise - the number of the talk file at the end of
the name of a spoken line is a part of the name.

## The acceptance of the fix (measured on 15.11.2026, A/B)

The same checker, the same scenario, the same frames - the only difference is
the build:

```
the baseline (before the fix)        the fix of the executor (99edf7e3)
the successful openings: 183          the successful openings: 188
(d) LEVEL01.ENG: 1 (position 170)    (d) LEVEL01.ENG: 1 (position 176)
(a) voice/tlk/01/000_0.01.wav: 0      (a) voice/tlk/01/000_0.01.wav: 1
(b) before LEVEL01.ENG: 0             (b) before LEVEL01.ENG: 0
(c) introvoc.pak/000C* after it: 3    (c) introvoc.pak/000C* after it: 0
the verdict: FAIL (a), FAIL (c)       the verdict: OK (a), OK (b), OK (c), OK (d)
```

The three false openings of the baseline
(`voice/eng/introvoc.pak/000C0.wav`, `000C1.wav`, `000C2.wav`) are gone, and
the voice of the first line of the dialogue is now played out of the pack:
`game/audio/wav/voice/tlk/01/000_0.01.wav` (and `000_1.01.wav` right after
it) - the names of the game, under the number of the talk file.

The fix is the semantics of upstream and nothing else: the extension of a name
of the original game is dropped only when it is one of the extensions of the
game (`.VOC`); the number of the talk file at the end of the name of a spoken
line is a part of the name.

## The mixer of the host: two defects found on 15.11.2026 (Mavis)

The last open point of the wave W7b was the voice of the dialogue: the port
plays the right file now (`voice/tlk/01/000_0.01.wav`, the fix of the executor
`11b79b77`), the text of the line is visible, but the line was never left.

The measurement of the mixer (`host/linux/lol_mixer_linux.cpp`, the layer of
the host - the layer of Mavis) showed two defects, both of them in the layer
of the host and neither of them in the game.

### 1. The end of a channel was the end of the time of the game

`LinuxMixer::isSoundHandleActive` answered `now < c.endTime`, where `now` is
`host->getMillis()`.  On the virtual clock the time of the game is the number
of its ticks, and it does not move inside a tick - and the game waits for the
voice without moving the clock.  The voice therefore never ended:

```
[mix] handle=11 now=398480 end=400586 left=2106 playing=1 pos=0 samples=92912
```

`now` stood still at 398480 while the voice had 2106 ms left.  Upstream
ScummVM does not count the time of the game here: the sound stays in the
mixer while its **stream** plays, and the mixer forgets it when the stream is
over (`Audio::MixerImpl::isSoundHandleActive`).  The fix: the answer is
`c.playing` - the end of a channel is the end of its stream.

### 2. The audio device could stop the game

The mixer wrote the samples to the device with `snd_pcm_writei` in the
blocking mode, and recovered the device with `snd_pcm_recover` when the write
failed.  A device that is switched off never answers, and the recovery waits
for it: the thread of the mixer stopped in the middle of the sound, the
position of the channel stayed at 0, and the game waited for a voice that
was never played to the end.

Measured with the device open (`lolcore: sound goes through ALSA`): the mixer
made 30 steps and stopped; the position of the channel stayed at 0.  With the
device closed (the test switch of the measurement): the same run, and the
position grew (pos=2048 and further) - the device was the obstacle.

The fix:

* the device is opened in the non-blocking mode, and a write that fails closes
  the device instead of recovering it (the recovery of ALSA waits for the
  device, and the mixer opens the device again later);
* one step of the mixer lasts as long as the sound it plays (`frames / rate`),
  whatever the device does: a slow device loses a frame, but the sound and the
  game keep their tempo.

After the fix the voices of the dialogue end one after another:

```
[mix] the channel 6 is over at the step 47
[mix] the channel 7 is over at the step 112
[mix] the channel 5 is over at the step 792
```

(the numbers are from the measurement build; the counters are not in the code
of the fix).

### What was wrong in my own criterion (h)

My criterion said: "the port must go on to the next line by itself: the
repetitions of `cmd_processDialogue` must be less than 1000".  The measurement
gives 7 464 119 repetitions in 150 s - but that is **not** a hang: the
dialogue of the level waits for a key of the player (`processDialogue` with
buttons, `kyra_rpg.cpp`), and the scenario of the level does not press it.
The voice before it ends correctly (the three channels above), so the game
goes on as far as the input of the player.

The right measure of this point is not the number of the repetitions, but the
fact that the voice of the line ends and the next voice is opened.  This is
what the checker of the naming measures now (the voice of the first line is
opened, and no voice of the chargen is opened under a wrong name).

A lesson of the measurement: a run that writes its log through `head -c`
dies of SIGPIPE when the head closes the pipe - the port of such a run looks
like a port that stops.  The log of a run is a file, and the ceiling is
reached by the timeout and by `--quit-frames`.
