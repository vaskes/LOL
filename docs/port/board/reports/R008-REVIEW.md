# R008 — the review of the Windows story (read only)

Status: delivered
Branch: card/R008 (base: origin/main ebc9ac95).
Push: GitHub refused in the sandbox (no github.com credential, as in
C008-C012); the branch is on gitea `http://192.168.10.6:3000/vaskes/LOL.git`
(refs/heads/card/R008, verified with `git ls-remote` after the push).
Date: 2026-12-17
Reviewer: Hermes profile lands-of-lore-port, worktree /workspace/wt-R008, kit /tmp/pl/R008

Verdict: **passed true**

The Windows story (C008 05e6cd2, C009 53ee72d, C010 3cdd7c3, C012 84cd76a,
C011 abe6216, docs ebc9ac9 — all present on main) is delivered: the code
diff is confined to `host/windows/*`, `lolcore/Makefile`, `tools/build_windows.sh`
and the docs; every acceptance number of the cards reproduced on the kit from
the merged tree; the Linux kit is untouched. Findings: none blocking, three
cosmetic/environment notes below.

## What was reviewed

- The diff `6d77438e..origin/main` (32 files, +6040/−18): `host/windows/*`
  (11 files, the Win32 host: headless, window, mixer, saves, script,
  progress, main), `lolcore/Makefile` (+81/−: the PLATFORM=windows block),
  `tools/build_windows.sh` (new, 171), the docs (README, 00-PORT-MAP,
  10-KIT-RECIPES §9, 30-STATE, the board cards/reports, the W42.80 note,
  CHANGELOG). No binary file in the diff (`git diff --stat | grep -iE
  '\.(bmp|png|wav|...)'` → none). No change to `host/linux/*`, the core
  sources, `port/`, `tools/build_from_iso.sh`.
- BOARD.md was touched only by the architect's commits (e676f6e4, 4e2042ee,
  139cc002, ac0ccad2, 7f0b6b69 — all `docs(board)` by Mavis), never by a
  worker commit.

## The code findings (read, no run)

- CLI parity: the flag set of `host/windows/lol_main.cpp` == the flag set of
  `host/linux/lol_main.cpp` — 24 flags each, `sort -u` of `--[a-z-]+` identical;
  the usage text lines identical (`diff` rc=0); the same defaults (lang `en`,
  window 320x200: win lol_main.cpp:56,76,77 == lin :55,75,76); rc 2 on bad
  usage in both.
- No Linux-only API in `host/windows/*`: no `unistd/dirent/sys/*/pthread/arpa/
  X11/alsa` include, no `dlopen` (grep → none). UTF-8→wide at every Win32 file
  call (`MultiByteToWideChar(CP_UTF8,…)` in `lol_host_windows.h`; every
  `_wfopen` goes through `utf8ToWide`). Every binary output opened `wb`/`rb`
  (9 sites: host 283/673/726/792, mixer 214, progress 173, savefiles 128/153,
  script 48) — no CRLF translation.
- Virtual clock: `kVirtualTickLength = 16` (win lol_host_windows.h:514 ==
  lin lol_host_linux.h:483), the same `getMillis` form
  `(_virtualTicks - _virtualBase) * kVirtualTickLength` (win :534 == lin :559),
  the same `delayMillis` tick math (win :546 == lin :573), the same
  `rebaseClock(ticks * kVirtualTickLength)` (win :226 == lin :216); wall clock
  `QueryPerformanceCounter` (win :513,523), save date `GetLocalTime` (win :568).
- Mixer arithmetic: the `mixBlock` lambda of `lol_mixer_windows.cpp:555` vs
  `LinuxMixer::mixBlock` of `lol_mixer_linux.cpp` — line-by-line identical
  after normalization (79 vs 79 lines; the only differences: the file-static
  `g_sums`/`g_mixed` vs the members `_sums`/`_mixed`, the C011 report finding 3).
- The window: `mapWinKey` (lol_win32_windows.cpp:100) with 28 `case VK_`
  arms; X11's 44 `case XK_` arms are not 1:1 by design — Win32 letters and
  digits carry their ASCII as VK code (no `VK_0..VK_9`, C010 finding 1).
  Mouse: `WM_MOUSEMOVE`, L/R/M `BUTTONDOWN/UP`, `WM_MOUSEWHEEL` → the
  `kEventMouse*` set (lol_win32_windows.cpp:290-309). `WM_CLOSE` → quit.
- `lolcore/Makefile` windows block: `-static -static-libgcc -static-libstdc++`,
  `LDLIBS += -lwinmm -luser32 -lgdi32`, `TARGET := $(BINDIR)/lolcore.exe`,
  `HOST_DIR := host/windows`, no X11 block; the linux branch unchanged
  (the measured link line: lin `-lz -lm -lX11`, win `-static … -lz -lm -lwinmm
  -luser32 -lgdi32`).
- `tools/build_windows.sh` (171 lines) matches the C012 report: the options,
  the toolchain check with the package hint (lines 77-85), the make line 92,
  the dist assembly (exe + CRLF `run-lol.bat` with the manifest and the
  interactive flags line 116 + `README-WINDOWS.txt`), `--with-data` nested
  copy (135-139, the feeb950c fix), the smoke only with `--tree` (150-166).

## The numbers on the kit (reproduced, /tmp/pl/R008)

Method: the merged tree (origin/main ebc9ac95) tarred to
`/tmp/pl/R008/src`, both builds from it, all runs with cwd
`/home/vaskes/loltest/LOL`, `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`,
save copy `/tmp/pl/R008/sv/lol.000` of `saves/lol.101` (md5
`3ffb104d511be191a4a43809e230e936`, the kit saves untouched), input
`/tmp/pl/C007/in_map.txt`, `WINEPREFIX` per run (see finding R1).

| what | expected (report/card) | measured (R008) | ok |
|------|------------------------|------------------|----|
| win `all` rc / errors | 0 / 0 | rc=0, 0 errors (the 1 grep hit is `ReadSaveHeaderError`) | yes |
| win objects | 112 (105 + 7 host/windows) | 112, all `pe-x86-64` (objdump -f, 112/112) | yes |
| `file lolcore.exe` | PE32+ x86-64 | `PE32+ executable for MS Windows 5.02 (console), x86-64, 18 sections`, 41849857 B (= the merged size of the W42.80 outcome) | yes |
| DLL imports | GDI32/KERNEL32/msvcrt/USER32/WINMM, no runtime DLL | exactly those 5; no libstdc++/libgcc | yes |
| lin `all` rc / binary | 0 / unchanged | rc=0; `build-lin/bin/lolcore` 28416304 B (the size of the C009-C012 reports); the kit's `build-x4/bin/lolcore` untouched (timestamp Dec 17 14:10, pre-story) | yes |
| scenario A win (1500 it, shot @1200) | rc=0 | rc=0 | yes |
| scenario A lin (same sources) | rc=0 | rc=0 | yes |
| A sha256 (win == lin) | `43f0ff1d6de7ed5cae0e9fd7c1c19ff440166b3cf742163fa3308b9bf4a760dc`, 3072054 B | the same sha on both, 3072054 B | yes |
| A sha256 vs the kit `build-x4` | equal | the same sha, 3072054 B, rc=0 | yes |
| A `--dump-palette` win == lin | `ef115a0e0c15cdc41958ca46b5b14b456115f4baec5e3ca68599d2a8f435e3b8` | the same sha both; 150 per-publication dumps + the final on each side | yes |
| scenario B win (50000 it, shot @48000, in_map.txt) | rc=0 | rc=0 | yes |
| scenario B lin | rc=0 | rc=0 | yes |
| B sha256 (win == lin) | `dce9515867ee83fcfd70eba1e4dfcede2ac251c9cb3581f35e6b82b61a7e9325`, 3072054 B | the same sha on both, 3072054 B | yes |
| interactive `xvfb-run -a wine64` (window 1280x800), 2 runs | rc=0, sha == A | rc=0 both; sha `43f0ff1d…` 3072054 B both; `the window was shown 443 times for 1012 frames` (see finding R3) | yes |
| `--dump-audio` default (portal scenario, virtual clock) win == lin | `e569ed6797a387ba82b905b80601e4bc551e1f6cf2d4fee798ba309e18f67e05`, 10584044 B | the same sha both, 10584044 B, rc=0 both | yes |
| the same vs the kit `build-x4` (three-way) | equal | the kit binary natively: the same sha `e569ed67…`, 10584044 B, rc=0 | yes |
| 600 s cap (`LOL_MIXER_DUMP_SECONDS=600`) win == lin | `3935cdba6861e2bb594b4f115185e3921bf1a7dae41baf11fad2c49f447a15de`, 52920044 B | the same sha both, 52920044 B, rc=0 both; the mixer lines in the wine log (`plays at 44100 Hz`, `on the virtual clock … cannot be late`) | yes |
| `tools/build_windows.sh` clean (`--build`/`--dist` fresh) | rc=0 | rc=0; independence gate 213 files / 0 violations; exe 41849857 B, 112 objects | yes |
| `dist-win/` | lolcore.exe + run-lol.bat + README-WINDOWS.txt, no data | `lolcore.exe` 41849857, `run-lol.bat` 356 (CRLF), `README-WINDOWS.txt` 616 — nothing else; the log says no game data | yes |
| toolchain check without the cross compiler | exit 1 + the package hint | `PATH=/nonexistent /bin/bash tools/build_windows.sh` → rc=1: `the Windows cross toolchain is not on this machine: x86_64-w64-mingw32-g++ x86_64-w64-mingw32-gcc` + the apt line | yes |
| the docs statements | match the measurements | README platform paragraph + `host/windows/` row + the MinGW requirements present; 10-KIT-RECIPES §9 checked; 00-PORT-MAP line; 30-STATE Windows block with the measured numbers (two stale spots, finding R2) | yes (with R2) |

Not measured (stated, not estimated): the nonzero-sample count of the 600 s-cap
dump (4203473 of C011 — only the sha/size parity rechecked); the C011 wall-clock
smoke (the prompt's list does not name it); the C010 click scenario; the
per-run durations.

## Findings

**R1 (environment, not the code): concurrent wine runs sharing one WINEPREFIX
can fail window creation.** The first interactive attempt ran three streams on
the shared `/tmp/pl/wineprefix` (the B runs at the same time) and exited rc=2
with `lolcore: cannot open the window: the window of Windows was not created`
(no BMP). With a private prefix copy (`/tmp/pl/R008/wineprefix`) both
interactive runs were rc=0 with the A sha. The headless runs on the shared
prefix were unaffected. Suggested note for future cards: a private prefix for
interactive runs when other wine runs are in flight.

**R2 (docs, cosmetic): two stale statements after the C011 merge.**
`README.md:90` still says of `host/windows/` "the sound device is card C011" —
C011 is merged (abe6216) and the device (winmm waveOut) is in. `30-STATE-
2026-12-17.md` quotes the exe as 41599695 B (the C012 branch measurement);
the merged exe measures 41849857 B (the W42.80 outcome table carries 41849857
— internally consistent, but the two docs give different exe sizes with no
cross-reference). Neither changes a number the gates use.

**R3 (measurement note): the window-show count is timing-dependent.** The C010
report says `the window was shown 451 times for 1012 frames`; this review
measured `443 times for 1012 frames` on the same scenario. It is the 16 ms
present throttle against the machine load — not an acceptance number; the
acceptance (rc=0, the A sha) holds.

The known findings of the story reports were confirmed where the diff shows
them: the `s_host` winsock `#undef` (b7a65cde in the log), the wine console
CRLF (the R008 wine logs carry `\r\n`), the file-static mixer thread state
(C011 finding 3, visible in the mixBlock comparison above).

## The verdict

**passed true.** The Windows story delivers what the cards and the W42.80
note promise: one tree, two builds; the merged exe a static PE32+ with system
DLL imports only; the wine screenshots and the audio dumps byte-identical to
the Linux build of the same sources and to the kit's own build (A `43f0ff1d…`
win == lin == build-x4; B `dce95158…`; the dumps `e569ed67…` three-way and
`3935cdba…` at the 600 s cap); the interactive window equal under xvfb; the
script and the release folder from a clean state; the toolchain check exits 1;
the Linux kit untouched (build-x4 timestamp and saves md5 unchanged). The
findings R1-R3 are notes for the architect, none blocks the story.