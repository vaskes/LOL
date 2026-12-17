# C011 — the report

Status: delivered
Branch: card/C011, commit a3a1055e (code) + the report commit
Date: 2026-12-17
Base: origin/main 5e557838 (the main after C009; C010 ran in parallel, own worktree)

## What was done

`host/windows/lol_mixer_windows.cpp` got the real mixer, ported from
`host/linux/lol_mixer_linux.cpp`:

- `mixBlock` and the channel mixing: the same arithmetic order, the same
  volumes and the same `softLimit` (the sum of the channels kept as double,
  the soft knee 2048, the linear interpolation between the samples, the loop
  region of the music, the retired stopped channels) — the dump of the two
  hosts is the same file.
- `AudioDump`: the same WAV (44-byte header, 16-bit mono, the sizes patched
  at close), opened in binary (`_wfopen ... L"wb"` through `utf8ToWide`).
- The virtual-clock path: no device, the frames of the host clock
  (`_timelineStart`, `_frameIndex`, `_frameRemainder`, the `LOL_MIXER_RATE`
  and `LOL_MIXER_DUMP_SECONDS` environment), the dump, and the same stderr
  lines (`lolcore: the mixer plays at %u Hz`,
  `lolcore: the mixer is on the virtual clock of the game: it cannot be
  late`).
- The wall-clock path: the winmm device — `waveOutOpen` with `WAVE_MAPPER`
  at the rate of the mixer, 16 bit, two channels (the mono mix on both
  channels), a ring of 16 prepared buffers; the write gives the device the
  samples and goes on (a full ring loses the step, the device keeps
  playing); a device that is not there is reported once
  (`lolcore: звука нет (%s), попытки продолжаются без сообщений`), retried
  with the growing wait of the Linux loop, and the mixer keeps its tempo;
  at the end `lolcore: the mixer was late %u times, the longest delay %u
  ms`. The pacing is `std::chrono::steady_clock` against the step length.
- The mixing thread and the dump: `startThread()` starts the thread on the
  first `playStream` (as the Linux mixer), the destructor stops and joins
  it; `--dump-audio` writes the file. The thread was already parsed by
  `host/windows/lol_main.cpp` and kept by `setDumpPath` (C009): the wiring
  `host.setAudioDumpPath(dumpAudio)` at startup was already there (lines
  206-207, identical to the Linux main) — **no edit of lol_main.cpp was
  needed and none was made**.

**The device: winmm `waveOut`, not WASAPI.** Reasons: one system library
(`-lwinmm`, added to `LDLIBS` for `PLATFORM=windows`), no COM plumbing
(`-lole32 -loleaut32`, `CoInitializeEx`, the device enumerator) and no
event loop; `waveOutOpen` failing on a machine without a device is exactly
the Linux behaviour the card asks for (reported once, the tempo kept); and
wine maps it, so the kit can exercise the link. The cost: the ring of
buffers loses a step when the device is slower than 372 ms of cushion — the
same trade the ALSA output makes with its 250 ms buffer.

**The thread state lives in the statics of the file** (`g_mixRunning`,
`g_mixThread`, `g_sums`, `g_mixed`) and the loop is the lambda of
`startThread()`: `host/windows/lol_host_windows.h` is a C010 file and this
card must not edit it (the launch prompt), and it carries no members for
the thread; a lambda inside the member function reaches the private members
of the mixer the way the Linux `mixLoop` reaches them. The host owns
exactly one mixer, so the file state is the state of that one mixer. The
deviation from the Linux header layout is forced by the parallel-card rule,
not by the code.

## The numbers

All measured on the kit (llmhost1) in `/tmp/pl/C011/`, 2026-12-17; the data
is the kit tree `/home/vaskes/loltest/LOL` as cwd, `LOL_PACK_MANIFEST=
game/graphics/png/manifest_x4.tsv`; the save is the copy `/tmp/pl/C011/sv/
lol.000` of `saves/lol.101` (md5 `3ffb104d511be191a4a43809e230e936`; the
kit saves untouched); the input is `/tmp/pl/C007/in_map.txt` (copied: the
portal run — load slot 0, wait 12000/5000/28000, key 77, wait 2000).

| what | expected | measured |
|------|----------|----------|
| win build `all` | rc=0 | rc=0, 0 errors in the log; `lolcore.exe` 41633610 bytes |
| `file lolcore.exe` | PE32+ x86-64 | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections` |
| DLL imports | system only + the new link lib | `KERNEL32.dll`, `msvcrt.dll`, `WINMM.dll` — no runtime DLL |
| lin build `all` | rc=0 | rc=0, 0 errors; `lolcore` 28416304 bytes |
| dump scenario win (wine64, virtual clock, 50000 it, `--dump-audio=win.wav`) | rc=0 | rc=0 |
| dump scenario lin (same sources, same flags) | rc=0 | rc=0 |
| dump sha256 win == lin | equal | `e569ed6797a387ba82b905b80601e4bc551e1f6cf2d4fee798ba309e18f67e05` both; 10584044 bytes both |
| dump vs the kit build | — | the kit's own `build-x4/bin/lolcore` (known good, the mixer source `diff -q` identical to the repo) gives the SAME sha256 `e569ed67…` — three-way byte equality |
| the dump content | sound | **all zeros** (0 nonzero of 5292000 samples, peak 0) — see finding 1: the dump hit the 120 s cap of `LOL_MIXER_DUMP_SECONDS` before the sound of the run starts |
| parity with sound (supplementary, `LOL_MIXER_DUMP_SECONDS=600`) | equal | `win600.wav` == `lin600.wav`: `3935cdba6861e2bb594b4f115185e3921bf1a7dae41baf11fad2c49f447a15de` both, 52920044 bytes; 4203473 nonzero samples of 26460000, peak 18833 — the mix is real sound and byte-equal on wine and Linux |
| wall smoke (wine, 600 it, no `--virtual-clock`) | rc=0 + the mixer lines | rc=0, no crash; **the mixer lines are absent** — see finding 2 |
| wall smoke 2000 / 8000 it (supplementary) | — | rc=0 both, no crash, the mixer lines still absent; the logs differ from the 600-it log only in the trace addresses — the game ends in the same startup/intro state |
| C009 regression, scenario A (the new exe, wine, 1500 it, shot @1200) | `43f0ff1d…` | `43f0ff1d6de7ed5cae0e9fd7c1c19ff440166b3cf742163fa3308b9bf4a760dc`, 3072054 bytes, rc=0 — the C009 baseline; both mixer lines are now in the Windows log (C009 finding 4 closed) |
| `git diff --stat` vs origin/main | mixer + Makefile only | `host/windows/lol_mixer_windows.cpp` + `lolcore/Makefile`: 2 files, 587 insertions, 19 deletions (+ the report) |

The run durations were not measured per run; the kit file timestamps put
the dump pair within ~2 minutes each and the 600 s-cap pair within ~4.

## The commands that reproduce

    cd /workspace/wt-C011                                # the card/C011 worktree
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C011/src && mkdir -p /tmp/pl/C011/src && tar xzf - -C /tmp/pl/C011/src'
    ssh llmhost1 'cd /tmp/pl/C011/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 all'
    ssh llmhost1 'cd /tmp/pl/C011/src && make -f lolcore/Makefile BUILD=build-lin -j8 all'
    ssh llmhost1 'mkdir -p /tmp/pl/C011/sv && cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C011/sv/lol.000 && cp /tmp/pl/C007/in_map.txt /tmp/pl/C011/'
    # the dump scenario, wine and linux, from the kit tree as cwd (both rc polled
    # from files because the runs outlast the 300 s command limit):
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C011/src/build-win/bin/lolcore.exe \
      --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --saves=/tmp/pl/C011/sv \
      --input=/tmp/pl/C011/in_map.txt --quit-iterations=50000 --screenshot-iteration=48000 \
      --dump-audio=/tmp/pl/C011/win.wav'
    # the same with /tmp/pl/C011/src/build-lin/bin/lolcore -> lin.wav
    ssh llmhost1 'sha256sum /tmp/pl/C011/win.wav /tmp/pl/C011/lin.wav'
    # the supplementary sound parity (600 s cap):
    #   the same two runs with LOL_MIXER_DUMP_SECONDS=600 -> win600.wav / lin600.wav
    ssh llmhost1 'sha256sum /tmp/pl/C011/win600.wav /tmp/pl/C011/lin600.wav'
    # the wall smoke (600 it) and the C009 regression (scenario A):
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all timeout 150 wine64 /tmp/pl/C011/src/build-win/bin/lolcore.exe \
      --path=. --lang=en --no-wide --content-scale=4 --saves=/tmp/pl/C011/sv \
      --input=/tmp/pl/C011/in_map.txt --quit-iterations=600; echo $?'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C011/src/build-win/bin/lolcore.exe \
      --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --saves=/tmp/pl/C011/sv \
      --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C011/A_win_C011.bmp; sha256sum /tmp/pl/C011/A_win_C011.bmp'
    ssh llmhost1 'file /tmp/pl/C011/src/build-win/bin/lolcore.exe && x86_64-w64-mingw32-objdump -p /tmp/pl/C011/src/build-win/bin/lolcore.exe | grep "DLL Name"'

## The files changed

    host/windows/lol_mixer_windows.cpp   (259 -> 706 lines: the real mixer)
    lolcore/Makefile                     (+3: -lwinmm for PLATFORM=windows)
    docs/port/board/reports/C011-REPORT.md (new)

Nothing else: `lol_main.cpp` needed no change (the wiring was already
there), `lol_host_windows.h/.cpp` untouched (C010), `host/linux`, the core,
`tools/`, `port/`, the data untouched; the kit tree's `lolcore/`/`host/`/
`build-x4/` untouched (the builds ran in `/tmp/pl/C011/src`); the saves
read-only (the copy in `/tmp/pl/C011/sv`).

## The verdict / the finding

The card's acceptance passes on the dump: the wine dump is byte-identical
to the Linux dump of the same sources (and to the kit's own known-good
build — three-way `e569ed67…`), and with the 600 s cap the two dumps carry
4.2 M nonzero samples of real music, byte-equal (`3935cdba…`). The exe is
a static PE32+ importing KERNEL32/msvcrt/WINMM only. The C009 headless
regression holds (scenario A `43f0ff1d…`).

Findings:

1. **The recipe's dump is silent — and it is not the port.** The dump hit
   the 120 s bound of `LOL_MIXER_DUMP_SECONDS` (10584044 bytes = 44 +
   120·44100·2 exactly). Measured with the bound raised to 600 s: the run
   plays its sound only in the last minutes of the timeline (nonzero
   samples only in the 480-600 s windows: 4203473 of 26460000, peak
   18833) — the scenario's music (track 6, LORE03A-6.wav, resolved and
   present on the kit: 26139692 bytes) starts after the load sequence
   consumed the first ~480 s of the timeline, so the recipe's 120 s window
   precedes all of it. The kit's own `build-x4` (known good; its
   `lol_mixer_linux.cpp` is `diff -q` identical to the repo) writes the
   SAME all-zeros file (`e569ed67…`): the silence is the scenario+cap, on
   every build. A recipe that yields sound inside the cap: the menu
   scenario (A: the logo voices play early — the VOICE lines are at log
   lines 84-138) or `LOL_MIXER_DUMP_SECONDS=600` (parity measured above).
2. **The wall-smoke expectation does not hold at 600 iterations on this
   kit.** rc=0 and no crash, but the mixer lines are absent: the mixing
   thread never starts because no sound is ever requested — the run ends
   in the startup/intro state (the log: the INTRO containers load,
   `MUSIC: the file that is loaded is LOREINTR` — loaded, never played,
   `TIMInterpreter::cmd_loadVocFile`×6 + `cmd_initWSA`, and no VOICE or
   `the track … is played` line). The supplementary runs (2000, 8000 it)
   end in the same state — the logs differ from the 600-it log only in the
   trace addresses: the intro's TIM execution eats the iteration budget
   before the first `playStream`. The wall-clock device code path is
   compiled and linked (WINMM.dll in the import table) and mirrors the
   Linux loop line for line, but on this kit it was not exercised at run
   time: reaching a sound-playing state on the wall clock needs a run that
   outlasts the intro in real time (minutes), beyond the iteration budget
   the card names. The card's expectation and the measurement disagree;
   the measurement is reported, the recipe was not adjusted.
3. **The thread state is file-static** (see What was done): forced by the
   C010-owned header; one mixer per host, so the semantics are the Linux
   ones.
4. The wine console rewrites the text lines to CRLF (C009 finding 2): the
   wine logs carry `\r\n`, the binary files (the WAVs) do not — the dump
   comparison is on the files, not the logs.

## Open questions and next steps

- If the architect wants the recipe's dump to carry sound: either raise
  `LOL_MIXER_DUMP_SECONDS` for the scenario (the 600 s parity is measured
  above) or dump a scenario whose sound starts inside the first 120 s (the
  menu scenario A plays the logo voices early). Not run here: the card's
  recipe names the portal scenario and the budget was spent on the parity
  numbers above.
- The wall-clock device path at run time: a card that reaches the menu on
  the wall clock (a longer real-time budget, or a scenario that skips the
  intro) would exercise `waveOutOpen`/the late line under wine.
- The push: GitHub refuses the sandbox credentials (the credentials file
  holds the gitea entry only, as in C009): the branch is pushed to
  `http://192.168.10.6:3000/vaskes/LOL.git` (`git push gitea card/C011`).