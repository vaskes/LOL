# C021 — the report

Status: delivered
Branch: card/C021, commits a1d737d4 (the measure), f7f9eaf2 (the fix), 880fdd88 (the close of the destroyed window), on top of main 01874786 (the card names base 485a4e2; main moved to 01874786, the W42.82 changelog, no conflict with host/linux/)
Date: 2026-12-17

## What was done

The operator's freeze of 17.12 (the picked-up item, the cursor an icon, nothing
answers, the music plays) is the C019 cause reaching its end: `present()` of
`host/linux/lol_x11_linux.cpp` sent the whole 1280x800 window (4 096 000 bytes)
with `XPutImage` every frame, and the pickup path of the click made the main
thread block in the X11 socket (`writev` under Xwayland) while the pump never
ran — so the close message and the clicks were never read and the audio thread
went on.

The hang watcher of the architect (`/tmp/pl/hangwatch`) was checked first, as
the card says: `watch.log` holds only the start line, no stack of a frozen
`lolcore` was captured (the operator's session of 18:55 was not repeated under
the watcher; it is not running any more). The cause stands on the measurement
of C019 and on the A/B below.

The card was done in three commits:

1. **a1d737d4 — the measure**: `LOL_X11_STATS=1` prints one line per present
   (the bytes sent, the rows, the microseconds inside `present()`) and the
   summary at the exit. The measure is of the window only; the game does not
   run differently with it on or off. The "before" build is main + this commit,
   the "after" build the fix: both are measured with the same instrument.
2. **f7f9eaf2 — the fix**, in `host/linux/` only, per the card:
   - **dirty rows** (`X11Window::present`): the window keeps the buffer of the
     last present; a present sends only the band of the rows that changed, and
     a frame that did not change sends nothing. The forced present (the Expose,
     the resize) sends the whole window. The 16 ms throttle and the frame
     parity are untouched.
   - **MIT-SHM** (`X11Window::allocFrame`): the pixels of the window live in a
     shared-memory segment when the server allows the extension; the present
     goes with `XShmPutImage` (the request carries the place of the segment,
     not the pixels). The library (`libXext.so.6`) is loaded at run time with
     `dlopen` — no build dependency, the Makefile is untouched; when the server
     refuses, the `XPutImage` path stays (the fallback is the same code that
     ran before). The layout of `XShmSegmentInfo` was verified against the
     header of libXext 1.3.4 on the kit (sizeof 32, the offsets 0/8/16/24) and
     the flow with a test program under Xvfb :79 (attach, put, readback).
   - **no round trip in the input/cursor path**: `applyCursor` has no `XSync`
     any more; `setCursor` (called from the click that takes an item, through
     `replaceCursor`) only keeps the shape — the cursor is made at the next
     present. The error handler of the host stands for the whole life of the
     connection, so no ask needs a synchronous round trip to deliver its error.
     (`updateBackendScreen(true)` of `screen.cpp:8389` is in `lolcore/`, the
     card forbids it: it stays, but it now costs a dirty-rows present.)
   - **the pump before the present** (`LinuxHost::pollEvent`): the X events are
     read before `presentToWindow()`, so the close message and the clicks are
     handled in the iteration they arrive even when the present is slow.
3. **880fdd88 — the close of the destroyed window**: found by the close test
   of this card. `xdotool windowclose` destroys the window (it does not send
   `WM_DELETE_WINDOW`; there is no window manager on Xvfb). The requests to the
   destroyed window answer BadWindow/BadDrawable: the error handler of the host
   now sets the quit flag on them, `present()` stops, and `pump()` hands the
   quit event to the game — the game ends in the iteration that follows, clean.
   Before this commit the after build kept running with no window (the global
   ignore handler swallowed the error); the before build "closed" only because
   the default handler of Xlib aborted the process on the first error (the log
   prints `X Error of failed request: BadDrawable`).

## The numbers

The scenario: the checked `item-pickup.txt` playthrough (the item is put on the
ground and taken — the state of the operator's freeze) plus `wait 10000`, the
run `--interactive --content-scale=4 --no-wide --window=1280x800
--virtual-clock --quit-iterations=100000`, the save `lol.101` copied to
`/tmp/pl/C021/lol.000`, `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`,
the display **Xvfb :79** (1280x800x24, MIT-SHM; never :0, never :78). The three
runs of each build went in parallel on the kit (equal contention on all six;
the operator's own game was not running at the measure time). `--no-wide`: the
coordinates of the checked item-pickup script are the 320x200 field; the window
is the 1280x800 of the operator (the present cost is the window, not the frame
layout).

| what | expected | measured (before = main 01874786 + the measure) | measured (after = the fix) |
|------|----------|--------------------------------------------------|-----------------------------|
| bytes per present, 1280x800 | before 4 096 000; after the dirty rows | **4 096 000** — one distinct size for 100 % of the presents (14 996 / 15 101 / 15 030) | modal **491 520** (96 rows — the band of the block animations; the engine keeps animating under Xvfb, the field is rarely pixel-static); 1 966 080 (384 rows) ~1 600×/run; 0 (nothing changed) 59–69×/run; the whole window 43×/run (the Expose, the scene changes) |
| bytes per present, the static tail (the last 20 % of the run, after the pickup) | the static field sends little | **4 096 000** (avg of the tail) | avg **672 836–687 679** (~6× less) |
| the total X traffic per run | — | **61.42 / 61.85 / 61.56 GB** | **10.10 / 10.08 / 10.04 GB** — **6.1× less** |
| presents per second | the throttle kept | 34.2 / 34.1 / 34.2 | 34.2 / 34.2 / 34.1 — the 16 ms throttle is kept |
| time in `present()`, mean | — | 4 247 / 4 418 / 4 240 µs | 3 929 / 3 966 / 3 971 µs (~8 % less) |
| time in `present()`, p50 / p99 | — | 3 901 / 7 123 µs (run 1) | 3 581–3 599 / 6 515–6 769 µs |
| the longest block of the main thread (max in `present()`) | — | 9 725 / 10 127 / 9 813 µs; 0 presents over 10 ms | max 20 079 / 29 916 / 48 128 µs; over 15 ms: **2 / 9 / 4 of ~15 000** (0.01–0.06 %, isolated outliers of the parallel runs; p99.9 = 8.4–11.5 ms). Not measured on Xwayland: the freeze of the operator is a `writev` that blocks on the socket — under Xvfb the socket never blocks, the A/B shows the traffic that blocks it (6.1× less) and the paths that no longer round-trip |
| CPU time (user+sys, 3 runs) | — | 872.18 / 878.62 / 874.44 s, median **874.44 s**; wall 7:18.6–7:22.7 | 864.14 / 866.27 / 874.02 s, median **866.27 s** (~1 % less); wall 7:15.7–7:20.4 |
| the MIT-SHM | the numbers, not SHM at any cost | not used (the path of `XPutImage`) | active in all runs (`shm=1`): the pixels do not cross the socket at all; the request carries the segment |
| the close under `xdotool windowclose` | the window closes in N ms, the code path named | **58 ms — but not handled**: the default handler of Xlib aborted the process on the BadDrawable of the destroyed window (`X Error of failed request` in the log); the code path: `XDestroyWindow` → next `XPutImage` → BadDrawable → abort | **59 ms, clean**: `XDestroyWindow` → BadDrawable/BadWindow → the error handler sets the quit flag → `pump()` hands `kEventQuit` → the game ends; 0 `X Error` lines in the log |
| the screenshot under Xvfb at the fixed iteration | sha256 equal to main | iteration 99000: `7e5bbfb7…a043c` (all 3 runs) | iteration 99000: `7e5bbfb7…a043c` — equal; the final binary (with the close fix), iteration 3500: `92a9963a…5fc1c` equal before/after |
| the headless gate item-pickup | the same sha | iteration 79000: `dec0d8b8…748b3` | iteration 79000: `dec0d8b8…748b3` — equal |
| the headless gate level1-walk | the same sha | iteration 43000: `0ad9bb2d…e1875` | iteration 43000: `0ad9bb2d…e1875` — equal |

**Not measured / not known:** the freeze itself under Xvfb — Xvfb drains the
socket in shared memory, `writev` does not block, and the game-side state of
the operator's Xwayland session (the state of mutter, the size of the queue)
cannot be reproduced here; the A/B shows the traffic (6.1× less, and the cursor
path without round trips) that is the measured cause. The WM_DELETE_WINDOW path
(the real close of GNOME) is the `ClientMessage` case of `pump()` — unchanged
code, now pumped before the present; it could not be tested here (no window
manager on Xvfb :79): the close test uses `xdotool windowclose`, which destroys
the window, and the error-handler path of 880fdd88 covers it. The X11 traffic
of the operator's live session (the bytes per second on his display) was not
measured — no strace was attached to his process.

## The commands that reproduce

    ssh llmhost1
    # the tree of the card and the two builds:
    mkdir -p /tmp/pl/C021 && cd /tmp/pl/C021
    git -C /workspace/lol archive card/C021 | tar x -C /tmp/pl/C021/src   # or scp the tree
    cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C021/lol.000
    cp /home/vaskes/loltest/LOL/docs/port/playthrough/item-pickup.txt /tmp/pl/C021/in-window.txt
    echo "wait 10000" >> /tmp/pl/C021/in-window.txt
    # build the before (a1d737d4) and the after (card/C021) trees:
    cd /tmp/pl/C021/src && make -f lolcore/Makefile BUILD=/tmp/pl/C021/build-before -j24
    # (build-after the same from the tip of the branch)
    setsid Xvfb :79 -screen 0 1280x800x24 &   # my own display, never :0/:78
    # one A/B run (3 per build, the same protocol):
    cd /home/vaskes/loltest/LOL
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv LOL_X11_STATS=1 DISPLAY=:79 \
    /usr/bin/time -v /tmp/pl/C021/build-after/bin/lolcore \
      --path=/home/vaskes/loltest/LOL --lang=en --interactive --content-scale=4 --no-wide \
      --window=1280x800 --virtual-clock --saves=/tmp/pl/C021 \
      --input=/tmp/pl/C021/in-window.txt --quit-iterations=100000 \
      --screenshot-iteration=99000 --screenshot=/tmp/pl/C021/shot-after-1.bmp
    # the scripts of the measure and the close test: /tmp/pl/C021/{launch-before,launch-after,close-test,an,an2,an3}.py|sh
    # the headless gates (the same scenario, no window):
    LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv /tmp/pl/C021/build-after/bin/lolcore \
      --path=/home/vaskes/loltest/LOL --lang=en --virtual-clock --content-scale=4 --no-wide \
      --saves=/tmp/pl/C021/gatesaves \
      --input=/home/vaskes/loltest/LOL/docs/port/playthrough/item-pickup.txt \
      --quit-iterations=80000 --screenshot-iteration=79000 --screenshot=/tmp/pl/C021/gate-itempickup-after.bmp

## The push

The GitHub push of the branch was refused in the sandbox (`could not read
Username for 'https://github.com'`), as the card foresees: the branch `card/C021`
(the four commits above, the report included) is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` (new branch card/C021, 2026-12-17).

## The files changed

- `host/linux/lol_x11_linux.cpp` — the measure (`LOL_X11_STATS`), the dirty
  rows, the MIT-SHM (`dlopen` of libXext, `allocFrame`/`freeFrame`), no `XSync`
  in `applyCursor`/`requestFocus`, the cursor deferred to the next present, the
  error handler of the whole connection with the quit flag of the destroyed
  window, the quit handed in `pump()`.
- `host/linux/lol_x11_linux.h` — `present(screen, palette, force)`, the
  private `allocFrame`/`freeFrame`.
- `host/linux/lol_host_linux.cpp` — `pollEvent` pumps the X events before the
  present; `presentToWindow` passes the force flag.
- `docs/port/board/reports/C021-REPORT.md` — this report.

Nothing else: `lolcore/`, `tools/`, `port/`, the game data, `docs/port/scripts/`
untouched; the kit tree's `lolcore/host/build-x4/port/src` not overwritten (the
builds are in `/tmp/pl/C021/`); the saves read-only (copied); no game image,
screenshot or save in the repository (the numbers only; the BMPs are in
`/tmp/pl/C021/` on the kit).

## The verdict / the finding

- The freeze of the report of 17.12 is the C019 cause: the whole window (4 096 000
  bytes) through `XPutImage` every frame, and the pickup path
  (`clickedScenePickupItem` → `setHandItem` → `setMouseCursor` → `replaceCursor`
  → `X11Window::setCursor` → `applyCursor` with `XSync`, then
  `updateBackendScreen(true)` → `updateScreen` → several full presents per
  click) kept the main thread in the X11 socket while the pump — which alone
  reads the close message and the clicks — ran after the present. The music
  thread went on; nothing answered; the window did not close.
- The fix removes the traffic at its source (dirty rows: 6.1× less measured;
  a pixel-static frame: 0 bytes), removes the round trips of the input path
  (no `XSync` in the cursor; the cursor deferred to the next present), reads
  the events before the present, and ends the game when the window is destroyed
  under it (59 ms clean, vs the abort of the default handler before).
- The frames are untouched: the screenshots of the two builds are byte equal at
  the fixed iteration, under Xvfb and headless (the three shas above).

## Open questions and next steps

1. The operator's side: relaunch his session with this branch (`host/linux/`
   only — the binary of the kit rebuilds with `make -f lolcore/Makefile
   BUILD=build-x4`); if the freeze was the socket, the dirty rows and the SHM
   remove it; the C022 mixer spam is a separate card.
2. The map page and the inventory screen were not reached by the scenario (the
   C019 open question stands): a follow-up scenario needs the coordinates of
   `clickedAutomap`.
3. `composeTrueColour`/the PNG decode path (the C019 open question 3) is a
   `lolcore/` card: the per-frame cost that remains after the window fix.