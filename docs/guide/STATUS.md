# Status and milestones

[Back to README](../../README.md)

This page is the current status of the project: what was wanted, what is done,
what is in progress, what is planned, and where the project goes.  The state is
that of the release [0.1.3](../../CHANGELOG.md) (24.12.2026).

## Where the project goes

An independent C++ engine plays *Lands of Lore: The Throne of Chaos* with not
one original byte of the game: everything the engine reads — the pictures, the
sound, the scripts, the tables and the levels — is made out of your own copy of
the CD by the pipeline in the modern file formats (PNG, WAV, JSON, Lua) and is
served by our own engine, on Linux and Windows.  The same data tree is the raw
material for the next step: a port to a modern engine (UE5.9 or other).

## The milestones

| # | the milestone | the status | progress | what is there |
|---|---|---|---|---|
| 1 | **Own game engine** | done | 100% | the independent C++ engine (derived from ScummVM 2026.4.0), the hosts of Linux x64 and Windows x64, the CI builds both |
| 2 | **Assets extraction and decomposition in the original file formats** | done | 100% | the pipeline decodes every container of the game |
| 3 | **Engine runs on the decomposed assets** | done | 100% | our engine plays the decomposed tree |
| 4 | **Assets conversion to modern file formats** | done | 100% | — |
| 4.1 | in-game music | done | 100% | WAV |
| 4.2 | in-game SFX | done | 100% | WAV |
| 4.3 | actors' voice | done | 100% | WAV |
| 4.4 | graphics (GFX) | done | 100% | PNG |
| 4.5 | in-game animations | done | 100% | the frames of the animations |
| 5 | **Other game assets** — the game logic (pseudo-assembler), the static data of the game (levels, tables, …) and the savegames (JSON) | done | 100% | Lua and JSON |
| 6 | **Engine runs on modern file formats** | done | 100% | the runtime reads the modern tree, not one file of 1994 |
| 6.1 | the extra work for the GFX assets — depalettization | done | 100% | the palette is baked into the pictures |
| 7 | **Assets improvement pipelines** | in progress | — | — |
| 7.1 | improvement of the music, SFX and the original EN voice | optional — deferred | — | the rendered audio is final: the improvement is not needed |
| 7.1.1 | neural voice regeneration for the official translations (FRE, GER, ES, JAP) and the unofficial RUS, from the original voices of the ENG version | not started | — | — |
| 7.2 | GFX upscale ×4 via SeedVR2 | in progress | 95% | the glyphs and the small assets (the short side of 1..3 pixels) are done by the nearest neighbour |
| 8 | **Engine runs with GFX upscaled ×4** | done | 100% | the runtime reads the pack of the factor 4 (AssetsImproved, manifest_x4.tsv) |
| 9 | GFX improvement via neural networks (complete redrawing) | in progress | — | — |
| 10 | in-game animations improvement via neural networks | in progress | — | — |
| 11 | **Port to UE5.9 or other game engines** | not started | — | the modern data tree is the raw material |

The status model: **done** — 100%; **in progress** — the percentage where there
is an estimate; **not started**; **optional — deferred** — the work is not needed
now and is not planned.

**Milestones 1–10 are the necessary minimum before the port to another engine
(11).**  That is the ordinary engineering order: skip at least one of them and
starting 11 makes no sense — it will be a failure by construction.

## What is done

Milestones **1–6** and **8** are complete: the engine of our own, the extraction
and the decomposition of the original formats, the conversion of the assets to
the modern formats (music, SFX, voice, GFX, animations), the game logic, the
static data and the savegames (JSON), the engine that runs on the modern tree
and on the pack of the GFX upscaled ×4; the depalettization of the GFX assets
is done.  The pipelines of the assets improvement are
started: the upscale ×4 via SeedVR2 (7.2) is at 95% — the remaining pictures
(the glyphs and the small assets of the short side of 1..3 pixels) are done
by the nearest neighbour by the rule.

## What is next

* **7.1.1** — the neural voice regeneration for the official translations (FRE, GER, ES, JAP) and the unofficial RUS, from the original voices of the ENG version (not started);
* **9** — the GFX improvement via neural networks (complete redrawing);
* **10** — the in-game animations improvement via neural networks;
* **11** — the port to UE5.9 or other game engines (not started).

The **7.1** (the improvement of the music, SFX and the original EN voice) is
not needed: the rendered audio is final, so the work is optional and deferred;
the neural voice regeneration for the translations (7.1.1) is a separate work
and is not started.

## See also

[Project overview](OVERVIEW.md) · [Asset pipeline](ASSETS.md) ·
[Graphics and upscaling](GRAPHICS.md) · [Gates and continuous checks](GATES.md)

Next: [Legal notice](LEGAL.md)
