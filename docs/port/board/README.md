# The board of the port

The work of the port is a pipeline of cards. One card = one self-contained task for
one fresh session of the worker (the Hermes agent profile `lands-of-lore-port`, a
delegated session on Qwen4-35B-A3B). The worker does not need the whole project in
its head: every card names the files to read, the recipe to run and the numbers to
report.

## Roles

- **Architect** (Mavis): keeps the whole context that one chat cannot hold; breaks
  the work into cards; writes the context packs (docs/port/context/); is the only
  integrator: reviews every delivery, reproduces the numbers, merges to main, writes
  the wave note (docs/port/notes/W42.XX-*.md) and the CHANGELOG, pushes GitHub and
  Gitea.
- **Worker** (Hermes profile lands-of-lore-port, one fresh session per card): reads
  the card and the files it names, does the work, commits to `card/<ID>`, pushes the
  branch to GitHub, writes the report, updates the board. Never pushes main, never
  merges, never accepts its own work.
- **Operator**: dispatches the worker (or the architect launches it), plays the
  game, approves the waves, owns the kit.

## Lifecycle

    backlog -> assigned -> in_progress -> delivered -> verified | rejected -> shipped

- **assigned**: BOARD.md names the card and the lane; the session is launched.
- **delivered**: branch `card/<ID>` is pushed; report
  `docs/port/board/reports/<ID>-REPORT.md` is committed; the BOARD.md row says
  delivered with the commit and the date.
- **verified**: the architect reproduced the numbers of the report.
- **shipped**: merged into main with the wave note and the CHANGELOG.
- **rejected** / **handover**: the architect opens a new card with the reasons or the
  next step; a card is never re-scoped in place.

## Lanes

- **work**: edits the repository and/or runs the kit. Only ONE work card at a time
  may own the main worker tree `/workspace/lol` (one git working tree, one sandbox:
  two writers collide). A PARALLEL work card (a second worker at the same time) runs
  in its own git worktree and the card says so:

      cd /workspace/lol && git fetch origin && git worktree add /workspace/wt/<ID> -B card/<ID> origin/main
      # work in /workspace/wt/<ID>; push: git -C /workspace/wt/<ID> push origin card/<ID>

  A card that does not name a worktree starts like this in `/workspace/lol`:

      cd /workspace/lol && git fetch origin && git checkout -B card/<ID> origin/main

- **read**: investigation only, no repository edits (except the report and the board
  row). It may run in parallel with a work card; it must not `git checkout` in
  `/workspace/lol` — if it needs another commit, clone to /tmp on the kit or use a
  `git worktree` under its own /tmp dir.

The kit `llmhost1:/home/vaskes/loltest/LOL` is shared by all cards: every card works
in its own `/tmp/pl/<ID>/`, copies saves there (`cp saves/lol.NNN /tmp/pl/<ID>/lol.000`),
never edits `saves/lol.100..119`, never reverts the local edits of the kit tree, and
leaves the kit binary complete if it rebuilds it.

## The worker does, in this order

1. Read this file, the card, and only the context files the card names (see
   `docs/port/context/`). Do not study the whole codebase.
2. Work inside the card Scope / Do not touch.
3. Commit on `card/<ID>` in small commits: English, one line, with the measured
   numbers, ending `(Hermes, YYYY-MM-DD)`. Push the branch: `git push origin card/<ID>`.
4. Write `docs/port/board/reports/<ID>-REPORT.md` from TEMPLATE-REPORT.md. Do NOT edit
   `docs/port/board/BOARD.md`: the board rows are the architect's (two workers editing
   the same table gives merge conflicts; the architect moves the row on delivery).
5. Final message: 10 lines that point to the report (no logs).
6. Budget: the architect launches with `--run-budget` and `--max-turns`. When the
   budget is nearly gone and the card is not done: commit what works, write
   `docs/port/board/reports/<ID>-HANDOVER.md` (what is done, what was tried, why it
   failed, the exact next command), set the row to handover, push, stop. A clean
   handover is a success; a silent unfinished session is a failure.

## The card promises

- One goal and one measurable acceptance.
- A checked recipe when one exists (exact commands, exact save, exact clicks, exact
  expected lines) — the worker executes, it does not design.
- 2-4 entry points (file:line) and the context file to read.
- An explicit Do not touch.
- The report fields the architect will verify.
- Every number is measured on main of the card date.

## The launch prompt (what the architect sends as the first user message)

    You are the worker of the Lands Of Lore port: ONE card, ONE fresh session.
    Repository: /workspace/lol (origin GitHub). Kit: ssh llmhost1, /home/vaskes/loltest/LOL.
    Read docs/port/board/README.md and the card docs/port/board/cards/<ID>-<name>.md.
    Start: cd /workspace/lol && git fetch origin && git checkout -B card/<ID> origin/main
    Then read ONLY the files the card names; do the card; commit; push the branch;
    write docs/port/board/reports/<ID>-REPORT.md (do not edit BOARD.md). Budget: <N> minutes.

## The launch (how the architect starts a worker; the session MUST be visible in the UI)

The worker session is created through the Hermes gateway of the profile
`lands-of-lore-port`, so it is listed in the Hermes webapp together with the
operator's chats (a `local-` session, cwd /workspace, the model qwen4-35b-a3b, the
title `Worker <ID> — <the card>`): gateway RPC `session.create` (cwd, title, model,
provider, source=tui, follow_profile_config=False, yolo=True, accept_hooks=True,
run_budget, max_turns) -> `session.resume` -> `prompt.submit` (session_id, text, submission_id).

A `hermes chat --query-file` run creates `source=oneshot`: such a session is NOT
listed in the UI (INTERNAL_LISTING_SOURCES) and dies with the next restart — never
use it for a worker.

## Review policy (who checks a delivery; who accepts)

- The worker never accepts its own work.
- A CODE card (the branch changes `lolcore/`, `host/`, `tools/`): the review is done
  by the OTHER Qwen worker — the other host (a `Qwen4@llmhost1` reviewer checks a
  `Qwen4@workstation` delivery and vice versa) — in a read card `R<ID>`: the reviewer
  fetches the branch, reads the diff, runs the card's repro numbers on the kit and
  writes the verdict and the findings with evidence into
  `docs/port/board/reports/R<ID>-REVIEW.md`; it never fixes the code itself.
- A verify/read card and a docs card: the architect accepts by the numbers (the
  commands and the numbers of the report reproduced by the architect).
- The architect's own code review is a MILESTONE gate only (the wave closes: the
  merged result, the regressions, the gates) — never a per-commit review. The token
  budget of the architect is the scarce resource.
- A real finding of the reviewer becomes a fix in the same branch (the author
  worker) or a new card; the architect decides which.

## Non-negotiables

- No game assets under copyright in the repository: no screenshots of the game, no
  extracted files (.PAK/.SHP/.WSA/.CPS/.COL/.WAV), no saves. Numbers and text only.
  A PNG made by the port for diagnosis stays in /tmp/pl/<ID> on the kit, or outside
  the repository in the sandbox.
- The repository is the product; the kit is the test bench.
- The pack is the priority: the true-colour RGBA path (`--content-scale=4`,
  `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`); the 8-bit path is legacy.
- Do not improve what the card does not ask.

## Where things are

- Board: `docs/port/board/` — this file, BOARD.md, cards/, reports/, TEMPLATE-*.md
- Context packs: `docs/port/context/` — 00-PORT-MAP, 10-KIT-RECIPES, 20-PITFALLS,
  30-STATE-<date>.md
- Wave notes: `docs/port/notes/W42.XX-*.md` (English titles); gates:
  `docs/port/acceptance/`
- Kit: `ssh llmhost1` → `/home/vaskes/loltest/LOL`
