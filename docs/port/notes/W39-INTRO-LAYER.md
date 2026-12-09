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

## The acceptance of the screen of the choice of the hero

The run of the acceptance is the run of the clock of the wall (the real time)
in the tree of the operator, with the window of 800x600 and the capture of the
screen (`ffmpeg -f x11grab`).

**The geometry of the window.**  The frame of the game is 320x200 and the
window is 800x600: the host stretches the frame into the window (X by 2.5, Y
by 3, `X11Window::present`), and the events of the mouse are scaled back by
the same ratio (`lol_x11_linux.cpp`).  So the click of the game (170,147) is
the click of the window (425,441).

| the step | the click of the game | the click of the window |
|---|---|---|
| the title of the game (the menu is on the screen with it) | (170,147) | (425,441) |
| the choice of the hero (Conrad is the fourth preview) | (287,142) | (717,426) |
| the info of the hero (the left button accepts) | (100,187) | (250,561) |

The draws of the run (the log of the run of the acceptance, the real time):

| the member | the draws out of the pack of the PNGs |
|---|---|
| CHARGEN.WSA | 183 |
| FACE05.SHP | 56 |
| WESTWOOD.WSA | 106 |
| SUNRISE.WSA | 446 |
| SCOWL.WSA | 63 |
| MESNGR.WSA | 68 |
| RICH3.WSA | 95 |
| BRIDGE.WSA | 94 |

The screen of the choice of the hero is the screen of King Richard on his
throne (the animation `CHARGEN.WSA`) with the four portraits of the heroes
(Ak'shel, Michael, Kieran, Conrad) and their traits; the screen of the info of
the hero is the face of the hero (`FACE05.SHP`) that talks with the voice of the
level.  Both are played.

The capture of the screen of the choice of the hero (14 s, 30 fps, 800x600):
333 distinct pictures of 420 frames, 78 pairs of the neighbour frames without a
change (the steps of the animation), the movement of the pixels is in the box
x=240..753, y=94..433 (the game x=96..301, y=31..144) - the figure of the king
and the portraits below him.  The capture of the screen of the info of the
hero (12 s): 170 distinct pictures of 360 frames.

The census of the pack of the run of the operator (the headless run of the
scenario of the census, `docs/port/playthrough/census.txt`, reaches the screen
of the choice of the hero too: 165 draws of `CHARGEN.WSA`):
`PACKCENSUS: drawn out of the pack 1284`, and not one refusal of the runtime
(the lines like "the pack holds another copy of the member") - 0.
