# C009 — the report

Status: delivered
Branch: card/C009, commits 22d64dd6, 50ee809a, b7a65cde (code) + the report commit
Date: 2026-12-17
Base: origin/main 9ed93ea5 (the main after C008)

## What was done

`host/windows/` implements the host boundary (`lolcore/host/lol_host.h`) on Win32,
the mirror of `host/linux` without X11 and without an audio device: `lolcore.exe`
runs the game headless with the same command line, the same defaults and the same
frames as the Linux host built from the same sources.

- `lol_host_windows.h` / `lol_host_windows.cpp`: `WindowsHost`, `WindowsKeymap`,
  `WindowsKeymapper`, `WindowsEventManager` — the Linux host minus the X11 window
  (`openWindow`/`presentToWindow`/`paletteChanged` are C010). The virtual clock
  counts the iterations exactly as Linux (`kVirtualTickLength = 16`, the same
  `getMillis`, the same `delayMillis`, the same `updateScreen` rebase); the wall
  clock uses `QueryPerformanceCounter`; the date of the save header uses
  `GetLocalTime`. Every Win32 file call converts the UTF-8 path of the game with
  `MultiByteToWideChar(CP_UTF8, ...)` (`utf8ToWide`/`wideToUtf8` in the header);
  every binary output (BMP, palette dump, progress journal, save, script) is opened
  in binary mode (`_wfopen ... L"wb"`), so the files are byte-identical to the
  Linux ones.
- `lol_main.cpp`: the same CLI, the same flags, the same defaults (window 320x200,
  language en), the same usage text and the same rc (0 ok, 1 run failure,
  2 bad usage, 3 script failure, 4 fatal). `--interactive` prints
  `lolcore: --interactive: the window on Windows is not built yet (C010)` to
  stderr and returns 2 (C010 replaces this branch).
- `lol_savefiles_windows.cpp`: `createWindowsSaveFileManager` — `FindFirstFileW`
  for the listing, `_wfopen` for the read/write, `_wremove`/`_wrename` for the
  remove/rename, `CreateDirectoryW` for the directory of the saves.
- `lol_script_windows.cpp` + .h: the input script, the same grammar and the same
  advance (press+release for the keys, the mouse place of the click).
- `lol_progress_windows.cpp` + .h: the progress journal, the same text, `wb`.
- `lol_mixer_windows.cpp`: `WindowsMixer` — the channel table and the
  virtual-clock timeline of `LinuxMixer` (`playStream`, `stopHandle`,
  `isSoundHandleActive`, `getSoundElapsedTime`, `setVolumeForSoundType`,
  `rebaseClock`, `frameOf`, the `LOL_MIXER_RATE` environment, the music loop
  region), **no device, no mixing thread output, no dump**: `startThread()` is a
  **no-op** (the answers come from the channel table alone; the thread and the
  device are C011). `_timelineStart`, `_frameIndex`, `_frameRemainder` and
  `_dumpPath` are kept for C011 (`setDumpPath` keeps the path).
- `lolcore/Makefile`: **not changed** — the C008 rule `HOST_SRCS := $(wildcard
  $(HOST_DIR)/*.cpp)` with `HOST_DIR := host/windows` picks the six new sources
  up by itself; the link builds `build-win/bin/lolcore.exe`.

The push to GitHub was refused in the sandbox (the credentials file holds the
gitea entry only, no github.com entry): the branch is pushed to
`http://192.168.10.6:3000/vaskes/LOL.git` (`git push gitea card/C009`, new
branch).

## The numbers

All measured on the kit (llmhost1) in `/tmp/pl/C009/`, 2026-12-17; the data is
the kit tree `/home/vaskes/loltest/LOL` as cwd, `LOL_PACK_MANIFEST=
game/graphics/png/manifest_x4.tsv`; the save is the copy `/tmp/pl/C009/sv/lol.000`
of `saves/lol.101`.

| what | expected | measured |
|------|----------|----------|
| win build `all` | rc=0 | rc=0; 111 objects in `build-win/obj` (105 core+lua + 6 host/windows) |
| `file lolcore.exe` | PE32+ x86-64 | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections`, 41384472 bytes |
| DLL imports | system DLLs only | `KERNEL32.dll`, `msvcrt.dll` — no `libstdc++-6.dll`, no `libgcc_s_*.dll` |
| lin build `all` | rc=0 | rc=0; `build-lin/bin/lolcore` 28416304 bytes |
| scenario A win (wine64, 1500 it, shot @1200) | rc=0 | rc=0 |
| scenario A lin (same sources) | rc=0 | rc=0 |
| A screenshot sha256 | equal | `43f0ff1d6de7ed5cae0e9fd7c1c19ff440166b3cf742163fa3308b9bf4a760dc` both; 3072054 bytes both (1280x800) |
| A `log: iteration ... frame ...` count | equal | win 0, lin 0 (the recipe carries no `--trace-input`) |
| A `--dump-palette` sha256 | byte-equal | `ef115a0e0c15cdc41958ca46b5b14b456115f4baec5e3ca68599d2a8f435e3b8` both; 150 per-publication dumps + the final one on each side, 768 bytes each |
| scenario B win (wine64, 50000 it, shot @48000, in_map.txt) | rc=0 | rc=0 |
| scenario B lin | rc=0 | rc=0 |
| B screenshot sha256 | equal | `dce9515867ee83fcfd70eba1e4dfcede2ac251c9cb3581f35e6b82b61a7e9325` both; 3072054 bytes both |
| B `log:`/`input:` lines of the wine log | — | none in either log (no `--trace-input`); the wine tail is the censuses: `PACKGEOM: ... 18707`, `FONTCENSUS: ... 3006`, `TIMCENSUS: ... 1` |
| B PALPUB count | equal | win 27, lin 27 |
| `--interactive` | the C010 message, rc 2 | rc=2, stderr: `lolcore: --interactive: the window on Windows is not built yet (C010)` |
| `git diff --stat` vs origin/main | Makefile + host/windows only | `host/windows/*` only: 9 files, 2666 insertions (the Makefile needed no change) |

Run durations were not measured per run; from the file timestamps on the kit the
two A runs finished within one minute and the two B runs within about three
minutes (B_win.log last written 16:19, B_lin 16:20, the driver launched 16:17).

## The commands that reproduce

    cd <worktree root>                                # the card/C009 worktree
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C009/src && mkdir -p /tmp/pl/C009/src && tar xzf - -C /tmp/pl/C009/src'
    ssh llmhost1 'cd /tmp/pl/C009/src && make -f lolcore/Makefile BUILD=build-win PLATFORM=windows CROSS=x86_64-w64-mingw32- -j8 all'
    ssh llmhost1 'cd /tmp/pl/C009/src && make -f lolcore/Makefile BUILD=build-lin -j8 all'
    ssh llmhost1 'mkdir -p /tmp/pl/C009/sv && cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C009/sv/lol.000'
    ssh llmhost1 'cp /tmp/pl/C007/in_map.txt /tmp/pl/C009/in_map.txt'
    # scenario A (the menu), wine and linux, from the kit tree as cwd:
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
      WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C009/src/build-win/bin/lolcore.exe \
      --path=. --lang=en --virtual-clock --no-wide --content-scale=4 --saves=/tmp/pl/C009/sv \
      --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=/tmp/pl/C009/A_win.bmp \
      --dump-palette=/tmp/pl/C009/A_pal_win.bin; echo $?'
    # the same with /tmp/pl/C009/src/build-lin/bin/lolcore -> A_lin.bmp / A_pal_lin.bin
    # scenario B (the map page): the same flags plus --input=/tmp/pl/C009/in_map.txt
    #   --quit-iterations=50000 --screenshot-iteration=48000 -> B_win.bmp / B_lin.bmp
    ssh llmhost1 'sha256sum /tmp/pl/C009/*.bmp /tmp/pl/C009/A_pal_win.bin /tmp/pl/C009/A_pal_lin.bin'
    ssh llmhost1 'file /tmp/pl/C009/src/build-win/bin/lolcore.exe && x86_64-w64-mingw32-objdump -p /tmp/pl/C009/src/build-win/bin/lolcore.exe | grep "DLL Name"'

## The files changed

    host/windows/lol_host_windows.h        (new, 587 lines)
    host/windows/lol_host_windows.cpp      (new, 739)
    host/windows/lol_main.cpp              (new, 336)
    host/windows/lol_mixer_windows.cpp     (new, 259)
    host/windows/lol_progress_windows.h    (new,  89)
    host/windows/lol_progress_windows.cpp  (new, 182)
    host/windows/lol_savefiles_windows.cpp (new, 216)
    host/windows/lol_script_windows.h      (new,  79)
    host/windows/lol_script_windows.cpp    (new, 171)

Nothing else: `lolcore/Makefile`, `host/linux`, the core, `tools/`, `port/`, the
data — untouched (the Makefile's wildcard picks the new sources up).

## The verdict / the finding

The card passes: the Windows host runs the menu and the map-page scenarios under
wine64 with the screenshots byte-identical to the Linux host of the same sources,
the palette dumps byte-identical, the same rc, and the exe is a static PE32+ with
system DLL imports only.

Findings (all cosmetic, none changes a frame):

1. **The winsock macro `s_host`**: `inaddr.h` (pulled in by `windows.h` →
   `winsock.h`) carries the BSD compatibility macros (`#define s_host
   S_un.S_un_b.s_b2` and friends). The host's `s_host` had to be `#undef`'d after
   the include (b7a65cde). Any future Win32 code that names a variable `s_host`,
   `s_addr`, `s_net`, `s_imp`, `s_impno` or `s_len` meets the same wall.
2. **The wine console rewrites the text output**: every stderr/stdout line of the
   exe comes out with CRLF in the wine log (`\r\n`); the binary files (BMP,
   palette, saves) are written by the program itself in binary mode and are not
   touched. A log comparison of wine vs linux must normalise `\r` first.
3. **The redirected logs interleave differently**: on Linux stdout is block-buffered
   and stderr is not, so a stdout line can be split by a stderr line in the same
   file (the B logs show `lolcoreERROR: couldn't load file '00.TLK'` on line 218
   of the lin log and `: container SWAMP.PAK ...` on line 229 — the two lines the
   wine log keeps whole at 218 and 223). The content and the order of the events
   are the same; only the line boundaries differ. The core traces that print
   addresses (`TIMInterpreter::cmd_*`, `LoLEngine::tlol_*`) differ in the address
   values between the two binaries by design.
4. **The Linux mixer prints two lines the Windows host has none of** (A log:
   `lolcore: the mixer plays at 44100 Hz`, `lolcore: the mixer is on the virtual
   clock of the game: it cannot be late`): they come from the mixing thread, and
   the C009 Windows mixer has no thread (`startThread()` is a no-op). The
   screenshots and the answers to the game do not depend on them.
5. The `ERROR: couldn't load file '00.TLK'` line of the B scenario is printed by
   the core (`resource.cpp:248`) in **both** runs — it is not a Windows file
   access failure.

## Open questions and next steps

- C010: the window (GDI) replaces the `--interactive` branch and the
  `replaceCursor`/`presentToWindow` no-ops; C011: the device (WASAPI or winmm),
  the mixing thread and `--dump-audio` (`setDumpPath` already keeps the path, the
  timeline pacing fields `_frameIndex`/`_frameRemainder` are in place).
- The branch sits on gitea (`card/C009`); the GitHub push needs credentials the
  sandbox does not hold (the credentials file has the gitea entry only). The
  architect mirrors it or the stand pushes the bundle.
- The settings file of the Windows host is `%APPDATA%\lolcore\lolcore.cfg` (the
  Linux host uses `$XDG_CONFIG_HOME`/`$HOME/.config`); under wine it lives in the
  prefix. Not compared between the runs (the runs do not read a pre-existing one
  that matters: the language is set from the command line).