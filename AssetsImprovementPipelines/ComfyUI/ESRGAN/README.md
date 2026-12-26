# The pipeline of the ESRGAN of the pixel art

> **STATUS: DEPRECATED — the results are unacceptable.**
> This pipeline is kept for the record only; the production pipeline is
> SeedVR2 (see `../SeedVR2/README.md` and `../README.md`).

The direct pass of the models of the pixel art over the pack of the PNGs.
It is the answer to the analysis of the operator (the note of the wave
W42.33): the diffusion upscalers lean on the prior knowledge of the
"normal" pictures and paint the details, and at 56x95 (the most common size
of the sprites of the pack: 2048 pictures of 56x95 and 1664 of 56x96) the
prior rewrites the sense of the picture.  The class of the tasks of the pixel
art is a GAN-SR, trained on the pixel art: the one pass models do not
generate the sense, they restore the edges and the gradients, so the form
and the sense of the sprite stay.

## The workflows

| the workflow | the model | the groups | the node of the upscale |
| --- | --- | --- | --- |
| `esrgan_pp4.json` | **4x PixelPerfectV4** (Mutin Choler) | CPS, WSA | `UpscaleImageWithAlphaModel` (the node of the tree) |
| `esrgan_pocketmonsters.json` | **4x PocketMonsters-Alpha** (Joey) | SHP | `UpscaleImageWithAlphaModel` (the node of the tree) |
| `esrgan_pocketmonsters_api.json` | **4x PocketMonsters-Alpha** (Joey) | SHP | `UpscaleImageWithAlphaModel` (the node of the tree), the alpha is glued back by the standard node of ComfyUI (`JoinImageWithAlpha`) |

**4x PixelPerfectV4** is the sprite standard (the model of the HD
restatement of the sprites of Golden Axe).  It takes three channels.

**4x PocketMonsters-Alpha** is the model with the alpha in the box: the
first layer of it takes four channels, so the RGBA goes through in one pass.

The third workflow is the one of the operator (the note of the wave W42.39): it
takes the standard node of ComfyUI and glues the alpha back to the RGB.  The
picture comes the same one: 40 files of the group SHP compared, 0 differing
pixels, the maximum of the difference of a channel is 0.

## The nodes of the tree

The node of ComfyUI ("Upscale Image (using Model)") loses the alpha: it
separates the alpha of the picture, gives the RGB to the model, and it makes
the alpha bigger with the bilinear filter.  The transparent parts of the
picture come black.  The pack of the game has the alpha in 1330 of the 6294
frames of the WSA (21 %) and in 10750 of the 11768 members of the SHP (91 %),
so the node of ComfyUI is not to be used over the pack.

The package of the tree has the two nodes that serve it:

* **Load Image (RGBA)** (`LoadImageRGBA`) -- the node of ComfyUI gives the
  picture without the alpha, this one reads the file as it is;
* **Upscale Image (using Model, with the alpha)**
  (`UpscaleImageWithAlphaModel`) -- it gives the whole picture to the model
  when the model takes four channels, and it keeps the alpha with the
  nearest neighbour when the model takes three.  It does the tiling itself:
  the helper of ComfyUI (`comfy.utils.tiled_scale`) builds the picture of
  the result with three channels and cannot carry the alpha.

The package lies on the host of the kit:
`/opt/comfyui/custom_nodes/lol_esrgan_alpha` (the folder is mounted into
the container of ComfyUI as `/app/ComfyUI/custom_nodes`).  The copy of it
lies in the tree of the pipeline, with the script of the install:

    bash AssetsImprovementPipelines/ComfyUI/ESRGAN/install_nodes.sh

## The alpha of the result

The alpha of the pack is binary: 0 or 255, without a middle value in the
whole pack (the measurement over the 18198 pictures).  The measurement of
the result of the two ways:

| the way | the alpha that differs from the nearest | the pixels with a half alpha |
| --- | --- | --- |
| the model with three channels, the alpha by the nearest neighbour | 0 of the 138240 | 0 |
| the model with the alpha in the box (RGBA in one pass) | 7118 of the 77280 | 7077 (9.2 %) |
| the same way over the group SHP (1384 files, 52382528 pixels) | 3677018 (7.02 %) | 3507428 (6.70 %) |

The model with the alpha in the box gives the smooth edges and the halos
(the pixels with a half alpha).  The pixel art of the game has no halos: it
has the pixels.  The choice between the two ways for the group SHP is the
decision of the operator.

## The models

They lie in the folder of the models of the server:
`/opt/comfyui/models/upscale_models` on the host of the kit (the folder is
mounted into the container of ComfyUI as
`/app/ComfyUI/models/upscale_models`).

| the model | the file | the size | the license |
| --- | --- | --- | --- |
| 4x PixelPerfectV4 | `4x-PixelPerfectV4.pth` | 67 MB | WTFPL |
| 4x PocketMonsters-Alpha | `4x-PocketMonsters-Alpha.pth` | 67 MB | CC BY-NC-SA 4.0 |

The downloader of the OpenModelDB (the package `openmodeldb` of PyPI):

    openmodeldb download '4x-PixelPerfectV4' --dest /opt/comfyui/models/upscale_models/
    openmodeldb download '4x-PocketMonsters-Alpha' --dest /opt/comfyui/models/upscale_models/

The second model is hosted by Google Drive, and the downloader gets the
page of the notice instead of the file; the file of the mirror of
HuggingFace is the same (the sha256 of it is the one of the OpenModelDB:
`5298d6ab606ec36a54acb220eb47c846f15609bc478ffbe2652897fe93a38ebf`).

## The run

    cd /home/vaskes/loltest/LOL
    python3 -u AssetsImprovementPipelines/ComfyUI/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/CPS \
        --model=4x-PixelPerfectV4.pth \
        --workflow=AssetsImprovementPipelines/ComfyUI/ESRGAN/esrgan_pp4.json \
        --output=AssetsImproved/CPS \
        --server=http://127.0.0.1:8188 --skip_existing

    python3 -u AssetsImprovementPipelines/ComfyUI/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/WSA \
        --model=4x-PixelPerfectV4.pth \
        --workflow=AssetsImprovementPipelines/ComfyUI/ESRGAN/esrgan_pp4.json \
        --output=AssetsImproved/WSA \
        --server=http://127.0.0.1:8188 --skip_existing

    python3 -u AssetsImprovementPipelines/ComfyUI/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/SHP \
        --model=4x-PocketMonsters-Alpha.pth \
        --workflow=AssetsImprovementPipelines/ComfyUI/ESRGAN/esrgan_pocketmonsters.json \
        --output=AssetsImproved/SHP \
        --server=http://127.0.0.1:8188 --skip_existing

The result of the pass is not a part of the pack that the game reads: the
pack of the game is `game/graphics/png` and the gate
`tools/graphics/check_pack_manifest.py` wants it byte for byte against the
accepted reference.  The sets of the upscales are the variants of the
viewer and the material of the new renderer.
