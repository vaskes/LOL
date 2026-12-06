#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""play.py — кадры и ввод для Lands of Lore. Все координаты — канвас игры 320x200.

    python3 play.py launch             запустить игру (native 320x200) на своём DISPLAY
    python3 play.py fresh              начать С НУЛЯ: свой сейв-каталог, без загрузки сейва
    python3 play.py shot [имя] [--note ТЕКСТ]
                                       кадр -> <каталог сессии>/frame.png (ровно 320x200)
                                       копия -> <каталог сессии>/frames/NNNN-подпись.png
                                       печатает готовый тег MEDIA:<путь> для отчёта
    python3 play.py click X Y          левый клик по координатам канваса
    python3 play.py rclick X Y         правый клик
    python3 play.py dclick X Y         двойной клик
    python3 play.py move X Y           переместить курсор (без клика)
    python3 play.py key Return Up      нажать клавиши ( имена xdotool )
    python3 play.py type ТЕКСТ         напечатать текст
    python3 play.py crop X Y W H       вырезка области, увеличенная x4
    python3 play.py frames [N]         последние N кадров с подписями
    python3 play.py state              геометрия окна + хвост телеметрии
    python3 play.py who                кто я: сессия, DISPLAY, pid, окно, сейвы, кадры
    python3 play.py enforce            принудительно 320x200 @ (0,0)
    python3 play.py verify             проверить native 320x200 (рамка контента)
    python3 play.py restart            перезапустить игру native (своя сессия!)
    python3 play.py stop               остановить ТОЛЬКО свой экземпляр игры
    python3 play.py note ТЕКСТ ...     дописать в ОБЩИЙ playbook (append, flock)
    python3 play.py playbook [N]       показать хвост общего playbook

Правила, зашитые в код:
  * окно игры всегда держится ровно 320x200 и в (0,0) — каждая команда это проверяет;
  * координаты, которые ты передаёшь, — это пиксели канваса игры (0..319, 0..199);
    они же координаты в frame.png; двигать мышь в «экранных» координатах не нужно;
  * frame.png всегда ровно 320x200. frame@2x.png — тот же кадр x2, только для чтения
    мелкого текста; координаты для клика бери из frame.png, а не из frame@2x.png;
  * каждый кадр копируется в frames/ под номером и подписью, и команда печатает строку
    "MEDIA:<путь>" — вставь её в отчёт, и оператор увидит картинку;
  * если нужен читаемый кусок — crop X Y W H, он печатает координаты своего куска.

ИЗОЛЯЦИЯ СЕССИЙ (две модели играют одновременно в одной песочнице):
  * PLAY_SESSION задаёт имя сессии (ws, lh, main...). Каждый кадр, сейв и телеметрия
    лежат в СВОЁМ каталоге /workspace/play/s-<session>/ — две сессии не мешают друг другу;
  * PLAY_DISPLAY задаёт X-дисплей (:98, :97...). На разных дисплеях — разные окна
    игры, xdotool их не путает;
  * restart/stop убивают ТОЛЬКО свой экземпляр (по --savepath своей папки);
  * ОБЩИЙ playbook — один файл /workspace/play/PLAYBOOK.md: обе сессии читают его и
    дописывают в него через `note` (запись под flock, чужие блоки не трогаются).

Native 320x200 (измерено 04.11, обязательно):
  * ИГРА ЗАПУСКАЕТСЯ С --no-aspect-ratio. Тогда ScummVM рисует родное 320x200
    на весь кадр: ни чёрных полей, ни сплющенного текста, координаты канваса ==
    координаты кадра == координаты мыши, 1:1.
  * БЕЗ этого флага ScummVM вписывает игру в 4:3 и в окне 320x200 рисует полосу
    266x200 с чёрными полями 27 px слева и справа. Тогда картинка и клики
    смещены: клик по канвасу уходит мимо цели (до 27 px), и "не нажимается ни
    одна кнопка" — это НЕ дефект игры, а режим запуска.
  * shot/verify печатают "native 320x200: ДА/НЕТ" и рамку контента;
    restart перезапускает игру правильно (native + автосейв своей сессии).
  * если окно сжато, harness всё равно чинит геометрию: кадр приводится к
    320x200 обрезкой полосы, а клик переводится через измеренную рамку.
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
# Метка "игра сжата в полосу" по измерению: 266x200 в окне 320x200 (4:3 -> 200*4/3)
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
    """Поднять свой X-дисплей, если его нет (две сессии = два дисплея)."""
    if sh(f"xdpyinfo -display {DISPLAY} 2>/dev/null").returncode == 0:
        return True
    num = DISPLAY.lstrip(":")
    print(f"дисплей {DISPLAY} не отвечает — поднимаю Xvfb {DISPLAY} ({XVFB_GEOM})")
    sh(f"setsid nohup Xvfb {DISPLAY} -screen 0 {XVFB_GEOM} -nolisten tcp "
       f"> /tmp/xvfb-{num}.log 2>&1 &")
    for _ in range(10):
        time.sleep(0.5)
        if sh(f"xdpyinfo -display {DISPLAY} 2>/dev/null").returncode == 0:
            print(f"дисплей {DISPLAY} поднят")
            return True
    print(f"ВНИМАНИЕ: дисплей {DISPLAY} не поднялся")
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
    """Окно игры = ровно 320x200 в точке (0,0)."""
    wid = wid or find_window()
    if not wid:
        print("ОШИБКА: окно игры не найдено. Запусти: python3 play.py launch")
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
    print(f"ВНИМАНИЕ: окно не селось в {W}x{H}: {geo}")
    return geo


def to_screen(wid, x, y):
    """Канвас игры -> экранные координаты дисплея.

    В native-режиме окно 320x200 == канвас, всё 1:1.
    Если игра отрисована сжатой (чёрные поля), канвас занимает только полосу
    внутри окна — тогда координату надо переводить через эту полосу,
    иначе клик уходит мимо цели.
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
    """Рамка контента в снятом окне: (x0, y0, x1, y1) или None.

    None = native (контент во весь кадр). Иначе — координаты полосы с игрой.
    Letterbox-подобная рамка: симметричные чёрные поля слева/справа на всю
    высоту, ширина полосы заметно меньше 320 (при 200-строчном окне).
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
        return None  # не полоса, а тёмная сцена — трактуем как native
    return (l, 0, r, h - 1)


def measure_rect(wid, fresh=False):
    """Рамка контента в окне (с кэшем на пару секунд)."""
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
    """Снять окно и привести кадр к канвасу игры 320x200."""
    tmp = f"/tmp/_play_frame_{SESSION}.png"
    r = sh(f"import -window {wid} {tmp}")
    if r.returncode != 0 or not os.path.exists(tmp):
        print("ОШИБКА: не удалось снять кадр:", r.stderr.strip()[:160])
        return None
    rect = analyze_png(tmp)
    if rect:
        # игра сжата в полосу: вырезаем её и растягиваем обратно в 320x200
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
        print("ОШИБКА: окно игры не найдено. Запусти: python3 play.py launch")
        return 1
    enforce(wid)
    ensure_dirs()
    path = os.path.join(OUTDIR, name + ".png")
    capture(wid, path)
    geo = geometry(wid)
    rect = measure_rect(wid, fresh=True)
    print(f"[сессия {SESSION} | дисплей {DISPLAY}] кадр: {path} ({W}x{H})  окно: {geo['w']}x{geo['h']} @ {geo['x']},{geo['y']}")
    print(f"увеличенный x2 для чтения: {path.replace('.png', '@2x.png')}")
    if rect:
        x0, y0, x1, y1 = rect
        print(f"native 320x200: НЕТ — контент {x1-x0+1}x{y1-y0+1} в ({x0},{y0}), "
              f"чёрные поля {x0} px слева и {W-1-x1} px справа.")
        print("  => игра сжата (aspect_ratio=ON). Клики пересчитываются, но лучше: "
              "python3 play.py restart")
    else:
        print("native 320x200: ДА (контент во весь кадр, координаты 1:1)")
    print(f"координаты клика = координаты пикселей в {path}")
    ap = archive(path, note or name)
    print(f"архив кадра: {ap}")
    print(f"MEDIA:{ap}")
    return 0


def cmd_frames(n=12):
    if not os.path.exists(INDEX):
        print("архива кадров пока нет")
        return 0
    rows = []
    for line in open(INDEX, errors="replace"):
        try:
            rows.append(json.loads(line))
        except Exception:
            pass
    for r in rows[-int(n):]:
        print(f"  {r['n']:04d} {r.get('t','')} {os.path.basename(r['file'])}  {r.get('note','')}")
    print(f"всего кадров: {len(rows)}; папка: {FRAMES}")
    print(f"оператор видит ту же папку на хосте: {FRAMES} (через общий mount /workspace)")
    return 0


def auto_frame(note):
    """Снять и заархивировать кадр после действия — оператор видит прогресс вживую."""
    wid = find_window()
    if not wid:
        return None
    ensure_dirs()
    path = os.path.join(OUTDIR, "frame.png")
    capture(wid, path)
    ap = archive(path, note)
    print(f"кадр после действия: {ap}")
    print(f"MEDIA:{ap}")
    return ap


def cmd_click(x, y, button=1, clicks=1):
    wid = find_window()
    if not wid:
        print("ОШИБКА: окно игры не найдено.")
        return 1
    enforce(wid)
    sx, sy = to_screen(wid, x, y)
    sh(f"xdotool mousemove --sync {sx} {sy} click {button}")
    if clicks == 2:
        time.sleep(0.08)
        sh(f"xdotool click {button}")
    print(f"[{SESSION}:{DISPLAY}] клик: канвас ({x},{y}) -> экран ({sx},{sy}), кнопка {button}")
    auto_frame(f"клик {x},{y}")
    return 0


def cmd_move(x, y):
    wid = find_window()
    if not wid:
        print("ОШИБКА: окно игры не найдено.")
        return 1
    enforce(wid)
    sx, sy = to_screen(wid, x, y)
    sh(f"xdotool mousemove --sync {sx} {sy}")
    print(f"курсор: канвас ({x},{y}) -> экран ({sx},{sy})")
    return 0


def cmd_key(*keys):
    wid = find_window()
    if wid:
        enforce(wid)
    for k in keys:
        sh(f"xdotool key --window {wid} {k}" if wid else f"xdotool key {k}")
        time.sleep(0.15)
    print(f"[{SESSION}:{DISPLAY}] клавиши: " + " ".join(keys))
    auto_frame("клавиши " + " ".join(keys))
    return 0


def cmd_type(text):
    wid = find_window()
    if wid:
        enforce(wid)
    q = "'" + text.replace("'", "'\\''") + "'"
    sh(f"xdotool type --window {wid} --delay 40 {q}" if wid else f"xdotool type --delay 40 {q}")
    print("текст: " + text)
    return 0


def cmd_crop(x, y, w, h):
    wid = find_window()
    if not wid:
        print("ОШИБКА: окно игры не найдено.")
        return 1
    enforce(wid)
    ensure_dirs()
    tmp = f"/tmp/_play_frame_{SESSION}.png"
    sh(f"import -window {wid} {tmp}")
    out = os.path.join(OUTDIR, "crop.png")
    sh(f"convert {tmp} -crop {w}x{h}+{x}+{y} +repage -resize {int(w*4)}x{int(h*4)} {out}")
    print(f"вырезка: {out} — канвас ({x},{y})-({x+w},{y+h}), увеличено x4")
    print(f"координаты клика в этом вырезе = (пиксель в картинке / 4) + ({x},{y})")
    return 0


def cmd_state():
    wid = find_window()
    geo = geometry(wid) if wid else None
    print(f"[{SESSION}:{DISPLAY}] окно: {wid} {geo}")
    if os.path.exists(TEL):
        lines = open(TEL, errors="replace").read().strip().splitlines()[-6:]
        print("телеметрия (хвост):")
        for ln in lines:
            print("  " + ln[:200])
    else:
        print(f"телеметрии нет: {TEL}")
    return 0


def my_pid():
    """PID своего экземпляра игры (по его --savepath)."""
    out = sh("ps -eo pid,args | grep scummvm | grep -v grep").stdout
    for line in out.splitlines():
        if f"--savepath={SAVE}" in line:
            m = re.match(r"\s*(\d+)", line)
            if m:
                return m.group(1)
    return None


def kill_mine():
    """Убить ТОЛЬКО свой экземпляр игры (чужую сессию не трогаем)."""
    sh(f"pkill -f -- '--savepath={SAVE}'")
    time.sleep(2)
    return my_pid() is None


def cmd_stop():
    ok = kill_mine()
    print(f"[{SESSION}:{DISPLAY}] свой экземпляр игры остановлен: "
          f"{'да' if ok else 'НЕТ (процесс жив)'}")
    return 0


def start_game(slot=None):
    """Запустить игру на своём дисплее. slot=None — без загрузки сейва (с нуля)."""
    ensure_dirs()
    ensure_display()
    env = (f"DISPLAY={DISPLAY} LOL_TELEMETRY_FILE={TEL} "
           f"LOL_TELEMETRY_ENGINE=ref LOL_GODMODE=1 ")
    slotarg = f" --save-slot={slot}" if slot else ""
    cmd = (f"{env} {ENGINE} --path={GAME} --savepath={SAVE} --language=en "
           f"--extrapath={EXTRAPATH} {NATIVE_FLAG}{slotarg} kyra:lol "
           f"> {OUTDIR}/engine.log 2>&1 &")
    print(f"[{SESSION}:{DISPLAY}] запускаю:", cmd.strip())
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
                print(f"ВНИМАНИЕ: сжато — контент {x1-x0+1}x{y1-y0+1}")
                return 1
            print(f"окно игры: {wid} — native 320x200 OK"
                  + (" (загружен автосейв)" if slot else " (с нуля, без сейва)"))
            print(f"лог: {OUTDIR}/engine.log")
            print(f"сейвы: {SAVE}")
            return 0
    print("ОШИБКА: окно не появилось за 40 c. Лог:", OUTDIR + "/engine.log")
    return 1


def cmd_launch():
    """Запустить игру. Если в своей папке есть автосейв — продолжить его."""
    auto = os.path.join(SAVE, "lol.999")
    slot = "999" if os.path.exists(auto) else None
    return start_game(slot)


def cmd_fresh():
    """НАЧАТЬ С НУЛЯ: свой чистый сейв-каталог, никакого сейва не грузим."""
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
                print("не удалось удалить", p, e)
    print(f"[{SESSION}:{DISPLAY}] сейв-каталог очищен: {SAVE}")
    return start_game(None)


def cmd_restart():
    """Перезапустить игру в native-режиме (native + автосейв своей сессии)."""
    kill_mine()
    auto = os.path.join(SAVE, "lol.999")
    slot = "999" if os.path.exists(auto) else None
    return start_game(slot)


def cmd_verify():
    """Проверить, что игра в native 320x200 (иначе клики уходят мимо цели)."""
    wid = find_window()
    if not wid:
        print("ОШИБКА: окно игры не найдено. Запусти: python3 play.py launch")
        return 1
    geo = enforce(wid)
    rect = measure_rect(wid, fresh=True)
    print(f"[{SESSION}:{DISPLAY}] окно: {wid} {geo}")
    if rect:
        x0, y0, x1, y1 = rect
        print(f"native 320x200: НЕТ  контент {x1-x0+1}x{y1-y0+1} в ({x0},{y0})")
        print(f"  чёрные поля: слева {x0} px, справа {W-1-x1} px")
        print("  => клики уходят мимо цели. Лечится: python3 play.py restart")
        return 1
    print("native 320x200: ДА  (контент 320x200, координаты канваса == координаты кадра)")
    return 0


def cmd_enforce():
    wid = find_window()
    if not wid:
        print("ОШИБКА: окно игры не найдено.")
        return 1
    geo = enforce(wid)
    print(f"[{SESSION}:{DISPLAY}] окно: {wid} {geo}")
    return 0


def cmd_note(text):
    """Дописать заметку в ОБЩИЙ playbook. Append-only, под flock."""
    if not text:
        print("ОШИБКА: пустая заметка")
        return 1
    body = " ".join(text).rstrip()
    os.makedirs(os.path.dirname(PLAYBOOK) or ".", exist_ok=True)
    lock = PLAYBOOK + ".lock"
    stamp = time.strftime("%Y-%m-%d %H:%M:%S UTC", time.gmtime())
    with open(lock, "a") as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        with open(PLAYBOOK, "a") as f:
            f.write(f"\n### Заметка сессии {SESSION} — {stamp}\n\n{body}\n")
        fcntl.flock(lk, fcntl.LOCK_UN)
    print(f"записано в общий playbook: {PLAYBOOK} (сессия {SESSION})")
    return 0


def cmd_playbook(n=40):
    if not os.path.exists(PLAYBOOK):
        print(f"playbook ещё не создан: {PLAYBOOK}")
        return 1
    lines = open(PLAYBOOK, errors="replace").read().splitlines()
    for ln in lines[-int(n):]:
        print(ln)
    print(f"--- общий playbook: {PLAYBOOK} (строк всего {len(lines)}) ---")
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
    print(f"сессия      : {SESSION}")
    print(f"дисплей     : {DISPLAY} (свой X-сервер, чужие окна не видны)")
    print(f"pid игры    : {pid}")
    print(f"окно        : {wid} {geo}")
    print(f"каталог     : {SDIR}")
    print(f"сейвы       : {saves}")
    print(f"кадров      : {nframes} (последний: {last})")
    print(f"телеметрия  : {TEL}")
    print(f"общий плейбук: {PLAYBOOK}")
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
        print("НЕВЕРНЫЕ АРГУМЕНТЫ. Формат:\n" + __doc__)
        return 2
    print("НЕИЗВЕСТНАЯ КОМАНДА:", cmd, "\n" + __doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
