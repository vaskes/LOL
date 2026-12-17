# C011 — The Windows sound: the mixer device and --dump-audio under wine

Lane: work
Area: D host
Status: backlog (after C009; parallel with C010 — own files)
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Goal

The sound of the Windows host: the mixer of `host/windows` plays on a Win32 device
(WASAPI shared mode or winmm `waveOut` — the worker chooses, state which and why),
and `--dump-audio=FILE` writes the same file as the Linux host for the same scenario
(byte-identical: the virtual-clock timeline is the same sound).

## Read first (only this)

- docs/port/board/README.md, docs/port/context/10-KIT-RECIPES.md
- docs/port/notes/W42.80-THE-WINDOWS-BUILD.md
- `host/linux/lol_mixer_linux.cpp` (the whole file: the channel table, `mixBlock`,
  `AudioDump`, the virtual-clock loop, the wall-clock loop, the volumes)
- `host/windows/lol_mixer_windows.cpp` (your C009 port: the timeline without a device)
- `lolcore/host/lol_host.h` `AudioMixer` / `AudioBuffer`

## Facts

- On the virtual clock the Linux mixer does NOT open the device: the frames of the
  output are the frames of the clock of the host (`rebaseClock`, `_timelineStart`,
  `frameOf`), and `AudioDump` writes them; that is why two runs give the same
  sound byte for byte. The dump format is the one of `AudioDump` in the Linux file
  (open it in binary; the same header/raw bytes).
- On the wall clock the Linux mixer opens ALSA (dlopen `libasound.so.2`) or PulseAudio
  (`pa_simple_*`) and steps one block per block time; a missing device is reported
  once and the mixer keeps its tempo.
- The rate and the block of the Linux mixer must be kept (the same rate/frames), or the
  dump and the timeline would differ.

## What to change (branch card/C011)

- `host/windows/lol_mixer_windows.cpp`: the real mixer:
  * `mixBlock` and the channel mixing ported from Linux (the same arithmetic order:
    int/float, the same clamp, the same volumes — the dump must be byte-equal);
  * `AudioDump` ported (binary, same bytes as Linux for the same scenario);
  * the virtual-clock path: no device, the frames of the host clock, the dump, the
    same stderr line `lolcore: the mixer is on the virtual clock of the game: it
    cannot be late`;
  * the wall-clock path: the Win32 device — WASAPI shared mode (IAudioClient,
    AUDCLNT_STREAMFLAGS_EVENTCALLBACK or a polling loop) or `waveOutOpen`/
    `waveOutWrite` with WAVE_MAPPER at the mixer's rate (16-bit stereo);
    link `-lwinmm` or `-lole32 -loleaut32` (add to the Makefile for PLATFORM=windows),
    static runtime as before; a missing device is reported once, the mixer keeps the
    tempo (the Linux behaviour);
  * the same stderr line of the wall-clock end: `lolcore: the mixer was late %u times,
    the longest delay %u ms`.
- `host/windows/lol_host_windows.h/.cpp` + `lol_main.cpp`: pass `--dump-audio` to
  the mixer (`setDumpPath`), start/stop the mixer as the Linux host does.
- Do NOT touch `host/linux/*`, the core, the window (C010).

## Recipe (the kit; wine64)

    cd <worktree root>
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C011/src && mkdir -p /tmp/pl/C011/src && tar xzf - -C /tmp/pl/C011/src'
    ssh llmhost1 'cd /tmp/pl/C011/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 all 2>&1 | tail -4'
    ssh llmhost1 'cd /tmp/pl/C011/src && make -f lolcore/Makefile BUILD=build-lin -j8 all 2>&1 | tail -3'
    # a sound scenario (the save with sound, e.g. the portal run in_map.txt with wait 28000 / key 77 /
    # wait 2000, or the menu with the music: --dump-audio=/tmp/pl/C011/win.wav / lin.wav, same flags)
    #   WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 ... --virtual-clock --dump-audio=...
    #   cwd = /home/vaskes/loltest/LOL, LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    ssh llmhost1 'sha256sum /tmp/pl/C011/*.wav && ls -l /tmp/pl/C011/*.wav'
    # wall-clock smoke (no --virtual-clock), short run, under wine: rc=0, the mixer stderr lines
    ssh llmhost1 'WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all timeout 60 wine64 ... --path=. --lang=en --quit-iterations=600 2>&1 | tail -4'

## Acceptance (numbers)

- the build rc=0; `lolcore.exe` PE32+ x86-64, the DLL list: system only (no
  libstdc++/libgcc); the new libs of the link (`-lwinmm` or `-lole32`);
- virtual clock: the dump of the sound scenario under wine has the sha256 EQUAL to the
  Linux build's dump of the same scenario; give the size and the two sha256; if the
  dumps differ, report the first differing offset and stop (do not chase a non-byte
  equality: the card requires equal bytes);
- wall clock: the wine run (600 iterations) rc=0, the mixer lines tail (the late line,
  or the missing-device line once), no crash; a run with no audio device keeps the tempo;
- the headless frames of C009 are unchanged (the scenario A sha256);
- `git diff --stat`: `host/windows/*` and `lolcore/Makefile` only.

## Do not touch

- host/linux, the core, the window (C010), tools/, port/, the game data, the kit tree's
  `lolcore/`/`host/`/`build-x4/`; saves read only (copies to `/tmp/pl/C011`);
- the board; no game audio/screenshots/saves in the repository (numbers only); never
  push main, never merge.

## Deliverable

- branch `card/C011` pushed to origin (gitea if GitHub is refused in the sandbox);
- `docs/port/board/reports/C011-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
