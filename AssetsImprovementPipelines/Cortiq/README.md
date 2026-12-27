# Cortiq track — the SeedVR2 upscale through the cortiq runtime (CMF)

> **STATUS: the upscale runs; the pack-wide driver is not written yet.**
> SeedVR2 (3B and 7B) is part of the [cortiq](https://github.com/infosave2007/cmf)
> runtime since 0.9.71 and the DX12 path of Windows is fixed in 0.9.72.  The
> weights are the ones **we** packed for this pipeline and published ourselves:
> [**vaskes103/SeedVR2-cortiq**](https://huggingface.co/vaskes103/SeedVR2-cortiq).
> `cortiq upscale` handles one picture or a list of pictures in one process (the
> model loads once); the driver that walks the whole pack — the blocks CPS, WSA
> and SHP, the state of the tree, the routing and the nearest neighbour x4 for
> the tiny marks of the SHP — is still the ComfyUI track's
> [`../ComfyUI/SeedVR2/x4_pipeline.py`](../ComfyUI/SeedVR2/x4_pipeline.py); its
> port to cortiq is the next step ([TODO.md](TODO.md)).

## What cortiq is

**[cortiq](https://github.com/infosave2007/cmf)** is a Rust command line
(Apache-2.0) that reads the **CMF v2** container — a whole model family in one
file (here: the SeedVR2 DiT and the VAE together) — and runs it end to end,
on the processor or on a GPU through wgpu (Vulkan on Linux and Windows, DX12 on
Windows, Metal on macOS) or, optionally, through its own CUDA backend.  No
Python, no PyTorch, no ComfyUI server, no node pack: a single executable.

- Releases with prebuilt binaries: <https://github.com/infosave2007/cmf/releases>
  (`cortiq-x86_64-pc-windows-msvc.zip` for Windows x64,
  `cortiq-x86_64-unknown-linux-gnu.tar.gz` for Linux x64, also aarch64 Windows,
  macOS and Android).  The release build carries the wgpu path and the
  processor; **CUDA is not in it** (see below).
- The runtime and the CLI: the `SeedVR2` section of the upstream README
  (<https://github.com/infosave2007/cmf#seedvr2>) and
  [`docs/CUDA.md`](https://github.com/infosave2007/cmf/blob/master/docs/CUDA.md)
  for the CUDA backend.
- `cortiq gpu` prints the cards and the backend the machine gives.

## The models: ours, and why ours

The production settings of the ComfyUI track
([`../ComfyUI/SeedVR2/seedvr2_upscale.json`](../ComfyUI/SeedVR2/seedvr2_upscale.json)):
the DiT `seedvr2_7b_fp16.safetensors` with the VAE `ema_vae_fp16.safetensors`,
`resolution_mode=exact` (the factor 4), `alpha=original`, `palette=none`,
`seed=42`, `color_correction=lab`.

Our containers: **[vaskes103/SeedVR2-cortiq](https://huggingface.co/vaskes103/SeedVR2-cortiq)**
— Apache-2.0, the same licence as the SeedVR2 weights:

| file | what | size | sha256 |
|---|---|---:|---|
| `seedvr2-7b.cmf` | SeedVR2 7B DiT + VAE — the production model | 16 986 066 944 B (15.82 GiB) | `c423c08d0e5505d2335d3b53c6e26d3b7765fa5e871d99ae77dd1ee50e057c98` |
| `seedvr2-3b.cmf` | SeedVR2 3B DiT + VAE — the lighter model | 7 289 409 536 B (6.79 GiB) | `7d3ead324d9ba3b05e2d8cd590213c02415a3afc261a514b75febd022d146527` |
| `SHA256SUMS` | the two digests | | |

- **How they were made.**  With `cortiq seedvr2-pack` from the Comfy-Org fp16
  single-file checkpoints ([Comfy-Org/SeedVR2](https://huggingface.co/Comfy-Org/SeedVR2)).
  The default codec is `raw`: every tensor keeps its source dtype bytes (F16
  stays F16, the two BF16 conditioning embeddings stay BF16), no quantization
  and no requantization — the containers are bit-exact with the weights the
  ComfyUI workflow loads, so the result of the pass can be compared with the
  production tree.
- **Why our own packaging and not the upstream's.**  The runtime belongs to its
  author ([infosave2007/cmf](https://github.com/infosave2007/cmf),
  [huggingface.co/infosave](https://huggingface.co/infosave)): the upstream
  publishes the model files **it** needs for its own line of models and its own
  tasks, and SeedVR2 ships there as a runtime feature that starts from the
  Comfy-Org files one packs oneself.  Our pipeline needs exactly two things:
  the production 7B and the lighter 3B of **our** workflow, each with the VAE
  in the same file, and bit-exact with the ComfyUI weights — the same pictures
  as the production tree.  That is what we packed, what we measured on two
  operating systems and what we publish; the upstream's model line is theirs,
  and we neither require it nor depend on it.
- **What is inside** (the model card of the repository has the full account):
  `dit.*` — the NaDiT blocks with the canned `positive_conditioning` /
  `negative_conditioning` embeddings (no text encoder runs at inference);
  `vae.*` — the causal 3-D VAE encoder and decoder (scaling factor 0.9152);
  `dit.config_json`, `vae.config_json`, `seedvr2.config_json` — the geometry and
  the one-step sampler recipe (1 step, cfg 1.0, euler, seed 42, LAB).
- **Other variants** (e.g. `q8_2f` or `q4tp` matrices: the 3B at 3.9 GB instead
  of 7.3) can be made locally from the same Comfy-Org files:
  `cortiq seedvr2-pack --quant ...`; the files published by us are the
  unquantized ones.

To pack the containers yourself (what we did, on Linux x86-64):

```sh
cortiq seedvr2-pack --dit seedvr2_7b_fp16.safetensors --vae ema_vae_fp16.safetensors --out seedvr2-7b.cmf
cortiq seedvr2-pack --dit seedvr2_3b_fp16.safetensors --vae ema_vae_fp16.safetensors --out seedvr2-3b.cmf
```

## How to get the runtime

- **Prebuilt** — the [releases](https://github.com/infosave2007/cmf/releases):
  unzip `cortiq-x86_64-pc-windows-msvc.zip` (Windows x64, `cortiq.exe` inside)
  or `cortiq-x86_64-unknown-linux-gnu.tar.gz` (Linux x64).  This build has the
  wgpu path (Vulkan, and DX12 on Windows) and the processor.
- **CUDA (NVIDIA, optional)** — build it yourself:
  `cargo install cortiq-cli --features cuda` (or
  `cargo build --release -p cortiq-cli --features cuda`).  No CUDA toolkit is
  needed at build time; at run time the backend opens the driver's `libcuda`
  and `libnvrtc` / `libcublas` 12 or 13.  Without them `CMF_GPU=cuda` runs on
  the processor and says why.  Details: [`docs/CUDA.md`](https://github.com/infosave2007/cmf/blob/master/docs/CUDA.md).

## How to run the SeedVR2 upscale

Download the containers (the 7B — the production model; the 3B — when the card
is smaller) and check them against `SHA256SUMS`:

```powershell
# Windows (PowerShell): the digest of the downloaded file
Get-FileHash .\seedvr2-7b.cmf -Algorithm SHA256      # c423c08d0e…057c98
```

```powershell
# the production pass: the factor 4 of the short side, LAB colours, source alpha, seed 42 — one picture
.\cortiq.exe upscale --model seedvr2-7b.cmf --input frame_000.png --output frame_000_x4.png --timings

# several pictures in one process: the weights load once, results go to a directory as NAME_seedvr2.png
.\cortiq.exe upscale --model seedvr2-7b.cmf --input frame_000.png frame_001.png --output out_x4 --timings

# a card smaller than the model: the autoencoder in tiles of 1024 (blocks that find no place on the card pass through it)
.\cortiq.exe upscale --model seedvr2-3b.cmf --input frame_000.png --output out_x4 --tile 1024

# the flags of the ACCEPT.WSA comparison run (176x120 -> 704x480): the same factor 4, spelled out
.\cortiq.exe upscale --model seedvr2-3b.cmf --input frame_000.png --output out_480 --resolution 480 --max-resolution 704 --color lab --alpha original --seed 42 --timings
```

On Linux the same commands with `cortiq` and the tar.gz of the release.

**The flags.**

- The defaults for SeedVR2 are the settings of the production pass: `--scale 4`
  (the factor of the short side; the factor 2 comes out blurry and is not the
  production one), `--color lab`, `--alpha original`, `--seed 42` — the command
  above only spells them out to show them.
- `--resolution N` sets the short side in pixels instead of the factor;
  `--max-resolution M` caps the long side after the first resize.
- `--input` takes one or several PNG / JPEG / WebP files; `--output` is the
  result file for one input (`.png`, `.jpg` or `.webp`), or a directory for
  several — then every result is written as `NAME_seedvr2.png` and the
  directory is made if missing.
- `--alpha original|model|none` — ours is `original` (the source's own alpha);
  `--color none|lab|wavelet` — `lab`; `--seed N` — the seed of the latent
  noise; `--noise FILE` reads a raw f32 noise file (`t·h·w·16`) instead of
  generating it.
- `--tile N` runs the autoencoder in tiles of N pixels a side: for a card too
  small for the whole picture.  Tiles change fine detail (the two reference
  pictures differ by 27.5 dB between tiled and whole), so they are off by
  default; at 704×480 a tile of 1024 is the whole picture (bit-exact with the
  untiled run).
- `--timings` prints the seconds of the stages (load, encode, dit, decode,
  color); `--check DIR` is a developer gate that compares the stages with the
  reference dumps of `scripts/seedvr2/ref_run.py` of the upstream tree.
- Backends: `CMF_GPU=wgpu` — the default (Vulkan, and DX12 on Windows with
  `WGPU_BACKEND=dx12`); `CMF_GPU=cuda` — an NVIDIA build with `--features cuda`;
  `CMF_GPU=0` — the processor (slow, the reference path).
  `CMF_SEEDVR2_WGPU=0` / `CMF_SEEDVR2_CUDA=0` switch a backend off;
  `CMF_GPU_VRAM_MB` sets the card's memory ceiling.
- **On Windows use Vulkan** — the default selection picks the discrete card
  over Vulkan.  DX12 works since 0.9.72, but SeedVR2 on DX12 takes the
  processor path: wgpu's DX12 adapter offers neither `SHADER_F16` nor
  `EXPERIMENTAL_COOPERATIVE_MATRIX`, which the device path needs.  Measured at
  704×480: first frame 139.42 s on DX12 against 8.02 s on Vulkan (the same
  picture, 59.64 dB from the Vulkan reference).

**What SeedVR2 in cortiq does not do yet:** it is the still-picture path — one
frame per pass, the causal 3-D VAE collapsed to one frame; temporal consistency
across a sequence is not implemented there.  The sequence passes are the
ComfyUI track's ([`../ComfyUI/SeedVR2/upscale_sequence.py`](../ComfyUI/SeedVR2/upscale_sequence.py)).

## What was measured

12 frames of the Lands of Lore `ACCEPT.WSA` set, 176×120 RGBA → 704×480
(`--resolution 480 --max-resolution 704 --color lab --alpha original --seed 42`),
one process per run: NVIDIA GeForce RTX 5090 D v2 (24 GB), Intel i7-12700K,
63.7 GB RAM, Windows 11; the `cortiq` 0.9.70 tree of the SeedVR2 work with the
DX12 patch that 0.9.72 carries (the SeedVR2 files are identical in 0.9.71).
Seconds:

| run | first frame | next frames (avg) | 12 frames wall |
|---|---:|---:|---:|
| Vulkan/wgpu 3B | 8.02 | 0.62 | 19.54 |
| CUDA 3B | 4.84 | 0.47 | 12.63 |
| Vulkan/wgpu 7B | 49.38 | 0.65 | 63.90 |
| CUDA 7B | 9.08 | 0.54 | 19.19 |
| processor 3B (Linux, 20 threads) | 58.81 | 57.68 | 694.02 |

The first frame includes loading the weights onto the card; later frames on
resident weights take 0.47–0.65 s.  Peak device memory on one 704×480 frame:
8.4 GB (3B, Vulkan) and 8.8 GB (3B, CUDA); 17.5 GB (7B, Vulkan) and 18.5 GB
(7B, CUDA) — the 7B wants a 24 GB card, the 3B fits an 8–12 GB one with
`--tile 1024` and/or `CMF_GPU_VRAM_MB`.

**Accuracy.**  The processor path against the float32 PyTorch reference:
velocity relative error 5.7e-6 (7B) / 1.2e-5 (3B), decoded picture 4.0e-6 /
7.4e-6.  On the 12 ACCEPT.WSA frames (PSNR, RGB, mean): the device paths
against the processor path — CUDA 3B 55.45 dB, CUDA 7B 54.71, Vulkan 3B 54.12,
Vulkan 7B 53.84; the same backends on Windows against the Linux reference
frames — 61.56 dB (CUDA 3B), 62.86 (CUDA 7B), 60.63 (Vulkan 3B), 61.59
(Vulkan 7B).  Against the ComfyUI SeedVR2 node on the same card, each with its
own noise: the size and the alpha are byte for byte the same, the pixels are
26.4–27.6 dB apart (a different noise stream: SplitMix64 against torch's
Philox, and f16 device against f32 host arithmetic).

The full reports (the commands, per-frame numbers, the stage parity) are in the
upstream repository:
[`scripts/seedvr2/accept_wsa_report.md`](https://github.com/infosave2007/cmf/blob/master/scripts/seedvr2/accept_wsa_report.md)
(Linux: processor, Vulkan, CUDA) and
[`scripts/seedvr2/accept_wsa_report_windows.md`](https://github.com/infosave2007/cmf/blob/master/scripts/seedvr2/accept_wsa_report_windows.md)
(Windows: 9 runs, 21 comparisons against the Linux references, all pass).

## What is not in this track yet

- **The driver of the whole pack**: the blocks CPS, WSA and SHP, the state
  `AssetsImproved/x4_state.tsv`, the manifest of the factor 4, the routing of
  the tiny marks of the SHP (the short side of 1..3 pixels) and the missed
  frames to the nearest neighbour x4.  Today that is the ComfyUI track's
  [`../ComfyUI/SeedVR2/x4_pipeline.py`](../ComfyUI/SeedVR2/x4_pipeline.py).
  `cortiq upscale` takes a file or a list of files; the pass over the whole
  pack is the next step of [TODO.md](TODO.md).
- **The edit and animation stages** (Qwen Image 2.1 i2i, MiniMax H3 Image,
  LTX propagation): the ComfyUI track and [TODO.md](TODO.md).
- **Time continuity of a sequence** in SeedVR2 (see above).

## Licences

- **The pipelines, the wrappers and these documents** — MIT with attribution
  ([../LICENSE](../LICENSE)).
- **cortiq** — Apache-2.0 (<https://github.com/infosave2007/cmf>).
- **SeedVR2 weights** — Apache-2.0, ByteDance Seed
  ([ByteDance-Seed/SeedVR2-3B](https://huggingface.co/ByteDance-Seed/SeedVR2-3B),
  [ByteDance-Seed/SeedVR2-7B](https://huggingface.co/ByteDance-Seed/SeedVR2-7B));
  the Comfy-Org single-file repackaging is Apache-2.0 too.
- **Our containers** redistribute the same weights in the CMF v2 format
  without quantization or other change of the stored values, under the same
  Apache-2.0; the repository
  [vaskes103/SeedVR2-cortiq](https://huggingface.co/vaskes103/SeedVR2-cortiq)
  carries the `LICENSE`, the model card and `SHA256SUMS`.  It is an unofficial
  conversion, not affiliated with or endorsed by ByteDance Seed or Comfy-Org.
