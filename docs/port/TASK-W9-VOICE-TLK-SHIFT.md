# TASK-W9-VOICE-TLK-SHIFT — rebuilding voices of talk files: shift by one entry

Layer: **executor** (`tools/audio/**`, `game/audio/wav/**`).
Basis: operator acceptance 21.11.2026, items 5, 6, 8.
My note with measurements: `docs/port/notes/W9-VOICE-TLK-SHIFT.md`.

## Defect

`tools/audio/extract_voice.py`, function `talk_members()` (lines 67–100), parses the directory
of the talk container `.TLK` not according to the upstream rule.

The builder thinks that the u32 right after the name is the **start** of the member's data:

```python
entries.append((name, offset))            # offset = u32 after the name
bounds = sorted(offset for _, offset in entries)
end = bounds[i + 1] if i + 1 < len(bounds) else len(data)
out.append((name, offset, end - offset, data[offset:end]))
```

Upstream (`engines/kyra/resource/resource_intern.cpp`, `ResLoaderPak::load`, lines 292–355)
counts the other way: the u32 after the name is the **end** of the member, and the start of the member is the end of the previous one:

```
layout:  [u32 first][name0 NUL][u32 e0][name1 NUL][u32 e1] ...
member(name_i) = [e_{i-1}, e_i)          e_{-1} = leading u32
two entries with the same name: the LAST one wins (_files[name] = entry)
```

**Consequence: every voice in the pak contains the entry of the next member, not its own.**

Measured scale (my runs, 30 containers):

```
TOTAL members=4912   own-A=7   next-B=4846   empty=59   no-row=0
```

4846 of 4883 members (99.2 %) carry someone else's entry. In 28 of 30 containers the four entries of one
line (A/Akshel, C/Conrad, K/Kieran, M/Michael) lie consecutively, so the shift produces
"the king calls the hero by someone else's name", and on the last member of the group — the entry of the next line
("completely different text").

## What to do

1. **Parsing.** Bring the talk-container parsing in line with upstream. The repository already has the correct
   parsing — `tools/pak_parse.py` (`parse_pak_bytes`), a verbatim port of `ResLoaderPak::load`;
   PAK containers already go through it and match upstream. Remove the second parsing
   (`talk_members`) and use the same code as for PAK, with the rule "the last entry with a
   name wins".
2. **Rebuild the pak.** Rebuild the voices of the talk files (`game/audio/wav/voice/tlk/**`) and
   regenerate `tools/audio/manifest.tsv` and `game/audio/wav/index.tsv` from the same data.
   Do not touch the PAK containers: they already match upstream (524 lines, 0 discrepancies).
3. **Commit.** Artifact = marker + commit in the executor's tree. Without a commit the work is not considered
   done.

## Acceptance criterion

The only instrument is my script `docs/port/acceptance/check_tlk_members.py` (in the Mavis tree,
`/opt/lol`). It prints `OK` and returns 0 when:

* **C1** — for every member of every talk container the manifest names exactly the bytes that
  upstream gives to this name (`sha256_source`);
* **C2** — the member ranges cover the container's data area exactly (no gaps and no overlaps);
* **C3** — every member starts with the magic `"Creative Voice File"`;
* **C4** — the delivered WAV exists on disk, its sha256 matches the manifest's `sha256_wav`, and
  the frame count matches `samples`;
* **C5** — `game/audio/wav/index.tsv` points the name to this WAV.

Right now the script is red:

```
containers=30  members=4883  empty=0
C1 the manifest names the bytes of the member : 7 ok / 4876 bad
C3 the magic at the start of the member         : 4883 ok / 0 bad
FAIL: 4876 problems
```

Positive control of the instrument: C2 and C3 are already green **before** the fix (these are properties of the
container itself and of the upstream rule) ⇒ the instrument measures the build itself, not the container.

## What to remove

In `docs/port/TASK-W9-AUDIO-DEFECTS.md` (line 14, item B2) the executor's diagnosis
"the game falls back to a name with `_`, and this is a line from another talk file ⇒ someone else's voice" **was not confirmed
and must be removed**:

* the name `000C0.01` **does not exist** in container `01.tlk` (there is only `000_0.01`), and upstream
  tries `file1` (with a letter) → `file2` (with `_`) in exactly the same way; falling back to `_` is upstream
  behavior, not a defect;
* the talk-file name in the pack is split correctly: of the 3775 names of the form `NNNL0.00` that the game requests,
  **not a single one** occurs in two talk files.

Acceptance criterion B2 "the number of fallbacks to `_` in a dialogue run equals zero" is unattainable even for
a correct pack — replace it with C1–C5 above.

Item B3 (mouth animation) can be closed together with this: a line from someone else of a different length was playing.
Do not check it separately, but show the dialogue run.

## What not to touch

* Engine code (`lolcore/game/**`) — the letter-selection path, `%n` substitution, `characterSays`
  have been verified against upstream and have no discrepancies.
* Static data (`KYRA.DAT` → JSON) — 9/9 matches.
* PAK containers and music.
* My layer (`host/linux/**`, `lolcore/host/**`, `lolcore/data/**`, `tools/kyra/**`).
