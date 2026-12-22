# MiniMax H3 Image i2i — the first-frame edit stage before the LTX propagation workflow

> **STATUS: EXPERIMENTAL — workflow + card; community-licensed weights with
> territorial and commercial conditions.**
> This folder holds the human ComfyUI workflow and its flattened API equivalent
> for a single-image MiniMax H3 Image edit over a factor-4 (SeedVR2
> `AssetsImproved`) WSA frame.  The weights are not in this repository; the
> diffusion model, VAE and text encoder are under the MiniMax-H3-Image and
> MiniMax H3 community licence agreements (see [The licences](#the-licences)).
> The pipeline needs a running ComfyUI server with the models installed
> separately.  No picture, no model and no game file is committed here.

## The basis

> **Operator ruling.** "Intended use: first frame of WSA sequence improvement
> for LTX propagation workflow. Full sequence regeneration EXTREMELY hardware
> consuming (~1 min for 1 frame on RTX5090 class hardware. And produced results
> have a lot of deviations each frame (colors, lights, etc)."

The intended product of this workflow is **one** improved picture: the first
frame of a WSA sequence, which then serves as the reference for the LTX
propagation workflow.  Regenerating a whole WSA sequence frame by frame with
this image-edit stage is not the intended path: the operator measured about a
minute per frame on an RTX 5090-class GPU, and the independently produced
frames deviate in colours, lighting and other properties from one another.
The first frame therefore has to be improved once; the rest of the sequence is
left to the propagation stage.  Complete scene regeneration is a different
workflow (`ref2va`); this folder is the single-frame image edit used to prepare
the first frame for LTX propagation.

## What this is

MiniMax H3 Image is a unified text-to-image and image-editing diffusion model
with a native canvas of about 16 megapixels (effective working range about
4 MP to 20 MP), distilled to 6 sampling steps at CFG 1.  This workflow edits
one already upscaled x4 WSA frame, not the original 1x pack.  It upscales the
input to a 16 MP edit canvas, lets the prompt enhancer rewrite the user
instruction into an `expanded_caption`, runs the 6-step diffusion edit at the
16 MP canvas, resizes the generated picture back to the source dimensions with
`ImageResizeKJv2` (`area`, `keep_proportion=resize`), reattaches the source
alpha with `JoinImageWithAlpha`, and writes a PNG with `SaveImageAdvanced`.

The folder has the two operator workflow files:

| file | format | bytes | sha256 | what it is |
|---|---|---:|---|---|
| `minimax_h3_i2i.json` | ComfyUI UI workflow (human) | 116,636 | `33dc06feeb30e6d9a42e2a6d02a251246a5b40aef0e849b36ed4279655d14569` | the human workflow: 25 logical nodes + 4 `MarkdownNote` notes (node ids 27, 28, 55, 59), 34 links, last node 68, last link 104; no subgraph; no image-scale or raw-save side branch |
| `minimax_h3_i2i_api.json` | ComfyUI API workflow | 46,020 | `4789143dd6b4fd4fab098a8de499f2234be9021252be97453e550ba74b8c26c5` | flattened API graph of the same 25 nodes, node ids 29..68; `POST /prompt` payload |

The human file is the operator's attachment unchanged; the API file is the
operator's API attachment unchanged.  The API graph was checked node by node
against the human graph: 25 of 25 logical nodes and all active links match, and
the four `MarkdownNote` entries are UI-only.  The template's placeholder input
is `frame_000.png`; a runner sets the real source frame path per job.

## The models used and their licences

| model | file in the workflow | role | source | licence |
|---|---|---|---|---|
| MiniMax H3 Image diffusion transformer | `minimax_i2i/minimax_h3_image_pruned_int8_convrot.safetensors` (21 GB, as listed in the workflow's Model Links note) | the image-edit generator (UNET), 6 steps, cfg 1, euler/simple, seed 6912467726990 | <https://huggingface.co/Comfy-Org/MiniMax-H3-Image> (`diffusion_models/`); original <https://huggingface.co/MiniMaxAI/MiniMax-H3-Image> | **MiniMax-H3-Image Community License Agreement** (2026-11-10): non-exclusive, non-transferable, royalty-free licence limited to the Applicable Territory; separate written authorisation for >1M USD annual revenue or hosted service; see [The licences](#the-licences) |
| Qwen3-VL 32B MiniMax H3 text encoder | `minimax_i2i/qwen3vl_32b_minimax_h3_int8_convrot.safetensors` (25.28 GB as listed) | main text/image conditioning for `MiniMaxH3ImageConditioning` 32 (`CLIPLoader` 30, `type=minimax`) | repackaged file in <https://huggingface.co/Comfy-Org/MiniMax-H3> (`text_encoders/`); upstream <https://huggingface.co/Qwen/Qwen3-VL-32B-Instruct> | upstream model Apache-2.0; the Comfy-Org/MiniMax-H3 repository card is marked `minimax-h3-community-license-agreement` (a separate MiniMax H3 agreement; not the H3-Image agreement) |
| MiniMax H3 Image VAE | `minimax_i2i/minimax_h3_image_vae_fp16.safetensors` (1.17 GB as listed) | encodes the reference image to latents and decodes the generated latent | <https://huggingface.co/Comfy-Org/MiniMax-H3-Image> (`vae/`); original <https://huggingface.co/MiniMaxAI/MiniMax-H3-Image> | MiniMax-H3-Image Community License Agreement (2026-11-10) |
| Qwen3.5 9B prompt enhancer | `minimax_i2i/qwen3.5_9b_w4a8_gptq.safetensors` (6.84 GB as listed) | `TextGenerateV2` 34 rewrites the short user instruction into the expanded edit caption (thinking on, max length 8196, sampling seed 0) | repackaged file in <https://huggingface.co/Comfy-Org/Qwen3.5> (`text_encoders/`); upstream <https://huggingface.co/Qwen/Qwen3.5-9B> | **Apache-2.0** on both the Comfy-Org/Qwen3.5 repository card and the upstream model |

The template's Model Links note identifies the official optional
`MiniMax-H3-Image-PE` prompt expander (derived from Qwen3.8-27B under the
H3-Image agreement) and notes that this workflow uses Qwen3.5 9B instead.  The
official PE model is not selected by either attachment and is not in this
repository.  Model weights are installed on the kit separately; the workflow
uses the `minimax_i2i/` folder names as installed on that server.

## Intended use and limits

1. **One frame per WSA member.**  Run one edit for the first frame
   (`frame_000`) of a WSA sequence; its output is the improved first frame for
   the LTX propagation workflow.  This is the operator's intended use.
2. **Do not use it as a full-sequence frame-by-frame regenerator.**  The
   original operator measurement is ~1 minute for one frame on RTX 5090-class
   hardware, and the independently regenerated frames show many deviations in
   colours, lights and other properties.  Those numbers and that result are the
   reason the workflow is confined to the first frame.
3. **No temporal guide in this folder.**  There is one image input
   (`LoadImage` 45 -> `ResizeImageMaskNode` 56/48 -> `images.image_1` in both
   `MiniMaxH3ImageConditioning` 32 and `TextGenerateV2` 34).  There is no
   optical-flow node, no deflicker, and no second reference image in either
   attachment.  Sequence continuity after the first frame belongs to the LTX
   propagation stage; the frame-by-frame optical-guide experiment is the
   separate Qwen Image 2.1 folder `../QwenImage21/`.
4. **16 MP edit canvas.**  `ResizeImageMaskNode` 56 uses `scale total pixels`
   at 16 megapixels with `area`; 48 snaps the size to a multiple of 32 with
   `area`; `GetImageSize` 50 feeds the actual width/height to conditioning 32.
   The workflow note says the effective range is about 4..20 MP and that
   dropping the pixel value to 4 MP gives a faster, smaller run.  The final
   image is resized back to the source frame dimensions by `ImageResizeKJv2` 65
   (width/height from `GetImageSize` 66 of the source 45), and the source alpha
   mask 45.1 is reattached by `JoinImageWithAlpha` 68.
5. **Sampling settings are fixed by the checkpoint.**  KSampler 38 uses seed
   `6912467726990`, steps 6, cfg 1, sampler `euler`, scheduler `simple`, denoise
   1; the negative is `ConditioningZeroOut` 33.  The user prompt 43 is
   `Enhance the quality of <Picture 1> into a clean, sharp, high-detail version
   of this single frame, removing blur and compression noise. Keep the style,
   composition, colors, lighting and all objects exactly as in <Picture 1>; do
   not add, remove or rearrange anything.`  `Boolean (Enable PE?)` 61 is on;
   switch 41 selects the expanded caption 44 rather than the raw fallback 43.

## The nodes and the software

The workflow runs on a ComfyUI server (the kit server is `http://127.0.0.1:8188`).
The node classes belong to ComfyUI core / `comfy_extras` (`MiniMaxH3ImageConditioning`
`comfy_extras.nodes_minimax_h3`, `ResizeImageMaskNode`
`comfy_extras.nodes_post_processing`, `TextGenerateV2` `comfy_extras.nodes_textgen`,
`JsonExtractString`/`StringReplace` `comfy_extras.nodes_string`,
`PrimitiveBoolean` `comfy_extras.nodes_primitive`, `SaveImageAdvanced`
`comfy_extras.nodes_images`, plus `LoadImage`, `GetImageSize`, `VAEDecode`,
`KSampler`, `ConditioningZeroOut`, `JoinImageWithAlpha`, `PrimitiveStringMultiline`,
`PreviewAny`, `ComfySwitchNode`), except `ImageResizeKJv2` 65 which comes from
the custom node pack <https://github.com/kijai/ComfyUI-KJNodes>.

* **Models group:** `UNETLoader` 29, `CLIPLoader` 30 (`qwen3vl` 32B, type
  `minimax`), `VAELoader` 31, and `CLIPLoader` 35 (`qwen3.5_9b`, type
  `minimax`) for the prompt enhancer.
* **Conditioning:** `MiniMaxH3ImageConditioning` 32 takes clip 30, prompt 37,
  width/height from 50, vae 31 and `images.image_1` from 48; it outputs the
  positive conditioning and the latent.  `ConditioningZeroOut` 33 makes the
  negative branch.
* **Sampling/decoding:** `KSampler` 38 (model 29, positive 32, negative 33,
  latent 32.1) -> `VAEDecode` 42 (vae 31) -> `ImageResizeKJv2` 65
  (`area`, `keep_proportion=resize`, `divisible_by=0`, device `gpu`, image 42,
  width/height from `GetImageSize` 66 of 45) -> `JoinImageWithAlpha` 68 (alpha
  45.1) -> `SaveImageAdvanced` 67 (prefix `ComfyUI`, PNG, 8-bit, sRGB,
  `format.channels=auto`).
* **Prompt enhancer:** `TextGenerateV2` 34 (clip 35, `images.image1` 48,
  system prompt 36, `max_length=8196`, `thinking=true`,
  `use_default_template=true`, `mtp=auto`, sampling mode on, temperature 1,
  top_k 20, top_p 0.95, min_p 0, repetition_penalty 1, presence_penalty 0,
  `sampling_mode.seed=0`).  Its generated text feeds `JsonExtractString` 44
  with key `expanded_caption`; `ComfySwitchNode` 41 (switch 61 true) passes the
  extracted text to `PreviewAny` 37, which is the prompt of conditioning 32.
  The fallback branch `on_false` is the raw prompt 43.
* **Prompt plumbing:** `PrimitiveStringMultiline` 39 supplies the long task
  prompt (reference-conditioned caption rewriting); `StringReplace` 40 replaces
  `{input text}` with the user instruction 43; the result is the prompt of
  `TextGenerateV2` 34.  `PrimitiveStringMultiline` 43 holds the user
  instruction.  The system prompt 36 asks for the generated JSON object; the
  graph extracts `expanded_caption` from it exactly as attached.
* **Inputs and output:** `LoadImage` 45 reads the source x4 PNG (placeholder
  `frame_000.png` in the template); its IMAGE feeds 56->48->32/34, and its MASK
  alpha feeds 68.1.  There is no raw `SaveImage` side branch; `SaveImageAdvanced`
  67 is the only output node.  The API file has 25 nodes; the human file adds
  only four MarkdownNote entries: 27 (`Note: size and Referencen Images`), 28
  (`Model Links`), 55 (`Note: PE model`), 59 (`Note`).

## How it was used (measured)

An earlier companion MiniMax H3 image edit API graph with the same model,
prompt, 6-step sampler and 16 MP canvas — seed `1030863901444497`, an extra
raw `SaveImage` 9 / `ImageScale` 64 branch, `pad_edge` in 65 and the older
placeholder — was run over the 12 ACCEPT.WSA x4 frames on 22.12.2026 on the
kit's ComfyUI GPU server.  It produced 12/12 final PNGs, 0 failed; all were
704×480 RGBA and matched the source dimensions and alpha path; final bytes
summed to 8,276,321 B; the full pass took 1,242.6 s wall time (one frame was
produced by the pilot run; 11 frames were produced in the full pass, average
112.92 s per produced frame); 22 intermediate 16 MP PNGs (raw and temporary
final copies) were unlinked after the final downloads.  That is a receipt of
the class/behaviour of the model on ACCEPT, not a benchmark of the exact new
attachment seed `6912467726990`: the new `minimax_h3_i2i.json` /
`minimax_h3_i2i_api.json` pair in this folder has 25 nodes and node 65 reads
decoded image 42 directly with `keep_proportion=resize`, and it has not been
re-run for this card.  No output picture, model file or game data is in this
repository; output stays in a separate work directory outside git.

The full-sequence constraint from the operator is the operative measurement
for this stage: about 1 minute per frame on RTX 5090-class hardware, with many
deviations between independently produced frames (colours, lights, etc.).  The
first frame is what this workflow is for; the LTX propagation stage carries the
rest of the sequence.

## The licences

The model licences are the terms published for the source models, and this
table is a factual pointer to the official texts, not legal advice.  The
MiniMax-H3-Image licence is **not** an open-source permissive licence: it is a
limited community licence with a territorial grant and commercial conditions.

| what | licence | note |
|---|---|---|
| MiniMax-H3-Image UNET + VAE model weights | **MiniMax-H3-Image Community License Agreement** (release/licence date 2026-11-10) — <https://huggingface.co/MiniMaxAI/MiniMax-H3-Image/blob/main/LICENSE>; Comfy-Org repack card <https://huggingface.co/Comfy-Org/MiniMax-H3-Image> | The grant is limited to the **Applicable Territory = worldwide excluding the European Union, the United Kingdom, the Republic of Korea and the United States of America**.  Inside that territory it is non-exclusive, non-transferable, royalty-free and limited.  Section IV requires separate prior written authorisation from MiniMax via <https://platform.minimax.io/console/license> if the annualised revenue of you and/or your affiliates exceeds **1 Million USD**, or if you provide a **Hosted Service** to third parties; commercial products must prominently display “MiniMax-H3-Image”; distribution retains the agreement/NOTICE and modified-file notices; Section V forbids use outside the Applicable Territory and forbids using the works or outputs to improve any other AI model; MiniMax claims no rights over outputs but users remain responsible for them; the Acceptable Use Policy applies. |
| Qwen3-VL 32B MiniMax H3 text encoder file | the repackaged file is in the Comfy-Org/MiniMax-H3 repository whose model card is `minimax-h3-community-license-agreement` (**MiniMax H3 Community License Agreement**, dated 2026-08-02, separate from the H3-Image agreement): <https://huggingface.co/MiniMaxAI/MiniMax-H3/blob/main/LICENSE>; upstream <https://huggingface.co/Qwen/Qwen3-VL-32B-Instruct> | Upstream Qwen3-VL-32B-Instruct weights are **Apache-2.0**.  The Comfy-Org/MiniMax-H3 file is a MiniMax H3 component distributed under the H3 community card; its territory is the same four excluded jurisdictions and the commercial terms differ from the H3-Image licence — read the official H3 licence before use. |
| Qwen3.5 9B prompt-enhancer file | **Apache-2.0**: Comfy-Org/Qwen3.5 card <https://huggingface.co/Comfy-Org/Qwen3.5>; upstream Qwen3.5-9B <https://huggingface.co/Qwen/Qwen3.5-9B> | Repackaged GPTQ file for ComfyUI; upstream licence file <https://huggingface.co/Qwen/Qwen3.5-9B/blob/main/LICENSE>.  This is the model selected by both attachments for `TextGenerateV2`; it is not the optional official H3-Image-PE checkpoint. |
| official MiniMax-H3-Image-PE (not used here) | part of MiniMax-H3-Image and under the MiniMax-H3-Image Community License Agreement; derived from Qwen3.8-27B Apache-2.0 — <https://huggingface.co/MiniMaxAI/MiniMax-H3-Image-PE> | The workflow's note names it as the official PE model; neither attachment loads it.  This repository ships no weights. |
| the workflow JSON files and this README | **GPL-3.0** | this repository's own code and documentation |
| ComfyUI core and `comfy_extras` nodes | **GPL-3.0** | installed separately on the server, not in this repository |
| kijai/ComfyUI-KJNodes (`ImageResizeKJv2`) | **GPL-3.0** | installed separately; not in this repository |
| the game and its assets | not in this repository | no game file, archive, ISO, picture or save is committed here |

The MiniMax H3 Image agreement names Nanonoble Pte. Ltd. as MiniMax, defines
the Excluded Territories as the EU, the UK, the Republic of Korea and the USA,
and states that use, reproduction, modification, distribution or display of
the works or their outputs outside the Applicable Territory is not authorised.
Anyone in an excluded territory can contact MiniMax about a separate licence.
The licence text is the authoritative source; the summary above is only a
pointer to its terms.

## Files outside the repository

The ComfyUI server, the four model files, the Qwen prompt-enhancer and the
optional node pack are installed separately on the kit, not in this
repository.  The repository holds only the two workflow files, this `README.md`
and the row in the pipelines index — the receipt, not the weights and not the
pictures.  The x4 source frames and the improved first-frame outputs stay in
the work directories outside git.
