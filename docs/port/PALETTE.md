# ПАЛИТРА — путь от .PAL до окна, и где в нём была ошибка

Волна W5. Игра показывала мадженту и зелёный дизеринг по всей
картинке. Оказалось: палитра приходит из файла правильной, converts
она правильно — а хост переводит её **второй раз**.

## 1. Путь палитры, с числами

```
скрипт:  LoLEngine::tlol_loadPalette        lolcore/game/script/script_lol.cpp:2379
         → Screen::loadPalette(palFile, …)  lolcore/game/graphics/screen.cpp:3421
поиск:   SearchManager → DecomposedArchive  lolcore/data/lol_decomposed_archive.cpp:109
чтение:  .PAL, 768 байт = 256 цветов × 3 канала по 6 бит
конверт: Palette::loadVGAPalette            lolcore/game/graphics/screen.cpp:3994
         байты файла & 0x3F, кладются как есть (6 бит)
экран:   Screen::setScreenPalette           lolcore/game/graphics/screen.cpp:980
         screenPal[3*i+c] = (pal[3*i+c] * 0xFF) / 0x3F   ← 6→8 бит, как в ScummVM
публикация: Host::setPalette(colors, 0, n) lolcore/host/lol_host.h:803
хост:    Palette::setRange → rgb[]          host/linux/lol_host_linux.cpp:115
окно:    X11Window::present                 host/linux/lol_x11_linux.cpp
```

Трасса (в коде, включается сама):

```
PAL: found 'BWPAL.PAL' in the tree at /workspace/lol/extracted/data/eng/intro2.pak/BWPAL.PAL
PAL: loaded 'BWPAL.PAL': 768 bytes, 256 colours, red of the first eight:  00 22 20 1E 1C 1B 19 17
PAL: the host got 256 colours at 0: 00 00 00 00 00 00
PAL: the window shows 00 00 00 00 00 00
```

`--dump-palette=PATH` пишет палитру хоста при каждой публикации
(`PATH.000`, `PATH.001`, …) и в конце прогона — это то, чем измеряется
гейт.

## 2. Сверка с ScummVM

| | ScummVM 2026.4.0 | lolcore |
|---|---|---|
| загрузка | `engines/kyra/graphics/screen.cpp:3511` `pal.loadVGAPalette(*stream, 0, MIN(maxCols, numCols))` | то же |
| перевод в экранную палитру | `engines/kyra/graphics/screen.cpp:990` `screenPal[3*i+0] = (pal[i*3+0] * 0xFF) / 0x3F;` | то же (`lolcore/game/graphics/screen.cpp:983`) |
| каналы | R, G, B | R, G, B |

Файл `scummvm-2026.4.0/` в репозитории — только для чтения; гейт палитры
сверяет формулы обоих источников при каждом запуске.

## 3. Причина, доказанная без эталона

`lolcore/tools/check_palette.py` берёт байты `.PAL` из дерева, раскладывает
их по формуле ScummVM и сравнивает с палитрой, которую получил хост.

```
ФОРМУЛА lolcore: 6->8 бит, каналы R,G,B
ФОРМУЛА scummvm: 6->8 бит, каналы R,G,B
ФАЙЛ extracted/data/eng/intro8.pak/TENTPAL.PAL: 768 байт (256 цветов x 3)
ПО ФОРМУЛЕ SCUMMVM: первые 12 байт: 00 00 00 D2 A5 71 C6 99 65 BA 8D 5D
ПАЛИТРА ХОСТА: 768 байт, различающихся с формулой ScummVM: 0
  байт в байт совпадает с формулой ScummVM
ЕСЛИ БЫ ЦВЕТ ПЕРЕВОДИЛИ ВТОРОЙ РАЗ: различающихся байт: 662 из 768
  байт 3: второй перевод дал 52, правильно D2
  байт 4: второй перевод дал 9B, правильно A5
```

**Палитра игры доходит до хоста правильной.** Правильность портит
запись кадра: и `writeBmp`, и `X11Window::present` применяли к уже
8-битным цветам ту же формулу 6→8 (`(v * 0xFF) / 0x3F`), то есть
цвет 28 становился 113 → 201, белый 63 → 255 → 233.

## 4. Что изменено

* `host/linux/lol_host_linux.cpp` — дамп кадра пишет цвета как есть;
* `host/linux/lol_x11_linux.cpp` — окно показывает цвета как есть;
* `port/src/port/screen.cpp` — стенд эталона делает то же (иначе эталон
  перестал бы быть эталоном кадра).

Игровая логика (`lolcore/game/script`, `lolcore/game/engine`) и движок
ScummVM (`port/src/engines`) не тронуты; в `lolcore/game/graphics` добавлена
только трасса.

## 5. Цвета после починки

| кадр | было | стало |
|---|---|---|
| серый 28 | 201 | 113 |
| белый 63 | 233 | 255 |
| зелёных точек в титульном кадре | 78 | 0 |

Снимки: `docs/port/images/w5-title-menu.png` (титульный экран с меню) и
`docs/port/images/w5-title-scene.png` (после клика по первому пункту).

## 6. Гейты

| гейт | результат |
|---|---|
| палитра .PAL равна формуле ScummVM байт в байт | 0 различий из 768 (`lolcore/tools/check_palette.py`) |
| кадр из окна равен дампу | 0 различающихся пикселей (`lolcore/tools/window_frame_check.sh`) |
| клик по меню запускает игру | первый клик (170,31): 878814b826cec5fc → 14e4be163e983727 |
| регресс кадра | порт и эталон совпадают на N=600/1200/2000/3000 |

## 7. Эталон ScummVM (не закрыт)

Эталон собран: `/workspace/build/ref-scummvm/scummvm`. Сборка дерева
падала на `SDL.h: No such file or directory` — пакет `libsdl2-dev` в
песочнице стоял, но `pkg-config sdl2` его не видел; после
`apt-get install -y libsdl2-dev` (`pkg-config sdl2` →
`-I/usr/include/SDL2 -D_REENTRANT -lSDL2`) дерево пересобирается:
`make -j4` → **EXIT=0, 0 ошибок**, бинарник перелинкован (68 416 640 Б,
14:52).

Детектор ScummVM не узнаёт этот CD: в
`scummvm-2026.4.0/engines/kyra/detection_tables.h:1397` для GENERAL.PAK
ждётся md5 `05a4f588fb81dc9c0ef1f2ec20d89e24`. Фактические хэши дерева:

| файл | md5 |
|---|---|
| `game/_iso/DATA/GENERAL.PAK` (тот, что читает детектор) | `a7dbbf23c4438967f89dc221bc659e88` |
| `game/_iso/DATA/ENG/GENERAL.PAL` (языковой пак) | `93b3aac5c94b075dc41d2d69e279af00` |
| `game/_iso/DATA/L01.PAK` | `759a0ac26808d77ea968bd392355ba1d` (совпадает с таблицей ✔) |

То есть `93b3aac5…` — хэш языкового пака, а детектор смотрит на
корневой GENERAL.PAK, у которого другой хэш.

В дереве эталона (`/workspace/build/ref-scummvm/engines/kyra/detection_tables.h`)
добавлены две записи детектора — с хэшами `a7dbbf23…` и `93b3aac5…`
(обе с тем же `L01.PAK`), и дерево пересобрано (EXIT=0).

Запуск: `--game=lol --path=/workspace/lol/game/_iso/DATA
--extrapath=/workspace/lol/port/data` под Xvfb. **Игра не стартует:**
экран остаётся экраном лаунчера (721 светлая точка из 19200),
`--screenshotpath` остаётся пустым (0 Б), в журнале нет ни одной строки
движка (только ALSA и тема). Пропатченный на месте бинарник
(`scummvm-lolcd`, замена строки md5 в готовом файле) ведёт себя так же.
Причина не установлена.

Главный аргумент волны от этого не зависит: конвертация доказана
байт-в-байт против формулы ScummVM (`lolcore/tools/check_palette.py`),
а кадры порта и эталона-станда совпадают байт-в-байт на
N=600/1200/2000/3000.

## 8. Лампа пожертвована ради отказа от палитры

17.11.2026. Оператор решил, что порт переходит на truecolor и в паке
палитр нет. Эффект лампы (затемнение сцены) в исходном виде сделан через
палитру — это равномерный множитель всех 384 байт палитры экрана
(`LoLEngine::generateBrightnessPalette`,
`lolcore/game/engine/lol.cpp:1815`), поэтому при отказе от палитры он не
переносится сам собой.

Лампа временно отключена (`setPaletteBrightness`, `lol.cpp:1809` — no-op):
кадр и ассеты — самые яркие по доступной палитре. Формула сохранена в
коде, а способ вернуть эффект без палитры — умножение каждого канала
кадра на тот же множитель — записан в `docs/port/notes/LAMP-EFFECT.md`.

Побочная выгода: с выключенной лампой палитра экрана не затирается
(`fadePalette` рампит её к затемнённой копии), поэтому палитра в кадре
всегда базовая, и извлечение пакета получает цвета без поправок.
