# R008 — The review of the Windows story (read only)

Lane: read (review)
Area: F acceptance / D host
Status: backlog (after C009, C010, C011, C012 are delivered)
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Goal

The independent review of the Windows story by the other Qwen worker (the other host):
read the diff of the branches `card/C008`..`card/C012` (the merges on main and the
branches), reproduce on the kit every acceptance number, and write the verdict with the
findings. The reviewer does NOT fix the code and does NOT edit the board.

## Read first (only this)

- docs/port/board/README.md (the review policy), docs/port/notes/W42.80-THE-WINDOWS-BUILD.md
- docs/port/board/cards/C008-*.md .. C012-*.md (the acceptance of each card)
- the reports `docs/port/board/reports/C009..C012-REPORT.md`

## What to check

- the code: `host/windows/*` (no Linux-only API; the UTF-8→wide paths; the binary files;
  the static link; the CLI parity with `host/linux/lol_main.cpp` — every flag; the
  virtual-clock and mixer timeline semantics equal to Linux; the window: the key table
  and the mouse mapping; no core/host-linux changes);
- the numbers on the kit (the private copies `/tmp/pl/C008..C012/src` or your own
  `/tmp/pl/R008`): the cross build rc=0 and 0 errors, `file` of the exe (PE32+, static
  DLL list), the wine64 runs (scenarios A and B of C009, the interactive run under
  `xvfb-run` of C010, the `--dump-audio` sha of C011, the script of C012 from a clean
  `build-win`/`dist-win`) — the sha256 values EQUAL to the Linux build of the same
  sources and to the report; the Linux `build-x4` unchanged;
- the docs: README platform section, 10-KIT-RECIPES cross section, 00-PORT-MAP,
  30-STATE; `tools/build_windows.sh` from a clean state;
- the repository: no game images/saves/extracted files in the diff; BOARD.md not touched
  by the workers.

## Verdict

passed true / false, the findings with the evidence (file:line or the number), the table
expected vs measured; the report `docs/port/board/reports/R008-REVIEW.md`; push the
branch `card/R008` (GitHub, or gitea if refused in the sandbox); no fixes.
