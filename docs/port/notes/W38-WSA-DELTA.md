# W38 - the delta of a frame of a WSA

## The fact

A frame of a WSA movie does not hold a picture: it holds a delta - the
difference between the picture of the frame and the picture that was under
the frame.  The original game lays that delta over the page as an XOR.
ScummVM 2026.1.0 does the same (Screen::decodeFrameDelta with noXor=false;
WSAMovie::processFrame always XORs the delta onto the destination).

## The proof (the logo of the prologue)

The logo is the member SUNRISE.WSA of intro2.pak (308x128, drawn at x=0
y=72, 136 frames, flags=0x1, the palette of the member is COLPAL.PAL).

- the delta of the first frame, written as it is over an empty buffer,
  gives the right shape of the letters and noise of the colours;
- the same delta, XORed over the landscape of SUNRISE.CPS, gives the gold
  letters and the red signature of the original game;
- the distance to the reference of ScummVM (the frame s049) over the pixels
  of the logo: 13.8 per channel with the XOR, 69.2 without.

## Why the change of the engine broke the game

Writing the delta of every movie that is drawn into the page as an XOR
(commit 1da25e7) broke the true colour branch: the figures are drawn out
of the pack of the PNGs, and the pack holds the delta alone, while the
page changed under the XOR.  The page and the true colour buffer went
apart and the scene of the game came out black.  The change was reverted
(commit ba857c3).

## The way out

The engine is not to be touched.  The pack is to be baked with the
underlay: the picture of a WSA that is drawn into the page is baked as
(the delta XOR the picture that was under it), and the underlay is the CPS
of the same name in the same pak.  The pack then holds the picture of the
frame itself, and the true colour branch is right without any change of
the engine.  The same bake fixes the black mask of the guard of Gladstone
(GUARD.WSA over PLAYFLD.CPS).

## The state

- the kit: HEAD ba857c3 (the change of the engine is reverted), pushed.
- the stand: rebuilt, the game plays, the scene is not black any more.
- the intro is still broken by the palette: the pictures of the WSA of the
  pack are the deltas without the underlay (the purple and green patches
  on the landscape of the prologue).