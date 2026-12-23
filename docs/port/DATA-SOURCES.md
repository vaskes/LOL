# Data sources: what we do and what is only for reference

**Operator's decision (11.11.2026).** We work **only with the CD version of the game (talkie),
the three-language one — eng / fre / ger**. **The floppy version (DOS) stays in the repository as
additional reference content**: for archaeology and comparisons, but not as working data.

## Working data

| what | where | from what |
|---|---|---|
| CD release (talkie), three languages | `extracted/data/` | unpacked `game/_iso/` (CD image 1994: `DATA/`, `DEMOS/`, `INSTALL.EXE`) |
| language packs | `extracted/data/eng/`, `fre/`, `ger/` | `general.pak`, `intro2.pak`, `intro8.pak`, `finale2.pak`, `history.pak` — by language |
| CD scenario packs | `extracted/data/l01.pak … l29.pak`, `catwalk.pak`, `cave1.pak`, `forest1.pak`, `manor.pak`, `mine1.pak`, `monster.pak`, `music.pak`, `startup.pak`, `swamp.pak`, `tower1.pak`, `urbish.pak`, `voc.pak` | CD levels |
| DOS scenarios inside the CD | `extracted/data/o00a.pak … o29d.pak` | the CD carries the DOS scenario set with it — this is its own part |

Hence: `flags.isTalkie = true` in the launcher (`host/linux/lol_main.cpp`,
`port/src/port/main.cpp`) is **correct** — the CD release is the talkie. The presence of DOS scenarios
(`o??x.pak`) next to the CD packs is not a mixture and not a defect, but the structure of the CD release.

## Reference (not working data)

| what | where | why |
|---|---|---|
| floppy DOS | `game/data/` (`00.TLK … 29.TLK`, without `.pak`) | archaeology and verification: scripts, strings, resources, checking that nothing is lost in the CD |
| CD image | `game/_iso/` | source of the working tree |

## Rules

1. The working run of the game is always over `extracted/` (CD, talkie, eng by default).
2. `game/data/` (DOS) is **not placed** into the working tree and **does not participate** in the frame gates.
3. Extraction edits must preserve the composition of the CD in full (including the DOS scenarios inside it)
   and the three-language nature (eng/fre/ger).
4. The reference is not rewritten: the DOS set is a source for comparisons, not a target of edits.
