# INTERACTIVE — окно, мышь и клавиатура

`lolcore` умеет показывать игру в окне и принимать оттуда мышь и
клавиатуру. Окно — X11 (Xlib), ввод — тот же контракт, который уже был
в `lolcore/host/lol_host.h` (`EventManager`, `Event`, `Keymap`, `KeyCode`,
`kEventKeyDown`/`kEventKeyUp`/`kEventMouseDown`/`kEventMouseUp`/`kEventMouseMove`).

Режим по умолчанию не изменился: без `--interactive` хоста нет окна, кадр
пишется в файл, и побайтовый гейт кадра остаётся зелёным.

## Сборка

X11 нужен только если он есть в системе: `pkg-config x11` решает, и
сборка без него работает (тогда `--interactive` скажет, что X11 нет).

```bash
make -f lolcore/Makefile            # или BUILD=/workspace/vbuild
```

## Запуск

```bash
# в окне 320x200, с частотой кадров игры
DISPLAY=:99 ./build/bin/lolcore --path=/workspace/lol --lang=en --interactive

# окно другого размера: кадр 320x200 вписывается в него nearest-neighbour
DISPLAY=:99 ./build/bin/lolcore --path=/workspace/lol --lang=en \
    --interactive --window=640x400

# трасса ввода: каждое событие, дошедшее до игры, пишется в stderr
DISPLAY=:99 ./build/bin/lolcore --path=/workspace/lol --lang=en \
    --interactive --trace-input
```

В окно копируется каждый показанный кадр; цвета берутся из палитры игры
так же, как в дампе `--screenshot`, поэтому окно и файл показывают одну
и ту же картинку.

## Доступ снаружи (VNC)

В песочнице:

```bash
# свой X-сервер с VNC на 5901 (Xtigervnc сам поднимает X-сервер)
Xtigervnc :77 -geometry 640x480 -rfbport 5901 -localhost \
    -SecurityTypes None -AlwaysShared -desktop lolcore

# игра в этом дисплее
DISPLAY=:77 ./build/bin/lolcore --path=/workspace/lol --lang=en --interactive
```

Проверка порта:

```bash
python3 -c "import socket; s=socket.create_connection(('127.0.0.1',5901),3); print(s.recv(12)); s.close()"
# b'RFB 003.008\n'
```

Для оператора:

```bash
ssh -L 5901:127.0.0.1:5901 workstation
```

и дальше VNC-клиент на `localhost:5901`. Если VNC-клиента нет — мост
noVNC/websockify (в песочнице их нет, ставить нужно отдельно), URL будет
через тот же туннель.

Скриншот экрана с игрой: `docs/port/images/interactive-x11.png`
(дисплей 640x480, окно игры 320x200 в левом верхнем углу).

## Клавиши и кнопки

Событие X11 превращается в событие игры так:

| X11 | событие игры | что значит |
|---|---|---|
| `KeyPress` | `kEventKeyDown` | клавиша нажата |
| `KeyRelease` | `kEventKeyUp` | клавиша отпущена |
| `ButtonPress` (левая) | `kEventMouseDown` | клик |
| `ButtonRelease` (левая) | `kEventMouseUp` | отпускание |
| `ButtonPress` (правая) | `kEventRightMouseDown` | правая кнопка |
| `ButtonPress` (средняя) | `kEventMiddleMouseDown` | средняя кнопка |
| `MotionNotify` | `kEventMouseMove` | мышь идёт |
| `ClientMessage` | `kEventQuit` | окно закрыли |

Координаты мыши — в системе кадра 320x200 (окно любого размера
пересчитывается в неё).

### Таблица XK_* ⇒ KeyCode

| X11 | KeyCode | значение |
|---|---|---|
| `XK_BackSpace` | `kKeyBackspace` | 8 |
| `XK_Tab` | `kKeyTab` | 9 |
| `XK_Return` | `kKeyReturn` | 13 |
| `XK_Escape` | `kKeyEscape` | 1 |
| `XK_space` | `kKeySpace` | 32 |
| `XK_0` … `XK_9` | `kKey0` … `kKey9` | 48…57 |
| `XK_a` … `XK_z` | `kKeyA` … `kKeyZ` | 65…90 |
| `XK_period` | `kKeyPeriod` | 46 |
| `XK_comma` | `kKeyComma` | 44 |
| `XK_slash` | `kKeySlash` | 47 |
| `XK_minus` | `kKeyMinus` | 45 |
| `XK_equal` | `kKeyPlus` | 43 (игра связывает `+`, а не `=`) |
| `XK_semicolon` | `kKeySemicolon` | 59 |
| `XK_period` + Shift | `kKeyGreater` | 62 (`>`) |
| `XK_comma` + Shift | `kKeyLess` | 60 (`<`) |
| `XK_semicolon` + Shift | `kKeyColon` | 58 (`:`) |
| `XK_Left` | `kKeyLeft` | 0x100 |
| `XK_Up` | `kKeyUp` | 0x101 |
| `XK_Right` | `kKeyRight` | 0x102 |
| `XK_Down` | `kKeyDown` | 0x103 |
| `XK_Home` | `kKeyHome` | 0x104 |
| `XK_End` | `kKeyEnd` | 0x105 |
| `XK_Page_Up` | `kKeyPageUp` | 0x106 |
| `XK_Page_Down` | `kKeyPageDown` | 0x107 |
| `XK_F1` … `XK_F12` | `kKeyF1` … `kKeyF12` | 0x110…0x11B |
| `XK_KP_0` … `XK_KP_9` | `kKeyKp0` … `kKeyKp9` | 0x120…0x129 |
| `XK_KP_Subtract` | `kKeyKpMinus` | 0x12A |
| `XK_KP_Add` | `kKeyKpPlus` | 0x12B |

Буквы и цифры сохраняют свой код при любом Shift (игра связывает их по
коду символа); у знаков, которые даёт только Shift, свой код. Модификаторы
(Shift, Ctrl, Alt, Meta) едут вместе с клавишей в `KeyState::flags`.

Проверка ввода (трасса):

```
input: mouse move to 160,100
input: key down code=65 flags=0x00 ascii=65
input: key up code=65 flags=0x00 ascii=65
input: mouse down at 30,30
input: mouse up at 30,30
```

## Ограничения

* Окно — только X11; SDL2 в песочнице нет (`pkg-config sdl2` пусто).
* Курсор мыши в кадр не рисуется: игра рисует свой курсор через
  `replaceCursor`, а хост его пока не рисует (позиция мыши при этом
  доходит до игры верно).
* Звука в песочнице нет: микшер хоста — `NullMixer`, игра слышит только
  длительность звука.
* Игра в этом порту замирает во вступлении (это не окно и не ввод:
  те же прогоны без окна замирают так же) — поэтому клик по пункту меню
  в этом порту довести до смены кадра не удалось.
