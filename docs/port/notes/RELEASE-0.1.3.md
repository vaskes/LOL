# Release 0.1.3 — "packaged": the release kits and the version metadata

This release is the state of the branch `main` of the repository.  The tag
`v0.1.3` is put on the commit that adds this note.  The code of the engine is
the code of 0.1.2; what this release adds is the packaging of the release and
the version metadata.

## The release kits

Two archives are attached to the release:

| the archive | the platform | the prebuilt engine |
| --- | --- | --- |
| `lol-0.1.3-linux-x64.tar.gz` | Linux x64 | `build100/bin/lolcore` |
| `lol-0.1.3-windows-x64.zip` | Windows x64 | `lolcore.exe`, `run-lol.bat`, `README-WINDOWS.txt` |

Each kit is **not a standalone binary**: it is the whole source tree of the
release (the Python pipeline of the assets, `tools/build_from_iso.sh`,
`build.sh`, the C++ source and the Lua runtime) plus the prebuilt engine
binary of the platform.  The data tree is made out of your own copy of the CD
by the pipeline inside the kit (`docs/guide/BUILDING.md`); a kit carries no
game data.

`tools/package_release.sh` assembles the kits from a clean checkout
(`--build` builds the binaries first); the version of the kit is the first
line of `lolcore/VERSION`.

## The version metadata

* `lolcore/VERSION` — one number, `0.1.3`: the single source of the version
  of the port.
* `--version` on both hosts prints `lolcore 0.1.3` (the value is passed by
  `lolcore/Makefile` as `-DLOLCORE_VERSION`).
* `host/windows/lolcore.rc` — the `VERSIONINFO` resource of `lolcore.exe`,
  linked by `windres` into the Windows build: `ProductName "LOL"`,
  `ProductVersion` and `FileVersion` `0.1.3.0`, `OriginalFilename
  "lolcore.exe"`.  The version comes from `lolcore/VERSION`, so the metadata
  cannot drift from the release.

## The status wording

The lines that called the project a frozen artifact are gone (`README.md`,
`NOTICE.md`, `.recomp.json`): the project is described as a research artifact,
released as-is, whose maintainer ships the releases and fixes build and
release issues.

## The gates

* the CI on the commit of the release: the three jobs are green (`hygiene`,
  `linux`, `windows`);
* `build100/bin/lolcore --version` prints `lolcore 0.1.3`;
* the Windows build links the resource and keeps the DLL whitelist of the
  windows job;
* `tools/guard_repo.sh` sees no junk in the tree.
