# SUBTASK W7c-3 (implementer): THE PORT READS ENGINE TABLES FROM JSON

**Date:** 16.11.2026, 01:40 MSK. **Wave:** W7c. **Your layer:** `lolcore/game/**`.
**My layer:** `lolcore/data/**`, `tools/kyra/**`, `docs/port/**` — do not touch.

## 0. CONTEXT (brief)

The port currently reads the binary `port/data/kyra.dat` (ScummVM engine archive, 77 tables,
13 430 bytes of data). We are converting these tables into **human-readable JSON** (not byte
arrays, but named fields with types and descriptions). Your part is **the port code**: it must
take tables from JSON, not from the binary.

**The format contract is law:** `docs/port/notes/KYRA-JSON.md`, section
«The format of the file (version 2)». Read it first, before coding. If the contract
contradicts the port code — **do not silently fix the contract**, write to me in the report which point
does not match, and do the rest.

## 1. WHAT TO DO (three subtasks, in order, one commit per step)

### W7c-3a — JSON reader in the resource layer (without switching the source!)

```
where:  lolcore/game/resource/staticres.cpp  (loadStaticResourceFile, checkKyraDat,
                                             loadIdMap, prefetchId)
      + a new file alongside, e.g. lolcore/game/resource/staticres_json.{h,cpp}
what:  a class/function that reads a v2 format file and returns a table by id:
      bytes (for raw and lol_* types) or a list of strings (for the strings type).
      The table reader type comes from the file's "type" field: raw, strings, lol_char_data,
      lol_spell_data, lol_compass_data, lol_flight_shp_data, lol_button_data.
      Type readers (loadCharData etc.) DO NOT CHANGE: they continue to work
      on bytes; the port gets the table bytes and parses them as before.
how:  JSON parser: in the ScummVM 2026.4 tree it is NOT in common/. Take a ready-made one:
      upstream ScummVM (master) common/json.{h,cpp} — GPLv3, compatible with our code,
      ScummVM attribution is already in the tree. Own parser — only if the ready-made one
      does not fit, and then explain in the report why it did not fit.
      Pulling heavy dependencies (rapidjson etc.) without approval is forbidden.
test: a small JSON file with one table (example — in the contract, section
      «The format of the file (version 2)»): the reader must return exactly the same bytes
      as are in the archive. The test is in the tree, runs without network.
```

### W7c-3b — switching the source (when I put the v2 file in place)

```
what:  the port takes tables from the file (path — next to other engine data in the game tree;
      choose a path that your resource search finds, and write it in the report),
      reading port/data/kyra.dat is removed; in the sources (lolcore/**, host/**)
      not a single mention of "KYRA.DAT" remains.
      While the v2 file is absent — do not start this step, I will put it in place and tell you.
```

### W7c-3c — regressions

```
sh docs/port/acceptance/check_voice_naming.sh          -> rc=0
python3 docs/port/acceptance/check_wav_manifest.py --manifest tools/audio/manifest.tsv \
        --wav-root game/audio/wav                        -> rc=0
python3 docs/port/acceptance/check_midi_manifest.py --manifest tools/audio/manifest.tsv \
        --midi-root game/audio/midi --expect-counts      -> rc=0
```

## 2. ACCEPTANCE CRITERIA (one requirement — one criterion)

```
(a) the JSON reader returns the same bytes as the archive (test in the tree, no network);
(b) after W7c-3b there is not a single mention of KYRA.DAT in the sources;
(c) check_voice_naming.sh -> rc=0;
(d) WAV and MIDI manifests -> rc=0;
(e) check_kyra_json.sh (my file acceptance) -> rc=0.
```

## 3. PROHIBITIONS

```
* do not silently change the format contract (see §0);
* do NOT commit the data file (reference) into the published code: it remains
  a reference file, it is not in the published code tree;
* do not rewrite history, do not force-push; commit after each step;
* do not overwrite other people's files and artifacts, backup — copy;
* you cannot invent table semantics: if a field is not named — leave it as is;
* do not read the whole repository in a row: first the reader, then the test, then the switch.
```

## 4. IF YOU GET STUCK

Write in the report: what exactly is not working and from what point. Do not spin in one place:
do what you can, commit, and write what remains. A short report is more important than a long one.

## 5. WHAT IS READY ON MY SIDE

```
docs/port/notes/KYRA-JSON.md        format contract v2 (law for both sides)
docs/port/TASK-W7c-json-tables.md   the whole W7c wave, decomposition
tools/kyra/make_kyra_json.py        table file generator (my layer)
docs/port/acceptance/check_kyra_json.sh  my file acceptance
```
