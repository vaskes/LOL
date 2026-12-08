# W35 — the keys of the palette of the pack and the redraw of the figures

## The three sets of the pictures of a member

The pack holds **one picture of a member for every key of the palette
under which the member was drawn**.  The three sets of the pictures of
`GUARD.SHP` are not three drawings of the guard: they are the same
drawing in three palettes.

| the set of the pictures | the key of the palette | what it is |
| --- | --- | --- |
| `frame_XXX.png` (the root) | the empty key | the **fallback**: the picture of the member with the palette of the game (`BACKGRND.CPS`).  The runtime serves it when the pack holds no picture under the key that is in force.  Its colours are the colours of the fallback, not the colours of the scene. |
| `boot/` | `boot` | the black palette of the start of the game: the **silhouette** of the figure.  The game draws the figures of a scene before it publishes the palette of the scene, and the palette of the screen is the black one until then. |
| `KEEP_own_PLAYFLD.CPS/` | `KEEP\|own:PLAYFLD.CPS` | the palette of the scene of the keep: the colours the figures have **in the scene**. |

The key of a picture is the name of the source of the lower half of the
palette of the screen and the name of the source of the upper half of it:
`lower|upper`.  The sources are the file of the palette of the level of
the scene (`KEEP`), a member that carries a palette of its own
(`own:GUARD.WSA`) or the black palette of the start of the game
(`boot`).  The port holds no palette: the name of the palette is the
name of the picture.

## The defect: the pack held no picture under the keys the game publishes

The runtime publishes the palette of the screen and **draws the figures of
the screen again** with it (the redraw, `Screen::redrawFigures`).  The
draw of the redraw was not traced, so the census of the draws saw only
the palette that was in force when a figure was drawn the first time.

The census is the input of the pack of the colours: the pack holds a
picture of a member for every key the census has seen for it.  The
figures of the game were therefore served with the **fallback** of the
pack as soon as the game published a palette:

* the scene of the keep publishes three palettes (`KEEP\|own:PLAYFLD.CPS`,
  `cleared\|own:PLAYFLD.CPS` and `own:GUARD.WSA\|own:PLAYFLD.CPS`) and the
  pack held no picture of the door, of the guard and of the towers of the
  keep under the last two: they were served with the fallback, whose
  colours are the colours of `BACKGRND.CPS`;
* the door uses the slots 118..127 of the palette, and the fallback of the
  door is magenta in them (the slots that `BACKGRND.CPS` does not use).
  The key colour of 1994 is transparent in the pictures of the pack (the
  wave W34), so the fallback of the door was a **transparent** picture:
  the door of the keep was invisible;
* the guard uses the slots 55..60, so its fallback was magenta in them
  too: the guard had the colours of the fallback.

The census of the run of the keep has 673 draws and 61 pairs of a member
and a key (the old one had 569 draws and 45 pairs).

## The fix of the pack

* the draw of the redraw is traced (`Screen::drawPackFigureGeometry`),
  so the census of the draws sees the palettes that the game publishes
  while the figures are on the screen;
* the census of the draws gives the keys of the palettes of the scenes as
  well (`tools/graphics/census_keys.py` writes
  `docs/port/census/2026-12-07/scene-keys.tsv`): the key of the scene,
  the key of the clear of the window of the scene and the keys of the
  members that take the palette of the screen.  Every member of a scene
  is on the screen while the scene is, and it is drawn again with every
  one of those palettes, so the pack holds a picture of it for each of
  them (`tools/graphics/build_pack_keys.py --scene-keys-from`);
* the census of the draws of the run of the keep is made again
  (`docs/port/census/2026-12-07/palette-keys.tsv`) and the pack is
  baked with it.

The pack of the keep: 521 members, 328 variants, 14323 pictures, 16956
rows of the manifest, 0 errors.  The census of the run of the keep finds
no draw of the scene of the keep that the pack cannot serve: the door,
the guard and the towers of the keep are drawn with the palette of the
scene and with the palette of the guard.

## The black screen of the prologue: the copy of a page

The prologue is the screen of the choice of the hero: the portraits are
loaded on the page 2, the background on the page 4, the animation of the
charge on the page 2, and the pages are composed into the page 0
(`COPY: src 2 dst 0`) **before** the game publishes the palette of the
screen.  The copy carries the colours of the palette that was in force
at the copy (the black one), and the true colour path repaints the
composed page with the pictures of the pack when the palette is
published.  The repaint needs two things for every pixel of the screen:
the figure that wrote it and the place of the pixel in the picture of the
figure.

The copy of a page copied the colours, the mask of the figures and the
figures, but it did not make the map of the places of the pixels when
the page held no figure of the pack of its own — and the page that holds
the composition of the scene holds none.  The map was empty, the
repaint of the screen returned without doing anything, and the
composition kept the colours of the black palette of the start of the
game: the portrait of the virgin, the title of the game and the screen of
the choice of the hero were black.

The copy makes the map now (`Screen::copyTrueColour`), and the screens
that the game composes out of other pages are in colour.

The magenta of the palette is not the reason: `CHARGEN.WSA`,
`CHAR.CPS` and `FACE05.SHP` use no slot that `BACKGRND.CPS` leaves
empty (the slots 51..63 and 118..127), so they have no magenta pixel at
all.  The door (`KEEPDOOR.SHP`) and the guard (`GUARD.SHP`) do use
them, and their fallback is magenta — that is the magenta that the wave
W34 made transparent.

## The recipe of the census

    LOL_CENSUS=1 build100/bin/lolcore --path=. --lang=en \
        --input=docs/port/playthrough/level1_click.txt \
        --dump-progress=census-journal.txt \
        --trace-input > census.log 2>&1

    python3 tools/graphics/census_keys.py census.log \
        docs/port/census/2026-12-07/palette-keys.tsv \
        --scenes tools/graphics/scene_map.tsv

The run of the census uses the pack (no `--no-pack`): the figures of the
screen are drawn again when the game publishes a palette, and the census
must see that draw.

## The acceptance of the wave

The run of the census of the keep (9000 frames, the true colour path):

* the census of the draws finds 673 draws, and the pack serves every one
  of them: no draw of the scene of the keep falls back on the fallback of
  the pack;
* the door of the keep has a picture under the three palettes of the
  scene (`KEEP|own:PLAYFLD.CPS`, `cleared|own:PLAYFLD.CPS` and
  `own:GUARD.WSA|own:PLAYFLD.CPS`), and the guard and the towers of the
  keep have them too;
* the screen of the choice of the hero is in colour (107 colours, the
  portraits and the wall of the keep), and the title of the game is in
  colour (115 colours);
* the scene of the keep is in colour (116 colours), the door is on the
  screen (the dark opening at the top of the keep), and the guard is in
  his colours (122 colours).
