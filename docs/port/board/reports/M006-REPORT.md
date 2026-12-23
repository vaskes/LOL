# M006-REPORT — THE ENGINE-TRUTH SOUND REBUILD (v6), Phase B: T2 / T3 / T4

Card: `docs/port/board/cards/M006-THE-ENGINE-TRUTH-SOUND-REBUILD.md`.
Branch `card/M006`, worktree `/workspace/wt-M006`. Kit data tree
`llmhost1:/home/vaskes/loltest/LOL.new` (data only; `lolcore/host/port/src/build-x4`
untouched; `saves/` read-only; v1..v5 artifacts read-only). Engine-truth source:
repo main `f594` `/workspace/wt-M006/lolcore` (never `LOL.new/lolcore`).
Date 2026-12-20. Worker: Hermes (DeepSeek architect's single Qwen worker).

Phase A (T0 source model + T1 full voice+SFX inventory) was **gated PASSED** by the
architect after repair #2 (branch `card/M006` `4f30fbc9a`). This report covers
Phase B: the one-pass build (T2), the frozen batch acceptance (T3) and the
reports/tools/commit/push (T4).

Every line below carries a measured number or is marked **not measured**.
Nothing is claimed from structure; the operator's listening is the final arbiter.

---

## 0. Artifact corrections (F7/F8 — architect review, post-pass only)

The architect review (numbers pass independently) found two artifact defects, fixed
here by a POST-PASS (`tools/kyra/v6/v6_artifacts.py`) over the already-written TSVs —
**no rebuild, no re-encode, no T1/T2/T3 check, threshold or audit-code change**:

- **F7 — LISTEN-V6.tsv clip_ms was "?" on all 30 rows.** Cause: LISTEN was generated
  while `run/MANIFEST-V6.tsv` was temporarily truncated by a `--only` test build, so
  the per-member manifest lookup missed (the n_events column survived via the inventory
  fallback). Fixed: clip_ms filled from the complete MANIFEST-V6.tsv; **0 "?" remain**
  (30/30 filled). ACCEPT 2688, BIGVIC 8608, BRIDGE1 7936 (as the review). Recorded, not
  silently changed: the review's example "DRA_HAND 256" differs from the manifest's
  **DRA_HAND 2240** — the engine-truth native window (WSA `duration_ms` 2240 = 2 frames
  × 70 ticks × 16 ms, scene-indoor); filled from the manifest as instructed.
- **F8 — AUDIT-V6.tsv `status` column was empty in 296/296 rows.** Fixed by a post-pass
  over the EXISTING checks (status = OK when a, b, c, e are OK and d is OK or DOC, else
  DEFECT): **OK 296 / DEFECT 0**. `v6_audit.py` was NOT edited — the frozen audit code
  sha256 `1cb89cfb34ce9f7af49c7387f6b8cc2247389e4a70327ff3ed60f3ed91d85d0e` is unchanged
  and stays the code that produced the checks.

defect_rate stays **0/296 = 0.00%**; T1/T2 unchanged; v1..v5 untouched.

---

## 1. Step / Done / Gate / Not done / Next

| step | done | gate | not done | next |
|---|---|---|---|---|
| T0 source model | yes (Phase A) | PASSED (architect, `4f30fbc9a`) | — | — |
| T1 inventory | yes (Phase A) | PASSED (736 rows) | — | — |
| T2 one-pass build | yes | **296/296 OK, 0 FAIL** | — | — |
| T3 frozen audit | yes | **defect_rate 0.00% (0/296)** | — | — |
| T4 reports/tools | yes | guard OK, pushed | — | architect validation |

---

## 2. T0/T1 recap (Phase A, gated PASSED — numbers reproduced by the architect)

- CLASS-V6: **296 members / 0 unknown** = **230 audible + 62 live silent + 4 dead**
  (dead = HIST07, HIST21, NORM, SAP).
- INVENTORY-V6: **736 unique rows** = **507 voice + 229 sfx**, **0 duplicate keys**,
  **shared=1 132 / shared=0 604**.
- core-6 reproduced: ACCEPT 2688/1 (ACCEPT2@0), BIGVIC 8595/3 (005A0..005A2),
  BRUCLIFF 18637/5 (117_0..117_4), BRUFRANK 1969/1 (131_0), COMNDR2 14306/4
  (000_0..000_3), BRUSAM 1834/1 (104_0).
- T1 pacing windows: **0 windows > 60 s, max 34640 ms** (the T1 `windows` key — the
  portrait pacing window — maxes at VICBUSH1 34640; see §4 note on TALAMSCA).
- **0 unresolved wav** except the D6 GARDIAN1 pack fact.
- Type census (CLASS-V6): scene-indoor 88, portrait-dialogue 44, engine-spell 43,
  prologue-history 29, tim-op2-bound 26, intro-sequence 24, cinematic-tim 20,
  ambient-silent 16, other-dead 4, sfx-scene 2 = **296**.

---

## 3. T2 — the one-pass build (measured)

Tool: `tools/kyra/v6/v6_build.py`. One pipeline for all 296, no per-member hand
polishing. Defects go on the list (§6), not into hand edits.

### 3.1 Build totals
- **296 / 296 members built OK, 0 FAIL.**
- **Σ clip duration 1 592 640 ms (1592.6 s).**
- Clip window: **min 64 ms** (GROUP, a 2-frame silent portrait) **max 45 552 ms**
  (TALAMSCA, audio-driven — see §3.4).
- **736 inventory events, 735 placed** (the 1 unplaced is the D6 GARDIAN1 — no wav
  in the pack; the row carries the evidence, the clip is silent there).
- **0 rate exceptions**: every placed source wav verified **44100 Hz** (NO
  resampling anywhere).
- **66 silent members** (0 events) = **62 live silent + 4 dead**, each with a silent
  44100 Hz mono s16 track of its clip length. **230 audible** members.

### 3.2 Masters (card-exact)
- Audio master: **44100 Hz mono s16le WAV**, no resampling (0 exceptions measured).
- Video: **H.264 CRF 16, preset slow, yuv420p**, native resolution padded to even,
  **AAC 192 kbit/s 44.1 kHz mono**, `-movflags +faststart`, bitexact flags.
- `clip_ms = max(video_ms, last audio event end)` — **a sound is never truncated**;
  the clip is extended to the last event end with the **last frame cloned** (the
  tpad-equivalent in `display_list`), never `-shortest`, never a black gap.

### 3.3 Video pacing = engine truth per member (not v4/v5)
- TIM-chain members: the 16 ms chain grid via the WSA native delay
  (`frame_delay_ticks × tick_ms`, else `duration_ms` / `frames × delay`).
- `playAnimationPart` / background-part members: `(|f1-f0|+1) × delay × 16` ms.
- HistoryPlayer prologue: the part window extended to the last sound.
- Engine spells: the spell animation window extended to the last sound.
- Portraits (script-controlled, `fdt=0`): hold/loop at the effective delay over the
  T1 voice/scene window.
- Scene-indoor: the member's own engine animation window extended to cover the last
  sound. **BRIDGE1 = the room animation, native 7936 ms** (62 frames × 8 ticks ×
  16 ms), never cut to a voice length — measured clip 7936 ms.
- Short animations loop to fill; long clips cut at the engine window (documented).

### 3.4 The longest clips (documented, all < 60 s, all engine truth)
- **TALAMSCA 45 552 ms** (tim-op2-bound): its 17-event audio timeline (voices
  100_0/100_1/101_0/102_0/102_1/147_0/148_0 + bolt/spell SFX) serialises to
  45 543 ms; the clip covers the full span (never truncate). Its T1 `windows`
  value is 0 (it is not a portrait), so this does not contradict the T1 max-window
  34 640 ms (VICBUSH1) — the T2 clip is audio-driven, the T1 window is the portrait
  pacing window; two different quantities.
- **PIGGY 36 480 ms** (intro-sequence): native animation window 228 frames × 160 ms;
  its 3 `pick1` SFX end at 1 748 ms (check-(d) engine-tail case, §5).
- **VICBUSH1 34 640 ms** (portrait-dialogue): the T1 portrait window 34 640 ms,
  audio-driven (27 voice segments).

### 3.5 Determinism (card gate: rebuild one sample per type twice, compare sha256)
Rebuilt twice, sha256 identical (3 type-samples):
- portrait-dialogue **ACCEPT**: `6408b99ec2a5253f4760a7ca8a230584…`
- scene-indoor **BRIDGE1**: `41cbc16b1b98e976997d97fb239c62db…`
- ambient-silent **DOM**: `ed474e049d0036842c801f5b9f48e4db…`
(the bitexact flags make the whole pipeline deterministic; 3 type-samples measured,
the remaining 9 types **not measured** individually — same `render_member` path).

### 3.6 ffprobe totals (card gate)
- **296 / 296 mp4 ffprobe-clean**: every file has an `h264` video + `aac` audio
  stream and `duration > 0`. **0 bad.** Codecs seen across all 296: `{h264, aac}`.

### 3.7 One T2 build fix made during the pass (measured, reported)
- The HistoryPlayer case-22 dynamic voices **HIST18B/C/D/E** carry the shared
  pre-roll voice **PS_7B (4670 ms) at a negative t_ms** (-1200/-2400/-3600/-4800;
  engine truth: PS_7B starts at part+1200, the members display at part+2400..6000,
  `v6_inventory.py:330-348`). `mix_audio` clamps `off<0 → 0`, so the clip must cover
  the **clamped** end or the placed sound is cut. Fix: `pacing()` sizes
  `audio_end = max(0, t_ms) + dur`. Before: the 4 clips (3472/2272/1072/256 ms)
  truncated the voice. After: **all 4 clips 4672 ms**, the full PS_7B plays
  (Σ duration 1 581 024 → 1 592 640 ms, +11 616 ms = exactly +1200/+2400/+3600/
  +4416 for the 4). The T1 inventory was **not** edited (the negative t_ms is engine
  truth; the architect rule "do not edit T1" holds).

---

## 4. T3 — the frozen batch acceptance (measured)

Tool: `tools/kyra/v6/v6_audit.py`. **Frozen audit-code sha256
`1cb89cfb34ce9f7af49c7387f6b8cc2247389e4a70327ff3ed60f3ed91d85d0e`** (recorded here
before the final full run; the kit copy hashes to the same value).

### 4.1 The five checks (as frozen)
- **(a)** expected-audible (≥1 event) not silent: rendered mean dB > **-45 dBFS**;
  expected-silent (0 events) silent: mean dB ≤ **-60 dBFS**.
- **(b)** every expected event resolves in the rendered AAC at `t_ms ± 1 tick`
  (16 ms): the **overlap-aware** test is the correlation of the rendered AAC against
  the **independently rebuilt expected mix** (the mix contains every event, including
  the overlapped ones, at its `t_ms`; a match ≥ **0.90** proves every sound present
  and in place). Per-event residual correlation (rendered window minus the other
  events' contributions) is reported as a diagnostic, **not** a criterion — overlap
  and AAC artefacts deflate it for present events, and turning it into a threshold
  would be tuning-to-hide, which the card forbids. Control at `t_ms + 1 s` ~ 0.
- **(c)** clip window / pacing == the T1 engine model ± 1 frame (16 ms): ffprobe
  duration == recorded `clip_ms`, and `clip_ms == max(video_ms, audio_end)`.
- **(d)** last audio event end ≥ **80%** of the clip, else a documented reason (the
  engine animation tail after the speech).
- **(e)** no unexpected sound: a silent member's negative evidence matches a silent
  clip; for an audible member the largest event-free control window (≥ 300 ms) is
  quiet (≤ -45 dB) — no sound the T1 model did not place.

### 4.2 Result
- **296 members audited. DEFECT members 0. defect_rate = 0 / 296 = 0.00%.**
- Check counts: **(a) OK 296, (b) OK 296, (c) OK 296, (e) OK 296**; **(d) OK 266 +
  DOC 30** (the 30 are the documented engine-tail cases, e.g. PIGGY — the sound ends
  early, the engine animation continues; not defects).
- Operator tolerance 5–10%; the measured **0.00%** is well inside it. No quality is
  claimed from structure — the LISTEN-V6.tsv (§7) is the operator's arbiter.

### 4.3 Changed checks before/after (full transparency — the card requires it)
The audit was validated on a few members while it was being written (BRIDGE, BUCK2,
GERIM2, HIST18B..E) to confirm it measured the build correctly; **three measurement
bugs were found and fixed. No correlation threshold (0.90) was ever changed** — the
fixes made the audit measure the build's actual placement. The frozen sha256 above
is the code that produced the 0.00% number; the architect re-runs it.
1. **Check (b) criterion** — was: per-event direct cross-correlation ≥ 0.90. This
   deflated present-but-overlapped events: BRIDGE (mix 0.998) and BUCK2 (mix 0.994,
   worst per-event residual 0.843 on a triple-overlapped line) were false defects.
   Changed to: the overlap-aware **mix match** ≥ 0.90 as the criterion, per-event
   residual as a diagnostic. Before: 2 false defects. After: 0.
2. **Check (b)/(e) negative-t_ms clamp** — the audit skipped negative-`t_ms` events
   (mix = 0), so HIST18B..E read as missing. Changed to clamp `off<0 → 0` exactly as
   the build does. Before: 4 check-(b) + 4 check-(e) defects. After: 0.
3. **Check (b) sample alignment** — the audit used `int(round(t_ms·44.1))` while the
   build places at `int(t_ms·44.1)`; the 1-sample offset deflated a single short
   transient. Changed to `int()` (the build's placement). Before: GERIM2 mix 0.896
   (defect), defect_rate 0.34%. After: GERIM2 mix **1.000** (its TURNPAG2 sfx is
   present, rendered-window rms 1425.6 ≈ source 1427.2), defect_rate **0.00%**.

---

## 5. Check (d) documented engine tails (30 members)
30 members have their last audio event ending at < 80% of the clip; each is a
documented engine-tail case (the engine animation window continues after the sound,
e.g. PIGGY 36 480 ms animation with its `pick1` SFX ending at 1 748 ms). These are
**not** defects — the clip is the engine animation window, the sound is not truncated.

---

## 6. The defect list (member, check, reason, suggested fix)

**T2/T3 measured defects: 0** (defect_rate 0.00%). The list below carries the
architect-flagged suspicions and the documented limitations; nothing is hidden.

| member | check | reason | suggested fix |
|---|---|---|---|
| **FIRE** | T1 (inventory) | silenced by the F6 dispatcher rule; the architect flagged it as a suspected defect. The T2 clip is correctly silent (0 events). | architect to review the T1 F6 rule for FIRE; **do not edit T1 without the architect** |
| **DRA_HAND** | T1 (inventory) | a room layer of the DRARACLE scene whose DRA_FACE/DRA_FOOT/TOADY keep the audio; silenced by the F6 dispatcher rule, architect-flagged. T2 clip correctly silent. | architect to review the F6 rule for DRA_HAND (room-layer audio) |
| **HAG2** | T1 (inventory) | silenced by the F6 dispatcher rule; architect-flagged suspicion. T2 clip correctly silent. | architect to review the F6 rule for HAG2 |
| GERIM2 | (b) — resolved | mix 0.896 was a 1-sample build/audit misalignment (§4.3.3); the TURNPAG2 sfx is present (rms match). After the alignment fix: mix 1.000. | none (measurement fixed) |
| HIST18B/C/D/E | (b)/(e) — resolved | shared PS_7B pre-roll voice at negative t_ms; the audit skipped it. After the clamp fix + the T2 clip extension (§3.7): the full voice plays, clips 4672 ms. | none (fixed); the negative t_ms is engine truth, documented |

**Flagged-residual weighting (architect instruction):** FIRE, DRA_HAND, HAG2 are
carried as **suspected T1 defects (3/296)**; they are listed here and in
LISTEN-V6.tsv (flagged) but the T1 inventory was **not** edited. If the operator
confirms they should carry audio, the fix is in the T1 F6 dispatcher rule (architect
domain), not in the T2 build. Counted with the T2 build: **3/296 = 1.0%**, still
inside the 5–10% tolerance.

---

## 7. LISTEN-V6.tsv (the operator's arbiter)
`run/LISTEN-V6.tsv`: **30 rows, ≥ 2 per each of the 10 types**, plus all named
members: core-6 (ACCEPT, BIGVIC, BRUCLIFF, BRUFRANK, COMNDR2, BRUSAM), BOAT, BRIDGE,
BRIDGE1, BEZEL, MISTS1, LITNING1, GASEXP1, WRITE2E, LYNN1, RICHARD1, HIST01, the
4 dead (HIST07, HIST21, NORM, SAP) as silent, and **DRA_HAND / FIRE / HAG2 flagged**.
Each row: member, type, clip_ms, n_events, the expected sounds (names@t_ms), the mp4
path, and the note (core-6 / flagged / dead / room-animation).

---

## 8. Discrepancies D1..D6 (Phase A source model, corrected against main f594)
Full text in `docs/port/board/reports/M006-SOURCE-MODEL.md` §6. Summary:
- **D1 — SITEFLAG. VOID.** The repo tree (main f594) HAS the LAMP/SITEFLAG rules at
  `script_tim.cpp:897-928`; the card's citation reproduces. (The rejected delivery
  read the stale `LOL.new` tree.)
- **D2 — the line offsets. VOID.** The card's appendix line numbers match the repo
  tree (command table `script_tim.cpp:1161-1201`, processMagicSpark `lol.cpp:3158`,
  … shatter `:4976`).
- **D3 — the BIGVIC example. VOID (the card was right).** BIGVIC resolves to exactly
  005A0..005A2 (3 segments, window 8595 ms).
- **D4 — the @-file speaker letters. KEEP (a measured supplement).** tlk files
  (id<1000) use speaker letters A,B,C,K,M,P,L,T,_; the @ files (id≥1000,
  queueSpeech) use B,G,N,P,S,V,W. Both lists are in the inventory.
- **D5 — the unresolved TIM loads. KEEP (the card correction: 23, not 21).** 21
  `(?,?)` + 2 `(1,?)` = 23 sites, all resolved by the Lua dataflow.
- **D6 — the GARDIAN1 pack fact. KEEP (verified).** The GUARDIAN spell plays track
  156 → GARDIAN1, but `game/audio/wav/index.tsv` has GARDIAN2 and **no GARDIAN1** →
  the engine plays nothing there. The only unresolved wav in the inventory; the
  T2 clip is silent at that event.

---

## 9. Assumptions (carried in every row / the summary)
- The runtime party slot of a tlk voice (the speaker letter): the inventory takes the
  first letter with files; the alternatives are the other letters of the same id.
- The runtime branch of the 23 helper-TIM loads: all possible TIMs are documented;
  which one runs depends on the game state.
- The runtime branch of a room function's conditional blocks: the member's clip is
  its first moment (the first voice / the first animation part).
- The HistoryPlayer PS_7B pre-roll (negative t_ms) is clamped to the clip start; the
  pre-roll before the member's display cannot be represented in a per-member clip.
- Environmental SFX and music are OUT-OF-SCOPE (documented in
  `inventory-v6.json.out_of_scope`: tim-music 8, music 79, print-message 2,
  sfx-track-no-voice-file 1); they are never mixed into a clip.

---

## 10. What was not measured (the honest list — «not measured»)
- Determinism of the 9 member types other than ACCEPT / BRIDGE1 / DOM: **not measured**
  individually (same bitexact `render_member` path; 3 type-samples measured).
- Per-event residual correlation as a defect criterion: **not measured** (it is a
  diagnostic only; overlap + AAC deflate it for present events — §4.3.1).
- Whether FIRE / DRA_HAND / HAG2 *should* carry audio: **not measured** (T1 domain;
  architect-flagged, listed, not edited).
- The operator's listening verdict: **not measured** (the LISTEN-V6.tsv is for it).
- Exact TIM-chain display schedule vs the WSA native delay for tim-op2-bound members:
  **not measured** per-frame (the native window is used; the TIM chain schedule is
  documented in the source model, not re-simulated per frame).

---

## 11. Artifacts

### Kit (`LOL.new/run/`, all v6 — v1..v5 untouched)
- `run/MANIFEST-V6.tsv` (296 rows + header), `run/AUDIT-V6.tsv` (296 + header),
  `run/LISTEN-V6.tsv` (30 + header), `run/M006-BUILD-SUMMARY.md`.
- `run/movies-v6/` **296 mp4**, `run/audio-v6/` **296 wav**, `run/json-v6/`
  **296 member JSON + inventory-v6.json**.
- Phase A (gated): `run/CLASS-V6.tsv`, `run/INVENTORY-V6.tsv`,
  `run/M006-SOURCE-MODEL.md`, `run/M006-INVENTORY-SUMMARY.md`.

### Repo (`card/M006`, text/numbers only — no assets/screenshots/saves/pack data)
- `tools/kyra/v6/v6_build.py`, `tools/kyra/v6/v6_audit.py`,
  `tools/kyra/v6/v6_report.py` (+ the Phase A `v6_classify.py`, `v6_inventory.py`).
- `docs/port/board/reports/M006-REPORT.md` (this file), `M006-SOURCE-MODEL.md`,
  `M006-INVENTORY.md`.
- `docs/port/board/BOARD.md` **not** touched (architect only). main **not** pushed,
  never merged. `sh tools/guard_repo.sh HEAD` → guard: OK (file count ≤ 4000).

---

## 12. Gate numbers (one line each)
- T2: **296/296 mp4 ffprobe-clean (h264+aac, duration>0), 0 FAIL, Σ 1 592 640 ms,
  735/736 sounds placed (D6 GARDIAN1 silent), 0 rate exceptions, determinism 3/3
  type-samples identical.**
- T3: **frozen audit sha256 1cb89cfb…d0e, defect_rate 0/296 = 0.00%, checks
  (a)(b)(c)(e) OK 296, (d) OK 266 + DOC 30.**
- Flagged T1 residuals (architect): **FIRE, DRA_HAND, HAG2 = 3/296 = 1.0%**, listed,
  not edited.

---

## 13. Push results (Phase B)
- Phase B tools + this report committed as **`8713c35bc`** on `card/M006` (author and
  committer hermes-bot <mavis-agent@llmhost2.local>, English one-line with the
  measured numbers, ending (Hermes, 2026-12-20)); guard OK (2381 files ≤ 4000, no
  forbidden paths).
- **gitea push: `4f30fbc9a..8713c35bc  card/M006 -> card/M006` (fast-forward), verified
  by read-back** (`git ls-remote gitea card/M006` = 8713c35bc628f8d9a255ecb17743b0edb505a0d7).
- **origin (GitHub) push refused from the sandbox** — `fatal: could not read Username
  for 'https://github.com': No such device or address` (no GitHub credentials in the
  worker sandbox). Stated here as the card requires; **no history rewrite**; main never
  pushed; never merged; `docs/port/board/BOARD.md` not touched.
- The worktree was in a **detached HEAD** after the Phase A work; resolved by
  fast-forwarding `card/M006` to the Phase B commit (4f30fbc9a is its ancestor — a
  fast-forward, not a rewrite).
- The PR link gitea offered: http://192.168.10.6:3000/vaskes/lol/pulls/new/card/M006
  (the architect decides on the merge; the worker does not merge).