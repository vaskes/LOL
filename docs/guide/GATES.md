# Gates and continuous checks

[Back to README](../../README.md)

## The gates of the work

The work is checked by itself, and the instruments are in the kit:

| the instrument | what it proves |
|---|---|
| `docs/port/acceptance/check_script_runtime.py` | the two paths of the scripts of the game (the code of 1994 and the Lua of the port) give the same game: the same frames, the same sound, the same journal |
| `docs/port/acceptance/check_mixer_determinism.py` | the sound of a run does not depend on the speed of the machine: two runs of the same scenario are the same sound, byte for byte |
| `docs/port/acceptance/accept_wave.sh` | the new path and the path of 1994 show the same picture, pixel by pixel, outside the fades |
| `tools/check_no_original.sh` | the runtime of the port opens no file of the original delivery |
| `tools/check_port_assets.sh` | every asset of the tree is the one the manifest names |

## Continuous checks (GitHub Actions)

`.github/workflows/ci.yml` runs on every push, on every pull request and on
demand.  The runner has no game content — the CD is copyrighted and never in
the repository — so CI checks only what is data-free:

| the job | what it runs |
|---|---|
| `hygiene` | `tools/guard_repo.sh HEAD` — the repository fence: no game data, no assets, no big files |
| `linux` | `make -f lolcore/Makefile BUILD=build-ci all` on Ubuntu (the build of the host and the independence gate — no framework include and no framework symbol), the data-free instrument checks `json-reader-check` (the reader of the tables against `port/data/kyra.dat`), `progress-check`, `surface-rgba-check PNG=`, and a smoke of the binary: `lolcore` without arguments exits 2 with `--path is required` |
| `windows` | `tools/build_windows.sh` on Ubuntu with the MinGW-w64 cross toolchain: the build, `PE32+ x86-64`, the DLL imports restricted to GDI32/KERNEL32/msvcrt/USER32/WINMM, `dist-win/` holding the three files, and — when `wine64` is available on the runner — the smoke of `lolcore.exe`: it exits 2 with `lolcore: --path is required (the asset root)` |

The workflow is the guard against silent regressions of the code that builds
without the game: a broken Linux build, a broken cross build, an
`lolcore.exe` that pulls a runtime DLL, a table reader or a surface check that
fails, or a change of the command line of the host turn it red.

What CI does **not** check is everything that needs the assets of the CD:
the frame parity with the oracle (`make -f lolcore/Makefile frame-gate`, the
oracle `lolport`), the pack and level gates (`check_level_data.py`,
`check_script_lua.py`, `pack-reader-check`), the sound dumps and the
interactive runs with the assets.  Those stay on the kit — see
`docs/port/acceptance/GATES-ON-THE-KIT.md` and
`docs/port/context/10-KIT-RECIPES.md`.

---

Next: [Status and milestones](STATUS.md)

See also: [Building](BUILDING.md) · [Running the port](RUNNING.md)
