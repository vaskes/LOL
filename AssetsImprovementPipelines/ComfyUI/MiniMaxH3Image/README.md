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
16 MP canvas, resizes the generated picture to the **exact** source frame
width×height with `ImageResizeKJv2` (`area`, `keep_proportion=stretch`),
reattaches the source alpha with `JoinImageWithAlpha`, and writes a PNG with
`SaveImageAdvanced`.  `stretch` is the operator's correction of the original
attachment's `resize` choice: in KJNodes `resize` fits the generated aspect
inside the source box and produced smaller frames (measured 1112×792 → 1107×792
and 704×480 → 704×477), while `stretch` reaches exactly the source width×height
without padding or cropping (measured 1112×792 → 1112×792 and 704×480 →
704×480); the wrapper requires exact dimensions and fails on any mismatch.

The folder has the two operator workflow files and the pack wrapper with its
tests:

| file | format | bytes | sha256 | what it is |
|---|---|---:|---|---|
| `minimax_h3_i2i.json` | ComfyUI UI workflow (human) | 116,630 | `80ac41d4b924eab6bbc3bb89468af03ab2db5a988f9afab046ee3b8937ed5206` | the human workflow: 25 logical nodes + 4 `MarkdownNote` notes (node ids 27, 28, 55, 59), 34 links, last node 68, last link 104; no subgraph; no image-scale or raw-save side branch; KSampler 38 seed 6912467726990 with `control_after_generate=fixed`; node 65 `keep_proportion=stretch` (two operator corrections from the attachment) |
| `minimax_h3_i2i_api.json` | ComfyUI API workflow | 46,021 | `d4c00c2ed1605c3ea9e4a228a8540b5852f557f19f67c44968e444d70532959a` | flattened API graph of the same 25 nodes, node ids 29..68; `POST /prompt` payload, fixed numeric seed 6912467726990, node 65 `keep_proportion=stretch` |
| `minimax_ltx_x4.py` | Python wrapper | 41,237 | `6e5576eb4e48326dcc9343ea49ca499cffd0aa85d5d40323a7f95174a91af577` | builds the first-frame pack `minimax_ltx_x4` from `AssetsImproved` CPS and WSA with the API workflow; standard-library HTTP, state, resume, validation and pruning; rejects a non-fixed/randomise seed control, any seed other than 6912467726990, any keep_proportion other than `stretch` and any output size different from the source |
| `test_minimax_ltx_x4.py` | Python unittest | 10,276 | `5d0ba1e2d1c2a70054acf3c1e5a2ee04538be31c9dc2a55b10e556fc2c77d48f` | 11 unit tests: workflow validation/tamper traps, randomize-seed trap, `resize`/`pad_edge`/`crop` mode traps, human-vs-API graph, first-frame discovery with nested paths, exact-dimension PNG contract, state roundtrip |

Both files are the operator's attachments with ordered corrections.  Human
node 38 `control_after_generate` changed `randomize` → `fixed` in both widgets
representations, and human node 65 changed `keep_proportion` `resize` →
`stretch` (both widgets representations); API node 65 changed `resize` →
`stretch` and its numeric seed was already the fixed `6912467726990`.  The
seed `6912467726990` is now the same everywhere; the wrapper rejects any other
seed, a randomise control, any other keep_proportion mode and any final size
that differs from the source.  The API graph was checked node by node against
the human graph: 25 of 25 logical nodes and all active links match, and the
four `MarkdownNote` entries are UI-only.  The template's placeholder input is
`frame_000.png`; a runner sets the real source frame path per job.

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
   image is resized to the exact source frame width×height by `ImageResizeKJv2`
   65 (`keep_proportion=stretch`, width/height from `GetImageSize` 66 of the
   source 45), and the source alpha mask 45.1 is reattached by
   `JoinImageWithAlpha` 68; padding and cropping are not used and the output
   must equal the source dimensions.
5. **Sampling settings are fixed by the checkpoint.**  KSampler 38 uses seed
   `6912467726990`, steps 6, cfg 1, sampler `euler`, scheduler `simple`, denoise
   1; the negative is `ConditioningZeroOut` 33.  The seed is always fixed in
   the repository and in every wrapper run: human node 38
   `control_after_generate=fixed` (the attachment's `randomize` was corrected by
   operator order), API node 38 carries the numeric seed only, and the wrapper
   validator rejects any seed other than `6912467726990` or a non-fixed
   control.  The user prompt 43 is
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
  (`area`, `keep_proportion=stretch`, `divisible_by=0`, device `gpu`, image 42,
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
attachment seed `6912467726990`; the new `minimax_h3_i2i.json` /
`minimax_h3_i2i_api.json` pair has 25 nodes and node 65 reads decoded image 42
directly with `keep_proportion=stretch` after the W43.19 correction.  The
earlier W43.18 `resize` smoke produced smaller fitted frames (1112×792 → 1107×792
and 704×480 → 704×477); the operator called that a serious error and ordered
exact source dimensions without padding or cropping.  On 23.12.2026 the
corrected `stretch` pair was smoke-run through the wrapper on the same two first
frames, both 8-bit RGBA and exactly the source dimensions, failed 0:

* `CPS/AK'SHEL.CPS/frame_000.png`: source 1112×792 → output 1112×792 RGBA,
  1,366,619 B, sha256 `3ef8adb977269a078f88f0fbffd30e0772d232e34054b6054d20f990a888d843`,
  98.29 s;
* `WSA/ACCEPT.WSA/frame_000.png`: source 704×480 → output 704×480 RGBA,
  753,754 B, sha256 `f27fa6396206c05cbd74e71e4912b6af68cbb71b99c639c168ac597bd0c951c5`,
  106.43 s.

A resume dry run recognised both as `up_to_date` (`total=434, work=432,
up_to_date=2` when the smoke root was inspected); server input and output
leftovers were 0.  The old companion graph's `pad_edge` branch also produced
exact 704×480 on ACCEPT but is not this attachment.  The full 434-frame
first-frame pack has not been run for this card.  No output picture, model file
or game data is in this repository; output stays in a separate work directory
outside git.

The full-sequence constraint from the operator is the operative measurement
for this stage: about 1 minute per frame on RTX 5090-class hardware, with many
deviations between independently produced frames (colours, lights, etc.).  The
first frame is what this workflow is for; the LTX propagation stage carries the
rest of the sequence.

## The `minimax_ltx_x4` first-frame pack wrapper

`minimax_ltx_x4.py` walks the factor-4 `AssetsImproved` pack's `CPS` and `WSA`
directories and takes every sequence folder's first frame, `frame_000.png`.
CPS is baked in full because the new animations are composited over those
screens; CPS and WSA go through the same MiniMax first-frame stage.  The
relative directory layout is mirrored exactly, including nested sequence
folders `CPS/BRIDGE.CPS/ENG_INTRO3.PAK` and
`WSA/WRITE3E.WSA/ENG_GENERAL.PAK`, `WSA/WRITE4E.WSA/ENG_GENERAL.PAK`.  Only the
first frame of each sequence is written; the additional WSA frames are left to
later waves.  The W43.18 source pack has 434 first frames (136 CPS + 298 WSA;
source payload 320,162,850 B), of which 56 CPS and 64 WSA first frames have a
side not a multiple of 32.

Run from the port root (the source is read-only; the output stays outside git):

    python3 AssetsImprovementPipelines/ComfyUI/MiniMaxH3Image/minimax_ltx_x4.py \
        --source AssetsImproved --out minimax_ltx_x4 \
        --server http://127.0.0.1:8188 \
        --comfy-input-dir /opt/comfyui/input \
        --comfy-output-dir /opt/comfyui/output80

    # validate workflow + plan, contact nothing
    python3 AssetsImprovementPipelines/ComfyUI/MiniMaxH3Image/minimax_ltx_x4.py \
        --source AssetsImproved --out minimax_ltx_x4 --dry-run

Output layout is `minimax_ltx_x4/CPS/<path>/frame_000.png` and
`minimax_ltx_x4/WSA/<path>/frame_000.png` (same relative paths as the source),
plus `minimax_ltx_x4/minimax_ltx_state.tsv` with columns
`png`, `sha256_source`, `sha256_output`, `width`, `height`, `colour_type`,
`time`.  Accepting a valid existing output is resume; the adoption of an
unregistered output follows the SeedVR2 rule (only when it is not older than
its source; a stale source or output digest rebakes it); `--force` rebakes;
`--limit N` is for a smoke frame.

The wrapper validates the API workflow before touching the server: exactly 25
nodes (`29`..`68`), fixed seed `6912467726990` and a fixed `control_after_generate`
when present, 6 steps, cfg 1, euler/simple, 16 MP
resize chain, Qwen3.5 prompt enhancer, `JsonExtractString` key
`expanded_caption`, node 65 reading 42 with `keep_proportion=stretch`, node 68
alpha 45.1 and `SaveImageAdvanced` 67 PNG 8-bit sRGB auto.  It queries
`/object_info/<Class>` for every graph class and checks the model files,
requires an empty `/queue`, uploads each source via multipart `/upload/image`
with overwrite, sets only node 45's input name and node 67's unique temporary
output prefix, polls `/history/<prompt_id>`, downloads node 67 via `/view`,
validates PNG magic, 8-bit RGBA channel type and width/height exactly equal to
the source frame; then writes the target atomically and updates the TSV.
Server outputs for the job and the uploaded input are removed from
`--comfy-output-dir` / `--comfy-input-dir`; a timeout cancels only this prompt
(delete pending / interrupt if running) and retries are bounded; output
validation errors are not retried.  On Ctrl-C the current job is cancelled.
Any mismatched final size is a validation error; padding, cropping and the
former `resize` fit are rejected.

The tests run without ComfyUI:

    python3 -m unittest -v test_minimax_ltx_x4.py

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
| the workflow JSON files, the wrapper, its tests and this README | **MIT with attribution** | our own code and documentation ([../../LICENSE](../../LICENSE)) |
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
repository.  The repository holds the two workflow files, the wrapper, its
tests, this `README.md` and the row in the pipelines index — the receipt, not
the weights and not the pictures.  The x4 source frames and the improved
first-frame outputs stay in the work directories outside git (`minimax_ltx_x4`
is not committed).
