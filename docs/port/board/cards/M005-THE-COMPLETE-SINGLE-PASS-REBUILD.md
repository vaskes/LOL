# M005 — THE COMPLETE SINGLE-PASS REBUILD (v5)

- Executor: Worker M005 (QwenFlash@llmhost1, session local-2d032c04…bf77d), dispatched 2026-12-18 ~15:35 UTC, budget 32400 s / 400 turns, admission b8abc517.
- Directive (operator, verbatim): «He must classify every file from the list by type (intro, prologue, portrait, indoor scene with background, etc.), identify all sounds that the game plays for each file including SFX and VOICE acting so that all files are done in one run. Defects are acceptable, say, in 5-10% of files.» — one pass over ALL 296: classification by type, the full sound inventory (voice acting + SFX), a single build, a batch acceptance with a MEASURED defect rate (tolerance 5–10%). No per-file polish loops in this ticket — defects go to a list as follow-up.
- Context: M004 (v4, dialogue close-ups, scope B = 103) continues in parallel as component + reference (its T0–T2 semantics and the v4 catalogs feed v5); v3 (cinematic, operator-verified BOAT/BRIDGE) is a reusable component. Watchdog: M004+M005-watchdog (5 m, inbox, per-worker STALL detection).
- Tasks: T0 CLASS-V5.tsv — all 296, one type each (intro-sequence, prologue, portrait-dialogue, scene-indoor, cinematic-tim, sfx-scene, ambient-silent, tim-op2-bound, other), driver evidence, zero unknowns; T1 INVENTORY-V5 — every voice + SFX per member with ms timing and file:line evidence, silence with negative evidence; T2 single-pass build of 296 (movies-v5/audio-v5/json-v5; engine-true pacing; sequential concatenation forbidden; masters 44.1k s16le no resampling; CRF≤16 preset slow AAC≥192k); T3 batch acceptance AUDIT-V5.tsv — 5 automatic checks per member, defect_rate = DEFECT/296 measured, defect list, no manual polish; T4 REPORT-M005.md (English) + LISTEN-V5.tsv (≥2 per type).
- Status: in progress — T0 dispatched; architect validation after T3/T5 (independent fingerprints + counters + defect rate), then the tools/docs commit per rule 6.

---

## Appendix: original ticket (RU)

# Worker M005 — THE COMPLETE SINGLE-PASS REBUILD (v5)

You are worker M005. Task from the operator (verbatim, 18.12): «He must classify every file from the list by type (intro, prologue, portrait, indoor scene with background, etc.), identify all sounds that the game plays for each file including SFX and VOICE acting so that all files are done in one run. Defects are acceptable, say, in 5-10% of files.» That is: ONE run over all 296 members — classification, full sound inventory (voice + SFX), build, batch acceptance with a MEASURED defect percentage. No targeted fixes of named files in this ticket — record defects in a list, do not polish manually.

## Context

- Tree: `llmhost1:/home/vaskes/loltest/LOL.new`. Do NOT touch Git: no commit/push. Your files only in `run/*v5*` (data) and `tools/kyra/v5/*` (scripts). `extracted/`, `game/audio/wav`, `game/graphics/wsa` — read-only. Basalt :8082 and /opt/* services — prod, do not touch.
- Worker M004 is running in parallel (dialogue class, v4 directories): its files `run/*v4*`, `run/REPORT-M004.md`, `run/scene_sim_v4.py` — READ-ONLY for you (do not edit, do not delete; read and reuse).
- Ready components (read-only):
  - `run/movies-v3/`, `run/audio-v3/`, `run/json-v3/` — 296 members, cinematic class on chain-clock (TIM opcodes × delays × 16 ms); operator accepted BOAT/BRIDGE; `run/AUDIT-V3.tsv` (182 lines, 0 FAIL), `run/SEMANTICS-V3.md` (chain semantics of the engine).
  - `run/SEMANTICS-V4-SCRIPT-SCENES.md` — script-clock semantics (blocking primitives, window = [initAnimStruct, max(voice_end, anim_end)], 1 tick = 16 ms).
  - `run/T1-V4-CLASS.tsv` — 141 members, silent in v3 (33 tim+callsite, 6 tim-only, 102 callsite-only).
  - `run/T2-V4-EVENTS.tsv` (283 events), `run/T2-V4-WINDOWS.tsv` (135 windows), `run/json-v4/scenes-v4.json`, `run/json-v4/voice-durations-v4.json` (ffprobe cache of voices).
  - `tools/kyra/v3/` (tim_sim_v3, census_v3, emit_v3_t1, bake_v3, build_v3, audit_v3), `tools/kyra/` (trace_audio_v2, bake_movies_v2, build_movies_v2, metadata_v2_repair, export_neural), `tools/graphics/tim_voices.py`, `run/scene_sim_v4.py` (script simulator M004).
- Engine ground truth (sources): `/workspace/wt-ARCH/lolcore/` in the architect's sandbox is unavailable to you — rely on SEMANTICS-V3/V4 (they are derived from sources and verified) and on the artifacts. Key: tim.json instruction = `[op, delay, flag, params…]`, delay = index 1, flag = index 2; tick = 16 ms; chain clock t(k) = 16 ms × Σdelay; ext tables: intro ext4 processWsaFrame, outro ext12 displayAnimFrame, ingame ext14 playSoundEffect (vocIndex = [track*2], prIndex = [track*2+1]); playCharacterScriptChat mutes the previous voice, playDialogueTalkText queues and does not mute; op29 dialogue does not stop the chain.
- Sound sources: `port/data/tim.json` (TIM chains), `docs/port/scripts/LEVEL*.INF.lua` + `docs/port/census/asm/LEVEL*.INF.asm` (script calls), `game/sfx/voc.pak` (voices + SFX, index `run/index.tsv` 5476 lines; remember: 1BOLTC.wav is on disk but was absent from index.tsv v1 — walk the directory).

## Tickets

### T0 — classification of all 296 (`run/CLASS-V5.tsv`)
Each member — exactly one type (operator words, where applicable): `intro-sequence` (LOLINTRO/LOLFINAL via BASE interpreter), `prologue`, `portrait-dialogue` (close-up, speaks — tlk voice), `scene-indoor` (indoor scene with background), `scene-outdoor`/`cinematic-tim` (TIM chain), `sfx-scene` (sound — SFX, no voice), `ambient-silent` (silence with negative evidence), `tim-op2-bound` (binding via initWSA inside TIM), `other` (document). Columns: member, type, driver_evidence (script:line / TIM:instr / sequence), sounds_expected (voice/sfx/both/none), window_source (v3-manifest / v4-windows / computed). Gate: 296 rows, zero "unknown" — each member gets type + evidence.

### T1 — full sound inventory per member (`run/INVENTORY-V5.tsv` + `run/json-v5/inventory-v5.json`)
For each of the 296: ALL sounds the game plays in the member's window — voice acting (tlk voice file) AND SFX (name in voc.pak) — with timing (ms from window start) and evidence (file:line of call / TIM opcode / sequence frame). Sources by type: cinematic-tim → v3-manifests (verified by operator) + gap check (v3-audit: 43 members sync>10% — check); portrait-dialogue → simulator events (T2-V4-EVENTS), class covered by M004; sfx-scene → trace playSoundEffect/ext14 (sfxIndex → voc.pak) via LEVEL*.INF.asm/lua; tim-op2-bound → TIM op2/initWSA parser (member binding inside TIM — DRNATHAN, LIZ_BIRD, LYNN1/2, ROLAND1/2 and others); ambient-silent → negative evidence (where searched, what not found). Gate: 296 records; each expected sound — evidence; each silence — negative evidence.

### T2 — ONE build run of all 296 (`run/movies-v5/`, `run/audio-v5/`, `run/json-v5/` — 296 files each)
One pipeline, all 296: video — window and tempo by engine truth (chain-clock for TIM classes = v3 rules; script-clock for scripted = v4-simulator rules); audio — full sound track from T1 inventory (voice+SFX, placed by event ms; sequential splicing FORBIDDEN; overlaps by engine semantics). Quality: masters 44.1k mono s16le WITHOUT resampling; mp4 CRF≤16 preset slow, AAC ≥192k. Gate: 296 mp4 ffprobe-clean (duration > 0, video+audio streams), Σ-durations recorded.

### T3 — batch acceptance, MEASURED defect percentage (`run/AUDIT-V5.tsv`)
Automatic checks on EACH member: (a) sound expected, but audio quiet (volumedetect mean ≤ −45 dB) → DEFECT; (b) fingerprint of the main sound (voice/SFX from inventory vs audio clip at event moment; corr ≥ 0.9 target, ≤ 0.5 → DEFECT; control +1 s ≈ 0); (c) window vs engine truth ± 1 frame (± 20 ms) → otherwise DEFECT; (d) distribution: last event + its duration ≥ 80% of clip length OR documented reason → otherwise DEFECT; (e) silent-class: silence confirmed + negative evidence in place → OK. Output: ** defect_rate = DEFECT/296 (operator tolerance 5–10% — report the measured number)** + defect list (member, check, reason, suggested_fix). Do NOT do manual polishing — defects go to follow-up.

### T4 — reports
`run/REPORT-M005.md` (ENGLISH): classification summary by type (with numbers), inventory statistics (total sounds, voice vs SFX, evidence coverage), defect_rate + defect list, reuse map (v3/v4), discrepancies D1..Dn. `run/LISTEN-V5.tsv` — sample ≥ 2 members per type with fingerprint correlations. `CLASS-V5.tsv` + `INVENTORY-V5.tsv` — for commit to the board (I will commit after validation).

## Operating mode

- ANTI-STOP: do not end the turn until T0–T4 artifacts are on disk. Questions within the ticket — decide yourself and record in REPORT §Decisions. Stop only on gate-FAIL after two attempts or budget exhaustion.
- If the budget runs out — write `run/M005-PROGRESS.md` (what is done, what remains, continuation commands) and a report to the session.
- Report per gate: Step / Done / Gate / Not done / Next — measured numbers only; if not measured — say so.
- Budget: 32400 s / 400 turns. Start with T0.
