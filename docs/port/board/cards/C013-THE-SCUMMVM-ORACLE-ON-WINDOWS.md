# C013 — The ScummVM oracle (port/) on Windows — BACKLOG, not in the Windows story

Lane: work
Area: D host / F acceptance
Status: backlog (not in the story W42.80; open on the operator's word)
Card date: 2026-12-17, base commit: 6d77438e (main after R007)

## Why it is backlog

The player is `lolcore` (the engine + the host); the ScummVM shim `port/`
(`lolport`) is the **oracle** of the frame gate (docs/port/acceptance), it is not built
on the kit and it is not shipped. The Windows story C008–C012 does not need it. If the
operator wants `lolport.exe` too, the work is: a `PLATFORM=windows` path of
`port/Makefile` (no `-DPOSIX -DUNIX`, no `-DUSE_ALSA`/`-lasound`, the Win32/SDL
backend sources of ScummVM 2026.4.0 instead of the POSIX ones, the plugins/win32,
`README` + context), and the acceptance is the same frame parity of the oracle.
