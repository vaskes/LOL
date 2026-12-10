# W42 - the census of the scenes of the game

## 0. The question of the operator

The operator looked at the files of the pack on the disk and found that many
of the movies of the pack are not RGBA, that their colours are broken (like
an inverted negative) and that the picture of a movie of a scene is a crop.
The wave W42.1 (the note W42-PALETTE-CARRIER.md) answered the format and
the crop with the data of the game and fixed the criterion of the palettes.
This note is the second part of the wave: the census of the scenes of the
game, the table of the palette of every scene, and the rebake of the pack
under it.

## 1. What the census of the draws measured, and why it is not enough

The census of the draws (docs/port/census) measures the palette of the
screen at the moment of every draw of a member of the pack.  It is the
truth, but it has two limits:

* it has seen the intro and the level 1 only: 21 members of 386 were drawn,
  the 365 others keep the fallback key of the census (pub568);
* a member that the census has seen drawn **during a fade** is measured
  under the palette of the fade, and the palette of a fade is a black
  screen.  The palettes pub716, pub547 and pub307 of the census are 768
  black bytes: they are the palettes of the level 1 (KEEP.SHP, GUARD.SHP,
  ITEMICN.SHP, SITEFLAG.WSA and the others), measured at the first frame of
  the fade of the level.

A picture baked under a black palette is black on the disk, and the game is
right on the screen: the carrier keeps the index of the pixel, and the
screen is composed with the palette of the scene.

So the measurement alone can neither fill the pack nor be trusted as the
palette of a scene.

## 2. The scenes of the game, out of the data of the game

The scene of a member is the place where it is drawn, and the palette of the
scene is the palette of the screen there.  The game names its own scenes:

* **a cutscene is its background.**  The script loads a bitmap (a CPS) and
  plays the movies over it.  The data of the port holds the palette of
  every background of the game (port/data/graphics-index.json: the palette
  of the screen at the moment the background was drawn): 135 backgrounds,
  93 distinct palettes.  The scene of ACCEPT.WSA is PEDESTAL.CPS, and the
  palette of PEDESTAL.CPS is the palette of the scene of the game.

* **a level is its graphics.**  The script of the level (LEVELn.INI) names
  them (CAVE1, FOREST1, YVEL1, TOWER1, ...) and the palette of the level is
  in the .VCN of the graphics: the fourth table of the file, 384 bytes
  after the table of the shifts and the table of the colours (the runtime:
  LoLEngine::loadLevelGraphics, lolcore/game/engine/scene_lol.cpp:476).  A
  level that names a .PAL file (ALTPAL1.PAL, ALTPAL2.PAL, CAV_PLT3.PAL)
  uses that palette instead.

* **a member that carries a palette of its own** (a movie with the flag of
  the palette in its header) keeps it: the runtime loads that palette into
  the palette of the screen when the movie is played (wsamovie.cpp), and
  the colours of the member do not depend on the scene.

## 3. The tool

`tools/graphics/scene_census.py` (new) reads the listings of the scripts
(the disassembler `tools/script_disasm.py`), the data of the cinematics
(port/data/tim.json), the data of the port (the graphics index and the maps
of the levels) and the manifest of the pack, and writes:

* `scenes.tsv`: the scenes of the game and the members of the pack that
  belong to them;
* `palette-keys.tsv`: the key of the palette of every member of the pack;
* `palettes/`: the palette of every scene (768 bytes, the form of the
  host).

The tool of the pack (`tools/graphics/build_pack_colours.py`) now takes
the palettes of the scenes beside the dumps of the census: the name of the
file of a palette is the key of the palette, and the dumps of the host keep
their name (pal.NNN, the key pubNNN).

## 4. The result

    the scenes: 150 keys of the palettes
    the members of the pack: 521
      the palette of their own: 76
      the scene of the script: 336
      the census measured: 1
      the fallback of the census: 105

The rule of the order of the keys: the palette of their own, then the scene
of the member, then the measurement of the census (when it is not the
palette of a fade), then the fallback of the census.

## 5. The rebake

The pack is baked again with the keys of the scenes.  The game does not
change: the carrier of a picture keeps the index of the pixel of 1994, and
the screen is composed with the palette of the scene, so the picture on the
screen is the same as before.  The files on the disk change: the colours of
a picture are the colours of the scene of the game, and the movies of the
gameplay scenes (the 281 that the census never saw) look like the game
instead of a negative.

## 6. The gates

* the criterion of the palettes of the pack (tools/graphics/
  check_pack_palettes.py) is green on the whole pack;
* the gate of the corpus of the movies (tools/graphics/check_wsa_page.py
  --pack) is green;
* the gate of the cinematics (tools/graphics/check_cinematic_members.py) is
  green;
* the gate of the finale (docs/port/acceptance/accept_finale.sh) is green;
* the criterion of the wave W24 (tools/check_no_original.sh
  --without-original) is green;
* the two paths of the runtime (the pack of the PNGs and the files of 1994)
  show the same picture at the same moment of the game.

## 7. The limits

* the members that no scene names (the shapes of the interface and the
  effects of GENERAL.PAK, the movies of the cinematics of the history) keep
  the fallback of the census (pub568): they are drawn in the windows of the
  interface, and the palette of a window is not the palette of a scene of
  the game;
* the palette of a scene of a sequence (the .PAL of a sequence: BWPAL,
  COLPAL, TENTPAL, BLUEPAL, DRACPAL, MONSTERS) is not derived yet: the
  sequence engine loads it, and the listings of the sequences are not
  disassembled;
* a member that is drawn in two scenes keeps one carrier: the carrier of a
  member is the palette of the first scene of the member.
