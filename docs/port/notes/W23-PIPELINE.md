# W23-PIPELINE: one command makes the whole tree of the assets of the port

This is the last wave of the plan of the operator: the extensions are all
done, and the plan asks for the pipeline that ties them together (the section
8 of `docs/port/notes/W9-EXTENSIONS-PLAN.md`):

*Target.*  One command takes the ISO of the game and produces the whole tree
of the assets of the port: the pack of the PNGs, the data of the port (the
index of the graphics, the palettes of the pictures, the fonts, the
dialogue, the music, the voice), the scripts of Lua and the manifests with
the digests of everything.

*Criterion.*  The pipeline runs from a clean tree and the digests of the
assets are the ones of the manifests; the criterion is red when a file of the
manifest is missing or when a digest does not match.

## What the pipeline is

The driver of the pipeline is `tools/build_port_assets.py`.  It runs the
tools of the waves one after another, in the order of the waves:

| step | the tool | what it makes |
|------|----------|---------------|
| the pack of the colours (W9) | `tools/graphics/build_pack_colours.py` | the PNGs of every figure of the game and the palettes of the pack |
| the index of the graphics (W9) | `tools/graphics/build_port_data.py` | `port/data/graphics-index.json` |
| the fonts (W12) | `tools/graphics/build_port_fonts.py` | `port/data/fonts.json` and the atlas of the glyphs |
| the cinematics (W13) | `tools/build_port_tim.py` | `port/data/tim.json` |
| the text (W14) | `tools/build_port_text.py` | `port/data/text.json` |
| the blocks (W16) | `tools/build_port_blocks.py` | `port/data/blocks.json` |
| the walls (W17) | `tools/build_port_wll.py` | `port/data/walls.json` |
| the maps (W18) | `tools/build_port_maps.py` | `port/data/maps.json` |
| the transparency (W19) | `tools/build_port_transparency.py` | `port/data/transparency.json` |
| the decorations (W20) | `tools/build_port_decorations.py` | `port/data/decorations.json` |
| the text of the cinematics (W21) | `tools/build_port_dip.py` | `port/data/dip.json` |
| the list of the files (W22) | `tools/build_port_filedata.py` | `port/data/filedata.json` |

The pipeline has four modes:

```
# build the assets of the tree and write the manifest
python3 tools/build_port_assets.py --iso-dir game/_iso/DATA

# build the assets into a clean tree and write the manifest
python3 tools/build_port_assets.py --work /tmp/assets

# check the tree of the port against the manifest
python3 tools/build_port_assets.py --check

# build the assets into a clean tree and compare them with the tree
python3 tools/build_port_assets.py --verify --work /tmp/assets
```

The steps that read the members of the language layer (the fonts, the
cinematics, the index of the graphics, the text) take the layer of the
language (`--layer-dir game/_iso/DATA/ENG`): without it the conversions hold
fewer members than the tree of the port has.

## The manifest

The manifest of the assets is `port/data/assets.json`:

* **the assets**: every file the pipeline makes - the name of the file, its
  size, the digest of its bytes and the tool that made it;
* **the trees**: every tree of the assets - the count of the files and the
  digest of the tree.  The digest of a tree is the digest of the list of its
  files (the path of the file and the digest of its content, in the order of
  the path), so it does not depend on the order the files were made in.

The stamp of the build (the commit a file was made from) is not a part of the
content of the file: the digest of the content ignores it, so the criterion
does not go red every time the tree is committed.

Two trees of the assets are **not** built by the pipeline, and the manifest
says so: the scripts of Lua (`docs/port/scripts`) are a translation, and the
music and the voice (`game/audio/wav`) are a rendering (the MT32 of the
game).  They are in the manifest with the digest of the tree, so the criterion
knows what the tree of the port is.

The pack of the colours keeps its own detailed manifest
(`game/graphics/png/manifest.tsv`, one row per PNG with the digest of the
picture); the manifest of the pipeline holds the digest of the tree of the
pack.

## The measurement

The conversion of the waves, from the CD build, in one run:

| the assets | the result |
|---|---|
| the 11 files of the data of the port | the same bytes, one to one |
| the atlas of the glyphs (7 files) | the same bytes |
| the pack of the colours | 8057 pictures, every one of them the same bytes |

The criterion of the wave (`tools/check_port_assets.sh`):

```
=== the check of the tree of the assets against the manifest
the check of the assets: 19 assets and 3 trees, every digest is the one of the manifest: ok
=== the pipeline from a clean tree
the pipeline from a clean tree: every digest is the one of the manifest: ok
the tree of the port holds 1819 file(s) that the pipeline does not make (the leftovers of the earlier censuses of the palette)
the file of the palettes of the pack of the tree holds 106 member(s) that the pipeline does not make (the leftovers of the earlier censuses of the palette)
the criterion of the wave W23: ok
```

The pack of the tree of the port holds 1816 pictures that the pipeline does
not make: they are the leftovers of the earlier censuses of the palette (the
census of today covers the members that are drawn, and the pictures of the
members that are not drawn are in the pack of the tree, but the pipeline does
not bake them again).  The criterion says so out loud, and the pictures the
pipeline does make are in the pack of the tree with the same bytes.

## What the criterion can not judge

The pipeline does not build the sound and the scripts: the sound is a
rendering of the MT32 of the game, and the scripts are a translation into
Lua.  The trees of them are in the manifest, and the criterion checks their
digests, but the pipeline does not make them again.

The criterion of the wave does not run the game: the game does not read the
manifest.  The criterion is a criterion of the tree of the assets, and the
criterion of every wave (the trace, the gate and the census) is the criterion
of the runtime.

## The credit

The tools of the waves are the tools of the waves: every step of the pipeline
is a tool that the wave of the format wrote, and the format of every file was
read out of the port itself.  The reference repository
<https://github.com/KForestland/lands-of-lore-1-re> (MIT) has no pipeline of
the assets.  What the wave takes from the reference is the **approach**: the
data of the game is written down in the data of the port, and the notice of
the copyright of the reference travels with it.  The notice is in
`tools/graphics/PROVENANCE.md` and in `docs/port/notes/REFERENCES.md`.
