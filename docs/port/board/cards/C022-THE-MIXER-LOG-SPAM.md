# C022 — The mixer log spam: the cumulative lostFrames counter printed every 64 steps forever

Lane: work (code: `host/linux/lol_mixer_linux.cpp`; branch `card/C022`)
Area: D (host sound)
Status: backlog (the operator's report of 17.12)
Card date: 2026-12-17, base: main 485a4e2

## The report

The operator (17.12.2026): "in the logs spam about fps" + the screenshot of the
terminal: `lolcore: the device did not take 46 frames of the sound` repeated
~50 times, then `lolcore: the device was recovered (code -32) at 3701005 ms`,
then the same line with 47 repeated.

## The facts (main 485a4e2)

- `host/linux/lol_mixer_linux.cpp`, the mix loop (around :1024-1029):
  `} else if (alsa.lostFrames > 0 && (steps % 64) == 0) fprintf(stderr,
  "lolcore: the device did not take %u frames of the sound\n", alsa.lostFrames);`
- `AlsaPcm::lostFrames` is a CUMULATIVE counter of failed `write()` calls
  (:264-330): `lostFrames++` once per step after 32 attempts of 2 ms without
  room in the device buffer, and once after a successful `pcmRecover`
  (`the device was recovered (code %d) at %u ms`, :266); it is never reset.
  Once it is > 0 the line is printed EVERY 64 mixer steps forever — 46, 46,
  46... — even though nothing new was lost;
- the message calls the counter "frames" though it counts steps of the mixer
  (every `write()` is `frames` samples, the step is ~46 ms);
- the log goes to stderr from the mixer thread (a separate thread: it keeps
  printing when the main thread is blocked, e.g. in the C021 freeze);
- the mixer pacing, the write/recover path and the audio dump must not change
  (the gate of W42.80: `--dump-audio` sha256 `e569ed67...`, 10584044 B, equal
  on win == lin == kit build-x4; the 600 s cap `3935cdba...`, 52920044 B).

## What to do

1. Report a loss only when the count changed since the last report: print the
   new loss (delta) and/or the total, with the correct unit (steps of the
   mixer and/or samples), one line per change (a rate limit is fine);
   when nothing new is lost nothing is printed. Keep the existing lines of
   the device closed/recovered, and make them follow the same rule if they
   repeat.
2. Keep the pacing/write/recover logic identical; the message format of the
   other mixer lines stays readable for the tools.
3. Verify: the audio dump of the documented scripted run is byte-identical
   (sha256 e569ed67...); a small test (or a simulation of the counter/format
   helper) shows 0 repeated lines with the same count; grep of the diff.

## Acceptance (numbers)

- the --dump-audio sha256 of the scripted run equals `e569ed67...` (10584044 B);
- the log of the run: the loss lines = the number of changes (0 on a clean
  run), no two consecutive lines with the same count; the unit named;
- the report `docs/port/board/reports/C022-REPORT.md` from TEMPLATE-REPORT.md:
  the cause with file:line, the diff summary, the numbers.

## What not to touch

`docs/port/board/BOARD.md`; `lolcore/`, `tools/`, `port/`, the other host
files; the game data; the kit tree's `lolcore/`, `host/`, `build-x4/` (work in
`/tmp/pl/C022/`); saves read-only; no game images/screenshots/saves in the
repository (numbers only); never push main, never merge.

## Deliverable

- the branch `card/C022` on top of main 485a4e2, pushed to origin (if the
  GitHub push is refused in the sandbox, push to the gitea
  `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the report);
- `docs/port/board/reports/C022-REPORT.md`;
- final message: 10 lines pointing to the report.
