# AssetsImprovementPipelines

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

The neural pipelines that make the assets of the port look better. Optional: the port builds and plays without them.

**Why two different engines here?** Well, ComfyUI wants Linux, some skills to
install and maintain it, extra nodes and model files. So this path is for the
pros — the people who want to create their own asset packs. Developers, in
other words: [ComfyUI/](ComfyUI/).

Cortiq is for the windowed guys who just want to play the game with improved
assets. No technical bullshit: one executable, the model, done. Those guys
should be lucky enough that it works on their own hardware — being smart is not
mandatory. [Cortiq/](Cortiq/).

Both run the same SeedVR2 upscale with the same settings (the x4 factor, LAB,
source alpha, seed 42). The ComfyUI track is the reference and the receipt of
the production pass; the Cortiq track is how to run it without Python and
ComfyUI.

**The only deterministic thing you can produce with these pipelines is
SeedVR2** — its neural upscaler, x4 resolution of the assets. All other
pipelines... well, it's neural networks. You will get a huge, unbelievable
boost in content quality for one class of assets, but can get weird or
strange results with other classes. And King Richard in glasses reading a newspaper is just a
good example. So Qwen, MiniMax and LTX pipelines definitely require a hand
pick: good shots in, bad shots thrown away.

- [ComfyUI/README.md](ComfyUI/README.md) — the pipelines, their status, the production x4 pass. The rules of the folder are there and apply to both tracks.
- [Cortiq/README.md](Cortiq/README.md) — SeedVR2 through cortiq: the commands, the flags, the containers we packed, the measured numbers.
- [Cortiq/TODO.md](Cortiq/TODO.md) — what is still missing on the Cortiq side.

If you are improving assets or making your own asset packs, please consider
sharing them with the community using the [lol-fs](https://github.com/vaskes/LOL/tree/main/lol-fs) pipeline.
