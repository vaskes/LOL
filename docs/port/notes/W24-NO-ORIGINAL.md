# W24 — the purity of the original: the port reads no file of the original delivery

*Wave.*  W24, the last of the night: the closing gate of the plan of the
extensions.  It does not open a new format; it holds the line that the waves
W9–W23 drew.

## The question

The operator asked: after the wave, does the port use **not a single file** of
the original delivery of the game, and only the assets that the pipeline
makes?

The answer needs a measurement, not a promise.  A promise cannot be red, and a
criterion that cannot be red is a criterion that cannot judge.

## The measurement

The runtime of the new path was traced with `strace -e trace=openat` over
the scenario of the operator (the level 1 with the clicks in the room of the
keep, 80000 iterations).  The trace of the path of 1994 (`--no-pack`) was
traced the same way and is the control.

| the path | the opens | the opens of the original delivery |
|---|---|---|
| the new path (the port) | 143 (130 distinct) | **0** |
| the path of 1994 (the oracle of the gates) | 170 (143 distinct) | 35 |

The new path opens:

    port/data/*.json            13 files (the data of the port)
    port/data/*.png             4 atlases of the fonts and the cinematics
    game/graphics/png/**        51 files (the pack of the PNGs)
    game/audio/wav/**            9 files (the sound)
    docs/port/scripts/*.lua      4 files (the scripts of the level)
    saves/**                     1 file (the save of the game)

Not one file of the original delivery: not one `.SHP`, `.CPS`, `.WSA`,
`.FNT`, `.TIM`, `.INF`, `.CMZ`, `.WLL`, `.VMP`, `.VCN`, `.TLC`,
`.DAT`, `.DIP`, `.FDT`, `.TLK`, `.PAL`.

## The strong mode: the original delivery is not there at all

A trace can be read in two ways: the runtime does not open the original, or
the runtime would have opened it but the trace is short.  The strong mode of
the criterion removes the doubt: the whole original delivery (the extracted
members, the files of the ISO, the files of the delivery of the floppy) is
**moved out of the tree** before the run and restored after it.

    the run without the original delivery: rc=0
    the attempts to open the files of the original delivery: 0
    the censuses of the run: every one of them out of the data of the port,
    not one read out of the file of 1994

The game plays the level 1 with the original delivery absent from the disk.
That is the answer to the question of the operator: **yes**, the port runs on
the assets of the tree of the port alone.

## What stays on the disk, and why

The tree of the stand keeps the original delivery, and it is not a leftover:

* `game/_iso/` and `extracted/` are the **input of the pipeline**: the
  build of the CD is what the assets are made of (`tools/build_port_assets.py
  --iso-dir game/_iso/DATA`).  The pipeline is the tool that turns the
  original into the modern formats; it cannot exist without the original.
* the path of 1994 (`--no-pack`) reads the original **by contract**: it is
  the oracle of the gates, the picture of what the game did in 1994.  It is
  not a leftover either.

Neither of them is opened by the runtime of the new path.  The gate of the
wave holds that line: the moment the new path touches the original, the gate
is red.

## The files

* `tools/check_no_original.py` — the trace: the opens of the original
  delivery, the opens of the formats of the original game, the reads of the
  assets of the port.
* `tools/check_no_original.sh` — the criterion: the run, the trace, the
  census; the mode `--without-original` hides the original delivery for the
  time of the run.

## The criterion

    bash tools/check_no_original.sh /opt/lol
    bash tools/check_no_original.sh /opt/lol --without-original

The criterion is red when the runtime opened a file of the original delivery,
when a read came out of the file of 1994, when a census of the run is empty
(the criterion cannot judge), or when the run did not finish with the code 0.

The negative control: the same script on the trace of the path of 1994 is
**red** — it finds the 35 files of the original delivery.  A gate that is
green on both sides is not a gate.

## What the wave does not touch

* the corpus of 18.11 is red and is not the business of this wave: the
  measurement of W22 showed that the run of 1994 differs from the corpus in
  exactly the same pixels, so the corpus is stale, not the port.
* the gate of the runtime is not deterministic: the mixer of the game goes
  by the wall clock.  The wave does not make it worse and does not make it
  better.
* the index of the containers still names the 30 members `.TLK` of the
  original (`lolcore/data/lol_container_index_data.h`).  The names are known;
  the files are not opened.  The runtime of the new path reads the talk of
  the game out of `port/data/text.json` and the voice out of
  `game/audio/wav/**`.
* `port/data/kyra.dat` is a binary file, but it is **not** the delivery of
  the game: it is the engine data of the Kyra engine of ScummVM, byte for
  byte the file of upstream.  The runtime does not open it either (the
  tables are read out of `port/data/static-data-v2.json`).

## The rights of the content

The *format* is modern: PNG, JSON, Lua, WAV.  The *content* is the work of
Westwood and it stands under CC BY-NC 4.0 (`game/graphics/png/README.md`).
The port is GPLv3; the content of the game is CC BY-NC 4.0, and the two trees
are never mixed.  A tree of the assets that is free of the binary of the
original is a step to the publication, not a statement of the rights of the
content.
