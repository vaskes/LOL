# MEDIA BOARD — WSA video pipeline (docs/media/board)

Project: WSA raw data -> verified video clips + clean audio for neural processing.
Repo convention: one card per step, one commit per step, pushed to gitea main, no history rewriting.
Worker dispatch: Hermes gateway sessions (QwenFlash@llmhost1), watchdog cron per dispatch.

| Card | Title | Executor | Session | Status | Validation |
|---|---|---|---|---|---|
| M001 | THE WSA VIDEO PIPELINE (v1) | Worker M001 | (dispatch 2026-12-18 ~03:30 UTC) | superseded | operator rejected: BIGVIC wrong audio, BOAT no audio |
| M002 | THE PROCESS REDO (v2) | Worker M002 | local-0436...04ba5 | superseded | operator: BRIDGE out of sync; BOAT file confusion |
| M003 | THE CHAIN-CLOCK SEMANTICS (v3) | Worker M003 | local-d0cb...7818 | cinematic class verified; close-up class open | architect: 296/296 probe-clean, fingerprint 5/5, BRIDGE 13.232 s = 827 ticks; operator: BOAT/BRIDGE good |
| M004 | THE SCRIPT DIALOGUE CLOSE-UPS (v4) | Worker M004 | local-5e49...74eed9 | in progress (T0/T1 verified, GO sent) | core-6 acceptance pending (ACCEPT 2688 ms + ACCEPT2@0; BIGVIC/BRUCLIFF/BRUFRANK/COMNDR2/BRUSAM must speak) |

Reports and tools land in this tree per verified step (docs/media/board/reports/, tools/kyra/v*/).
