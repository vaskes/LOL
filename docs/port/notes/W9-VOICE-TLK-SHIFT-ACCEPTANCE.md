# W9-VOICE-TLK-SHIFT — acceptance of talk-file voices: B2

**Mavis, 01.12.2026.** The numbers are mine, taken on the bench on 01.12.2026. The instruments are
mine, in the tree: `docs/port/acceptance/`.

## What the defect was

The operator (21.11.2026) heard a foreign voice in the lines. My diagnosis of 21.11
("the game falls back to a name with `_`, and this is a line from another talk file ⇒ a foreign
voice") was withdrawn: the name is requested correctly, there is no fallback to the character's voice.

The real root is a **one-record shift** when parsing the talk-file container:
`tools/audio/extract_voice.py::talk_members()`. The member name was taken from the container
table correctly, but the data boundaries were one record further on: each member
got the bytes of the next one. It sounded like "a neighbor's line".

## What the implementer did

* `talk_members()` was rewritten to use `tools/pak_parse.py::parse_pak_bytes` — this is a port
  of the upstream loader `ResLoaderPak::load` (ScummVM 2026.4.0,
  `engines/kyra/resource/resource_intern.cpp:292-355`), and the second
  upstream rule was added: when two records share one name, the **last** one wins
  (`_files[name] = entry`).
  There is one format oracle — a second parser by the same author was not written.
* Added the `--talk-only` mode: only talk containers are rebuilt, the lines
  of other sets in the manifest are left untouched.
* Rebuilt 30 containers, overwrote 4876 WAVs, rebuilt
  `tools/audio/manifest.tsv` and `game/audio/wav/index.tsv`.
* His own check (his instrument, his numbers): "containers matching the
  oracle: 30 bad: 0», «same sha256_source: 7, changed: 4876», «0 new LFS
  objects" — that is, the contents of the files were rearranged between paths, no new
  objects appeared.

## How it was measured

1. **Discriminating instrument** — `docs/port/acceptance/check_tlk_members.py`
   (C1–C5). Format oracle: the upstream port `tools/pak_parse.py`, not the code under
   test (`extract_voice.py::talk_members`). C1: the bytes of each member equal
   the bytes that upstream returns by the rule
   `member(name_i) = [e_{i-1}, e_i)`.
2. **Regression guard** — `docs/port/acceptance/check_voice_naming.sh`: the port
   must open the voice of the first line under the game's name
   (`voice/tlk/01/000_0.01.wav`), must not fall back to the character's voice
   (`introvoc.pak/000C*.wav`) and must not take the voice of a foreign talk file.

## Important: the naming instrument does not discriminate this defect

Control 01.12: the same `check_voice_naming.sh`, run on the **pre-fix**
  tree (`4f95eb26`, the same binary, the same scenario), gives the same verdict:

```
OK   (a) the voice of the line is opened
OK   (d) the text of the level is read
OK   (b) no voice of another talk file before the text of the level
OK   (c) no chargen voice under a wrong name after the text of the level
```

The reason: the name was requested correctly even before — what differed was the **contents**
of the file. So the naming instrument is a guard against name fallback, not proof
of a fix for this defect; only C1 discriminates. I am publishing this so that no one
counts the green (a)–(d) as proof.

## Numbers

| instrument (C1–C5) | before the fix (`4f95eb26`) | after the rebuild |
|---|---|---|
| containers / members | 30 / 4883 | 30 / 4883 |
| **C1** member bytes = upstream bytes | **7 ok / 4876 bad** | **4883 ok / 0 bad** |
| C2 member boundaries tile the data | 0 bad | 0 bad |
| C3 CVF magic at the start of the member | 4883 ok / 0 bad | 4883 ok / 0 bad |
| C4 delivered WAV = manifest line | 7 ok / 0 bad | 4883 ok / 0 bad |
| C5 index points to this WAV | 7 ok / 0 bad | 4883 ok / 0 bad |
| instrument total | **FAIL: 4876 problems** | **OK** |

About C4/C5 in the baseline: after C1 fails, the instrument moves on (`continue`), so
the "before" column counts only the 7 members that passed C1 — this is not "7 correct out of
4883", but "the check never got to the rest".

One more number: in the manifest before the fix there were 4882 lines with WAV talk files,
after the rebuild — **4883**. The difference is `voice/tlk/25/00000.VOC.wav`: before
the fix, container 25 was read with an offset and the voice of Zara's talk file was lost
entirely; after — it is in place.

## Verdict

**B2 is closed in substance.** The rebuilt package of talk-file voices matches the
upstream oracle across all 4883 members of 30 containers: C1–C5 are green, failures
0. The defect was real (4876 members carried a neighbor's bytes) and is now eliminated.

What else is in the delivery for this wave:

* `voice/tlk/25/00000.VOC.wav` — a new file, it must go into the commit: it is
  referenced both by the manifest (line 5676) and by `game/audio/wav/index.tsv`
  (line 4888). Without it, the delivery references a missing file.
* The naming instrument (`check_voice_naming.sh`) on the rebuilt tree: (a) the voice
  of the first line is opened under the game's name, (b) voices of a foreign talk file are absent
  before the level text, (c) voices of a character under a foreign name after the level
  text are absent, (d) the level text is readable. But, see above, this instrument is green
  on the broken tree too — it is no proof of the fix.
* Functional check in the game (executor): in Zara's dialogue the port opens
  voices under their names (`000_0.01`, `KING01`, `KING03`), and not the voice of another
  talk file.

## What must not be done

* Do not "fix" the names: the names are correct, and the offset was in the data boundaries.
* Do not declare B2 closed based on the green naming instrument: it is green on the
  broken tree too.

## Who committed this and when

The fix was made by the executor in their tree (01.12.2026). The commit `653b1e50`
was made by **me** (the arbiter): by the time of acceptance the work was still lying uncommitted in the
working tree, and work without a commit is lost work (the station had already
lost power today). In the commit message the authorship is stated explicitly: «the change is
the work of the executor; the marker note of the wave is still to be written».

Merge into my tree: `43469e3e` (`merge: the voices of the talk files carry
their own record (B2 of the operator)`), push to gitea: `d33344ce..43469e3e`.
The acceptance above was taken **on the committed state** of my tree, that is, on what
went into the delivery.

The wave marker (`DONE-*.md`) from the executor is still awaited: the execution work
is accepted, but the wave is not closed by their own marker.
