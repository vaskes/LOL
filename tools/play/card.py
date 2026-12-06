#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""card.py — карточка главы одним изображением: карта + шаги. Один vision-вызов на главу.

    python3 card.py 11          карточка главы 11 маршрута (sol-bv)
    python3 card.py 13 lena     карточка раздела 13 атласа (sol-lena)
    python3 card.py all         собрать все карточки сразу

Результат: /workspace/play/cards/bv-11.png, lena-13.png ...
"""
import json, os, re, sys
from PIL import Image, ImageDraw, ImageFont

REPO = "/workspace/lol"
WT = json.load(open(os.path.join(REPO, "lore/landsoflore-text/walkthrough.json")))
MAPDIR = os.path.join(REPO, "lore/landsoflore.ru/pics/solutions")
OUTDIR = "/workspace/play/cards"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONTB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

BG = (24, 20, 18)
FG = (236, 228, 210)
DIM = (176, 164, 140)
ACC = (232, 186, 96)


def local_map(url):
    if not url:
        return None
    m = re.search(r"/(\d+\.(?:jpg|png))$", url)
    if not m:
        return None
    p = os.path.join(MAPDIR, m.group(1))
    return p if os.path.exists(p) else None


def wrap(draw, text, font, maxw):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if draw.textlength(t, font=font) <= maxw:
            cur = t
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def card(wt, chapter):
    steps = []
    for s in chapter.get("steps") or []:
        t = (s.get("text") or "").strip()
        if t:
            steps.append(t)
    title = chapter.get("title", "")
    head = f"ГЛАВА {chapter['n']} — {title}" if wt == "bigvax" else f"РАЗДЕЛ {chapter['n']} — {title}"

    fmap = ImageFont.truetype(FONTB, 22)
    fstep = ImageFont.truetype(FONT, 16)
    fnum = ImageFont.truetype(FONTB, 16)
    flabel = ImageFont.truetype(FONTB, 18)

    mapw = 560
    textw = 760
    pad = 16
    img = Image.new("RGB", (pad * 2 + mapw + textw, 700), BG)
    d = ImageDraw.Draw(img)

    d.text((pad, pad), head, font=fmap, fill=ACC)
    d.text((pad, pad + 32), "sol-bv (маршрут)" if wt == "bigvax" else "sol-lena (атлас)",
           font=flabel, fill=DIM)

    # карта
    mp = local_map(chapter.get("map_url"))
    mx, my = pad, pad + 62
    if mp:
        m = Image.open(mp).convert("RGB")
        scale = min(mapw / m.width, 560 / m.height)
        m = m.resize((int(m.width * scale), int(m.height * scale)), Image.LANCZOS)
        d.rectangle([mx - 2, my - 2, mx + m.width + 1, my + m.height + 1], outline=(90, 80, 66))
        img.paste(m, (mx, my))
        d.text((mx, my + m.height + 6), os.path.basename(mp), font=flabel, fill=DIM)
    else:
        d.text((mx, my), "(карты нет)", font=flabel, fill=DIM)

    # шаги
    tx = pad + mapw + 18
    ty = pad + 62
    d.text((tx, ty), "ШАГИ", font=flabel, fill=ACC)
    ty += 26
    for i, s in enumerate(steps, 1):
        lines = wrap(d, s, fstep, textw - 34)
        # номер шага
        d.text((tx, ty), f"{i}.", font=fnum, fill=ACC)
        for j, ln in enumerate(lines):
            d.text((tx + 30, ty + j * 21), ln, font=fstep, fill=FG)
        ty += len(lines) * 21 + 6
        if ty > 660:
            d.text((tx + 30, ty), "...", font=fstep, fill=DIM)
            break
    return img


def build(wt, n):
    chapters = WT[wt]["chapters"]
    ch = next((c for c in chapters if c["n"] == n), None)
    if not ch:
        print("нет такой главы")
        return 1
    os.makedirs(OUTDIR, exist_ok=True)
    img = card(wt, ch)
    tag = "bv" if wt == "bigvax" else "lena"
    p = os.path.join(OUTDIR, f"{tag}-{n:02d}.png")
    img.save(p)
    print(p, img.size)
    return 0


def build_all():
    os.makedirs(OUTDIR, exist_ok=True)
    for wt in ("bigvax", "lena"):
        for ch in WT[wt]["chapters"]:
            img = card(wt, ch)
            tag = "bv" if wt == "bigvax" else "lena"
            img.save(os.path.join(OUTDIR, f"{tag}-{ch['n']:02d}.png"))
    print("карточки:", OUTDIR, len(os.listdir(OUTDIR)))


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a:
        print(__doc__)
        sys.exit(2)
    if a[0] == "all":
        build_all()
    else:
        wt = "lena" if len(a) > 1 and a[1] == "lena" else "bigvax"
        sys.exit(build(wt, int(a[0])))
