# The pitfalls (the hard lessons of the waves)

## The kit

- The kit tree `/home/vaskes/loltest/LOL` has an OLD git HEAD (W42.51) and about 59
  modified files: these are the running state of the port, NOT dirt. Never run
  `git checkout -- .`, `git reset`, `git clean` or `git pull` in the kit tree. The
  code of `main` reaches the kit by the architect copying files.
- `saves/lol.100..119` are read-only. Copy to `/tmp/pl/<ID>/lol.000`.
- Every card works in its own `/tmp/pl/<ID>/` on the kit (files and logs).
- The kit `tools/` is old: generators and gates of `main` must run from a fresh
  clone of the repository on the kit (recipe 6), not from the kit tree.
- `/tmp` on the workstation host (not the kit) is cleaned; keep nothing valuable in
  the root of /tmp there. On the kit `/tmp/pl/...` is the usual scratch (still: clean
  up after the card).
- A rebuild on the kit must finish: do not leave a half-built binary. If the build
  fails, say so and fix the build before running anything.

## The runs

- Without `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv` the pack path is not
  used at all: the run is the legacy path and its numbers mean nothing for the pack.
- `--content-scale=4 --no-wide` is the true-colour path of the factor 4; without
  `--no-wide` the wide field of the factor 4 changes the coordinates and the frame.
- `--saves=<dir>` wants the slot files `lol.000`, `lol.001`, ... (the file `lol.000`
  is slot 0). Copying `saves/lol.101` to `<dir>/lol.101` does not make slot 101:
  copy it to `lol.000`.
- `--virtual-clock` makes the run deterministic: 1 iteration = 1 ms of the game
  clock. The screenshot is at an iteration (`--screenshot-iteration`), not at a
  time: take several runs with different iterations, not one with several shots.
- Logs can be tens of MB with traces (`LOL_TRACE_DRAW` is very talkative): `grep -c`,
  `grep ... | head`, `tail`; never cat a log.
- Heredocs over ssh expand locally unless the delimiter is quoted (`<<'EOS'`), or
  better pipe a script: `ssh llmhost1 'bash -s' < script.sh`. A var that expanded to
  empty once gave a 0-byte file on the host.
- A long run in one command can hit the 300 s limit of the sandbox terminal: keep
  the iteration count to the scene you need.
- `python3` on the kit is 3.14 with PIL 12.1.1; the worker sandbox has python3 with
  PIL too (resize and inspect screenshots locally).

## The repository

- The repository is the product and holds NO game data: no screenshots of the game,
  no saves, no extracted `.PAK/.SHP/.WSA/.CPS/.COL/.WAV` files. Numbers and text
  only in notes and reports. Screenshots stay in `/tmp/pl/<ID>/` (kit) or outside
  `/workspace/lol` (sandbox).
- The tree `/workspace/lol` is shared by all sessions of the profile: start with
  `git fetch origin && git checkout -B card/<ID> origin/main`, leave no uncommitted
  changes behind, never push `main`.
- The repository is a partial clone: do not use `git bundle`; `git log`/`git diff`
  may lazily fetch (slow) — `git log -1`, `git show --stat` on the files you touch.
- Commit message: English, one line, the numbers that were measured, ending with
  `(Hermes, YYYY-MM-DD)`. No empty messages, no WIP on the pushed branch.
- Do not touch files outside the card's Scope / Do not touch. When the card is silent
  and you think an edit is needed: write it into the report as a proposal.
- The notes of the waves (`docs/port/notes/`) are the history: read the note of your
  area before touching it, but only the note named by the card.

## The semantics (easy to confuse)

- The save JSON `state.selected_spell` is an INDEX into `state.spells_available`;
  the cast uses `_availableSpells[_selectedSpell]` (the spell id). `gui_lol.cpp:424`,
  `gui_lol.cpp:1126`.
- The spell ids are `_spellProcs` (`lolcore/game/engine/lol.cpp:998-1005`): 0 Spark,
  1 Heal, 2 Ice/Freeze, 3 castFireball, 4 HandOfFate, 5 MistOfDoom, 6 Lightning
  (measured by card C001: the Fireball is id 3, id 4 is HandOfFate). The text table
  53 Heal, 54 Freeze, 55 Lightning, 56 Fireball is the UI names only.
- The plot numbers of the draw of 1994: `drawShape` in `screen.cpp` (`knownPlot`
  main:7091, the kit tree ~7237); **20** = the flying fireball (flight/impact,
  measured by C001; the plot 16 was never seen), 4 = the explosion of the fireball,
  16 = the teleporters, 48 = the portal of the pack (W42.77). A new plot must be
  added to `knownPlot` and to the blend of `drawPackFigureGeometry`
  (`screen.cpp:2402`, the kit ~2405).
- The flag 0x08 of `animations` in `graphics-index.json` = a page member with its own
  first frame: `WSAMovie_v2::open` sets `WF_OFFSCREEN_DECODE` (`wsamovie.cpp` ~618-684);
  the generator is `tools/graphics/build_port_data.py` (one source of the rule).
- The freeze of the swamp (level 11): the numeric tint `Screen::setFreezeTint(0..256)`
  in `presentTrueColour`; the palette swap 0<->2 (`SWAMPICE.COL`) and the flag
  `_flagsTable[52] & 0x04` remain for the index layer.
