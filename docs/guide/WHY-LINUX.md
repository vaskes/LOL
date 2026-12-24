# Why the asset pipeline is Linux-only

[Back to README](../../README.md)

The pipeline is written in Python, and Python runs everywhere.  So why does
the pipeline not run on Windows?  **Short answer: the Python is only the
conductor.**  The pipeline is:

* **bash scripts** — `build.sh`, `tools/build_from_iso.sh`,
  `tools/build_audio.sh`, `tools/audio/render_mt32.sh`: the steps are glued
  and run with a POSIX shell, GNU make and the tools of the system;
* **external native programs** that the Python calls, never reimplements
  (`tools/audio/PROVENANCE.md`):
  * **fluidsynth** with the soundbank **FluidR3_GM** renders the music;
  * **xmi2mid** and **mididump** of **libADLMIDI** convert the Westwood MIDI
    containers (`.XMI`, `.C55`) into standard MIDI and read the result back;
  * **mt32emu-smf2wav** of **MUNT** renders the ten tracks the General MIDI
    branch does not carry; it needs the **MT-32 ROM images**, which are
    Roland's copyrighted firmware — nobody ships them, they are yours;
* **the Linux engine itself** — the pipeline builds `build100/bin/lolcore`
  with `make` and plays it headless to measure the palette of every picture
  (the census of the draws, steps 6–7 of `tools/build_from_iso.sh`);
* **the optional neural pipelines** — ComfyUI + SeedVR2 on a CUDA GPU (an
  RTX 40xx class card): Linux is where they live anyway.

## On Linux

The renderer and the bank are one command:

    sudo apt-get install fluidsynth fluid-soundfont-gm

It puts `fluidsynth` into `/usr/bin` and the bank `FluidR3_GM.sf2` at
`/usr/share/sounds/sf2/FluidR3_GM.sf2` — exactly where `build.sh` looks for
it.  The other two programs are not in the Debian/Ubuntu packages: build
them from source with cmake — the pinned commits and the options are in
`tools/audio/PROVENANCE.md` (libADLMIDI gives `xmi2mid` and `mididump`,
MUNT gives `mt32emu-smf2wav`).  The MT-32 ROM images you provide yourself.

## On Windows

There is no `apt-get`: the renderer, the bank and the two source builds
would have to be fetched and built by hand (MSVC or MinGW), the bash scripts
do not run natively (WSL or MSYS2 is needed), the pipeline builds and runs a
Linux binary, and the neural stack is a CUDA + ComfyUI setup.  So on Windows
it is not one command — it is a pile of manual builds.

That is why the Windows x64 build is only the **player** (`lolcore.exe`): it
consumes the data tree made on Linux.  It is a design choice, not a bug: the
asset regeneration is not skipped, and the pipeline stays in one place, one
way — on Linux, next to the GPU pipelines it feeds.

If there is time and a lot of desire, the base pipeline will be adapted to
Windows — but that is not a priority.

---

Next: [Asset pipeline](ASSETS.md) · [Building](BUILDING.md)
