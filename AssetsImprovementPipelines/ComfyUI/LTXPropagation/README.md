# LTX-2.5 Ripple propagation — the first-frame edit propagated through a WSA sequence

> **STATUS: EXPERIMENTAL — workflows, wrapper and 17 tests; community-licensed
> LTX-2.5 weights plus a third-party Ripple IC-LoRA; ACCEPT smoke + spatial diag.**
> This folder holds the human ComfyUI workflow and its API equivalent for the
> LTX-2.5 IC-LoRA propagation stage, and the Python wrapper that runs it on two
> directories.  The graph pads the combined guide batch to the next LTX `8n+1`
> length with `LayerUtility: Pad Image Batch to 8n+1` (12 -> 17) and restores
> the original count after decode with `LayerUtility: Restore Pad Image Batch`
> (17 -> 12).  Source dimensions not divisible by 32 are padded spatially to
> the next multiple of 32 (KJNodes `ImagePadKJ` 513) and cropped back to the
> exact original width/height after decode (`ImageCrop` 514); the math is
> four `ComfyMathExpression` nodes 509-512.  The padded ACCEPT smoke runs on
> 26.12.2026 succeeded after the operator freed the GPU: three scenarios ×
> 12 PNG = **36 PNG, 22,679,665 B**, all 704×480 RGB.  The full 298-member
> `minimax_seedvr` batch completed on 26.12.2026 21:25:32 MSK (298 produced,
> 0 failed, 5,372,635,989 B, 3,930.4 s) and the full `minimax_qwen` batch
> completed 23:39:11 MSK (298 produced, 0 failed, 5,371,915,532 B, 3,872.6 s);
> the full `qwen_qwen` batch (first and later frames Qwen) was launched
> 27.12.2026 00:05:47 MSK, final receipt pending.  The weights are not in this
> repository; the LTX-2.5 model stack and the LTX Ripple LoRA are under the
> **LTX-2.x Community License Agreement** (see [The licences](#the-licences)).
> The pipeline needs a running ComfyUI server with the models installed
> separately.  No picture, no model and no game file is committed here.

## What this is and why

LTX-2.5 is the LTX video diffusion model released as a split Comfy pack; the
workflow uses its **22B distilled transformer** at fixed 8 steps and CFG 1, the
**Video VAE (conv bf16)** and **Audio VAE**, the custom **Gemma 4 12B text
encoder with LTX projections**, and the third-party **LTX Ripple**
First-Frame-All-Frames (FFAF) IC-LoRA at strength 1.35.  The Ripple model card
describes the mechanism: edit or replace the first frame of a sequence, and
the LoRA propagates that edit through the rest of the video using the
reference video for motion, timing, camera movement, composition and unchanged
scene content.  The workflow's positive prompt is:

> `Use the reference video for motion, timing, camera movement, composition, and unchanged scene content, while consistently propagating the visual edit established in the first frame throughout the video.`

The intended input is a WSA member whose first frame was already improved by a
single-image edit stage — for example the MiniMax H3 Image first-frame pack
`minimax_ltx_x4`, or the Qwen Image 2.1 edit `qwen21_x4` — together with a
reference pack that provides the later frames.  The first directory supplies
**only its first frame**; the second directory supplies **every frame except
its first**.  The product is a propagated sequence of the same member name,
not a new image-edit pass over every reference frame.

## The two-directory contract

| node | class | setting | what it loads |
|---|---|---|---|
| 506 | `VHS_LoadImagesPath` | `image_load_cap=1`, `skip_first_images=0`, `select_every_nth=1` | **only the first frame of directory 1** (`frame_000.png`) |
| 20 | `VHS_LoadImagesPath` | `image_load_cap=0`, `skip_first_images=1`, `select_every_nth=1` | **all directory-2 frames except its first frame** (`frame_001.png`, `frame_002.png`, …) |
| 504 | `ImageBatchMulti` | `inputcount=2` | concatenates the one first-directory frame at position 0 followed by every selected directory-2 frame |
| 507 | `LayerUtility: Pad Image Batch to 8n+1` | `multiplier=8`, `remainder=1` | appends copies of the last combined frame until the batch reaches the next `8n+1` length (12 -> 17); also outputs the original count (`original_batch_length=12`) |
| 52 | `GetImageSize` | reads the padded batch | width/height feed node 30; `batch_size` (17) feeds node 30 `length` and node 32 `frames_number` |
| 508 | `LayerUtility: Restore Pad Image Batch` | `original_batch_length` linked from node 507.1 | crops the decoded output back to the original count (17 -> 12) before `SaveImage` 48 |

The operator's attachment had both counters at zero: node 20 loaded the second
directory from its first frame (`skip_first_images=0`) and node 506 loaded the
whole first directory (`image_load_cap=0`).  The correction is exactly the
two-directory rule above; node 506's `frame_count` output is not wired, and in
the padded graph node 20's `frame_count` output is also no longer wired: the
padded batch size from `GetImageSize` 52.2 feeds node 30 `length` and node 32
`frames_number`.  The human workflow keeps the two video-save nodes 53
(`SaveVideo`) and 54 (`CreateVideo`) disabled (`mode=4`); the API file contains
the 30 active nodes (including the two LayerStyle pad/restore nodes) only.
The W43.25 spatial fix adds six active nodes (509-514), bringing the API graph
to **36 active nodes** and the human graph to 38 nodes including the two
disabled video-save nodes.

The wrapper's four presets (all operate on one WSA member at a time when
`--member` is given):

| preset | directory 1 — first frame only | directory 2 — subsequent frames | output pack |
|---|---|---|---|
| `minimax_seedvr` | `minimax_ltx_x4` | `AssetsImproved` (SeedVR2 factor 4) | `ltx_prop_minimax_seedvr` |
| `minimax_qwen` | `minimax_ltx_x4` | `qwen21_x4` | `ltx_prop_minimax_qwen` |
| `qwen_seedvr` | `qwen21_x4` | `AssetsImproved` (SeedVR2 factor 4) | `ltx_prop_qwen_seedvr` |
| `qwen_qwen` | `qwen21_x4` | `qwen21_x4` (same pack: cap 1 then skip first) | `ltx_prop_qwen_qwen` |

`--first-dir` and `--second-dir` override the preset; `--out` sets the output
pack root.  Without `--member`, a batch discovers the 298 common WSA members;
the full batch runs only on the operator's order.  The wrapper sets only node
506's directory, node 20's directory and node 48's filename prefix per job; the
graph keeps its pad/restore and spatial wiring, length/audio wiring, sampler
settings and fixed seed.  A member with 12 source frames is padded to a
17-frame guide, spatially padded to 32-pixel multiples when needed, decoded at
17 frames, cropped to the original width/height and restored to **12 output
frames**; the wrapper expects the restored original count and exact
first-frame dimensions.

## The LTX `8n+1` rule and the 17-frame pad/restore

LTX-2.5 and its Video VAE use the temporal grid **`8n+1`** (valid lengths
1, 9, 17, 25, …; temporal compression factor 8).  In the earlier unpadded
attachment form, the guide at node 31 computed
`num_frames_to_keep = ((N-1)//8)*8+1`; with the combined batch of 12 images
(1 first-directory frame + 11 subsequent frames) that is **9** and the last
three combined frames (directory-2 `frame_009.png`, `frame_010.png`,
`frame_011.png`) were not passed to the guide.  Node 30 `length` was wired to
node 20's post-skip `frame_count=11`, so the latent was
`((11-1)//8)+1=2` frames and decode returned `(2-1)*8+1=9` pixel frames; a
length of 12 also gave 2 latent frames (same 9 output).  The W43.21 ACCEPT
runs measured exactly 9 frames per scenario; this was the LTX requirement, not
a wrapper slice.

The current repository graph handles the grid with two installed LayerStyle
nodes, so no files are copied on disk:

1. Node 504's combined batch (N=12) feeds `LayerUtility: Pad Image Batch to
   8n+1` (node 507, `multiplier=8`, `remainder=1`).  The node computes
   `n = max(0, (N - remainder + multiplier - 1) // multiplier)`,
   `target = multiplier*n + remainder` and appends `target-N` copies of
   `images[-1]` at the tail; for 12 frames: `n=2`, `target=17`, **5 copied
   tail frames** (total 17) and `original_batch_length=12`.
2. The padded batch feeds `GetImageSize` 52 and `LTXAddVideoICLoRAGuide` 31.
   Node 52 `batch_size` (17) feeds node 30 `length` and node 32
   `frames_number`; `EmptyLTXVLatentVideo` then makes
   `((17-1)//8)+1=3` latent frames, and node 31's guide keeps all 17
   (`((17-1)//8)*8+1=17`): the edited first frame, the 11 later originals and
   the 5 duplicates.  The VAE decodes the 3 latent frames to
   `(3-1)*8+1=17` pixel frames.
3. `LTXVCropGuides` 46 removes the guide placeholders, `VAEDecode` 47
   produces 17 pixel frames, then `LayerUtility: Restore Pad Image Batch`
   (node 508) receives `original_batch_length` from node 507.1 and returns
   `images[:12]` to `SaveImage` 48.
4. The wrapper downloads every node-48 image and requires
   `expected_output_frames(second_loaded) = 1 + second_loaded = 12` for the
   ACCEPT member with 11 post-skip second-directory frames; it fails on any
   other restored count.  The tests cover the pad formula over lengths 1..99
   and the 12->17->12 expectation (17 tests OK).

## Spatial 32-pixel pad and crop

The LTX-2.5 latent works on spatial blocks of 32 pixels.  Of the 298 common
WSA members, **64** first frames are not divisible by 32 in width and/or height
(all 64 have an even remainder; minimum padded size 64×64; measured examples:
`COMPASSE.WSA` 128×112, `BOOK.WSA` 128×80, `BARRIER.WSA` 640×460), so a
temporal-only graph produced outputs at the padded spatial grid size (for
example 128×96 instead of 128×112) and the wrapper rejected them.  W43.25
wires six installed nodes around the temporal pad/restore:

| node | class | inputs | role |
|---|---|---|---|
| 509 | `ComfyMathExpression` | `expression="ceil(a / 32) * 32"`, `values.a` ← 52.0 | padded width |
| 510 | `ComfyMathExpression` | `expression="ceil(a / 32) * 32"`, `values.a` ← 52.1 | padded height |
| 511 | `ComfyMathExpression` | `expression="floor((a - b) / 2)"`, `values.a` ← 509.1, `values.b` ← 52.0 | left crop offset (centred pad) |
| 512 | `ComfyMathExpression` | `expression="floor((a - b) / 2)"`, `values.a` ← 510.1, `values.b` ← 52.1 | top crop offset |
| 513 | `ImagePadKJ` | `image` ← 507.0, `target_width` ← 509.1, `target_height` ← 510.1; `left/right/top/bottom/extra_padding=0`, `pad_mode=edge_pixel`, `color="0, 0, 0"` | spatially pads the temporal-padded guide batch |
| 514 | `ImageCrop` | `image` ← 47.0, `width` ← 52.0, `height` ← 52.1, `x` ← 511.1, `y` ← 512.1 | restores the original width/height after `VAEDecode` |

`EmptyLTXVLatentVideo` 30 takes the padded width/height from 509.1/510.1;
`LTXAddVideoICLoRAGuide` 31 takes its guide image from 513.0; after
`VAEDecode` 47, `ImageCrop` 514 restores the exact source size before
`LayerUtility: Restore Pad Image Batch` 508 crops the temporal tail.  For
already-32-divisible sources the pad/crop offsets are 0 and the dimensions are
unchanged.  Measured after the fix: `BOOK.WSA` 23 frames 128×80 6.04 s,
`BARRIER.WSA` 54 frames 640×460 10.07 s, `COMPASSE.WSA` 23 frames 128×112
6.29 s — all exact first-frame dimensions, 0 failures.

The first padded attempt on 26.12.2026 19:09:54 MSK failed before sampling at
node 11 `CLIPTextEncode` with `VRAM grow failed: 2013265920 bytes` while the
production Basalt processes held 23,564 of the GPU's 24,455 MiB.  After the
operator ordered Basalt stopped and Comfy restarted, the three ACCEPT smoke
runs at 19:21:42–19:23:05 MSK completed with 12 frames each; the measured
receipts are in [How it was used](#how-it-was-used-measured).

## The files

| file | format | bytes | sha256 | what it is |
|---|---|---:|---|---|
| `ltx_propagate.json` | ComfyUI UI workflow (human) | 43,905 | `38e71349b6bca46aca285f6ded0fc1d940964d5fbc2d344519dca2e25923a5fb` | the human workflow: 38 nodes including disabled `SaveVideo` 53 and `CreateVideo` 54 plus LayerStyle pad/restore 507/508 and spatial nodes 509-514, 61 links, 36 active nodes; node 506 `image_load_cap=1`, node 20 `skip_first_images=1`, node 507 `multiplier=8 remainder=1`, node 43 `noise_seed=744424747691511` with `control_after_generate=fixed`, `ImagePadKJ` 513 `edge_pixel` target width/height |
| `ltx_propagate_api.json` | ComfyUI API workflow | 9,930 | `3b6988cfb0e794b4d0a979d9700619dd2a6aa99a04689edbc63b3a956cf0b7af` | flattened API graph of the 36 active nodes: `POST /prompt` payload; fixed numeric seed; corrected loader counters; temporal pad/restore 507/508 and spatial math/pad/crop 509-514 wired into guide/length/audio/output paths; the only output node is `SaveImage` 48 after restore |
| `ltx_propagate.py` | Python wrapper | 45,871 | `11ece7ccd136656b9c04979164e4127f50d966621f2952d6bb4793d1228b73a0` | standard-library ComfyUI API runner: validates the 36-node graph, counters, temporal pad multiplier/remainder 8/1, restore link, spatial expressions and pad/crop wiring, seed, models and class names; four presets `minimax_seedvr`, `minimax_qwen`, `qwen_seedvr`, `qwen_qwen`; sets only the two directories and output prefix; waits in `/history`, downloads every node-48 image, validates 8-bit RGB/RGBA and exact first-frame dimensions, writes `frame_NNN.png` atomically, prunes server temporaries, rejects a wrong restored frame count (`1 + post-skip frames`) |
| `test_ltx_propagate.py` | Python unittest | 18,425 | `daa9a0f8b4957e7dfdc13a05b6c05b397f2407622c9e72ac011cfa555fab89b7` | **17 tests OK** — graph contract, loader counter tamper traps, seed trap, length/audio wiring traps, temporal pad/restore and spatial pad/crop wiring tamper traps, human/API corrections, first-frame/second-rest selection, nested paths, host-to-Comfy path mapping, temporal pad formula 12->17->12 and grid 1..99, spatial ceil/floor formula, scenario resolution including `qwen_qwen` and PNG contract |

Both JSON files are the operator's attachment with the ordered corrections:
node 506 `image_load_cap` 0 → 1, node 20 `skip_first_images` 0 → 1, human node
43 `control_after_generate` `randomize` → `fixed`, and seed
`744424747691511` in both representations; W43.23 added the LayerStyle temporal
pad (node 507) and restore (node 508); W43.25 added the spatial math/pad/crop
nodes 509-514 to both graphs.  The API file is the 36 active nodes of the human
graph; nodes 53/54 are UI-only disabled branches.
The prompt at node 10 and the negative at node 11 are kept exactly as supplied.
The template prefix at node 48 is `ltx/ltx_tyrus_pclean1_s20261223`; the wrapper
overrides it per job and removes the temporary outputs afterwards.

## The models used and their licences

| model | file in the workflow | role | installed size (measured) | source | licence |
|---|---|---|---:|---|---|
| LTX-2.5 22B distilled transformer | `ltx-2.5-22b-distilled-transformer-comfy-int8-convrot.safetensors` | UNET / diffusion generator; fixed 8-step schedule, CFG 1 (node 1) | 21,504,034,224 B | <https://huggingface.co/Lightricks/LTX-2.5> (`diffusion_models/`); original model release by Lightricks | **LTX-2.x Community License Agreement** (HF repository card `ltx-2.x-community-license-agreement`; license date 2026-08-11, as amended 2026-11-11) |
| LTX Ripple v1.1 First-Frame-All-Frames IC-LoRA | `LTX/LTX25_Ripple_v11.safetensors` | IC-LoRA adapter for first-frame edit propagation through the video; node 2 strength 1.35, the model card's recommended strength | 654,443,392 B | <https://huggingface.co/WepeNerd/LTX-Ripple> (third-party model by WepeNerd, designed for LTX-2.5) | **LTX-2.x Community License Agreement** (the model card calls it an LTX-2.x derivative and distributes it under `LICENSE-2_x`; it also points to the LTX Acceptable Use Policy) |
| LTX-2.5 Gemma 4 12B projected text encoder | `gemma4-12b-with-proj-ltx-2.5-comfy-int8-convrot.safetensors` | text encoder + LTX-2.5 projections for nodes 10/11; node 4 `CLIPLoader` type `ltxv` | 15,372,969,374 B | <https://huggingface.co/Lightricks/LTX-2.5> (`text_encoders/`); upstream base <https://huggingface.co/google/gemma-4-12B> (Apache-2.0) | file as distributed by Lightricks is **LTX-2.x Community License Agreement**; a reply in discussion 116 on Lightricks/LTX-2.5 states the combined checkpoint is not Apache-2.0 despite the Apache-2.0 upstream repository |
| LTX-2.5 Video VAE (conv, bf16) | `ltx-2.5-video-vae-conv-bf16.safetensors` | video latent encoder/decoder; node 5; temporal scale factor 8; Conv VAE is the faster/lighter variant | 1,452,269,922 B | <https://huggingface.co/Lightricks/LTX-2.5> (`vae/`) | **LTX-2.x Community License Agreement** |
| LTX-2.5 Audio VAE (bf16) | `ltx-2.5-audio-vae-bf16.safetensors` | audio latent encoder/decoder for the joint AV latent; node 6 and node 32 `LTXVEmptyLatentAudio` | 364,866,540 B | <https://huggingface.co/Lightricks/LTX-2.5> (`vae/`) | **LTX-2.x Community License Agreement** |

The LTX licence text is at
<https://github.com/Lightricks/LTX-2/blob/main/LICENSE-2_x> and the licensing
page is <https://ltx.io/model/license>.  The current text is the **LTX-2.x
Community License Agreement**, license date 11 August 2026, as amended 11
November 2026.  It permits use, copying, modification and distribution subject
to Attachment A / the Acceptable Use Policy; an Entity with annual revenue of
at least **US$10,000,000** (measured across the entity) needs a paid Commercial
Use Agreement with Lightricks for use of LTX-2.x and derivatives, while
commercial and production use under that threshold is free under the community
licence.  The LTX-2 code repository's Apache-2.0 heading applies to the code,
not to the weights; the Gemma 4 encoder file distributed inside
`Lightricks/LTX-2.5` follows the model repository's community licence (as the
reply in discussion 116 states, even though upstream `google/gemma-4-12B` is
Apache-2.0).  The Ripple LoRA is third-party, not a
Lightricks first-party file, but its model card declares the same LTX-2.x
Community License Agreement.  The workflow and this README are under the
MIT licence with attribution ([../../LICENSE](../../LICENSE)).  The weights
are installed separately on the
kit; they are not committed or redistributed here.

## The nodes and the software

The graph runs on a ComfyUI server (the kit's API base is
`http://127.0.0.1:8188`).  The 36 active nodes are:

* **Models:** `UNETLoader` 1 → `LoraLoaderModelOnly` 2 (Ripple LoRA 1.35) →
  `ModelAttentionBackend` 3 (`comfy kitchen attention`) → `CFGGuider` 40
  (`cfg=1`); `CLIPLoader` 4 (`type=ltxv`) → `CLIPTextEncode` 10 (positive) and
  11 (negative); `VAELoader` 5 (video VAE) and 6 (audio VAE).
* **Conditioning and guides:** `LTXVConditioning` 12 (`frame_rate` from
  `FloatConstant` 63 = 24) feeds node 31; `VHS_LoadImagesPath` 506 (first
  directory cap 1) and 20 (second directory skip 1) feed `ImageBatchMulti` 504;
  its combined batch feeds `LayerUtility: Pad Image Batch to 8n+1` 507
  (`multiplier=8`, `remainder=1`), which appends copies of the last frame at
  the tail to reach `8n+1` and returns `original_batch_length` on slot 1.
  The temporal-padded batch feeds `GetImageSize` 52 and `ImagePadKJ` 513
  (`edge_pixel`, target width/height from 509.1/510.1); `ImagePadKJ` 513 feeds
  the guide image of `LTXAddVideoICLoRAGuide` 31.  Node 31 uses `frame_idx=0`,
  `strength=1.0`, `latent_downscale_factor=1.0`, `crop=disabled` (stretch, no
  crop), no tiled encode and no streaming.  `ComfyMathExpression` 509/510
  compute `ceil(a / 32) * 32` on 52.0/52.1 (padded width/height), and 511/512
  compute `floor((a - b) / 2)` on (509.1, 52.0)/(510.1, 52.1) (centred crop
  x/y offsets).  `EmptyLTXVLatentVideo` 30 takes the spatial-padded
  width/height from 509.1/510.1, `length` from 52.2 (padded `batch_size`),
  batch 1 from node 64; `LTXVEmptyLatentAudio` 32 takes `frames_number` from
  52.2, `frame_rate` from node 63, batch 1 from node 64 and audio VAE from
  node 6; `LTXVConcatAVLatent` 33 joins the two latents.
* **Sampling/decoding:** `RandomNoise` 43 with seed `744424747691511` (human
  `control_after_generate=fixed`) → `SamplerCustomAdvanced` 44;
  `BasicScheduler` 41 (`simple`, steps 8, denoise 1) and `KSamplerSelect` 42
  (`euler`) also feed 44; `LTXVSeparateAVLatent` 45 → `LTXVCropGuides` 46 →
  `VAEDecode` 47 (video VAE 5) emits the padded pixel count → `ImageCrop` 514
  (`width`/`height` from 52.0/52.1, `x`/`y` from 511.1/512.1) restores the
  exact original dimensions → `LayerUtility: Restore Pad Image Batch` 508
  (`original_batch_length` from node 507.1) crops back to the original temporal
  count → `SaveImage` 48.  The human workflow also has
  the disabled side branch `CreateVideo` 54 (`fps` from node 63 = 24) →
  `SaveVideo` 53 (MKV); the API workflow omits it, and the wrapper reads only
  `SaveImage` 48's images.
* **Software and node packs:** core ComfyUI (`comfy_extras`, GPL-3.0) supplies
  `EmptyLTXVLatentVideo`, `LTXVConditioning`, `LTXVEmptyLatentAudio`,
  `LTXVConcatAVLatent`, `LTXVSeparateAVLatent`, `LTXVCropGuides`,
  `ModelAttentionBackend`, `CFGGuider`, `BasicScheduler`, `KSamplerSelect`,
  `RandomNoise`, `SamplerCustomAdvanced`, `VAEDecode`, `SaveImage`, the
  legacy `ImageCrop` 514, the `nodes_math.py` `ComfyMathExpression` 509-512
  node and the loader/text primitives.  `LTXAddVideoICLoRAGuide` 31 comes from
  <https://github.com/Lightricks/ComfyUI-LTXVideo>; its installed repository
  licence file is the **LTX-2 Community License Agreement** dated 5 January
  2026 (code licences of custom nodes are separate from the model-weight
  licence).  `VHS_LoadImagesPath` 20/506 comes from
  <https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite> (GPL-3.0),
  `ImageBatchMulti` 504 and `ImagePadKJ` 513 from
  <https://github.com/kijai/ComfyUI-KJNodes> (GPL-3.0), and
  `LayerUtility: Pad Image Batch to 8n+1` 507 / `LayerUtility:
  Restore Pad Image Batch` 508 from
  <https://github.com/chflame163/ComfyUI_LayerStyle> (**MIT License**,
  installed `LICENSE` copyright 2024 chflame163).  The server, the node packs
  and the model files are installed separately, not in this repository.

## How it is run

```sh
cd AssetsImprovementPipelines/ComfyUI/LTXPropagation
python3 test_ltx_propagate.py                         # 17 tests OK

python3 ltx_propagate.py --dry-run --member ACCEPT.WSA --scenario minimax_seedvr
python3 ltx_propagate.py --scenario minimax_seedvr --member ACCEPT.WSA \
    --force --retries 0 --frame-timeout 1800 --log <run.log>
```

The dry run validates the workflow and source layout without contacting the
server.  A real run requires an empty ComfyUI queue and the installed model
list; it sends the API graph, polls `/history/<prompt_id>`, downloads every
`SaveImage` 48 image, validates 8-bit RGB/RGBA and exact first-frame
dimensions, writes `frame_000.png`, `frame_001.png`, … atomically in the
output `<pack>/WSA/<member>/`, removes the temporary server outputs, and logs
`DONE scenario=... member=... frames=... bytes=... sec=... dims=...`.  Results
stay outside git on the work kit; `--out` can direct them to another directory.

## How it was used (measured)

The earlier unpadded graph (W43.21) was smoke-run on the three ordered
ACCEPT.WSA scenarios on 26.12.2026; the full batch was not started.  Each
scenario loaded first-directory cap 1 and second-directory skip 1 (11
subsequent frames) and wrote 9 PNG; all outputs were 8-bit RGB PNG at 704×480,
equal to the first frame dimensions; the queue was empty before and after each
job, and server temporaries were pruned:

| scenario | frames | bytes | run seconds | first-frame sha256 | outputs |
|---|---:|---:|---:|---|---|
| `minimax_seedvr` | 9 | 5,736,561 | 4.35 (first cold-load test 59.81) | `4ccd6e4d8518f74a22d568121092404dd5caf31888ec5e161c8bd05cb76d1fec` | `ltx_prop_minimax_seedvr/WSA/ACCEPT.WSA/frame_000..008.png` |
| `minimax_qwen` | 9 | 5,729,114 | 6.13 | `4ccd6e4d8518f74a22d568121092404dd5caf31888ec5e161c8bd05cb76d1fec` | `ltx_prop_minimax_qwen/WSA/ACCEPT.WSA/frame_000..008.png` |
| `qwen_seedvr` | 9 | 5,136,477 | 6.02 | `b443010b611f9df03a03db9bad07f37639eb654dd13c772eff88ce4c7f78e5de` | `ltx_prop_qwen_seedvr/WSA/ACCEPT.WSA/frame_000..008.png` |

Total historical test output: **27 PNG, 16,602,152 B**.  The test output
directories are on the work kit outside this repository; no output picture,
model file or game file is committed.  These are the unpadded W43.21 outputs.

After W43.23 added the LayerStyle pad/restore nodes, the first attempt on
26.12.2026 19:09:54 MSK failed at node 11 `CLIPTextEncode` with `VRAM grow
failed: 2013265920 bytes` because production Basalt held 23,564 of 24,455 MiB
(Basalt 20,648 MiB + Basalt vision 2,146 MiB; ComfyUI 666 MiB; free 473 MiB).
On the operator's order Basalt was stopped (rc 0, container `inactive`; GPU
694 MiB used, 23,343 MiB free) and ComfyUI was restarted through its compose
project (rc 0; API ready, queue `0 0`).  The three padded ACCEPT runs then
succeeded on 26.12.2026:

| scenario | frames | bytes | run seconds | first-frame sha256 | outputs |
|---|---:|---:|---:|---|---|
| `minimax_seedvr` | 12 | 7,810,793 | 59.11 | `4ccd6e4d8518f74a22d568121092404dd5caf31888ec5e161c8bd05cb76d1fec` | `ltx_prop_minimax_seedvr/WSA/ACCEPT.WSA/frame_000..011.png` |
| `minimax_qwen` | 12 | 7,820,519 | 8.28 | `4ccd6e4d8518f74a22d568121092404dd5caf31888ec5e161c8bd05cb76d1fec` | `ltx_prop_minimax_qwen/WSA/ACCEPT.WSA/frame_000..011.png` |
| `qwen_seedvr` | 12 | 7,048,353 | 8.25 | `b443010b611f9df03a03db9bad07f37639eb654dd13c772eff88ce4c7f78e5de` | `ltx_prop_qwen_seedvr/WSA/ACCEPT.WSA/frame_000..011.png` |

Padded total: **36 PNG, 22,679,665 B**, names `frame_000..frame_011`, all
8-bit RGB 704×480; each job pruned 12 server temporaries (prefix
`ltx_prop_tmp_*`) and the queue was `0 0` afterwards; server leftovers `0`.
The three execution logs are on the work kit under
`ltx_prop_tools/test_pad17_{minimax_seedvr,minimax_qwen,qwen_seedvr}.log`.
The full 298-member WSA batch had not been run before W43.25.  After the W43.25
spatial fix (nodes 509-514), the three full 298-member runs measured:

- `minimax_seedvr` (first `minimax_ltx_x4`, later `AssetsImproved`): launched
  26.12.2026 **17:20:02 UTC / 20:20:02 MSK** (PID 532762, log
  `ltx_prop_tools/full_minimax_seedvr_v2.log`), `--force --retries 1
  --frame-timeout 3600`, completed 21:25:32 MSK: **298 produced, 0 skipped,
  0 failed, 5,372,635,989 B, 3,930.4 s**;
- `minimax_qwen` (first `minimax_ltx_x4`, later `qwen21_x4`): launched
  26.12.2026 **19:34:38 UTC / 22:34:38 MSK** (PID 1506167, log
  `ltx_prop_tools/full_minimax_qwen.log`), same flags, completed 23:39:11 MSK:
  **298 produced, 0 skipped, 0 failed, 5,371,915,532 B, 3,872.6 s**;
- `qwen_qwen` (first `qwen21_x4`, later `qwen21_x4`, cap 1 then skip first):
  launched 26.12.2026 **21:05:47 UTC / 27.12.2026 00:05:47 MSK** (PID 499554,
  log `ltx_prop_tools/full_qwen_qwen.log`), same flags, `--force`; snapshot at
  00:06:18 MSK: 2 done, 0 failed (`BARRIER.WSA` 54 frames 640×460, 5,956,958 B,
  12.69 s); still running, final receipt pending.  Output pack is
  `/home/vaskes/lolbuild/lolbuild/ltx_prop_qwen_qwen/WSA/<member>/frame_NNN.png`.

The earlier temporal-only attempt started at 19:40:24 MSK and aborted at
`COMPASSE.WSA` after 31 produced, 1 skipped and 3 failed members (391.2 s) with
`output size 128x96 != first-frame size 128x112`, which exposed the missing
spatial pad.  The output PNG metadata of `frame_000.png` shows nodes `507
LayerUtility: Pad Image Batch to 8n+1`, `508 LayerUtility: Restore Pad Image
Batch`, `513 ImagePadKJ`, `514 ImageCrop`, `node 30 width ["509", 1]`, and
`node 48 images ["508", 0]`.

## Files outside the repository

The ComfyUI server, the LTX/ComfyUI node packs, the model weights and the
source/output pack directories of the smoke runs are installed on the work kit
and stay outside this repository.  The repository holds the two workflow JSON
files, the wrapper, its tests, this README and the row in the pipelines index —
the card and the receipt, not the weights and not the pictures.
