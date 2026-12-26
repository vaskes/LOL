# Asset pipeline

[Back to README](../../README.md)

Everything here needs **your own copy of the CD**.  The kit has no game
content, and the pipeline reads the files of the CD only.  If you are using
`./build.sh`, it already runs these steps in one go; the sections below are
the same steps one by one, for when you want to run or re-run a single part.
Prerequisites are listed in [Building](BUILDING.md#what-you-need); why the
pipeline is Linux-only — [Why the asset pipeline is Linux-only](WHY-LINUX.md).

## The census of the draws (once)

The pack of the pictures is baked in true colour, and a figure that does not
carry a palette of its own is baked with the palette of the scene in which
the game drew it.  Which palette that is, is measured by running the game:
the run of the path of 1994 (the path that reads the original files and
draws with the palette of the game) writes the log and the palettes, and the
census reads them.

    mkdir -p docs/port/census/palettes

    LOL_CENSUS=1 build100/bin/lolcore --path=. --lang=en --no-pack \
        --input=docs/port/playthrough/census.txt \
        --dump-palette=docs/port/census/palettes/pal \
        --dump-progress=census-journal.txt \
        --trace-input > census.log 2>&1

    python3 tools/graphics/analyze_draw_census.py \
        --log census.log --palette-dir docs/port/census/palettes \
        --pak-dir game/_iso/DATA --extra-pak-dir game/_iso/DATA/ENG \
        --journal census-journal.txt \
        --out docs/port/census

    python3 tools/graphics/pack_keys.py \
        --census docs/port/census --scenes tools/graphics/pack_scenes.tsv \
        --out docs/port/census/pack

    python3 tools/graphics/palette_keys.py \
        --census docs/port/census/pack --out docs/port/census/palette-keys.tsv

Three things in that recipe are not obvious:

* **`LOL_CENSUS=1`** — without it the log of the run does not talk about
  the palettes (the lines `CENSUS:` are written only when the variable is
  set), and the census has no palette keys to read.
* **the log is the output of the run** (`> census.log 2>&1`): the lines
  `DRAW:`, `CENSUS:`, `PALPUB:` and `PAL:` are written to the error
  stream of the port.  The file of `--dump-progress` is the *journal* of the
  playthrough, and it goes to `--journal`.
* **the prefix of the palette dumps is `docs/port/census/palettes/pal`**: the
  host writes every publication of the palette as `<prefix>.NNN`, and the
  census looks for the dumps named `pal.NNN` in the directory of
  `--palette-dir`.

The census gives the file of the keys (`docs/port/census/palette-keys.tsv`)
and the palettes of the host: the first tool writes the census of the draws,
the second one adds the keys of the screens of the acceptance to it, and the
third one writes the file of the keys (one key per member).

The census is only as complete as the playthrough that made it: a member
that was never drawn is never measured.  The scenarios of
`docs/port/playthrough/` (`level1.txt`, `level1-walk.txt`,
`level1_click.txt`, `title-screen.txt`) are the ones the work has used; run
them one by one and keep the census of the run that covers the most.

## The assets of the port (one command)

    python3 tools/build_port_assets.py --iso-dir game/_iso/DATA

Twelve steps: the pack of the colours, the index of the graphics, the fonts,
the cinematics, the text, the blocks, the walls, the maps, the transparency,
the decorations, the text of the cinematics and the list of the files of the
game.  The result is the pack of the PNGs (`game/graphics/png/`) and the
tables of the game as JSON (`port/data/`).

The census above is the input of this step: the keys of the palettes and the
palettes of the members live in `docs/port/census/`, and the defaults of the
pipeline point there.

The manifest of the assets (`port/data/assets.json`) carries the digest of
every file it built and the tool that built it.  The pipeline can check the
tree against the manifest (`--check`) and can rebuild everything into a
clean tree and compare it with the tree of the port (`--verify --work DIR`).

## The pack of the factor 4 (the neural upscale, optional)

The pack of the PNGs above is the factor 1 (the size of 1994).  A second tree
of the same pictures, four times bigger, is `AssetsImproved/` at the root of
the port — the factor 4.  It is optional: the port plays the factor-1 pack as
it is.  It is made offline by the SeedVR2 pipeline in ComfyUI on a GPU (the
pipeline, the models, the settings and the licences are in
`AssetsImprovementPipelines/ComfyUI/SeedVR2/README.md`; the rules of the upscale are
in [Graphics](GRAPHICS.md#the-upscale-of-the-graphics-optional)); the same
upscale can be run without ComfyUI through the cortiq runtime — a single
executable for Windows and Linux, see
`AssetsImprovementPipelines/Cortiq/README.md`.

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root "$PWD" --kind all --dry-run            # the plan: nothing is written
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root "$PWD" --kind all --log /tmp/x4.log    # the whole pass

`AssetsImproved/` is **not in git** (`.gitignore` has `/AssetsImproved/`):
it is the same pack four times bigger, and neither the tree of the port nor
this repository carries it.  A fresh clone gets it in one of two ways: run
the pipeline on your own copy of the pack (the servers of ComfyUI and the
weights are listed in the SeedVR2 README; the cortiq track lists its own),
or copy the directory from the
private Gitea directory `AssetsImproved` (Git LFS).  Without the directory
nothing breaks: the step 11d of `tools/build_from_iso.sh` prints `the pack of
the factor 4 needs AssetsImproved: skipped` and removes the link.

With the directory in place, `tools/build_from_iso.sh` (step 11d) writes the
manifest of the factor 4 (`game/graphics/png/manifest_x4.tsv`,
`tools/make_x4_manifest.py`) and links `game/graphics/png_x4` to it:
`game/graphics/png_x4 -> ../../AssetsImproved`.  The port takes the factor 4
through `./run-x4.sh`; `./run-legacy.sh` stays on the factor 1.

The pixel-art marks of the interface (the members `AUTOBUT.SHP` and
`GAMESHP.SHP`), the tiny marks of the shapes and the map art are always the
nearest neighbour x4, never the model; the exceptions and the state file of
the pass are listed in the SeedVR2 README.

## The scripts of the game

The scripts of the game (the members `.INF` of the packs of the CD) hold
the logic of the game in the pseudo assembly of Westwood.  The port runs
them in Lua: the tool translates them, function by function, keeping the
state of the pseudo assembly (the stack, the frame, the registers).

    python3 tools/script_lua.py --repo . --out docs/port/scripts

## The sound of the game

The runtime of the port decodes nothing of 1994: every sound of the game is
converted once, offline, into WAV PCM 44100 Hz / 16 bit.  The whole step is
one command (it is also a step of `tools/build_from_iso.sh`):

    tools/build_audio.sh

    python3 tools/audio/prepare_audio.py --work /tmp/audio \
        --tools /path/to/libADLMIDI/build \
        --bank /usr/share/sounds/sf2/FluidR3_GM.sf2 \
        --manifest tools/audio/manifest.tsv \
        --repo-assets game/audio

    python3 tools/audio/make_wav_index.py \
        --manifest tools/audio/manifest.tsv \
        --wav-root game/audio/wav --out game/audio/wav/index.tsv

The voices are decoded out of the talk files of the CD, the music is
converted from the MIDI of the CD and rendered by `fluidsynth`.  The
manifest carries the provenance of every file (the member of the CD it came
from, the tool that made it and the digest of the result).  The index of the
names is the bridge between the name the game knows (`CROWCAW`) and the
file of the pack (`sfx/voc.pak/CROWCAW.wav`).

**MUNT is needed for the ten tracks that the GM branch of the CD does not
have** (the theme of the title screen and nine sound effects): they are
rendered from the MIDI of the MT-32 branch by the software Roland MT-32.

    python3 tools/audio/prepare_audio.py ... \
        --mt32-roms /path/to/the/roms --mt32-tool /path/to/mt32emu-smf2wav

Without the renderer of that branch the conversion stops with an error, on
purpose: a delivery that quietly misses ten tracks is worse than one that
says where they are.

Next: [Running the port](RUNNING.md)
