# Publication plan — five steps to a published project

**Goal.** A standalone public project — own repository, own history — that:

* runs on **Linux, Windows and Android**;
* contains **no line of the original game's code and no binary file of the
  original game**: only modern-format assets (PNG, WAV, JSON) and our own code;
* ships the audio, the graphics and the game logic as modern data, with every
  licence and attribution honoured.

The legal notice of the published repository is `docs/port/PUBLISHED-README.md`
(accepted). This document is the work plan: five steps, each with a check.

*Licences, in one line:* code — GPLv3, with the upstream project credited in
`AUTHORS`/`NOTICE` (our port is written on the basis of their work; we ship
our own core, not their framework); content packs — a free non-commercial
licence with attribution to the original authors.

*How it runs:* Mavis plans and reviews each step and writes the objective
check; the executor implements it; the step closes when the check passes.

---

## Step 1 — The port

**What:** our own engine core plus the platform hosts, for three targets.

**Work**

1. Keep the core clean: `lolcore/` (game systems) and `host/linux/` (X11 host:
   window, input, mixer, save files) — no reference to the original game, no
   reference to the upstream framework.
2. **Linux**: build, package, run (works today; needs the publication-grade
   cleanup).
3. **Windows**: a Win32 host layer mirroring the X11 one — window, input,
   mixer, save files, cursor — plus a build recipe and a zip.
4. **Android**: activity + surface, touch input, platform audio, app-private
   saves, APK build, pause/resume.
5. Replace the upstream engine-data table with our own resource table: the
   published tree carries no upstream data file.
6. Build system: one generator (CMake) → three targets; no network beyond the
   pinned dependencies; a clean-container build in CI.

**Done when**

* fresh clone → configure → build → headless smoke test on all three targets;
* no upstream file, no upstream path, no original identifier in the tree;
* attribution headers present in every derived file; `COPYING`, `AUTHORS`,
  `NOTICE` complete.

---

## Step 2 — Audio: MIDI music and SFX *(in progress)*

**What:** every sound the game plays comes from a modern WAV in the content
pack. The runtime resolves *(content id, track index)* → file; the unit of
delivery is the pair, not "the song" (the game plays one track inside a file).

**Work**

1. Conversion pipeline (private): original containers → MIDI → WAV
   44100/16/mono. Done: 341 VOC + 21 XMI + 19 ADL → 622 WAV + 281 MIDI.
2. Runtime: resolve *(content id, track index)* → WAV, play through the mixer,
   without breaking frame parity with the oracle (sound must not change the
   frame timing).
3. Manifest with provenance per item: source, transformation class, tool,
   licence.
4. Gates: sample rate, depth, channels, duration, no digital silence as
   content, no truncation.
5. For publication: the derived bank ships in the content pack under the
   content licence with attribution. In parallel we prepare **our own** bank
   from an authored sound specification — the fallback that keeps the project
   publishable if the derived pack is ever withdrawn.

**Done when**

* the game plays music and SFX from the WAV pack;
* `check_wav_manifest.py` → rc=0 (failed=0, excluded=137);
  `check_midi_manifest.py` → rc=0;
* the runtime contains no reader for an original audio format.

---

## Step 3 — Graphics: sprites to PNG

### 3.1 — and all sprites regenerated in ComfyUI at high resolution

**What:** the published art is PNG, and the shipped set is produced by our own
pipeline at a resolution the 1994 original never had.

**Work (3)**

1. Decode the original sprite containers → PNG (development side only).
2. **Keep the original member names.** The manifest's pointers stay the ones
   the game uses (`sfx/voc.pak/CROWCAW.wav`, `music/<file>/<file>-<N>.wav`).
   Anonymised ids (`snd0923.wav`) make the content impossible to debug,
   impossible to compare against the game, and impossible to mod — the names
   are provenance, and they stay.
3. The runtime loads PNG only.

**Work (3.1)**

1. A text brief per asset — subject, silhouette, palette, style. This is a
   writing task and it decides the result.
2. Pipeline: text → image → normalise (trim, alpha, colour policy) →
   resolution ladder.
3. **Text-conditioned only**: an original bitmap never enters the model.
4. Pin model, revision, seed and parameters; provenance per asset.
5. Human review of every asset against its brief.

**Done when**

* every sprite the game needs exists as PNG and is referenced from the pack;
* the regenerated set covers every sprite that ships;
* every published PNG carries a provenance record.

---

## Step 4 — VFX: the animations as PNG frame sequences

**What:** the animation containers (135 members, 1994) become PNG sequences in
the content pack.

**Work**

1. Format:
   `content/anim/<id>/manifest.json` + optional shared `bg.png` + frames.
2. A frame is either a **full frame** PNG or a **delta**: a rectangle over the
   shared background.
3. Manifest per frame: mode, rectangle, duration, disposal.
4. Runtime player: background + delta rectangles composited into the
   framebuffer.
5. Measure and report the size difference (full frames vs background + delta).

**Done when**

* every animation is a PNG sequence + manifest;
* the player reproduces the reference frames pixel-exactly (the frame gate);
* the size report exists.

---

## Step 5 — Game logic as human-readable JSON

**What:** everything gameplay — scripts, levels, items, monsters, NPCs,
dialogue, rules, progression, save state — expressed as JSON a person can
read, diff and review.

**Why it is the hard one:** the original logic is a stack language spread over
many files, with implicit control flow, global state and data tables. This
step is therefore split.

| # | slice | done when |
|---|---|---|
| 5.1 | core schema, loader, validator, reference renderer | a JSON document loads, validates and renders a deterministic frame |
| 5.2 | dialogue and text model (text lives in tables, logic in keys) | a dialogue graph round-trips and plays |
| 5.3 | items, inventory, economy | items are data; the inventory is driven by data only |
| 5.4 | creatures, combat, AI parameters | a creature is a record + behaviour parameters |
| 5.5 | NPCs, schedules, triggers, events | behaviour = schedule + rules, no code |
| 5.6 | levels, maps, navigation, encounter tables | a level is a graph of nodes + links, loadable and walkable |
| 5.7 | progression, quests, save/load, replay | a save is JSON; a replay is JSON; both diffable |

**Rules for the whole step**

* ids, not paths; every document carries a schema version;
* no hidden state — whatever the game remembers is in a save document or a
  world-state document;
* deterministic: the same documents plus the same inputs give the same
  outputs;
* the validator runs in CI — unknown keys, dangling ids, unreachable nodes and
  cycles are errors;
* content lives in packs: a user can drop in their own.

**Done when**

* the vertical slice (5.1) plays;
* every sub-step has a validator and a sample pack;
* every system of the reference implementation has a row in the mapping table.

---

## Then — publish

1. **Export** the port from the development repository by an explicit
   allow-list into a **new repository with a new history**. The development
   history holds the original data and must never be published; the export is
   the only publish path.
2. **Two trees**: the code (GPLv3) and the content pack (free non-commercial
   licence + attribution to the original authors).  The pack is the whole tree
   `game/audio/`, and the index of the names (`game/audio/wav/index.tsv`) is a
   part of it: it is what the port resolves the name of a sound into a file,
   so it ships with the sounds and never with the code.
3. **Scan the export**: no original bytes, no original container magic, and no
   incidental original identifiers outside the attribution files (`AUTHORS`,
   `NOTICE`, `CREDITS.md`) and the content pack itself — the pack's file names
   and its manifest are provenance and keep the game's own names, so the
   content stays debuggable and moddable. The project's own identity (its
   name, the branding, the docs) stays neutral.
4. **Release** for the three targets, with the licence bundle attached, and a
   note that says what the project is and what it is not.
