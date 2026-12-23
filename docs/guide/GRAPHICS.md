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

The graphics of the port can be made bigger with a neural network (the
upscale of SeedVR2 in ComfyUI), so that the port is played in a higher
resolution.  The tool talks to the server of ComfyUI over its API and makes
every picture of a folder bigger:

    python3 AssetsImprovementPipelines/SeedVR2/upscale_gfx.py --path=game/graphics/png \
        --upscale_factor=4 --output=AssetsImproved

We upscale by the factor 4 in one pass, not by the factor 2.  The production
output lives in the Gitea directory `AssetsImproved` at the root of the port
(through Git LFS), not in the local build tree `game/graphics/png_x4`.  The
factor 2 of SeedVR2 is unstable and gives a bad blurry or unusable result;
the factor 4 is the production pass of the port (see the status in
`AssetsImprovementPipelines/README.md`).  The exact production models are
the DiT `seedvr2_7b_fp16.safetensors` and the VAE `ema_vae_fp16.safetensors`
(fp16; workflow `seedvr2_upscale.json`).

The rule of the size: the picture grows by the factor in every direction, so
a picture upscaled with the factor 4 grows four times: 320 -> 1280.  The
node of the upscaler does not take the width: the field `resolution` is the
**short side** of the result (the node keeps the proportion of the picture)
and the field `max_resolution` is the limit of every side (if a side is
bigger than the limit, both sides are scaled down proportionally), so the
wrapper asks for the short side times the factor and sets the limit to the
long side times the factor.  A picture that is taller than it is wide (a
monster of 56x96) grows to 112x192 and is not cut by the limit.  The mode
`--resolution_mode=x` is the other rule (the width times the factor is the
resolution and the limit): it fits the picture into a box of that width, so
the monsters are squeezed by the limit (the node renders 112x192 and scales
it down to 64x112, and the detail is thrown away).

The alpha of the picture is kept: the workflow joins the picture with its
alpha before the upscaler, and the tool puts the alpha of the original
(scaled up) back into the result, because the alpha of the model is not
the alpha of the picture (the model makes transparent pixels of its own).

The neural pipelines of the port live in a folder of their own,
`AssetsImprovementPipelines/`, one folder per pipeline (the upscale of
SeedVR2 is in `AssetsImprovementPipelines/SeedVR2/`).  The README of the
folder holds the whole receipt of the pipeline: what the technology is,
which models and which nodes the configuration of the server needs, which
licences they have, what the hardware is and what was measured on it.  The
workflow of the upscale is in the tree:
`AssetsImprovementPipelines/SeedVR2/seedvr2_upscale.json`.  The server is
ComfyUI (the default is `http://127.0.0.1:8188`).

---

See also: [Asset pipeline](ASSETS.md) · [Running the port](RUNNING.md)
