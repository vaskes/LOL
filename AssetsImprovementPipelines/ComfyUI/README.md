# ComfyUI track — the neural network pipelines of the assets

> **The purpose.**  The main goal of the process of improving the graphic or
> sound assets is not to redraw the sprites, the animations or the music of the
> game completely — it takes no great wit to run any asset through a neural
> network and get a new modern UHD photorealistic result and a hardrock
> composition in the spirit of Frank Klepacki.  The goal is to **keep the
> original drawing style of the game completely**, to carry the intent of the
> game artists and the characters of the heroes.  When the process of the
> neural improvement is chosen, the amount of the computing resources needed
> for this hard task is not taken into account — only the maximum closeness of
> the result to the original game art in spirit, meaning, composition and
> overall impression.

> **This is the ComfyUI track** of [AssetsImprovementPipelines](../README.md):
> the pipelines as they were built — a ComfyUI workflow, a Python wrapper
> over its API, the requirements, the receipts.  The production pass of the
> factor 4 lives here.  The other track — the same SeedVR2 upscale through
> the **cortiq** runtime, without ComfyUI and Python, with the weights we
> packed ourselves — is in [`../Cortiq/README.md`](../Cortiq/README.md).

Every pipeline that improves the assets of the port with a neural network
lives here, in its own folder, with its workflow, its wrapper, its
requirements and its README.

The folder is apart from `tools/` on purpose: `tools/` is **the pipeline of
the port** (it reads the files of the CD and writes the assets of the port,
and every wave of the work is measured by the gates of the work), while this
folder is the **optional** part — the pipelines that make the assets of the
port better (bigger, cleaner, in another style) and that are never needed to
build the port and to play it.

| the pipeline | what it does | the status | the folder |
|---|---|---|---|
| SeedVR2 | the upscale of the graphics of the pack: the pictures of the PNGs made bigger by a neural network | **production ready** — quality acceptable; the production pass of the factor 4 over CPS, WSA and SHP is done by the driver `SeedVR2/x4_pipeline.py`; the tiny marks of the SHP (the short side of 1..3 pixels) and the frames the model missed are upscaled by the nearest neighbour x4 | [`SeedVR2/`](SeedVR2/) |
| ESRGAN | the direct pass of the ESRGAN models of the pixel art over the pack | **deprecated** — the results are unacceptable | [`ESRGAN/`](ESRGAN/) |
| QwenImage21 | the Qwen Image 2.1 i2i edit stage over the SeedVR2 x4 frames: ordinary single-image edit and optical-guide edit | **experimental** — the workflows and the model card; research-licensed Qwen weights; the stage needed before the LTX propagate / MiniMax H3 ref2va workflows | [`QwenImage21/`](QwenImage21/) |
| MiniMaxH3Image | the MiniMax H3 Image single-image edit stage: improvement of the **first frame** of a WSA sequence for the LTX propagation workflow; wrapper `minimax_ltx_x4.py` bakes the first-frame CPS+WSA pack `minimax_ltx_x4`; seed fixed at 6912467726990, UI `control_after_generate=fixed`, node 65 `keep_proportion=stretch` | **experimental** — the workflow, wrapper, tests and model card; community-licensed MiniMax-H3-Image weights with territorial/commercial conditions; full-sequence regeneration is extremely hardware consuming (~1 min/frame on RTX 5090-class hardware) and drifts in colours/lights per frame, so the intended use is only the first frame; output dimensions are required to equal the source | [`MiniMaxH3Image/`](MiniMaxH3Image/) |
| LTXPropagation | the LTX-2.5 + Ripple IC-LoRA propagation stage: the first frame from directory 1 (cap=1) and every directory-2 frame except its first (`skip_first_images=1`) are combined as the guide; LayerStyle `Pad Image Batch to 8n+1` pads the batch to the next `8n+1` length with copies of the last frame and `Restore Pad Image Batch` crops the decoded output back to the original count (12->17->12); for the 64 of 298 WSA members whose first frame is not 32-divisible, `ComfyMathExpression` 509-512 compute the padded size and crop offset, KJNodes `ImagePadKJ` 513 pads spatially (`edge_pixel`) and core `ImageCrop` 514 restores the exact width/height; wrapper `ltx_propagate.py` with presets `minimax_seedvr`, `minimax_qwen`, `qwen_seedvr`, `qwen_qwen`, fixed seed 744424747691511 | **experimental** — workflow, wrapper, 17 tests and card; LTX-2.x community-licensed LTX-2.5 weights plus third-party LTX Ripple LoRA (same terms); LayerStyle pad/restore nodes MIT; historical W43.21 ACCEPT smoke (unpadded graph) 3x9 PNG 16,602,152 B; W43.24 padded ACCEPT smoke after operator freed Basalt: 3x12 PNG = 36 PNG 22,679,665 B, 704x480 RGB; W43.25 spatial fix smoke `BOOK.WSA` 23 frames 128x80 6.04 s, `BARRIER.WSA` 54 frames 640x460 10.07 s, `COMPASSE.WSA` 23 frames 128x112 6.29 s, exact dims; full 298-member `minimax_seedvr` completed 26.12.2026 21:25:32 MSK: 298 produced, 0 failed, 5,372,635,989 B, 3,930.4 s; full `minimax_qwen` completed 23:39:11 MSK: 298 produced, 0 failed, 5,371,915,532 B, 3,872.6 s; full `qwen_qwen` (both frames Qwen) launched 27.12.2026 00:05:47 MSK, receipt pending | [`LTXPropagation/`](LTXPropagation/) |

The production pass is SeedVR2 with the factor 4
(`--upscale_factor=4 --output=AssetsImproved` at the root of the port).  The
factor 2 of SeedVR2 is unstable and gives a bad blurry or unusable result.

The same SeedVR2 pass can be run through the cortiq runtime instead of ComfyUI
(a single executable, Windows and Linux, our own containers of the
production weights): [`../Cortiq/README.md`](../Cortiq/README.md).

## The production pipeline of the factor 4

The whole pass of the factor 4 over the three kinds of the pack (CPS, WSA,
SHP) has its driver: `SeedVR2/x4_pipeline.py`.  One command reads the
manifest of the pack, goes over the blocks CPS, WSA and SHP, sends the
pictures that are not up to date to the servers of the models, fills the
missed frames of the SHP by the nearest neighbour, keeps the state in
`AssetsImproved/x4_state.tsv` and rebuilds the manifest of the factor 4
(`game/graphics/png/manifest_x4.tsv`):

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root <the root of the port> --kind all

The rules of the blocks (which server, which workflow, what goes to the
nearest neighbour), the state and the options are in the README of
[`SeedVR2/`](SeedVR2/).

The exact models of the production pass (the workflow
`SeedVR2/seedvr2_upscale.json`):

* **DiT**: `seedvr2_7b_fp16.safetensors` (SeedVR2 DiT 7B, fp16,
  16 480 583 960 B; the same weights as `seedvr2_ema_7b_fp16.safetensors`);
* **VAE**: `ema_vae_fp16.safetensors` (fp16, 501 324 814 B);
* the settings of the workflow: `resolution_mode=exact`, `alpha=original`,
  `palette=none`, `seed=42`, `color_correction=lab`, `blocks_to_swap=36`,
  `attention_mode=sdpa`, the VAE is tiled 1024/128, `cuda:0`.

The kit holds many other models (3B, int8, GGUF, sharp); they give different
results and are not the production ones.

## The rules of the folder

1. **The wrapper is our own code**, and it is under the MIT licence with
   attribution of these pipelines ([../LICENSE](../LICENSE)).  It talks to
   the server of the models over its API:
   it does not load a model itself, and it does not need a GPU.
2. **The models and the nodes are not in this repository.**  They are
   downloaded (where they come from is written down in the README of the
   pipeline), and their licences are written down there too.
3. **The improved pack is the committed result**: the production tree of the
   factor 4 lives in the Gitea directory `AssetsImproved/` at the root of the
   port (through Git LFS, pointers only in git) and the generation scripts
   write there; every other result of a pipeline stays local.  The rest of the
   rule is unchanged: the repository holds the code, the workflow and the
   receipt of the measurement, not the other pictures.
4. **The pack of the assets that is in place is never touched.**  A pipeline
   writes the new tree into the Gitea directory `AssetsImproved/` (the factor 4
   pack), not into the local build tree `game/graphics/png_x4`, and the pack
   of the port stays as it is.
5. **The README of a pipeline is the whole receipt**: what the technology is,
   which models and which nodes the configuration needs, which licences they
   have, what the hardware is, how the pipeline is run and what was measured
   on it.

## How a pipeline is run

Every pipeline of this folder has the same shape:

    <the wrapper> --path=<the folder of the assets> ... --server=<the server of the models>

The wrapper reads the folder of the assets, sends every picture to the server
of the models with the workflow of the pipeline, takes the result back and
writes it into the folder of the output.  The workflow is the JSON file of
the pipeline (the format of the API of ComfyUI), and the nodes of it are
found by their class name, so the workflow can be changed without touching
the wrapper.

The server is not a part of this repository either: ComfyUI is the server of
the models, and it is installed separately (the recipe of the start is in the
README of the pipeline).

**For the Windows users** — the plan to run the pipelines from one button,
without ComfyUI (the Cortiq/CMF runtime, the ONNX fallback, our quantized
models on Hugging Face) — is in [../Cortiq/TODO.md](../Cortiq/TODO.md).
