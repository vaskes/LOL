# AssetsImprovementPipelines

The neural pipelines that make the assets of the port look better. Optional: the port builds and plays without them.

**Why two different engines here?** Well, ComfyUI wants Linux, some skills to
install and maintain it, extra nodes and model files. So this path is for the
pros — the people who want to create their own asset packs. Developers, in
other words: [ComfyUI/](ComfyUI/).

Cortiq is for the Windows guys who just want to play the game with improved
assets. No technical bullshit: one executable, the model, done. Those guys
should be lucky enough that it works on their own hardware — being smart is not
mandatory. [Cortiq/](Cortiq/).

Both run the same SeedVR2 upscale with the same settings (the x4 factor, LAB,
source alpha, seed 42). The ComfyUI track is the reference and the receipt of
the production pass; the Cortiq track is how to run it without Python and
ComfyUI.

- [ComfyUI/README.md](ComfyUI/README.md) — the pipelines, their status, the production x4 pass. The rules of the folder are there and apply to both tracks.
- [Cortiq/README.md](Cortiq/README.md) — SeedVR2 through cortiq: the commands, the flags, the containers we packed, the measured numbers.
- [Cortiq/TODO.md](Cortiq/TODO.md) — what is still missing on the Cortiq side.
