# R013 — The review of C013 (the ScummVM oracle on Windows) (read only)

Lane: read (review)
Area: F acceptance / D host
Status: in review (the other Qwen, the other host)
Card date: 2026-12-17, base: the branch `card/C013` at 0614999 (diff against main c85eaa26)

## Goal

The independent review of C013 by the other Qwen worker (the other host): read the diff
of the branch `card/C013` against `c85eaa26` (`git diff c85eaa26..0614999`), reproduce
on the kit the numbers of the report `docs/port/board/reports/C013-REPORT.md`, judge the
code of the Windows port of the ScummVM oracle `port/` and the honesty of the report.
The reviewer does NOT fix the code, does NOT edit the board, does NOT merge.

## Read first (only this)

- `docs/port/board/README.md` (the review policy), `docs/port/board/TRIAGE.md`
- `docs/port/board/cards/C013-THE-SCUMMVM-ORACLE-ON-WINDOWS.md` (the acceptance)
- `docs/port/board/reports/C013-REPORT.md` (the numbers to re-reproduce)
- `docs/port/FRAME-GATE.md`, `README.md` (the two-platforms section),
  `docs/port/context/10-KIT-RECIPES.md` section 10, `00-PORT-MAP.md`,
  `30-STATE-2026-12-17.md` (as changed by the branch)

## What to check

- the code of the diff: `port/Makefile` (`PLATFORM ?= linux`, `CROSS ?=`, `BUILD ?=`;
  the Linux default must keep the same sources, flags and libs — check that the Linux
  build of the branch is flag-identical to main c41a910 for the oracle; the Windows
  source set: are the exclusions justified, is anything the oracle needs excluded but
  unreferenced; `-DWIN32`, no `-DPOSIX -DUNIX`, `USE_*` off, `-static*`, `-lz -lwinmm`);
  the shim `port/src/port/` (`#ifdef _WIN32` paths: QueryPerformanceCounter — is it
  monotonic, the frequency, the first call; `Sleep`; `localtime`; `GetModuleFileNameA` —
  a non-ASCII kit path; `%TEMP%\lolport-saves`; the default screenshot path relative;
  `stat/remove/mkdir`; the Linux paths unchanged byte for byte); the two upstream
  ScummVM 2026.4.0 files (`backends/fs/windows/windows-fs*`,
  `backends/platform/sdl/win32/win32_wrapper*`) — diff them against the kit's
  `/opt/lol/scummvm-2026.4.0` (only an added guard/doc note is acceptable);
  `port/src/backends/fs/stdiostream.cpp` unchanged and compiling on Linux;
- the numbers on the kit (your own copy `/tmp/pl/R013/src`; NEVER overwrite the kit's
  `lolcore/`, `host/`, `build-x4/`, `port/src`): the Linux oracle build rc=0, N=600
  `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` (192 054 B, two runs
  equal), N=1200 `295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3`;
  the Windows oracle build rc=0 (629 objects), `lolport.exe` PE32+ x86-64 `pei-x86-64`
  static, DLL imports KERNEL32.dll/msvcrt.dll/WINMM.dll only; under `wine64`
  (`WINEPREFIX=/tmp/pl/R013/wineprefix` or `/tmp/pl/wineprefix`): the FINDING — N=600
  gives `295b821d…` not `071055dd…`, and N=100/300/600/1200/1000000 all give
  `295b821d…`; the Linux N=1000000 under `timeout 20` rc=124; `--list-containers` 210
  lines equal after the CRLF normalisation; `--check-index` equal (210 containers, 2375
  members, 2344 present, 31 missing, 0 size mismatches, rc=1); the report's numbers
  against the measured;
- the report's claims: is the "ruled out" list correct (spot-check MIDI selection, the
  `_WIN32`/`WIN32` branches in `engines/kyra/**`, the engine-data log route); is the
  finding described truthfully (the engine leaves `runGame()` with `kNoError` at every
  limit; no `engine exited:` line; the dump is post-return);
- the docs: the statements of README/10-KIT-RECIPES section 10/00-PORT-MAP/30-STATE/
  FRAME-GATE against the measured numbers; no game data/screenshots/saves in the diff;
  `lolcore/`, `host/`, `tools/` not touched by the branch; BOARD.md not touched by the
  worker;
- the verdict: the card's acceptance includes the frame parity; the parity FAILS. Judge
  whether the card can pass (it cannot, as delivered) and write `passed false` unless
  you find the acceptance met; also your reasoned opinion on the most likely cause of
  the early exit and the next experiment (as a finding, not a fix).

## Verdict

passed true / false, the findings with the evidence (file:line or the number), the table
expected vs measured; the report `docs/port/board/reports/R013-REVIEW.md`; commit on
`card/R013`, push (GitHub; if the push is refused in the sandbox, push to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` and say so in the report); no fixes.

## What not to touch

- READ ONLY: edit nothing except `docs/port/board/reports/R013-REVIEW.md`; do NOT edit
  BOARD.md, do NOT change the code, do NOT merge, do NOT push main; no game
  images/screenshots/saves in the repository (numbers only).
