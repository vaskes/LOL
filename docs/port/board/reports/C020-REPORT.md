# C020 — the report

Status: delivered
Branch: card/C020, tip = the report commit on top of f52164c6
(c92381e8 base = card/C014 → ffc0c069 → 5c2d81ab → 11ff3339 → f52164c6)
Date: 2026-12-17

## What was done

The Windows oracle of C013/C014 painted nothing: at every `--quit-frames`
limit it wrote the same flat frame (`295b821d…`) because `PortScreen::copyRectToScreen`
was called 0 times — the 600-present budget was already spent before
`processPrologue`/`showIntro` ran (C014 had localised this: the intro loop was
entered with `shouldQuit()` already true).

**The cause** (named with the call site): on Windows
`MidiDriver::detectDevice(MDT_PCSPK|MDT_MIDI|MDT_ADLIB|MDT_PREFER_GM)` returned
the winmm device (dev 3827449163, musicType 13 = MT_GM — the only MT_GM device
of the Windows plugin set, `backends/midi/windows.cpp`), the engine took the
SoundMidiPC path (kMidiGM), `isPlaying()=1` after `playTrack`, and
`SoundMidiPC::init()` (`engines/kyra/sound/sound_pc_midi.cpp:177-182`,
byte-identical to the kit's ScummVM 2026.4.0) waited for the title track
(`LOLSYSEX`) in `while (isPlaying() && !shouldQuit())` — presenting a frame per
iteration — so the whole `--quit-frames` budget went into that wait before the
prologue, and the shim's frame limit latched `EVENT_QUIT` there. On Linux no
MT_GM device exists, the detection falls back to AdLib (dev 1403008097,
musicType 5 = MT_ADLIB), SoundPC_v1(kAdLib), the wait never runs.

**The fix** (the shim, one line of effect): `port/src/port/main.cpp` sets
`ConfMan.set("music_driver", "adlib")` before engine setup — both platforms
then resolve the same AdLib device (dev 1403008097, musicType 5, SoundPC_v1)
and the frame budget reaches the intro.

**The build fix of the second run** (the R013 shim commit 5c2d81ab broke the
Windows build): `common/scummsys.h` defines `NONLS` under `WIN32`, and
`winnls.h` wraps its content (`CP_UTF8`) in `#ifndef NONLS` while the
`_WINNLS_` guard is set even then — so `stringapiset.h` failed on
`LPNLSVERSIONINFO` and `CP_UTF8` stayed undeclared (win rc=1, the dirty
`#include <stringapiset.h>` + guarded `<winnls.h>` attempt of the first run did
not fix it: the guard is set by the first, content-less inclusion).
`port/src/port/engine_data.cpp` now lifts `NONLS` around the two includes
(`#undef NONLS` before `windows.h`, restore after): win build rc=0 again.

The three minor R013 notes are folded in (commit 5c2d81ab): the QPC frequency
cached once (not per `getMillis` call), `GetModuleFileNameA` →
`GetModuleFileNameW`+UTF-8 (the non-ASCII root fallback; this is the call that
needs the includes above), `struct tm lt = {}` zero-init inside `#ifdef _WIN32`
(the Linux path byte-for-byte pre-C013).

## The numbers

Second run, re-measured on the kit (`/tmp/pl/C020/src`, fresh copy of the
branch; builds rc=0 both platforms — `win4-build.log`, `lin3-build.log`):

| what | expected | measured |
|------|----------|----------|
| wine64 N=600 (two runs) | 192 054 B, `071055dd…` | `071055dd…` ×2 (`win600c/d.bmp`), 192 054 B |
| Linux N=600 | `071055dd…` | `071055dd…` (`lin600b.bmp`), 192 054 B |
| wine64 N=1200 | `295b821d…` | `295b821d…` (`win1200c.bmp`) |
| wine64 N=3000 | `295b821d…` | `295b821d…` (`win3000c.bmp`) |
| wine64 N=1000000, `timeout 20` | rc=124 (no early quit) | rc=124 |
| Linux N=1200 (unchanged) | `295b821d…` | `295b821d…` (`lin1200b.bmp`) |
| framebuffer census, N=600 (instrumented build of the first run) | equal on both | calls=22, bytes=1 329 114, fbsum=`00000000004b15ec` on Linux and wine (`callers-fix-lin.log`, `callers-fix-win.log`) |
| win build | rc=0 | rc=0 after the NONLS lift; rc=1 before it (`LPNLSVERSIONINFO`, `CP_UTF8`) |
| PE checks | PE32+ x86-64, static, KERNEL32/msvcrt/WINMM only | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections`, `objdump -f` = `i386:x86-64`, 82 100 601 B, DLL Name: KERNEL32.dll / msvcrt.dll / WINMM.dll |

The first-run measurements (same branch, before the NONLS build fix could be
committed) agree: `linF.bmp` = `winF.bmp` = `071055dd…`, the same census.

## The commands that reproduce

    # tree: the branch card/C020 copied to the kit
    rm -rf /tmp/pl/C020/src && mkdir -p /tmp/pl/C020/src
    tar czf - README.md docs port | ssh llmhost1 'tar xzf - -C /tmp/pl/C020/src'
    ssh llmhost1 'cd /tmp/pl/C020/src/port && make -j32'
    ssh llmhost1 'cd /tmp/pl/C020/src/port && make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && /tmp/pl/C020/src/port/build/bin/lolport --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C020/lin600b.bmp'
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all wine64 /tmp/pl/C020/src/port/build-win/bin/lolport.exe --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=600 --virtual-clock --screenshot=/tmp/pl/C020/win600c.bmp'
    ssh llmhost1 'sha256sum /tmp/pl/C020/lin600b.bmp /tmp/pl/C020/win600c.bmp'
    # N=1200 / N=3000: the same two runs with --quit-frames=1200 / =3000
    ssh llmhost1 'cd /home/vaskes/loltest/LOL && WINEPREFIX=/tmp/pl/wineprefix WINEDEBUG=-all timeout 20 wine64 /tmp/pl/C020/src/port/build-win/bin/lolport.exe --path=/home/vaskes/loltest/LOL --lang=en --quit-frames=1000000 --virtual-clock --screenshot=/tmp/pl/C020/winHc.bmp; echo rc=$?'

## The files changed

- `port/src/port/main.cpp` — `music_driver=adlib` (ffc0c069; + the Makefile
  Windows source set of the same commit);
- `port/src/port/engine_data.cpp`, `port/src/port/system.cpp` — the three R013
  notes (5c2d81ab);
- `port/src/port/engine_data.cpp` — the NONLS lift around `windows.h` +
  `stringapiset.h` (11ff3339, second run);
- `docs/port/FRAME-GATE.md`, `docs/port/context/10-KIT-RECIPES.md` (s10),
  `docs/port/context/30-STATE-2026-12-17.md` — the closed-finding records
  (f52164c6);
- `docs/port/board/reports/C020-REPORT.md` — this report.

Commit chain on `card/C020` (base = card/C014 c92381e8):
ffc0c069 (the fix), 5c2d81ab (the R013 notes), 11ff3339 (the build fix),
f52164c6 (the docs), the report commit.

## The verdict / the finding

Delivered. The frame parity of the two oracle builds HOLDS under wine64:
N=600 `071055dd…` on both platforms (two wine runs equal, 192 054 B), the
framebuffer census equal (22 calls, 1 329 114 bytes), N=1200/3000 `295b821d…`,
N=1000000 no longer quits early (rc=124), the Linux oracle unchanged. The
cause was the winmm MIDI device (the only MT_GM device on Windows) pulling the
engine into the SoundMidiPC title-track wait; the shim now names the AdLib
emulator on every platform. The R013 wide-path change additionally needed the
`NONLS` lift to build under mingw-w64 13 (scummsys.h's `NONLS` keeps
`CP_UTF8`/`LPNLSVERSIONINFO` out even when `winnls.h`/`stringapiset.h` are
included explicitly — the `_WINNLS_` guard is set by the content-less
inclusion, so the lift must precede the first `windows.h`).

Push: the GitHub push is refused in the sandbox (`could not read Username for
'https://github.com'` — no credentials); the branch is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` only, per the card. The architect
pushes GitHub from the stand.

## Open questions and next steps

- None for this card: the finding of C013/C014 is closed. The architect
  reproduces the numbers and moves the board row.
- Note for later (not this card): `backends/midi/windows.cpp` remains the only
  MT_GM device of the Windows plugin set; any future GM music work on Windows
  has to provide an MT_GM-capable device or keep `music_driver=adlib`.