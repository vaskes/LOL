# Graphics: animations and upscaling

[Back to README](../../README.md)

## The scenes and the composites of the animations

The pack holds three kinds of pictures of a movie, and the rule is the rule
of the wave W42.6:

* a movie the scripts of the game play **over a background**: the pack
  holds the composite of the scene (see below);
* a movie the scripts play **without a background**: the pack holds the
  frames of the movie in the size of the movie;
* a movie that is drawn into the page of the indices (the flag 0x10 of the
  script): the pack holds the **deltas** of the frames, the way the game of
  1994 draws them (the runtime XORs them over the page).

A picture of the game (a CPS) is in the pack in its **real size**, not in
the size of the page of the screen.

The composite of a scene is the picture of the background of the scene with
the frames of the movie over it, the way of 1994.  The composite is in the
pack of the PNGs: `game/graphics/png/WSA/<MEMBER>@<BACKGROUND>@<x>x<y>`.
The frame of the composite is the real size of the picture of the
background, and the runtime draws the part of it that the movie covers.

The table of the scenes is made from the listings of the scripts of the
game: it tells, for every movie that is played, the background of the scene
it is played over and the place of it on the screen.

    bash tools/kyra/run_port.sh scenes

The video of a movie is baked from the frames, with the delay of the game
and the sound of the movie:

    bash tools/kyra/bake_animation.sh ACCEPT.WSA

## The upscale of the graphics (optional)

The graphics of the port can be made bigger with a neural network: the
upscale of SeedVR2 in ComfyUI (the production pass is the factor 4).  The
tool talks to the server of ComfyUI over its API and makes every picture of
a folder bigger:

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_gfx.py --path=game/graphics/png \
        --upscale_factor=4 --output=AssetsImproved

The output lives in the `AssetsImproved` tree at the root of the port (through
Git LFS), not in the local build tree `game/graphics/png_x4`.  What the
pipeline is, which models and nodes the configuration of the server needs,
which licences they have and the rules of the size and of the alpha — in
[AssetsImprovementPipelines/README.md](../../AssetsImprovementPipelines/README.md)
and [ComfyUI/SeedVR2/README.md](../../AssetsImprovementPipelines/ComfyUI/SeedVR2/README.md);
the status of the pipelines is in the first of the two.  The server is
ComfyUI (the default is `http://127.0.0.1:8188`).

The same upscale can be run without ComfyUI and without Python through the
**cortiq** runtime (one executable for Windows and Linux, the containers of
the production weights packed by us:
<https://huggingface.co/vaskes103/SeedVR2-cortiq>): the commands, the flags
and the measured numbers are in
[Cortiq/README.md](../../AssetsImprovementPipelines/Cortiq/README.md).

---

Next: [Gates and continuous checks](GATES.md)

See also: [Asset pipeline](ASSETS.md) · [Running the port](RUNNING.md)
