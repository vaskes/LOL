# W36: the cinematics of the intro and the key of the scene

## What the operator saw

* the intro and the prologue are black screens, without the animation of
  the WSA;
* in the Keep of the Baron the figures of the pack are black masks;
* the guard is coloured on the first frame before the dialogue and black
  after it.

## The cinematics are black: the copy of the page loses the figures

The cinematics of the intro and of the prologue are drawn into the page 8
(`TIMInterpreter::_drawPage2`) and shown by the copy of that page into the
page of the screen (`Screen_v2::checkedPageUpdate`).  The copy took the
page of the indices of 8 bits with it, and the figures of the pack that
the page 8 holds (the frames of the movies) were lost on the way: the
screen was composed of the indices of the page and of the table of the
colours of the primitives, and the palette of the screen was the black
one (`boot`).  The cinematics were black.

The fix: the copy of the page takes the figures of the pack with it
(`Screen::copyTrueColourFigures`).  The pixels that the two pages hold
alike are left alone, and the pixels that the source page holds no
figure of the pack in take the figure of the destination page away.

The measure: the logo of Virgin, the logo of Westwood and the sunrise of
the prologue are on the screen of the run of the port now, and the
figures of the pack are on the screen of the cinematics (the census of
the pack counts them).

## The figures of the scene are black masks

The picture of a member of the pack is baked with the palette that was in
force when the member was drawn, and the key of that palette is the name
of the picture in the pack.  The key of the screen is published at the
start of a fade, and the figures are drawn again with it.

The fade to the black inside a scene (`Screen::fadeToBlack`) publishes
the key of the black palette (`boot`), and the figures of the scene are
drawn again as the pictures of the black palette: the black masks.  The
screen came back from the black with the key of the black palette, too:
the key that was loaded and not published yet was empty, so the fade
published the key that was in force, and that was the black one.

The fix: the key of the scene is kept when the screen fades to the black
(`Screen::_paletteKeyScene`), and it comes back with the screen when the
screen comes back from the black.

The key of the scene is the key that was in force when the game faded
the screen to the black, and the pack holds a picture of every figure
under it: the census of the draws of the wave W35 has them.

## The census of the draws

The census of the draws is not changed by this wave: the keys of the
fades of the run of the level are the same.  The pack is not rebuilt.

## The acceptance

* the logo of Virgin (the first fade of the run) is on the screen: it
  was black;
* the logo of Westwood Studios and the sunrise of the prologue are on
  the screen of the interactive run: they were black;
* the key of the scene comes back after the fade to the black inside the
  scene (the automap of the level): the figures of the scene are drawn
  again with the pictures of the palette of the scene.
