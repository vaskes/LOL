# Qwen Image 2.1 i2i — the edit stage for the SeedVR2 improved x4 frames

> **STATUS: EXPERIMENTAL — workflow + card; research-licensed weights.**
> This folder holds the two **human** ComfyUI workflows and their API
> equivalents for the Qwen Image 2.1 image-to-image edit over the factor-4
> (SeedVR2 `AssetsImproved`) frames.  The weights are not in this repository and
> their licence is the Qwen Research License Agreement (non-commercial; see
> [The licences](#the-licences)); the pipeline needs a running ComfyUI server
> with the models installed separately.  No picture, no model and no game
> file is committed here.

## The basis

> **Operator ruling.** "SeedVR2 improved assets are playable and battle tested
> but future improvements for this assets is limited."

The SeedVR2 factor-4 pack is the finished, stable upscale of the game
pictures; the pipeline after that upscale cannot continue with the same
assumptions as the original small pictures.  Neither MiniMax H3 nor LTX can
work with the SeedVR2 improved frames: after the upscale the picture consists
of large square domains of pixels, and those models treat such graphical
content as one indivisible background, with no way to isolate individual
objects for animation.  The Qwen edit step is necessary for the LTS propagate
workflow or for complete scene regeneration in MiniMax H3 through the ref2va
workflow.  The Qwen pass therefore produces an edited version of the x4
frames that keeps the original picture's structure and alpha while improving
quality, exposure and consistency, ready for those downstream stages.

## What this is

Qwen Image 2.1 image edit is an instruction-conditioned diffusion edit.  It
takes an already upscaled x4 frame (not the original 1x pack), improves its
picture quality under the prompt `Improve picture quality of image 1.`, and
writes a PNG with the same dimensions and the original alpha as the source.
The prompt is first expanded by the in-workflow **Edit Prompt Enhancer
General (v2)** (`TextGenerateV2`) from the user instruction and the input
image; the expanded prompt conditions the `TextEncodeQwenImage21` node and the
Qwen-Image 2.1 diffusion model.

The folder has the four files:

| file | format | bytes | sha256 | what it is |
|---|---|---:|---|---|
| `qwen_2.1_i2i.json` | ComfyUI UI workflow (human) | 95,226 | `48e6676016ce4ef969e595a6249ad2cc990ac15ccd47200859147a1d1dd0215c` | the ordinary single-image edit; has the subgraph `Image Edit (Qwen Image 2.1)`; the human workflow for the first frame / independent frame |
| `qwen_2.1_i2i_optical.json` | ComfyUI UI workflow (human) | 97,992 | `120d3352aa3da10d7de944ace6902fb766f361c134c1e26c022b93b100dd0765` | the same graph plus the Raft optical guide (`LoadImage` 506, `OpticalFlowLoader` 507, `VideoDeflicker` 505) |
| `qwen_2.1_i2i_api.json` | ComfyUI API workflow | 17,775 | `ada7bf476a47c433863659d1d60f60dbbc693435db9c604b4412968a7b617f23` | API flattening of the ordinary workflow (24 nodes; subgraph nodes are `459:*`) |
| `qwen_2.1_i2i_optical_api.json` | ComfyUI API workflow | 18,505 | `74b338ba3bc00a88b584fa03059849116b2b7a84464de6ece18c92f8f3f3688f` | API flattening of the optical workflow (27 nodes) |

The two human files are the operator's ComfyUI UI workflows (normal human
format with `definitions.subgraphs`); the API files are the same graphs
flattened to the `prompt` dict format that a runner sends to
`POST /prompt` of the ComfyUI server.  Every node id, class, link and value in
the API graphs corresponds to the human graphs (24 nodes ordinary, 27 nodes
optical).

## The models used and their licences

| model | file in the workflow | role | source | licence |
|---|---|---|---|---|
| Qwen-Image 2.1 diffusion transformer | `qwen_image_2.1/qwen_image_2.1_bf16.safetensors` | the image-edit generator (UNET), 25 steps, cfg 1, euler/simple, seed 771843817406770 | <https://huggingface.co/Comfy-Org/Qwen-Image-2.1> (`diffusion_models/`); project <https://github.com/QwenLM/Qwen-Image-2.1> | **Qwen Research License Agreement** (`qwen-research`): non-commercial research/evaluation only; commercial use needs a separate licence from Qwen |
| Qwen3-VL 8B vision-language text encoder | `qwen_image_2.1/qwen3vl_8b_bf16.safetensors` | main text conditioning for `TextEncodeQwenImage21` (image + prompt) | file from the Comfy-Org repository (`text_encoders/`); upstream <https://huggingface.co/Qwen/Qwen3-VL-8B-Instruct> | upstream Apache-2.0; the file is hosted in the Comfy-Org/Qwen-Image-2.1 repo whose model card is `qwen-research` |
| Qwen-Image 2.1 VAE | `qwen_image_2.1/qwen_image_2.1_vae_bf16.safetensors` | encodes the input/reference image to latents and decodes the edit | <https://huggingface.co/Comfy-Org/Qwen-Image-2.1> (`vae/`) | Qwen Research License Agreement (`qwen-research`) |
| Qwen3.5 9B PE-I2I prompt enhancer | `qwen_image_2.1/qwen3.5_9b_qwen_image_2.1_pe_i2i.int8_convrot.safetensors` | the `TextGenerateV2` Edit Prompt Enhancer that turns `Improve picture quality of image 1.` into the expanded edit instruction | Comfy-Org repository (`text_encoders/`); upstream base <https://huggingface.co/Qwen/Qwen3.5-9B> | upstream Qwen3.5-9B Apache-2.0; the checkpoint is distributed in the Comfy-Org/Qwen-Image-2.1 repository marked `qwen-research` |
| RAFT large optical flow | `raft_large_C_T_SKHT_V2-ff5fadd5.safetensors` | optical flow for `VideoDeflicker` in the optical workflow; the file name carries the torchvision checkpoint hash `ff5fadd5` | torchvision `raft_large`, `Raft_Large_Weights.C_T_SKHT_V2` (<https://github.com/pytorch/vision>); original RAFT code <https://github.com/princeton-vl/RAFT> | torchvision/RAFT code BSD-3-Clause; the authors do not state a separate licence for the weights and the training datasets have their own terms (some research-only/non-commercial) |

The workflow file also records the `int8_convrot` names from the Comfy-Org
model repository (`qwen_image_2.1_int8_convrot.safetensors`,
`qwen3vl_8b_int8_convrot.safetensors`) as the file hints of the subgraph.  The
top-level values selected by the two attachments — and by both API files —
are the `bf16` UNET/CLIP/VAE names in the table above and the `int8_convrot`
PE-I2I prompt enhancer; the measured runs in this card use those selected
names.

## The nodes and the software

The graphs run on ComfyUI (the workflow node classes were checked on the
server of the kit; ComfyUI 0.48.0 was the version of the earlier pipelines;
the API server is `http://127.0.0.1:8188`).  The nodes:

* **QS = Qwen subgraph (`Image Edit (Qwen Image 2.1)`, nodes `459:*` in the
  API files):** `UNETLoader` (451), `CLIPLoader` (453), `VAELoader` (454),
  `EmptyLatentImage` (456), `VAEDecode` (457), `KSampler` (458),
  `ComfySwitchNode` (468), `QwenImage21Cache` (469),
  `TextEncodeQwenImage21` (474), `CLIPLoader` prompt enhancer (477),
  `PrimitiveStringMultiline` (479), `PreviewAny` (480),
  `ComfySwitchNode` (484), `BatchImagesNode` (485), `TextGenerateV2` (500).
* **Top-level graph (the same ids in the human and API files):**
  `LoadImage` 470 (source x4 frame), `GetImageSize` 502,
  `ImageResizeKJv2` 508, `TextEncode`/subgraph input path,
  `ImageCompositeMasked` 511, `GetImageSize` 513,
  `ComfyMathExpression` 514/515, `JoinImageWithAlpha` 504,
  `SaveImageAdvanced` 461.
* **Optical-only nodes:** `LoadImage` 506 (guide), `OpticalFlowLoader` 507,
  `VideoDeflicker` 505.

`ImageResizeKJv2` (508) comes from the custom node pack
<https://github.com/kijai/ComfyUI-KJNodes> (GPL-3.0).  The other nodes are
the core nodes of ComfyUI (`comfy_extras`, GPL-3.0) or the standard
`LoadImage`, `JoinImageWithAlpha`, etc.  The node packs and the models are
installed separately and are not in this repository.  The workflow JSON files
themselves and this README are under the MIT licence with attribution
([../../LICENSE](../../LICENSE)).

### The exact graph

Common path of both workflows:

* `LoadImage` 470 reads the x4 PNG (`frame_000 (4).png` is the placeholder in
  the template; the runner sets the real path).
* `GetImageSize` 502 gives `width`/`height`; `GetImageSize` 513 and
  `ComfyMathExpression` 514/515 compute the centred composite offsets
  `-floor((a - b) / 2)` (a = decoded output size, b = source size).
* `ImageResizeKJv2` 508 resizes 470 to its own width/height (the `width` and
  `height` widgets are wired, so the 512 defaults are not used):
  `upscale_method=nearest-exact`, `keep_proportion=pad_edge`,
  `divisible_by=32`, `crop_position=center`, `device=gpu`, `mask=470.1`.
  Its image feeds both `TextEncodeQwenImage21.images.image_1` (`459:474`) and
  `BatchImagesNode.images.image0` (`459:485`) for the prompt enhancer.
* The prompt enhancer (`TextGenerateV2` 500, clip 477, system prompt 479,
  image1 485) rewrites `Improve picture quality of image 1.`; `PreviewAny` 480
  feeds the expanded prompt to `TextEncodeQwenImage21` (474), together with
  the resized image as `images.image_1`.
* The sampler (`KSampler` 458) uses seed 771843817406770, steps 25, cfg 1,
  sampler `euler`, scheduler `simple`, denoise 1; the latent is the
  `TextEncodeQwenImage21` latent (switch 468 is false; EmptyLatentImage 456 is
  unused).  The `QwenImage21Cache` 469 wraps the UNET with `device=auto`,
  `dtype=default`.
* `VAEDecode` 457 turns the latents into the generated image; `ImageCompositeMasked`
  511 pastes it at the centre of the original source 470 (destination 470,
  source 457, x/y from 514/515, `resize_source=false`); `JoinImageWithAlpha`
  504 attaches the source alpha (470.1) to the RGB (511 in the ordinary
  workflow); `SaveImageAdvanced` 461 writes PNG 8-bit sRGB RGBA (the template
  prefix is `Qwen_image_2.1`; the runner overrides `filename_prefix`).

## Ordinary versus optical

| what | ordinary `qwen_2.1_i2i` | optical `qwen_2.1_i2i_optical` |
|---|---|---|
| images at the top level | one source image 470 | two images: source 470 + guide 506 |
| extra nodes | none | `LoadImage` 506, `OpticalFlowLoader` 507, `VideoDeflicker` 505 |
| where the guide goes | — | only `VideoDeflicker.guide` (505); **not** into `TextEncodeQwenImage21` (which still has only `images.image_1`) |
| generated image path | 457 -> 511 (composite) -> 504 | 457 -> 511 (composite) -> 505 `VideoDeflicker` (images=511, guide=506, optical_flow=507) -> 504 |
| deflicker settings | — | strength defaults 1; `direction=bidirectional`, `threshold=0.1`; the strength can be changed per run (the strength sweep 1.0..1.4 is recorded in the measurements below) |
| alpha | 470.1 (the original source alpha) | the same 470.1; the generated RGB only changes |
| prompt, seed, models | same | same |
| when used | frame_000 of each member (a standalone edit); any frame edited independently of the sequence | frames after frame_000, guided by an already produced frame; the intended guide is the first edited frame of that member (or the previous generated frame when the operator asks for the chain variant) |
| effect | a better picture, edited frame by frame | the same edit with an optical-flow temporal stabiliser toward the guide's lighting/exposure; the guide supplies the lighting reference; no guide means the ordinary graph |

The human workflow for optical carries the **guide** as an ordinary
`LoadImage` (node 506, filename placeholder `frame_000 (7).png`).  The guide
is an edited output frame from the same member, placed in the prepared output
folder inside ComfyUI's input mount; the wrapper/runner sets both 470 and 506.
The first frame is produced with the ordinary workflow (no 505/506/507), and
then the produced first frame is used for the rest of that member's frames.
The corrected `508`/`511` path keeps every output exactly the source
dimensions (measured 704×480 on ACCEPT) and restores the source alpha.

## How it was used (measured)

The corrected workflow was exercised on ACCEPT's WSA x4 frames with the API
workflows in this folder through the core ComfyUI nodes and the KJNodes
resizer; the ordinary workflow for frame_000, the optical workflow for the
later frames with guide = that pass's edited frame_000.  On 22.12.2026 the
strength sweep over ACCEPT (12 source frames × 5 strengths) produced 60/60
PNGs, 0 failed; 43,960,380 B; elapsed 825.3 s; average 13.73 s per frame;
outputs 704×480; the source alpha matched on 60/60 frames; strength metadata
1.0..1.4 verified.  The pixel comparison is the important measurement: for
every frame_000..frame_011 the RGBA pixel buffer hash was **identical** across
strengths 1.0, 1.1, 1.2, 1.3, 1.4 (unique pixel hashes 1 per frame), while
the PNG files differ only in the embedded workflow metadata
(`filename_prefix` and the 505 strength).  The first-frame guide is the
intended scheme; the chain of the previous generated frame is the fallback
when ordered.

The measurement of the Qwen edit was on the factor-4 tree: the source x4
pictures are `game/graphics/png_x4` (the build tree; the committed improved
pack is Gitea `AssetsImproved`), and the output pictures of the test runs stay
outside this repository in the separate `qwen_i2i_*` directories with viewer
links (`game/graphics/png_x4_qwen_*`).  No output picture is committed.

## The licences

| what | licence | note |
|---|---|---|
| the workflow JSON files and this README | **MIT with attribution** | our own code and documentation ([../../LICENSE](../../LICENSE)) |
| the core of ComfyUI (the nodes of the graph) | **GPL-3.0** | the server is installed separately, not in this repository |
| kijai/ComfyUI-KJNodes (`ImageResizeKJv2`) | **GPL-3.0** | the node pack is installed separately, not in this repository |
| Qwen-Image 2.1 UNet and VAE | **Qwen Research License Agreement** (`qwen-research`) | non-commercial research/evaluation; commercial permissions need a separate licence from Qwen; the repo card of Comfy-Org/Qwen-Image-2.1 is marked qwen-research |
| Qwen3-VL 8B upstream model | **Apache-2.0** | upstream Qwen repository; the checkpoint file in use is hosted in the Comfy-Org/Qwen-Image-2.1 repository marked qwen-research |
| Qwen3.5 9B upstream model | **Apache-2.0** | upstream Qwen repo; the PE-I2I enhancer checkpoint is hosted in the Comfy-Org/Qwen-Image-2.1 repository marked qwen-research |
| RAFT large weights / torchvision code | **BSD-3-Clause** for the code; weights licence not separately stated by the authors; training data terms apply | the flow model is used only by the optical workflow's `VideoDeflicker` |
| the game itself | not in this repository | no game file is included |

The model files are not committed; their licences are from the source
repositories and model cards.  The Qwen-Image 2.1 weights are **not**
Apache-2.0: they are under the Qwen Research License Agreement, which is
non-commercial; this pipeline is experimental and the user must obtain the
appropriate licence before commercial use.  The `qwen-research` term applies
to the Qwen-Image 2.1 stack; the upstream Qwen3-VL/Qwen3.5 repositories are
Apache-2.0, and the files hosted inside the Comfy-Org/Qwen-Image-2.1 repo
carry the repo's `qwen-research` model-card licence.

## Files outside the repository

The ComfyUI server, the models, the optical-flow node packs, the source/output
folders of the tests and the viewer links are on the work kit, not in this
repository.  The repository holds only the four workflow files, the `README.md`
and the record in the pipelines index — the receipt, not the weights and not
the pictures.
