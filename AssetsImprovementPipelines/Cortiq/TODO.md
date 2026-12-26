# TODO — the neural pipelines for the Windows users

The goal of this work is **a button**: a Windows user with a copy of the CD
presses *Start*, drinks tea for a week, and gets the improved assets.  No
ComfyUI, no node graphs, no Python environment to assemble by hand.

Today the pipelines of the ComfyUI track are drivers that talk to a **ComfyUI**
server over its API, on the Linux/GUI host with the GPU.  That is fine for the
work of the kit and stays so; this note is about the other audience — the
Windows machines of the players.  **The first step is done:** the SeedVR2
upscale is in cortiq since 0.9.71 (the DX12 path of Windows in 0.9.72), and its
containers are packed and published by us — see [README.md](README.md).

## The two candidates

### 1. Cortiq (CMF) — the closest to a one-button runtime

The project: <https://github.com/infosave2007/cmf> (Apache-2.0, Rust), the
CMF v2 format and the `cortiq` CLI.

* **Windows is already there:** every release carries a prebuilt
  `cortiq-x86_64-pc-windows-msvc.zip` (and aarch64), built with
  `--features gpu,phonon`; the GPU path is wgpu **Vulkan/DX12** — no Python,
  no framework, no CUDA toolkit needed.
* CUDA is a separate, experimental backend, off by default
  (`cargo install cortiq-cli --features cuda`; at run time it opens
  `libcuda`, `libnvrtc`, `libcublas` 12/13); without them it falls back to
  the CPU and says why.  The default wgpu path is slower than CUDA but close
  enough: on an RTX A5000 — MiniMax-H3-Turbo 512x288 x 39 frames, 4 steps:
  19.5 s CUDA / 25.8 s Vulkan; MiniMax-H3-Image 2048x2048: 24.8 s / 33.7 s;
  Qwen-Image-2.1 1024x1024, 40 steps: 53.0 s / 69.8 s.
* **The commands are already one shot:** `cortiq imagine` (image and image
  edit), `cortiq animate` (video with its sound), `cortiq convert --model ...
  --quant q4tp|q8_2f|q2tp|...` (per-tensor codecs, one file holds the
  transformer, the text encoder, the VAE and the scheduler), `cortiq
  import-gguf`.  `cortiq serve` has a web interface with a *Download and
  install* button for the media models.
* **Quantized models are already published by the author on HF**, e.g.
  [infosave/MiniMax-H3-Image-cmf](https://huggingface.co/infosave/MiniMax-H3-Image-cmf)
  (20B DiT + Qwen3-VL encoder, one 24.6 GB q4tp file, 4–16 MP, 6 steps),
  [infosave/MiniMax-H3-Turbo-cmf](https://huggingface.co/infosave/MiniMax-H3-Turbo-cmf)
  (video with audio, 14–26 GB variants),
  [infosave/Qwen-Image-2.1-cmf](https://huggingface.co/infosave/Qwen-Image-2.1-cmf)
  (12.7 GB),
  [infosave/Qwen-Image-Edit-2509-cmf](https://huggingface.co/infosave/Qwen-Image-Edit-2509-cmf)
  (15.4 GB + text encoder + VAE),
  [infosave/Kandinsky-ImageSR-2.0-Prune-2.7B-cmf](https://huggingface.co/infosave/Kandinsky-ImageSR-2.0-Prune-2.7B-cmf)
  (an upscaler, 1.3 GB q4tp).
* **The catch: CMF is not a universal runner.**  The format stores tensors and
  metadata, while the forward pass is hand-written per model family in the
  Rust engine (`crates/cortiq-engine/src/mmh3.rs`, `qwen_image21.rs`,
  `zimage.rs`, `ltxdit.rs`, ...), with per-backend kernels
  (`gpu_cuda/h3.cu`, `qwen_image.cu`, `zimage.cu`; `gpu_metal/*.metal`;
  `gpu_wgpu/*.rs`) and per-family packers (`qwen_imagepack.rs`,
  `qi21pack.rs`, `videopack.rs`, ...).  Weights of an unsupported
  architecture are refused by the reader, not run.
  So: **MiniMax H3 Image** (our first-frame edit) and **MiniMax H3 video**
  are supported; **Qwen-Image-2.1** is supported for text-to-image and
  Edit-2509 is supported for edits, but our Qwen-Image-2.1 i2i stack (Qwen3-VL
  8B + Qwen3.5 9B PE-I2I + RAFT optical guide) is not there; **SeedVR2 is**
  **supported** since 0.9.71 (3B and 7B, `cortiq upscale`, with our own
  containers — [README.md](README.md)); what is missing there is the driver of
  the whole pack and the time continuity of a sequence.

### 2. ONNX Runtime — the small-tool path

* The reference pattern is
  [meynti/lol3-hd-mod](https://github.com/meynti/lol3-hd-mod): a setup that
  downloads an embedded Python, ONNX Runtime, NumPy, Pillow and OpenCV and
  runs the CC0 **PBRify Remix** 4x upscaler models on the user's own machine
  (0.7 GB download; CPU or GPU; no ComfyUI).  It works because those models
  are small SR models, not diffusion foundation models.
* **SeedVR2-3B ONNX exists:** [moonbox-dev/SeedVR2-3B-ONNX](https://huggingface.co/moonbox-dev/SeedVR2-3B-ONNX)
  (fp16/int8, DiT 6.7/3.6 GB + VAE, `pipeline.py`, CPU/CUDA/DirectML; PSNR
  ~40.8/33.3 dB against the original, ~25 s per clip against 6 s in PyTorch on
  CUDA) and [kickvn/SeedVR2-3B-ONNX](https://huggingface.co/kickvn/SeedVR2-3B-ONNX)
  (static single-frame DirectML port: RTX 5070 12 GB, 2K 27 s, 4K 66 s, peak
  VRAM ~11.5 GB).  **There is no 7B ONNX**, and our production pass is 7B; 3B
  is in the kit as the lighter model, so the pilot would compare 3B ONNX
  against the 7B production on the pack.
* **Qwen:** only text-to-image exports
  ([linoyts/Qwen-Image-2.1-int4-ONNX](https://huggingface.co/linoyts/Qwen-Image-2.1-int4-ONNX),
  [cgb/Qwen-Image-2.1-Turbo-ONNX](https://huggingface.co/cgb/Qwen-Image-2.1-Turbo-ONNX))
  and an older Edit-2511
  ([smile-forge/qwen-image-edit-2511-onnx](https://huggingface.co/smile-forge/qwen-image-edit-2511-onnx),
  40 GB fp16 denoiser); no export of the 2.1 edit stack.
* **MiniMax:** only the VAE in ONNX
  ([lihaoyun6/MiniMax-H3-VAE-ONNX](https://huggingface.co/lihaoyun6/MiniMax-H3-VAE-ONNX));
  no DiT / text encoder export.  The community runs H3 through GGUF/ComfyUI.

## What we want to do

- [x] **SeedVR2 in CMF** — done: `cortiq seedvr2-pack` and `cortiq upscale`
  with the 3B and the 7B (0.9.71, PR #320; the Windows/DX12 fixes in 0.9.72,
  PR #328).  The parity reports are `scripts/seedvr2/accept_wsa_report.md` and
  `accept_wsa_report_windows.md` in the upstream tree.  Still open in cortiq:
  the pack-wide driver and the time continuity of a sequence — [README.md](README.md).
- [ ] **Publish our models on HF** (our own account, with licence and
  provenance).  **SeedVR2 is done**: the bit-exact containers of the production
  models — [vaskes103/SeedVR2-cortiq](https://huggingface.co/vaskes103/SeedVR2-cortiq)
  (`seedvr2-7b.cmf` 17.0 GB, `seedvr2-3b.cmf` 7.3 GB; Apache-2.0, `LICENSE` and
  `SHA256SUMS` in the repository).  Pending: the quantized variants (`q8_2f`,
  `q4tp`) of SeedVR2 and the containers of QwenImage21 and MiniMaxH3Image.
  Licences: SeedVR2 **Apache-2.0**; Qwen-Image 2.1 **Qwen Research License**
  (non-commercial); MiniMax H3 / H3-Image **community licence** with
  territorial and commercial conditions — copy the licence files and the
  notices into the HF card, do not present the weights as our own.
- [x] ~~**Pilot ONNX SeedVR2-3B** as the fallback for the upscale while the CMF
  port is not done~~ — superseded: the SeedVR2 port is in cortiq since 0.9.71,
  so no second runtime is needed for the upscale.
- [ ] **The installer / launcher** (the lol3-hd-mod pattern): one setup that
  downloads `cortiq.exe`, the `.cmf` files from HF (tens of GB: SeedVR2 7.3
  and 17.0 GB, H3-Image 24.6 GB, H3-Turbo 14–26 GB, Qwen-Image-2.1 12.7 GB),
  checks the hashes, runs the passes, writes the result, resumes after a
  stop.  GPU via Vulkan/DX12 or CUDA; `CMF_GPU_VRAM_MB` as the VRAM ceiling;
  CPU fallback is slow.
- [ ] **Decide the Qwen stage for the Windows run:** either port the
  Qwen-Image-2.1 edit stack into CMF, or use Edit-2509 / a reduced stage, or
  leave the edit on the Linux host.
- [x] **Re-accept the quality** of the SeedVR2 upscale in cortiq: the parity
  against the processor path and against the ComfyUI node is in the two
  reports of the upstream tree.  The factor-4 pack itself still has to be
  compared picture by picture when the cortiq pass replaces the production
  one; the other passes (first-frame edit, animations) are pending.

## Links

- CMF: <https://github.com/infosave2007/cmf> · CUDA backend:
  <https://github.com/infosave2007/cmf/blob/master/docs/CUDA.md> · upstream HF
  models: <https://huggingface.co/infosave>
- Our SeedVR2 containers: <https://huggingface.co/vaskes103/SeedVR2-cortiq>
- This track: [README.md](README.md)
- SeedVR2 ONNX (not used, kept for reference):
  <https://huggingface.co/moonbox-dev/SeedVR2-3B-ONNX> ·
  <https://huggingface.co/kickvn/SeedVR2-3B-ONNX>
- The Windows-mod pattern: <https://github.com/meynti/lol3-hd-mod>
- Pipelines of the ComfyUI track:
  [SeedVR2](../ComfyUI/SeedVR2/README.md),
  [QwenImage21](../ComfyUI/QwenImage21/README.md),
  [MiniMaxH3Image](../ComfyUI/MiniMaxH3Image/README.md),
  [LTXPropagation](../ComfyUI/LTXPropagation/README.md)
