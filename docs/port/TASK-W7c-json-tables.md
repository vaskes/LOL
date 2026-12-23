# TASK W7c (15.11.2026, 15:40 MSK): ENGINE TABLES — FROM "BYTES INTO JSON" TO HUMAN-READABLE JSON

**Status:** task assigned, **execution postponed** — Mavis has no tokens, they will appear
in about 8 hours. Below is the full plan so as not to start over and not lose time.

**Who does what.** Data schema and generator — **Mavis** (`lolcore/data/**`, `tools/kyra/**`,
`docs/port/**`). Translating the port code to the new format — **executor** (`lolcore/game/**`).
The executor's task for the translation (**corr28**) is removed from the gateway queue and will be rescheduled
**after** the schema is ready: rewriting the port for the current "byte" JSON and then
redoing it again — double work.

---

## 0. OPERATOR'S ORDER (15.11.2026, 15:27 MSK), verbatim

> "the next task - reverse engineering static-data.json, right now these are arrays of bytes, or strings,
> definitely bytes are loaded into variables or also arrays, we need the names of variables,
> arrays (from upstream and port), as well as their real purpose entered into this json so that it is
> true human readable. right now it is no different from a binary in essence, just the file format is json
> and not bin"

---

## 1. What exists now

```
/opt/refs/kyra-static/static-data.json   101 792 B — reference, outside the repository tree
                                           77 tables, 13 430 bytes of data
                                           values: byte arrays (list[int]) or strings
tools/kyra/make_kyra_json.py              generator: KYRA.DAT -> JSON, --check mode
docs/port/notes/KYRA-JSON.md              format, provenance, contract for the port
docs/port/acceptance/check_kyra_json.sh   acceptance (4 items)
```

**The problem (exactly as ordered):** the JSON differs from the binary only in file type. It is not
human-readable: it has neither field names, nor purpose, nor types. A person cannot understand
what these numbers are from it.

**License boundary (not up for discussion, already decided):** the tables are extracted from DOS game files ⇒
this is a **reference**, it does not go into the published code (see commit `3a8f6ce9`). Everything done
in this task is **generator + schema + description**; the data file itself remains a reference.

---

## 2. Where to get names and purpose (sources, all on the host)

```
upstream ScummVM  /opt/lol/scummvm-2026.4.0/engines/kyra/resource/staticres_lol.cpp
   type readers:  loadCharData:52  loadSpellData:102  loadCompassData:125
                  loadFlyingObjectData:142  loadButtonDefs:159
   there too — meaningful field names and comments
our port         /opt/lol/lolcore/game/resource/staticres_lol.cpp
   type readers:  loadCharData:67  loadSpellData:117  loadCompassData:140
                  loadFlyingObjectData:157  loadButtonDefs:174
   table calls:  lines 270-370 (loadRawData/loadStrings) — hence the port's variable names
   staticres_rpg.cpp:79 — tables shared with RPG games
```

**Naming rule:** the field name is taken from upstream (where it is meaningful), if upstream
has no name — from the port (variable name), if it is absent there too — the field remains **without an invented name**
(see §4, the "do not invent" rule).

---

## 3. What to do (Mavis)

### 3.1 Map "table → reader → structure"

For each of the 77 tables record: who reads it (file:line), what type it is, what
fields it has and what each field means. Five types are read by typed readers — their
structures are known exactly:

```
kLoLCharData      kLoLCharacterDefs      1 170 B   5 upstream readers
kLoLSpellData     kLoLSpellProperties     476 B
kLoLCompassData   kLoLCompassDefs          128 B
kLoLFlightShpData kLoLFlyingObjectShp       65 B
kLoLButtonData    kLoLButtonDefs          1 710 B
```

The remaining 57 "raw" tables are analyzed by their place of use in the port (`staticres_lol.cpp`,
`staticres_rpg.cpp`) and by upstream — where the table is read in the game code.

### 3.2 New JSON format

```
- no byte arrays except explicitly marked remainders (see §3.3)
- numbers — typed by meaning (uint8/int8/uint16/int16/uint32), not "list[int]"
- strings — as strings (lists of names remain lists of names)
- each table has: name, type, size in bytes, purpose (doc), list of fields
- each field has: name, type, purpose (doc), source (upstream/port:line)
- doc — plain text in the "doc" field (JSON has no comments)
```

Example (format, not data):

```json
"kLoLMusicTrackMap": {
  "doc": "Music map: for each track — file stem, track index in the ADL file, number.",
  "bytes": 240,
  "fields": [
    { "name": "stem", "type": "char[8]", "doc": "name of the .ADL file without extension" },
    { "name": "trackIndex", "type": "uint8", "doc": "track index inside the .ADL" },
    { "name": "trackNo", "type": "uint8", "doc": "track number in the music list" }
  ],
  "records": [ { "stem": "...", "trackIndex": 0, "trackNo": 1 }, ... ]
}
```

### 3.3 The "do not invent" rule (strict)

If a field's structure cannot be proven (no reader, no use in code) — **do not invent
name and meaning**: leave the field as `raw` with an honest note "structure not established", and record
this in the doc note as an open question. False semantics in JSON is worse than its absence.

### 3.4 Round-trip (main criterion)

The new JSON must **assemble the same bytes** that are in the archive, byte-for-byte. This proves
that the structural interpretation distorted nothing. Verification — in the generator (`--check`) and in
acceptance.

### 3.5 Generator and acceptance

```
tools/kyra/make_kyra_json.py   rewrite: parse tables into structures per the §3.1 map
                                and write the new format; --check — round-trip
docs/port/acceptance/check_kyra_json.sh   new items: (a) validity, (b) no byte arrays
                                without a mark, (c) every field has a doc, (d) round-trip
docs/port/notes/KYRA-JSON.md    new schema + map "table → fields → source"
```

---

## 4. What the implementer does next (corr28, will be re-posted)

Convert the port from binary `port/data/kyra.dat` to JSON: same tables, same ids, same reader
type, but the source is a file. Calls `loadRawData(kX)` / `loadStrings(kX)` in the game code do not change.

Acceptance criteria (one requirement — one criterion):

```
(a) check_kyra_json.sh -> rc=0 (validity, no raw arrays without a marker, doc on fields, round-trip)
(b) check_voice_naming.sh -> rc=0 (regression: voice of a line, of a charge, level text)
(c) WAV and MIDI manifests -> rc=0 (W7b regression)
(d) there is not a single mention of KYRA.DAT in the port sources
(e) the bytes of the tables that the port reads match the checksums
```

---

## 5. Limitations

```
* the published code contains no bytes or tables of the original — the data file remains the reference;
* do not rewrite history: changes go in as new commits;
* the generator is the only source of the file: do not edit the file by hand;
* do not invent semantics (§3.3);
* every field has a source (upstream/port:line), otherwise the field is not accepted.
```
