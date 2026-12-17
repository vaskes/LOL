# C002 — the report

Status: delivered
Branch: card/C002, commit 28ef5087 (the acceptance doc; this report is the head of the branch)
Date: 2026-12-17

## What was done

- A clean clone of the PUBLIC repository on the kit (`git clone --depth 1
  https://github.com/vaskes/LOL.git /tmp/pl/C002/gate_repo`, HEAD
  223089846ad1453266363a5bea215acdb2eb4b87 — main of 2026-12-17); no credentials
  needed.
- The three trees the gates need but the repository does not hold were assembled
  next to the clone, the kit tree itself untouched: `game` symlinked from the kit,
  `port/data/.` (18 files) and `docs/port/scripts/.` (63 files) copied from the kit.
- Both gates run on the clean clone: `check_level_data.py .` exit 0,
  `check_script_lua.py .` exit 0. Every number is equal to the number of the card.
  Nothing was fixed — the gates passed as they are.
- The recipe and the measured tails are written in
  `docs/port/acceptance/GATES-ON-THE-KIT.md`.

## The numbers

| what | expected | measured |
|------|----------|----------|
| gate 1 exit code | 0 | 0 |
| the levels | 29 | 29 |
| the blocks | 29696 | 29696 |
| the wall types | 118784 | 118784 |
| past the table | 0 | 0 |
| the animations of the walls | 25 | 25 |
| the frames | 140 | 140 |
| the calls without the frames | 0 | 0 |
| the bad frames | 0 | 0 |
| gate 2 exit code | 0 | 0 |
| the scripts | 60 | 60 |
| the translated | 60 | 60 |
| the clone HEAD | card base e0392b3a | 223089846ad (main moved; the numbers did not change) |
| the log of the gate 1 | — | 35 lines |
| the log of the gate 2 | — | 63 lines |

## The commands that reproduce

    rm -rf /tmp/pl/C002/gate_repo
    git clone --depth 1 https://github.com/vaskes/LOL.git /tmp/pl/C002/gate_repo
    ln -sfn /home/vaskes/loltest/LOL/game /tmp/pl/C002/gate_repo/game
    cp -r /home/vaskes/loltest/LOL/port/data/. /tmp/pl/C002/gate_repo/port/data/
    mkdir -p /tmp/pl/C002/gate_repo/docs/port/scripts
    cp -r /home/vaskes/loltest/LOL/docs/port/scripts/. /tmp/pl/C002/gate_repo/docs/port/scripts/
    cd /tmp/pl/C002/gate_repo
    python3 docs/port/acceptance/check_level_data.py .
    python3 docs/port/acceptance/check_script_lua.py .

## The files changed

- `docs/port/acceptance/GATES-ON-THE-KIT.md` (new, 69 lines): purpose, commands,
  the measured tails with the exit codes, what is copied and why, the note that
  the clone is public.
- `docs/port/board/reports/C002-REPORT.md` (this file).

Not touched: the gates (`docs/port/acceptance/check_*.py`), `tools/`,
`port/data/` of the repository, the kit tree (read-only), `saves/`, BOARD.md.

## The verdict / the finding

The two gates are a one-command green run on the kit from a clean clone of the
public repository: the block above is the whole recipe (9 commands, no
credentials). The measured numbers are equal to the numbers the architect checked
on 2026-12-17. The recipe is documented in `docs/port/acceptance/GATES-ON-THE-KIT.md`.

## Open questions and next steps

- None. The card base (e0392b3a) differs from the main of the run (223089846ad,
  the board commits of 2026-12-17); the numbers are equal, this is noted in the
  acceptance doc.