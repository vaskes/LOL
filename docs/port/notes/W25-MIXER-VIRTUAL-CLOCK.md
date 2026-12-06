# W25 — THE MIXER OF THE HOST IS ON THE CLOCK OF THE GAME

**The decision of the operator (the questionnaire of the wave W24, item 5).**
The gate of the runtime of the scripts was red on some waves and green on
others, with the same build and the same scenario: the tempo of the
dialogue of the game was the speed of the machine.  The mixer of the host
was on the wall clock, and the game waits for the voice.  The mixer comes
onto the clock of the game, and the gate of the runtime compares the sound
of the two paths byte for byte.

## WHAT WAS WRONG

The game waits for the voice.  `LoLEngine::snd_updateCharacterSpeech()`
(`lolcore/game/sound/sound_lol.cpp`) returns 2 while the voice is playing,
and the dialogue of the game goes on when it returns something else.  The
voice is over when the mixer says so: `LinuxMixer::isSoundHandleActive()`
answered with the state of the channel, and the state of the channel was
written by the thread of the mixer, which mixed the samples at the pace of
the wall clock.  The tempo of the dialogue was therefore the speed of the
machine: a machine that was busy made the game wait longer in iterations,
and the frames of a run at an iteration were not the frames of the same
iteration on another machine.

The gate of the runtime of the scripts compares the frames of the two paths
of the scripts (the EMC of 1994 and the Lua of the port).  The frames of a
run depend on the tempo of the dialogue, and the tempo depended on the
machine: the gate was red on W16 and W17 and green on W18..W23 with the
same build and the same scenario.

## WHAT THE WAVE DOES

The clock of the mixer is the clock of the host, and the clock of the host
is the clock of the ticks of the game when the run is on the virtual clock
(`--virtual-clock`).

**The model of the sound.**  `isSoundHandleActive()` answers with the clock
of the host and not with the state of the thread of the mixer: the voice is
over after its own length in the ticks of the game.  The game waits for the
voice in the ticks of the game as well (`delay(_tickLength)` in the wait
loop), so the tempo of the dialogue is a function of the iterations of the
game and of nothing else.

**The mixing.**  On the wall clock the mixer paces itself with the wall
clock and writes the samples to the device of the machine: the sound is
heard.  On the virtual clock the frames of the output are the frames of the
clock of the game: the sound of a run is the sound of the timeline of the
game, and two runs of the same scenario are the same sound, byte for byte.
The place of a channel in its samples is the frame of the timeline, and not
the place the thread of the mixer has come to.

**The device.**  On the virtual clock the device is not opened: the sound of
a test run is a file, not a sound.  The wall clock (the interactive mode)
is not touched: the device, the pace and the report of the late steps are
as they were.

**The clock of the host.**  The clock of the game starts with the first
frame the game shows (the waits of the startup are not the waits of the
game).  The base of the clock now moves at that frame instead of the
counter of the ticks going back to zero: the clock of the game does not go
backwards, and the timeline of the sound moves with it
(`LinuxMixer::rebaseClock()`).

**The bound of the dump.**  The game runs faster than the wall clock, and
the timeline of its sound is hours long.  The dump of the sound is a
measurement, and a measurement has a size: the dump holds the first 120
seconds of the timeline of the game (`LOL_MIXER_DUMP_SECONDS`).

## THE GATE OF THE RUNTIME IS A REAL GATE NOW

`docs/port/acceptance/check_script_runtime.py` compared the mixed sound of
the two runs before the wave, but it only *reported* the difference: the
mixer was on the wall clock, and the mixed sound of two runs was never the
same, byte for byte.  The comparison is a criterion now: a difference is a
failure of the gate.

The new instrument `docs/port/acceptance/check_mixer_determinism.py`
runs the same scenario twice and compares the two dumps byte for byte.  It
has a control: the comparison must see a difference of one sample, or the
zeros below mean nothing.

## THE MEASUREMENTS (the build of the wave, `build101`)

The determinism of the mixer (two runs of the scenario of the level 1 with
the click, 20000 iterations):

    the mixed sound of the runs is the same: 10584000 samples at 44100 Hz
    the check of the determinism of the mixer: ok

The gate of the runtime of the scripts (the EMC of 1994 against the Lua of
the port, the same scenario, 85000 iterations):

    the mixed sound of the runs is the same: 10584000 samples
    the events of the sound are the same: 43
    the runs: 600 frames, the iteration: 85000
    the check of the runtime of the scripts: ok

The gate of the pixels of the wave (the new path against the path of 1994,
the seven scenes of the gate):

    scene       iter     frames pixels diff      control   the fade
    title       200      77     64000  0         27327     outside
    chargen   15000     1325   64000  0         31710     outside
    heroinfo  18500     2648   64000  0         33141     outside
    base25000 25100     8744   64000  0         27240     outside
    fade      24780     8628   64000  62726     62569     in the fade 6
    keep      25500     8761   64000  0         27270     outside
    tail      26000     8770   64000  0         26282     outside

    PROBLEMS: 0
    ALL PASSED

The other criteria of the tree are green as well: the cleanliness of the
original (W24), the reads of the DIP (W21), the reads of the filedata
(W22) and the assets of the port (W23).

## THE TEMPO OF THE GAME HAS MOVED

The moments of the game moved with the tempo, and the scenes of the gate
were measured again (they are iterations, and the iteration of a moment is
a moment of the game):

| scene | the iteration before | the frame before | the iteration now | the frame now |
|---|---|---|---|---|
| title | 200 | 28 | 200 | 77 |
| chargen | 15000 | 533 | 15000 | 1325 |
| heroinfo | 18500 | 1029 | 18500 | 2648 |
| base25000 | 25100 | 2013 | 25100 | 8744 |
| fade | 25350 | 2253 | 24780 | 8628 |
| keep | 25500 | 2380 | 25500 | 8761 |
| tail | 25600 | 2382 | 26000 | 8770 |

The game shows more pictures in the same number of iterations: it does not
burn the iterations of the machine while it waits for the voice any more.

## THE FILES

| the file | what is in it |
|---|---|
| `host/linux/lol_mixer_linux.cpp` | the mixer on the clock of the host, the model of the sound, the bound of the dump |
| `host/linux/lol_host_linux.h` | the clock of the game: the base of the ticks, the atomic counter |
| `host/linux/lol_host_linux.cpp` | the base of the clock at the first frame, the rebase of the timeline of the sound |
| `lolcore/host/lol_host.h` | the question "is the clock of the host the clock of the ticks?" in the interface of the host |
| `docs/port/acceptance/check_script_runtime.py` | the mixed sound of the two paths is a criterion, not a report |
| `docs/port/acceptance/check_mixer_determinism.py` | the new instrument: two runs of the same scenario are the same sound |
| `docs/port/acceptance/accept_wave.sh` | the scenes of the gate, measured again on this build |
