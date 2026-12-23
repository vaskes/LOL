# REPORT-T6 — WSA → videos: final report

Worker M001, 2026-12-18. ROOT=/home/vaskes/loltest/LOL.new.
Original tickets: docs/tickets/WSA-VIDEO-PIPELINE.md (md5 bc98116f...).
All numbers measured on 18.12 on llmhost1. Git commit/push was not performed (prohibited);
the only change to a tracked file: tools/graphics/wsa_metadata.py (T3.1 patch);
extracted/, game/audio/wav, game/graphics/png — unchanged (git status: 0).

## Counters

| stage | result |
|---|---|
| T0 audit | 529 WSA / 296 unique / 296 json; WSA video-only (529/529 parser OK, 0 tails) |
| T1 composites | 296/296 members: frames == json (count and dimensions); 165 — scene composites in member folders; 6 page-deltas |
| T2 delays | 296 segments; 137/296 differ from fallback-160 ms; 81 fallback; 17 multi-scene |
| T3 audio | before: 46/296 with sound; after: 60/296 (+38 sounds: 36 TIM voices + 2 tim-sfx); 236 silences documented; 156/156 wav: 44100 mono s16le, 0 missing, 0 master resamples; 43 members with sync discrepancy >10% |
| T4 assembly | 296/296 mp4 assembled and ffprobe-validated (100%, acceptance ≥95%); 964.2 s total; 16.4 MB; 0 failures |
| T5 export | 296/296 export/neural directories (clip.mp4 + audio_16k.wav + frames/); 139 MB; 3 samples checked with ffprobe |

## T0 — Audit and repro

Step: inventory, hexdump of 5 WSA + full parsing of 529, repro of bake/pack, spot-check of 10 json.
Done: AUDIT-T0.md; answer "WSA video-only" (offset table covers the file exactly
in all 529, no audio blocks in the format, wsamovie.cpp — frames only);
build break points: (a) no @-directories of composites (bake_animation.sh rc=1),
(b) frame_delay_ms from top-level json → fallback 160, (c) scale=640:400,
(d) -shortest, (e) no batch. run_port.sh pack: rc=0, bin not needed, composites
not created, tree idempotent (git clean).
Gate: passed (written answer + deliverable).
Not done: did not measure which duplicates (FIRE/WRITE3E/WRITE4E) were baked into the png tree.
Discrepancies with the ticket: "2251 WSA" — measured 529 (296 unique); png directories
are named <MEMBER>.WSA (not <MEMBER>); manifest tool_commit 94ba9b70 (not 17da676b).
Next: T1.

## T1 — Composites

Step: coverage of 296, pixel-diff of composites, analysis of the build_pack_colours.py recipe.
Done: COMPOSITES-T1.tsv (296 rows), T1-NOTES.md. 296/296: frames present, count ==
json, dimensions == json. Scene composites were baked by pack into member folders
(tree design: "De-duplication ... not in a separate <MEMBER>@<BACKGROUND>@<x>y
folder", build_pack_colours.py) — @-directories were NOT created (discrepancy with
the ticket recipe documented; the ticket allows "use pack if it builds itself"). Pixel-diff: ACCEPT/GERIM4/DRA_HAND — 0 pixels outside the film rectangle
differ from the background; ACCEPT inside 10015/16896 (film in place).
Gate: passed (296/296 ≥ 290/296).
Not done: 6 page-delta members (DARK, PUMP1-5) — in folders the deltas, not the screen
image (SKIP of pack); 16 scene members with transparent frame 0 (no background in
the scene table) — in T4 placed on black.
Next: T2.

## T2 — Delays and metadata

Step: reading the delay from scenes[].frame_delay_ms, segments, fallback.
Done: tools/kyra/build_segments.py → run/segments-T2.tsv + segments-T2.json
(296 members, segments [{start_ms, dur_ms, fps, delay_ms}]). 137/296 delays
differ from fallback-160 ms (distribution: 16 ms ×42, 128 ×44, 80 ×13,
96 ×13, 112 ×9, others; 4800 ms ×1 DRA_FOOT, 1120 ×1 DRA_HAND — hold animations).
81 members without census data → fallback 160 (source=fallback). 17 multi-scene:
alternative segments (each scene plays the whole film; segment fps 0 — for mp4).
json were NOT regenerated at T2 (actual delays are already in scenes[].frame_delay_ms;
T3.1 regenerated them for its own reason) — a separate script instead of a patch,
as the ticket allows.
Gate: passed (T4 assembler receives real fps per member).
Not done: frame distribution inside multi-scene films (census does not provide it).
Next: T3.

## T3 — Audio: coverage, sync, quality

Step: coverage audit (scripts + TIM + wav tree), export patch, ffprobe, sync.
Done:
- Audit (AUDIO-T3-audit.tsv, AUDIO-T3-coverage.tsv): before the patch, 250/296 json with
  empty sounds[]; categories: A=46 (sound present), B=13 (TIM voices), C=0, D=0,
  E=237 (not a single binding in scripts/TIM — silence in the game data).
  olol_loadSoundFile(track≥250) — this is MUSIC (LORE%02d, sound_lol.cpp:287),
  not SFX — was not included in sounds[] (rationale in the report).
- TIM voices: tools/graphics/tim_voices.py (traversal of tim.json chains: opcodes
  0x02/0x03/0x08/0x09/0x0A; attribution of VOC to the film of the last initialized
  slot; loops — one linear pass; outro CONGRATK — runtime special case).
  18 films with voices, of which 13 are part of the 296; 36 events, all 36 resolve
  to wav (English files; 13 VOC names without a source in the tree — FAKSHEL/FCONRAD/
  FKAT/FMIKE, in films CHAR1-4/VIRGIN, not part of the 296).
- Export patch (wsa_metadata.py): (1) default --asm → docs/port/census/asm
  (effect on the current 296: 0 added names — verified); (2) TIM voices and
  tim-sfx in sounds[] (source=tim-voice/tim-sfx). Regeneration of 296 json:
  +38 sounds in 14 members (46→60 with sound), other fields byte-for-byte (diff
  verified). Backup: run/json-backup-T3/, copy: run/json-new-T3/.
- Verification (AUDIO-T3.tsv, AUDIO-T3-sounds.tsv): 156/156 sounds: file exists
  (0 missing), pcm_s16le 44100 mono (0 deviations), masters untouched.
- Sync: 43 members with audio/clip discrepancy >10% — in tsv (flag SYNC>10%);
  splicing rules documented (below).
- T3.4 (audio inside WSA): N/A — T0 answered "video-only".
Gate: passed (audit in numbers; 60/296 with a track, 236 with a documented
reason for silence in AUDIO-T3.tsv; masters not resampled).
Not done / limitations:
- TIM voices without exact timing (chain delays were not converted to ms):
  splicing rules — at_frame sounds start at at_frame×delay; the rest (TIM in
  chain order) are spliced sequentially from 0; overlaps are summed
  (int16 clipping). Implementation: build_audio in tools/kyra/bake_movies.py.
- 6 "missing" sounds from the first audit — an artifact of the binding heuristic
  (slot index is reused); not "fixed", documented.
- Music (LORE) was not included in clips (not SFX of the film).
Next: T4.

## T4 — Assembler v2 + batch

Step: tools/kyra/bake_movies.py (batch), run of 296, ffprobe validation of each.
Done: run/movies/*.mp4 — 296/296 OK (acceptance ≥95%): H.264 CRF 16 preset slow,
yuv420p, native sizes (odd — pad to even: THRNDOOR 48x65→48x66),
without distorting proportions; AAC 44.1k 192k mono; length = max(video, audio) with
padding (tpad clone + apad, without -shortest); fps from segments-T2. Total
964.2 s, 16.4 MB. Audio masters: run/audio/<M>.wav (44100 mono s16le; sidecar).
BUILD-T4.tsv: 296 rows (member, status, frames, size, fps, duration, bytes,
audio). Failures: 0 (run/bake-T4.log).
Gate: passed.
Not done: 6 page-delta members (DARK, PUMP1-5) assembled, but the content is frame
deltas (T1 limitation); 17 multi-scene — fps of segment 0; exact timing of
TIM voices — see T3.
Next: T5.

## T5 — Export for neural processing

Step: tools/kyra/export_neural.py, run of 296, ffprobe 3 samples.
Done: export/neural/<MEMBER>/: clip.mp4 (copy of T4), audio_16k.wav (16000 Hz mono
s16le — derivative; the 44.1k master untouched; silent members — silence of clip length),
frames/ (composite frames). 296/296 OK (EXPORT-T5.tsv): 60 audio ok + 236 silence.
139 MB. Sample ffprobe: ACCEPT (176x120, 1.92s, audio_16k 1.611s), PIGGY
(320x200, 36.48s, 6.483s), THRNDOOR (48x66, 1.12s, silence 1.12s) — all passed.
Gate: passed (stretch ticket, fully completed).
Not done: open question to the operator about the target neural model — until an answer,
all three formats were made (as prescribed by the ticket); downscaling for the model was not
done (native resolutions).
Next: T6.

## T6 — Summary

Links to all tsv/artifacts: run/AUDIT-T0.md, run/COMPOSITES-T1.tsv,
run/T1-NOTES.md, run/segments-T2.{tsv,json}, run/AUDIO-T3{,-audit,-coverage,
-sounds}.tsv, run/tim-voices.{tsv,json}, run/BUILD-T4.tsv, run/EXPORT-T5.tsv,
run/movies/ (296 mp4), run/audio/ (60 wav), export/neural/ (296 directories).

### Not done (summary)

1. @-directories of composites were not created (tree design — composites in member
   folders; discrepancy with the ticket recipe documented in T1-NOTES.md).
2. 6 page-delta members (DARK, PUMP1-5): frame deltas, not a screen image.
3. TIM voices without per-frame timing (sequential splicing).
4. 13 VOC names without a source in the tree (FAKSHEL1-3, FCONRAD1-3, FKAT1-4,
   FMIKE1-3) — films CHAR1-4/VIRGIN are not part of the 296.
5. Music (LORE) was not included in clips.
6. 236 members are silent: not a single sound binding in scripts/TIM (reason in
   AUDIO-T3.tsv for each member).
7. Integration into the repo (gitea) — not performed (prohibited; by separate command).

### Not measured

- Visual (vision) review of mp4/composites — replaced by pixel diff and ffprobe.
- Which WSA duplicates (FIRE/WRITE3E/WRITE4E) were baked into the png tree.
- Audibility/quality of audio by ear (only ffprobe parameters and durations).
- Real fps of ffmpeg rendering (not timed; total of 296 clips ≈ minutes).
- Accuracy of converting TIM chain delays to milliseconds (not done).