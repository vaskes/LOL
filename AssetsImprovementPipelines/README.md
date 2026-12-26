# AssetsImprovementPipelines — the neural network pipelines of the assets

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

Every pipeline that improves the assets of the port with a neural network
lives here, in one of two tracks:

| the track | how it runs | what is in it |
|---|---|---|
| [**ComfyUI**](ComfyUI/) | a [ComfyUI](https://github.com/Comfy-Org/ComfyUI) server over its API: a workflow JSON and a Python wrapper | the pipelines as they were built, with their workflows, wrappers, requirements and receipts: SeedVR2, ESRGAN, QwenImage21, MiniMaxH3Image, LTXPropagation. The **production pass of the factor 4** (`ComfyUI/SeedVR2/x4_pipeline.py`) and the index of all pipelines are in [ComfyUI/README.md](ComfyUI/README.md) |
| [**Cortiq**](Cortiq/) | the [cortiq](https://github.com/infosave2007/cmf) runtime (CMF v2): one executable, no Python, no ComfyUI, no node pack — Windows, Linux, macOS | the SeedVR2 upscale with the weights **we** packed and published: [**vaskes103/SeedVR2-cortiq**](https://huggingface.co/vaskes103/SeedVR2-cortiq) — how to run it, the settings of the production pass, the measured numbers; the plan of the Windows pass is in [Cortiq/TODO.md](Cortiq/TODO.md) |

Both tracks run the same model by the same settings of the production pass
(SeedVR2, the factor 4, LAB colour correction, the source alpha, seed 42): the
ComfyUI track is the reference and the receipt of the pass, the Cortiq track is
the way to run it without a Python environment and a ComfyUI server — the path
for the Windows machines of the players.

The folder is apart from `tools/` on purpose: `tools/` is **the pipeline of
the port** (it reads the files of the CD and writes the assets of the port,
and every wave of the work is measured by the gates of the work), while this
folder is the **optional** part — the pipelines that make the assets of the
port better (bigger, cleaner, in another style) and that are never needed to
build the port and to play it.

## The rules of the folder (both tracks)

1. **The wrapper is our own code**, and it is under the licence of this
   repository (GPL-3.0).  In the ComfyUI track it talks to the server of the
   models over its API; in the Cortiq track it is the `cortiq` command line.
2. **The models and the nodes are not in this repository.**  They are
   downloaded (where they come from is written down in the README of the
   pipeline), and their licences are written down there too.  The containers
   we pack ourselves are published apart, on Hugging Face, with their licence,
   their provenance and their digests.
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

## Where to read next

- [**ComfyUI/README.md**](ComfyUI/README.md) — the table of the ComfyUI
  pipelines and their status, the production pass of the factor 4, the models
  of every pipeline, how a ComfyUI pipeline is run; the folder of every
  pipeline (`ComfyUI/SeedVR2/`, `ComfyUI/QwenImage21/`, ...) holds its own
  README, the workflow and the wrapper.
- [**Cortiq/README.md**](Cortiq/README.md) — the cortiq runtime, the containers
  of SeedVR2 we pack and publish, how to run the upscale (the commands, the
  flags, the backends, the hardware), what was measured on Linux and Windows,
  and what is not in cortiq yet.
- [**Cortiq/TODO.md**](Cortiq/TODO.md) — the plan of the Windows pass: the
  one-button pipeline for the players (what is done, what is next).
