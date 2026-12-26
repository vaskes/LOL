# LTX-2.5 Ripple propagation — the first-frame edit propagated through a WSA sequence

> **STATUS: EXPERIMENTAL — workflows, wrapper and 13 tests; community-licensed
> LTX-2.5 weights plus a third-party Ripple IC-LoRA; ACCEPT.WSA smoke only.**
> This folder holds the human ComfyUI workflow and its API equivalent for the
> LTX-2.5 IC-LoRA propagation stage, and the Python wrapper that runs it on two
> directories.  The weights are not in this repository; the LTX-2.5 model stack
> and the LTX Ripple LoRA are under the **LTX-2.x Community License Agreement**
> (see [The licences](#the-licences)).  The pipeline needs a running ComfyUI
> server with the models installed separately.  No picture, no model and no game
> file is committed here.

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

The operator's attachment had both counters at zero: node 20 loaded the second
directory from its first frame (`skip_first_images=0`) and node 506 loaded the
whole first directory (`image_load_cap=0`).  The correction is exactly the
two-directory rule above; node 506's `frame_count` output is not wired, while
node 20's `frame_count` output feeds the latent length (node 30) and the audio
latent frame count (node 32).  The human workflow keeps the two video-save
nodes 53 (`SaveVideo`) and 54 (`CreateVideo`) disabled (`mode=4`); the API file
contains the 28 active nodes only.

The wrapper's three presets (all operate on one WSA member at a time when
`--member` is given):

| preset | directory 1 — first frame only | directory 2 — subsequent frames | output pack |
|---|---|---|---|
| `minimax_seedvr` | `minimax_ltx_x4` | `AssetsImproved` (SeedVR2 factor 4) | `ltx_prop_minimax_seedvr` |
| `minimax_qwen` | `minimax_ltx_x4` | `qwen21_x4` | `ltx_prop_minimax_qwen` |
| `qwen_seedvr` | `qwen21_x4` | `AssetsImproved` (SeedVR2 factor 4) | `ltx_prop_qwen_seedvr` |

`--first-dir` and `--second-dir` override the preset; `--out` sets the output
pack root.  Without `--member`, `--dry-run` discovers common WSA members for a
later batch; the full batch has **not** been ordered or run.  The wrapper sets
only node 506's directory, node 20's directory and node 48's filename prefix
per job; the graph keeps its length/audio wiring, sampler settings and fixed
seed.  A member with 12 source frames gives **9 output frames** by the LTX grid
rule explained below; this is not a wrapper loss.

## The frame-count finding: 12 input frames -> 9 output frames (LTX 8n+1 rule)

The 12-frame ACCEPT.WSA tests produced 9 frames in every scenario.  The cause
was investigated in the active graph code; it is **the LTX-2.5 temporal grid,
not a wrapper slice**:

1. `LTXAddVideoICLoRAGuide` (`ComfyUI-LTXVideo/iclora.py`) reads the temporal
   scale factor from the Video VAE `downscale_index_formula` (8 for this VAE).
   It computes the guide length as
   `num_frames_to_keep = ((image.shape[0] - 1) // time_scale_factor) * time_scale_factor + 1`
   and encodes only `images[:num_frames_to_keep]`.  With the combined batch of
   12 images (1 first-directory frame + 11 subsequent frames), `12 -> ((12-1)//8)*8+1 = 9`;
   the last three combined frames are not passed to the guide.  In the ACCEPT
   sequence those are directory-2 `frame_009.png`, `frame_010.png` and
   `frame_011.png`; the guide covers the edited first frame plus subsequent
   frames `frame_001.png` … `frame_008.png`.
2. `EmptyLTXVLatentVideo` builds a latent of
   `((length - 1) // 8) + 1` latent frames.  Node 30 `length` is wired to node
   20's `frame_count`; `VHS_LoadImagesPath` returns the post-skip frame count
   (12 files after `skip_first_images=1` -> 11), so the latent is
   `((11-1)//8)+1 = 2` frames.  A length of 12 would also give 2 latent
   frames — there is no off-by-one that accounts for the missing three frames.
3. The Video VAE decodes 2 latent frames into `(2-1)*8+1 = 9` pixel frames.
   Sampling, `LTXVSeparateAVLatent`, `LTXVCropGuides`, `VAEDecode` and
   `SaveImage` 48 therefore expose exactly 9 images.

`ltx_propagate.py` downloads every image returned for output node 48 in sorted
order, validates all of them, and writes all of them; it asserts
`expected_ltx_frames(second_loaded) = 9` for `second_loaded=11` and fails on
any other count.  The measured receipt is 9 PNG per scenario, all 704×480 RGB,
27 PNG in total.  A future 12-frame output cannot be obtained by changing the
length to 12 or by expecting a different count in the wrapper: LTX produces
frames on the `8n+1` grid (1, 9, 17, 25, …); the next grid window above 12 is
17, and a 12-frame product would need an explicit 17-frame generation window
plus a deliberate crop of the tail (and guide design for the full sequence).
That path is **not implemented, not measured and not ordered** in this wave.

## The files

| file | format | bytes | sha256 | what it is |
|---|---|---:|---|---|
| `ltx_propagate.json` | ComfyUI UI workflow (human) | 32,789 | `cb97440c38afa149facd9477560779b6b46d802a1101a6849cbd164f187f61c1` | the human workflow: 30 nodes including disabled `SaveVideo` 53 and `CreateVideo` 54, 44 links, 28 active nodes; node 506 `image_load_cap=1`, node 20 `skip_first_images=1`, node 43 `noise_seed=744424747691511` with `control_after_generate=fixed` |
| `ltx_propagate_api.json` | ComfyUI API workflow | 7,543 | `1ec1273441952ed767093069a6cf3d33152a935ba83f437bec08ab379fa78ae8` | flattened API graph of the 28 active nodes: `POST /prompt` payload; fixed numeric seed; the two corrected loader counters; the only output node is `SaveImage` 48 |
| `ltx_propagate.py` | Python wrapper | 40,738 | `4b19393a670c19a8c12a0895eb23c5a77fb8e86dd4dba7c4d11834475ba1383a` | standard-library ComfyUI API runner: validates the 28-node graph, counters, seed, models and class names; sets only the two directories and output prefix; waits in `/history`, downloads every node-48 image, validates 8-bit RGB/RGBA and exact first-frame dimensions, writes `frame_NNN.png` atomically, prunes server temporaries, rejects a wrong frame count |
| `test_ltx_propagate.py` | Python unittest | 10,264 | `50b7438432d064f5c59bd0d5b8b4a6e8e3585479ce4e0ed095015a6e22b49241` | **13 tests OK** — graph contract, loader counter tamper traps, seed trap, length/audio wiring traps, human/API counter corrections, first-frame/second-rest selection, nested paths, host-to-Comfy path mapping, LTX 8n+1 frame formula (`11->9`, `12->9`, `17->17`), scenario resolution and PNG contract |

Both JSON files are the operator's attachment with the ordered corrections:
node 506 `image_load_cap` 0 → 1, node 20 `skip_first_images` 0 → 1, human node
43 `control_after_generate` `randomize` → `fixed`, and seed
`744424747691511` in both representations.  The API file is the 28 active
nodes of the human graph; nodes 53/54 are UI-only disabled branches.  The
prompt at node 10 and the negative at node 11 are kept exactly as supplied.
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
Community License Agreement.  The workflow and this README are under this
repository's GPL-3.0 licence.  The weights are installed separately on the
kit; they are not committed or redistributed here.

## The nodes and the software

The graph runs on a ComfyUI server (the kit's API base is
`http://127.0.0.1:8188`).  The 28 active nodes are:

* **Models:** `UNETLoader` 1 → `LoraLoaderModelOnly` 2 (Ripple LoRA 1.35) →
  `ModelAttentionBackend` 3 (`comfy kitchen attention`) → `CFGGuider` 40
  (`cfg=1`); `CLIPLoader` 4 (`type=ltxv`) → `CLIPTextEncode` 10 (positive) and
  11 (negative); `VAELoader` 5 (video VAE) and 6 (audio VAE).
* **Conditioning and guides:** `LTXVConditioning` 12 (`frame_rate` from
  `FloatConstant` 63 = 24) feeds node 31; `VHS_LoadImagesPath` 506 (first
  directory cap 1) and 20 (second directory skip 1) feed `ImageBatchMulti` 504,
  whose batch feeds `GetImageSize` 52 and the guide image of
  `LTXAddVideoICLoRAGuide` 31.  Node 31 uses `frame_idx=0`, `strength=1.0`,
  `latent_downscale_factor=1.0`, `crop=disabled` (stretch, no crop), no tiled
  encode and no streaming.  `EmptyLTXVLatentVideo` 30 takes width/height from
  `GetImageSize` 52, length from node 20's `frame_count`, batch 1 from node 64;
  `LTXVEmptyLatentAudio` 32 takes `frames_number` from node 20, `frame_rate`
  from node 63, batch 1 from node 64 and audio VAE from node 6;
  `LTXVConcatAVLatent` 33 joins the two latents.
* **Sampling/decoding:** `RandomNoise` 43 with seed `744424747691511` (human
  `control_after_generate=fixed`) → `SamplerCustomAdvanced` 44;
  `BasicScheduler` 41 (`simple`, steps 8, denoise 1) and `KSamplerSelect` 42
  (`euler`) also feed 44; `LTXVSeparateAVLatent` 45 → `LTXVCropGuides` 46 →
  `VAEDecode` 47 (video VAE 5) → `SaveImage` 48.  The human workflow also has
  the disabled side branch `CreateVideo` 54 (`fps` from node 63 = 24) →
  `SaveVideo` 53 (MKV); the API workflow omits it, and the wrapper reads only
  `SaveImage` 48's images.
* **Software and node packs:** core ComfyUI (`comfy_extras`, GPL-3.0) supplies
  `EmptyLTXVLatentVideo`, `LTXVConditioning`, `LTXVEmptyLatentAudio`,
  `LTXVConcatAVLatent`, `LTXVSeparateAVLatent`, `LTXVCropGuides`,
  `ModelAttentionBackend`, `CFGGuider`, `BasicScheduler`, `KSamplerSelect`,
  `RandomNoise`, `SamplerCustomAdvanced`, `VAEDecode`, `SaveImage` and the
  loader/text primitives.  `LTXAddVideoICLoRAGuide` 31 comes from
  <https://github.com/Lightricks/ComfyUI-LTXVideo>; its installed repository
  licence file is the **LTX-2 Community License Agreement** dated 5 January
  2026 (code licences of custom nodes are separate from the model-weight
  licence).  `VHS_LoadImagesPath` 20/506 comes from
  <https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite> (GPL-3.0), and
  `ImageBatchMulti` 504 from <https://github.com/kijai/ComfyUI-KJNodes>
  (GPL-3.0).  The server, the node packs and the model files are installed
  separately, not in this repository.

## How it is run

```sh
cd AssetsImprovementPipelines/LTXPropagation
python3 test_ltx_propagate.py                         # 13 tests OK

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

Only the three ordered ACCEPT.WSA smoke runs were executed on 26.12.2026; the
full batch was not started.  Each scenario loaded first-directory cap 1 and
second-directory skip 1 (11 subsequent frames) and wrote 9 PNG; all outputs
were 8-bit RGB PNG at 704×480, equal to the first frame dimensions; the queue
was empty before and after each job, and server temporaries were pruned:

| scenario | frames | bytes | run seconds | first-frame sha256 | outputs |
|---|---:|---:|---:|---|---|
| `minimax_seedvr` | 9 | 5,736,561 | 4.35 (first cold-load test 59.81) | `4ccd6e4d8518f74a22d568121092404dd5caf31888ec5e161c8bd05cb76d1fec` | `ltx_prop_minimax_seedvr/WSA/ACCEPT.WSA/frame_000..008.png` |
| `minimax_qwen` | 9 | 5,729,114 | 6.13 | `4ccd6e4d8518f74a22d568121092404dd5caf31888ec5e161c8bd05cb76d1fec` | `ltx_prop_minimax_qwen/WSA/ACCEPT.WSA/frame_000..008.png` |
| `qwen_seedvr` | 9 | 5,136,477 | 6.02 | `b443010b611f9df03a03db9bad07f37639eb654dd13c772eff88ce4c7f78e5de` | `ltx_prop_qwen_seedvr/WSA/ACCEPT.WSA/frame_000..008.png` |

Total test output: **27 PNG, 16,602,152 B**.  The test output directories are
on the work kit outside this repository; no output picture, model file or game
file is committed.  The full 298-member WSA batch has not been run; the 12→9
frame grid finding above is the operator's gate before any further propagation
work.

## Files outside the repository

The ComfyUI server, the LTX/ComfyUI node packs, the model weights and the
source/output pack directories of the smoke runs are installed on the work kit
and stay outside this repository.  The repository holds the two workflow JSON
files, the wrapper, its tests, this README and the row in the pipelines index —
the card and the receipt, not the weights and not the pictures.
