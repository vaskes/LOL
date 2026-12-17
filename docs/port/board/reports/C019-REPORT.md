# C019 — the report

Status: handover
Branch: card/C019, commit (see the push of the branch)
Date: 2026-12-17

## What was done

The card asked to bisect the lag of 17.12 to a commit and to fix it minimally in
`lolcore/`. The measurement was done first, as the card says, and it went two ways:

1. **The headless A/B of the window** (the kit, the x4 pack, the virtual clock,
   the same scripted field scenario, `/usr/bin/time -v`, 3 runs each): main
   `669e1bfe` against the commit before the window's graphics work `ee9cea6`
   (W42.72 — what the operator played "yesterday"). The two are equal within a
   few percent: **there is no code regression of the window in the headless
   field path** (the numbers below). The kit tree was verified byte for byte
   against main (the card's premise holds: main + the plot-20 blend + the
   `getenv`-gated trace stubs, all inactive), the packs C006/C007 are content-only
   rebakes (the same picture counts in the manifest), the level scripts are
   essentially unchanged.
2. **A passive perf profile of the operator's live session** (the operator's
   game was running on the kit at the time of the card: PID 574346,
   `build-x4/bin/lolcore --path=... --lang=en --interactive --content-scale=4
   --window=1280x800`, started 17:45, 51 min at the profile time). This is where
   the lag was measured: **40% of the main thread is `Screen`'s present path —
   `X11Window::present()` (host/linux/lol_x11_linux.cpp:450) pushes the whole
   window (1280x800x4 = 4.096 MB) with `XPutImage` over the X11 socket every
   frame** (`_XSend -> xcb_writev -> writev`), into kernel skb pages
   (`copy_page_from_iter`, `sock_alloc_send_pskb/alloc_pages`), with no MIT-SHM
   and no dirty rects. The operator's display is `:0` — an **Xwayland** server of
   a GNOME Wayland session (`gdm-wayland-session`, `Xwayland :0 -rootless`), the
   slowest consumer of a per-frame 4 MB put-image. When Xwayland/mutter does not
   drain the socket, `writev` blocks the game thread: the field keeps rendering
   (the main thread at 70% CPU, 39:49 CPU time in 51 min) and every input event
   waits for the next frame — the 0.5-1 s per click/key and the rare lost press
   of the operator. The intro/menu/prologue are fine because their frames are
   mostly static black padding (W42.75) and the engine asks less of the frame
   there; the field, the map and the inventory are the states that present the
   full composed frame every frame.

The cause is therefore **not in `lolcore/`**: the per-frame X11 traffic is made
by `host/linux/lol_x11_linux.cpp` (`present()`: the nearest-neighbour scale loop
over 1.024 M window pixels + the full `XPutImage`), which the card forbids to
touch. There is no minimal `lolcore/` change that addresses the measured cause,
so the card is delivered as a handover with the numbers and the next steps
below; no code was changed in this branch.

## The numbers

The scenario (`/tmp/pl/C019/in.txt`, the checked load-to-field script of W42.75
plus field interactions): `key 46`, Load (170,31), slot (160,75), wait, the
field clicks (302,42), (368,183), (160,100), (368,183), `key 257`; 43000
iterations; `--content-scale=4` (wide), `LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv`,
`--virtual-clock`, save `lol.101` copied to `/tmp/pl/C019/lol.000` (the SWAMP
level loads at iteration ~17004; the run makes 58941 `olol_updateBlockAnimations2`
script calls — the pit animation of level 11, equal in both builds).

| what | expected | measured |
|------|----------|----------|
| CPU time (user+sys, 3 runs) ee9cea6 (W42.72, "yesterday") | — | 175.45 / 204.65 / 180.43 s, median 180.43 s |
| CPU time (user+sys, 3 runs) main 669e1bfe (the kit's build-x4 binary) | the lag shows as a factor | 184.10 / 198.14 / 184.62 s, median 184.62 s |
| the factor main / ee9cea6 | >> 1 if the regression is in the window | **1.02** (the clean runs 1 and 3: 184.36 / 177.94 = 1.04; run 2 of both was inflated by the parallel runs on the shared kit) |
| perf of the headless main run (17 K samples, 99 Hz) | — | `LinuxMixer::_clock` 26.2% + `mixLoop` 11.5% (the virtual-clock spin, pre-existing), `composeTrueColour` 24.7%, `LinuxHost::getMillis` 8.4%, `composeFrame` 6.2%, the PNG path `decodePngRGBA` 3.2 + `getHost` 2.9 + `upperName` 1.3 + `adler32_z` 1.0 = 8.4%, `drawMapArtPart` 1.8%, `composeOverlay` 1.7% |
| perf of the operator's live session (12 s, 1087 samples, `-g`) | — | `X11Window::present` **39.75%** — inside it `XPutImage -> _XSend -> xcb_writev -> writev` 29.78%, of the kernel `copy_page_from_iter/_copy_from_iter` 13.7-14.0% and `sock_alloc_send_pskb -> alloc_pages -> get_page_from_freelist` 10.9-11.1% (of which `kernel_init_pages` 6.3%); `composeTrueColour` 15.1%, `composeFrame` 3.1%, `decodePngRGBA` 1.8%, `sock_def_readable` 1.7% |
| the operator's main thread | idle between frames | **70% CPU, 39:49 CPU time in 51 min** (the mixer thread: 4 s total, idle; the session is not CPU-starved — the kit load was 9-18 of 32 cores) |
| the X11 traffic per frame | — | the whole window 1280x800x4 = **4.096 MB per `XPutImage`**, every frame, socket, no SHM, no dirty rects; the scale loop of `present()` writes 1.024 M window pixels per frame |
| the kit tree vs main (the card's premise) | main + C005 + stubs | verified: `diff -rq` of `lolcore/` and `host/linux/` — 9 files differ, all `getenv`-gated stubs (`LOL_TRACE_ICE`, `LOL_FB_DIR`, `LOL_ANIM_DIR`, `LOL_TRACE_BAND`, `LOL_TRACE_ART`, `w76DumpArt`) + comments + one whitespace-only block in `screen.cpp` (the plot 16/20/48 blend code is identical); `host/linux/` byte-identical |
| the packs C006/C007 | a lead of the card | content-only rebakes: `manifest_x4.tsv` 23262 lines now vs 23263 before, AUTOBUT.SHP 244 and GAMESHP.SHP 89 pictures — the same counts as before; the runtime lookups cannot change |
| the level scripts (the kit-only data, regenerated 17.12 01:02) | a candidate of the window | `LEVEL11.INF.lua` 5706 -> 5798 lines (the 94-line diff is the pit logic of W42.74; the 18 `updateBlockAnimations2` calls unchanged), `LEVEL1/2.INF.lua` 2-line diffs |

**Not measured / not known:** the operator's yesterday session (the binary, the
launch flags and the state of that day were not kept — in particular whether the
window size and the display were the same); the state of Xwayland/mutter between
yesterday and today (an environment change would explain "it was not like this
yesterday" without any code change — the window's code did not touch the X11
present path except the `gameOriginX` line of W42.75); the present rate per
second of the live session (no strace was attached to the operator's process);
the map page (`displayAutomap`) and the inventory screen were not reached by the
scripted scenario (no `parch.cps` load in the run log — the click (302,42) does
not open the map page; the button coordinates of `clickedAutomap` were not
found in the time left).

## The commands that reproduce

    # the headless A/B (the kit):
    ssh llmhost1
    mkdir -p /tmp/pl/C019 && cp /home/vaskes/loltest/LOL/saves/lol.101 /tmp/pl/C019/lol.000
    # /tmp/pl/C019/in.txt — the script above; /tmp/pl/C019/run3.sh — the 3-run /usr/bin/time -v loop
    # the trees of the two commits: git archive <sha> | ssh llmhost1 'tar x -C /tmp/pl/C019/src-<sha>'
    cd /tmp/pl/C019/src-<sha> && make -f lolcore/Makefile BUILD=/tmp/pl/C019/build-<sha> -j16
    bash /tmp/pl/C019/run3.sh /tmp/pl/C019/build-ee9cea6/bin/lolcore ee9cea6 43000 4
    bash /tmp/pl/C019/run3.sh /home/vaskes/loltest/LOL/build-x4/bin/lolcore kitproxy 43000 4
    # grep "User time\|System time" /tmp/pl/C019/<tag>-time*.txt

    # the live profile (the operator's session was running; a passive attach):
    ssh llmhost1 'ps aux | grep "lolcore --path" | grep -v grep'   # the PID
    ssh llmhost1 'perf record -p <PID> -F 99 -g -o /tmp/pl/C019/perf-live.data -- sleep 12 && \
      perf report -i /tmp/pl/C019/perf-live.data --stdio --no-children --percent-limit 1'

## The push

The GitHub push of the branch was refused in the sandbox (`could not read
Username for 'https://github.com'`); as the card says, the branch `card/C019`
(commit `2f86162d` + this note) is pushed to the gitea
`http://192.168.10.6:3000/vaskes/LOL.git` (new branch card/C019, 2026-12-17).

## The files changed

None. The branch holds this report only. The cause is in `host/linux/`
(forbidden by the card) or in the environment; a `lolcore/` change cannot fix
the measured cost, and inventing one without a measured effect would be worse
than the handover.

## The verdict / the finding

- The window of the commits (ee5cca0..955b19f, the packs C006/C007) contains no
  measured regression of the headless field path: main = ee9cea6 within 2-4%
  (3 runs each, the same scenario, the same data).
- The lag of the operator was measured live: the field frame presents the whole
  window (4.096 MB) with `XPutImage` over the socket every frame
  (`host/linux/lol_x11_linux.cpp:450 present()`, the `XPutImage` at :525), into
  an Xwayland display; the game thread blocks in `writev` when Xwayland does not
  drain, and the input waits for the next frame. The engine-side per-frame cost
  (`composeTrueColour` 15-25%, `composeFrame` 3-6%, the PNG decode path ~8%)
  adds to it but is not new in the window.
- "It was not like this yesterday" is not explained by the window's code; the
  candidates are the environment (the Xwayland/mutter state, the window size,
  the display of the operator's session) or a state of the game not reached by
  the scripted scenario (the map page, the inventory screen).

## Open questions and next steps

1. **The operator's side (cheap, first):** relaunch on a native X session or on
   the Xvfb `:78` with a VNC view, or with a smaller `--window=`; if the lag
   disappears, the X11 path under Xwayland is confirmed as the cause and the
   fix is the host-side one below. Also: was the window size / the display the
   same yesterday?
2. **The host-side fix (a new card, `host/linux/` — the architect's zone):**
   present with MIT-SHM (`XShmPutImage`) or with dirty rects instead of the
   full `XPutImage` per frame; the Windows host of C010 already throttles the
   present to 16 ms — the Linux host has no throttle at all.
3. **The lolcore-side opportunity (a new card, measured first):** `composeTrueColour`
   (15-25% of the frame in both profiles) and the runtime PNG decode path
   (~8%: `decodePngRGBA`/`getHost`/`upperName`/`adler32_z` — some pictures are
   decoded at run time, find which ones and cache them) are the per-frame costs
   a `lolcore/` card could cut; they are not the regression of the window but
   they lower the floor of the frame time and with it the input latency.
4. The map page and the inventory screen were not measured (the scenario did not
   reach them): a follow-up scenario needs the button coordinates of
   `clickedAutomap` (button 0x5C of the list, `staticres_lol.cpp:693`) and the
   inventory screen key.