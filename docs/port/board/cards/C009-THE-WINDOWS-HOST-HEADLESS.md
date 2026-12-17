# C009 — The Windows host, headless: the CLI, the clock, the files, the saves, the script, the progress and the mixer timeline

Lane: work
Area: D host
Status: backlog (after C008)
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Goal

The second host of `lolcore`: `host/windows/` implements the host boundary
(`lolcore/host/lol_host.h`) on Win32 so that `lolcore.exe` runs the game **headless**
(no window, no audio device) with the same command line and **the same frames** as the
Linux host built from the same sources. It is the mirror of `host/linux` without X11
and without the ALSA/PulseAudio device. The window is C010, the sound device and
`--dump-audio` are C011.

## Read first (only this)

- docs/port/board/README.md, docs/port/context/10-KIT-RECIPES.md, docs/port/context/00-PORT-MAP.md
- docs/port/notes/W42.80-THE-WINDOWS-BUILD.md (the story, the toolchain, the probe)
- docs/port/board/cards/C008-THE-TWO-PLATFORMS-BUILD.md (the Makefile rules you build with)
- `lolcore/host/lol_host.h` (the boundary: Host, EventManager, Keymapper, AudioMixer, SaveFileManager, Keymap, AudioBuffer, Event)
- `host/linux/lol_host_linux.h`, `host/linux/lol_host_linux.cpp` (the model: copy-adapt)
- `host/linux/lol_main.cpp`, `lol_script_linux.cpp` (+.h), `lol_progress_linux.cpp` (+.h),
  `lol_savefiles_linux.cpp`, `lol_mixer_linux.cpp` (+ `lol_mixer_linux` class in the header)
- `lolcore/host/lol_surface.cpp` (the surface the host draws into; portable)

## The layout of the new files (mirror of host/linux, one to one)

| new | from |
|-----|------|
| `host/windows/lol_host_windows.h` | `host/linux/lol_host_linux.h` (Linux* → Windows*, no X11 types) |
| `host/windows/lol_host_windows.cpp` | `host/linux/lol_host_linux.cpp` (no X11Window; pollEvent pumps the script and, in C010, the window) |
| `host/windows/lol_main.cpp` | `host/linux/lol_main.cpp` (the same flags, defaults and usage text) |
| `host/windows/lol_savefiles_windows.cpp` | `host/linux/lol_savefiles_linux.cpp` (FindFirstFile/`_wfopen`/`_wremove`) |
| `host/windows/lol_script_windows.cpp` + .h | `host/linux/lol_script_linux.cpp` + .h (input script) |
| `host/windows/lol_progress_windows.cpp` + .h | `host/linux/lol_progress_linux.cpp` + .h (progress journal) |
| `host/windows/lol_mixer_windows.cpp` | `host/linux/lol_mixer_linux.cpp`: the channel table and the virtual-clock timeline; **no device** (the ALSA/Pulse blocks are omitted) |

## What to do

- Port the files above; keep the classes, the method names and the log lines identical
  (the games and the gates parse the log: `log: iteration %u frame %u`,
  `input: t=%ums ...`). The CLI of `lol_main.cpp` must accept every flag of the
  Linux main: `--path=`, `--lang=`, `--quit-frames=`, `--quit-iterations=`,
  `--key=`, `--screenshot=`, `--screenshot-iteration=`, `--virtual-clock`,
  `--interactive`, `--window=WxH`, `--trace-input`, `--dump-palette=`,
  `--dump-audio=`, `--outro=`, `--input=`, `--dump-progress=`, `--scripts=`,
  `--script-runtime=`, `--saves=`, `--content-scale=`, `--no-pack`, `--no-wide`,
  `--verify-text`, `--save-roundtrip=`; the same defaults (window 320x200,
  language en) and the same rc (0 ok, 1 run failure, 2 bad usage).
- `--interactive` in C009: there is no window yet — print
  `lolcore: --interactive: the window on Windows is not built yet (C010)` to stderr
  and return 2. C010 replaces this branch.
- The clock: the virtual clock counts the iterations of the engine exactly as the Linux
  host does (the same `getMillis`, the same tick length, the same `delayMillis`);
  the wall clock uses `QueryPerformanceCounter` / `GetTickCount64`. The date/time
  of the save header: `GetLocalTime`.
- Files: the tree path and the names are UTF-8 strings in the game; convert to wide
  (`MultiByteToWideChar(CP_UTF8, ...)`) at the Win32 file calls (the kit's tree path and
  the paths of the tests are ASCII, but `%USERPROFILE%` may not be). Open every binary
  output in binary mode (the screenshot BMP and the palette dump must be byte-identical
  to the Linux files: no CRLF translation).
- The screenshot: the same BMP writer as the Linux host (the same format and size, e.g.
  1280x800 = 3072054 bytes with `--content-scale=4 --no-wide`); `--dump-palette` the
  same 768-byte dump; `--dump-progress` the same text bytes (open `wb`).
- The mixer: port the channel table and the timeline of `LinuxMixer`: `playStream`,
  `stopHandle`, `isSoundHandleActive`, `getSoundElapsedTime`, `setVolumeForSoundType`,
  `rebaseClock`, `frameOf`, and the `_timelineStart`/`_frameIndex`/`_frameRemainder`
  pacing — on the virtual clock the answers must be EXACTLY the Linux ones (the game
  waits for the voice: a wrong answer changes the iteration of the next input and the
  frame of the screenshot). No audio device, no mixing thread output and no dump in
  this card: `startThread()` may be a no-op or the loop may run without writing
  anything (state which in the report); `setDumpPath` keeps the path for C011.
- The `Makefile`: add the `HOST_WINDOWS_SRCS` list (`host/windows/*.cpp`) for
  `PLATFORM=windows`; `all` links `build-win/bin/lolcore.exe`; link `-lz -lm`
  and nothing else (no third-party DLL; static runtime as in C008). Do NOT touch
  `host/linux/*` or the core.

## Recipe (the kit; wine64; the kit tree as the data)

    cd <worktree root>
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C009/src && mkdir -p /tmp/pl/C009/src && tar xzf - -C /tmp/pl/C009/src'
    # build both from the same private sources
    ssh llmhost1 'cd /tmp/pl/C009/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 all 2>&1 | tail -4'
    ssh llmhost1 'cd /tmp/pl/C009/src && make -f lolcore/Makefile BUILD=build-lin -j8 all 2>&1 | tail -3'
    # the save copy (read-only in the kit)
    ssh llmhost1 'mkdir -p /tmp/pl/C009/sv && cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C009/sv/lol.000'
    # scenario A: the menu (short)
    #   cwd = the kit tree; LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    #   --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --saves=/tmp/pl/C009/sv
    #   --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C009/A_<win|lin>.bmp
    # scenario B: the map page (the verified in_map.txt of /tmp/pl/C007/in_map.txt, or the
    #   playthrough prefix of 10-KIT-RECIPES section 3: the menu Load slot 0, then wait,
    #   key 77 the MAP action)
    #   --quit-iterations=50000 --screenshot-iteration=48000 --screenshot=/tmp/pl/C009/B_<win|lin>.bmp
    # wine: WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C009/src/build-win/bin/lolcore.exe ...
    # if a run is longer than the 300 s command limit: nohup ... & on the kit, poll the log
    ssh llmhost1 'sha256sum /tmp/pl/C009/*.bmp'

## Acceptance (numbers)

- the build: `all` rc=0, `build-win/bin/lolcore.exe` is `PE32+ executable ... x86-64`
  (`file`); the `x86_64-w64-mingw32-objdump -p ... | grep 'DLL Name'` list has only
  system DLLs (no `libstdc++-6.dll`, no `libgcc_s_*.dll`);
- scenario A under wine64: rc=0, the log tail; the sha256 of the screenshot EQUALS the
  Linux build of the same sources (both 1280x800, 3072054 bytes); the count of the
  `log: iteration ... frame ...` lines equal (give both counts);
- scenario B under wine64: rc=0; the sha256 EQUALS the Linux one; the file size
  3072054; the last `log:` / `input:` lines of the wine log;
- `--dump-palette` (scenario A): the two files byte-equal (sha256);
- if a run is silent/black or the wine run crashes: report the log tail and stop (do
  not patch the core to make it pass);
- `git diff --stat`: `lolcore/Makefile` + `host/windows/*` only.

## Do not touch

- host/linux, the core sources, tools/, port/, the game data; the kit tree's
  `lolcore/`, `host/`, `build-x4/`, `saves/lol.100..119` (copy to
  `/tmp/pl/C009`);
- the window (C010), the audio device and `--dump-audio` (C011);
- the board (BOARD.md is the architect's); no game images/screenshots/saves in the
  repository (numbers only); never push main, never merge.

## Deliverable

- branch `card/C009` pushed to origin (gitea if the GitHub push is refused in the
  sandbox — say so in the report);
- `docs/port/board/reports/C009-REPORT.md` from TEMPLATE-REPORT.md;
- final message: 10 lines pointing to the report.
