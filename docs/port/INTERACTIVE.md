# INTERACTIVE — window, mouse and keyboard

`lolcore` can show the game in a window and accept mouse and
keyboard from it. The window is X11 (Xlib), input is the same contract that was already
in `lolcore/host/lol_host.h` (`EventManager`, `Event`, `Keymap`, `KeyCode`,
`kEventKeyDown`/`kEventKeyUp`/`kEventMouseDown`/`kEventMouseUp`/`kEventMouseMove`).

The default mode has not changed: without `--interactive` the host has no window, the frame
is written to a file, and the byte-by-byte frame gate remains green.

## Build

X11 is needed only if it is present in the system: `pkg-config x11` decides, and
the build works without it (then `--interactive` will say there is no X11).

```bash
make -f lolcore/Makefile            # or BUILD=/workspace/vbuild
```

## Run

```bash
# in a 320x200 window, at the game's frame rate
DISPLAY=:99 ./build/bin/lolcore --path=/workspace/lol --lang=en --interactive

# window of a different size: the 320x200 frame is fitted into it nearest-neighbour
DISPLAY=:99 ./build/bin/lolcore --path=/workspace/lol --lang=en \
    --interactive --window=640x400

# input trace: every event that reaches the game is written to stderr
DISPLAY=:99 ./build/bin/lolcore --path=/workspace/lol --lang=en \
    --interactive --trace-input
```

Every displayed frame is copied into the window; colors are taken from the game's palette
just as in the `--screenshot` dump, so the window and the file show the same
picture.

## External access (VNC)

In the sandbox:

```bash
# own X server with VNC on 5901 (Xtigervnc starts the X server itself)
Xtigervnc :77 -geometry 640x480 -rfbport 5901 -localhost \
    -SecurityTypes None -AlwaysShared -desktop lolcore

# the game on this display
DISPLAY=:77 ./build/bin/lolcore --path=/workspace/lol --lang=en --interactive
```

Port check:

```bash
python3 -c "import socket; s=socket.create_connection(('127.0.0.1',5901),3); print(s.recv(12)); s.close()"
# b'RFB 003.008\n'
```

For the operator:

```bash
ssh -L 5901:127.0.0.1:5901 workstation
```

and then a VNC client on `localhost:5901`. If there is no VNC client — a noVNC/websockify
bridge (they are not in the sandbox, must be installed separately), the URL will be
through the same tunnel.

Screenshot of the screen with the game: `docs/port/images/interactive-x11.png`
(640x480 display, 320x200 game window in the top-left corner).

## Keys and buttons

An X11 event is converted into a game event like this:

| X11 | game event | meaning |
|---|---|---|
| `KeyPress` | `kEventKeyDown` | key pressed |
| `KeyRelease` | `kEventKeyUp` | key released |
| `ButtonPress` (left) | `kEventMouseDown` | click |
| `ButtonRelease` (left) | `kEventMouseUp` | release |
| `ButtonPress` (right) | `kEventRightMouseDown` | right button |
| `ButtonPress` (middle) | `kEventMiddleMouseDown` | middle button |
| `MotionNotify` | `kEventMouseMove` | mouse moving |
| `ClientMessage` | `kEventQuit` | window closed |

Mouse coordinates are in the 320x200 frame system (a window of any size
is recalculated into it).

### Table XK_* ⇒ KeyCode

| X11 | KeyCode | value |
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
| `XK_equal` | `kKeyPlus` | 43 (the game binds `+`, not `=`) |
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

Letters and digits keep their code under any Shift (the game binds them by
character code); signs that only Shift produces have their own code. Modifiers
(Shift, Ctrl, Alt, Meta) travel with the key in `KeyState::flags`.

Input check (trace):

```
input: mouse move to 160,100
input: key down code=65 flags=0x00 ascii=65
input: key up code=65 flags=0x00 ascii=65
input: mouse down at 30,30
input: mouse up at 30,30
```

## Limitations

* Window — X11 only; there is no SDL2 in the sandbox (`pkg-config sdl2` is empty).
* The mouse cursor is not drawn in the frame: the game draws its own cursor via
  `replaceCursor`, and the host does not draw it yet (the mouse position still
  reaches the game correctly).
* There is no sound in the sandbox: the host mixer is `NullMixer`, the game only hears
  the sound duration.
* The game freezes in the intro in this port (this is not the window or input:
  the same runs without a window freeze the same way) — so a click on a menu item
  in this port could not be brought to a frame change.
