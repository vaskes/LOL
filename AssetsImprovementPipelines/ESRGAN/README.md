# The pipeline of the ESRGAN of the pixel art

The direct pass of the models of the pixel art over the pack of the PNGs.
It is the answer to the analysis of the operator (the note of the wave
W42.33): the diffusion upscalers lean on the prior knowledge of the
"normal" pictures and paint the details, and at 56x96 (the most common size
of the sprites of the pack) the prior rewrites the sense of the picture.
The class of the tasks of the pixel art is a GAN-SR, trained on the pixel
art: the one pass models do not generate the sense, they restore the edges
and the gradients, so the form and the sense of the sprite stay.

## The two workflows

| the workflow | the model | the groups | the node of the upscale |
| --- | --- | --- | --- |
| `esrgan_pp4.json` | **4x PixelPerfectV4** (Mutin Choler) | CPS, WSA | `ImageUpscaleWithModel` (the node of ComfyUI) |
| `esrgan_pocketmonsters.json` | **4x PocketMonsters-Alpha** (Joey) | SHP | `UpscaleImageWithAlphaModel` (the node of the tree) |

**4x PixelPerfectV4** is the sprite standard (the model of the HD
restatement of the sprites of Golden Axe).  It takes three channels, so the
node of ComfyUI serves it: the alpha of the picture is not given to the
model, and ComfyUI makes it bigger with the bilinear filter.

**4x PocketMonsters-Alpha** is the model with the alpha in the box: the
first layer of it takes four channels, so the RGBA goes through in one pass.
The node of ComfyUI refuses it (it separates the alpha and gives the RGB to
the model), and the package of the tree of the kit has the two nodes that
serve it:

* **Load Image (RGBA)** (`LoadImageRGBA`) -- the node of ComfyUI gives the
  picture without the alpha, this one reads the file as it is;
* **Upscale Image (using Model, RGBA in one pass)**
  (`UpscaleImageWithAlphaModel`) -- it gives the whole picture to the model
  and it does the tiling itself: the helper of ComfyUI
  (`comfy.utils.tiled_scale`) builds the picture of the result with three
  channels and cannot carry the alpha.

The package lies on the host of the kit:
`/opt/comfyui/custom_nodes/lol_esrgan_alpha` (the folder is mounted into
the container of ComfyUI as `/app/ComfyUI/custom_nodes`).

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
    python3 -u AssetsImprovementPipelines/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/CPS \
        --model=4x-PixelPerfectV4.pth \
        --workflow=AssetsImprovementPipelines/ESRGAN/esrgan_pp4.json \
        --output=game/graphics/gan_x4/CPS \
        --server=http://127.0.0.1:8188 --skip_existing

    python3 -u AssetsImprovementPipelines/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/WSA \
        --model=4x-PixelPerfectV4.pth \
        --workflow=AssetsImprovementPipelines/ESRGAN/esrgan_pp4.json \
        --output=game/graphics/gan_x4/WSA \
        --server=http://127.0.0.1:8188 --skip_existing

    python3 -u AssetsImprovementPipelines/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/SHP \
        --model=4x-PocketMonsters-Alpha.pth \
        --workflow=AssetsImprovementPipelines/ESRGAN/esrgan_pocketmonsters.json \
        --output=game/graphics/gan_x4/SHP \
        --server=http://127.0.0.1:8188 --skip_existing

The result of the pass is not a part of the pack that the game reads: the
pack of the game is `game/graphics/png` and the gate
`tools/graphics/check_pack_manifest.py` wants it byte for byte against the
accepted reference.  The sets of the upscales are the variants of the
viewer and the material of the new renderer.
