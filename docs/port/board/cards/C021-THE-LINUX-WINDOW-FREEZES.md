# C021 — The Linux window freezes: the picked-up item and the main thread in the X11 socket

Lane: work (code: `host/linux/`; branch `card/C021`)
Area: D (host) / F
Status: backlog (the operator's report of 17.12; the follow-up of C019)
Card date: 2026-12-17, base: main 485a4e2

## The report

The operator (17.12.2026 ~18:45 local): "repro of the bug when dropping an item
from the inventory, it hasn't disappeared now, it lies on the ground - if you take it the mouse
cursor turns into the item icon, but you can't put it back into the inventory, and
you can't drop it on the ground, you can't do load game, i.e. the game isn't hung - music
plays but in fact only killprocess, you can't just close the window either. in the logs
spam about fps" + two screenshots:
1) the game window: the field of the dungeon, the message "Ginseng taken.", the
   leaf cursor on the field, the inventory bar with 7 items, the atlas panel with
   the legend; the picture looks normal, but nothing answers;
2) the terminal: "lolcore: the device did not take 46 frames of the sound"
   repeated, then "lolcore: the device was recovered (code -32) at 3701005 ms",
   then the same with 47 (the mixer spam is card C022).

## The facts (main 485a4e2, measured on the kit 17.12 15:55-15:58 UTC)

- the kit build `build-x4/bin/lolcore` (14:10 UTC: main + C005 + the getenv
  traces), the run `--path=/home/vaskes/loltest/LOL --lang=en --interactive
  --content-scale=4 --window=1280x800`; the display :0 is Xwayland under GNOME
  Wayland (`Xwayland :0 -rootless`, see the C019 report);
- C019 (docs/port/board/reports/C019-REPORT.md, merged 6bf2578): the field
  frame presents the whole window — `host/linux/lol_x11_linux.cpp:450 present()`
  packs 1280x800 pixels and `XPutImage` (:525) sends 4.096 MB through the X11
  socket every frame; `perf` of the operator's live process: X11Window::present
  39.75 % of the CPU, of it XPutImage -> _XSend -> xcb_writev -> writev 29.78 %,
  composeTrueColour 15.1 %; no MIT-SHM, no dirty rects; the operator's clicks
  are answered in 0.5-1 s;
- the architect's 5 samples of a live `lolcore` (PID 692455, started 18:55
  local AFTER the report — a new session, NOT the frozen one): the main thread
  was in `Screen::composeFrame` -> `presentTrueColour` (screen.cpp:3708), in
  `X11Window::present` (lol_x11_linux.cpp:502) -> libxcb -> `writev`, in
  `composeOverlay` of `movePartySmoothScrollUp`, in `delayMillis`; it handled a
  click (`clickedUpArrow` -> `moveParty`) during the sampling — the live session
  runs and is not a game-side spin; the mixer thread sleeps in `loop`
  (lol_mixer_linux.cpp:1051) — the audio goes on when the main thread is
  blocked;
- the hang watcher: `/tmp/pl/hangwatch.sh` (started 15:58 UTC by the architect
  on the kit) is running; when a `lolcore` main thread stops burning CPU for
  ~9 s it writes all-thread gdb stacks to `/tmp/pl/hangwatch/hang_<pid>_<time>.txt`
  and appends `watch.log`. LOOK THERE FIRST: if the operator repeats the freeze
  the stacks of the frozen process are the ground truth;
- the pickup path of the click: `clickedScenePickupItem` (gui_lol.cpp:1334) ->
  `removeLevelItem` -> `setHandItem` (items_lol.cpp:366) ->
  `_screen->setMouseCursor` (screen.cpp:8341) -> `_host->replaceCursor` ->
  `X11Window::setCursor` -> `applyCursor` (`XSync` at lol_x11_linux.cpp:635) ->
  `updateBackendScreen(true)` (a forced full present inside the input
  handler); the same iteration then presents again in `LoLEngine::update` ->
  `_screen->updateScreen()` and in `gui_drawScene(0)` -> `drawScene` ->
  `updateScreen()`; several consecutive full-window presents per click;
- the suspicion (to confirm or refute): the main thread blocks in the X11
  socket write when Xwayland does not drain the connection; the close message
  of the window manager (`ClientMessage`) is never pumped
  (`X11Window::pump` runs only from `LinuxHost::pollEvent`), the input is never
  read, the audio thread goes on. Also suspicious: `presentToWindow()` is called
  in `LinuxHost::pollEvent` BEFORE `_window->pump(*this)`, so the pump waits for
  the present.

## What to do

1. Measure the X11 host under a display the worker may use: Xvfb `:78`
   (1024x768x24, already running on the kit, `DISPLAY=:78 xdpyinfo`) or the
   worker's own Xvfb (e.g. `:79`); NEVER touch the operator's display :0, his
   running `lolcore`, the kit tree, `build-x4`, `saves/lol.100..119`.
   Run the tree of the branch in `/tmp/pl/C021/build` (never the kit tree) with
   `--interactive --content-scale=4 --window=1280x800` and a scripted input
   (the item-pickup / level1-walk recipe of 10-KIT-RECIPES.md; saves copied to
   /tmp/pl/C021/). Measure: bytes pushed to the X server per present
   (instrument `present()`), presents per second, the time inside `present()`
   (mean/max), the present-to-present distance, the CPU time (user+sys, 3 runs,
   median) and the longest block of the main thread; xdotool (installed) for
   the window close.
2. Fix in `host/linux/` (`lol_x11_linux.cpp/.h`, `lol_host_linux.cpp/.h`):
   a. present only what changed: dirty rows/rects (the screen already tracks
      the dirty rects for the headless host — check `Screen`/`Surface`), or
      compare with the last presented buffer; the static field must not send
      the whole window every 16 ms;
   b. MIT-SHM (`XShmPutImage` when the server allows it, fallback XPutImage) —
      if it works under Xvfb and Xwayland, measure the difference (the card
      asks for the numbers, not for SHM at any cost);
   c. no blocking round-trip in the input/cursor path: no `XSync` in
      `applyCursor`, no forced full present inside `setMouseCursor`
      (`updateBackendScreen(true)`); the cursor update is deferred to the next
      frame; a forced present exists only for Expose/ConfigureNotify;
   d. the pump first, then the present: `LinuxHost::pollEvent` pumps the X
      events before `presentToWindow()`, so the close message and the clicks are
      handled every iteration even when the present is slow;
   e. keep the 16 ms throttle and the frame parity.
3. Verify: the frames are identical to main (screenshot under Xvfb at the same
   iteration, sha256 equal); the headless gates green with the same numbers
   (check_playthrough item-pickup and level1-walk, the scripted runs of
   10-KIT-RECIPES.md); the A/B numbers on the kit under Xvfb.

## Acceptance (numbers)

- bytes per present at 1280x800 with a static field: before 4 096 000, after
  the dirty rows (the number); the presents per second and the time in
  `present()` (mean/max ms) before/after;
- the CPU time (user+sys) and the iterations/sec of the same scripted run
  (3 runs each, median) before/after; the longest block of the main thread;
- the close: the ClientMessage is handled in the iteration it arrives (the
  window closes under xdotool `windowclose` within N ms; before/after, the
  code path named);
- the screenshot under Xvfb at the fixed iteration sha256 equal to main; the
  headless gates green (item-pickup, level1-walk: the same shas);
- the report `docs/port/board/reports/C021-REPORT.md` from TEMPLATE-REPORT.md:
  the cause with file:line, the numbers before/after, the files changed.

## What not to touch

`docs/port/board/BOARD.md`; `lolcore/`, `tools/`, `port/`, `port/data/`,
`docs/port/scripts/`, the game data; the kit tree's `lolcore/`, `host/`,
`build-x4/`, `port/src` (work in `/tmp/pl/C021/`); the operator's display :0
and his running game; saves read-only; no game images/screenshots/saves in
the repository (numbers only); never push main, never merge.

## Deliverable

- the branch `card/C021` on top of main 485a4e2, pushed to origin (if the
  GitHub push is refused in the sandbox, push to the gitea
  `http://192.168.10.6:3000/vaskes/LOL.git` and say so in the report);
- `docs/port/board/reports/C021-REPORT.md`;
- final message: 10 lines pointing to the report.
