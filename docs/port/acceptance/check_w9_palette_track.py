#!/usr/bin/env python3
"""Приёмка corr43: траектория публикаций палитры (шаг фейда).

Критерий волны: фейд true-colour пути должен стоять на том же шаге, что и
фейд 8-битного пути.  Число публикаций (PALPUB) само по себе не доказывает
это: публикация идёт в обоих путях одинаково (fadePalStep -> setScreenPalette
-> publishPalette).  Доказывает это СОДЕРЖАНИЕ палитр и их порядок.

Скрипт сравнивает два лога прогона:
  --old  лог пути 8 бит  (корпус волны W9)
  --new  лог пути true colour

Выход: 0 — траектории совпали, 1 — расхождение (и печать разницы).
"""
import argparse
import re
import sys

PUB = re.compile(r"PALPUB:\s*pub\s+(\d+)\s+count\s+(\d+)\s+start\s+(\d+)\s+pal\s+([0-9a-f]+)")


def read_track(path):
    """Список (pub, hash) публикаций палитры по порядку появления."""
    track = []
    with open(path, "r", errors="replace") as fh:
        for line in fh:
            m = PUB.search(line)
            if m:
                track.append((int(m.group(1)), m.group(4)))
    return track


def first_divergence(old, new):
    """Индекс первого расхождения по содержанию палитр (без учёта номера pub)."""
    n = min(len(old), len(new))
    for i in range(n):
        if old[i][1] != new[i][1]:
            return i
    if len(old) != len(new):
        return n
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--old", required=True)
    ap.add_argument("--new", required=True)
    args = ap.parse_args()

    old = read_track(args.old)
    new = read_track(args.new)

    print("публикаций палитры: 8-битный %d, true colour %d" % (len(old), len(new)))
    if not old or not new:
        print("ПРОБЛЕМА: в логе нет ни одной публикации палитры")
        return 1

    div = first_divergence(old, new)
    old_hashes = set(h for _, h in old)
    new_hashes = set(h for _, h in new)

    if div is None:
        print("траектории совпали: публикация %d = публикация %d" % (len(old), len(new)))
        print("ПРОБЛЕМ: 0")
        return 0

    print("первое расхождение по порядку: позиция %d" % div)
    lo = max(0, div - 2)
    print("  8-битный:   " + " ".join("%d:%s" % (i, h) for i, h in old[lo:div + 4]))
    print("  true colour:" + " ".join("%d:%s" % (i, h) for i, h in new[lo:div + 4]))
    only_old = [h for h in (x[1] for x in old) if h not in new_hashes]
    only_new = [h for h in (x[1] for x in new) if h not in old_hashes]
    print("только в 8-битном (%d): %s" % (len(only_old), " ".join(only_old[:12])))
    print("только в true colour (%d): %s" % (len(only_new), " ".join(only_new[:12])))
    print("последняя палитра: 8-битный %s, true colour %s" % (old[-1][1], new[-1][1]))
    print("ПРОБЛЕМ: траектория палитр не совпадает (позиция %d)" % div)
    return 1


if __name__ == "__main__":
    sys.exit(main())
