# C002 — The gates on a clean clone of the kit

Lane: work
Area: F acceptance
Status: backlog
Card date: 2026-12-17, base commit: e0392b3a (origin/main)

## Goal

The two gates `check_level_data.py` and `check_script_lua.py` were never run on the
kit (they need `game/_iso/DATA`, `port/data/` and `docs/port/scripts/`, which are not
in the repository). Make them a one-command green run on the kit from a CLEAN clone
of the repository and leave the recipe in `docs/port/acceptance/GATES-ON-THE-KIT.md`
with the measured numbers.

## Facts (measured on main at 2026-12-17)

- The gates read everything from a repo root: `tools/`, `port/data/*.json`,
  `docs/port/scripts/*.lua`, `game/_iso/DATA` (`check_level_data.py:47-91`,
  `check_script_lua.py:40-46`).
- The kit tree `/home/vaskes/loltest/LOL` is an old snapshot (HEAD W42.51) with the
  game data and the generated data; the repository is PUBLIC, a clone works from the
  kit without credentials.
- The architect's checked recipe (17.12) — results:
  `the levels: 29, the blocks: 29696, the wall types: 118784, past the table: 0`;
  `the scripts: 60, the animations of the walls: 25, the frames: 140, the calls
  without the frames: 0, the bad frames: 0`; `the check of the data of the levels: ok`;
  `the scripts: 60, the translated: 60`; `the check of the translation: ok`.

## Recipe (checked by the architect on 2026-12-17, on the kit)

    rm -rf /tmp/pl/C002/gate_repo
    git clone --depth 1 https://github.com/vaskes/LOL.git /tmp/pl/C002/gate_repo
    ln -sfn /home/vaskes/loltest/LOL/game /tmp/pl/C002/gate_repo/game
    cp -r /home/vaskes/loltest/LOL/port/data/. /tmp/pl/C002/gate_repo/port/data/
    mkdir -p /tmp/pl/C002/gate_repo/docs/port/scripts
    cp -r /home/vaskes/loltest/LOL/docs/port/scripts/. /tmp/pl/C002/gate_repo/docs/port/scripts/
    cd /tmp/pl/C002/gate_repo
    python3 docs/port/acceptance/check_level_data.py .
    python3 docs/port/acceptance/check_script_lua.py .

## Acceptance

- `docs/port/acceptance/GATES-ON-THE-KIT.md`: purpose, the commands, the tail lines
  of both gates with the numbers (exit codes 0), what is copied and why (the three
  trees that are not in the repository), the note that the clone is PUBLIC and needs
  no credentials.
- The report: the numbers table, the commands, files changed.
- If a gate fails on a clean clone, do not fix the gate: report the failure lines
  (the numbers) and the handover.

## Do not touch

- The gates themselves (`docs/port/acceptance/check_*.py`), `tools/`, `port/data/`
  of the repository, the kit tree, `saves/`.

## Parallel work card: your own worktree

Another worker (C001) owns `/workspace/lol` — do not edit or checkout there. Work in
your own git worktree:

    cd /workspace/lol && git fetch origin && git worktree add /workspace/wt-C002 -B card/C002 origin/main
    cd /workspace/wt-C002 && ... edit, test, commit ...
    git -C /workspace/wt-C002 push origin card/C002

## Deliverable

- branch `card/C002` pushed; `docs/port/board/reports/C002-REPORT.md`;
  `docs/port/acceptance/GATES-ON-THE-KIT.md`; do NOT edit docs/port/board/BOARD.md.
