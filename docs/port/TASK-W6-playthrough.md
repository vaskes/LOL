# W6 — Playthrough scenario: the port plays by itself

Waves W3 (code extraction), W4 (interactive host) and W5 (palette) are closed. Now the port
renders the correct colors and accepts mouse and keyboard. The next step is — **the port plays the game
by itself, following a recorded input scenario**, and this playthrough lives in the repository as an artifact.

Why this is needed (the goal of wave W2b, set by the operator): «a test tree for a playthrough from
start to finish». The input scenario is exactly that test tree: reproducible, verifiable
byte-by-byte, suitable both as a regression and as a basis for the port to UE5.8.

## What already exists (do not redo)

- `lolcore --path=DIR [--lang=en|fr|de] [--quit-frames=N] [--key=CODE] [--window=WxH]
  [--trace-input] [--dump-palette=PATH]` — the interface is currently like this (`host/linux/lol_main.cpp`).
- Virtual clock `--virtual-clock` — the frame gate is counted by it (`make -f lolcore/Makefile
  frame-gate FRAMES=N`).
- Palette gate: `lolcore/tools/check_palette.py`.
- Operator's desk: `lolcore/tools/vnc_session.sh` (VNC on 127.0.0.1:5901).

## Task

**Part 1 — the port reads the scenario.**

- Scenario format: text, one line per event, with `#` comments. Events: mouse
  movement in window coordinates (`mouse move X Y`), button press and release (`mouse down`,
  `mouse up`), key press (`key CODE`), and a **pause** (`wait N`).
- **The scenario timeline is by ENGINE ITERATIONS, not by rendered frames** (arbiter's decision,
  11.11.2026). Reason: while the game waits for the player, it renders nothing, and the frame counter stalls —
  a scenario tied to frames gets stuck at this point. Iterations are deterministic, frames are not.
  Therefore: `wait N` = N engine iterations; the host counts iterations **alongside** the frame counter and
  **does not touch** the frame counter.
- **Do not change the host's frame counter.** The parity with the oracle (frame gate) rests on it. Introducing
  a "wait frame" is not allowed: the counter will diverge from the oracle exactly at the wait point, and the main gate
  will cease to be the main gate.
- The playthrough log records **both quantities** — iteration and frame — so it is visible where
  the scenario stalled.
- Launch key: `--input=FILE` (path to the scenario). Existing `--key=CODE` and `--trace-input`
  are not broken.
- Determinism: the same scenario + the same `--virtual-clock` ⇒ the same picture
  on the same iteration (and on the same frame). This is the gate.

**Part 2 — the recorded playthrough.**

- A scenario that plays the game from the title screen to the first in-game achievement:
  title → «Start» → character selection (Conrad) → entering the first level (Gladstone/Castle) →
  first room inspection.
- The scenario and artifact frames live in the repository: `docs/port/playthrough/` (scenario) and
  `docs/port/images/` (frames). The scenario format is text, versioned in git.

**Part 3 — playthrough metrics.**

- The port needs a way to say **where** it ended up: the number of the current room/scene, the name
  of the location, the number of items taken, the number of flags set. Output to the log (and to
  `--dump-progress=FILE`, if that is more convenient) line by line, so that the playthrough can be judged from the log,
  not only from the picture.
- Report: how many rooms passed, which items were taken, which flags were set, where they were set.

## Gates

- **G1** — the scenario runs: the same file + `--virtual-clock` produces the same
  picture on the same frame (two runs, byte-for-byte equal). A screenshot after each event
  is written via `--quit-frames` or a separate key.
- **G2** — the playthrough is recorded: the scenario is in `docs/port/playthrough/`, frames of key points
  (title, menu, character selection, first room) are attached in `docs/port/images/`.
- **G3** — metrics: the playthrough log shows the room number, items, flags; the report
  contains numbers (how many rooms, how many items, how many flags).
- **G4** — regression: `make -f lolcore/Makefile frame-gate FRAMES=600` is green (byte-for-byte),
  `git diff <before W6>..HEAD -- lolcore/game/script lolcore/game/engine port/src/engines` is empty.
  The W4 rule "don't touch game logic" is back in force: in W6 the host, scenario,
  tools and metrics output are allowed; don't touch the game's scripts and scenes.
- **G5** — the palette isn't broken: `lolcore/tools/check_palette.py` is green, the colors in the window
  are normal (verify with a snapshot).

## Hints (verified, don't re-verify without need)

- The game window is 320×200; the first item of the title menu is **(170,31) in window coordinates**.
- Without a window manager the window isn't given focus ⇒ the window itself calls `XSetInputFocus` on
  open (`host/linux/lol_x11_linux.cpp`); the first click after that reaches the game.
- In real time the intro takes ~30–40 s, in `--virtual-clock` it flies by instantly ⇒ for the
  scenario use `--virtual-clock` and `wait N` in engine iterations, not "click and
  hope".
- Palette: the screen expands 6→8 bits itself (`Screen::setScreenPalette`), the host **must not**
  expand — that was the W5 defect.
- The ScummVM reference doesn't run on our data (no `SDL.h` for rebuilding; the patched
  binary starts up, but the game doesn't run) ⇒ the port's own oracle remains the frame reference.

## Rules

Don't ask the operator questions. Facts — as numbers and frames. Rollback — with a patch (`git apply -R`),
not `checkout --` and not `reset --hard`. Don't launch subagents. Each step — a separate commit,
push to `origin main` (credentials and git identity only in the container). `/tmp` in the sandbox is
`noexec` — don't run binaries from there. Don't kill the gateway. If you don't finish within the turn — record
the facts and stop.
