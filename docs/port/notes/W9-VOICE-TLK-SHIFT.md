# W9-VOICE-TLK-SHIFT — root of "the king calls the hero by a foreign name": a one-entry shift when building the pack

Operator report (21.11.2026), items 5, 6, 8: "the guard in the keep keeps calling me Akshel",
"the guards before the throne room speak completely different text, not according to the script",
"the king calls me Akshel, and then Kieran".

**Root cause found, proven and measured.** This is not an engine defect and not a static defect: it is a **one-entry
shift when parsing the `.TLK` container in the pack builder**. Every voice in the shipped pack
contains the entry of the **next** container member, not its own.

## Where exactly

`tools/audio/extract_voice.py`, function `talk_members()` (lines 67–100), the executor layer.

```python
entries.append((name, offset))     # offset = u32 IMMEDIATELY AFTER the name
...
bounds = sorted(offset for _, offset in entries)
for name, offset in entries:
    i = index_of[offset]
    end = bounds[i + 1] if i + 1 < len(bounds) else len(data)
    out.append((name, offset, end - offset, data[offset:end]))
```

The builder assumes that the u32 after the name is the **start** of the member's data, and the end is the next offset.
Upstream assumes the opposite.

## What upstream does (oracle)

ScummVM 2026.4.0, `engines/kyra/resource/resource_intern.cpp`, `ResLoaderPak::load` (lines
292–355):

```
layout:  [u32 first][name0 NUL][u32 e0][name1 NUL][u32 e1] ...
member(name_i) = [e_{i-1}, e_i)          e_{-1} = leading u32
a member with an empty range is not stored
two entries with the same name: the LAST one wins   (_files[name] = entry, lines 75–77)
```

That is, the u32 after the name is the **end** of the member; the start of the member is the end of the previous one.

The correct parsing **already exists** in the repository: `tools/pak_parse.py` (`parse_pak_bytes`) — it is a
verbatim port of `ResLoaderPak::load`, and it parses `.TLK` correctly. The only error is that
`extract_voice.py` uses **its own second** parser `talk_members()` for talk files.
PAK containers (`voc.pak`, `introvoc.pak`, `general.pak`, …) go through `pak_parse` and are therefore
correct.

## Evidence (measurements, not reasoning)

### D1. Rule A (upstream) covers the container data without a single gap; rule B (builder's) does not

```
=== TLK 01.tlk ===
size=26406632  leading u32 (start of first file)=6640  names=506
upstream rule A : sum of range lengths = 26399992 ; bytes after last range = 0 ; total = 26399992
shifted   rule B : sum of range lengths = 26355877 ; ORPHANED audio at the start = 44115 bytes
  => A tiles the data area exactly: YES
  => B orphans 44115 bytes of audio that no name can reach
```

Across all 30 containers: **30/30** exact coverage under rule A; under rule B, in each
container **44115 bytes** were orphaned (= 1 323 450 bytes total) and the last member is empty.

### D2. The Creative Voice File magic sits at the start of **every** member only under rule A

```
container            members  A-magic  B-magic
00.tlk                  349      349      348
01.tlk                  506      506      505
...
TOTAL                  4912     4912     4882
```

Under rule A: **4912/4912** members start with `"Creative Voice File"`. Under rule B — 4882,
and 30 members (the last in each container) are empty.

### D3. The pack manifest matches the **shifted** rule, not upstream

```
manifest sha256_source == upstream rule A: 7 ; == builder rule B: 4883
```

Of 4883 distinct pairs (container, name), **7** matched upstream — these are exactly the cases where
adjacent members turned out to be identical bytes. The remaining 4876 are shifted.

### D4. The delivered WAV carries the recording of the **next** member

```
member asked by the game | upstream member whose audio it carries
  075_0.01     -> 076A0.01   (delivered file == upstream 076A0.01 : True)
  076A0.01     -> 076C0.01   (delivered file == upstream 076C0.01 : True)
  076C0.01     -> 076K0.01   (delivered file == upstream 076K0.01 : True)
  076K0.01     -> 076M0.01   (delivered file == upstream 076M0.01 : True)
  076M0.01     -> 077A0.01   (delivered file == upstream 077A0.01 : True)
```

Summary across all 30 containers:

```
TOTAL members=4912   own-A=7   next-B=4846   empty=59   no-row=0
```

That is, **4846 of 4883** members (99.2 %) carry someone else's recording.

### D5. The delivered file in the operator's tree is exactly this one

```
076C0.01  manifest sha256_wav 307330301f27d269  file 307330301f27d269  MATCH
          samples 70324  source_rate 22050  wav_rate 44100
076K0.01  manifest sha256_wav 19a6bce89ffc0277  file 19a6bce89ffc0277  MATCH
```

And the md5 of the delivered file in the executor's tree and in the operator's tree match
(`f21ca243cdcb0ec7952df18d462eb6ce`) ⇒ the defect made it into the delivery.

## How this explains the operator's symptoms

In the talk file, **four recordings of one line** sit next to each other — one for each hero: `A`
(Akshel), `C` (Conrad), `K` (Kieran), `M` (Michael). The letter is the first letter of the hero's name
(`sound/sound_lol.cpp:34-43`: `speaker = _characters[speaker].name[0]`).

In **28 of 30** containers these four recordings sit **consecutively**:

```
203 075_0.01 10561536
204 076A0.01 10596199
205 076C0.01 10629615
206 076K0.01 10664816
207 076M0.01 10693879
```

A shift by one recording gives exactly what the operator described:

| what the game requests | what is in the pak | what the player hears |
|---|---|---|
| `076C0.01` (hero Conrad) | entry `076K0.01` | "…Kieran" |
| `076K0.01` (hero Kieran) | entry `076M0.01` | "…Michael" |
| `076M0.01` (hero Michael, last in the group) | entry `077A0.01` | **completely different text** — the first entry of the next line |

This is symptom 8 ("the king calls me Akshel, and then Kieran"), symptom 5 ("the guard in the kip
calls me Akshel") and symptom 6 ("the guards say completely different text" — this is the last
member of the group, the shift jumps to the next line). Symptom 7 (mouth animation does not follow
the sound) is explained by the same thing: someone else's line of a different length is playing.

## What is NOT the root cause (checked and ruled out)

* **Engine code.** The letter selection path, `%n` substitution, `characterSays`, `addCharacter`,
  `selectIds[]` — in the port they match upstream character for character (`sound/sound_lol.cpp:34-130`,
  `text/text_lol.cpp:312`, `engine/lol.cpp:920-923, 1181, 1266, 1895-1909`).
* **Statics.** 9/9 matches, `_charDefsKieran`/`_charDefsAkshel` — no discrepancies.
* **PAK containers.** Parsed via `pak_parse` (upstream port) ⇒ match upstream:
  524 manifest lines, 0 discrepancies (in `common/general.pak` 42/42 against `DATA/GENERAL.PAK`).
* **Fallback path with `_`.** This is upstream behavior, not a defect: the name `000C0.01` **does not exist**
  in the `01.tlk` container and there is only `000_0.01` there too; upstream tries `file1` (with a letter) and
  then `file2` (with `_`) the same way. Therefore the criterion "number of fallbacks to `_` equals zero" from the plan
  `TASK-W9-AUDIO-DEFECTS.md` (line 14) is unattainable even for a correct pak and must be
  removed.
* **Mixer.** My layer (A1: voice end by game clock, `108211e2`) has nothing
  to do with this defect.

## Acceptance instrument

`docs/port/acceptance/check_tlk_members.py` (Mavis layer). The oracle is `tools/pak_parse.py`
(upstream port), not a second parse by the same author: comparing "manifest ↔ my parser" would be
circular.

```
containers=30  members=4883  empty=0
C1 the manifest names the bytes of the member : 7 ok / 4876 bad
C2 the ranges tile the data area                : 0 bad
C3 the magic at the start of the member         : 4883 ok / 0 bad
C4 the delivered WAV is the file of the manifest: 7 ok / 0 bad
C5 the index points the name to that WAV        : 7 ok / 0 bad

FAIL: 4876 problems
```

The script has a subject (4883 members) and is currently **red**; after rebuilding the pak it should
become green.
