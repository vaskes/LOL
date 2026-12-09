# W40-CLEAN-BUILD: the clean clone builds the port with the animations and the sound

*Target.*  The report of the operator: the script of the build does not
extract the sound of the game, the changes are not in the git, and the tree of
the port cannot be built from a fresh clone - the whole process of the
testing is in question.

*Criterion.*  A fresh clone and one command give a tree of the port that is
playable and that has the animations of the prologue and of the choice of the
hero: the pack of the PNGs holds the frames of the members of the layer of the
language, the sound of the game is rendered out of the files of the disc, and
the census of the pack is clean.

## What the wave found

Two things.

1. The pack of the PNGs was built with the tree of the extraction as the layer
   of the language (`extracted/data/eng`), where every container is a
   *directory* of the members: the indexer found no container in it, so the
   members of the layer were not in the pack, and the runtime serves a member
   of the pack only.  The step 8 of `tools/build_from_iso.sh` was still given
   the old path, although the step 7 (the census of the draws) was already
   fixed.  So a clean clone built the pack of 8058 rows and the animations of
   the prologue were missing: the tree of the operator was the only tree that
   had them, because its pack was built by hand.

2. The script of the build of the operator kept the tree of the sound out of
   the way (it was moved back into the fresh clone) and skipped the step of
   the sound when the tree was there.  The sound of the game was never built
   again, and the script of the build was not a part of the repository: a
   cloner had no build of the sound at all.

## The fix

  * the step 8 of the script reads the layer of the language out of the
    containers of the disc (`game/_iso/DATA/ENG`), the same way as the
    step 7;
  * the sound of the game is a step of the build (`tools/build_audio.sh`, the
    step 9): the tree of the sound is made from scratch out of the files of
    the disc, and the manifest of the assets is written again after it (the
    step 10).  The renderers are given by the player (`AUDIO_TOOLS`,
    `SF2_BANK`, `MT32_ROMS`, `MT32_TOOL`), the same way the copy of the
    game and the source of ScummVM are;
  * the tree of the sound is built aside (`game/audio.build`) and it takes
    the place of the old one when it is whole: a build that fails does not
    leave the tree of the player without its voice;
  * the script of the operator is a thin wrapper now: the clone is new, the
    build is from scratch, nothing of the old tree is kept.

## The measure

The clean build (the stand of the laboratory, the tree `/root/w41/LOL`, the
clone of `c63764f`):

| | |
|---|---|
| the pack of the PNGs | 9874 rows of the manifest (before: 8058) |
| the members of the prologue in the pack | 15 (WESTWOOD 18 frames, SUNRISE 136, CHARGEN 19, CLOSEUP 19, MESNGR 75, SCOWL 39) |
| the census of the draws | 386 members (before: 331) |
| the sound of the game | 5763 WAV files, 5476 rows of the index, 1.9 GB |
| the manifest of the assets | 19 assets and 3 trees, every digest is the one of the manifest: ok |
| the census of the pack (the headless run of the scenario) | `PACKCENSUS: drawn out of the pack 1284`, the refusals of the runtime: 0 |

The screens out of the clean tree: the prologue is played (WESTWOOD 106,
SUNRISE 446, BRIDGE 94, MESNGR 68, SCOWL 63, RICH1 28, RICH3 95 draws out of
the pack of the PNGs) and the screen of the choice of the hero is played
(CHARGEN.WSA 48 draws); the capture of the screen of the choice of the hero:
318 distinct pictures of 480 frames.

The geometry of the window for the acceptance: the frame of 320x200 is
stretched into the window of 800x600 (X by 2.5, Y by 3), so the click of the
game (170,147) is the click of the window (425,441).

Co-Authored-By: Mavis <mavis-agent@llmhost2.local>
