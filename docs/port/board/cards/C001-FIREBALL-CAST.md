# C001 — The cast of the Fireball: run the W42.76 fix and measure it

Lane: work (the branch carries the report only; no engine edits)
Area: C true-colour renderer / A engine (spells)
Status: shipped (W42.78; the report is delivered, the numbers reproduced by the architect)
Card date: 2026-12-17, base commit: e0392b3a (origin/main)
Budget: one session (60 min, 80 tool turns)

## Goal

The wave W42.76 changed the true-colour path for the fireball (the plot 16):
`knownPlot` in `lolcore/game/graphics/screen.cpp` now accepts ppc 16 and the geometry
path blends the figure through `_dsTransparencyTable1/2` (`drawPackFigureGeometry`).
The fix was committed without a run: no save of the kit had the Fireball in the spell
book. Give the port such a save (a COPY, never the original) and measure the cast:
does the fireball draw, and does it blend? Report the numbers; do not fix the engine.

## Read first (only this)

- docs/port/board/README.md
- docs/port/context/10-KIT-RECIPES.md (ssh to the kit, a run with input, a screenshot)
- docs/port/notes/W42.76-THE-SCROLL-THE-PORTRAIT-AND-THE-FIREBALL.md (what was changed)

## Facts (measured on main at 2026-12-17)

- Kit: `ssh llmhost1` → `/home/vaskes/loltest/LOL`; binary `build-x4/bin/lolcore`
  (built 12:27 of 17.12, after W42.77; rebuild only if you change code:
  `make -f lolcore/Makefile BUILD=build-x4 -j16`).
- Save `saves/lol.101`: level 11, block 283; Conrad hp 74/74, mp 26/83;
  `state.spells_available` = [0, 1, 2, 6, -1, -1, -1]; `state.selected_spell` = 2.
- The semantics (read in the code, `gui_lol.cpp:424`, `gui_lol.cpp:1126`):
  `_availableSpells[_selectedSpell]` is the spell id that the cast uses.
  With `selected_spell` = 2 the id is 2 = Freeze; the verified repro of W42.77 casts
  Freeze on lol.101 with the clicks (172,168) then (172,147).
- The text table (`port/data/text.json`): 53 Heal, 54 Freeze, 55 Lightning,
  56 Fireball → the spell id of the Fireball is 4 (confirm in `_spellProperties`,
  the table of the spell ids; grep `_spellProperties` in lolcore/game/engine/).
- The Fireball animation: `FIREBALL.SHP`, loaded in `lol.cpp` (`_fireballShapes`),
  cast in `processMagicFireball` (`lol.cpp:3529`) → `playSpellAnimation`.
- The draw of the fireball is a shape of the world (`drawShape` in `screen.cpp`,
  the geometry path around `screen.cpp:2405`, the tables `_dsTransparencyTable1/2`).
- Traces that exist in the build: `LOL_TRACE_DRAW=1` prints `SHAPE: member <m> frame
  <n> plot <ppc> plain <0/1> ...` (`screen.cpp:7003`) and `WSA: member ...`; at the
  exit the process prints the census `PACKCENSUS: <why> <count>` and
  `PACKGEOM: the figures drawn by the path of the geometry: <n>` (`screen.cpp:232`).
- With `--virtual-clock` the game clock advances 1 ms per iteration (1000 iterations
  = 1 s); runs are deterministic — the same input and iteration give the same frame.

## Recipe (the prefix is checked by the architect on 2026-12-17; the cast part is
## the card's work)

1. The save copy (never the original; write into your own dir on the kit):

       mkdir -p /tmp/pl/C001
       cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C001/lol.000
       python3: in /tmp/pl/C001/lol.000 set characters[0].mp = 60 (mp_max stays 83),
       put 4 into state.spells_available (a slot of its own, e.g. index 4), and set
       state.selected_spell to the INDEX of that slot (4 if 4 sits at index 4).
       Keep the JSON otherwise byte-identical; check it parses.

2. The run (the verified form of the W42.77 portal run; `in.txt` grammar and the
   screenshot step are in 10-KIT-RECIPES.md):

       cd /home/vaskes/loltest/LOL
       LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv ./build-x4/bin/lolcore \
         --path=. --lang=en --virtual-clock --content-scale=4 --no-wide \
         --saves=/tmp/pl/C001 --input=/tmp/pl/C001/in.txt \
         --quit-iterations=<N> --screenshot-iteration=<M> --screenshot=/tmp/pl/C001/shot.bmp

   in.txt: the checked prefix of the portal run (key 46; click (170,31); wait 12000;
   click (150,175); wait 5000; click (160,75); wait 30000) and then the cast: click
   (172,168) [the magic button of the active character], wait ~2000, click (172,147)
   [the level 0 of the magic submenu; `gui_lol.cpp:1139` spellLevel = (y-144)>>3].
   Add a trace run: `LOL_TRACE_DRAW=1` and save stderr+stdout to a log.
   Iteration numbers: find the cast in the log (`input: t=... iteration ...` lines and
   the first `SHAPE: member FIREBALL.SHP` line); take screenshots at several
   --screenshot-iteration values around it in separate runs (deterministic).

3. Measure (numbers into the report):
   - the cast happened: the first iteration of the spell animation, the count of
     `SHAPE: member FIREBALL.SHP` lines and their plot/plain/flags fields;
   - the refusal lines `PACKCENSUS: the draw is not a plain one (the plot 16 ...)`
     (expected 0) and every `PACKCENSUS:` line of the run (the whole block);
     `PACKGEOM` number;
   - the frames: the screenshot before the cast, during the flight, after; the count
     of the pixels that differ between the before-frame and the flight-frame in the
     field (a number), and — if a frame is visible — the band of the fireball.

## Acceptance

- The report shows: the exact JSON edit of the save; the input script; the run
  command; the iteration numbers of the cast; the count of the FIREBALL.SHP draws;
  the PACKCENSUS block; the pixel numbers; the verdict (blend works / does not /
  the cast could not be triggered).
- Expected if the W42.76 fix works: the FIREBALL.SHP shapes are drawn (the count > 0),
  zero `the draw is not a plain one (the plot 16` lines, PACKGEOM grows.
- If the cast cannot be triggered, report what the click did (the log lines, the
  state of the character, the code you read at `checkMagic` `lol.cpp:4361`),
  write the handover and stop.

## Do not touch

- `saves/lol.100..119` — read only; copies under `/tmp/pl/C001` only.
- The engine code: no fix in this card. Diagnostic prints in the kit source are
  allowed only if you remove them before the end and say so in the report; no
  diagnostic goes to the branch.
- Other areas: GUI, scripts, data pipelines, the pack.
- No game images, saves or extracted files in the repository (numbers only).

## Deliverable

- branch `card/C001` pushed to origin (the report only);
- `docs/port/board/reports/C001-REPORT.md` from TEMPLATE-REPORT.md; the BOARD.md row
  -> delivered with the commit;
- final message: 10 lines.

## Result (W42.78)

The report `docs/port/board/reports/C001-REPORT.md` answered the card: **the cast
triggers (iteration 49000) and the flying fireball is not drawn.** Two premises of
this card were wrong and are corrected here:

- the Fireball is **spell id 3**, not 4 (`_spellProcs` `lol.cpp:998-1005`: 0 Spark,
  1 Heal, 2 Ice/Freeze, 3 castFireball, 4 HandOfFate, 5 MistOfDoom, 6 Lightning);
- the fireball draws with **plot 20** (flight/impact: 19 draws, 13 flags 1 + 6 flags 3)
  and **plot 4** (explosion: 4 draws, 2 size mismatch); plot 16 never appears, so the
  W42.76 plot-16 blend is never exercised by the fireball.

`knownPlot` does not hold 20, so the 19 plot-20 draws are refused and
`drawPackFigureGeometry` is never called for them. The numbers were reproduced by the
architect from the run log on the kit (23 FIREBALL.SHP draws, plot 20 13+6, plot 3 2,
drawn out of the pack 35560, PACKGEOM 30664, 0 field pixels). The fix card is C005.
