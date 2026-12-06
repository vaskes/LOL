# W9 — the frames of the pack are re-baked under the palette of the scene

17.11.2026. The wave W8 extracted every member of the PAK corpus into a PNG
of the color type 6 (RGBA8), but it baked every frame with ONE palette: the
palette of the title screen (`STARTUP.PAK/TITLE.CPS`).  The column
`palette_source` of the manifest of the pack names that palette for 7450 of
the 7972 rows (93 %).

The game does not use that palette outside the title screen.  This note
holds the measurement of the re-bake: the frames of the pack that are
visible on a screen of the port are baked again under the palette that the
game had in effect on that screen, and the result is compared with the
screen of the old port, pixel by pixel.

## The palettes of the game

The palette timeline of the play run of the executor (the log of the
port, the 237 dumps of the palette, the tool
`tools/graphics/analyze_palette_timeline.py`):

```
the publications of the palette                          237
the distinct palettes                                    231
the base palettes (the ends of the fade-ins)               6
  pub 0   (the black plateau of the start)   sha256 ef115a0e0c15cdc4...
  pub 23  sha256 f3bc1a8cb9f4f4c0b...
  pub 65  sha256 55e5738396d861f7a...
  pub 149 sha256 22683e550463f0eb7...
  pub 218 sha256 e920433d3724182e...
  pub 236 sha256 dfa7e995fdce00a8c...
the local maxima of the brightness              23, 65, 149, 218
```

The base palettes are the ends of the fade-ins: the fade of the game
multiplies every entry of the palette of the screen by one factor
(`Screen::fadePalette`, screen.cpp:855-937, `fadePalStep`,
screen.cpp:915-940), so the palette at the end of a fade-in is the palette
as it is loaded from the source.

The palette of the title screen is `STARTUP.PAK/TITLE.CPS` itself: expanded
as the port expands it (`(v * 0xFF) / 0x3F`, screen.cpp:985) it is byte
for byte the dump `pub 65` of the run, and it differs from the other five
base palettes in 347 to 735 of the 768 bytes.  The other five are
different colour schemes, not variants of the brightness.

The palette that was in effect on the screen of each scene of the run (the
colours of the screenshot are covered by the palette, and by no other):

```
the title screen   116 distinct colours   covered by pub 65 only
the chargen screen 105 distinct colours   covered by pub 149 only
the keep screen    113 distinct colours   covered by pub 235 and pub 236
```

`pub 235` and `pub 236` differ in 160 of the 768 bytes (54 entries, the
difference of every one of them 8 or 29).  The frames of the pack that are
visible on the keep screen use none of those 54 entries, so both palettes
give the same pixels for them; the keep scene is baked under `pub 235` and
the number is stated for both.

## The frames that were re-baked

The frames that are visible on a screen of the port are found by
`tools/graphics/locate_on_shot.py`: it renders every frame of every member
of the pack under the palette of the screen and looks for the frames whose
pixels are on the screenshot.  The shape is read with the reader of the
port (`tools/graphics/shp_renderer.py`), the animation with the reader of
the port (`tools/graphics/wsa_all_frames_extract.py`); the animation that
carries a palette of its own is drawn with it (wsamovie.cpp:78 and :403).

```
the scene          the frames   the pixels compared   the differences
chargen (pub 149)        7              6188                   0
keep (pub 235)          17              6896                   0
the third scene
  (pub 215)             21              9714                   0
  (pub 236)              8              4012                   0
the total               53             26810                   0
```

The maximum of the differences over the 53 frames is 0 and the sum is 0:
every frame that was re-baked is identical to the pixels of the old port,
pixel for pixel, over the whole figure.

The four screens that were measured are four different scenes of the run of
the port:

* `chargen` — the scene of the creation of the character, the palette of the
  screen is `pub 149` (the end of the fade-in of the scene);
* `keep` — the level KEEP, the palette of the screen is `pub 235`;
* the third scene — the level KEEP of a later run of the port, captured
  under its own fresh dumps of the palette: the palette in effect at the
  frame of the screenshot is `pub 215` (the fade into the level was still
  running at that frame: `pub 215` is 54244 of brightness, the base
  `pub 218` is 78129);
* `sw2_30000` — the same level of the same run, the screenshot of the
  iteration 30000, the palette of the screen is `pub 236` (100230 of
  brightness, the brightest of the run).

The palette of the screen has to be the one that is really in effect on
that frame, and not the base of the scene: the same 21 frames of the third
scene, baked under the base `pub 218` instead of `pub 215`, differ from
the screen of the old port in 3604 of their 9714 pixels (the maximum over
the 21 frames is 317, on the frame `GAMESHP.SHP frame 77`; 20 of the 21
frames differ).  The 94 differing pixels of the frame
`ITEMICN.SHP frame 43` are the pixels of the figure that the fade has
already darkened.

The members of the pack that were found:

```
chargen   CAVE1.SHP, FACE01.SHP, FACE05.SHP, FACE08.SHP, FACE09.SHP
keep      CAVE1.SHP, COMPASSE.WSA, COMPASSF.WSA, COMPASSG.WSA,
          GAMESHP.SHP, ITEMICN.SHP
the third CAVE1.SHP, COMPASSE.WSA, COMPASSF.WSA, COMPASSG.WSA,
          FACE05.SHP, GAMESHP.SHP, ITEMICN.SHP
sw2_30000 COMPASSE.WSA, COMPASSF.WSA, COMPASSG.WSA, GAMESHP.SHP, ITEMICN.SHP
```

The per-frame numbers are in `docs/port/rebake/manifest.tsv`:

| the column | what it holds |
|---|---|
| `pak`, `member`, `frame` | the member of the PAK and the frame of the member |
| `png` | the path of the PNG that was written |
| `width`, `height` | the size of the frame |
| `sha256_png` | the sha256 of the PNG file |
| `palette_key` | the key of the palette the frame was baked under |
| `sha256_palette` | the sha256 of the 768 bytes of that palette |
| `scene` | the scene the frame was found on |
| `x`, `y` | the place of the figure on the screen |
| `opaque_pixels` | the pixels of the figure (the index 0 is transparent) |
| `diff_pixels` | the pixels that differ from the screen of the old port |
| `tool` | the tool that wrote the row |

The PNG that was written is a PNG of the color type 6 (RGBA8): the RGB is
the colour of the palette that the index of the pixel names, the A is the
mask of the figure (the index 0 is transparent, every other index is
opaque).  All 24 files were checked: the sha256 of the file is the
`sha256_png` of the manifest, the colour type is 6, the depth is 8, and the
A carries only 0 and 255.

## The title screen drops out

The title screen gives 0 matches, and that is not a difference and not a
failure of the method: the title screen is drawn from `TITLE.CPS`, a static
picture of 320x200, and the pack holds the SHP and the WSA only (3492 and
4480 frames).  There is no member of the pack on the title screen, so there
is nothing to compare there.  The title screen is the one screen whose
palette the pack already carries (`STARTUP.PAK/TITLE.CPS` = `pub 65`).

## The third scene

The run of the executor reached the level KEEP at the end.  The frames of
the pack that are visible there are the members of the inventory and of the
status bar of the level, and they were measured twice, under two different
palettes of the same level:

* the third scene under `pub 215` — the screen of a run of the port that was
  captured with its own fresh dumps of the palette (`--dump-palette`), at a
  frame where the fade into the level was still running: 21 frames, 9714
  pixels, 0 differences;
* `sw2_30000` under `pub 236` — the screenshot of the iteration 30000 of the
  run of the executor: 8 frames, 4012 pixels, 0 differences.

The two screens together with the two first ones give 53 frames of the pack
that were re-baked, over four screens, with 0 differences in every one of
them.

## What this proves and what it does not

It proves that the figures of the pack can be baked under the palette of
the scene they are drawn in, and that the result is then identical to the
pixels of the old port.  It does not prove that every one of the 7972
frames of the pack is visible on some screen: the pack is the content of
the whole game and the run of the executor is one path through it.
