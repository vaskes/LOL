# SeedVR2 — the upscale of the graphics of the port

> **STATUS: PRODUCTION READY — quality acceptable.**
> The passes of the CPS, the WSA and the SHP are finished (the production run
> is the factor 4, `--upscale_factor=4`, output `AssetsImproved` at the root of
> the port), and the whole pass is made by the driver `x4_pipeline.py` (the
> blocks CPS, WSA
> and SHP, the state of the tree of the factor 4, the manifest of the factor
> 4).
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
> result.  The tiny marks of the SHP (the short side of 1..3 pixels: the
> glyphs and the UI elements) and the frames the model missed are upscaled by
> the nearest neighbour x4 to prevent tearing.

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
upscale makes a **second tree** of the pack (`AssetsImproved` at the root of
the port) with the pictures bigger, so that the port can be played in a
window that is bigger.  The pack of the tree that is in place is never
touched.  The improved pack is stored in the Gitea directory `AssetsImproved`
(through Git LFS, pointers only in git); the generation scripts write there,
not into the local build tree `game/graphics/png_x4`.

The files of the folder:

| the file | what it is |
|---|---|
| `x4_pipeline.py` | the driver of the production pass of the factor 4: the blocks CPS, WSA and SHP, the state `AssetsImproved/x4_state.tsv`, the nearest neighbour for the tiny marks of the SHP, the manifest of the factor 4 |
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
| the second server | the same ComfyUI on the second card: the same start with `--port 8189` (the SHP block uses both servers; the WSA stays on 8188) |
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

| the model | the file | the size | what it is | the sha256 |
|---|---|---|---|---|
| the DiT 7B (fp16) | `seedvr2_7b_fp16.safetensors` | 16 480 583 960 B (15.35 GiB) | the model of the workflow of this folder (the fattest of the kit) | `2742ca6fee63bc5cc1773f426dd4b07b78cad27f51c9ea5cd42b035e6b592252` |
| the DiT 7B (fp16, the name of the ema) | `seedvr2_ema_7b_fp16.safetensors` | 16 479 334 424 B (15.35 GiB) | the same weights, see the note below | `7b8241aa957606ab6cfb66edabc96d43234f9819c5392b44d2492d9f0b0bbe4a` |
| the DiT 7B sharp (fp16) | `seedvr2_ema_7b_sharp_fp16.safetensors` | 16 479 334 424 B (15.35 GiB) | the same, trained to keep the edges sharp | `20a93e01ff24beaeebc5de4e4e5be924359606c356c9c51509fba245bd2d77dd` |
| the DiT 3B (fp16) | `seedvr2_ema_3b_fp16.safetensors` | 6 783 018 808 B (6.32 GiB) | the lighter and the faster model | `2fd0e03a3dad24e07086750360727ca437de4ecd456f769856e960ae93e2b304` |
| the DiT 3B (int8) | `seedvr2_3b_int8_convrot.safetensors` | 3 458 259 704 B (3.22 GiB) | the quantized model for the little memory | `c3dec8bcc5916843a8a858572970597462e1f2dc598d6dfd818f6cd40f53a157` |
| the DiT 7B (GGUF Q8_0) | `seedvr2_ema_7b-Q8_0.gguf` | 8 835 170 080 B (8.23 GiB) | the quantized model of the pack | `669788655e8f15f306284f267a444e9766c8a421869577b16a961e43029c737b` |
| the DiT 3B (GGUF Q8_0) | `seedvr2_ema_3b-Q8_0.gguf` | 3 660 613 984 B (3.41 GiB) | the quantized model of the pack | `be0d60083a2051a265eb4b77f28edf494e6db67ffc250216f32b72292e5cbd96` |
| the VAE | `ema_vae_fp16.safetensors` | 501 324 814 B (478 MiB) | the encoder and the decoder of the latents | `20678548f420d98d26f11442d3528f8b8c94e57ee046ef93dbb7633da8612ca1` |

**The digests** are the `sha256sum` of the files.  The same values are the LFS
digests that the HuggingFace repositories name in the metadata of the files
(`diffusion_models/` and `vae/` of <https://huggingface.co/Comfy-Org/SeedVR2>,
the ema names of <https://huggingface.co/numz/SeedVR2_comfyUI>, the GGUF of
<https://huggingface.co/cmeka/SeedVR2-GGUF>); they were checked against the
files of the kit on 23.12.2026 — all 8 match.  To check a download:

    sha256sum seedvr2_7b_fp16.safetensors ema_vae_fp16.safetensors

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
| the wrapper `upscale_gfx.py` and this README | **MIT with attribution** | our own code and documentation ([../../LICENSE](../../LICENSE)) |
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

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_gfx.py --path=game/graphics/png \
        --upscale_factor=4 --output=AssetsImproved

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

## The pipeline of the production pass: `x4_pipeline.py`

The wrapper `upscale_gfx.py` upscales one folder of pictures.  The production
pass of the pack is wider: the pack has 18 197 pictures in three kinds (the
screens CPS, the movies WSA, the shapes SHP), the manifest of the pack holds
the same picture in the rows of two containers, the tree of the factor 4 was
made by the chain of the runs before the driver, and the pack is baked again
by every wave.  The driver `x4_pipeline.py` does the whole pass:

* it reads the manifest of the pack (`game/graphics/png/manifest.tsv`) and the
  state of the tree of the factor 4 (`AssetsImproved/x4_state.tsv`);
* for every picture of the block it decides: **up to date** (the sha256 of the
  picture of the factor 1 is the sha256 of the state, the size of the factor 4
  is the size of the factor 1 times 4, the method is `seedvr2` or `nearest`),
  **stale** (the picture of the factor 1 was baked again and its sha256
  changed, or the size of the factor 4 is wrong), **missing** (the picture of
  the factor 4 is not there), **tiny** (the short side times 4 is less than
  16) or **forced** (`--force` or `--force-members`);
* it sends the pictures to the models with the wrapper (`upscale_gfx.py` with
  the workflow `seedvr2_upscale.json`, the picture by picture, never the
  sequence workflow), a member split into the chunks of the pictures between
  the servers of the block;
* it makes the tiny marks and, in the SHP block, every picture that is missed
  after the pass of the model by the nearest neighbour x4;
* it saves the state after every chunk and rebuilds the manifest of the factor
  4 (`tools/make_x4_manifest.py`).

### The rules of the blocks

| the block | what it holds | the server | the workflow | the nearest neighbour |
|---|---|---|---|---|
| CPS | the screens of the game (145 pictures) | 8188 | `seedvr2_upscale.json` | the missed pictures only with `--nearest-missing` (the default: a missed picture is a failure); the baked controls of PLAYFLD.CPS and PARCH.CPS are post-edited after the block (below) |
| WSA | the movies of the scenes and the cinematics (7 179 pictures) | **8188 only** | `seedvr2_upscale.json`, the picture by picture | the same as the CPS |
| SHP | the shapes (11 768 pictures) | **both**, 8188 and 8189 | `seedvr2_upscale.json` | the tiny marks (the short side times 4 less than 16) and **every** picture that is missed after the pass of the model |

The rules of the blocks are the lessons of the waves W42.51..W42.69:

* **The WSA only on the first GPU (8188).**  The second GPU (8189) gives the
  wrong sizes for the sparse frames of the movie: the flag `SITEFLAG.WSA`
  (six frames of 72x32, most of them transparent) came back from 8189 with
  sizes that are not 288x128.
* **The SHP on both GPUs.**  The SHP is the biggest block, and the frames of
  one member are independent: the member is split into the near-equal chunks
  by the pictures and the chunks go to the servers in parallel (the 256 frames
  of `WRAITH.SHP` — 128 to each GPU).
* **The tiny marks — the nearest neighbour.**  The node
  `SeedVR2VideoUpscaler` takes the resolution of the short side of 16 at least
  (its field `resolution` has the minimum of 16), and the wrapper asks the
  short side times 4.  A mark with the short side of 1..3 pixels (the class of
  the glyphs and the UI marks) the model cannot make; it is upscaled by the
  nearest neighbour x4 (the rule of the operator: the marks of that class are
  upscaled by the nearest neighbour to prevent tearing).
* **The missed frames of the SHP — the nearest neighbour.**  Whatever the
  model left behind in the SHP (an error of the server, a timeout, the tiny
  mark) is filled by the nearest neighbour x4 after the pass of the model.
* **The pixel-art UI — always the nearest.**  The members `AUTOBUT.SHP`
  and `GAMESHP.SHP` (the buttons of the interface and the marks of the
  map) take the nearest neighbour x4 always, never the model: the
  operator's ruling of the 17th of December 2026 — the neural upscale
  spoils the integrity of the UI, the buttons come out a little different
  each.  The rule has the single source `NEAREST_MEMBERS` in the driver;
  the state row of the two members is up to date only with the method
  `nearest`, so a `seedvr2` row is stale and is remade.
* **The baked controls of the two CPS — post-edited after the block.**
  PLAYFLD.CPS and PARCH.CPS carry the UI controls baked in the picture, of
  two kinds (the operator's ruling and correction of the 17th of December
  2026; the typed tables UI_RECTS and AUTOBUT_OVERLAYS of
  tools/graphics/edit_ui_cps.py):
  - PLAYFLD.CPS: 10 rects of the buttons are the whole GAMESHP.SHP frames
    74..77 (20x20) and 79..84 (20x17) pasted into the picture (the factor 1
    PLAYFLD.CPS holds those frames exactly; the frame 78, the book, is NOT
    baked and is drawn by the engine); at the factor 4 the rect becomes
    (4x, 4y, 4w, 4h) and is overwritten by the nearest neighbour x4 of the
    frame;
  - PARCH.CPS (the map page): the two arrow buttons are the AUTOBUT.SHP
    frames 0 (16x16) and 1 (17x16) OVERLAID on the parchment tile at
    (232, 177) and (254, 176) with their transparency — the sprite mask
    covers the baked arrow art of the tile exactly; the whole tiles of
    GAMESHP.SHP 74/75 (their own pink tile) are NOT the map page buttons
    and are not used.
  After the CPS block (never in the dry run) the driver calls
  apply_ui_cps_edits: the background of both pictures stays the neural
  upscale of the model (the operator's ruling: the neural upscale blurs the
  buttons, the UI must be alike).  The hook makes a re-bake of the two CPS
  by the model unable to undo the edit; the tool is idempotent (a second
  run leaves the files byte-identical) and writes atomically.

### The state of the tree of the factor 4

`AssetsImproved/x4_state.tsv` keeps a row per picture of the pack:

| the column | what it is |
|---|---|
| `png` | the path of the picture of the pack (e.g. `SHP/ORC.SHP/frame_001.png`) |
| `sha256_x1` | the sha256 of the picture of the factor 1 the picture of the factor 4 was made of |
| `method` | `seedvr2` (the model) or `nearest` (the nearest neighbour x4) |
| `width_x4`, `height_x4` | the size of the picture of the factor 4 |
| `time` | when it was made |

The state is keyed by the sha256 of the picture of the factor 1 and not by the
time of the file: a wave bakes the pack again and rewrites every picture of
the factor 1, so the time of the files says nothing about what is stale.  The
tree of the factor 4 that was made before the state file is **adopted**: a
picture whose size of the factor 4 is right and that has no row in the state
becomes a row of the state (`method=seedvr2`, the sha256 of the picture of the
factor 1 of today); `--no-adopt` turns the adoption off.  The state is saved
after every chunk (the temporary file `x4_state.tsv.tmp` and the rename), so an
interrupted run does not lose what it has made.

### After a wave bakes the pack again

1. the picture of the factor 1 is rewritten by the bake, its sha256 changes,
   and the next run of the pipeline finds the picture stale and makes it
   again;
2. a member whose pictures were fixed by a wave but whose sha256 the state has
   not seen yet (the state was adopted from the tree) is forced by the name:
   `--force-members <the member>` (the black and the blue of the monsters of
   W42.68 — `APARITIN.SHP`, `WRAITH.SHP`, `TCABAL.SHP`, `HEAL.SHP`,
   `HEALI.SHP`);
3. the run rebuilds `game/graphics/png/manifest_x4.tsv`, and the summary of
   the run says how many rows of the manifest are still without the picture of
   the factor 4.

### The commands

    # the plan of the whole pass (nothing is written, nothing goes to the server)
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind all --dry-run

    # the whole pass
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind all --log /tmp/pl/x4.log

    # one block
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind SHP

    # the members that were fixed by a wave: made again whatever the state says
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind SHP \
        --force-members APARITIN.SHP WRAITH.SHP TCABAL.SHP HEAL.SHP HEALI.SHP

The options:

| the option | what it does |
|---|---|
| `--root` | the root of the port (the folder of the tree `game/`); the default `/home/vaskes/loltest/LOL` |
| `--kind` | the blocks: `CPS`, `WSA`, `SHP` or `all` (the default) |
| `--members` | the members to work with (the names, e.g. `APARITIN.SHP`) |
| `--force` | make the selected pictures again whatever the state says |
| `--force-members` | make all the pictures of the members again whatever the state says |
| `--no-adopt` | do not adopt the tree that was made before the state file |
| `--server` | the server of ComfyUI (the default is per block); the option can be given more than once |
| `--timeout` | the seconds of one picture of the model (the default 900) |
| `--nearest-missing` | fill the missed pictures of the CPS and the WSA by the nearest neighbour as well (the SHP block fills them always) |
| `--dry-run` | print the plan; nothing is sent to the server and nothing is written |
| `--no-manifest` | do not rebuild the manifest of the factor 4 |
| `--state` | the file of the state (the default `AssetsImproved/x4_state.tsv`) |
| `--assets` | the folder of the improved pack (the default `<root>/AssetsImproved`) |
| `--log` | the file of the log of the run |

### What was measured

The first run of the driver over the whole pack, the kit of the work, the
16th of December 2026, 20:14:55–20:38:06 (23 min 11 s), both servers of the
models up (8188 and 8189):

| the block | the pictures of the pack | up to date (adopted) | to the model | the nearest neighbour | failed |
|---|---|---|---|---|---|
| CPS | 136 | 136 | 0 | 0 | 0 |
| WSA | 6 293 | 6 293 | 0 | 0 | 0 |
| SHP | 11 768 | 11 248 | 324 | 196 | 0 |
| all | 18 197 | 17 677 | 324 | 196 | 0 |

The tree of the factor 4 of the passes of W42.51..W42.68 was adopted (17 677
pictures of 18 197); the members fixed by W42.68 were forced and went to the
model again: `APARITIN.SHP` 16 pictures, `WRAITH.SHP` 256 (128 to each GPU:
1079 s and 1087 s), `TCABAL.SHP` 16, `HEAL.SHP` 4, `HEALI.SHP` 32 (the member
is in two containers, `GENERAL.PAK` and `ENG/GENERAL.PAK`) — 324 pictures, 0
problems.  The 196 tiny marks of the SHP went to the nearest neighbour:
`TOWER1.SHP` 52, `URBISH.SHP` 35, `CIMMERIA.SHP` 33, `CAVE1.SHP` 33,
`MINE1.SHP` 18, `RUIN.SHP` 7, `KEEP.SHP` 5, `CATWALK.SHP` 4, `AUTOBUT.SHP` 4,
`YVEL1.SHP` 2, `THROWN.SHP` 1, `MANRDOOR.SHP` 1, `MANOR.SHP` 1 (the short side
of 1..3 pixels, e.g. 1x1, 2x3, 3x40).

The checks after the run:

* the state `AssetsImproved/x4_state.tsv`: **18 197** rows (CPS 136, WSA
  6 293, SHP 11 768), `seedvr2` 18 001, `nearest` 196; every picture of the
  factor 4 is there and its size is exactly the size of the factor 1 times 4
  (0 bad of 18 197);
* the manifest of the factor 4 (`game/graphics/png/manifest_x4.tsv`): **23 261**
  rows, **0** without the picture of the factor 4 (before the run: 196 rows
  without, all SHP), the columns `width_x4`/`height_x4` match the files (0
  wrong of 23 261);
* the second dry-run of the driver (20:38:31): CPS 136, WSA 6 293, SHP 11 768
  up to date, 0 to the model, 0 to the nearest neighbour: the state works;
* the colours of the forced members: the mean colour of the picture of the
  factor 4 differs from the picture of the factor 1 by 1.3 of 255 at most
  (`WRAITH.SHP` 1.3, `TCABAL.SHP` 0.7, `APARITIN.SHP` 0.4, `HEAL.SHP` 0.1,
  `HEALI.SHP` 0.0); 95.5% / 96.5% of the opaque pixels of `HEAL.SHP` /
  `HEALI.SHP` are blue-dominant — the pictures of the factor 4 were made of
  the blue healing of W42.68.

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
the quality is acceptable.  The passes of the CPS, the WSA and the SHP are
finished (the production run is the factor 4), and the whole pass is made by
the driver `x4_pipeline.py`: the pictures that are up to date stay, the stale
and the forced ones are made again, the tiny marks of the SHP (the short side
of 1..3 pixels) and the frames the model missed are upscaled by the nearest
neighbour x4, and the manifest of the factor 4 is rebuilt.  The factor 2 of
SeedVR2 is unstable and gives a bad blurry or unusable result.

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
  quality acceptable (the passes of the CPS, the WSA and the SHP are
  finished); the
  factor 2 is unstable and unacceptable.  The gate of the work does not
  measure the quality of the upscale, it measures the port.
