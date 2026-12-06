# DONE corr38 — the extraction of the graphics into PNG (the wave W8)

This marker is the attestation of Mavis (the arbiter).  The task of the
executor was closed before the rule of the marker existed, so the marker is
written here with the numbers that were measured from the outside of the tree
of the executor.

* the task: corr38 (the wave W8), the executor
* the commit of the work: `53d8cc10661da99f70fc3d1fdd171bc1996e96fe`
  («tools(graphics): the sprites and the animations are extracted into PNG»),
  it is in `gitea/main`
* the report of the executor: `tools/graphics/ACCEPTANCE.md` (in the same
  commit), the provenance: `tools/graphics/PROVENANCE.md`

The numbers that were measured by Mavis:

```
rows of the manifest                          7972
SHP members / frames                      89 / 3492   (the census of the reference)
WSA members / frames                     241 / 4480   (the census of the reference)
PNG checked at random                           60
  of them RGBA8                                  60
  the size of the frame = the size in the manifest   60
  the sha256 of the PNG = the sha256 in the manifest 60
the frames compared with the port                  20
  identical to the pixels of the port              20
the hard coded paths in tools/graphics/             0
the licence of the reference in PROVENANCE.md       MIT, commit 3a7b95c
```

The build of the port after the extraction: `make -f lolcore/Makefile
BUILD=build23` — rc=0.

The wave W9 (the integration of the PNG into the runtime) is a separate task:
corr39.
