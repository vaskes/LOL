# R013 — the review of C013 (the ScummVM oracle on Windows)

Verdict: **passed false**
Reviewer: the other Qwen worker, the other host (read-only review, 2026-12-17)
Base: branch `card/C013` at 0614999 (diff against main c85eaa26; c85eaa26
carries the Makefile of c41a910 — `git diff c41a910..c85eaa26 -- port/Makefile`
is empty)
Method: worktree `/workspace/wt-R013`; the tree copied to the kit at
`/tmp/pl/R013/src` (tar of `port README.md docs`); the kit data
`/home/vaskes/loltest/LOL`; the worker's own kit artifacts under
`/tmp/pl/C013` were used ONLY to attribute the report's numbers (they are
the output of an UNCOMMITTED build variant — see finding 1). Nothing was
fixed; nothing outside this report was edited.

## The verdict in one paragraph

The Linux side of C013 reproduces exactly from the committed tree (the
baseline frames, the sanity commands, the flags-identical Linux build). The
frame parity FAILS exactly as the report says — the finding is real and I
confirmed it on the worker's artifact. But the COMMITTED branch does not
build the Windows oracle at all: the documented cross-build command fails at
the link (rc=2, two classes of undefined references), and every Windows
number of the report (rc=0, 629 objects, the 82098805 B exe, the DLL
imports, the wine matrix) was measured on a kit-local Makefile variant that
is not committed anywhere on the branch and that differs from the committed
Makefile in exactly the three points that matter (`-lwinmm`, `windows.cpp`
in/out, the whole networking directory out vs the four curl files). The
report presents that variant's numbers as the branch's, and its §1/§2
description of the Makefile contradicts the committed Makefile. The card's
acceptance includes the frame parity and the build of the Windows oracle;
neither holds on the delivered branch. passed false.

## Findings

### 1. The committed tree does NOT link the Windows oracle (blocker)

Reproduced on the kit from a fresh tar copy of the branch (`/tmp/pl/R013/src`):

    make PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win -j32
    -> 627 objects compile (0 compile errors), then:
    collect2: error: ld returned 1 exit status
    make: *** [Makefile:144: build-win/bin/lolport.exe] Error 1   (rc=2)

Two independent causes, both created by the committed exclusion lists:

- (a) `base/plugins.o` has undefined references to `g_WINDOWS_type` /
  `g_WINDOWS_getObject`. They are referenced under `#if defined(WIN32)` at
  `base/plugins.cpp:113-116` (`LINK_PLUGIN(WINDOWS)`), and the build passes
  `-DWIN32` (`port/Makefile:44`). Their ONLY definition in the tree is
  `REGISTER_PLUGIN_STATIC(WINDOWS, PLUGIN_TYPE_MUSIC, WindowsMusicPlugin)`
  at the tail of `backends/midi/windows.cpp` — and the committed
  `WINDOWS_EXCLUDE_DIRS` excludes the WHOLE `src/backends/midi` directory
  (`port/Makefile:67`), windows.cpp included.
- (b) `backends/networking/http/{connectionmanager,httprequest,postrequest,
  sessionrequest}.o` have undefined references to
  `Common::Singleton<Networking::ConnectionManager>::makeInstance`
  (`common/singleton.h:83`) and to `Networking::NetworkReadStream::make`
  (`httprequest.cpp:40-43`). Both are defined only in the curl
  implementations, and the committed Makefile excludes exactly those four
  curl files (`port/Makefile:105-108`) while keeping the http files that
  reference them. The Makefile comment at `port/Makefile:94-95` ("the only
  references outside are the gui ones under USE_HTTP, which is off") is
  false: the references come from the http translation units that remain in
  the set.

### 2. The report's numbers belong to an UNCOMMITTED build variant

The worker's kit tree `/tmp/pl/C013/src/port/Makefile` (the one that built
the reported exe, still on the kit, exe dated Dec 17 17:54) differs from
the committed `port/Makefile` in exactly three points:

| point | kit variant (built, reported) | committed tree |
|---|---|---|
| libs | `LDLIBS ?= -lz -lwinmm` | `LDLIBS ?= -lz` (`Makefile:45`) |
| midi | `src/backends/midi` NOT excluded; the 11 platform drivers excluded as FILES (`alsa, camd, coreaudio, coremidi, dmedia, riscos, seq, sndio, stmidi, timidity, webmidi`) — `windows.cpp` STAYS | the WHOLE `src/backends/midi` dir excluded (`Makefile:67`) |
| networking | the WHOLE `src/backends/networking` dir excluded | only the 4 curl files excluded (`Makefile:105-108`) |

The kit variant links (windows.cpp provides `g_WINDOWS_*`, `-lwinmm`
satisfies `midiOut*` from `backends/midi/windows.cpp:72-108`, the whole
networking dir is out so no curl references remain). The committed tree
links neither half. No commit on the branch carries the variant: the midi
dir is excluded from the first Makefile commit (c647222d) to the last
(b72d7604), and `-lwinmm` never appears in any committed Makefile
(`git log -S winmm` over the branch is empty).

Consequently these report statements describe the variant, not the branch:

- report §1 "plus `-lwinmm` (the Windows MIDI driver)" — not in the
  committed Makefile.
- report §2 "the platform MIDI drivers … — `windows.cpp` stays" — the
  committed Makefile excludes windows.cpp with the whole dir. Its own
  rationale comment (`Makefile:53-54`, "windows.cpp itself needs the SDL
  win32 wrapper this tree does not carry") is stale: the wrapper IS in the
  tree (`port/src/backends/platform/sdl/win32/win32_wrapper.*`, added by
  this branch) and `windows.cpp:34` includes it.
- report §2 "the whole `backends/networking` … out" — the committed
  Makefile excludes only the four curl files.
- report "rc=0, 629 objects" — the committed tree compiles 627 and fails;
  the variant's obj dir holds 628 .o files (including orphans of earlier
  iterations). The exact 629 is not reproducible from any single state.
- report "binary 63443840 B" (Linux) — that is the VARIANT's binary
  (`/tmp/pl/C013/src/port/build/bin/lolport` = 63443840 B, verified); the
  committed tree builds 63443936 B (same sources, non-bit-reproducible
  build; not a parity metric).

### 3. The docs repeat the variant's build claim

`README.md` (the two-platforms table and the "Two front ends" paragraph),
`docs/port/FRAME-GATE.md` (the C013 note), `docs/port/context/10-KIT-RECIPES.md`
section 10, `docs/port/context/00-PORT-MAP.md` and
`docs/port/context/30-STATE-2026-12-17.md` all state that
`make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win`
cross-builds the exe (with the exe statistics of the variant). On the
committed tree the documented command fails (finding 1). The docs are
honest that the frame parity is an open finding; the build claim does not
hold for the delivered branch.

### 4. The Linux side reproduces exactly from the committed tree

`make -j32` in `/tmp/pl/R013/src/port` → rc=0 (686 objects). Runs from
`/home/vaskes/loltest/LOL`:

- N=600, two runs: rc=0, 192054 B, sha256
  `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` twice —
  equal to the architect's baseline.
- N=1200: rc=0, sha256
  `295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3` — equal.
- N=1000000: `timeout 20` → rc=124 (the Linux engine does not self-exit).
- `--list-containers`: 210 lines. `--check-index`: rc=1,
  `containers: 210, members: 2375, present: 2344, missing: 31, size mismatches: 0`.

Flags-identical to main: the Linux branch of the Makefile is textually
unchanged from the base (the diff shows only additions inside the
`ifeq ($(PLATFORM),windows)` arm; `LDFLAGS ?=` and `TARGET` added, the
CXXFLAGS/LDLIBS/SRCS selection untouched), and the measured frames equal the
baseline — the oracle of the branch is the oracle of main on Linux.

### 5. The FINDING is real — confirmed on the worker's artifact

The variant's exe `/tmp/pl/C013/src/port/build-win/bin/lolport.exe`
(82098805 B) verified: `PE32+ executable for MS Windows 5.02 (console),
x86-64, 18 sections`, `objdump -f` = `pei-x86-64`, `objdump -p` DLL imports
= KERNEL32.dll, msvcrt.dll, WINMM.dll only — the report's exe statistics are
true OF THE VARIANT. Under wine64 (`WINEPREFIX=/tmp/pl/wineprefix`,
`WINEDEBUG=-all`, kit data):

- N=100, 300, 600, 1200, 1000000: ALL rc=0, ALL 192054 B, ALL sha256
  `295b821d897c3c0e70554d347fbc29f7fbd498fb163287c9fe6e1e2ee5dedde3` — the
  same frame at every limit, equal to the Linux frame at N=1200, NOT the
  Linux N=600 frame. No `engine exited:` line in any log → the engine leaves
  `runGame()` with `kNoError` before the limit and the dump is taken
  post-return (`port/src/port/main.cpp:305-314`). The finding is described
  truthfully.
- `--list-containers`: 210 lines, equal to the Linux output after the CRLF
  normalisation. `--check-index`: equal, rc=1, the same counters.
- The engine-data log route is the same shim printf on both platforms
  (`port/src/port/engine_data.cpp:102-103`); the lines are equal
  (`extrapath set to '/home/vaskes/loltest/LOL/port/data'`, CRLF only on
  the wine side).

But none of this is reproducible from the committed branch (finding 1): the
artifact is the output of an uncommitted source set.

### 6. The shim (`port/src/port/`) — sound, with notes

- QPC clock (`system.cpp:27-41`): `QueryPerformanceCounter` — monotonic on
  Windows; the frequency is re-queried on every `getMillis` call (minor
  inefficiency, not a bug); `_startTime` set in `initTime`;
  `(now - _startTime) * 1000 / freq` in uint64 — no overflow at any run
  length; the uint32 wrap matches the POSIX path's semantics. Under
  `--virtual-clock` `getMillis` returns `virtualMillis()` before the clock
  path (`system.cpp:206-207`) — the frames do not depend on it.
- `Sleep(msecs)` (`system.cpp:231-233`): under the virtual clock
  `delayMillis` returns at `system.cpp:227-229` before `Sleep`. OK.
- `localtime` (not `_r`): non-reentrant; the oracle is single-threaded; the
  code comment says so. OK.
- `GetModuleFileNameA` (`engine_data.cpp:59-69`): the ANSI form — a non-ASCII
  exe path is converted through the active ANSI code page (unmappable
  characters become `?`), which would break the port-root fallback; the card
  suggested `GetModuleFileNameW`/`_pgmptr`. The kit path is ASCII, so the
  measurements are unaffected, and the fallback only matters when `--path`
  is absent. Note, not a blocker.
- Saves dir (`system.cpp:165-176`): `GetTempPathA` + trailing-separator
  strip + `\lolport-saves`; on failure the fallback is `.\lolport-saves`
  (relative) — acceptable. `PortSaveFileManager` joins names with `/`
  (`system.cpp:95,105`); mixed separators are tolerated by the Win32 API.
- Default screenshot: relative `last_screen.bmp` (`main.cpp:65`). OK.
- `stat`/`remove` unchanged (MinGW provides them); the shim calls no
  `mkdir`.
- "the Linux paths byte-for-byte unchanged" (report §4): one exception —
  `struct tm lt = {};` in `getTimeAndDate` sits OUTSIDE the `#ifdef _WIN32`
  and also applies to the Linux build (zero-init instead of uninitialized;
  behaviour-neutral, the measured frames are identical). Minor inaccuracy in
  the report's wording.

### 7. The upstream files are clean

`backends/fs/windows/windows-fs.{h,cpp}` and `windows-fs-factory.{h,cpp}`
are BYTE-IDENTICAL to the kit's `/opt/lol/scummvm-2026.4.0` (diff empty).
`backends/platform/sdl/win32/win32_wrapper.{h,cpp}` differ from upstream
only by the added `#if defined(WIN32)` guard and the port note — within the
card's allowance ("only an added guard/doc note is acceptable"). The guard
keeps the Linux all-src compile empty. `backends/fs/stdiostream.cpp` is
unchanged by the branch; its `WIN32` paths (`Win32::moveFile`,
`stdiostream.cpp:78-79`) are exactly why the wrapper is needed, and it
compiles on Linux (the build of finding 4).

### 8. The report's "ruled out" claims — spot-checked

- MIDI auto selection: `audio/null.cpp` registers the AUTO and NULL music
  plugins unconditionally (`null.cpp:62-64`, device id `auto` at
  `null.cpp:49`) — the AUTO plugin is present and selected on both
  platforms. BUT "the Windows MIDI plugin stays in the list but is not
  selected" is FALSE for the committed tree (windows.cpp is excluded — the
  plugin is not in the list at all); it is true for the measured variant.
  The conclusion (MIDI selection is not the cause) holds for the measured
  build; the report's "not yet tried: a build without
  `backends/midi/windows.cpp`" is already the committed state (stale).
- No `_WIN32`/`WIN32` branches in `engines/kyra/**`: verified — 0 matches
  in the tree. Correct.
- The virtual clock: `PortEventSource::advanceVirtualTime`
  (`system.h:61`), no wall clock involved. Correct.
- The engine-data log route: verified on both platforms (finding 5).

### 9. Hygiene

The branch touches only `port/`, `README.md` and `docs/port/**` (17 files,
+1316/−18). `lolcore/`, `host/`, `tools/`, `docs/port/board/BOARD.md`,
`docs/port/scripts/`, `port/data/` are untouched (`git diff --stat` over
them is empty). No game images/screenshots/saves in the diff — numbers
only. BOARD.md not touched.

## Expected vs measured

| what | expected (card/report) | measured, committed tree (/tmp/pl/R013/src) | measured, kit variant artifact (/tmp/pl/C013) |
|---|---|---|---|
| Linux build | rc=0 | rc=0, 686 objects, 63443936 B | rc=0, binary 63443840 B (= the report's number) |
| Linux N=600 | 071055dd…, 192054 B, two runs equal | equal, two runs equal, rc=0 | — |
| Linux N=1200 | 295b821d… | equal, rc=0 | — |
| Linux N=1000000 | timeout 20 → rc=124 | rc=124 | — |
| Linux --list-containers | 210 lines | 210 lines | — |
| Linux --check-index | rc=1, 210/2375/2344/31/0 | rc=1, equal | — |
| Windows build | rc=0, 629 objects | **rc=2, link fails, 627 objects** | rc=0 (report); obj dir holds 628 .o |
| exe format | PE32+ x86-64, pei-x86-64, static | n/a — no exe produced | PE32+ x86-64, 18 sections, pei-x86-64, static |
| DLL imports | KERNEL32/msvcrt/WINMM only | n/a | KERNEL32.dll, msvcrt.dll, WINMM.dll — equal |
| wine N=600 | 071055dd… (= Linux) | n/a — no exe | **295b821d… — NOT equal (the finding), confirmed** |
| wine N=100/300/600/1200/1000000 | all 295b821d… | n/a | all five 295b821d…, all rc=0, no engine-exited line |
| wine --list-containers | 210 lines equal after CRLF | n/a | 210 lines, equal |
| wine --check-index | equal, rc=1 | n/a | equal: 210/2375/2344/31/0, rc=1 |
| wine run wall time | win ~0.116 s | не мерил | — |

## Opinion on the early exit (a finding, NOT a fix)

The exit is state-correlated, not limit-correlated: every limit gives the
identical BMP — the late frozen state the Linux engine reaches at N≥1200 —
with rc=0 and `kNoError`, while the Linux engine keeps looping at the same
state forever (rc=124). So the Windows engine's main loop is terminated
normally AT a game state where Linux keeps running; the frame-limit
mechanism itself is not what fires (otherwise N would matter).

Most likely cause, in order:

1. The winmm MIDI path. The WINDOWS static plugin (`backends/midi/windows.cpp`)
   is the one static registration the Windows build carries that the Linux
   build does not (the report's own observation). MIDI initialisation is
   state-triggered (scene/music changes), which matches the
   state-correlated exit; wine64's winmm (`midiOutOpen`,
   `midiOutGetNumDevs`) is only partially implemented, and a failed device
   operation at the first music-bearing state could drive an engine shutdown
   path that returns `kNoError`. The report's own "not yet tried" list
   agrees this is the first thing to test.
2. The Windows file layer. `stdiostream.cpp` under `WIN32` takes a different
   path (`Win32::moveFile`, `_wfopen`), and the saves live under
   `%TEMP%\lolport-saves` (a wine path translation layer). A specific
   operation at that state (a move/rename or a save/config write) could
   diverge; `--list-containers`/`--check-index` do NOT exercise the
   move/rename/save paths, so their equality does not rule this out.
3. Unlikely: the clock (the virtual clock excludes the wall clock), engine
   platform branches (none in `engines/kyra/**`), the keymap (no keys
   pressed).

Next experiments, in order (for the next card, not done here):

1. Land a Windows source set that LINKS (the kit variant's lists, or an
   equivalent: keep windows.cpp + `-lwinmm` and exclude the whole
   networking dir, or also exclude the http refs) — without this no Windows
   number is reproducible from the branch; then re-run the wine matrix on
   the committed tree to confirm the finding persists.
2. A variant build WITHOUT `backends/midi/windows.cpp`: if the exe then runs
   to the frame limits under wine, the winmm plugin is the cause.
3. A trace at the `runGame()` return site under wine (print the condition
   that ended the loop — event, quit flag, scene state): the decisive
   measurement.
4. The `--dump-member` stream comparison between the two platforms (the
   report's third untried item) to rule out a data divergence.
5. `WINEDEBUG=+winmm` (or `+midi`) around the exit to see the winmm calls.

## What was NOT checked

- The wine wall-time numbers (win 0.116 s / lin 0.024 s) — не мерил.
- The `lolcore` regression builds (`make -f lolcore/Makefile … all`,
  `tools/build_windows.sh --no-dist`) — not run (the report says the same,
  "said, not measured"; the branch touches only `port/`).
- The exact composition of the variant's "629 objects" — the obj dir holds
  628 .o files including orphans of earlier iterations; the count is not
  reproducible from any single state.

## Push

The GitHub push from the sandbox is refused (`git push origin card/R013` ->
"fatal: could not read Username for 'https://github.com'" — no credential,
as with C013). Per the card, the branch is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git`: `card/R013 -> card/R013`
(new branch, commits 06149999 + 87b6dac6 + the push-note fix-up). The
architect integrates via GitHub/Gitea as usual.
