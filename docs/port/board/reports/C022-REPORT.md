# C022 — the report

Status: delivered
Branch: card/C022, commit 31d2dccb (code) + the report commit
Date: 2026-12-17
Base: origin/main 01874786 (the card names base 485a4e2; 01874786 is the
docs-only CHANGELOG of W42.82 on top of it — `git merge-base --is-ancestor
485a4e2 HEAD` true; the mixer source is the one of 485a4e2)

## What was done

The cause, with the call site (before the fix):

- `host/linux/lol_mixer_linux.cpp:1027-1029` (the mix loop):
  `} else if (alsa.lostFrames > 0 && (steps % 64) == 0) fprintf(stderr,
  "lolcore: the device did not take %u frames of the sound\n",
  alsa.lostFrames);` — the CUMULATIVE counter printed every 64 mixer
  steps forever once it is > 0.
- `AlsaPcm::lostFrames` (`:269` after a successful `pcmRecover`, `:280`
  after 32 attempts of 2 ms without room, member at `:306`) counts
  STEPS OF THE MIXER (one `write()` per step, ~46 ms), never reset — so
  the operator's screenshot (`46` ~50 times, then `47`) is the same
  number reprinted, and the unit in the message ("frames") is wrong.

The fix (one file, the log path only):

- a local `reportedLostSteps` (next to `soundErrorShown`, the same
  "print once per change" pattern the file already uses for the missing
  device);
- the condition is now `alsa.lostFrames != reportedLostSteps`: one line
  per change of the counter, carrying the delta and the total in the
  right unit and the time: `lolcore: the device did not take %u more
  steps of the sound (%u in total) at %u ms`. When nothing new is lost
  nothing is printed;
- the doc comment of `lostFrames` corrected (steps, not frames);
- the pacing, the write/recover path, the device closed/recovered lines
  and the dump are UNCHANGED. The closed/recovered lines need no change:
  they are event-driven, not periodic — `the device was recovered` prints
  once per real `pcmRecover` event, `the device was closed for %u ms`
  once per device-loss cycle, so they never repeat with the same count.

## The numbers

| what | expected | measured |
|------|----------|----------|
| --dump-audio sha256 of the scripted run (kit, portal scenario, 50000 it) | `e569ed67…`, 10584044 B | `e569ed6797a387ba82b905b80601e4bc551e1f6cf2d4fee798ba309e18f67e05`, 10584044 bytes, rc=0 |
| loss lines in the run log | 0 on a clean run | `grep -c "did not take" run.log` = 0 (also 0 for `steps of the sound`); the mixer lines present: `the mixer plays at 44100 Hz`, `the mixer is on the virtual clock…` |
| the rule, simulation (20000 steps, 6 losses: steps 10, 250, 251, 900, 901, 902) | 1 line per change, 0 repeats | OLD rule: 312 lines, 309 consecutive same-count repeats; NEW rule: 6 lines for 6 changes, 0 consecutive same count, 0 same text — verdict PASS, rc=0 |
| build of the branch tree (kit, `/tmp/pl/C022/src`, BUILD=build-lin -j16) | rc=0, no errors | the link step done, `build-lin/bin/lolcore` 28416720 bytes; the 3 `error`-matching log lines are function signatures in warning contexts (`ReadSaveHeaderError`, `lol::Error`), 0 build errors |
| the mixer source on the kit vs the worktree | identical | `diff` empty (MIXER_IDENTICAL) |
| save / input | the C011 ones | `lol.000` md5 `3ffb104d511be191a4a43809e230e936` (= the C011 copy of `saves/lol.101`), `in_map.txt` md5 `c49ef792dd94f1c6874b38acc5be5236` (the C007 portal input) |
| `git diff --stat` vs the base | the mixer + the report only | `host/linux/lol_mixer_linux.cpp`: 1 file, 21 insertions, 4 deletions (+ the report) |

The run log is 272965 lines; the run wrote no device line (the scripted
run is on the virtual clock — the device is not opened, the loss path is
not exercised at run time; the rule is verified by the simulation above).
The run durations were not measured per run.

## The commands that reproduce

    cd /workspace/wt-C022                                # the card/C022 worktree
    tar czf - lolcore host | ssh llmhost1 'rm -rf /tmp/pl/C022/src && mkdir -p /tmp/pl/C022/src && tar xzf - -C /tmp/pl/C022/src'
    ssh llmhost1 'cd /tmp/pl/C022/src && (nohup make -f lolcore/Makefile BUILD=build-lin -j16 all > /tmp/pl/C022/build.log 2>&1 &)'   # poll until the binary exists
    ssh llmhost1 'cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C022/sv/lol.000 && cp /tmp/pl/C007/in_map.txt /tmp/pl/C022/'
    # the run script /tmp/pl/C022/run.sh (nohup + poll /tmp/pl/C022/run.rc):
    #   cd /home/vaskes/loltest/LOL
    #   LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv \
    #   /tmp/pl/C022/src/build-lin/bin/lolcore --path=. --lang=en --virtual-clock \
    #     --no-wide --content-scale=4 --saves=/tmp/pl/C022/sv \
    #     --input=/tmp/pl/C022/in_map.txt --quit-iterations=50000 \
    #     --screenshot-iteration=48000 --dump-audio=/tmp/pl/C022/lin.wav
    ssh llmhost1 'cat /tmp/pl/C022/run.rc; sha256sum /tmp/pl/C022/lin.wav; grep -c "did not take" /tmp/pl/C022/run.log'
    # the rule simulation (outside the repository, sandbox /workspace/sim-C022/):
    g++ -O2 -std=c++17 -o sim_lost_report sim_lost_report.cpp && ./sim_lost_report   # PASS

## The files changed

    host/linux/lol_mixer_linux.cpp        (21 insertions, 4 deletions:
                                          the report line, the local
                                          reportedLostSteps, the comment)
    docs/port/board/reports/C022-REPORT.md (new)

Nothing else: `BOARD.md` untouched; `host/windows/`, `lolcore/`, `tools/`,
`port/`, the game data, `docs/port/scripts/` untouched; the kit tree's
`lolcore/`/`host/`/`build-x4/` untouched (the build ran in
`/tmp/pl/C022/src`); the saves read-only (the copy `/tmp/pl/C022/sv/lol.000`);
no game images/screenshots/saves in the repository.

## The verdict / the finding

The card's acceptance passes: the dump of the scripted run is byte-identical
to the W42.80 gate (`e569ed67…`, 10584044 B, rc=0), the run log carries 0
loss lines (a clean run prints nothing), and the simulation of the rule
shows 0 repeated lines with the same count (6 lines for 6 changes) where
the old rule printed 312 lines with 309 consecutive repeats of the same
count — the operator's spam reproduced and removed.

Findings:

1. **The Windows mixer carries the same pattern**:
   `host/windows/lol_mixer_windows.cpp:791-793` prints the cumulative
   `wave.lostFrames` under the same `> 0 && (steps % 64) == 0` condition.
   It is out of scope here (the card names the Linux file only; "the other
   host files" are in the do-not-touch list). A card for the Windows side
   is the next step if the architect wants it.
2. The scripted (virtual-clock) run never opens the device, so the new
   line is not exercised at run time on the kit; the behaviour is verified
   by the simulation of the rule (both rules reimplemented verbatim) and
   by the unchanged pacing/write/recover path (the diff touches the log
   statement only).

## Open questions and next steps

- A card for the Windows mixer (finding 1): the same fix, the same gate
  (the wine dump of the C011 recipe).
- A wall-clock run that reaches a real ALSA device would exercise the new
  line at run time; the kit has no interactive session here (the C011
  wall-smoke finding 2: the intro eats the iteration budget).
- The push: GitHub refuses the sandbox credentials (as in C009/C011): the
  branch is pushed to `http://192.168.10.6:3000/vaskes/LOL.git` (gitea).