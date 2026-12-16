# SeedVR2 — the upscale of the graphics of the port

> **STATUS: PRODUCTION READY — quality acceptable.**
> The pass of the WSA is finished and the pass of the SHP is next.
> The production run is the factor 4 (`--upscale_factor=4`,
> output `game/graphics/png_x4`).
>
> **The exact production models** (the workflow `seedvr2_upscale.json`):
> the DiT **`seedvr2_7b_fp16.safetensors`** (7B, fp16) and the VAE
> **`ema_vae_fp16.safetensors`** (fp16); the settings: `--resolution_mode=exact`,
> `--alpha=original`, `--palette=none`, `seed=42`, `color_correction=lab`,
> `blocks_to_swap=36`, `attention_mode=sdpa`, the VAE is tiled 1024/128,
> `cuda:0`.  The other models on the kit (3B, int8, GGUF, sharp) give
> different results and are not the production ones.
>
> The factor 2 of SeedVR2 is unstable and gives a bad blurry or unusable
> result.  Some classes of SHP (glyphs, UI elements) are upscaled by hand
> with the nearest neighbour to prevent tearing.

## What this is

**SeedVR2** is a diffusion model of **ByteDance Seed** (the SeedVR family,
2025) that restores and upscales a picture.  It does not interpolate the
pixels of the small picture and blow them up: it **regenerates** the details
that are missing in it, so the result is a picture of a higher resolution
that is sharp and not a blur.

It comes as a node pack for [ComfyUI](https://github.com/Comfy-Org/ComfyUI),
and the workflow of this folder drives it over the API of the server.

In this project the pipeline is **optional**.  The port plays the pack of the
PNGs as it is (`game/graphics/png`, 18 198 pictures of the wave W42.18).  The
upscale makes a **second tree** of the pack (`game/graphics/png_x4`) with the
pictures bigger, so that the port can be played in a window that is bigger.
The pack of the tree that is in place is never touched, and no picture of the
upscale is committed to this repository.

The files of the folder:

| the file | what it is |
|---|---|
| `upscale_gfx.py` | the wrapper: it talks to the server of ComfyUI over its API and makes every picture of a folder bigger |
| `seedvr2_upscale.json` | the workflow of the upscale (the format of the API of ComfyUI) |
| `requirements.txt` | what the wrapper needs (the library of the pictures) |
| `requirements-comfyui-nodes.txt` | what the pack of the nodes needs (it belongs to the tree of ComfyUI, not to the wrapper) |

## What the pipeline needs

### The server of the models: ComfyUI

| the thing | the value |
|---|---|
| the server | ComfyUI 0.48.0 (the version that is tested; the pack of the nodes asks for the latest one) |
| the licence of the core | GPL-3.0 (the file `LICENSE` of the tree of ComfyUI) |
| the API | `http://127.0.0.1:8188` (the default of the wrapper) |
| the start that is tested | `python3 main.py --extra-model-paths-config /app/ComfyUI/user/extra_model_paths.yaml --listen 0.0.0.0 --port 8188 --lowvram --reserve-vram 0.5 --enable-triton-backend --enable-manager --use-sage-attention` |

The flags of the start are the flags of the memory (`--lowvram` and
`--reserve-vram 0.5` hold the memory of the models of the other pipelines of
the box) and the flags of the attention (`--use-sage-attention` and
`--enable-triton-backend` make the transformers of the box faster).

### The nodes

The nodes of the workflow come from two places:

| the node | the class | the pack it is from | the licence |
|---|---|---|---|
| SeedVR2 Video Upscaler | `SeedVR2VideoUpscaler` | numz/ComfyUI-SeedVR2_VideoUpscaler | Apache-2.0 |
| SeedVR2 (Down)Load DiT Model | `SeedVR2LoadDiTModel` | the same | Apache-2.0 |
| SeedVR2 (Down)Load VAE Model | `SeedVR2LoadVAEModel` | the same | Apache-2.0 |
| SeedVR2 Torch Compile Settings | `SeedVR2TorchCompileSettings` | the same | Apache-2.0 |
| Load Image | `LoadImage` | the core of ComfyUI | GPL-3.0 |
| Save Image | `SaveImage` | the core of ComfyUI | GPL-3.0 |
| Join Image With Alpha | `JoinImageWithAlpha` | the core of ComfyUI | GPL-3.0 |

The pack is installed into the `custom_nodes/` of the tree of ComfyUI.  On
the kit of the work it is `/opt/comfyui/custom_nodes/seedvr2_videoupscaler`
(the commit `f736211`, the tag 2.5.24).

**The pack is not maintained any more.**  Its last release is 2.5.24
(December 2025) and its README says that ComfyUI supports SeedVR2 natively
since v0.28.0.  The core of 0.48.0 does have the auxiliary nodes of SeedVR2
(`comfy_extras/nodes_seedvr.py`: the pre-processing, the post-processing, the
conditioning, the splitting of the latents in time), but the loaders of the
models and the upscaler itself still come from the pack.  **The workflow of
this folder is written for the pack**; the nodes of it are found by their
class name, so a workflow of the native nodes would be a file of its own.

The block `_meta` of the nodes of the workflow is the receipt of the file that
the operator gave (it names the pack as `ainvfx/ComfyUI-SeedVR2_VideoUpscaler`
and the commit `690cc393`): the pack is the work of NumZ and AInVFX together,
and it is installed under the repo of NumZ, so the commit of the block and the
commit of the installed pack are not the same thing.  The wrapper does not
read the block: it finds the nodes of the workflow by their class name, so
the workflow of the operator works with the pack as it is installed.

### The models (the weights)

The upscaler is made of two models:

* the **DiT** (the diffusion transformer, 3 or 7 billions of the parameters) —
  it is the model that does the work;
* the **VAE** — it encodes the picture into the latents and decodes them back.

The models of this workflow (the ones that are on the kit of the work):

| the model | the file | the size | what it is |
|---|---|---|---|
| the DiT 7B (fp16) | `seedvr2_7b_fp16.safetensors` | 16 480 583 960 B (15.35 GiB) | the model of the workflow of this folder (the fattest of the kit) |
| the DiT 7B (fp16, the name of the ema) | `seedvr2_ema_7b_fp16.safetensors` | 16 479 334 424 B (15.35 GiB) | the same weights, see the note below |
| the DiT 7B sharp (fp16) | `seedvr2_ema_7b_sharp_fp16.safetensors` | 16 479 334 424 B (15.35 GiB) | the same, trained to keep the edges sharp |
| the DiT 3B (fp16) | `seedvr2_ema_3b_fp16.safetensors` | 6 783 018 808 B (6.32 GiB) | the lighter and the faster model |
| the DiT 3B (int8) | `seedvr2_3b_int8_convrot.safetensors` | 3 458 259 704 B (3.22 GiB) | the quantized model for the little memory |
| the DiT 7B (GGUF Q8_0) | `seedvr2_ema_7b-Q8_0.gguf` | 8 835 170 080 B (8.23 GiB) | the quantized model of the pack |
| the DiT 3B (GGUF Q8_0) | `seedvr2_ema_3b-Q8_0.gguf` | 3 660 613 984 B (3.41 GiB) | the quantized model of the pack |
| the VAE | `ema_vae_fp16.safetensors` | 501 324 814 B (478 MiB) | the encoder and the decoder of the latents |

(The `ema` in the name is the exponential moving average of the weights, the
standard release of the model.)

**The fattest file is not another model.**  The file
`seedvr2_7b_fp16.safetensors` (16 480 583 960 B) is bigger than the ema one by
1 249 536 B, and the reason is two extra tensors inside the checkpoint:
`positive_conditioning` ([58, 5120], BF16, 593 920 B) and
`negative_conditioning` ([64, 5120], BF16, 655 360 B) — the embeddings of the
text, which the pack ships apart as the files `pos_emb.pt` and `neg_emb.pt`.
All the **1128** weight tensors of the two files were compared byte by byte
(the whole 16 GB, 20 seconds): **they are the same, 0 different**.  The
result of the upscale is the same too: the pictures of the two models have the
same md5.  The name of the model in the workflow is the fat one, because the
operator asked for it, but the choice of the file changes nothing in the
picture.

Where the models live:

* the pack looks for them in `models/SEEDVR2/` of the tree of ComfyUI (on the
  kit: `/opt/comfyui/models/SEEDVR2/`);
* the native nodes of the core look for them in `models/diffusion_models/` and
  in `models/vae/` (on the kit: `/opt/comfyui/models/diffusion_models/` and
  `/opt/comfyui/models/vae/`).

Where the models come from:

* <https://huggingface.co/Comfy-Org/SeedVR2> — the official models (the
  folder `diffusion_models/` and the folder `vae/`);
* <https://huggingface.co/numz/SeedVR2_comfyUI> — the same models in the
  layout of the pack (`models/SEEDVR2/`);
* <https://huggingface.co/cmeka/SeedVR2-GGUF> — the GGUF models.

The models are **not** in this repository: they are big and they are
downloaded.

### The hardware

The pack writes the memory of the model down like this:

| the memory of the video card | the model and the settings |
|---|---|
| 8 GB and less | the GGUF Q4_K_M model, with the swapping of the blocks (`blocks_to_swap`) and the tiling of the VAE |
| 12–16 GB | the FP8 model, with the swapping of the blocks or the tiling of the VAE |
| 24 GB and more | the FP16 model, without the tricks of the memory (the best quality and the best speed) |

The configuration that is tested: **16 GB** (the NVIDIA GeForce RTX 5080 of
the kit, the device `cuda:0` of the server), the DiT 7B in fp16 with
`blocks_to_swap=36` (the blocks of the transformer are swapped to the CPU),
the VAE with the tiling of the encode and the decode (the tile is 1024 with
the overlap of 128), the server in `--lowvram` with `--reserve-vram 0.5`.

The kit of the work has two cards: an RTX 5080 (16 GB) and an RTX 5090
(32 GB), the driver 620.73.04, the PyTorch 2.15.0+cu132, the Python 3.14.4.

### The software

| the thing | the version |
|---|---|
| ComfyUI | 0.48.0 (the tested one; the pack asks for the latest) |
| Python | 3.12+ (the tested one is 3.14.4) |
| PyTorch | 2.0+ (the tested one is 2.15.0+cu132) |
| the wrapper | Python 3.8+ and Pillow (the standard library does the HTTP) |
| the pack of the nodes | the list is in `requirements-comfyui-nodes.txt` (`diffusers>=0.33.1`, `peft>=0.17.0`, `omegaconf>=2.3.0`, `rotary_embedding_torch>=0.5.3`, `einops`, `safetensors`, `numpy`, `tqdm`, `psutil`, `opencv-python`, `gguf`, `matplotlib`) |

The attention of the transformer is `sdpa` in the workflow of this folder
(the PyTorch SDPA), because it needs nothing that is not in the box; the pack
knows also Flash Attention 2 and 3 and SageAttention 2 and 3 (they are
faster, they need an extra library and a card that supports them).

### The licences

| what | the licence | the note |
|---|---|---|
| the wrapper `upscale_gfx.py` and this README | **GPL-3.0** | the licence of this repository, our own code |
| the core of ComfyUI (the nodes LoadImage, SaveImage, JoinImageWithAlpha) | **GPL-3.0** | it is installed apart, it is not in this repository |
| the pack numz/ComfyUI-SeedVR2_VideoUpscaler | **Apache-2.0** | it is installed apart, it is not in this repository |
| the models of SeedVR2 (ByteDance Seed) | **Apache-2.0** | the model card of <https://huggingface.co/Comfy-Org/SeedVR2> and the README of the project: "SeedVR and SeedVR2 are licensed under the Apache 2.0" |

Two notes about the licences of the weights: the headers of the
`.safetensors` on the kit carry **no** licence field (there is no
`__metadata__` in them), so the licence of the models comes from the model
card and not from the file; and the pack of the nodes changed its licence from
MIT to Apache-2.0 in the release 2.5.8, to be the same as the licence of the
project of ByteDance Seed.

The licence of the game itself is not here: this repository holds no file of
the original game, and the pipeline of the upscale works over the PNGs that
the pipeline of the port has made.

## The workflow of this folder

`seedvr2_upscale.json` is the workflow in the format of the API of ComfyUI
(the format that the wrapper sends to the server).  The nodes of it:

| the node | the id | what it does |
|---|---|---|
| `SeedVR2VideoUpscaler` | 10 | the upscale itself: it takes the picture (the image of the node 17), the model of the node 14 and the VAE of the node 13, and gives the picture back |
| `SeedVR2LoadVAEModel` | 13 | loads `ema_vae_fp16.safetensors` on `cuda:0`, with the tiling of the encode and the decode |
| `SeedVR2LoadDiTModel` | 14 | loads `seedvr2_7b_fp16.safetensors` on `cuda:0`, with `blocks_to_swap=36` and the attention `sdpa` |
| `SaveImage` | 15 | writes the result (the prefix of the name is set by the wrapper) |
| `LoadImage` | 16 | reads the picture of the input of the server |
| `JoinImageWithAlpha` | 17 | joins the picture with its alpha before the upscale (the alpha is the channel of the picture that is not a colour) |

The fields of the node of the upscale that the wrapper changes:

* `resolution` — the resolution of the **short side** of the output.  The
  node keeps the proportion of the picture (the server says: *Target
  resolution for the shortest edge … Even values required*, the range is
  16…16384);
* `max_resolution` — the limit of **any** side: if any side is bigger than
  the limit after the resolution is applied, **both** sides are scaled down
  proportionally (the default is 0, that is no limit);
* `seed` — the seed of the noise (the wrapper leaves the seed of the
  workflow alone unless it is given);
* `color_correction` — `lab` (the transfer of the colour in the space of
  LAB, so that the colours of the picture stay the colours of the original).

## The rule of the size (measured)

The rule of the operator: the picture grows by the factor in every
direction.  The width of the picture times the factor is the width of the
result, and the height of the picture times the factor is the height of the
result: the scene of 320×200 is 640×400 with the factor 2, and the monster
of 56×96 is 112×192.

The node of the upscaler does not take the width.  Its field `resolution`
is the **short side** of the result (the node keeps the proportion of the
picture), and its field `max_resolution` is the **limit of every side**: if
any side is bigger than the limit after the resolution is applied, the node
scales **both** sides down proportionally (that is the wording of the
tooltip of the node itself).  So the wrapper asks for the short side times
the factor and sets the limit to the long side times the factor.

| the mode | the rule | the scene (320×200) | the monster (56×96) |
|---|---|---|---|
| `exact` (the default) | the short side × the factor is the resolution, the long side × the factor is the limit | 640×400 ✓ exactly ×2 | 112×192 ✓ exactly ×2 |
| `x` | the width × the factor is the resolution **and** the limit (the picture is fitted into a box of that width) | 640×400 ✓ exactly ×2 | 64×112 ✗ squeezed by the limit |

**The mode `x` is a trap.**  For a picture that is taller than it is wide
(the monsters of the game are such pictures) the limit of the width is
smaller than the long side of the result, so the node renders the picture at
the resolution (112×192 for the monster, with all the detail that the model
has made) and then scales it down to 64×112: the work is done and thrown
away, and the result is a small and soft picture instead of a big and sharp
one.  The wrapper says when the limit squeezes the picture.

## The alpha

The workflow joins the picture with its alpha before the upscale, and the node
gives the alpha back (the number of the channels of the output is the number
of the channels of the input).  But **the alpha of the model is not the alpha
of the picture**: the model makes transparent pixels of its own (a picture that
was opaque in the whole came back with the alpha from 0 to 255 instead of 255,
with holes in it).

So the wrapper puts the alpha of the **original** back into the result: the
alpha of the original is scaled up (LANCZOS) and put in the place of the alpha
of the model.  The measured: the monster of 56×96 had 3 119 transparent pixels
before the upscale and 4 719 after it, and the scene of 320×200 had 0 before
and 0 after it (the scene has no alpha at all, and the mode `original` leaves
the picture alone when there is no alpha).

The modes of the alpha of the wrapper:

| the mode | what it does |
|---|---|
| `original` (the default) | the alpha of the original is scaled up and put back into the result |
| `model` | the alpha that the model gave is kept (the holes of the model stay) |
| `none` | the picture is left without an alpha |

## The wrapper

    python3 AssetsImprovementPipelines/SeedVR2/upscale_gfx.py --path=game/graphics/png \
        --upscale_factor=4 --output=game/graphics/png_x4

The options:

| the option | what it does |
|---|---|
| `--path` | the folder of the pictures (every PNG of it, in the order of the names) |
| `--upscale_factor` | the factor of the upscale (the default is 2) |
| `--output` | the folder of the output (the default: the path with the suffix `_x2`) |
| `--server` | the server of ComfyUI (the default is `http://127.0.0.1:8188`) |
| `--workflow` | the workflow of the upscale (the default: the file of this folder) |
| `--resolution_mode` | `exact` (the default): the factor in every direction; `x`: the width × the factor is the resolution and the limit (the tall pictures are squeezed by it) |
| `--alpha` | `original` (the default), `model` or `none` |
| `--palette` | `none` (the default) or `original`: the result is put back into the colours of the original picture (the sprites of the game are 16 colours) |
| `--pre_scale` | the factor of the **math** scale of the picture before the model sees it (1: no scale) |
| `--pre_resample` | the filter of the math scale: `bilinear` (the default, the lerp), `bicubic`, `lanczos`, `nearest` |
| `--seed` | the seed of the noise (the default: the seed of the workflow) |
| `--limit` | the number of the pictures (0: all of them) |
| `--timeout` | the seconds of one picture (the default is 1800) |
| `--skip_existing` | the pictures that are in the output are not made again |
| `--dry_run` | the plan is printed and nothing goes to the server |

The wrapper talks to the server over the API of it: the upload of the picture
(`/upload/image`), the queue of the workflow (`/prompt`), the history of the
prompt (`/history/<id>`) and the download of the result (`/view`).  The
workflow of the template is **not** changed: the nodes of the copy of it are
the ones that are changed, so the file of the workflow stays as it is.

## The palette of the original

The sprites of the game are 16 colours (the VGA palette of 1994), and the
model makes thousands of them: the orc of 56x96 has 16 colours before the
upscale and 6679 after it.  The option `--palette=original` puts the result
back into the colours of the original picture (the nearest colour of the
palette, without dithering, the alpha of the picture is not touched), so the
art of the game stays the art of the game even after the model has worked on
it.

The measured on the orc (the drift is the mean distance of the pixels of the
picture to the nearest colour of the palette of the original, at the size of
the frame):

| the variant | the colours | the drift | the pixels far from the palette |
|---|---|---|---|
| the original 56x96 | 16 | 0.00 | 0 of 5376 |
| the nearest x2 (no model) | 16 | 0.00 | 0 of 5376 |
| the model x2 | 6679 | 9.93 | 1829 of 5376 |
| the model x2 + the palette of the original | 16 | **0.00** | **0 of 5376** |

## What was measured

The live run on the kit of the work (the server of ComfyUI 0.48.0, the RTX
5080): two pictures (the first frame of the monster `ORC.SHP` and the first
frame of the scene of `BLINK.WSA`), **12–14 seconds for the two pictures**,
0 errors, 0 problems.

| the picture | before | after (the default, the mode `exact`) | after (the mode `x`) |
|---|---|---|---|
| the monster `ORC.SHP` | 56×96 | 112×192 | 64×112 (squeezed by the limit) |
| the scene `BLINK.WSA` | 320×200 | 640×400 | 640×400 |

### The math scale before the model (the experiment with the orc)

The idea of the operator: the sprites of the game are very small (the orc is
56x96), and the model works better with a picture that is not too small, so
the picture is scaled by the math (the lerp) **before** the model sees it.
The wrapper does it with the option `--pre_scale`.

The measured on the orc (the first frame of `ORC.SHP`, the server of ComfyUI
0.48.0, the DiT 7B in fp16, one picture per run):

| the variant | the size | the sharpness at one display size (112x192) | the time |
|---|---|---|---|
| the original | 56x96 | 9.1 | — |
| the math only (the lerp x2), without the model | 112x192 | 6.1 | — |
| the model straight x2 (the pipeline as it was) | 112x192 | **15.1** | 10 s |
| the math x2, then the model x1 (the same size) | 112x192 | 10.1 | 8 s |
| the math x2 (the lerp), then the model x2 | 224x384 | 12.1 | 6 s |
| the math x2 (the lanczos), then the model x2 | 224x384 | 13.5 | 6 s |
| the math x2 (the lerp), then the model x2, the **sharp** model | 224x384 | 12.1 | 27 s |
| the math x4 (the lanczos), then the model x2 | 448x768 | 10.0 | 12 s |
| the **sharp** model, straight x2 | 112x192 | 14.4 | 14 s |
| the **sharp** model, lanczos x2, then the model x2 | 224x384 | 12.9 | 6 s |

(The sharpness is the mean of the laplacian of the luma of the sprite: the
higher, the harder the edges.  Every picture is measured at the same
display size of 112x192, so the numbers can be compared with each other.)

What it says: the math alone is the worst thing of all (the lerp makes the
sprite soft, 6.1), and the model straight on the small picture gives the
hardest edges at the size of 112x192 (15.1).  The math before the model
gives the **biggest** picture (224x384, four times the original) and the
finest detail in it, and the lanczos is a little better than the lerp
(13.5 against 12.1).  The `sharp` model of ByteDance Seed is not better
here (12.1) and it is three times slower.

And the bigger the math scale is, the softer the result of the model is: the
math x4 (the lanczos) and then the model x2 gives the biggest picture of all
(448x768, eight times the original, 12 s) but the softest one (10.0 at the
display size of 112x192).  The model invents the hard edges when the picture
it gets is small and pixelated, and it follows the smoothness of the
interpolation when the picture it gets is big and smooth: the more the
sprite is smoothed before the model, the less the model has to add.

The `sharp` model of ByteDance Seed is the other name of the same game: its
weights are really other ones (6 of the 6 sampled tensors differ from the
plain 7B) and its picture is really another one (the md5 of the picture is
not the same, the mean difference is 5 of 255), but it is **softer**, not
sharper: 14.4 against 15.1 on the straight x2, and 12.9 against 13.5 on the
lanczos x2 and the model x2.  The eye sees it too: the sword and the folds
of the hood are rounded.  So the `sharp` model is not the way out for the
sprites of the game.

**The state of the production pass.**  The pipeline is production ready and
the quality is acceptable.  The pass of the WSA is finished and the pass of
the SHP is next; the production run is the factor 4.  Some classes of SHP
(glyphs, UI elements) will be upscaled by hand with the nearest neighbour to
prevent tearing.  The factor 2 of SeedVR2 is unstable and gives a bad blurry
or unusable result.

## The limits and the open questions

* The pack of the nodes is not maintained any more (the last release is
  2.5.24, December 2025).  The workflow of this folder needs it; the native
  nodes of the core need a workflow of their own.
* The alpha of the model is not the alpha of the picture, and the wrapper
  works around it with the alpha of the original.  The mode `model` gives the
  alpha of the model (with its holes) for the pictures that must have it.
* The mode `x` squeezes the pictures that are taller than they are wide —
  the monsters of the game are such pictures: the node renders them at the
  resolution and then scales them down to the limit of the width, so the
  detail is thrown away.  The default is the mode `exact`, which grows every
  picture by the factor in every direction.
* The quality of the upscale is the verdict of the operator: the picture of
  the 1994 art is the picture of the game, and a neural network makes it
  another picture.  The verdict for the factor 4 is given: production ready,
  quality acceptable (the WSA pass is finished, the SHP pass is next); the
  factor 2 is unstable and unacceptable.  The gate of the work does not
  measure the quality of the upscale, it measures the port.
