# The rollback of the waves of the palettes

**What the operator saw (9 December 2026).**  The tree that was published
went wrong: the picture of the prologue lost its colour, the guard of
Gladstone became a black mask, and the run of the game showed a black
field.  The operator named the two points of the rollback: the first commit
of the kit in the repository of GitHub (the work was published there) and
the commit of the requirement of the full refusal of the palettes (the
regression of the work went on after that point).

**The point of the rollback.**  `3f4eb1e` ("the colour of the text follows
the copy of the game", 7 December) — the last commit before the wave of the
palettes.  The first commit (`6082341`) is not the point: the work of the
days between the two commits was good work, and the rollback keeps it.

**What is measured at the point of the rollback.**

* the pack of the PNGs is baked with the old scheme again: the palette of
  the scene is the one the census of the draws measured, and the census of
  the pack adds the keys of the screens of the acceptance;
* the prologue is in the colours of the original: the logo of Westwood is
  blue with an orange outline, the sun that rises is violet and green, and
  the title of the game ("LANDS of LORE") is gold;
* against the oracle (ScummVM 2026.1.0, the same copy of the game) the
  pictures of the prologue differ by 0.03 to 4.29 of 255 per channel, and
  the pixels that differ by more than 30 are 60 to 46 982 of the 480 000
  of the screen;
* the field of the game is drawn (there is no black field), and the guard
  of Gladstone is a figure of many colours (50 colours, the mean of the
  pixels is (86.8, 60.5, 48.2)), not a black mask.

**The build of a clean clone.**  A clean clone of the kit could not make a
runnable tree: the pack is baked with the census of the draws, and the
census is made by a run of the game, and the run needs the tree of the
game, the scripts of the game in Lua and the tables of the engine.  The
script `tools/build_from_iso.sh` does the whole build now:

    tools/build_from_iso.sh . /path/to/the/files/of/the/CD

Two things are not a part of the kit and the player gives them: the copy
of the game and the source of ScummVM 2026.4.0 (the tables of the decoder
of the text of the game are read out of its engine).

**The work of the waves is not lost.**  The branch `w38` and the tag
`w38-regression` of the kit hold the waves W34 to W38 (`6c6f90e`).

**The trees.**

* the kit: `main` is the point of the rollback and the build of this note;
* the tree of the laboratory: the commit `2c70e91b` ("the tree of the port
  is back to the state before the wave of the palettes"), the same code as
  the kit (`git diff 3f4eb1e -- lolcore tools` is empty), the pack and the
  engine rebuilt.
