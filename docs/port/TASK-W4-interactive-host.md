# TASK-W4 — interactive host: window, mouse, keyboard

## 0. Why this wave

`lolcore` today is a headless test harness: a frame is rendered into an offscreen buffer and dumped to a file,
input is possible only via `--key=CODE`, and keys are queued **before the game starts**
(`host/linux/lol_main.cpp`: `host.pushEvent(evt)` before `engine.run()`). Neither the port nor the reference has mouse or
window support: in `port/src/backends/platform/` there is only `null`.

The operator wants to launch the port themselves and poke at it with the mouse — this is needed both as a liveness check
and as a prototype of the window that will later appear in UE 5.8.

The contract for this already exists: `lolcore/host/lol_host.h` — `EventManager`, `Event`,
`Keymap`, `KeyCode`, `kEventKeyDown/kEventKeyUp/kEventMouseDown/kEventMouseUp/
kEventMouseMove` ✔. The task of the wave is to fill this contract with real input and show
the frame in the window.

## Phase 4.1 — window

* In `host/linux/` add a window backend: X11 (Xlib; Xvfb is already present in the sandbox ✔) or SDL2,
  if the package is available in the sandbox.
* Flag `--interactive` (and optional `--window=WxH`): instead of offscreen — a real
  window 320×200, each displayed frame is copied into the window (nearest-neighbour, no smoothing).
* **Without a window nothing changes**: the default mode (without `--interactive`) remains exactly
  as it is now; the gate `make -f lolcore/Makefile frame-gate FRAMES=600` must remain
  byte-for-byte green.

## Phase 4.2 — input

* Keyboard: X11 `KeyPress`/`KeyRelease` ⇒ `Event{kEventKeyDown|kEventKeyUp, kbd.keycode}`
  with a mapping table XK_* ⇒ the game's `KeyCode`; include the table in the report.
* Mouse: X11 `ButtonPress`/`ButtonRelease` ⇒ `Event{kEventMouseDown|kEventMouseUp, mouse.x/y}`;
  `MotionNotify` ⇒ `kEventMouseMove`. Coordinates are in the 320×200 frame coordinate system.
* Verification: a scenario that clicks a menu item must produce a frame different from the run
  without input (hashes in the report are mandatory).

## Phase 4.3 — external access to the screen

* In the sandbox: `Xvfb` + `Xtigervnc` (tigervnc-standalone-server is already installed ✔) or
  `x11vnc`; port 5901.
* Operator instructions: `ssh -L 5901:127.0.0.1:5901 workstation`, then a VNC client on
  `localhost:5901`. If there is no VNC client — a noVNC/websockify bridge with a URL through the same tunnel.
* Verification: a frame captured from the window (an X display screenshot) matches the frame from `--screenshot`.

## Phase 4.4 — document

* `docs/port/INTERACTIVE.md`: how to build, how to run, how to connect, which keys and
  buttons do what, limitations.
* In `docs/port/UE5-MAP.md` note: the window and input are the same layer that in UE will be
  `FViewport` + the `Input` module ✔.

## Gates

| | gate |
|---|---|
| G1 | `lolcore --interactive` opens a window under Xvfb and draws a frame (screen screenshot attached) |
| G2 | a mouse click changes the game state: the frame hash differs from the run without input |
| G3 | a key reaches the game: the event is visible in the input trace |
| G4 | external access: port 5901 is listening; the frame over VNC matches the frame from the dump |
| G5 | regression: `make -f lolcore/Makefile frame-gate FRAMES=600` is byte-for-byte green; `git diff -- lolcore/game port/src/engines` is empty |

## Prohibitions

* Do not touch the game logic (`lolcore/game`) or the ScummVM engine (`port/src/engines`).
* Do not break the harness: the default mode stays as it is now, byte-for-byte.
* No auto-launches or watchdogs on the host.
* Do not ask the operator questions; facts — as numbers in the report.
