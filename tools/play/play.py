#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""play.py — frames and input for Lands of Lore. All coordinates are the game canvas 320x200.

    python3 play.py launch             launch the game (native 320x200) on your own DISPLAY
    python3 play.py fresh              start FROM SCRATCH: own save directory, without loading a save
    python3 play.py shot [name] [--note TEXT]
                                       frame -> <session directory>/frame.png (exactly 320x200)
                                       copy -> <session directory>/frames/NNNN-caption.png
                                       prints a ready MEDIA:<path> tag for the report
    python3 play.py click X Y          left click at canvas coordinates
    python3 play.py rclick X Y         right click
    python3 play.py dclick X Y         double click
    python3 play.py move X Y           move the cursor (without clicking)
    python3 play.py key Return Up      press keys (xdotool names)
    python3 play.py type TEXT          type text
    python3 play.py crop X Y W H       crop a region, enlarged x4
    python3 play.py frames [N]         last N frames with captions
    python3 play.py state              window geometry + telemetry tail
    python3 play.py who                who am I: session, DISPLAY, pid, window, saves, frames
    python3 play.py enforce            force 320x200 @ (0,0)
    python3 play.py verify             verify native 320x200 (content frame)
    python3 play.py restart            restart the game native (own session!)
    python3 play.py stop               stop ONLY your own game instance
    python3 play.py note TEXT ...      append to the SHARED playbook (append, flock)
    python3 play.py playbook [N]       show the tail of the shared playbook

Rules baked into the code:
  * the game window is always exactly 320x200 at (0,0) — every command checks this;
  * the coordinates you pass are pixels of the game canvas (0..319, 0..199);
    they are also the coordinates in frame.png; there is no need to move the mouse in "screen" coordinates;
  * frame.png is always exactly 320x200. frame@2x.png is the same frame x2, only for reading
    small text; take click coordinates from frame.png, not from frame@2x.png;
  * every frame is copied to frames/ with a number and a caption, and the command prints the line
    "MEDIA:<path>" — insert it into the report, and the operator will see the image;
  * if you need a readable piece — crop X Y W H, it prints the coordinates of its piece.

SESSION ISOLATION (two models play simultaneously in one sandbox):
  * PLAY_SESSION sets the session name (ws, lh, main...). Every frame, save, and telemetry
    lives in ITS OWN directory /workspace/play/s-<session>/ — the two sessions do not interfere with each other;
  * PLAY_DISPLAY sets the X display (:98, :97...). On different displays there are different game
    windows, xdotool does not confuse them;
  * restart/stop kill ONLY their own instance (by --savepath of their own folder);
  * SHARED playbook — one file /workspace/play/PLAYBOOK.md: both sessions read it and
    append to it via `note` (writing under flock, other people's blocks are not touched).

Native 320x200 (measured 04.11, mandatory):
  * THE GAME LAUNCHES WITH --no-aspect-ratio. Then ScummVM draws native 320x200
    across the whole frame: no black bars, no squished text, canvas coordinates ==
    frame coordinates == mouse coordinates, 1:1.
  * WITHOUT this flag ScummVM fits the game into 4:3 and in a 320x200 window draws a strip
    266x200 with black bars 27 px on the left and right. Then the image and clicks
    are offset: a click on the canvas misses the target (by up to 27 px), and "no button
    can be pressed" — this is NOT a game defect, but a launch mode.
  * shot/verify print "native 320x200: YES/NO" and the content frame;
    restart relaunches the game correctly (native + autosave of its own session).
  * if the window is squished, the harness still fixes the geometry: the frame is brought to
    320x200 by cropping the strip, and the click is translated through the measured frame.
"""
import fcntl
import json
import os
import re
import shutil
import subprocess
import sys
import time

SESSION = os.environ.get("PLAY_SESSION", "main")
PLAY_ROOT = os.environ.get("PLAY_ROOT", "/workspace/play")
SDIR = os.path.join(PLAY_ROOT, "s-" + SESSION)
DISPLAY = os.environ.get("PLAY_DISPLAY", ":99")
ENGINE = "/workspace/build/ref-scummvm/scummvm"
GAME = "/workspace/lol/game"
EXTRAPATH = "/workspace/build/ref-scummvm/dists/engine-data"
SAVE = os.path.join(SDIR, "save")
FRAMES = os.path.join(SDIR, "frames")
INDEX = os.path.join(FRAMES, "index.jsonl")
TEL = os.environ.get("LOL_TELEMETRY_FILE", os.path.join(SDIR, "tel.jsonl"))
OUTDIR = SDIR
PLAYBOOK = os.environ.get("PLAY_PLAYBOOK", os.path.join(PLAY_ROOT, "PLAYBOOK.md"))
W, H = 320, 200
WIN_RE = "Lands of Lore"
NATIVE_FLAG = "--no-aspect-ratio"
# Label "game squished into a strip" by measurement: 266x200 in a 320x200 window (4:3 -> 200*4/3)
SQUEEZE_MAX_RATIO = 1.50
XVFB_GEOM = "1024x768x24"

_RECT_CACHE = {"wid": None, "at": 0.0, "rect": None}

ENV = dict(os.environ)
ENV["DISPLAY"] = DISPLAY


def sh(cmd, **kw):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True, env=ENV, **kw)


def slug(text, limit=48):
    if not text:
        return "frame"
    s = re.sub(r"[^0-9A-Za-zА-Яа-яЁё_-]+", "-", str(text)).strip("-").lower()
    return (s[:limit] or "frame")


def ensure_dirs():
    for d in (SDIR, FRAMES, SAVE):
        os.makedirs(d, exist_ok=True)


def ensure_display():
    """Bring up your own X display if it is not there (two sessions = two displays)."""
    if sh(f"xdpyinfo -display {DISPLAY} 2>/dev/null").returncode == 0:
        return True
    num = DISPLAY.lstrip(":")
    print(f"display {DISPLAY} is not responding — bringing up Xvfb {DISPLAY} ({XVFB_GEOM})")
    sh(f"setsid nohup Xvfb {DISPLAY} -screen 0 {XVFB_GEOM} -nolisten tcp "
       f"> /tmp/xvfb-{num}.log 2>&1 &")
    for _ in range(10):
        time.sleep(0.5)
        if sh(f"xdpyinfo -display {DISPLAY} 2>/dev/null").returncode == 0:
            print(f"display {DISPLAY} is up")
            return True
    print(f"WARNING: display {DISPLAY} did not come up")
    return False


def next_frame_no():
    ensure_dirs()
    n = 1
    if os.path.exists(INDEX):
        for line in open(INDEX, errors="replace"):
            try:
                n = max(n, int(json.loads(line)["n"]) + 1)
            except Exception:
                pass
    return n


def archive(src, note):
    ensure_dirs()
    with open(INDEX + ".lock", "a") as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        n = next_frame_no()
        name = f"{n:04d}-{slug(note)}.png"
        path = os.path.join(FRAMES, name)
        sh(f"cp {src} {path}")
        with open(INDEX, "a") as f:
            f.write(json.dumps({"n": n, "file": path, "note": note,
                                "session": SESSION, "display": DISPLAY,
                                "t": time.strftime("%H:%M:%S")}, ensure_ascii=False) + "\n")
        fcntl.flock(lk, fcntl.LOCK_UN)
    return path


def find_window():
    ids = sh(f"xdotool search --name '{WIN_RE}' 2>/dev/null").stdout.split()
    best = None
    for wid in ids:
        geo = geometry(wid)
        if geo and geo["w"] > 0 and geo["h"] > 0:
            best = wid
    return best


def geometry(wid):
    out = sh(f"xdotool getwindowgeometry {wid} 2>/dev/null").stdout
    m = re.search(r"Position:\s*(-?\d+),(-?\d+).*Geometry:\s*(\d+)x(\d+)", out, re.S)
    if not m:
        return None
    return {"x": int(m.group(1)), "y": int(m.group(2)),
            "w": int(m.group(3)), "h": int(m.group(4))}


def enforce(wid=None):
    """Game window = exactly 320x200 at point (0,0)."""
    wid = wid or find_window()
    if not wid:
        print("ERROR: game window not found. Run: python3 play.py launch")
        return None
    for _ in range(3):
        geo = geometry(wid)
        if geo and geo["w"] == W and geo["h"] == H and geo["x"] == 0 and geo["y"] == 0:
            return geo
        sh(f"xdotool windowmove {wid} 0 0")
        sh(f"xdotool windowsize {wid} {W} {H}")
        time.sleep(0.6)
    geo = geometry(wid)
    if geo and geo["w"] == W and geo["h"] == H:
        return geo
    print(f"WARNING: window did not settle at {W}x{H}: {geo}")
    return geo


def to_screen(wid, x, y):
    """Game canvas -> screen coordinates of the display.

    In native mode the 320x200 window == canvas, everything is 1:1.
    If the game is rendered squished (black bars), the canvas occupies only the strip
    inside the window — then the coordinate must be translated through this strip,
    otherwise the click misses the target.
    """
    geo = geometry(wid) or {"x": 0, "y": 0, "w": W, "h": H}
    rect = measure_rect(wid)
    if rect:
        x0, y0, x1, y1 = rect
        sx = geo["x"] + x0 + x * (x1 - x0 + 1) / W
        sy = geo["y"] + y0 + y * (y1 - y0 + 1) / H
    else:
        sx = geo["x"] + x * geo["w"] / W
        sy = geo["y"] + y * geo["h"] / H
    return (int(round(sx)), int(round(sy)))


def analyze_png(path):
    """Content frame in the captured window: (x0, y0, x1, y1) or None.

    None = native (content fills the whole frame). Otherwise — coordinates of the game strip.
    Letterbox-like frame: symmetric black bars on the left/right at full
    height, strip width noticeably less than 320 (with a 200-line window).
    """
    try:
        from PIL import Image
    except Exception:
        return None
    try:
        im = Image.open(path).convert("L")
    except Exception:
        return None
    w, h = im.size
    px = im.load()

    def colblack(x):
        return all(px[x, y] <= 16 for y in range(h))

    l = 0
    while l < w and colblack(l):
        l += 1
    r = w - 1
    while r >= l and colblack(r):
        r -= 1
    if l == 0 or r == w - 1 or l != (w - 1 - r):
        return None
    if (r - l + 1) / h > SQUEEZE_MAX_RATIO:
        return None  # not a strip but a dark scene — treat as native
    return (l, 0, r, h - 1)


def measure_rect(wid, fresh=False):
    """Content frame in the window (with a couple-second cache)."""
    now = time.time()
    if (not fresh and _RECT_CACHE["wid"] == wid
            and now - _RECT_CACHE["at"] < 2.0):
        return _RECT_CACHE["rect"]
    tmp = f"/tmp/_play_rect_{SESSION}.png"
    r = sh(f"import -window {wid} {tmp}")
    rect = None
    if r.returncode == 0 and os.path.exists(tmp):
        rect = analyze_png(tmp)
    _RECT_CACHE.update({"wid": wid, "at": now, "rect": rect})
    return rect


def capture(wid, path):
    """Capture the window and bring the frame to the game canvas 320x200."""
    tmp = f"/tmp/_play_frame_{SESSION}.png"
    r = sh(f"import -window {wid} {tmp}")
    if r.returncode != 0 or not os.path.exists(tmp):
        print("ERROR: failed to capture frame:", r.stderr.strip()[:160])
        return None
    rect = analyze_png(tmp)
    if rect:
        # game is squeezed into a strip: crop it and stretch back to 320x200
        x0, y0, x1, y1 = rect
        sh(f"convert {tmp} -crop {x1-x0+1}x{y1-y0+1}+{x0}+{y0} +repage "
           f"-resize {W}x{H}! {path}")
    else:
        if sh(f"identify -format '%wx%h' {tmp}").stdout.strip() != f"{W}x{H}":
            sh(f"convert {tmp} -resize {W}x{H}! {path}")
        else:
            sh(f"cp {tmp} {path}")
    sh(f"convert {path} -resize {W*2}x{H*2} {path.replace('.png', '@2x.png')}")
    return path


def cmd_shot(name="frame", note=""):
    wid = find_window()
    if not wid:
        print("ERROR: game window not found. Run: python3 play.py launch")
        return 1
    enforce(wid)
    ensure_dirs()
    path = os.path.join(OUTDIR, name + ".png")
    capture(wid, path)
    geo = geometry(wid)
    rect = measure_rect(wid, fresh=True)
    print(f"[session {SESSION} | display {DISPLAY}] frame: {path} ({W}x{H})  window: {geo['w']}x{geo['h']} @ {geo['x']},{geo['y']}")
    print(f"x2 upscaled for reading: {path.replace('.png', '@2x.png')}")
    if rect:
        x0, y0, x1, y1 = rect
        print(f"native 320x200: NO — content {x1-x0+1}x{y1-y0+1} at ({x0},{y0}), "
              f"black bars {x0} px left and {W-1-x1} px right.")
        print("  => game is squeezed (aspect_ratio=ON). Clicks are recalculated, but better: "
              "python3 play.py restart")
    else:
        print("native 320x200: YES (content fills the whole frame, coordinates 1:1)")
    print(f"click coordinates = pixel coordinates in {path}")
    ap = archive(path, note or name)
    print(f"frame archive: {ap}")
    print(f"MEDIA:{ap}")
    return 0


def cmd_frames(n=12):
    if not os.path.exists(INDEX):
        print("no frame archive yet")
        return 0
    rows = []
    for line in open(INDEX, errors="replace"):
        try:
            rows.append(json.loads(line))
        except Exception:
            pass
    for r in rows[-int(n):]:
        print(f"  {r['n']:04d} {r.get('t','')} {os.path.basename(r['file'])}  {r.get('note','')}")
    print(f"total frames: {len(rows)}; folder: {FRAMES}")
    print(f"operator sees the same folder on the host: {FRAMES} (via shared mount /workspace)")
    return 0


def auto_frame(note):
    """Capture and archive a frame after an action — the operator sees progress live."""
    wid = find_window()
    if not wid:
        return None
    ensure_dirs()
    path = os.path.join(OUTDIR, "frame.png")
    capture(wid, path)
    ap = archive(path, note)
    print(f"frame after action: {ap}")
    print(f"MEDIA:{ap}")
    return ap


def cmd_click(x, y, button=1, clicks=1):
    wid = find_window()
    if not wid:
        print("ERROR: game window not found.")
        return 1
    enforce(wid)
    sx, sy = to_screen(wid, x, y)
    sh(f"xdotool mousemove --sync {sx} {sy} click {button}")
    if clicks == 2:
        time.sleep(0.08)
        sh(f"xdotool click {button}")
    print(f"[{SESSION}:{DISPLAY}] click: canvas ({x},{y}) -> screen ({sx},{sy}), button {button}")
    auto_frame(f"click {x},{y}")
    return 0


def cmd_move(x, y):
    wid = find_window()
    if not wid:
        print("ERROR: game window not found.")
        return 1
    enforce(wid)
    sx, sy = to_screen(wid, x, y)
    sh(f"xdotool mousemove --sync {sx} {sy}")
    print(f"cursor: canvas ({x},{y}) -> screen ({sx},{sy})")
    return 0


def cmd_key(*keys):
    wid = find_window()
    if wid:
        enforce(wid)
    for k in keys:
        sh(f"xdotool key --window {wid} {k}" if wid else f"xdotool key {k}")
        time.sleep(0.15)
    print(f"[{SESSION}:{DISPLAY}] keys: " + " ".join(keys))
    auto_frame("keys " + " ".join(keys))
    return 0


def cmd_type(text):
    wid = find_window()
    if wid:
        enforce(wid)
    q = "'" + text.replace("'", "'\\''") + "'"
    sh(f"xdotool type --window {wid} --delay 40 {q}" if wid else f"xdotool type --delay 40 {q}")
    print("text: " + text)
    return 0


def cmd_crop(x, y, w, h):
    wid = find_window()
    if not wid:
        print("ERROR: game window not found.")
        return 1
    enforce(wid)
    ensure_dirs()
    tmp = f"/tmp/_play_frame_{SESSION}.png"
    sh(f"import -window {wid} {tmp}")
    out = os.path.join(OUTDIR, "crop.png")
    sh(f"convert {tmp} -crop {w}x{h}+{x}+{y} +repage -resize {int(w*4)}x{int(h*4)} {out}")
    print(f"crop: {out} — canvas ({x},{y})-({x+w},{y+h}), scaled x4")
    print(f"click coordinates in this crop = (pixel in image / 4) + ({x},{y})")
    return 0


def cmd_state():
    wid = find_window()
    geo = geometry(wid) if wid else None
    print(f"[{SESSION}:{DISPLAY}] window: {wid} {geo}")
    if os.path.exists(TEL):
        lines = open(TEL, errors="replace").read().strip().splitlines()[-6:]
        print("telemetry (tail):")
        for ln in lines:
            print("  " + ln[:200])
    else:
        print(f"no telemetry: {TEL}")
    return 0


def my_pid():
    """PID of our own game instance (by its --savepath)."""
    out = sh("ps -eo pid,args | grep scummvm | grep -v grep").stdout
    for line in out.splitlines():
        if f"--savepath={SAVE}" in line:
            m = re.match(r"\s*(\d+)", line)
            if m:
                return m.group(1)
    return None


def kill_mine():
    """Kill ONLY your own instance of the game (don't touch someone else's session)."""
    sh(f"pkill -f -- '--savepath={SAVE}'")
    time.sleep(2)
    return my_pid() is None


def cmd_stop():
    ok = kill_mine()
    print(f"[{SESSION}:{DISPLAY}] own game instance stopped: "
          f"{'yes' if ok else 'NO (process alive)'}")
    return 0


def start_game(slot=None):
    """Launch the game on your display. slot=None — without loading a save (from scratch)."""
    ensure_dirs()
    ensure_display()
    env = (f"DISPLAY={DISPLAY} LOL_TELEMETRY_FILE={TEL} "
           f"LOL_TELEMETRY_ENGINE=ref LOL_GODMODE=1 ")
    slotarg = f" --save-slot={slot}" if slot else ""
    cmd = (f"{env} {ENGINE} --path={GAME} --savepath={SAVE} --language=en "
           f"--extrapath={EXTRAPATH} {NATIVE_FLAG}{slotarg} kyra:lol "
           f"> {OUTDIR}/engine.log 2>&1 &")
    print(f"[{SESSION}:{DISPLAY}] launching:", cmd.strip())
    sh(cmd)
    for _ in range(40):
        time.sleep(1)
        wid = find_window()
        if wid:
            time.sleep(2)
            enforce(wid)
            rect = measure_rect(wid, fresh=True)
            if rect:
                x0, y0, x1, y1 = rect
                print(f"WARNING: compressed — content {x1-x0+1}x{y1-y0+1}")
                return 1
            print(f"game window: {wid} — native 320x200 OK"
                  + (" (autosave loaded)" if slot else " (from scratch, no save)"))
            print(f"log: {OUTDIR}/engine.log")
            print(f"saves: {SAVE}")
            return 0
    print("ERROR: window did not appear within 40 s. Log:", OUTDIR + "/engine.log")
    return 1


def cmd_launch():
    """Launch the game. If there is an autosave in your folder — continue it."""
    auto = os.path.join(SAVE, "lol.999")
    slot = "999" if os.path.exists(auto) else None
    return start_game(slot)


def cmd_fresh():
    """START FROM SCRATCH: your own clean save directory, no save loaded."""
    kill_mine()
    ensure_dirs()
    if os.path.isdir(SAVE):
        for f in os.listdir(SAVE):
            p = os.path.join(SAVE, f)
            try:
                if os.path.isdir(p):
                    shutil.rmtree(p)
                else:
                    os.remove(p)
            except Exception as e:
                print("failed to delete", p, e)
    print(f"[{SESSION}:{DISPLAY}] save directory cleared: {SAVE}")
    return start_game(None)


def cmd_restart():
    """Restart the game in native mode (native + autosave of your own session)."""
    kill_mine()
    auto = os.path.join(SAVE, "lol.999")
    slot = "999" if os.path.exists(auto) else None
    return start_game(slot)


def cmd_verify():
    """Verify that the game is in native 320x200 (otherwise clicks miss the target)."""
    wid = find_window()
    if not wid:
        print("ERROR: game window not found. Run: python3 play.py launch")
        return 1
    geo = enforce(wid)
    rect = measure_rect(wid, fresh=True)
    print(f"[{SESSION}:{DISPLAY}] window: {wid} {geo}")
    if rect:
        x0, y0, x1, y1 = rect
        print(f"native 320x200: NO  content {x1-x0+1}x{y1-y0+1} at ({x0},{y0})")
        print(f"  black bars: left {x0} px, right {W-1-x1} px")
        print("  => clicks miss the target. Fix: python3 play.py restart")
        return 1
    print("native 320x200: YES  (content 320x200, canvas coordinates == frame coordinates)")
    return 0


def cmd_enforce():
    wid = find_window()
    if not wid:
        print("ERROR: game window not found.")
        return 1
    geo = enforce(wid)
    print(f"[{SESSION}:{DISPLAY}] window: {wid} {geo}")
    return 0


def cmd_note(text):
    """Append a note to the SHARED playbook. Append-only, under flock."""
    if not text:
        print("ERROR: empty note")
        return 1
    body = " ".join(text).rstrip()
    os.makedirs(os.path.dirname(PLAYBOOK) or ".", exist_ok=True)
    lock = PLAYBOOK + ".lock"
    stamp = time.strftime("%Y-%m-%d %H:%M:%S UTC", time.gmtime())
    with open(lock, "a") as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        with open(PLAYBOOK, "a") as f:
            f.write(f"\n### Session note {SESSION} — {stamp}\n\n{body}\n")
        fcntl.flock(lk, fcntl.LOCK_UN)
    print(f"written to shared playbook: {PLAYBOOK} (session {SESSION})")
    return 0


def cmd_playbook(n=40):
    if not os.path.exists(PLAYBOOK):
        print(f"playbook not created yet: {PLAYBOOK}")
        return 1
    lines = open(PLAYBOOK, errors="replace").read().splitlines()
    for ln in lines[-int(n):]:
        print(ln)
    print(f"--- shared playbook: {PLAYBOOK} (total lines {len(lines)}) ---")
    return 0


def cmd_who():
    wid = find_window()
    geo = geometry(wid) if wid else None
    pid = my_pid()
    nframes = 0
    if os.path.exists(INDEX):
        nframes = sum(1 for _ in open(INDEX, errors="replace"))
    saves = sorted(os.listdir(SAVE)) if os.path.isdir(SAVE) else []
    last = ""
    if os.path.exists(INDEX):
        rows = [ln for ln in open(INDEX, errors="replace") if ln.strip()]
        if rows:
            try:
                last = os.path.basename(json.loads(rows[-1])["file"])
            except Exception:
                last = "?"
    print(f"session     : {SESSION}")
    print(f"display     : {DISPLAY} (own X server, other windows not visible)")
    print(f"game pid    : {pid}")
    print(f"window      : {wid} {geo}")
    print(f"directory   : {SDIR}")
    print(f"saves       : {saves}")
    print(f"frames      : {nframes} (last: {last})")
    print(f"telemetry   : {TEL}")
    print(f"shared playbook: {PLAYBOOK}")
    return 0


def main(argv):
    if not argv:
        print(__doc__)
        return 2
    cmd, args = argv[0], argv[1:]
    try:
        if cmd == "launch":
            return cmd_launch()
        if cmd == "fresh":
            return cmd_fresh()
        if cmd == "shot":
            note = ""
            if "--note" in args:
                i = args.index("--note")
                note = " ".join(args[i + 1:])
                args = args[:i]
            return cmd_shot(args[0] if args else "frame", note)
        if cmd == "click":
            return cmd_click(int(args[0]), int(args[1]), 1, 1)
        if cmd == "rclick":
            return cmd_click(int(args[0]), int(args[1]), 3, 1)
        if cmd == "dclick":
            return cmd_click(int(args[0]), int(args[1]), 1, 2)
        if cmd == "move":
            return cmd_move(int(args[0]), int(args[1]))
        if cmd == "key":
            return cmd_key(*args)
        if cmd == "type":
            return cmd_type(" ".join(args))
        if cmd == "crop":
            return cmd_crop(int(args[0]), int(args[1]), int(args[2]), int(args[3]))
        if cmd == "frames":
            return cmd_frames(int(args[0]) if args else 12)
        if cmd == "state":
            return cmd_state()
        if cmd == "enforce":
            return cmd_enforce()
        if cmd == "verify":
            return cmd_verify()
        if cmd == "restart":
            return cmd_restart()
        if cmd == "stop":
            return cmd_stop()
        if cmd == "note":
            return cmd_note(args)
        if cmd == "playbook":
            return cmd_playbook(int(args[0]) if args else 40)
        if cmd == "who":
            return cmd_who()
    except (IndexError, ValueError):
        print("INVALID ARGUMENTS. Format:\n" + __doc__)
        return 2
    print("UNKNOWN COMMAND:", cmd, "\n" + __doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
