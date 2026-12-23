# RM006 — the review of M006: the engine-truth sound rebuild (v6)

Status: review done
Reviewer: the architect (DeepSeek, the single Qwen worker is the author; read-only pass)
Date: 2026-12-20
Verdict: **passed true** — the T0/T1/T2/T3 acceptance numbers reproduce on the kit
and in the repository; two artifact defects were found and fixed before this
review (F3); four scope/assumption findings stay open for the operator (F1, F2,
F4, F5). No code edits, no media re-encode, no merge rewrites.

## What was reviewed

- The delivery branch `card/M006`: head **`c0c49c699`** (the Phase B artifact
  fix, on top of `4302d72a1` / `8713c35bc` / `4f30fbc9a` / `4c1ccf585` /
  `5bdb70b56` / `274d8d718` / the card commits `bc93c1016` / `f594e96ec`);
  merged into `arch/integrate` as **`929bb2bf9`** (`merge(card/M006)`, --no-ff).
- The diff `f594e96ec..c0c49c699` (9 files, +4863 lines):
  `docs/port/board/reports/M006-{SOURCE-MODEL,INVENTORY,REPORT}.md`,
  `tools/kyra/v6/v6_{classify,inventory,build,audit,report,artifacts}.py`.
  Nothing else: no `lolcore/`, `host/`, `port/src`, no game data, no pack, no
  saves, no BOARD.md (diff 0), no v1..v5 artifacts, no images. Guard on the
  branch: `guard: OK HEAD: files=2382 (limit 4000), no forbidden paths, no
  file over 16777216 bytes`; tree clean; author/committer
  `hermes-bot <mavis-agent@llmhost2.local>`.
- Commits: English one-line, numbers, `(Hermes, 2026-12-20)`; the worker never
  pushed main, never merged, never edited BOARD.md. Origin GitHub refused from
  the worker sandbox (no credentials) — stated, no history rewrite.
- The kit `LOL.new/run/`: `movies-v6/` 296 mp4, `audio-v6/` 296 wav,
  `json-v6/` 297 JSON (296 members + inventory), `MANIFEST-V6.tsv` 296+header,
  `AUDIT-V6.tsv` 296+header, `LISTEN-V6.tsv` 30+header, `CLASS-V6.tsv` 296+header,
  `INVENTORY-V6.tsv` 736+header, `M006-BUILD-SUMMARY.md`,
  `M006-SOURCE-MODEL.md`, `M006-INVENTORY-SUMMARY.md`; v1..v5 untouched;
  managed kit `lolcore/host/port/src/build-x4` untouched (no LOL port code
  changed; no 3000-frame gate applies to this media card; no binary rollout).
- The source tree of the model is repo main f594 (`/workspace/wt-M006/lolcore`,
  identical to kit `LOL/lolcore`, script_tim.cpp md5
  `b4edaa4dbf86ce1f841825e317debc41`, 1460 lines), NOT the stale
  `LOL.new/lolcore` (1382 lines, md5 `45a2acd6…`) — the F1 correction of repair
  #1 holds; D1/D2/D3 are void, D4/D5/D6 kept (D5: 23 resolved TIM load sites,
  not 21; D6: GARDIAN1 absent from the pack index).

## The numbers reproduced by the architect (not from the report)

- **T0** `CLASS-V6.tsv`: 296 rows, 0 unknown; type census: scene-indoor 88,
  portrait-dialogue 44, engine-spell 43, prologue-history 29, tim-op2-bound 26,
  intro-sequence 24, cinematic-tim 20, ambient-silent 16, sfx-scene 2,
  other-dead 4 = 296. Death list: HIST07, HIST21, NORM, SAP. Reference union
  292/296 (151 script-bound + 24 intro/outro + 51 level-TIM + 29 prologue +
  45 engine-driven; overlaps documented).
- **T1** `INVENTORY-V6.tsv`: 736 unique rows (507 voice / 229 sfx), **0 duplicate
  keys** (exact-duplicate counter = 0, member+t+kind+name counter = 0), members
  with events 230, live silent 62, dead 4 = 296; shared=1 132 / shared=0 604;
  0 windows > 60 s, max 34 640 ms; 0 unresolvable wav except D6 GARDIAN1.
  Core-6 reconciled from the file/commands: ACCEPT 2688 ms / 1 (ACCEPT2@0),
  BIGVIC 8595/3 (005A0..2), BRUCLIFF 18 637/5 (117_0..4), BRUFRANK 1969/1
  (131_0), COMNDR2 14 306/4 (000_0..3), BRUSAM 1834/1 (104_0).
- **T2** `MANIFEST-V6.tsv`: 296/296 status OK, 0 FAIL; Σ `clip_ms` = **1 592 640
  ms** (1 592.6 s); min 64 (GROUP) / max 45 552 (TALAMSCA); events placed 735 of
  736; `probe_dur_ms == clip_ms` for all 296; 0 resampling exceptions (every
  source WAV 44100 Hz). `movies-v6/` 296, `audio-v6/` 296, `json-v6/` 297.
  Independent ffprobe of the architect: ACCEPT 2688 ms h264+aac
  (75 610 B), BIGVIC 8608 ms h264+aac, BRIDGE1 7936 ms h264+aac (92 386 B),
  BEZEL 2896 ms, HIST07 256 ms, FIRE 400 ms — every one h264+aac, duration>0.
  Independent correlation against the source wavs (decode the AAC, zero-lag):
  ACCEPT vs `sfx/voc.pak/ACCEPT2.wav` at 0 ms = **0.99983**; BRIDGE1 vs
  `voice/tlk/24/000A0.24.wav` at 192 ms = **0.99994**. BRIDGE1 stays the room
  animation 62 frames × 8 ticks × 16 = 7936 ms (not cut to the voice 1849 ms).
  Determinism: 3/3 type-samples (ACCEPT, BRIDGE1, DOM) sha256 identical on
  rebuild — measured; the other 9 types not individually measured (same
  bitexact render path) — «not measured».
- **T3** `AUDIT-V6.tsv`: owner re-check of the file: 296 rows, a/b/c/e all OK
  296, d OK 266 + DOC 30 (engine-tail cases), status column post-pass
  **OK 296 / DEFECT 0**; `b_worst` minimum **0.941**, `b_mix_corr` minimum
  **0.994** (66 silent rows empty) — even the original per-event correlation
  threshold 0.90 passes 296/296 in the final data. **defect_rate = 0 / 296 =
  0.00%** from the frozen code whose sha256
  `1cb89cfb34ce9f7af49c7387f6b8cc2247389e4a70327ff3ed60f3ed91d85d0e` equals the
  committed `tools/kyra/v6/v6_audit.py` on `card/M006` and on the kit.
- **Artifacts** `LISTEN-V6.tsv`: 30 rows, ≥2 per each of the 10 types, core-6 +
  named members + 4 dead as silent + the 3 flagged; clip_ms filled from the
  manifest, **0 «?»** (was 30/30 «?» before the fix); ACCEPT 2688, BIGVIC 8608,
  BRUCLIFF 18 640, BRUFRANK 1984, COMNDR2 14 320, BRIDGE1 7936.

## The findings

**F1 (open, scope deviation — pacing).** `v6_build.py:163-207` (`pacing`) and
`:210-227` (`display_list`) build the video pacing from the WSA metadata native
delay (`frame_delay_ticks × tick_ms`) and the per-type window, plus the
`clip_ms = max(video_ms, audio_end)` rule; they do NOT simulate the per-member
TIM-chain display schedule (op6 / op25 ext display on the 16 ms grid) that the
card T2 asks for tim-op2-bound and intro/outro members, and the HistoryPlayer /
script-part schedules are replaced by the window rule. The report §10 honestly
records this as not measured per-frame. Consequence: the T3 check (c) compares
the clip to the same manifest/T1 window (self-consistent), so a TIM display
timing different from the WSA native delay would not be flagged by the measured
defect_rate 0.00%. The operator's listening is the arbiter; a TIM-chain
per-frame schedule for the 75 TIM-bound / 24 intro members is the follow-up if
the operator sees off pacing. This is a card-vs-code mismatch, recorded rather
than silently changed (the card's numbers and the code otherwise reproduced).

**F2 (open, documented check change — no hidden defect).** The T3 check (b)
criterion was changed, after validation on a few members, from per-event direct
correlation ≥ 0.90 to the overlap-aware mix-match ≥ 0.90; the 0.90 threshold was
never changed. The report §4.3 records before/after: BRIDGE/BUCK2 false defects
(2) → 0; the negative-t_ms clamp fix (4+4 → 0); the 1-sample alignment fix
(GERIM2 0.896 → 1.000, defect_rate 0.34% → 0.00%). The architect re-checked the
final data: per-event residual minimum 0.941 (all ≥ 0.90) and mix minimum 0.994,
so both the original and the changed criterion pass 296/296; no defect is hidden
by the change. The card required a check change to be reported with both
numbers — done.

**F3 (fixed before this review, verified).** The initial Phase B artifacts had
`LISTEN-V6.tsv` clip_ms = «?» on 30/30 rows and `AUDIT-V6.tsv` status column
empty on 296/296. Fixed by the author in `c0c49c699` by post-pass
(`tools/kyra/v6/v6_artifacts.py`, 97 lines) from the existing checks/manifest,
without editing `v6_audit.py`: the frozen audit sha256 stays
`1cb89cfb…d0e`; statuses now OK 296 / DEFECT 0, «?» count 0; defect_rate and
T1/T2 unchanged. Reviewed and accepted; no rebuild, no re-encode.

**F4 (open, flagged T1 residual — operator decision).** FIRE, DRA_HAND, HAG2
were silenced by the F6 one-TIM/dispatcher rule of T1; DRA_HAND is a room layer
of the DRARACLE scene whose DRA_FACE/DRA_FOOT/TOADY keep audio, so the rule is
not uniform in the room. Counted as suspected T1 defects: 3/296 = 1.0% (inside
the operator's 5–10% tolerance). T1 was not edited; T2 clips of these three are
correctly silent per T1 (0 events; FIRE 400 ms, DRA_HAND 2240 ms = 2 frames × 70
ticks × 16 ms, HAG2). If the operator confirms they should carry the room/scene
audio, the fix is the T1 F6 rule (architect domain), not a T2 hand edit.

**F5 (open, documented assumption — pre-roll clamp).** In the T1 inventory the
HistoryPlayer shared pre-roll voice PS_7B (4670 ms) has negative t_ms for
HIST18B/C/D/E (-1200/-2400/-3600/-4800; engine truth: voice starts at part+1200,
members display at part+2400..6000). `mix_audio` clamps `off<0 → 0`; T2's
pacing fix extended the 4 clips to 4672 ms (before 3472/2272/1072/256; +11 616 ms
in Σ) so the full voice plays and is never truncated. The pre-roll segment
before the member display is therefore replayed from 0, not the engine offset
tail; documented §3.7/§9; T1 not edited; 4/296 (1.4%) potential timing
difference, not flagged as a defect in T3. The operator listens.

**No regression / no junk:** no lolcore/host/port/src files in the diff; v1..v5
and the pack untouched; guard OK; no assets/screenshots/saves in the repo; kit
`LOL.new` data only. Wave note `docs/port/notes/W42.96-THE-ENGINE-TRUTH-SOUND-REBUILD.md`;
CHANGELOG via `tools/make_changelog.py`; origin sync from the architect sandbox
also refused → `gh-sync-pending` recorded, no history rewrite, no force push.

## Verdict

**passed true** for the measured acceptance (T0 296/0 unknown; T1 736 rows 0 dup,
core-6 exact; T2 296/296 OK sum 1 592 640 ms, 735/736 placed, 296/296 ffprobe
h264+aac, 0 rate exceptions; T3 frozen sha 1cb89cfb…, defect_rate 0/296 0.00%,
a/b/c/e OK 296, d OK 266+DOC 30; 3 flagged T1 residuals = 3/296 1.0%; artifacts
fixed and verified). Findings F1 (pacing approximation), F2 (documented check
change, original criterion also passes), F4 (3 flagged silent room members),
F5 (pre-roll clamp) are recorded for the operator; no code edits made by this
review.

## Sync status

gitea main `0a8efaf25` (M006 merged `929bb2bf9`, docs `92a956449`, CHANGELOG);
the origin push refused from the sandbox → `gh-sync-pending 0a8efaf25`, origin
main `2214b198a`; no history rewrite, no force push.
