# W26 — THE CORPUS OF THE GATE IS IN THE TREE

**The decision of the operator (the questionnaire of the wave W24, item 4).**
The gate of the corpus of 18.11 was red (chargen: 1170 different pixels,
base25000: 559), and the numbers had not moved since the wave W12.  The
corpus is taken again on the current build, and it comes into the tree: the
gate does not depend on a path that is outside the repository any more.

## WHAT WAS WRONG

The corpus of the wave was taken on 18.11 from a build of another wave, and
it lived outside the repository:

    /opt/hermes/sandbox/docker/default/workspace/w7b/run

That path is a working directory of another project: it holds two gigabytes
of logs and dumps, it is not in the repository, and nobody could take the
corpus again.  The corpus was red, and it was red for a reason that had
nothing to do with the port: the corpus and the build were of different
waves.

The measurement of the wave W24 said the same thing from the other side:
the corpus is the same for the new path and for the path of 1994
(chargen: 1170 different pixels on both, base25000: 559 on both).  A
difference that both paths have is a difference of the corpus itself.

## WHAT THE WAVE DOES

**The corpus is in the tree.**  `docs/port/acceptance/corpus/` holds the
three screens of the moments that the gate names, and the gate reads them
from there (`CORPUS=${CORPUS:-$TREE/docs/port/acceptance/corpus}`).

**The corpus is taken from the new path** (the pack of the PNGs): it is the
screen of the port itself, and anyone with the tree can take it again.  The
oracle of the gate is the path of 1994 (the gate runs both paths and
compares them), and the corpus is the reference of the build.

**The tool that takes it** is `tools/make_corpus.sh`:

    bash tools/make_corpus.sh build101 /opt/lol

It runs the three moments of the corpus (the iterations 15000, 25100 and
25500) and writes the screens of the port.

**The moments of the corpus are the moments of the gate.**  They are the
iterations of the scenes `chargen`, `base25000` and `keep`, and they were
measured again in the wave W25 (the tempo of the game moved with the mixer,
see `docs/port/notes/W25-MIXER-VIRTUAL-CLOCK.md`).

## THE CORPUS OF THE CURRENT BUILD

| the file | the moment | the bytes | the sha256 |
|---|---|---|---|
| `chargen.bmp` | the iteration 15000 (the choice of the hero) | 192054 | `a9bf91b9753b11d796e1168069684486968aa9e2b67b2b245360e0a1c1cbe8fc` |
| `base25000.bmp` | the iteration 25100 (the dialogue of the level) | 192054 | `204433e39fcdd160df13ec5927f6fb7de7c296677b9576fde981f93bcc1d8f75` |
| `keep.bmp` | the iteration 25500 (the dialogue of the level) | 192054 | `74ca1b50a88052ed430e6ff05d671e68004048fe8164c110cf5e624b79bd36e4` |

## THE GATE

The gate of the wave (the new path against the path of 1994, the seven
scenes and the corpus):

    scene       iter     frames pixels diff      control   the fade
    title       200      77     64000  0         27327     outside
    chargen   15000     1325   64000  0         31710     outside
    heroinfo  18500     2648   64000  0         33141     outside
    base25000 25100     8744   64000  0         27240     outside
    fade      24780     8628   64000  62726     62569     in the fade 6
    keep      25500     8761   64000  0         27270     outside
    tail      26000     8770   64000  0         26282     outside

    === the corpus of 18.11
      chargen     the corpus chargen.bmp: 0 different pixels (the same bytes)
      base25000   the corpus base25000.bmp: 0 different pixels (the same bytes)
      keep        the corpus keep.bmp: 0 different pixels (the same bytes)

    the scenes      : 7
    the pixels      : 448000
    the differences : 62726
    the control     : 235539 differing pixels
    the corpus      : 3 checked, 0 without an oracle
    PROBLEMS: 0
    ALL PASSED

The corpus is checked at three moments, and every one of them has an oracle
(the screen of the corpus): a check that has no subject is red, not green.

## THE FILES

| the file | what is in it |
|---|---|
| `docs/port/acceptance/corpus/chargen.bmp` | the screen of the moment (the choice of the hero) |
| `docs/port/acceptance/corpus/base25000.bmp` | the screen of the moment (the dialogue of the level) |
| `docs/port/acceptance/corpus/keep.bmp` | the screen of the moment (the dialogue of the level) |
| `tools/make_corpus.sh` | the tool that takes the corpus from the build of the tree |
| `docs/port/acceptance/accept_wave.sh` | the corpus is read from the tree |
