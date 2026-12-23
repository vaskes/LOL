# Running the port

[Back to README](../../README.md)

This assumes the assets of the [asset pipeline](ASSETS.md) are in place.

## Linux

With the assets built, the game runs headless:

    build100/bin/lolcore --path=. --lang=en --virtual-clock \
        --input=docs/port/playthrough/level1.txt

The interactive window on a desktop:

    build100/bin/lolcore --path=. --lang=en --interactive

The launcher of the kit does the same, and it says what it found before it
runs anything:

    bash tools/kyra/run_port.sh info      # what the tree holds
    bash tools/kyra/run_port.sh game      # the game (the window of the desktop)
    bash tools/kyra/run_port.sh census    # the census of the draws
    bash tools/kyra/run_port.sh scenes    # the table of the scenes of the game
    bash tools/kyra/run_port.sh composites # the proof of the composites in a run
    bash tools/kyra/run_port.sh pack      # the pack of the PNGs
    bash tools/kyra/run_port.sh gates     # the gates of the tree
    bash tools/kyra/run_port.sh shot      # a screenshot of the screen
    bash tools/kyra/run_port.sh clean     # the artefacts of the build

The build makes one binary, `build100/bin/lolcore`, that runs both modes of
the screen: the 8-bit legacy path of 1994 at 320x200 cells, and the
true-colour path of the factor 4.  It writes the art of the maps
(`game/graphics/maps_x4`, the factor 1, and `game/graphics/maps_x4_x4`, the
factor 4 by the nearest pixel), the manifest of the factor 4
(`game/graphics/png/manifest_x4.tsv`) and installs two launchers at the root
of the tree:

    ./run-legacy.sh   # the legacy path: --content-scale=1 (pack of the factor 1, wide field)
    ./run-x4.sh       # the factor 4: manifest_x4.tsv, --content-scale=4 (wide field)

`LOL_LANG`, `LOL_WINDOW` and extra options after the launcher name override
the defaults (`en`, `600x450` for the legacy path and `1280x800` for the
factor 4).  The wide field holds the panel of the atlas and its minimap;
`--no-wide` is not passed by the launchers.

## Windows x64

The exe and the data tree live in one folder: `dist-win/lolcore.exe` and
`dist-win/run-lol.bat` next to `game/`, `port/data/` and
`docs/port/scripts/` (the data tree of the Linux pipeline; copy it there or
build with `tools/build_windows.sh --with-data --tree DIR`).  Double-click
`run-lol.bat` or run it from a console; it does, from its own folder:

    set LOL_PACK_MANIFEST=game/graphics/png/manifest_x4.tsv
    lolcore.exe --path=. --lang=en --interactive --window=1280x800 --content-scale=4 --no-wide

The command line of the Windows host is the same as the Linux one.  A
headless deterministic run (for a check or a comparison with Linux):

    lolcore.exe --path=. --lang=en --virtual-clock --content-scale=4 --no-wide ^
        --saves=C:\lol\saves --input=docs\port\playthrough\level1.txt ^
        --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=C:\lol\A.bmp

On a Linux machine the same exe runs under `wine64` (use a separate
`WINEPREFIX` per interactive run, so that two runs do not share the desktop
of the prefix):

    WINEPREFIX=/tmp/wine-lol WINEDEBUG=-all wine64 dist-win/lolcore.exe \
        --path=. --lang=en --virtual-clock --no-wide --content-scale=4 \
        --quit-iterations=1500 --screenshot-iteration=1200 --screenshot=A.bmp

The settings of the Windows host are kept in
`%APPDATA%\lolcore\lolcore.cfg`; the saves go to `--saves=DIR` or to the
folder of the game.  Without `--path` the exe says
`lolcore: --path is required (the asset root)` and exits 2.

See also: [Graphics and upscaling](GRAPHICS.md) ·
[Gates and continuous checks](GATES.md)
