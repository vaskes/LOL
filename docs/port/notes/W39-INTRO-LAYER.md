# W39-INTRO-LAYER: the layer of the language is in the pack of the PNGs

*Target.*  The animations of the prologue and of the choice of the hero are
on the screen.  The report of the operator: only the first frame of them is
shown (the big one), the changes of it are not drawn - the sparkles of the
logo of Westwood do not twinkle, the rider does not gallop to the castle.
Inside the game the WSA are played.

*Criterion.*  The frames of the members of the prologue are in the pack of
the PNGs, the runtime serves them out of the pack (the census of the pack,
`PACKCENSUS`, counts them as "drawn out of the pack"), and the screen of
the prologue changes while the animation is played.

## What the wave found

The members of the layer of the language (the containers of `DATA/ENG` of
the disc) were not in the pack of the PNGs at all.

The pack is built from the index of the containers of the game, and the
indexer was given the tree of the extraction (`extracted/data/eng`) as the
layer of the language.  The tree of the extraction holds the members of
every container as files of their own (`tools/extract.py`): every container
there is a *directory*, not a container of bytes, so `build_index()` found
nothing at all (0 containers, 0 members) and the layer of the language was
invisible to the census of the draws and to the pack of the colours.

So the census did not know the members of the layer: they were the "unknown
members" of the census, they got no key of a palette, and the pack held no
frame of them.  The runtime serves a member of the pack only
(`WSAMovie_v2::open`), and the pack had no frame of the members of the
prologue: the animations were not drawn at all.  What was on the screen was
the picture of the background of the scene (the logo of Virgin, the logo of
Westwood, the landscape of the sunrise) and nothing else - the first frame
of the animation, the big one, and no change of it.

The containers of the disc are in the tree of the port
(`game/_iso/DATA/ENG`), and the index of the graphics reads the layer of
the language from there already (`--layer-dir`).

## The fix

  * the pack of the colours and the census of the draws read the layer of
    the language out of the containers of the disc (`game/_iso/DATA/ENG`);
  * the census of the draws keeps the copy of the corpus of a member that
    is in both layers: the engine reads the member of the corpus (the
    archive of the layer of the language is consulted after it), and the
    pack of the PNGs holds that copy of the member.

The runtime is not touched: the pack serves a member that the engine reads
out of the container of the layer of the language
(`Screen::packServesMember`), and the name of the container is the name
the engine gives it ("ENG/INTRO1.PAK").

## The measure

  * the census of the draws: 386 members (before: 331); the members of the
    prologue are among them - WESTWOOD.WSA 18 frames, SUNRISE.WSA 136,
    BRIDGE.WSA 93, CHARGEN.WSA 19, CLOSEUP.WSA 19, MESNGR.WSA 75,
    PIGGY.WSA 227, RICH1.WSA 19, RICH3.WSA 41, SCOWL.WSA 39, TENT.WSA 90;
  * the pack of the PNGs: 9874 rows of the manifest (before: 8058), the
    frames of the prologue are in it;
  * the run of the game (the tree of the operator): the prologue is played
    with its colours (the logo of Westwood is blue with an orange outline,
    the landscape of the sunrise is green under a purple sky, the title of
    the game is gold), the rider of the sunrise rides to the castle, the
    messenger and the close-up of Scotia are drawn.

Co-Authored-By: Mavis <mavis-agent@llmhost2.local>
