# DONE corr41 — the pack of the true colour and its acceptance

The wave W9 (the pack) is closed.  The pack of the PNGs of the game in true
colour is in the tree of the delivery (`game/graphics/png/`), and the
acceptance of the pack against the screens of the old port is green: **132
frames out of 7 screens, 93169 pixels, 0 differences**, and the negative
control gives 48889 differing pixels.

* the task: corr41 (the pack and its acceptance), the executor
* the tools: `tools/graphics/build_pack.py` (the builder, unchanged),
  `tools/graphics/pack_keys.py` (the keys of the members of the pack),
  `tools/graphics/pack_scenes.py` (the table of the screens),
  `tools/graphics/locate_on_shot.py` (the locator),
  `tools/graphics/compare_pack_with_port.py` (the comparison)
* the pack: `game/graphics/png/` (the pictures, the manifest, the README),
  the index of the pack is in the tree, the pictures are not

## The pack

```
the members                                330 (89 SHP, 241 WSA)
the frames                                 7972 (3492 SHP, 4480 WSA)
the PNGs                                   11438
the bytes of the PNGs                      22231679
the rows of the manifest                   11438
the errors of the builder                  0
the keys of the palette                    10 (own, pub044, pub065, pub128,
                                                  pub149, pub213, pub215,
                                                  pub218, pub221, pub236)
the members with more than one key         22
```

The census of the draws (`docs/port/census`) gives 8653 rows: the key of the
palette of every member at the moment it was drawn, and the fallback
`pub065` for the members that were never drawn.  The pack of the acceptance
has 11438 rows: **the keys of the screens in which a member is visible are
added** (40 keys added, 7 screens), so that a member that is visible on a
screen is in the pack under the key of the palette of that screen — whether
the census saw it drawn there or not (the rule of the findings of the wave
W9, §3).  The fallback `pub065` is kept for every member that does not carry
a palette of its own.

The members that carry a palette of their own (22 of them, a WSA member with
a palette of 0x300 bytes) keep the key `own` alone: the port draws such an
animation with its own palette (`lolcore/game/graphics/wsamovie.cpp:78`),
so its appearance does not depend on the scene.  The two keys of the screen
that the census saw at the draw of `GUARD.WSA` (`pub227`, `pub236`) are
dropped: the pictures under them are never on the screen.

## The tree of the delivery and the rights

```
game/graphics/png/manifest.tsv   the index of the pack (11438 rows + the header)
game/graphics/png/README.md      the rights of the content (CC BY-NC 4.0)
game/graphics/png/SHP/**, WSA/** 11438 PNGs (not in the index)
```

The stubs of the wave W8 (7062 files of 0 bytes in `game/graphics/png/`) are
replaced by the pack.  Only the index and the rights go into the index of
the code: the pictures are the content of the game, so `.gitignore` keeps
them out and lets `manifest.tsv` and `README.md` in (the code of the port is
GPLv3, the content of the game is CC BY-NC 4.0, and the two trees are never
merged).

## The acceptance

The screens are the screens of the old port (the 8 bit path of the tree).
The comparison is by the key of the palette of the screen: the PNG of the
pack, put on the same background, is compared with the screen pixel by
pixel.  The control is the same frames re-expanded under another base
palette: they have to differ, otherwise the zeros would mean nothing.

| screen | the key | the frames | the pixels | the differences | the control |
|---|---|---|---|---|---|
| chargen | pub149 | 7 | 6188 | **0** | 333 |
| keep | pub236 | 18 | 28010 | **0** | 19719 |
| scene3 | pub221 | 53 | 12325 | **0** | 2376 |
| scene3b | pub215 | 21 | 9714 | **0** | 3604 |
| base25000 | pub149 | 3 | 2092 | **0** | 274 |
| sw2_30000 | pub236 | 9 | 25126 | **0** | 19705 |
| level218 | pub218 | 21 | 9714 | **0** | 2878 |
| **the total** | | **132** | **93169** | **0** | **48889** |

```
the screens                             7 (the task asks for 4)
the frames                              132 (the task asks for 70)
the differences                         0
the fallbacks (the pack holds the member under another key)   0
the members that are missing from the pack                     0
the frames of the members that carry a palette of their own    2
  (GUARD.WSA frame 0 on the keep, GUARD.WSA frame 3 on sw2_30000)
```

**The lamp is off in every screen of the corpus.**  The lamp is a uniform
multiplier of the palette of the screen, so a screen with the lamp on has
colours that are not the entries of the palette of the scene.  Measured: the
distinct colours of every screen and the part of them that is in the palette
of its scene:

| screen | the key | the distinct colours | the colours in the palette of the scene |
|---|---|---|---|
| chargen | pub149 | 105 | 105 (100%) |
| keep | pub236 | 113 | 113 (100%) |
| scene3 | pub221 | 90 | 90 (100%) |
| scene3b | pub215 | 92 | 92 (100%) |
| base25000 | pub149 | 118 | 118 (100%) |
| sw2_30000 | pub236 | 101 | 101 (100%) |
| level218 | pub218 | 103 | 103 (100%) |

**The negative control.**  Every screen gives differences under a foreign
palette (274 to 19719 pixels), the total 48889: the comparison tells the
palettes apart, the zeros are not vacuum.

## The checks of the tree

| the check | the result |
|---|---|
| `make -f lolcore/Makefile pack-reader-check MANIFEST=game/graphics/png/manifest.tsv` | 11438 members, PROBLEMS: 0, ALL PASSED (the size, the mask of the transparency and the number of the opaque pixels of every picture; every member is found by its member, its frame and its palette, and is not found under a palette it is not drawn under) |
| `python3 docs/port/acceptance/check_w9_pack.py game/graphics/png/manifest.tsv` | PROBLEMS: 0, ALL PASSED (the independent reader of the pack: 7972 members (member and frame), 6442 under one palette, 1530 under several, 10 palettes; every picture is of the colour type 6, no PLTE) |
| `sh docs/port/acceptance/check_kyra_json.sh port/data/static-data-v2.json port/data/static-data-v2.json.sha256 port/data/kyra.dat` | rc=0, "OK: the static tables of the engine are JSON, they are readable and they match the archive" |
| `make -f lolcore/Makefile all` | rc=0, the independence gate: 121 files, 0 violations |
| the port runs | rc=0, the title screen (`docs/port/playthrough/title-screen.txt`, `--quit-frames=200`) |

## The tools of the acceptance, and what they had to be told

Two things were missing in the tools, and both are fixed in this wave:

* the locator did not say under which palette it found a frame.  It says
  now: the key of the screen, or `own` for the members that carry a palette
  of their own (`GUARD.WSA` is found on the keep screen with its own
  palette: 176x120, 21114 opaque pixels, 0 differences — the expansion of
  the palette of the member is the expansion of the port, `a3efc7b6`).
* the comparison looked the picture of the pack up under the key of the
  screen for every frame.  It uses now the key of the report of the locator,
  so a frame is never taken under a palette it is not drawn under: the
  fallbacks of the acceptance are 0.

The pack is built with the census of the draws and the table of the screens
(`tools/graphics/pack_scenes.tsv`, 132 rows, 7 screens — the join of the
reports of the locator of the corpus):

```
python3 tools/graphics/pack_scenes.py --out tools/graphics/pack_scenes.tsv --located <the report of the locator>
python3 tools/graphics/pack_keys.py --census docs/port/census --scenes tools/graphics/pack_scenes.tsv --out <the census of the pack>
python3 tools/graphics/build_pack.py --pak-dir game/_iso/DATA --census <the census of the pack> --palette-dir <the dumps of the palette> --out game/graphics/png
```

The key of a screen in the table is the key of the palette of the screen: it
is the key of the frames that do not carry a palette of their own (the
frames of the members that carry one are found under the key `own`).

## The screens of the corpus

Six of the seven screens are the screens of the wave W9 (the old port):
`chargen`, `keep`, `scene3`, `scene3b`, `shot_base_25000`, `sw2_30000`.  The
seventh (`level218`) was taken in this wave: the port was run with the
script of the wall clock (`docs/port/playthrough/level1-walk-wall.txt`) at
the frame limits 24000 to 36000, in parallel, and the picture of the frame
limit was written with `--screenshot` while the palette of the moment was
written with `--dump-palette`.  The five runs of the range give the same
picture (the sha256 of the five files is the same), and it is a screen that
the corpus of the wave W9 did not have: the room of the level under the
palette `pub218`.  The palette of the screen at the frame limit differs from
`pal.218` of the run of the wave W9 in 3 bytes, in the entries that the
screen does not use.

## What is not covered

* the title screen: 0 frames.  It is drawn from `TITLE.CPS`, a static
  picture, and the pack holds the SHP and the WSA only.  This is not a
  defect.
* the blind spot of the tracing: the 6 members that reach the screen only
  through a page of the game (111 frames) are never drawn, so the census
  does not know their palette.  The pack holds them under the fallback
  `pub065` and under the keys of the screens in which they were located.
* the dumps of the palette of the run of the census (238 files of 768
  bytes) are not in the tree: the manifest pins their digest
  (`sha256_palette`).  The pack cannot be rebuilt from the tree alone.
* the screens of the corpus are not in the tree either: they are the
  screens of the old port of the wave W9 (`/workspace/w7b/run`) and one
  screen of this wave.

## The state of the task

| step | state |
|---|---|
| the pack in the tree of the delivery | done, 11438 PNGs, 0 errors |
| the index and the rights in the index of the code | done (`manifest.tsv`, `README.md`, the exception in `.gitignore`) |
| the comparison by the key of the palette | done, 132 frames, 7 screens, 0 differences, 0 fallbacks |
| the negative control | done, 48889 differing pixels |
| the lamp off in the corpus | done, 100% of the colours of every screen are in the palette of its scene |
| the reader of the index of the pack | done, PROBLEMS: 0 |
| the regression of the tables of `KYRA.DAT` | green |
| the port is not broken | done, rc=0, the title screen |
| the next step: the port reads the pack | W9-INTEGRATION |
