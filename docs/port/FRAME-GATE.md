# FRAME-GATE — the byte-exact frame of the standalone build

The gate of the port is a frame: the standalone build must show the same
bytes as the oracle at the same `--quit-frames=N`.

Note (card C013, 2026-12-17): the oracle itself now builds for Windows x64
too (`make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win`,
the headless `lolport.exe` runs under `wine64`).

Note (card C020, 2026-12-17): the frame parity of the two oracle builds HOLDS
under wine64. C014 localised the failure (the Windows framebuffer was never
painted: the intro loop was entered with `shouldQuit()` already true) and C020
found the cause and fixed it: the Windows build selected the winmm MIDI device
(the only MT_GM device of its plugin set), the engine took the SoundMidiPC path
and spent the whole `--quit-frames` budget waiting for the title track in
`SoundMidiPC::init()` (`engines/kyra/sound/sound_pc_midi.cpp`, the
`while (isPlaying() && !shouldQuit())` loop presents a frame per iteration)
before the prologue; the shim now names the AdLib emulator as the music device
on every platform (`port/src/port/main.cpp`, `music_driver=adlib`). Measured:
wine N=600 `071055dd…` (= the Linux frame, census equal: 22 copies,
1 329 114 bytes), N=1200/3000 `295b821d…`, N=1000000 `timeout 20` rc=124.
The report: `docs/port/board/reports/C020-REPORT.md`.

    timeout 300 port/build/bin/lolport --path=/workspace/lol --lang=en \
        --quit-frames=600 --virtual-clock \
        --screenshot=/workspace/lol/build/oracle600.png
    timeout 300 ./build/bin/lolcore --path=/workspace/lol --lang=en \
        --quit-frames=600 --virtual-clock \
        --screenshot=/workspace/lol/build/port600.png
    sha256sum build/oracle600.png build/port600.png

The tool `lolcore/tools/check_frame_reproducibility.py` checks both
halves of the gate at once: it runs the standalone build (and, with
`--oracle`, the oracle) more than once at the same N and reports
whether the frame is **reproducible** and whether it is **the oracle's
frame**.

    python3 lolcore/tools/check_frame_reproducibility.py --frames 600 --runs 2 \
        --oracle port/build/bin/lolport --virtual-clock

`make -f lolcore/Makefile frame-gate` runs it.

## The rule

**The parity is a gate only on the virtual clock. On the wall clock the
frame of the game is not reproducible — not even for the oracle against
itself — so there the comparison of frames is a diagnostic, not a
gate.**

The game advances its scripts on the clock of the host: the
interpreter of the game's own script format runs a step only when the
clock has reached it (`lolcore/game/script/script_tim.cpp`, the loop of
`TIMInterpreter::exec`: `cur.nextTime <= _host->getMillis()`), and the
timeline of the script is counted in ticks of the game
(`nextTime += N * tickLength`). The frame at a given N is therefore a
function of N **and** of the clock, and the number of frames a scripted
moment occupies depends on how fast the host presents frames.

Measured on the wall clock: at N = 4000 two consecutive runs of the
oracle give two different frames (`cbfefe22c8e167fe` and
`1271e3763fe041a1`, the same scene 1.4% of the pixels apart), and two
runs of the port at N = 3000 differ from each other
(`462905afa90ff543` and `35cded613d42b783`).

## The virtual clock

Both sides get the same clock behind the same flag, `--virtual-clock`,
off by default.

| | port | oracle |
|---|---|---|
| the clock | `host/linux/lol_host_linux.cpp`, `LinuxHost::getMillis()` | `port/src/port/system.cpp`, `PortOSystem::getMillis()` |
| the value | the number of the tick times `kVirtualTickLength` (16 ms) | the same |
| inside a tick | the value does not move | the same |
| a delay | the time the game asked for, given at once as a step of the ticks | the same |
| what moves the clock | the waits of the game, and nothing else | the same |
| the start | with the first frame the game shows | the same |
| the mixer | the sound ends after its length in the time of the game | the stand consumes the audio of the time the virtual clock has brought |

The game logic is not touched: the clock lives in the host and in the
stand, and the game asks the host for the time exactly as before.

## The gate, measured

The port was built outside `build/` (`make -f lolcore/Makefile
BUILD=/workspace/vbuild -j4`, 63 objects), the oracle in `port/`. Every
number is the sha256 prefix of the 24-bit BMP frame.

| N | oracle | port, run A | port, run B | det | parity |
|---:|---|---|---|:---:|:---:|
| 600 | `23199d29040266bc` | `23199d29040266bc` | `23199d29040266bc` | SAME | SAME |
| 1200 | `295b821d897c3c0e` | `295b821d897c3c0e` | `295b821d897c3c0e` | SAME | SAME |
| 2000 | `28d152668c61210d` | `28d152668c61210d` | `28d152668c61210d` | SAME | SAME |
| 2500 | `295b821d897c3c0e` | `295b821d897c3c0e` | `295b821d897c3c0e` | SAME | SAME |
| 3000 | `295b821d897c3c0e` | `295b821d897c3c0e` | `295b821d897c3c0e` | SAME | SAME |
| 4000 | `376abf9c79ac6af8` | `415b8ac26cca4a4f` | `415b8ac26cca4a4f` | SAME | DIFF |

The determinism holds at every N measured: two runs of the port at the
same N give the same bytes.

The parity holds up to N = 3000. The first frame that differs is
**N = 3002**, and the difference is small there — 67 bytes at N = 3060,
674 bytes at N = 3040 — and grows to a few frames of the intro
animation (6129 bytes, 3.2%, at N = 4000): the port is a few frames
behind the oracle, not a different picture.

## What was checked and rejected

| Hypothesis | How it was checked | Result |
|---|---|---|
| a framework dependency crept in | `lolcore/tools/check_independence.py`, `nm -C` on the binary | rejected: 0 violations, 0 framework symbols |
| a wrong font or missing subtitles | compared the frames pixel by pixel; the bottom line of the intro was missing | it was the bug, fixed in `d062b74c` by the default of the "subtitles" setting |
| a wrong palette, a wrong resource, a wrong RNG | the frames match byte for byte up to N = 3000 | rejected |
| a wrong duration of the voice | all 126 VOC files of the tree are one block with one rate; the length agrees with the oracle's | rejected |
| the mixer says "playing" at the wrong time | the mixer of the oracle now follows the virtual clock, like the one of the port | rejected |
| the clock of the game moving on the frames instead of on the waits | the frames of the two sides came apart right after the first scripted moment | that was the bug: the clock moves on the waits of the game, and on nothing else |

## The measurement itself

    python3 lolcore/tools/check_frame_reproducibility.py --frames 600 --runs 2 \
        --oracle port/build/bin/lolport --virtual-clock
