# WORKSTATE — scene background attribution (wave 2026-12-11)

Recovery point. The machine is shutting down, we will continue in half an hour.

## State
- **GitHub main: `de2dbb1c`** (kit `/workspace/lol`, vaskes/LOL). The `/opt/lol` stand is in sync (tool files), the pack is baked.
- **121 movies from scene backgrounds.** Pack: 521 members, 10549 PNGs, ~78 MB.
- All gates green: composite **116/2016/0**, check_pack_palettes 0/0, check_wsa_page 0, cinematic ok, pack rc=0/0 errors.
- Push chain today: `34eb272d → 0d3a5838 → 4dd61789 → d184f372 → cb0415bb → 125f995a → d1743b5c → d526d019 → c5835a21 → f1c4dedf → 4718524a → cee3eb35 → 99a348ea → de2dbb1c`.

## Mechanism (engine findings — important)
- **Name-based auto-load**: `script_tim.cpp:651` `TIMInterpreter::initAnimStruct`, when `wsaFlags & 4` it loads `"<member>.CPS"` + `setComposite(true)`; `wsamovie.cpp:360` `displayPackComposite` — "the CPS of the same name". (YFLETCH/VICSMITH/SADIE/DARKCOM/TALAMSCA.)
- **TIM-driven positions**: opcode-2 chains in `port/data/tim.json`, format `[2,0,1,MEMBER,x,y,...]` (MEMBER = member number). (GERIM2/3, VICTOR, ROLAND1-4, LYNN1-2, NATHANL1-2, LORA_S.)
- **Geometry**: scene-window — CPS at (112,0), 176x120, `ax=x-112`; full-screen — CPS at (0,0), `ax=x`. Wide CPS (218/232/237) are cropped to the 176x120 window (YFLETCH/VICTOR/PUMP).
- **Delta parts**: `olol_playAnimationPart` + FLAG_PAGE (bit 16, flags=152) → the pack holds deltas, bake skips (`SKIP: ... holds its deltas`), there is NO composite. (PUMP1-5.)
- **Frame portraits**: no background, raw (the engine renders as is). (TYRUS_L, POD2_L.)
- **Sheets ("complex background")**: CPS = scene in part + extra blocks/black padding. Need crop. (NATHNIAL.CPS 296x192, PODS.CPS 320x200.)
- `apply_corrections` (wsa_backgrounds.py) **adds** rows for members not in the table (TIM-driven), and **removes** rows when the background is empty (no-background correction, TYRUS_L format: member + 9 empty fields + nota).

## Applied (tools/graphics/scene_corrections.tsv, 53 rows)
GEREM/GEREM1-4+GROUP/GROUP1/2→COUNCIL; FLAGON1/2+FRANK_B/CLIFNORM/SAM→BRUNO; TIMOTHYS→TAVERN; GERIM2/3→GERIM; VICTOR→VICTOR(crop); YFLETCH/VICSMITH/SADIE→their own CPS(scene-window); DARKCOM→DARKCOM(full); ROLAND1-4→ROLAND; LYNN1-2→LYNN; PETRICA1→PETRICIA; TALAMSCA→TALAMSCA(full); DMPOINT→DOM; LYLE→BIGLYLE; POD1/LORA_S→PODS(full); WATER/WATER2→DOM; WIGGLE→PODS(full); POD2_L/TYRUS_L→raw(no-bg).

## Pending (continue in half an hour)
1. **NATHANL1-2 → NATHNIAL.CPS** — the operator confirmed the mapping ("everything is correct"), need to find **crop + paste-in**. NATHNIAL.CPS (296x192) is NOT loaded in any level script; NATHANL1/2 are TIM-driven (NATE1/NATE2.TIM, flags=0, not &4). Sheet: room top-left (~0,0-144/184, 0-128) + plant grid + potion strip + face-inset (this is NATHANL1 @144,68) + black padding. Positions from NATE1.TIM op2: NATHANL1(144,68), NATHANL2(160,40). Dig: op-codes of NATE1.TIM (op25/op6) + which CPS is loaded in the NATHANL scene in LEVEL1.
2. **PODS.CPS crop — operator verdict** (not given): cave scene top ~160 rows, bottom ~40 = extra blocks + black void (vision 3x). Affects POD1/LORA_S/WIGGLE (full 320x200). Options: (a) crop ~320x160; (b) full; (c) picture_box(auto).
3. **XEOBTK → XEOBTK.CPS** — postponed ("we'll sort it out later").
4. **RETURN1-2 → RETURN.CPS** (320x200, ENG/FINALE1) — finale, positions are ambivalent (LOLFINAL.TIM op2 mostly (0,0)/(-1,-1)).
5. **GERON/DAWNFIN/TAPPING/BLINK** — finale members (LOLFINAL.TIM: rows GERON.WSA/DAWNFIN.WSA/TAPPING.CPS/BLINK.WSA). DAWNFIN flags:3, x_add 222 y_add 55.
6. **HIST01-25** — HIST*.CPS exist, but b/w CPS + palette trick ("needs research").
7. **"Search all the rest"** — DMPOINT(→DOM done)/POD1(→PODS done)/WIGGLE(→PODS done)/ROLAND(→ROLAND done) are closed; the rest (GERON/HIST/finale) see above.

## Role/constraints (reminder)
- I am a developer. I do NOT launch the game, I do NOT load game data into context (run/trace — only on explicit operator command / via subagent).
- GitHub primary; push: bundle→scp→stand `git push github kit-main:main`. Gitea diverged (non-FF, skip).
- Operator's dirty files (do not touch/do not commit): `lolcore/game/engine/scene_lol.cpp`, `lolcore/game/script/script_lol.cpp` (LOL_TRACE_PARTY).
- Reports to the operator — in Russian, numbers, "didn't measure" where I didn't measure.