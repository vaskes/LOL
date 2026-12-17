# LOL-FS

> **STATUS: SHIPPED (1.1.2)** — the tool is `lol-fs/lolfs.py` (stdlib-only
> Python, CPU-only): the assembler of the pi-fs offset table (W43.1), the
> extractor (GOG installer / ISO 9660 / directory), the manifest, the
> freshness gate and the rebuild (W43.2), with the progress bar and ETA,
> `--json`, `--version` and `doctor`.  1.0.1 is the review-hardened release:
> the encode / decode / verify paths stream in 1 MiB chunks (bounded RAM —
> the peak is the dictionary index, flat in the payload), the header carries
> a size sanity that defeats the header bomb, the ISO extractor refuses
> duplicate / multi-extent names and Windows-hostile identifiers, the rebuild
> walks the payload tree recursively, and the manifest is relocatable (no
> absolute build-machine paths).  1.0.2 adds the independent-review fixes:
> `extract --kind dir` refuses an `--out` that collides with the source and
> skips symlinks, corrupt ISO directory records (extent past the image, an
> oversized size) and NUL / control-character identifiers fail loudly (rc 3),
> the rebuild's nothing-to-do path honours `--json`, a missing `--tree` /
> `--extracted` and a pinless old manifest are refused, and a JSON-list
> manifest fails rc 3 in the gate and the rebuild.  1.0.3 closes the
> independent review's two residual notes: `--debug` prints the traceback on a
> malformed-input error (the broad exception net no longer hides an internal
> bug as a corrupt input), and the dir-extractor's skip note counts directory
> symlinks too.  1.0.4 adds an optional numpy fast path: when numpy is
> importable the encode / decode loops run vectorised (the same splitmix64
> mod-2^64 arithmetic, a fancy-index gather) — measured on the stand against
> the real 196 MB copy, encode ~11x and decode ~10x faster, byte-identical
> output (an equivalence test pins it, the golden hash is unchanged), the pure
> Python path is always the fallback and the reference, so the module stays
> stdlib-only by default.  1.0.5 closes the numpy review's four non-blocking
> findings: the absent-value path is now loud on both branches (the pre-flight
> rc 2 check pinned by a test, a numpy modulo guard that raises instead of
> silently yielding offset 0, and `ArithmeticError` in the catch net), the decode
> bounds compare in uint64 (version-independent, no numpy-1.x wrap), and two
> cosmetic notes.  1.0.6 closes the Gemini review's real findings: a failed
> decode no longer leaves a partial file (atomic temp + replace), the rebuild
> checks the payloads before the expensive extract/index and warns on old
> artifacts the new set does not cover, `_walk_files` skips symlinks (one
> policy), the dead `--stats-full` flag is gone, and a crc32 of 0 is the string
> `"00000000"` in the decode JSON.  1.1.0 is a container-format change: LOLFS2
> — the header now carries sha256(payload), a stronger accidental-corruption
> check than the CRC32 alone (not a tamper proof; the manifest's `file_sha256`
> stays that), and the legacy LOLFS1 is still read.  1.1.1 is the Gemini
> LOLFS2-review cleanup: the module docstring describes LOLFS2, `decode_payload`
> checks the payload sha256 too (the same guarantee as `decode_stream`), and a
> negative test pins that a corrupt paysha field is caught (rc 3).  1.1.2 closes
> the Big-Qwen LOLFS2 review's two recommended nits: the manifest records the
> LOLFS2 header payload sha256 (verify cross-checks it), and the docstring's
> magic matches the code.  63 tests, incl. the regressions the external reviews
> found.
> The external hosting of the artifact is the operator's action and is pending
> the artifact (the HD pack itself is produced by the AI pipeline outside this
> module).

Possession-gated, CPU-only assembly of the Lands of Lore HD asset pack.
The user's own, currently purchased game copy is the key. The distributed
artifact is inert without it.

## Why this exists

- **No GPU required.** Regenerating the HD pack through the AI pipeline takes
  a 5090-class GPU and several days of compute. Most people do not have that.
  LOL-FS does the heavy work once, on the maintainer's machine; the end user
  reproduces the pack with a CPU-only assembly from their own copy.
  Any machine + patience.
- **Size is a non-goal.** Distribution size (10 / 30 / 256 GB) is explicitly
  not optimized. The binding constraint is hardware access, not bandwidth.
  Information-theoretic size arguments are out of scope for this decision:
  a 1 GB pipeline is useless to someone without a 5090, while a large artifact
  is usable by anyone who has their copy and a CPU.
- **Clean repository.** The repo ships code only: engine (lolcore), extractor,
  assembler, manifests, docs. No EA bytes and no derivative art in git.
  The multi-GB artifact is hosted externally and linked.
- **Bring your own copy.** The artifact does nothing without the user's own
  purchased copy.
- **Good-faith outreach.** An email to copyright@ea.com was sent requesting a
  non-exclusive license / permission to distribute derivative, neuro-generated
  assets for this 1994 game. No answer is expected. We therefore stick to the
  industry-standard model: bring your own copy for assets.

## The key = your current GOG copy

- GOG is the current legal purchase path (the title is also on the EA App).
  GOG ships a branded EXE installer — a DOSBox wrapper — containing `GAME.DAT`,
  a CD image (`imgmount d GAME.DAT -t cdrom`).
- GOG serves only the current build. Log in today under the purchasing account
  and you download today's build; historical installers are not offered.
- Players re-download when they want to play; keeping a years-old installer on
  disk is not the common path.
- Therefore the copy you download today is the key to LOL-FS, current as of the
  moment of access. A current download from the purchaser's account is treated
  as evidence of a current, valid purchase.

## The key and the lock: the copy pinned today

The key is the copy; the lock is the pin of the exact copy as it came from
GOG.  The copy of the maintainer, downloaded from the GOG account of the
purchaser on the 16th of December 2026 (the folder
`/opt/lol/artifact/GOG_installer` of the workstation, the note `gog.md`):

| what | the value |
|---|---|
| the file | `setup_lands_of_lore_-_the_throne_of_chaos_1.02d_(28044).exe` |
| the bytes | 196353632 |
| the file time (mtime) | 2026-12-16 16:15:31 +0300 |
| sha256 | `cab16e122763d9cabe55d76b64ce2044c436f5b5b13f659bafbbe4b75fc2f410` |
| md5 | `2df4b00dc2e2bf9172df76900a0482bf` |
| the wrapper | Inno Setup 5.6.2 (unicode), GOG.com, `Lands Of Lore - The Throne of Chaos Setup`, (c) 2018 GOG Sp. z o.o. |
| the contents | 160 entries (innoextract 1.9): DOSBox 0.74-2, GOGDOSConfig, MAIN.EXE, SETUP.EXE, the `*.ADL`, the `*.PAK`, `GAME.DAT` 292 MiB, the `*.DIP`, the `*.LM` |

The pin is the integrity of the exact copy and the trigger of the rebuild
(the gate is rebuilt when the installer changes); the key stays the whole
copy: the sha256 is not the key ("Never key on a digest").

The game image of this copy (`GAME.DAT`, ISO 9660, volume `LOL_V102`,
306751488 bytes, sha256 `ac718d8a5f485fc71f6e6a53be5e9ac6cf8174a457764ecae4de4f68a6f38040`)
was checked against our original EU CD ISO (`cd.iso`, volume `LOL_CD`,
316833792 bytes, sha256 `80f5c0d5eb08db4b9a0b2225335c4a4932b5d3849baf114724aa308fa30cced1`)
(the wave W42.65): the game data is the same — `DATA/` is 199 files,
303054826 bytes, byte-identical, the digest of the list `bc3de21ed4dcc3fd`
on both; the differences are the wrapper: the GOG image has no `DEMOS/`
(48 files), pads the three `README.*` with the zeros and rebuilds
`WESTWOOD.001` with its own build paths; the dates are 1994-10-14 against
1994-02-11.

## Why a freshness gate

- Pirate mirrors of a 1993 title are stale: a years-old torrent with a couple of
  seeds. Nobody re-uploads a 1993 game on every GOG installer release.
- A stale pirate build does not match the current gate -> no access.
  A legitimate current re-download matches -> access.
- The gate is rebuilt when GOG updates the installer. For this title that is
  rare (GOG release 2011, occasional DOSBox / Preservation Program pass),
  not a monthly cycle.

## Why key the installer, not the assets

- The game data (`GAME.DAT`) is unchanged across GOG builds; only the
  wrapper/installer changes.
- A gate keyed to the stable assets would admit the stale pirate (same
  `GAME.DAT`). A gate keyed to the current installer excludes them.
- Keying the changing installer is therefore deliberate: it is what locks out
  the stale mirror.

## Encoding

The form is the **offset table (pi-fs)**: every output byte is a reference
into the copy.  Pure coordinates, no literals in the artifact.

The full-copy stream form (`keystream = SHAKE256(absorb(entire copy))`;
`artifact = pack XOR keystream`) was considered and **rejected by the
operator on the 16th of December 2026**: it does not grow the artifact, but
it looks like an ordinary archive, while the offset table — although it
quadruples the size — is the statement that an arbitrary asset is restored
from coordinates alone by the holder of the copy.  The
quadrupling of the size is a non-goal anyway (above).

**Never key on a digest.** A SHA-256 of a commercial release is public
(redump / manifests). Keying on the digest would let anyone open the artifact
without the copy. The key is the entire copy, not a 32-byte summary.

Integrity: pin SHA-256 of the exact installer; per-asset CRC in the manifest;
a wrong or corrupt copy fails loudly, not silently.

## The assembler: the pi-fs offset-table form (W43.1)

`lol-fs/lolfs.py` — stdlib-only Python, CPU-only:

    python3 lol-fs/lolfs.py keyinfo  COPY             # size, sha256, md5, census
    python3 lol-fs/lolfs.py encode  --key COPY --in PAYLOAD --out ARTIFACT
    python3 lol-fs/lolfs.py decode  --key COPY --in ARTIFACT --out PAYLOAD
    python3 lol-fs/lolfs.py verify  --key COPY --in ARTIFACT

The dictionary is the WHOLE copy: every byte of the payload becomes one
uint32 LE offset into the entire body (196353632 bytes < 2^28, so the whole
copy is addressable, not a prefix of it), picked uniformly over the positions
of that byte value by splitmix64(index, value).  No sequence search: the
dictionary is a compressed installer of high entropy (measured: a random
4-byte sequence occurs 0 times in it, expected 0.05), so every byte stands
alone.  The artifact LOLFS2 holds pure coordinates — a 94-byte header (the
sha256 pin of the dictionary, the CRC32 and the sha256 of the payload) + 4
bytes per payload byte; the legacy LOLFS1 (a 62-byte header, CRC32 only) is
still read.  A wrong or corrupt copy fails loudly (rc 2), a truncated or
corrupt artifact fails loudly (rc 3).  The measured numbers of the wave: the note
`docs/port/notes/W43.1-LOLFS-PIFS-OFFSET-TABLE.md`; the tests:
`lol-fs/tests/test_lolfs.py` (synthetic dictionaries only).

## The product: the commands (1.0.1)

One file, stdlib-only, CPU-only:

    python3 lol-fs/lolfs.py keyinfo  COPY              # size, sha256, md5, census
    python3 lol-fs/lolfs.py encode   --key COPY --in PAYLOAD --out ARTIFACT
    python3 lol-fs/lolfs.py decode   --key COPY --in ARTIFACT --out PAYLOAD
    python3 lol-fs/lolfs.py verify   --key COPY --in ARTIFACT
    python3 lol-fs/lolfs.py extract  SOURCE --out DIR [--kind auto|gog|iso|dir] [--pin SHA|--manifest M]
    python3 lol-fs/lolfs.py manifest build   --key COPY --out M.json [--extracted DIR] [--artifact A ...]
    python3 lol-fs/lolfs.py manifest verify  --manifest M.json [--key COPY] [--root DIR] [--artifacts-root DIR]
    python3 lol-fs/lolfs.py gate     COPY --pin SHA|--manifest M.json
    python3 lol-fs/lolfs.py rebuild  --key NEW --manifest OLD --payloads DIR --out DIR --manifest-out M
    python3 lol-fs/lolfs.py doctor

Common flags: `--quiet` (no progress bar), `--json` (one JSON object on
stdout instead of the human text), `--debug` (on a malformed-input error, rc 3,
also print the full traceback — for debugging the tool itself, so an internal
bug is not masked as a corrupt input).  The progress bars with ETA go to stderr
only — a tty gets the \r bar (label, percent, done/total, rate, ETA), a pipe
gets a line every 10% for the logs — so stdout stays clean for data.

The end-user flow: `gate` the copy (the freshness), `decode` the artifact
with the copy, install the pack.  The maintainer's flow: `extract` the
assets, run the AI pipeline (outside this module), `encode` the payloads,
`manifest build`, publish externally; on a GOG update: `rebuild`.

The scope (the operator, 16.12.2026): the module does GOG keying only.  The
`extract --kind iso/dir` paths exist for the asset tree of the same game
(the retail CD, an EA App install) but the key, the gate and the manifest
are the GOG copy and nothing else.

The encode / decode / verify paths stream in 1 MiB chunks: the dictionary
index is built once (4 bytes per byte of the copy), the payload is read,
encoded, gathered and written chunk by chunk, the CRC and the offset
histogram are computed inline, and the artifact / manifest go to a temp file,
fsync-ed, then `os.replace`d into place (atomic).  The peak RSS is the
dictionary index, flat in the payload — measured on the stand against the
real 196 MB copy: a 16 MiB and a 64 MiB payload both peak at ~966 MiB (the
index 749 MiB + the source 196 MiB during the index build), so a multi-GB
pack does not blow the memory up (the 1.0.0 monolithic paths did, ~10x the
payload).  A batch (`encode` / `decode` / `verify` on a directory) builds the
index and gates the copy once, not per file.

The exit codes: 0 ok;  2 the key/gate failed (wrong, corrupt or absent copy);
3 the artifact or the source failed (truncated, corrupt, unknown form, header
bomb, multi-extent or duplicate-name ISO);  1 usage (including a `--pin` /
manifest pin contradiction);  130 interrupted.

## Known limitations

- **The header carries the payload sha256 (LOLFS2), but it is not a tamper
  proof.**  LOLFS2 pins sha256(payload) in the header, so a standalone
  `decode` / `verify` catches accidental corruption with a stronger check than
  the CRC32 alone (a corruption whose CRC32 happened to collide would slip
  past the CRC; the sha256 would not).  But the header is not secret: someone
  who substitutes the artifact recomputes both the CRC and the sha256, so a
  *deliberate* substitution is still caught only by the manifest's per-artifact
  `file_sha256` — an external pin the substituter does not control — via
  `manifest verify`.  The legacy LOLFS1 header (CRC32 only) is still read; new
  artifacts are LOLFS2.
- **Throughput: pure-Python is the floor, numpy is an optional ~10x accelerator.**
  The per-byte splitmix64 (encode) and gather (decode) loops are pure Python:
  on the stand, against the real 196 MB copy, ~2.9 MiB/s encode and ~9 MiB/s
  decode — a 10 GB pack is then ~1 h to encode and ~19 min to decode.  When
  numpy is importable the vectorised fast path engages automatically (the same
  splitmix64 mod-2^64 arithmetic over a whole chunk, a fancy-index gather):
  measured on the stand ~32 MiB/s encode (~11x) and ~92 MiB/s decode (~10x), so
  a 10 GB pack is ~5 min to encode and ~2 min to decode.  The output is
  byte-identical to the pure path — an equivalence test pins it and the golden
  hash is unchanged — so an artifact is reproducible across machines whether or
  not numpy is present.  The module stays stdlib-only by default: numpy is an
  optional accelerator, never a dependency; the pure path is always the fallback
  and the reference.  The vectorised path holds uint64 temporaries (~8x a 1 MiB
  chunk), so its peak RSS is higher than the pure path's, but both are flat in
  the payload (chunked).
- **The dictionary index is 4 bytes per byte of the copy** (~749 MiB for the
  196 MB GOG installer).  That is the one large allocation; it is built once
  per process and is the floor of the peak RSS.

## External hosting (prepared, pending the artifact)

The artifact (the encoded HD pack) does not exist yet — the HD pack itself
is produced by the AI pipeline outside this module.  When it exists:

- [ ] the archive.org upload (preservation durability) + the torrent/IPFS
      (resilience), per the Distribution section above;
- [ ] the manifest (`lolfs-manifest-1`) published next to it;
- [ ] the link from this repo — the README is the only place the link lives;
- [ ] the repo stays code-only: no EA bytes, no derivative art, no artifact.

## The good-faith outreach to EA

An email to copyright@ea.com was sent requesting a non-exclusive license /
permission to distribute derivative, neuro-generated assets for this 1994
game.  No answer was expected and none came.

The date of the send is not recorded in the kit.  The operator's decision of
16.12.2026: the module does GOG keying only («делаем только GOG ключевание»)
— the date is not chased; the outreach stands as the legal posture it is.

## Distribution & posture

- Repo: code only. Git cannot hold tens of GB and should not.
- Artifact: external host (archive.org for preservation durability, plus
  torrent / IPFS for resilience), linked from the repo.
- Non-commercial. No paid access, no donations for the pack.
- Complements the GOG / EA App release; it is not a substitute — it requires
  the purchased copy and adds value to it.
- Good-faith permission outreach to EA was made and went unanswered; the
  external-link route is the fallback.

The possession gate is a technical and good-faith posture, not a permission:
the derivative art is still derived from EA's work, and the outreach stayed
unanswered.  The risk is named here, not hidden.

## Rebuild policy

- Track the current GOG installer hash.
- On a GOG update: re-verify copies, rebuild LOL-FS against the new installer,
  publish the new artifact + manifest.
- The rebuild is a command: `lolfs rebuild --key NEW --manifest OLD
  --payloads DIR --out DIR --manifest-out M` — the gate against the old pin
  is the trigger (an unchanged copy: nothing to do, `--force` to redo), then
  the fresh extraction, the re-encode of every payload against the new copy,
  the new manifest.  Publishing stays external (above).
- Between updates the gate is stable; no server, no phone-home, no online check.

## TODO

- [x] Extractor: GOG (`GAME.DAT`), EA App install, retail CD ISO -> assets —
      `lolfs.py extract`, the pure-stdlib ISO 9660 reader (W43.2).
- [x] Assembler: offset-table (pi-fs) form — `lol-fs/lolfs.py` (W43.1).
- [x] SHAKE256 full-copy form — rejected by the operator ruling of 16.12.2026
      (the offset table is the form; see `## Encoding`).
- [x] Manifest: installer SHA-256 pin + per-asset CRC — `lolfs.py manifest
      build/verify`, the format `lolfs-manifest-1` (W43.2).
- [x] Gate keyed to current GOG installer hash — `lolfs.py gate`, the
      freshness gate (W43.2).
- [x] Rebuild script triggered on GOG installer change — `lolfs.py rebuild`,
      the gate against the old pin is the trigger (W43.2).
- [ ] External hosting (archive.org + torrent/IPFS); repo link — prepared:
      the checklist above; deprioritized by the operator (16.12.2026: «это не
      приоритет — главное доделать модуль»), pending the artifact.
- [x] Document good-faith EA outreach — closed by the operator decision of
      16.12.2026: the module does GOG keying only («делаем только GOG
      ключевание»); the date is not chased.
- [x] Keep repo free of EA bytes and derivative art — the standing rule: the
      tests are synthetic, the artifacts live on the stand, the repo is
      code-only.
- [x] Header payload sha256 — done (1.1.0, LOLFS2): the header now carries
      sha256(payload), so a standalone `verify` catches accidental corruption
      with a stronger check than the CRC32 alone.  It is not a tamper proof
      against a deliberate substitution (the header is not secret — the
      substituter recomputes it); the manifest's `file_sha256` remains that
      check.  The legacy LOLFS1 is still read.  See `## Known limitations`.
- [x] numpy fast path for the encode / gather loops — done (1.0.4): an optional
      accelerator (encode ~11x, decode ~10x on the stand), byte-identical output
      (equivalence test), the pure-Python path stays the fallback and the
      reference so the module is stdlib-only by default.  See `## Known
      limitations`.
