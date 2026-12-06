#!/usr/bin/env python3
"""W2e actuator: drive the ScummVM Lands-of-Lore window from a JSON scenario.

Synchronisation model: every action that expects an effect waits for the
telemetry JSONL (LOL_TELEMETRY_FILE) to gain a new state line (state_change)
or for the room field to change (room_change), with a bounded press count.
Sleep is only a poll interval, never the primary sync.

Scenario format (JSON array of actions):
  {"action":"key","key":"Right","wait":{"room_change":true,"max_presses":12}}
  {"action":"key","key":"Return"}
  {"action":"click","x":495,"y":523,"wait":{"state_change":true}}
  {"action":"wait","frames":30}        # telemetry-frame based, not wall clock

Coordinates are full-desktop pixels (Xvfb 1024x768; game area 640x480 at +192+144).
"""
import argparse
import json
import os
import subprocess
import sys
import time

GAME_DIR = "/workspace/lol/game"
ENGINE_BIN = "/workspace/build/ref-scummvm/scummvm"
ENGINE_DATA = "/workspace/build/ref-scummvm/dists/engine-data"
WINDOW_NAME = "Lands of Lore"
VOLATILE = ("frame", "rng_draws", "rng_values", "rng_overflow", "ail_op_id")

# common/keyboard.h values (events are numbered per common/events.h EventType:
# 1=KEYDOWN 2=KEYUP 3=MOUSEMOVE 4=LBUTTONDOWN 5=LBUTTONUP)
KEYCODES = {"Return": (13, 13), "Space": (32, 32), "Escape": (27, 0),
            "Up": (273, 0), "Down": (274, 0), "Right": (275, 0), "Left": (276, 0),
            "Prior": (280, 0), "Next": (281, 0)}
GAME_OFFSET = (192, 144)  # game area inside the 1024x768 desktop


def scenario_to_events(scenario):
    """Full-desktop scenario coords -> engine events. useHiRes is OFF for LoL
    CD (verified: getMousePos applies no shift), so engine coords = window
    coords = full - game-area offset (192,144); no scaling."""
    ox, oy = GAME_OFFSET
    events = []
    for a in scenario:
        act = a.get("action")
        if act == "key":
            kc, asc = KEYCODES[a["key"]]
            events.append((1, kc, asc, 0, 0))
            events.append((2, kc, asc, 0, 0))
        elif act == "click":
            gx, gy = a["x"] - ox, a["y"] - oy
            events.append((3, 0, 0, gx, gy))
            events.append((4, 0, 0, gx, gy))
            events.append((5, 0, 0, gx, gy))
    return events


def parse_lines(path):
    out = []
    try:
        with open(path) as fh:
            for ln in fh:
                ln = ln.strip()
                if not ln:
                    continue
                try:
                    out.append(json.loads(ln))
                except json.JSONDecodeError:
                    pass
    except FileNotFoundError:
        pass
    return out


def last_line(path):
    lines = parse_lines(path)
    for line in reversed(lines):
        if line.get("kind", "state") == "state":
            return line
    return None


def count_kind(path, kind):
    """Number of telemetry records with the given kind."""
    n = 0
    for line in parse_lines(path):
        if line.get("kind") == kind:
            n += 1
    return n


def sig(line):
    """State signature: everything except volatile counters/RNG stream."""
    if not line:
        return None
    return json.dumps({k: v for k, v in sorted(line.items()) if k not in VOLATILE},
                      sort_keys=True)


def focus_window(timeout=30):
    end = time.time() + timeout
    while time.time() < end:
        r = subprocess.run(["xdotool", "search", "--name", WINDOW_NAME],
                           capture_output=True, text=True)
        ids = r.stdout.split()
        if ids:
            subprocess.run(["xdotool", "windowfocus", "--", ids[0]], check=True)
            # bare Xvfb has no WM: windowactivate may legitimately fail (rc=1)
            subprocess.run(["xdotool", "windowactivate", "--", ids[0]], check=False)
            return ids[0]
        time.sleep(0.2)
    raise RuntimeError("game window not found")


def wait_state(path, old_sig, want_room_change, prev_room, deadline):
    """Poll telemetry until signature changes (or room changes). True on success."""
    while time.time() < deadline:
        line = last_line(path)
        if line:
            if want_room_change:
                if line.get("room") != prev_room:
                    return True
            elif sig(line) != old_sig:
                return True
        time.sleep(0.1)
    return False


def run_action(a, path):
    act = a.get("action")
    wait = a.get("wait") or {}
    max_presses = int(wait.get("max_presses", 1))
    deadline = time.time() + float(a.get("timeout", 30))
    line = last_line(path)
    old_sig, prev_room = sig(line), (line or {}).get("room")

    if a.get("sleep_ms"):
        time.sleep(float(a["sleep_ms"]) / 1000.0)
    if act == "key":
        for _ in range(max_presses):
            subprocess.run(["xdotool", "key", a["key"]], check=True)
            if not wait:
                return True
            if wait_state(path, old_sig, wait.get("room_change"), prev_room, deadline):
                return True
            time.sleep(float(a.get("press_gap_ms", 300)) / 1000.0)
        return False
    if act == "click":
        # 2E.1: move, pause, separate press/release with a gap (manual dispatch shape)
        subprocess.run(["xdotool", "mousemove", str(a["x"]), str(a["y"])], check=True)
        time.sleep(0.2)
        subprocess.run(["xdotool", "mousedown", "1"], check=True)
        time.sleep(0.1)
        subprocess.run(["xdotool", "mouseup", "1"], check=True)
        if not wait:
            return True
        return wait_state(path, old_sig, wait.get("room_change"), prev_room, deadline)
    if act == "sleep":
        time.sleep(float(a.get("ms", 1000)) / 1000.0)
        return True
    if act == "wait":
        # frame-based: telemetry frame counter is monotonic per tick
        start_frame = (last_line(path) or {}).get("frame", 0)
        target = start_frame + int(a.get("frames", 1))
        while time.time() < deadline:
            line = last_line(path)
            if line and line.get("frame", 0) >= target:
                return True
            time.sleep(0.05)
        return False
    raise ValueError(f"unknown action {act!r}")


def scenario_to_chain(a):
    """Chain space: menu=raw coords (getInput/setLogicalMouse direct);
    live=full window px (backend shifts by (192,144) on delivery)."""
    evs = []
    key = a.get("key")
    if key:
        kc, asc = KEYCODES.get(key, (0, 0))
        evs += [(1, kc, asc, 0, 0), (2, kc, asc, 0, 0)]
    if a.get("action") == "click":
        x, y = a["x"], a["y"]
        evs += [(3, 0, 0, x, y), (4, 0, 0, x, y), (5, 0, 0, x, y)]
    return evs


def inject_action(a, path, ipath):
    """Scripted mode (live delivery, wave 2e-u4 STEP 2: ONE input at a time).
    The input file is a live pipe: this appends exactly one action's events,
    then waits until the consuming funnel acknowledges them (ack records with
    the funnel tag), and only then returns. Batch mode (sleep_ms=0 + no ack
    wait) is the probe-batch shape used by scenario 'batch_mode'."""
    evs = scenario_to_events([a]) if a.get("chain") != "menu" else scenario_to_chain(a)
    base = count_kind(path, "input")
    with open(ipath, "a") as fh:
        for ev in evs:
            fh.write(" ".join(str(v) for v in ev) + "\n")
    if a.get("batch"):
        return True
    deadline = time.time() + float(a.get("timeout", 10))
    while time.time() < deadline:
        if count_kind(path, "input") >= base + len(evs):
            return True
        time.sleep(0.05)
    return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--scenario", required=True)
    ap.add_argument("--telemetry", required=True)
    ap.add_argument("--launch", action="store_true",
                    help="start the reference engine as a child process")
    ap.add_argument("--godmode", action="store_true")
    ap.add_argument("--inject", action="store_true",
                    help="deterministic mode: append scenario events live to the "
                         "engine input pipe (LOL_INPUT_FILE, live-tailed); no xdotool")
    ap.add_argument("--input", default="/tmp/lol_input_events.txt")
    args = ap.parse_args()

    for p in (args.telemetry, args.input):
        if args.inject and os.path.exists(p):
            os.remove(p)

    scenario = json.load(open(args.scenario))

    child = None
    env = dict(os.environ, DISPLAY=":99",
               LOL_TELEMETRY_FILE=args.telemetry,
               LOL_TELEMETRY_ENGINE="ref")
    if args.godmode:
        env["LOL_GODMODE"] = "1"
    if args.inject:
        open(args.input, "w").close()   # empty live pipe; events appended per action
        env["LOL_INPUT_FILE"] = args.input
    if args.launch:
        child = subprocess.Popen(
            [ENGINE_BIN, f"--path={GAME_DIR}", f"--savepath={GAME_DIR}/save",
             "--language=en", f"--extrapath={ENGINE_DATA}", "kyra:lol"],
            env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    if not args.inject:
        focus_window()
    results = []
    for i, a in enumerate(scenario):
        ok = inject_action(a, args.telemetry, args.input) if args.inject \
            else run_action(a, args.telemetry)
        results.append({"step": i, "action": a.get("action"),
                        "key": a.get("key"), "ok": ok})
        if not ok:
            print(json.dumps({"result": "timeout", "step": i, "action": a}))
            break
        if a.get("sleep_ms"):
            time.sleep(float(a["sleep_ms"]) / 1000.0)
    n = len(parse_lines(args.telemetry))
    pieces = count_kind(args.telemetry, "piece")
    acks = count_kind(args.telemetry, "input")
    rc = None
    if child:
        child.kill()
        rc = child.wait()
    print(json.dumps({"result": "done", "steps": len(results),
                      "telemetry_lines": n, "pieces": pieces, "acks": acks,
                      "child_rc": rc}))
    sys.exit(0)


if __name__ == "__main__":
    main()
