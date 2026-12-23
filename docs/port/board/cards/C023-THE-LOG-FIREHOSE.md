# C023 — The log firehose: the whole journal printed on every flag set and the debug lines of the scripts

Lane: work (the architect's fix, merged directly into main)
Area: D/A (host, the journal of the playthrough; the debug channels of the engine)
Status: shipped — the architect's fix (2026-12-17)
Card date: 2026-12-17, base: main 0187478

## The report

The operator (17.12.2026, 16:05 UTC / 19:05 MSK), after restarting the game:
the terminal is flooded with

    iteration 1166824 frame 58228: flag 293 = 1 (5244 flags set)
    iteration 1166836 frame 58228: flag 293 = 0 (5245 flags set)
    ...

flag 293 toggles every 6-12 iterations (flag 130 once); the operator's words:
"the cause of the fierce lags of the game is possibly this. it spams like this constantly. I
restarted the game and the lags seem to have stopped. I continue to observe."

## The facts (main 0187478)

1. **The whole journal on every flag set.** `host/linux/lol_host_linux.cpp:172-176`
   (`LinuxHost::onGameLog`): after `_progress.onGameLine(...)`, when
   `_progress.flags() != before`, it calls
   `fprintf(stderr, "progress: %s\n", _progress.journal().c_str())`.
   `ProgressTracker::journal()` (`host/linux/lol_progress_linux.cpp:153`)
   builds the header plus EVERY line since the start of the process
   (`iteration <i> frame <f>: flag <id> = <v> (<n> flags set)`). The game
   scripts call `olol_setGameFlag` (an EMC function,
   `lolcore/game/script/script_lol.cpp:324`) — the total stderr volume is
   O(n^2) in the number of flags; in the operator's run the journal had 5244
   lines (~60 B a line, ~310 KB per print).
2. **The debug lines of the scripts on stdout.** `lolcore/platform/lol_util.cpp:19-28`
   `logTo` does `fputs(line, stdout); fputs("\n", stdout); fflush(stdout);
   g_logSink(line)` on every call; `debugC`/`debug` (`:34-52`) go through
   it. `debugC` is called on every script opcode and every script function of
   the engine: the 43 000-iteration scenario of C019 prints 112 900
   `LoLEngine::olol...` lines (7 214 264 B) to stdout; the hot save of the
   field (`saves/lol.124`, 22 000 iterations) prints 9 892 lines (569 062 B).
3. **Why the restart helped:** the journal lives from the start of the
   process; after a restart it is empty, the print shrinks to a dozen bytes
   and grows again with the flags set.

## Reproduction headless (kit, 16:18 UTC)

`saves/lol.122, 123, 124, 128, 129, 130` copied to `/tmp/pl/C023/.../lol.000`
and loaded through the menu (the first commands of the input of
10-KIT-RECIPES §3): flag 293 toggles immediately after `level loaded: MINE1`.
On lol.124 at 22 000 iterations the base 669e1bfe prints 833 full journals
(348 194 journal lines, 20 318 280 B) to stderr in 30 s of wall clock.

## The fix (the architect, merged d6edd32)

1. `lolcore/platform/lol_util.cpp`: `debugPrints()` — the environment
   `LOL_DEBUG` (set and not starting with '0'), cached; `debugTo(fmt, va)` —
   prints the line to stdout + fflush only when `LOL_DEBUG` is on, always
   calls `g_logSink(line)`; `debugC`/`debug` call `debugTo`; `logTo`
   (logInfo/logWarning/logError/warning/error) is untouched.
2. `host/linux/lol_progress_linux.h/.cpp`: `std::string lastLine() const` —
   the last line of the journal as `iteration <i> frame <f>: <text>` ("" when
   empty); `journal()` and `--dump-progress` are untouched.
3. `host/linux/lol_host_linux.cpp` `onGameLog`: when a flag changed and
   `_traceInput` is set, it prints `progress: <lastLine()>` (one line); the
   whole journal is never built in the log path; without `--trace-input` no
   `progress:` line is printed at all.

## Acceptance (numbers, kit, 16:19-16:26 UTC)

Hot save `saves/lol.124` (copied to lol.000), input = the load + `wait 5000`
(22 000 iterations), 3 runs each interleaved base 669e1bfe / patched
(`/tmp/pl/C023/build/bin/lolcore`), `--content-scale=4`:

| | base (3 runs) | patched (3 runs) |
|---|---|---|
| stderr, B | 20 318 280 / 20 318 279 / 20 318 280 | 443 942 / 443 944 / 443 942 |
| stdout, B | 569 062 / 569 062 / 569 062 | 5 340 / 5 340 / 5 340 |
| `LoLEngine::olol` lines in stdout | 9 892 | 0 |
| `progress:` lines on stderr | 833 | 0 |
| journal lines on stderr | 348 194 | 0 |
| user CPU, s | 56.00 / 56.12 / 57.03 (median 56.12) | 61.91 / 54.44 / 53.94 (median 54.44) |
| system CPU, s | 0.37 / 0.39 / 0.40 | 0.41 / 0.34 / 0.38 |

- the journal of `--dump-progress` is byte-identical: sha256
  `7d6ee9c695a8bb26e6f12eddcbbbf60e2f01a4898556a56a0f380b327dfcb1df`,
  834 lines, last `iteration 21995 frame 6113: flag 293 = 0 (833 flags set)`,
  base and patched;
- the screenshot at 21 000 iterations is byte-identical: sha256
  `0fa9bca398483ca9047eb332fb54f1132d642708ceaae62444cbc3676dbdd5be` (BMP),
  base and patched;
- `--trace-input` (patched): 833 `progress:` lines, one per flag change, each
  `progress: iteration <i> frame <f>: flag 293 = <v> (<n> flags set)` — the
  last line only;
- `LOL_DEBUG=1` (patched): stdout 569 062 B, 9 892 `LoLEngine::olol` lines,
  identical to the base stdout after replacing the pointers `0x[0-9a-f]+`;
- the scenario of C019 (43 000 iterations, `/tmp/pl/C019/in.txt`): base stdout
  7 214 264 B / 112 900 `olol` lines, stderr 2 212 589 B / 1 `progress:` line
  -> patched stdout 5 340 B / 0, stderr 2 211 443 B / 0;
- `make -f lolcore/Makefile progress-check`: rc=0, the journal printed is
  identical to the base tree;
- `docs/port/acceptance/check_script_scenario.py <patched> . 30000 26000`:
  S1-S4 pass and the logs of the two runtimes match line for line until the
  destructor census: FAIL at `SCRIPTCENSUS: 0, 4` (EMC) vs `4, 0` (Lua) — the
  base 669e1bfe fails with the same values, so the failure is pre-existing on
  main and not a regression of this fix.

## What was not touched

`lolcore/game/` (the scripts and the calls of `debugC`), the gates, `logTo` and
the lines of the host log, the mixer, X11, the game data; the kit tree
(`lolcore/`, `host/`, `build-x4/`) is the operator's working state; the build
of the fix on the kit is `/tmp/pl/C023/build/bin/lolcore`.
