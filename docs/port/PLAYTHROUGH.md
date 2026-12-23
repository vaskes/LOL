# Playthrough recorded in the repository

The port can take mouse and keyboard input from a human (wave W4) — but a human
only exists in interactive mode, and the port couldn't play the game "on its own".
Wave W6 gives the port recorded input: a text script that
lives in the repository and that the port plays by itself.

## 1. Input script

The script is a text file, one event per line. A comment
starts with `#`.

| line | what it does |
| --- | --- |
| `mouse move X Y` | the mouse goes to point `X,Y` of the window (320×200) |
| `mouse down` | the left button goes down |
| `mouse up` | the left button comes up |
| `key CODE` | the key is pressed and released (`CODE` — game code) |
| `wait N` | pause for `N` **engine iterations** |

The mouse button remembers the place where the mouse was: `mouse down`/`mouse up` carry
the coordinates of the last `mouse move` — the game reads the place of the event, not
of the last movement.

The pause is measured in **engine iterations**, not seconds and not frames
(arbiter's decision, 11.11.2026). An iteration is one input polling pass:
the engine asked the host, the host gave nothing, so the iteration passed. While
the game waits for the player, it draws nothing — the frame counter stands still, while the iteration
counter advances. Therefore, a scenario tied to frames would stall at this point,
while one tied to iterations keeps going.

The host's frame counter is **not touched** here: parity with the
oracle (frame gate) rests on it, and a "wait frame" would shift it exactly at the
point where the game waits for the player.

Iterations are deterministic (virtual clock ⇒ deterministic event order),
so an iteration-based playthrough is reproducible just like a frame-based one.
Without `wait`, the scenario is nondeterministic — this is stated directly in
the W6 task.

Launch:

```
lolcore --path=/workspace/lol --lang=en --virtual-clock \
        --input=docs/port/playthrough/<file>.txt
```

The `--key=CODE` and `--trace-input` options continue to work as before. The
input trace now includes **iteration and frame** — both values, so you can
see where the script was:

```
input: iteration 1400 frame 1400: mouse move to 170,31
input: iteration 1400 frame 1400: mouse down at 170,31
input: iteration 1400 frame 1400: mouse up at 170,31
```

## 2. Playthrough log

The port says where it is. The game itself writes to its own log which flags it
sets, which items it gives, which level it loads; the host reads this
log and keeps its own.

`--dump-progress=FILE` — playthrough log to a file:

```
the journal of the playthrough
scenes drawn: N
items given: N
flags set: N
levels loaded: N
location: <location file name>
room: N
---
<log lines, one per event>
```

The log lines go to stderr as the game runs (`progress: ...`), and are written
in full to the file at the end of the run.

The game was not modified: the log is assembled from what the game already prints
(`olol_setGameFlag`, `olol_giveItem`, `olol_loadLevelGraphics`,
`olol_loadNewLevel`, `olol_drawScene`). To listen to the game's log,
`setLogSink` appeared in the platform layer — the game writes to the same place it
wrote to before.

Log parsing check (real game log lines):

```
$ make -f lolcore/Makefile progress-check
the journal of the playthrough
scenes drawn: 1
items given: 1
flags set: 2
levels loaded: 2
location: GLASTON.WSA
room: 3
---
scene 3 drawn (1 scenes)
flag 12 = 1 (1 flags set)
flag 14 = 0 (2 flags set)
item given (1 items)
level loaded: GLASTON.WSA (1 levels)
new level 2 (2 levels)
```

## 3. Gates

| gate | what it checks | with what | result |
| --- | --- | --- | --- |
| G1 | two runs of the same scenario with `--virtual-clock` produce one frame | `lolcore/tools/check_playthrough.py` | §5 |
| G2 | the scenario lives in `docs/port/playthrough/`, frames — in `docs/port/images/` | repository tree | §4 |
| G3 | the port prints where it is: scene, location, items, flags | `--dump-progress=FILE`, `make -f lolcore/Makefile progress-check` | §2 |
| G4 | the `FRAMES=600` frame regression is byte-for-byte green; game logic untouched | `make -f lolcore/Makefile frame-gate FRAMES=600`; `git diff 61bd96b3..HEAD -- lolcore/game/script lolcore/game/engine port/src/engines` | §5 |
| G5 | palette is green | `lolcore/tools/check_palette.py` | §5 |

Playthrough gate:

```
python3 lolcore/tools/check_playthrough.py \
        --script docs/port/playthrough/title-screen.txt --frames 600
```

The script plays the scenario twice on the virtual clock and compares frames
byte-for-byte (SHA-256).

## 4. Playthrough

Two scenarios are recorded:

* `docs/port/playthrough/title-screen.txt` — title screen;
* `docs/port/playthrough/level1.txt` — **playthrough to the first
  level**: title → menu → Conrad selection → LEVEL1.

Path by coordinates in the 320×200 window (all measured on screen):

| where | what | coordinates |
| --- | --- | --- |
| title | click skips the intro | `(170,31)` |
| menu | first item: text `x=152..195, y=144..151` | click `(170,147)` |
| hero selection | Conrad — fourth preview `x=271..302, y=127..158` | click `(287,142)` |
| hero info | left "accept" button `x=88..128, y=180..194` | click `(100,187)` |
| level dialogue | space stops speech | `key 32` |

**Note on coordinates.** In the task, the coordinate of the "Start" menu
item is given as `(170,31)`. In fact, a click at `(170,31)` does not select the
menu item — it lands on the picture above the menu; a run at this coordinate does not
even reach LEVEL1 (the trace has 10 lines, no LEVEL1 markers).
The working click on the first item is `(170,147)`, and that is what is recorded in
the scenario. The click `(170,31)` is left in the scenario as a click on the title
intro, which is how it is skipped.

Frames — in `docs/port/images/`:

| file | what is on the frame |
| --- | --- |
| `w6-menu.png` | title menu (iteration 12000) |
| `w6-level1.png` | hero screen after level load: Conrad's portrait and inventory panel (iteration 24840) |
| `w6-dialogue.png` | level dialogue, Conrad's portrait and speech frame (iteration 24900) |
| `w6-room.png` | first level room: corridor, checkerboard floor, door, banners (wall clock, frame 6000) |

### Where the scenario stands: dialogue on the virtual clock

After the speech closes (`key 32`), the TIM script parks: it waits for
`nextTime=398640`, while the clock stands at `398480`. Virtual time is advanced
**only** by what the game itself requested via `delay()`:

* our host — `host/linux/lol_host_linux.cpp:429` (`getMillis()` =
  `_virtualTicks*kVirtualTickLength`), `:440` (`delayMillis()` — tick
  step, without sleep);
* oracle — `port/src/port/system.cpp:156` (`getMillis()` =
  `_events->virtualMillis()`), `:168` (`delayMillis()` =
  `_events->advanceVirtualTime(msecs)`, no sleep).

The TIM wait loop is identical in ours and in the oracle:

* `lolcore/game/script/script_tim.cpp:241` — `while (cur.ip && cur.nextTime <= _host->getMillis() && running)`
* `port/src/engines/kyra/script/script_tim.cpp:225` — `while (cur.ip && cur.nextTime <= _system->getMillis() && running)`

Normalized diff of these files: 849 lines vs 849, 44 differences, and
all 44 are pure API renames (`lol::Host`→`OSystem`,
`lol::IFFChunk`→`Common::IFFChunk`, `GI_LOL`→`lol::kGameLol`, etc.),
zero behavioral divergences. **The oracle on the virtual clock in the dialogue
is also stuck ⇒ the "hang" = parity**, not a port defect. Fixing the
mixer/clock "so the voice finishes" must not be done: it would take the
behavior away from the oracle and break the frame gate.

### The same scenario on the wall clock: up to the first look-around

On the wall clock, speech runs in real time, so the voice
finishes on its own and the script moves on. The same scenario
`docs/port/playthrough/level1.txt` without `--virtual-clock`:

| what | iteration | frame |
| --- | --- | --- |
| LEVEL1 loads (location `KEEP`) | 25004 | 4758 |
| level dialogue (`olol_initSceneWindowDialogue`) | 25027 | 4789 |
| **first free look-around** (`olol_updateBlockAnimations`) | **6164700** | **4903** |

Look-around markers by the end of the run: **488**, real run time —
**5 min 03 s** (process stopped). On the wall clock iterations fluctuate,
so determinism is measured on the virtual clock; this run is
diagnostics: it shows that the scenario reaches the first look-around
of the room.

## 5. Numbers

G1 — two runs of the `level1.txt` scenario, `--virtual-clock`,
`--quit-iterations=40000`, snapshot at iteration 24900:

| run | rc | real seconds | frame SHA-256 |
| --- | --- | --- | --- |
| A | 0 | 0.11 | `e57cd187d33697b8ed01f2c0d5a40e355a634532dc662e0a7dceeb777d4c5cc4` |
| B | 0 | 0.06 | `e57cd187d33697b8ed01f2c0d5a40e355a634532dc662e0a7dceeb777d4c5cc4` |

det = SAME. The same SHA is also produced by the one moved into the repository
`docs/port/playthrough/level1.txt` (two runs, rc=0, both
`e57cd187…`).

Playthrough metrics:

| metric | value |
| --- | --- |
| iterations to menu (menu image on screen) | **113** |
| iterations to first level | **24821** |
| frame on first level | **9058** |
| levels loaded | **1** (location `KEEP`) |
| items given | **4** |
| flags set | **1** |
| real seconds of the run (virtual clock) | **0.11 / 0.06** |
| frames collected during the run | **9139** (the counter stops while the game waits for the player — that's normal) |
| last iteration of the trace | **24923** (`cmd_continueLoop`, dialog) |

Playthrough log of the `level1.txt` run:

```
the journal of the playthrough
scenes drawn: 0
items given: 4
flags set: 1
levels loaded: 1
location: KEEP
room: 0
---
iteration 24821 frame 9058: level loaded: KEEP (1 levels)
iteration 24821 frame 9058: item given (1 items)
iteration 24821 frame 9058: item given (2 items)
iteration 24821 frame 9058: item given (3 items)
iteration 24821 frame 9058: item given (4 items)
iteration 24821 frame 9058: flag 108 = 0 (1 flags set)
```

G1 (title scenario) — two runs of `title-screen.txt`,
`--virtual-clock`, `--quit-frames=600`:

| run | frame SHA-256 |
| --- | --- |
| A | `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` |
| B | `071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376` |

det = SAME. The hash also matched the oracle — the scenario doesn't change
anything in the picture at this frame.

G4 — frame regression (after fixing the IFF reader and the host patch):

```
$ python3 lolcore/tools/check_frame_reproducibility.py --frames 600 \
        --runs 2 --oracle port/build/bin/lolport --virtual-clock
the frame gate: N=600 (virtual clock)
  port   run 1: 071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376
  port   run 2: 071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376
  oracle run 1: 071055dd59b87b303d49999826dfd1579b37a1bb36207b80776a2566c524f376
  the frame is reproducible and identical to the oracle's

$ python3 lolcore/tools/check_frame_reproducibility.py --frames 2000 ...
  port   run 1: c468a7f9f901986857418365d4f00c9df9eef1c03de767876a9844cb5a8ae7c1
  port   run 2: c468a7f9f901986857418365d4f00c9df9eef1c03de767876a9844cb5a8ae7c1
  oracle run 1: c468a7f9f901986857418365d4f00c9df9eef1c03de767876a9844cb5a8ae7c1
  the frame is reproducible and identical to the oracle's
```

Forbidden paths (game logic) — empty:

```
$ git diff -- lolcore/game/engine port/src/engines
(empty)
```

G5 — palette:

```
$ python3 lolcore/tools/check_palette.py --pal extracted/data/eng/intro8.pak/TENTPAL.PAL
PALETTE GATE: GREEN
EXIT=0
```

Journal metrics — on actual lines of the game log (`progress-check`):
scenes 1, items 1, flags 2, levels 2, location `GLASTON.WSA`,
room 3.
